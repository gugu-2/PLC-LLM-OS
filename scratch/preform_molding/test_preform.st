FUNCTION_BLOCK FB_Plastics_PreformInjectionMolding_MultiCavity
(*
 * ====================================================================================================================
 * SYSTEM SPECIFICATION & ARCHITECTURAL OVERVIEW
 * ====================================================================================================================
 * Industrial Domain: Plastics & Polymer Processing (Mass High-Speed PET Preform Injection Molding)
 * Target Asset: 96-Cavity High-Speed PET Preform Injection Molding Machine (5,000 [kN] Clamping Force)
 * Target Components: 18.5 [g] to 48.0 [g] PCO 1881 / 29/25 CSD & Mineral Water Bottle Preforms
 * Clamping Unit:
 *   - Clamping Force Capacity: 5,000 [kN] (5 MN / 510 Metric Tons) via Two-Platen Hydro-Mechanical Lockup Mechanism
 *   - Tie-Bar Diameter: 240 [mm] across 4 high-tensile alloy steel tie-bars with dynamic 2oo3 strain load monitoring
 *   - Platen Clearance: 1,250 [mm] x 1,250 [mm], Maximum Daylight Opening: 2,100 [mm], Mold Stroke: 1,100 [mm]
 *   - Mold Protection: Ultra-fast Dynamic Low-Pressure Mold Protection (LPMP < 6.5 [bar]) with foreign body trip < 300 [ms]
 *   - Hydro-Mechanical Lockup: High-pressure short-stroke locking cylinders with split-nut tie-bar locking jaws
 * Injection Unit:
 *   - Reciprocating Extruder Screw Diameter: 120 [mm] with L/D ratio 25:1 (Barrier design with Maddock mixing head)
 *   - Electric Servo Plasticizing Drive: 160 [kW] Permanent Magnet Synchronous Servo Motor with active backpressure regulation
 *   - Maximum Theoretical Shot Volume: 4,850 [cm3] (Approx. 5.6 [kg] Polyethylene Terephthalate Virgin / PCR Resin)
 *   - Maximum Specific Injection Pressure: 2,400 [bar] via Twin Tandem Injection Hydraulic Cylinders
 *   - Injection Actuation: Hydro-Pneumatic Nitrogen Piston Accumulators with Closed-Loop Proportional Moog Servo Valve
 *   - Maximum Dynamic Injection Velocity: 650 [mm/s] with sub-millisecond dynamic velocity profiling
 * Dynamic Cavity Pressure Velocity-to-Pressure (V/P) Switchover:
 *   - Metrology: In-Mold Piezoelectric Quartz Pressure Transducers in all 96 mold cavities (Kistler / Priamus 0-2,000 [bar])
 *   - Switchover Latency: Ultra-fast deterministic switchover < 1.0 [ms] triggered by multi-criteria observer
 *   - Trigger Modes: Screw Linear Position, Hydraulic Injection Pressure, Cavity Peak Pressure, Pressure Derivative dP/dt
 * Side-Entry Take-Out Robot & Post-Mold Cooling:
 *   - 4-Stage Side-Entry Take-Out Robot with 288 (3 x 96) Water-Cooled Internal/External Post-Mold Cooling Tubes
 *   - Demolding Clearance Cycle: Total mold open-to-close dry cycle demolding handshake < 1.8 [s]
 *   - Independent Vacuum Retention Monitoring across 96 take-out positions and high-pressure air ejection blow-off
 * Hot Runner & Barrel Thermal Management:
 *   - Hot Runner System: 12 Independent Closed-Loop PID Temperature Zones (Manifold Blocks, Cross-Distributors, Nozzle Tips)
 *   - Barrel Heating: 8 Independent Ceramic Band Heater Zones with Solid-State Relays (SSRs) and Water-Cooled Feed Throat
 * First-Principles Cyber-Physical Observer:
 *   - Discrete State-Space Model: 8x8 Continuous-to-Discrete State Propagation with Kalman Innovation Correction
 *   - Non-Newtonian Polymer Melt Rheology: Cross-WLF Shear-Thinning Formulation (eta(gamma_dot, T, P)) for PET Resin
 *   - Compressible Tait Equation of State: Polymer Specific Volume p-v-T Matrix for Shrinkage & Density Estimation
 *   - 1D Radial Fourier Heat Conduction: 16-Node Finite Difference Mesh for Preform Gate Freeze-Off Timing Prediction
 * Advanced Multi-Variable Control:
 *   - Receding-Horizon Model Predictive Control (MPC): Unrolled Horizon N=8 with Projected Gradient Descent (PGD)
 *   - Actuator Constraints: Moog Servovalve Spool Clamping, Injection Ram Slew Rate Limiting (<= 35.0 [m/s2])
 * State Machine & Operational Sequencing:
 *   - Deterministic 17-State PackML Finite State Machine (States 0 to 16) with 12 unrolled injection molding phases
 * Safety Instrumented System (SIS / SIF):
 *   - ISO 13849-1 Category 4 / PL e Dual-Channel Monitored Safety Interlock Doors with Discrepancy Timers
 *   - Gravity Mechanical Safety Drop Bar with Dual Inductive Proximity Sensors and Hydraulic Monitored Dump Valve (< 15 [ms])
 * Industrial Telemetry & Diagnostics:
 *   - 32-Bit Bitfield Status Words (dwStatusWord1..4) and ANSI/ISA-18.2 Multi-Tier Process Alarm Words (dwAlarmWord1..8)
 *   - Rolling 50-Shot Statistical Process Control (SPC) for Preform Part Weight Mean, StdDev, Cp, Cpk, and 96-Cavity Balance
 * ====================================================================================================================
 *)

VAR_INPUT
    (* --- Operator Console Pushbuttons & Supervisory PackML Commands --- *)
    bCmd_Start : BOOL; (* Operator push button command: Initiate automatic production cycle [-] *)
    bCmd_Stop : BOOL; (* Operator push button command: Execute controlled cycle stop [-] *)
    bCmd_ResetAlarms : BOOL; (* Operator push button command: Reset latched alarms and diagnostics [-] *)
    bCmd_Abort : BOOL; (* Emergency supervisory command: Immediate abort to safe state [-] *)
    bCmd_Hold : BOOL; (* Supervisory command: Suspend machine execution to HELD state [-] *)
    bCmd_Unhold : BOOL; (* Supervisory command: Resume machine execution from HELD state [-] *)
    bCmd_ManualMode : BOOL; (* Operating mode selector: Manual jogging and setup mode [-] *)
    bCmd_AutoMode : BOOL; (* Operating mode selector: Fully automatic continuous cycle mode [-] *)
    bCmd_PurgeCycle : BOOL; (* Semiautomatic maintenance command: Execute barrel melt purge cycle [-] *)
    bCmd_DryCycle : BOOL; (* Maintenance command: Execute dry machine movement without plasticizing [-] *)

    (* --- Hydraulic Supply Pressures & Accumulator Transducers --- *)
    fRaw_HydraulicPumpPress_bar : REAL; (* Main hydraulic power pack supply line pressure [bar] *)
    fRaw_InjectionAccumPress_bar : REAL; (* High-speed nitrogen piston accumulator hydraulic pressure [bar] *)
    fRaw_ClampLockupPress_bar : REAL; (* Hydraulic locking cylinder clamp lockup pressure [bar] *)
    fRaw_ProportionalBackPress_bar : REAL; (* Plasticizing dynamic melt backpressure transmitter [bar] *)
    fRaw_HydraulicOilTemp_degC : REAL; (* Hydraulic power pack bulk reservoir oil temperature [deg C] *)
    fRaw_HydraulicOilLevel_Pct : REAL; (* Hydraulic oil reservoir continuous level percentage [%] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 1: Hydraulic Injection Pressure [bar] --- *)
    fRaw_InjCylPress_A_bar : REAL; (* Injection cylinder pressure transmitter Channel A [bar] *)
    fRaw_InjCylPress_B_bar : REAL; (* Injection cylinder pressure transmitter Channel B [bar] *)
    fRaw_InjCylPress_C_bar : REAL; (* Injection cylinder pressure transmitter Channel C [bar] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 2: Injection Screw Linear Position [mm] --- *)
    fRaw_ScrewPos_A_mm : REAL; (* Screw linear position absolute optical scale Channel A [mm] *)
    fRaw_ScrewPos_B_mm : REAL; (* Screw linear position absolute optical scale Channel B [mm] *)
    fRaw_ScrewPos_C_mm : REAL; (* Screw linear position absolute optical scale Channel C [mm] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 3: Hydraulic Clamp Locking Pressure [bar] --- *)
    fRaw_ClampPress_A_bar : REAL; (* Hydraulic clamp cylinder pressure transmitter Channel A [bar] *)
    fRaw_ClampPress_B_bar : REAL; (* Hydraulic clamp cylinder pressure transmitter Channel B [bar] *)
    fRaw_ClampPress_C_bar : REAL; (* Hydraulic clamp cylinder pressure transmitter Channel C [bar] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 4: Hot Runner Master Manifold Temperature [deg C] --- *)
    fRaw_HRMasterTemp_A_degC : REAL; (* Hot runner master manifold Pt100 RTD Channel A [deg C] *)
    fRaw_HRMasterTemp_B_degC : REAL; (* Hot runner master manifold Pt100 RTD Channel B [deg C] *)
    fRaw_HRMasterTemp_C_degC : REAL; (* Hot runner master manifold Pt100 RTD Channel C [deg C] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 5: Tie-Bar 1 Strain Load Cell [kN] --- *)
    fRaw_TieBar1_Strain_A_kN : REAL; (* Tie-Bar 1 top-operator strain gauge load cell Channel A [kN] *)
    fRaw_TieBar1_Strain_B_kN : REAL; (* Tie-Bar 1 top-operator strain gauge load cell Channel B [kN] *)
    fRaw_TieBar1_Strain_C_kN : REAL; (* Tie-Bar 1 top-operator strain gauge load cell Channel C [kN] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 6: Tie-Bar 2 Strain Load Cell [kN] --- *)
    fRaw_TieBar2_Strain_A_kN : REAL; (* Tie-Bar 2 top-non-operator strain gauge load cell Channel A [kN] *)
    fRaw_TieBar2_Strain_B_kN : REAL; (* Tie-Bar 2 top-non-operator strain gauge load cell Channel B [kN] *)
    fRaw_TieBar2_Strain_C_kN : REAL; (* Tie-Bar 2 top-non-operator strain gauge load cell Channel C [kN] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 7: Tie-Bar 3 Strain Load Cell [kN] --- *)
    fRaw_TieBar3_Strain_A_kN : REAL; (* Tie-Bar 3 bottom-operator strain gauge load cell Channel A [kN] *)
    fRaw_TieBar3_Strain_B_kN : REAL; (* Tie-Bar 3 bottom-operator strain gauge load cell Channel B [kN] *)
    fRaw_TieBar3_Strain_C_kN : REAL; (* Tie-Bar 3 bottom-operator strain gauge load cell Channel C [kN] *)

    (* --- 2oo3 Triple Modular Redundant Sensor Triad 8: Tie-Bar 4 Strain Load Cell [kN] --- *)
    fRaw_TieBar4_Strain_A_kN : REAL; (* Tie-Bar 4 bottom-non-operator strain gauge load cell Channel A [kN] *)
    fRaw_TieBar4_Strain_B_kN : REAL; (* Tie-Bar 4 bottom-non-operator strain gauge load cell Channel B [kN] *)
    fRaw_TieBar4_Strain_C_kN : REAL; (* Tie-Bar 4 bottom-non-operator strain gauge load cell Channel C [kN] *)

    (* --- Multi-Channel Cavity Pressure Piezoelectric Transducers (96 Mold Cavities) [bar] --- *)
    aRaw_CavityPress_bar : ARRAY[1..96] OF REAL; (* In-mold piezoelectric quartz pressure sensor signals across 96 cavities [bar] *)

    (* --- Hot Runner Closed-Loop Temperature Zone Feedbacks (12 Zones) [deg C] --- *)
    aRaw_HRZoneTemp_degC : ARRAY[1..12] OF REAL; (* Thermocouple temperature feedbacks for 12 hot runner manifold & nozzle zones [deg C] *)

    (* --- Extruder Barrel Ceramic Heater Band Temperature Feedbacks (8 Zones) [deg C] --- *)
    aRaw_BarrelTemp_degC : ARRAY[1..8] OF REAL; (* Thermocouple temperature feedbacks for 8 barrel ceramic heating zones [deg C] *)

    (* --- Kinematic Kinematics & Linear Axis Position Encoders --- *)
    fRaw_ClampPos_mm : REAL; (* Moving platen linear position magnetostrictive scale [mm] *)
    fRaw_CarriagePos_mm : REAL; (* Injection carriage linear position optical scale [mm] *)
    fRaw_EjectorPos_mm : REAL; (* Preform stripper plate / core ejector rod position scale [mm] *)
    fRaw_NozzleContactForce_kN : REAL; (* Carriage injection nozzle touch force load cell [kN] *)

    (* --- Side-Entry Take-Out Robot Axis Feedback & Vacuum Sensors --- *)
    fRaw_RobotAxisX_Pos_mm : REAL; (* Robot horizontal traverse stroke axis position encoder [mm] *)
    fRaw_RobotAxisY_Pos_mm : REAL; (* Robot vertical strip/lower axis position encoder [mm] *)
    fRaw_RobotAxisZ_Pos_mm : REAL; (* Robot lateral clearance axis position encoder [mm] *)
    fRaw_RobotVacuumPress_bar : REAL; (* Robot take-out head 96-position vacuum distribution header pressure [bar] *)
    fRaw_RobotBlowoffPress_bar : REAL; (* Robot preform post-cooling air purge blow-off pressure [bar] *)
    bRaw_RobotInSafePosition : BOOL; (* Digital proximity sensor: Robot fully retracted outside mold daylight zone [-] *)
    bRaw_RobotInPickPosition : BOOL; (* Digital proximity sensor: Robot fully aligned in mold cavity take-out plane [-] *)

    (* --- Mold & Chilled Water Auxiliary Process Feedbacks --- *)
    fRaw_ChilledWaterSupplyPress_bar : REAL; (* Chilled water supply manifold line pressure [bar] *)
    fRaw_ChilledWaterSupplyTemp_degC : REAL; (* Chilled water supply manifold coolant temperature [deg C] *)
    fRaw_ChilledWaterReturnTemp_degC : REAL; (* Chilled water return collection manifold temperature [deg C] *)
    fRaw_ChilledWaterFlowRate_lpm : REAL; (* Primary mold cooling circuit total volumetric water flow rate [l/min] *)
    fRaw_RobotCoolingWaterFlow_lpm : REAL; (* Robot post-cooling tube plate volumetric water flow rate [l/min] *)
    fRaw_FeedThroatTemp_degC : REAL; (* PET extruder feed throat cooling jacket temperature [deg C] *)
    fRaw_ResinDryerDewPoint_degC : REAL; (* PET resin hopper dehumidifier compressed air dew point [deg C] *)
    fRaw_ResinMoisture_ppm : REAL; (* In-line NIR residual PET resin granule moisture content [ppm] *)

    (* --- Electric Servo Screw Plasticizing Drive Transducers --- *)
    fRaw_ScrewDriveCurrent_A : REAL; (* Plasticizing servo drive motor stator continuous current [A] *)
    fRaw_ScrewDriveSpeed_rpm : REAL; (* Plasticizing servo motor resolver speed feedback [rpm] *)
    fRaw_ScrewDriveTorque_Nm : REAL; (* Plasticizing servo motor air-gap torque feedback [Nm] *)
    fRaw_ScrewDriveTemp_degC : REAL; (* Plasticizing servo motor winding embedded RTD temperature [deg C] *)

    (* --- Recipe & Operational Clamping Setpoints --- *)
    fSet_ClampTonnage_kN : REAL; (* Target clamp lockup tonnage setpoint [kN] *)
    fSet_MoldOpenStroke_mm : REAL; (* Target mold opening daylight stroke setpoint [mm] *)
    fSet_MoldProtectPress_bar : REAL; (* Dynamic low-pressure mold protection force limit [bar] *)
    fSet_MoldProtectTime_ms : REAL; (* Dynamic low-pressure mold protection dwell time threshold [ms] *)
    fSet_MoldCloseFastSpeed_mms : REAL; (* Mold close high-speed traverse velocity setpoint [mm/s] *)
    fSet_MoldOpenFastSpeed_mms : REAL; (* Mold open high-speed traverse velocity setpoint [mm/s] *)

    (* --- Recipe 5-Step Injection Velocity Profile Setpoints --- *)
    fSet_InjVel_Step1_mms : REAL; (* Injection velocity profile step 1 velocity setpoint [mm/s] *)
    fSet_InjPos_Step1_mm : REAL; (* Injection velocity profile step 1 changeover position [mm] *)
    fSet_InjVel_Step2_mms : REAL; (* Injection velocity profile step 2 velocity setpoint [mm/s] *)
    fSet_InjPos_Step2_mm : REAL; (* Injection velocity profile step 2 changeover position [mm] *)
    fSet_InjVel_Step3_mms : REAL; (* Injection velocity profile step 3 velocity setpoint [mm/s] *)
    fSet_InjPos_Step3_mm : REAL; (* Injection velocity profile step 3 changeover position [mm] *)
    fSet_InjVel_Step4_mms : REAL; (* Injection velocity profile step 4 velocity setpoint [mm/s] *)
    fSet_InjPos_Step4_mm : REAL; (* Injection velocity profile step 4 changeover position [mm] *)
    fSet_InjVel_Step5_mms : REAL; (* Injection velocity profile step 5 velocity setpoint [mm/s] *)
    fSet_InjPos_Step5_mm : REAL; (* Injection velocity profile step 5 changeover position [mm] *)

    (* --- Recipe 3-Step Holding Pressure Profile Setpoints --- *)
    fSet_HoldPress_Step1_bar : REAL; (* Holding pressure stage 1 target hydraulic pressure [bar] *)
    fSet_HoldTime_Step1_s : REAL; (* Holding pressure stage 1 dwell time duration [s] *)
    fSet_HoldPress_Step2_bar : REAL; (* Holding pressure stage 2 target hydraulic pressure [bar] *)
    fSet_HoldTime_Step2_s : REAL; (* Holding pressure stage 2 dwell time duration [s] *)
    fSet_HoldPress_Step3_bar : REAL; (* Holding pressure stage 3 target hydraulic pressure [bar] *)
    fSet_HoldTime_Step3_s : REAL; (* Holding pressure stage 3 dwell time duration [s] *)

    (* --- Recipe Dynamic V/P Switchover Configuration Setpoints --- *)
    nSet_VPSwitchoverMode : INT; (* Switchover mode: 1=Position, 2=HydPress, 3=CavPeakPress, 4=Deriv dP/dt [-] *)
    fSet_VP_Position_mm : REAL; (* V/P switchover linear screw position threshold [mm] *)
    fSet_VP_HydPress_bar : REAL; (* V/P switchover hydraulic cylinder pressure threshold [bar] *)
    fSet_VP_CavPress_bar : REAL; (* V/P switchover cavity peak pressure threshold [bar] *)
    fSet_VP_DerivThreshold_bar_per_s : REAL; (* V/P switchover pressure derivative dP/dt threshold [bar/s] *)
    fSet_VP_MaxInjectionTime_s : REAL; (* Maximum permissible injection fill duration before timeout trip [s] *)

    (* --- Recipe Plasticizing, Dosing & Cooling Setpoints --- *)
    fSet_ShotSize_mm : REAL; (* Target plasticizing screw recovery dosing stroke [mm] *)
    fSet_PlasticizingSpeed_rpm : REAL; (* Target electric screw plasticizing speed setpoint [rpm] *)
    fSet_DosingBackPress_bar : REAL; (* Target hydraulic proportional backpressure setpoint [bar] *)
    fSet_SuckbackPos_mm : REAL; (* Post-dosing decompression suck-back stroke setpoint [mm] *)
    fSet_CoolingTime_s : REAL; (* In-mold chilled water preform cooling dwell duration [s] *)
    fSet_RobotTakeoutDwell_s : REAL; (* Robot take-out head in-mold vacuum lock dwell duration [s] *)

    (* --- Hot Runner & Barrel Recipe Temperature Setpoints --- *)
    aSet_HRZoneTemp_degC : ARRAY[1..12] OF REAL; (* Target temperature setpoints for 12 hot runner zones [deg C] *)
    aSet_BarrelTemp_degC : ARRAY[1..8] OF REAL; (* Target temperature setpoints for 8 barrel ceramic heating zones [deg C] *)

    (* --- ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Inputs --- *)
    bRaw_SafetyGateFront_ChA : BOOL; (* Operator front safety gate interlock limit switch Channel A [-] *)
    bRaw_SafetyGateFront_ChB : BOOL; (* Operator front safety gate interlock limit switch Channel B [-] *)
    bRaw_SafetyGateRear_ChA : BOOL; (* Non-operator rear safety gate interlock switch Channel A [-] *)
    bRaw_SafetyGateRear_ChB : BOOL; (* Non-operator rear safety gate interlock switch Channel B [-] *)
    bRaw_DropBarJammer_Engaged_ChA : BOOL; (* Mechanical safety drop-bar engaged proximity switch Channel A [-] *)
    bRaw_DropBarJammer_Engaged_ChB : BOOL; (* Mechanical safety drop-bar engaged proximity switch Channel B [-] *)
    bRaw_SafetyDumpValve_EDM : BOOL; (* Emergency hydraulic safety dump valve spool LVDT feedback (EDM) [-] *)
    bRaw_EStop_ChA : BOOL; (* Main operator control console Emergency Stop contact Channel A [-] *)
    bRaw_EStop_ChB : BOOL; (* Main operator control console Emergency Stop contact Channel B [-] *)
    bRaw_RobotSafetyInterlock : BOOL; (* Side-entry robot safe parking boundary interlocking signal [-] *)
END_VAR

VAR_OUTPUT
    (* --- Electro-Hydraulic & Servo Motion Actuator Commands --- *)
    fOut_MoogServoInjValve_Pct : REAL; (* Moog proportional servo injection valve command [-100.0..+100.0 %] [%] *)
    fOut_ProportionalBackPress_Pct : REAL; (* Plasticizing proportional backpressure valve command [0.0..100.0 %] [%] *)
    fOut_ClampFastTraverseValve_Pct : REAL; (* Clamp fast traverse proportional direction valve command [%] *)
    fOut_ClampLockupValve_Pct : REAL; (* Clamp high-pressure lockup cartridge valve command [%] *)
    fOut_CarriageCylValve_Pct : REAL; (* Injection carriage cylinder proportional motion valve command [%] *)
    fOut_ScrewSpeedCmd_rpm : REAL; (* Electric servo screw drive rotational speed setpoint [rpm] *)
    fOut_ScrewTorqueLimit_Nm : REAL; (* Electric servo screw drive torque limit command [Nm] *)

    (* --- Thermal Duty Cycle Outputs (Hot Runner & Barrel SSRs) --- *)
    aOut_HRHeater_PWM : ARRAY[1..12] OF REAL; (* 12-Zone Hot runner thyristor PWM heater duty cycles [0.0..100.0 %] [%] *)
    aOut_BarrelHeater_PWM : ARRAY[1..8] OF REAL; (* 8-Zone Barrel ceramic band heater PWM duty cycles [0.0..100.0 %] [%] *)

    (* --- Side-Entry Take-Out Robot & Ejection Pneumatic Outputs --- *)
    bOut_RobotTriggerTakeout : BOOL; (* Euromap 67 / SPI side-entry robot motion start trigger [-] *)
    bOut_RobotPermitEnter : BOOL; (* Safe mold opening daylight reached, robot mold enter permitted [-] *)
    bOut_EjectorAirBlow_Sol : BOOL; (* Preform ejection multi-cavity high-pressure core air blow solenoid [-] *)
    bOut_StripperPlateForward : BOOL; (* Preform mechanical stripper plate forward hydraulic solenoid [-] *)
    bOut_RobotVacuumSol : BOOL; (* Robot take-out head vacuum generation valve solenoid [-] *)
    bOut_RobotCoolingAirSol : BOOL; (* Robot internal post-cooling tube air purge blow solenoid [-] *)

    (* --- Safety Instrumented System (SIS / SIF) Interlock Actuators --- *)
    bOut_SafetyDumpValve_Energize : BOOL; (* Main hydraulic safety block dump valve pilot energize solenoid [-] *)
    bOut_DropBarRelease_Sol : BOOL; (* Gravity mechanical drop-bar jammer electromagnetic release solenoid [-] *)
    bOut_ServoDriveSTO_Active : BOOL; (* Electric screw servo drive Safe Torque Off relay de-energized [-] *)
    bOut_HeaterMainContactorTrip : BOOL; (* 3-Phase heater power main shunt trip breaker contactor [-] *)

    (* --- Dynamic V/P Switchover & Injection Metrology Telemetry --- *)
    bOut_VPSwitchoverOccurred : BOOL; (* High-speed V/P transfer event latch trigger [-] *)
    fOut_ActualVP_Position_mm : REAL; (* Actual captured screw position at exact V/P switchover event [mm] *)
    fOut_ActualVP_HydPress_bar : REAL; (* Actual captured hydraulic pressure at exact V/P switchover event [bar] *)
    fOut_ActualVP_CavPress_bar : REAL; (* Actual captured mean cavity pressure at exact V/P switchover event [bar] *)
    fOut_ActualCushionPos_mm : REAL; (* Final residual melt cushion position at end of holding phase [mm] *)
    fOut_ActualCycleTime_s : REAL; (* Total elapsed dry/wet machine cycle time for preceding shot [s] *)
    fOut_ActualFillTime_s : REAL; (* Measured injection high-speed fill time to V/P transfer [s] *)
    fOut_ActualPlasticizingTime_s : REAL; (* Measured screw melt recovery and dosing duration [s] *)
    fOut_PeakInjHydPress_bar : REAL; (* Maximum peak hydraulic injection pressure registered during fill [bar] *)
    fOut_PeakCavityPress_bar : REAL; (* Maximum peak cavity pressure registered across 96 cavities [bar] *)

    (* --- PackML Machine State & Operational Sub-Phase --- *)
    ePackMLState : INT; (* Current active PackML deterministic machine state code [-] *)
    sPackMLState_Desc : STRING[32]; (* Current PackML machine state descriptive name [-] *)
    nInjectionMoldingPhase : INT; (* Current injection molding machine operational sub-phase (1 to 12) [-] *)

    (* --- 32-Bit Bitfield Telemetry & Diagnostics Registers --- *)
    dwStatusWord1 : DWORD; (* Industrial telemetry 32-bit status register 1 (FSM & Clamp) [-] *)
    dwStatusWord2 : DWORD; (* Industrial telemetry 32-bit status register 2 (Carriage & Injection) [-] *)
    dwStatusWord3 : DWORD; (* Industrial telemetry 32-bit status register 3 (Plast, Robot, TMR) [-] *)
    dwStatusWord4 : DWORD; (* Industrial telemetry 32-bit status register 4 (Hot Runner & Cooling) [-] *)
    dwAlarmWord1 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 1 (Hydraulic & Pressure) [-] *)
    dwAlarmWord2 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 2 (Thermal & Hot Runner) [-] *)
    dwAlarmWord3 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 3 (Kinematic & Platen Tilt) [-] *)
    dwAlarmWord4 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 4 (Cavity & Mold Protection) [-] *)
    dwAlarmWord5 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 5 (Robot & Demolding) [-] *)
    dwAlarmWord6 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 6 (Safety & Interlocks) [-] *)
    dwAlarmWord7 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 7 (Auxiliary & Chiller) [-] *)
    dwAlarmWord8 : DWORD; (* ISA-18.2 multi-tier 32-bit alarm word 8 (SPC & Quality Rejection) [-] *)

    (* --- Multi-Cavity Balance & Statistical Process Control (SPC) Outputs --- *)
    fOut_CavityBalanceIndex_Pct : REAL; (* 96-Cavity pressure distribution balance index [%] *)
    fOut_CavityPressMin_bar : REAL; (* Minimum cavity peak pressure among 96 cavities [bar] *)
    fOut_CavityPressMax_bar : REAL; (* Maximum cavity peak pressure among 96 cavities [bar] *)
    fOut_CavityPressMean_bar : REAL; (* Arithmetic mean cavity peak pressure among 96 cavities [bar] *)
    fOut_CavityPressStdDev_bar : REAL; (* Standard deviation of cavity peak pressures among 96 cavities [bar] *)
    fOut_PartWeightMean_g : REAL; (* Rolling 50-shot statistical mean preform weight [g] *)
    fOut_PartWeightStdDev_g : REAL; (* Rolling 50-shot statistical standard deviation preform weight [g] *)
    fOut_PartWeightCp : REAL; (* Rolling 50-shot process capability potential index Cp [-] *)
    fOut_PartWeightCpk : REAL; (* Rolling 50-shot process capability performance index Cpk [-] *)
    fOut_MachineOEE_Pct : REAL; (* Real-time calculated Overall Equipment Effectiveness [%] *)
    nTotalShotCounter : DINT; (* Machine lifetime total injection shot counter [-] *)
    nGoodShotCounter : DINT; (* Total consecutive accepted quality shot counter [-] *)
    nScrapShotCounter : DINT; (* Total rejected scrap shot counter [-] *)
END_VAR

VAR
    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: 2oo3 TRIPLE MODULAR REDUNDANCY DATA STRUCTURES                            *)
    (* ==================================================================================================== *)
    (* 2oo3 Sensor Triad 1: Hydraulic Injection Pressure [bar] *)
    fVoted_InjCylPress_bar : REAL; (* Voted hydraulic injection cylinder pressure [bar] *)
    fTMR_DiffAB_InjPress_bar : REAL; (* Injection pressure absolute difference Channel A to B [bar] *)
    fTMR_DiffBC_InjPress_bar : REAL; (* Injection pressure absolute difference Channel B to C [bar] *)
    fTMR_DiffCA_InjPress_bar : REAL; (* Injection pressure absolute difference Channel C to A [bar] *)
    bTMR_MatchAB_InjPress : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_InjPress : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_InjPress : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_InjPress : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_InjPress : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_InjPress : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_InjPress : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_InjPress : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_InjPress : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_InjPress : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)

    (* 2oo3 Sensor Triad 2: Injection Screw Linear Position [mm] *)
    fVoted_ScrewPos_mm : REAL; (* Voted injection screw linear position [mm] *)
    fTMR_DiffAB_ScrewPos_mm : REAL; (* Screw position absolute difference Channel A to B [mm] *)
    fTMR_DiffBC_ScrewPos_mm : REAL; (* Screw position absolute difference Channel B to C [mm] *)
    fTMR_DiffCA_ScrewPos_mm : REAL; (* Screw position absolute difference Channel C to A [mm] *)
    bTMR_MatchAB_ScrewPos : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_ScrewPos : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_ScrewPos : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_ScrewPos : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_ScrewPos : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_ScrewPos : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_ScrewPos : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_ScrewPos : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_ScrewPos : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_ScrewPos : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)

    (* 2oo3 Sensor Triad 3: Hydraulic Clamp Locking Pressure [bar] *)
    fVoted_ClampPress_bar : REAL; (* Voted hydraulic clamp locking cylinder pressure [bar] *)
    fTMR_DiffAB_ClampPress_bar : REAL; (* Clamp pressure absolute difference Channel A to B [bar] *)
    fTMR_DiffBC_ClampPress_bar : REAL; (* Clamp pressure absolute difference Channel B to C [bar] *)
    fTMR_DiffCA_ClampPress_bar : REAL; (* Clamp pressure absolute difference Channel C to A [bar] *)
    bTMR_MatchAB_ClampPress : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_ClampPress : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_ClampPress : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_ClampPress : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_ClampPress : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_ClampPress : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_ClampPress : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_ClampPress : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_ClampPress : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_ClampPress : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)

    (* 2oo3 Sensor Triad 4: Hot Runner Master Manifold RTD [deg C] *)
    fVoted_HRMasterTemp_degC : REAL; (* Voted hot runner master manifold temperature [deg C] *)
    fTMR_DiffAB_HRTemp_degC : REAL; (* Hot runner master temperature difference Channel A to B [deg C] *)
    fTMR_DiffBC_HRTemp_degC : REAL; (* Hot runner master temperature difference Channel B to C [deg C] *)
    fTMR_DiffCA_HRTemp_degC : REAL; (* Hot runner master temperature difference Channel C to A [deg C] *)
    bTMR_MatchAB_HRTemp : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_HRTemp : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_HRTemp : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_HRTemp : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_HRTemp : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_HRTemp : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_HRTemp : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_HRTemp : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_HRTemp : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_HRTemp : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)

    (* 2oo3 Sensor Triads 5 to 8: Tie-Bars 1 to 4 Strain Load Cells [kN] *)
    fVoted_TieBar1_Strain_kN : REAL; (* Voted Tie-Bar 1 strain load cell value [kN] *)
    fTMR_DiffAB_TB1_kN : REAL; (* Tie-Bar 1 strain difference Channel A to B [kN] *)
    fTMR_DiffBC_TB1_kN : REAL; (* Tie-Bar 1 strain difference Channel B to C [kN] *)
    fTMR_DiffCA_TB1_kN : REAL; (* Tie-Bar 1 strain difference Channel C to A [kN] *)
    bTMR_MatchAB_TB1 : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_TB1 : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_TB1 : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_TB1 : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_TB1 : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_TB1 : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_TB1 : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_TB1 : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_TB1 : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_TB1 : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)
    fVoted_TieBar2_Strain_kN : REAL; (* Voted Tie-Bar 2 strain load cell value [kN] *)
    fTMR_DiffAB_TB2_kN : REAL; (* Tie-Bar 2 strain difference Channel A to B [kN] *)
    fTMR_DiffBC_TB2_kN : REAL; (* Tie-Bar 2 strain difference Channel B to C [kN] *)
    fTMR_DiffCA_TB2_kN : REAL; (* Tie-Bar 2 strain difference Channel C to A [kN] *)
    bTMR_MatchAB_TB2 : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_TB2 : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_TB2 : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_TB2 : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_TB2 : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_TB2 : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_TB2 : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_TB2 : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_TB2 : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_TB2 : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)
    fVoted_TieBar3_Strain_kN : REAL; (* Voted Tie-Bar 3 strain load cell value [kN] *)
    fTMR_DiffAB_TB3_kN : REAL; (* Tie-Bar 3 strain difference Channel A to B [kN] *)
    fTMR_DiffBC_TB3_kN : REAL; (* Tie-Bar 3 strain difference Channel B to C [kN] *)
    fTMR_DiffCA_TB3_kN : REAL; (* Tie-Bar 3 strain difference Channel C to A [kN] *)
    bTMR_MatchAB_TB3 : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_TB3 : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_TB3 : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_TB3 : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_TB3 : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_TB3 : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_TB3 : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_TB3 : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_TB3 : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_TB3 : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)
    fVoted_TieBar4_Strain_kN : REAL; (* Voted Tie-Bar 4 strain load cell value [kN] *)
    fTMR_DiffAB_TB4_kN : REAL; (* Tie-Bar 4 strain difference Channel A to B [kN] *)
    fTMR_DiffBC_TB4_kN : REAL; (* Tie-Bar 4 strain difference Channel B to C [kN] *)
    fTMR_DiffCA_TB4_kN : REAL; (* Tie-Bar 4 strain difference Channel C to A [kN] *)
    bTMR_MatchAB_TB4 : BOOL; (* Channel A and B within tolerance agreement flag [-] *)
    bTMR_MatchBC_TB4 : BOOL; (* Channel B and C within tolerance agreement flag [-] *)
    bTMR_MatchCA_TB4 : BOOL; (* Channel C and A within tolerance agreement flag [-] *)
    bTMR_FaultChA_TB4 : BOOL; (* Sensor Channel A latched discrepancy failure flag [-] *)
    bTMR_FaultChB_TB4 : BOOL; (* Sensor Channel B latched discrepancy failure flag [-] *)
    bTMR_FaultChC_TB4 : BOOL; (* Sensor Channel C latched discrepancy failure flag [-] *)
    bTMR_Degraded_TB4 : BOOL; (* TMR degraded into 2oo2 or 1oo2 failover mode flag [-] *)
    tTMR_TimerAB_TB4 : TON; (* Discrepancy debounce timer for Channel A-B mismatch [-] *)
    tTMR_TimerBC_TB4 : TON; (* Discrepancy debounce timer for Channel B-C mismatch [-] *)
    tTMR_TimerCA_TB4 : TON; (* Discrepancy debounce timer for Channel C-A mismatch [-] *)

    fTotalClampingForce_kN : REAL; (* Total measured clamping tonnage summed across 4 tie-bars [kN] *)
    fPlatenTiltMax_kN : REAL; (* Maximum diagonal load asymmetry between tie-bars [kN] *)

    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: 8x8 CYBER-PHYSICAL STATE-SPACE & NON-NEWTONIAN OBSERVER                   *)
    (* ==================================================================================================== *)
    (* State Vector x: [z_screw, v_inj, P_hyd, P_melt, P_cav, x_front, h_skin, T_HR] *)
    aState_x : ARRAY[1..8] OF REAL; (* Discrete state vector at step k *)
    aState_x_next : ARRAY[1..8] OF REAL; (* Discrete state vector predicted at step k+1 *)
    aState_x_est : ARRAY[1..8] OF REAL; (* State vector after Kalman innovation correction *)
    aControl_u : ARRAY[1..4] OF REAL; (* Control vector: [u_moog_inj, u_servo_rpm, u_backpress, u_hr_pwr] *)
    aMeas_y : ARRAY[1..5] OF REAL; (* Measurement vector: [z_screw, v_inj, P_hyd, P_melt, P_cav_mean] *)
    aInnov_e : ARRAY[1..5] OF REAL; (* Innovation residual vector: y_meas - C * x *)

    (* Discrete State Space Matrices A (8x8), B (8x4), C (5x8), L (8x5) *)
    aMatrix_A : ARRAY[1..8, 1..8] OF REAL; (* Continuous-to-discrete system transition matrix A *)
    aMatrix_B : ARRAY[1..8, 1..4] OF REAL; (* Continuous-to-discrete control input matrix B *)
    aMatrix_C : ARRAY[1..5, 1..8] OF REAL; (* Continuous-to-discrete measurement matrix C *)
    aMatrix_L : ARRAY[1..8, 1..5] OF REAL; (* Kalman-Bucy / Luenberger innovation gain matrix L *)

    (* Polymer Melt Rheology (Cross-WLF Model for PET Resin) *)
    fCrossWLF_D1 : REAL; (* Zero-shear viscosity coefficient D1 [Pa.s] *)
    fCrossWLF_D2 : REAL; (* Glass transition temperature coefficient D2 [K] *)
    fCrossWLF_D3 : REAL; (* Pressure dependence coefficient D3 [K/Pa] *)
    fCrossWLF_A1 : REAL; (* WLF temperature shift coefficient A1 [-] *)
    fCrossWLF_A2 : REAL; (* WLF temperature shift coefficient A2 [K] *)
    fCrossWLF_TauStar : REAL; (* Critical shear stress transition parameter tau* [Pa] *)
    fCrossWLF_n : REAL; (* Non-Newtonian power-law shear thinning exponent n [-] *)
    fCalc_MeltShearRate_inv_s : REAL; (* Calculated apparent shear rate in runner nozzle orifice [1/s] *)
    fCalc_ZeroShearVisc_Pa_s : REAL; (* Calculated temperature/pressure dependent zero-shear viscosity eta_0 [Pa.s] *)
    fCalc_EffectiveVisc_Pa_s : REAL; (* Calculated non-Newtonian effective melt viscosity eta [Pa.s] *)

    (* Compressible Tait Equation of State (PET Specific Volume p-v-T Model) *)
    fTait_b1m : REAL; (* Tait zero-pressure specific volume intercept b1m [m3/kg] *)
    fTait_b2m : REAL; (* Tait zero-pressure temperature coefficient b2m [m3/(kg.K)] *)
    fTait_b3m : REAL; (* Tait pressure sensitivity intercept b3m [Pa] *)
    fTait_b4m : REAL; (* Tait pressure sensitivity temperature coefficient b4m [1/K] *)
    fTait_C_Universal : REAL; (* Universal Tait logarithmic constant C = 0.0894 [-] *)
    fCalc_PolymerDensity_kg_m3 : REAL; (* Real-time calculated compressed PET polymer density [kg/m3] *)
    fCalc_SpecificVolume_cm3_g : REAL; (* Real-time calculated polymer specific volume [cm3/g] *)

    (* 1D Radial Fourier Heat Conduction: 16-Node Gate Freeze-Off Mesh *)
    aGateNodeTemp_degC : ARRAY[1..16] OF REAL; (* 16 radial temperature nodes across preform gate wall [deg C] *)
    fPET_ThermalConductivity_W_mK : REAL; (* PET thermal conductivity k = 0.24 [W/(m.K)] *)
    fPET_SpecificHeat_J_kgK : REAL; (* PET specific heat capacity cp = 2150.0 [J/(kg.K)] *)
    fGateFreezeCoreTemp_degC : REAL; (* Preform gate centerline core residual temperature [deg C] *)
    bGateFreezeComplete : BOOL; (* Preform gate solid freeze-off state confirmed flag [-] *)

    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: RECEDING-HORIZON MPC (N=8) WITH PROJECTED GRADIENT DESCENT                 *)
    (* ==================================================================================================== *)
    aMPC_x_pred : ARRAY[0..8, 1..8] OF REAL; (* Forward predicted state trajectory over horizon N=8 *)
    aMPC_u_plan : ARRAY[0..7, 1..4] OF REAL; (* Forward planned control sequence over horizon N=8 *)
    aMPC_lambda : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate vector sequence over horizon N=8 *)
    aMPC_grad_u : ARRAY[0..7, 1..4] OF REAL; (* Cost function gradient with respect to control input u *)
    aMPC_x_ref : ARRAY[0..8, 1..8] OF REAL; (* Reference tracking trajectory across prediction horizon *)
    aMPC_Weight_Q : ARRAY[1..8] OF REAL; (* Diagonal state penalty matrix Q weights *)
    aMPC_Weight_R : ARRAY[1..4] OF REAL; (* Diagonal control effort penalty matrix R weights *)
    aMPC_Weight_P : ARRAY[1..8] OF REAL; (* Diagonal terminal state penalty matrix P weights *)
    fMPC_StepSize_Alpha : REAL; (* Projected gradient descent step size alpha *)
    fMPC_Cost_J : REAL; (* Total accumulated quadratic tracking cost J *)

    (* Dynamic V/P Switchover Real-Time Observer Variables *)
    fPrevInjHydPress_bar : REAL; (* Previous cycle hydraulic pressure for numerical differentiation [bar] *)
    fDerivInjHydPress_bar_s : REAL; (* Numerical derivative dP_hyd/dt [bar/s] *)
    bVP_PosTrigger : BOOL; (* V/P position threshold criteria satisfied [-] *)
    bVP_PressTrigger : BOOL; (* V/P hydraulic pressure threshold criteria satisfied [-] *)
    bVP_CavPeakTrigger : BOOL; (* V/P cavity peak pressure threshold criteria satisfied [-] *)
    bVP_DerivTrigger : BOOL; (* V/P pressure derivative dP/dt threshold criteria satisfied [-] *)
    tVP_FillTimer : TON; (* High-speed injection fill duration timer [-] *)

    (* 12-Zone Hot Runner Independent Closed-Loop PID Controllers *)
    fHR_PID_Err_1_degC : REAL; (* Hot Runner Zone 1 temperature error [deg C] *)
    fHR_PID_Integ_1 : REAL; (* Hot Runner Zone 1 integral error accumulator *)
    fHR_PID_Deriv_1 : REAL; (* Hot Runner Zone 1 filtered derivative term *)
    fHR_PID_PrevTemp_1 : REAL; (* Hot Runner Zone 1 previous temperature for derivative [deg C] *)
    fHR_PID_Out_1_Pct : REAL; (* Hot Runner Zone 1 raw PID output percentage [%] *)
    fHR_PID_Err_2_degC : REAL; (* Hot Runner Zone 2 temperature error [deg C] *)
    fHR_PID_Integ_2 : REAL; (* Hot Runner Zone 2 integral error accumulator *)
    fHR_PID_Deriv_2 : REAL; (* Hot Runner Zone 2 filtered derivative term *)
    fHR_PID_PrevTemp_2 : REAL; (* Hot Runner Zone 2 previous temperature for derivative [deg C] *)
    fHR_PID_Out_2_Pct : REAL; (* Hot Runner Zone 2 raw PID output percentage [%] *)
    fHR_PID_Err_3_degC : REAL; (* Hot Runner Zone 3 temperature error [deg C] *)
    fHR_PID_Integ_3 : REAL; (* Hot Runner Zone 3 integral error accumulator *)
    fHR_PID_Deriv_3 : REAL; (* Hot Runner Zone 3 filtered derivative term *)
    fHR_PID_PrevTemp_3 : REAL; (* Hot Runner Zone 3 previous temperature for derivative [deg C] *)
    fHR_PID_Out_3_Pct : REAL; (* Hot Runner Zone 3 raw PID output percentage [%] *)
    fHR_PID_Err_4_degC : REAL; (* Hot Runner Zone 4 temperature error [deg C] *)
    fHR_PID_Integ_4 : REAL; (* Hot Runner Zone 4 integral error accumulator *)
    fHR_PID_Deriv_4 : REAL; (* Hot Runner Zone 4 filtered derivative term *)
    fHR_PID_PrevTemp_4 : REAL; (* Hot Runner Zone 4 previous temperature for derivative [deg C] *)
    fHR_PID_Out_4_Pct : REAL; (* Hot Runner Zone 4 raw PID output percentage [%] *)
    fHR_PID_Err_5_degC : REAL; (* Hot Runner Zone 5 temperature error [deg C] *)
    fHR_PID_Integ_5 : REAL; (* Hot Runner Zone 5 integral error accumulator *)
    fHR_PID_Deriv_5 : REAL; (* Hot Runner Zone 5 filtered derivative term *)
    fHR_PID_PrevTemp_5 : REAL; (* Hot Runner Zone 5 previous temperature for derivative [deg C] *)
    fHR_PID_Out_5_Pct : REAL; (* Hot Runner Zone 5 raw PID output percentage [%] *)
    fHR_PID_Err_6_degC : REAL; (* Hot Runner Zone 6 temperature error [deg C] *)
    fHR_PID_Integ_6 : REAL; (* Hot Runner Zone 6 integral error accumulator *)
    fHR_PID_Deriv_6 : REAL; (* Hot Runner Zone 6 filtered derivative term *)
    fHR_PID_PrevTemp_6 : REAL; (* Hot Runner Zone 6 previous temperature for derivative [deg C] *)
    fHR_PID_Out_6_Pct : REAL; (* Hot Runner Zone 6 raw PID output percentage [%] *)
    fHR_PID_Err_7_degC : REAL; (* Hot Runner Zone 7 temperature error [deg C] *)
    fHR_PID_Integ_7 : REAL; (* Hot Runner Zone 7 integral error accumulator *)
    fHR_PID_Deriv_7 : REAL; (* Hot Runner Zone 7 filtered derivative term *)
    fHR_PID_PrevTemp_7 : REAL; (* Hot Runner Zone 7 previous temperature for derivative [deg C] *)
    fHR_PID_Out_7_Pct : REAL; (* Hot Runner Zone 7 raw PID output percentage [%] *)
    fHR_PID_Err_8_degC : REAL; (* Hot Runner Zone 8 temperature error [deg C] *)
    fHR_PID_Integ_8 : REAL; (* Hot Runner Zone 8 integral error accumulator *)
    fHR_PID_Deriv_8 : REAL; (* Hot Runner Zone 8 filtered derivative term *)
    fHR_PID_PrevTemp_8 : REAL; (* Hot Runner Zone 8 previous temperature for derivative [deg C] *)
    fHR_PID_Out_8_Pct : REAL; (* Hot Runner Zone 8 raw PID output percentage [%] *)
    fHR_PID_Err_9_degC : REAL; (* Hot Runner Zone 9 temperature error [deg C] *)
    fHR_PID_Integ_9 : REAL; (* Hot Runner Zone 9 integral error accumulator *)
    fHR_PID_Deriv_9 : REAL; (* Hot Runner Zone 9 filtered derivative term *)
    fHR_PID_PrevTemp_9 : REAL; (* Hot Runner Zone 9 previous temperature for derivative [deg C] *)
    fHR_PID_Out_9_Pct : REAL; (* Hot Runner Zone 9 raw PID output percentage [%] *)
    fHR_PID_Err_10_degC : REAL; (* Hot Runner Zone 10 temperature error [deg C] *)
    fHR_PID_Integ_10 : REAL; (* Hot Runner Zone 10 integral error accumulator *)
    fHR_PID_Deriv_10 : REAL; (* Hot Runner Zone 10 filtered derivative term *)
    fHR_PID_PrevTemp_10 : REAL; (* Hot Runner Zone 10 previous temperature for derivative [deg C] *)
    fHR_PID_Out_10_Pct : REAL; (* Hot Runner Zone 10 raw PID output percentage [%] *)
    fHR_PID_Err_11_degC : REAL; (* Hot Runner Zone 11 temperature error [deg C] *)
    fHR_PID_Integ_11 : REAL; (* Hot Runner Zone 11 integral error accumulator *)
    fHR_PID_Deriv_11 : REAL; (* Hot Runner Zone 11 filtered derivative term *)
    fHR_PID_PrevTemp_11 : REAL; (* Hot Runner Zone 11 previous temperature for derivative [deg C] *)
    fHR_PID_Out_11_Pct : REAL; (* Hot Runner Zone 11 raw PID output percentage [%] *)
    fHR_PID_Err_12_degC : REAL; (* Hot Runner Zone 12 temperature error [deg C] *)
    fHR_PID_Integ_12 : REAL; (* Hot Runner Zone 12 integral error accumulator *)
    fHR_PID_Deriv_12 : REAL; (* Hot Runner Zone 12 filtered derivative term *)
    fHR_PID_PrevTemp_12 : REAL; (* Hot Runner Zone 12 previous temperature for derivative [deg C] *)
    fHR_PID_Out_12_Pct : REAL; (* Hot Runner Zone 12 raw PID output percentage [%] *)

    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: DETERMINISTIC PACKML FSM & 12 INJECTION PHASES                             *)
    (* ==================================================================================================== *)
    tPackML_StateDwell : TON; (* PackML state minimum dwell timer [-] *)
    tPhase_DwellTimer : TON; (* Operational injection molding sub-phase dwell timer [-] *)
    tCoolingDwellTimer : TON; (* Preform in-mold chilled water cooling dwell timer [-] *)
    tRobotTakeoutTimer : TON; (* Side-entry robot take-out head dwell timer [-] *)
    nActiveInjVelStep : INT; (* Active step index in 5-step injection velocity profile (1 to 5) [-] *)
    nActiveHoldPressStep : INT; (* Active step index in 3-step holding pressure profile (1 to 3) [-] *)
    fCycleTimer_Current_s : REAL; (* Running timer for active machine shot cycle [s] *)
    bCycleCompletePulse : BOOL; (* Single-scan pulse signaling successful cycle completion [-] *)

    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: ANSI/ISA-18.2 MULTI-TIER ALARMS & DEBOUNCERS                              *)
    (* ==================================================================================================== *)
    tAlarm_InjPressHH : TON; (* Debounce timer: Hydraulic injection peak pressure High-High overload [-] *)
    tAlarm_CushionLL : TON; (* Debounce timer: Residual cushion position Low-Low deficit [-] *)
    tAlarm_VPTimeout : TON; (* Debounce timer: Injection V/P transfer timeout exceeded [-] *)
    tAlarm_HRThermalRunaway : TON; (* Debounce timer: Hot runner zone temperature High-High runaway [-] *)
    tAlarm_TieBarTilt : TON; (* Debounce timer: Tie-bar differential platen parallelism tilt [-] *)
    tAlarm_MoldObstruction : TON; (* Debounce timer: Dynamic low-pressure mold protection obstruction [-] *)
    tAlarm_ChilledWaterHH : TON; (* Debounce timer: Mold chilled water temperature High-High [-] *)
    tAlarm_ResinMoistureHH : TON; (* Debounce timer: Residual resin moisture content High-High [-] *)
    tAlarm_FeedThroatHH : TON; (* Debounce timer: Extruder feed throat temperature High-High [-] *)
    tAlarm_AccumPressLL : TON; (* Debounce timer: Injection accumulator nitrogen charge Low-Low [-] *)
    tAlarm_RobotVacuumFail : TON; (* Debounce timer: Side-entry robot take-out vacuum drop failure [-] *)
    tAlarm_CavityImbalance : TON; (* Debounce timer: 96-Cavity pressure distribution severe imbalance [-] *)

    (* Latched Alarm Status Flags *)
    bAlarmTrip_InjPressHH : BOOL; (* Latched trip flag: Hydraulic injection peak pressure HH [-] *)
    bAlarmTrip_CushionLL : BOOL; (* Latched trip flag: Residual cushion deficit LL [-] *)
    bAlarmTrip_VPTimeout : BOOL; (* Latched trip flag: Injection V/P transfer timeout [-] *)
    bAlarmTrip_HRThermalRunaway : BOOL; (* Latched trip flag: Hot runner zone thermal runaway [-] *)
    bAlarmTrip_TieBarTilt : BOOL; (* Latched trip flag: Platen parallelism tilt error [-] *)
    bAlarmTrip_MoldObstruction : BOOL; (* Latched trip flag: Low-pressure mold protection obstruction [-] *)
    bAlarmTrip_ChilledWaterHH : BOOL; (* Latched trip flag: Chilled water temperature high [-] *)
    bAlarmTrip_ResinMoistureHH : BOOL; (* Latched trip flag: PET resin moisture content high [-] *)
    bAlarmTrip_FeedThroatHH : BOOL; (* Latched trip flag: Feed throat cooling temperature high [-] *)
    bAlarmTrip_AccumPressLL : BOOL; (* Latched trip flag: Accumulator hydraulic pressure low [-] *)
    bAlarmTrip_RobotVacuumFail : BOOL; (* Latched trip flag: Take-out robot vacuum failure [-] *)
    bAlarmTrip_CavityImbalance : BOOL; (* Latched trip flag: 96-Cavity pressure imbalance [-] *)

    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: ISO 13849-1 CAT 4 PL e SAFETY INTERLOCK LOGIC                             *)
    (* ==================================================================================================== *)
    bSafetyGateFront_OK : BOOL; (* Front operator safety gate dual-channel healthy flag [-] *)
    bSafetyGateRear_OK : BOOL; (* Rear non-operator safety gate dual-channel healthy flag [-] *)
    bDropBarJammer_OK : BOOL; (* Mechanical drop bar safety mechanism verified locked/clear [-] *)
    bSafetyDumpValve_OK : BOOL; (* Hydraulic dump valve spool feedback verified de-energized [-] *)
    bEStopCircuit_OK : BOOL; (* Emergency stop dual-channel contacts closed healthy flag [-] *)
    bSafetyCircuitHealthy : BOOL; (* Overall machine safety instrumented function permissive [-] *)
    tSafety_DiscrepancyFrontGate : TON; (* Discrepancy timer for front gate ChA/ChB cross-monitoring [-] *)
    tSafety_DiscrepancyRearGate : TON; (* Discrepancy timer for rear gate ChA/ChB cross-monitoring [-] *)
    tSafety_DiscrepancyDropBar : TON; (* Discrepancy timer for drop bar ChA/ChB cross-monitoring [-] *)
    tSafety_DiscrepancyEStop : TON; (* Discrepancy timer for E-Stop ChA/ChB cross-monitoring [-] *)
    tSafety_DumpValveEDM_Timer : TON; (* EDM response timer for hydraulic safety dump valve spool [-] *)

    (* ==================================================================================================== *)
    (* INTERNAL STATE VARIABLES: 96-CAVITY PEAK PRESSURE SPC & CIRCULAR QUALITY BUFFERS                    *)
    (* ==================================================================================================== *)
    aCavityPeakPress_History : ARRAY[1..96] OF REAL; (* Captured peak cavity pressure for each cavity [bar] *)
    aQuality_WeightBuffer : ARRAY[0..49] OF REAL; (* Rolling circular buffer for preform part weight [g] *)
    aQuality_CushionBuffer : ARRAY[0..49] OF REAL; (* Rolling circular buffer for cushion position [mm] *)
    aQuality_CycleTimeBuffer : ARRAY[0..49] OF REAL; (* Rolling circular buffer for cycle time [s] *)
    aQuality_VP_PressBuffer : ARRAY[0..49] OF REAL; (* Rolling circular buffer for V/P transfer pressure [bar] *)
    nQuality_BufferIdx : INT; (* Circular buffer write pointer index (0 to 49) [-] *)
    nQuality_SampleCount : INT; (* Total accumulated valid sample count in buffer (up to 50) [-] *)
    fQuality_WeightSum : REAL; (* Rolling sum of part weights for statistical mean calculation [g] *)
    fQuality_WeightSumSq : REAL; (* Rolling sum of squared part weights for variance calculation [g^2] *)
    fQuality_CalculatedCpk : REAL; (* Process capability performance index Cpk [-] *)
    fQuality_WeightUSL_g : REAL; (* Preform part weight Upper Specification Limit = 19.20 [g] *)
    fQuality_WeightLSL_g : REAL; (* Preform part weight Lower Specification Limit = 18.80 [g] *)
    fQuality_WeightNominal_g : REAL; (* Preform part weight Nominal Target = 19.00 [g] *)
    nLoopIdx_Cavity : INT; (* Iteration loop variable for 96 cavities [-] *)
    nLoopIdx_Zone : INT; (* Iteration loop variable for 12 hot runner zones [-] *)
    nLoopIdx_Node : INT; (* Iteration loop variable for 16 gate thermal mesh nodes [-] *)
    nLoopIdx_MPC : INT; (* Iteration loop variable for MPC horizon steps [-] *)
    nLoopIdx_SPC : INT; (* Iteration loop variable for SPC circular buffers [-] *)
END_VAR


(*
 * ====================================================================================================================
 * PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
 * ====================================================================================================================
 * Exhaustive 2oo3 voting across 8 mission-critical sensor triads:
 *   1. Hydraulic Injection Cylinder Pressure Transmitters (P_hyd_A, B, C) [bar]
 *   2. Screw Linear Position Optical Scales (ScrewPos_A, B, C) [mm]
 *   3. Hydraulic Clamp Locking Pressure Transmitters (ClampPress_A, B, C) [bar]
 *   4. Hot Runner Master Manifold Pt100 RTDs (HRMasterTemp_A, B, C) [deg C]
 *   5. Tie-Bar 1 Top-Operator Strain Load Cell Triad (TB1_A, B, C) [kN]
 *   6. Tie-Bar 2 Top-Non-Operator Strain Load Cell Triad (TB2_A, B, C) [kN]
 *   7. Tie-Bar 3 Bottom-Operator Strain Load Cell Triad (TB3_A, B, C) [kN]
 *   8. Tie-Bar 4 Bottom-Non-Operator Strain Load Cell Triad (TB4_A, B, C) [kN]
 * Dynamic pairwise difference tracking, IEC TON discrepancy filtering, and bumpless failover
 * ====================================================================================================================
 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: HYDRAULIC INJECTION CYLINDER PRESSURE [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_InjPress_bar := ABS(fRaw_InjCylPress_A_bar - fRaw_InjCylPress_B_bar);
fTMR_DiffBC_InjPress_bar := ABS(fRaw_InjCylPress_B_bar - fRaw_InjCylPress_C_bar);
fTMR_DiffCA_InjPress_bar := ABS(fRaw_InjCylPress_C_bar - fRaw_InjCylPress_A_bar);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (15.0 [bar]) *)
bTMR_MatchAB_InjPress := (fTMR_DiffAB_InjPress_bar <= 15.0);
bTMR_MatchBC_InjPress := (fTMR_DiffBC_InjPress_bar <= 15.0);
bTMR_MatchCA_InjPress := (fTMR_DiffCA_InjPress_bar <= 15.0);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#40MS) to prevent transient noise tripping *)
tTMR_TimerAB_InjPress(IN := NOT bTMR_MatchAB_InjPress, PT := T#40MS);
tTMR_TimerBC_InjPress(IN := NOT bTMR_MatchBC_InjPress, PT := T#40MS);
tTMR_TimerCA_InjPress(IN := NOT bTMR_MatchCA_InjPress, PT := T#40MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_InjPress.Q AND tTMR_TimerCA_InjPress.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_InjPress := TRUE;
END_IF;
IF tTMR_TimerAB_InjPress.Q AND tTMR_TimerBC_InjPress.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_InjPress := TRUE;
END_IF;
IF tTMR_TimerBC_InjPress.Q AND tTMR_TimerCA_InjPress.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_InjPress := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_InjPress := FALSE;
    bTMR_FaultChB_InjPress := FALSE;
    bTMR_FaultChC_InjPress := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_InjPress) AND (NOT bTMR_FaultChB_InjPress) AND (NOT bTMR_FaultChC_InjPress) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_InjPress := FALSE;
    IF ((fRaw_InjCylPress_A_bar >= fRaw_InjCylPress_B_bar) AND (fRaw_InjCylPress_A_bar <= fRaw_InjCylPress_C_bar)) OR ((fRaw_InjCylPress_A_bar >= fRaw_InjCylPress_C_bar) AND (fRaw_InjCylPress_A_bar <= fRaw_InjCylPress_B_bar)) THEN
        fVoted_InjCylPress_bar := fRaw_InjCylPress_A_bar;
    ELSIF ((fRaw_InjCylPress_B_bar >= fRaw_InjCylPress_A_bar) AND (fRaw_InjCylPress_B_bar <= fRaw_InjCylPress_C_bar)) OR ((fRaw_InjCylPress_B_bar >= fRaw_InjCylPress_C_bar) AND (fRaw_InjCylPress_B_bar <= fRaw_InjCylPress_A_bar)) THEN
        fVoted_InjCylPress_bar := fRaw_InjCylPress_B_bar;
    ELSE
        fVoted_InjCylPress_bar := fRaw_InjCylPress_C_bar;
    END_IF;
ELSIF bTMR_FaultChA_InjPress AND (NOT bTMR_FaultChB_InjPress) AND (NOT bTMR_FaultChC_InjPress) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_InjPress := TRUE;
    fVoted_InjCylPress_bar := (fRaw_InjCylPress_B_bar + fRaw_InjCylPress_C_bar) / 2.0;
ELSIF bTMR_FaultChB_InjPress AND (NOT bTMR_FaultChA_InjPress) AND (NOT bTMR_FaultChC_InjPress) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_InjPress := TRUE;
    fVoted_InjCylPress_bar := (fRaw_InjCylPress_A_bar + fRaw_InjCylPress_C_bar) / 2.0;
ELSIF bTMR_FaultChC_InjPress AND (NOT bTMR_FaultChA_InjPress) AND (NOT bTMR_FaultChB_InjPress) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_InjPress := TRUE;
    fVoted_InjCylPress_bar := (fRaw_InjCylPress_A_bar + fRaw_InjCylPress_B_bar) / 2.0;
ELSIF bTMR_FaultChA_InjPress AND bTMR_FaultChB_InjPress AND (NOT bTMR_FaultChC_InjPress) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_InjPress := TRUE;
    fVoted_InjCylPress_bar := fRaw_InjCylPress_C_bar;
ELSIF bTMR_FaultChB_InjPress AND bTMR_FaultChC_InjPress AND (NOT bTMR_FaultChA_InjPress) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_InjPress := TRUE;
    fVoted_InjCylPress_bar := fRaw_InjCylPress_A_bar;
ELSIF bTMR_FaultChC_InjPress AND bTMR_FaultChA_InjPress AND (NOT bTMR_FaultChB_InjPress) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_InjPress := TRUE;
    fVoted_InjCylPress_bar := fRaw_InjCylPress_B_bar;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_InjPress := TRUE;
    (* Hold existing fVoted_InjCylPress_bar *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: SCREW LINEAR POSITION OPTICAL SCALE [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_ScrewPos_mm := ABS(fRaw_ScrewPos_A_mm - fRaw_ScrewPos_B_mm);
fTMR_DiffBC_ScrewPos_mm := ABS(fRaw_ScrewPos_B_mm - fRaw_ScrewPos_C_mm);
fTMR_DiffCA_ScrewPos_mm := ABS(fRaw_ScrewPos_C_mm - fRaw_ScrewPos_A_mm);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (0.50 [mm]) *)
bTMR_MatchAB_ScrewPos := (fTMR_DiffAB_ScrewPos_mm <= 0.50);
bTMR_MatchBC_ScrewPos := (fTMR_DiffBC_ScrewPos_mm <= 0.50);
bTMR_MatchCA_ScrewPos := (fTMR_DiffCA_ScrewPos_mm <= 0.50);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#30MS) to prevent transient noise tripping *)
tTMR_TimerAB_ScrewPos(IN := NOT bTMR_MatchAB_ScrewPos, PT := T#30MS);
tTMR_TimerBC_ScrewPos(IN := NOT bTMR_MatchBC_ScrewPos, PT := T#30MS);
tTMR_TimerCA_ScrewPos(IN := NOT bTMR_MatchCA_ScrewPos, PT := T#30MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_ScrewPos.Q AND tTMR_TimerCA_ScrewPos.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_ScrewPos := TRUE;
END_IF;
IF tTMR_TimerAB_ScrewPos.Q AND tTMR_TimerBC_ScrewPos.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_ScrewPos := TRUE;
END_IF;
IF tTMR_TimerBC_ScrewPos.Q AND tTMR_TimerCA_ScrewPos.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_ScrewPos := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_ScrewPos := FALSE;
    bTMR_FaultChB_ScrewPos := FALSE;
    bTMR_FaultChC_ScrewPos := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_ScrewPos) AND (NOT bTMR_FaultChB_ScrewPos) AND (NOT bTMR_FaultChC_ScrewPos) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_ScrewPos := FALSE;
    IF ((fRaw_ScrewPos_A_mm >= fRaw_ScrewPos_B_mm) AND (fRaw_ScrewPos_A_mm <= fRaw_ScrewPos_C_mm)) OR ((fRaw_ScrewPos_A_mm >= fRaw_ScrewPos_C_mm) AND (fRaw_ScrewPos_A_mm <= fRaw_ScrewPos_B_mm)) THEN
        fVoted_ScrewPos_mm := fRaw_ScrewPos_A_mm;
    ELSIF ((fRaw_ScrewPos_B_mm >= fRaw_ScrewPos_A_mm) AND (fRaw_ScrewPos_B_mm <= fRaw_ScrewPos_C_mm)) OR ((fRaw_ScrewPos_B_mm >= fRaw_ScrewPos_C_mm) AND (fRaw_ScrewPos_B_mm <= fRaw_ScrewPos_A_mm)) THEN
        fVoted_ScrewPos_mm := fRaw_ScrewPos_B_mm;
    ELSE
        fVoted_ScrewPos_mm := fRaw_ScrewPos_C_mm;
    END_IF;
ELSIF bTMR_FaultChA_ScrewPos AND (NOT bTMR_FaultChB_ScrewPos) AND (NOT bTMR_FaultChC_ScrewPos) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_ScrewPos := TRUE;
    fVoted_ScrewPos_mm := (fRaw_ScrewPos_B_mm + fRaw_ScrewPos_C_mm) / 2.0;
ELSIF bTMR_FaultChB_ScrewPos AND (NOT bTMR_FaultChA_ScrewPos) AND (NOT bTMR_FaultChC_ScrewPos) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_ScrewPos := TRUE;
    fVoted_ScrewPos_mm := (fRaw_ScrewPos_A_mm + fRaw_ScrewPos_C_mm) / 2.0;
ELSIF bTMR_FaultChC_ScrewPos AND (NOT bTMR_FaultChA_ScrewPos) AND (NOT bTMR_FaultChB_ScrewPos) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_ScrewPos := TRUE;
    fVoted_ScrewPos_mm := (fRaw_ScrewPos_A_mm + fRaw_ScrewPos_B_mm) / 2.0;
ELSIF bTMR_FaultChA_ScrewPos AND bTMR_FaultChB_ScrewPos AND (NOT bTMR_FaultChC_ScrewPos) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_ScrewPos := TRUE;
    fVoted_ScrewPos_mm := fRaw_ScrewPos_C_mm;
ELSIF bTMR_FaultChB_ScrewPos AND bTMR_FaultChC_ScrewPos AND (NOT bTMR_FaultChA_ScrewPos) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_ScrewPos := TRUE;
    fVoted_ScrewPos_mm := fRaw_ScrewPos_A_mm;
ELSIF bTMR_FaultChC_ScrewPos AND bTMR_FaultChA_ScrewPos AND (NOT bTMR_FaultChB_ScrewPos) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_ScrewPos := TRUE;
    fVoted_ScrewPos_mm := fRaw_ScrewPos_B_mm;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_ScrewPos := TRUE;
    (* Hold existing fVoted_ScrewPos_mm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: HYDRAULIC CLAMP LOCKING PRESSURE [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_ClampPress_bar := ABS(fRaw_ClampPress_A_bar - fRaw_ClampPress_B_bar);
fTMR_DiffBC_ClampPress_bar := ABS(fRaw_ClampPress_B_bar - fRaw_ClampPress_C_bar);
fTMR_DiffCA_ClampPress_bar := ABS(fRaw_ClampPress_C_bar - fRaw_ClampPress_A_bar);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (12.0 [bar]) *)
bTMR_MatchAB_ClampPress := (fTMR_DiffAB_ClampPress_bar <= 12.0);
bTMR_MatchBC_ClampPress := (fTMR_DiffBC_ClampPress_bar <= 12.0);
bTMR_MatchCA_ClampPress := (fTMR_DiffCA_ClampPress_bar <= 12.0);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#50MS) to prevent transient noise tripping *)
tTMR_TimerAB_ClampPress(IN := NOT bTMR_MatchAB_ClampPress, PT := T#50MS);
tTMR_TimerBC_ClampPress(IN := NOT bTMR_MatchBC_ClampPress, PT := T#50MS);
tTMR_TimerCA_ClampPress(IN := NOT bTMR_MatchCA_ClampPress, PT := T#50MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_ClampPress.Q AND tTMR_TimerCA_ClampPress.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_ClampPress := TRUE;
END_IF;
IF tTMR_TimerAB_ClampPress.Q AND tTMR_TimerBC_ClampPress.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_ClampPress := TRUE;
END_IF;
IF tTMR_TimerBC_ClampPress.Q AND tTMR_TimerCA_ClampPress.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_ClampPress := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_ClampPress := FALSE;
    bTMR_FaultChB_ClampPress := FALSE;
    bTMR_FaultChC_ClampPress := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_ClampPress) AND (NOT bTMR_FaultChB_ClampPress) AND (NOT bTMR_FaultChC_ClampPress) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_ClampPress := FALSE;
    IF ((fRaw_ClampPress_A_bar >= fRaw_ClampPress_B_bar) AND (fRaw_ClampPress_A_bar <= fRaw_ClampPress_C_bar)) OR ((fRaw_ClampPress_A_bar >= fRaw_ClampPress_C_bar) AND (fRaw_ClampPress_A_bar <= fRaw_ClampPress_B_bar)) THEN
        fVoted_ClampPress_bar := fRaw_ClampPress_A_bar;
    ELSIF ((fRaw_ClampPress_B_bar >= fRaw_ClampPress_A_bar) AND (fRaw_ClampPress_B_bar <= fRaw_ClampPress_C_bar)) OR ((fRaw_ClampPress_B_bar >= fRaw_ClampPress_C_bar) AND (fRaw_ClampPress_B_bar <= fRaw_ClampPress_A_bar)) THEN
        fVoted_ClampPress_bar := fRaw_ClampPress_B_bar;
    ELSE
        fVoted_ClampPress_bar := fRaw_ClampPress_C_bar;
    END_IF;
ELSIF bTMR_FaultChA_ClampPress AND (NOT bTMR_FaultChB_ClampPress) AND (NOT bTMR_FaultChC_ClampPress) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_ClampPress := TRUE;
    fVoted_ClampPress_bar := (fRaw_ClampPress_B_bar + fRaw_ClampPress_C_bar) / 2.0;
ELSIF bTMR_FaultChB_ClampPress AND (NOT bTMR_FaultChA_ClampPress) AND (NOT bTMR_FaultChC_ClampPress) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_ClampPress := TRUE;
    fVoted_ClampPress_bar := (fRaw_ClampPress_A_bar + fRaw_ClampPress_C_bar) / 2.0;
ELSIF bTMR_FaultChC_ClampPress AND (NOT bTMR_FaultChA_ClampPress) AND (NOT bTMR_FaultChB_ClampPress) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_ClampPress := TRUE;
    fVoted_ClampPress_bar := (fRaw_ClampPress_A_bar + fRaw_ClampPress_B_bar) / 2.0;
ELSIF bTMR_FaultChA_ClampPress AND bTMR_FaultChB_ClampPress AND (NOT bTMR_FaultChC_ClampPress) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_ClampPress := TRUE;
    fVoted_ClampPress_bar := fRaw_ClampPress_C_bar;
ELSIF bTMR_FaultChB_ClampPress AND bTMR_FaultChC_ClampPress AND (NOT bTMR_FaultChA_ClampPress) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_ClampPress := TRUE;
    fVoted_ClampPress_bar := fRaw_ClampPress_A_bar;
ELSIF bTMR_FaultChC_ClampPress AND bTMR_FaultChA_ClampPress AND (NOT bTMR_FaultChB_ClampPress) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_ClampPress := TRUE;
    fVoted_ClampPress_bar := fRaw_ClampPress_B_bar;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_ClampPress := TRUE;
    (* Hold existing fVoted_ClampPress_bar *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: HOT RUNNER MASTER MANIFOLD PT100 RTD [degC] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_HRTemp_degC := ABS(fRaw_HRMasterTemp_A_degC - fRaw_HRMasterTemp_B_degC);
fTMR_DiffBC_HRTemp_degC := ABS(fRaw_HRMasterTemp_B_degC - fRaw_HRMasterTemp_C_degC);
fTMR_DiffCA_HRTemp_degC := ABS(fRaw_HRMasterTemp_C_degC - fRaw_HRMasterTemp_A_degC);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (3.50 [degC]) *)
bTMR_MatchAB_HRTemp := (fTMR_DiffAB_HRTemp_degC <= 3.50);
bTMR_MatchBC_HRTemp := (fTMR_DiffBC_HRTemp_degC <= 3.50);
bTMR_MatchCA_HRTemp := (fTMR_DiffCA_HRTemp_degC <= 3.50);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#200MS) to prevent transient noise tripping *)
tTMR_TimerAB_HRTemp(IN := NOT bTMR_MatchAB_HRTemp, PT := T#200MS);
tTMR_TimerBC_HRTemp(IN := NOT bTMR_MatchBC_HRTemp, PT := T#200MS);
tTMR_TimerCA_HRTemp(IN := NOT bTMR_MatchCA_HRTemp, PT := T#200MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_HRTemp.Q AND tTMR_TimerCA_HRTemp.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_HRTemp := TRUE;
END_IF;
IF tTMR_TimerAB_HRTemp.Q AND tTMR_TimerBC_HRTemp.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_HRTemp := TRUE;
END_IF;
IF tTMR_TimerBC_HRTemp.Q AND tTMR_TimerCA_HRTemp.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_HRTemp := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_HRTemp := FALSE;
    bTMR_FaultChB_HRTemp := FALSE;
    bTMR_FaultChC_HRTemp := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_HRTemp) AND (NOT bTMR_FaultChB_HRTemp) AND (NOT bTMR_FaultChC_HRTemp) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_HRTemp := FALSE;
    IF ((fRaw_HRMasterTemp_A_degC >= fRaw_HRMasterTemp_B_degC) AND (fRaw_HRMasterTemp_A_degC <= fRaw_HRMasterTemp_C_degC)) OR ((fRaw_HRMasterTemp_A_degC >= fRaw_HRMasterTemp_C_degC) AND (fRaw_HRMasterTemp_A_degC <= fRaw_HRMasterTemp_B_degC)) THEN
        fVoted_HRMasterTemp_degC := fRaw_HRMasterTemp_A_degC;
    ELSIF ((fRaw_HRMasterTemp_B_degC >= fRaw_HRMasterTemp_A_degC) AND (fRaw_HRMasterTemp_B_degC <= fRaw_HRMasterTemp_C_degC)) OR ((fRaw_HRMasterTemp_B_degC >= fRaw_HRMasterTemp_C_degC) AND (fRaw_HRMasterTemp_B_degC <= fRaw_HRMasterTemp_A_degC)) THEN
        fVoted_HRMasterTemp_degC := fRaw_HRMasterTemp_B_degC;
    ELSE
        fVoted_HRMasterTemp_degC := fRaw_HRMasterTemp_C_degC;
    END_IF;
ELSIF bTMR_FaultChA_HRTemp AND (NOT bTMR_FaultChB_HRTemp) AND (NOT bTMR_FaultChC_HRTemp) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_HRTemp := TRUE;
    fVoted_HRMasterTemp_degC := (fRaw_HRMasterTemp_B_degC + fRaw_HRMasterTemp_C_degC) / 2.0;
ELSIF bTMR_FaultChB_HRTemp AND (NOT bTMR_FaultChA_HRTemp) AND (NOT bTMR_FaultChC_HRTemp) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_HRTemp := TRUE;
    fVoted_HRMasterTemp_degC := (fRaw_HRMasterTemp_A_degC + fRaw_HRMasterTemp_C_degC) / 2.0;
ELSIF bTMR_FaultChC_HRTemp AND (NOT bTMR_FaultChA_HRTemp) AND (NOT bTMR_FaultChB_HRTemp) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_HRTemp := TRUE;
    fVoted_HRMasterTemp_degC := (fRaw_HRMasterTemp_A_degC + fRaw_HRMasterTemp_B_degC) / 2.0;
ELSIF bTMR_FaultChA_HRTemp AND bTMR_FaultChB_HRTemp AND (NOT bTMR_FaultChC_HRTemp) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_HRTemp := TRUE;
    fVoted_HRMasterTemp_degC := fRaw_HRMasterTemp_C_degC;
ELSIF bTMR_FaultChB_HRTemp AND bTMR_FaultChC_HRTemp AND (NOT bTMR_FaultChA_HRTemp) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_HRTemp := TRUE;
    fVoted_HRMasterTemp_degC := fRaw_HRMasterTemp_A_degC;
ELSIF bTMR_FaultChC_HRTemp AND bTMR_FaultChA_HRTemp AND (NOT bTMR_FaultChB_HRTemp) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_HRTemp := TRUE;
    fVoted_HRMasterTemp_degC := fRaw_HRMasterTemp_B_degC;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_HRTemp := TRUE;
    (* Hold existing fVoted_HRMasterTemp_degC *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: TIE-BAR 1 STRAIN GAUGE LOAD CELL TRIAD [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_TB1_kN := ABS(fRaw_TieBar1_Strain_A_kN - fRaw_TieBar1_Strain_B_kN);
fTMR_DiffBC_TB1_kN := ABS(fRaw_TieBar1_Strain_B_kN - fRaw_TieBar1_Strain_C_kN);
fTMR_DiffCA_TB1_kN := ABS(fRaw_TieBar1_Strain_C_kN - fRaw_TieBar1_Strain_A_kN);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (40.0 [kN]) *)
bTMR_MatchAB_TB1 := (fTMR_DiffAB_TB1_kN <= 40.0);
bTMR_MatchBC_TB1 := (fTMR_DiffBC_TB1_kN <= 40.0);
bTMR_MatchCA_TB1 := (fTMR_DiffCA_TB1_kN <= 40.0);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#50MS) to prevent transient noise tripping *)
tTMR_TimerAB_TB1(IN := NOT bTMR_MatchAB_TB1, PT := T#50MS);
tTMR_TimerBC_TB1(IN := NOT bTMR_MatchBC_TB1, PT := T#50MS);
tTMR_TimerCA_TB1(IN := NOT bTMR_MatchCA_TB1, PT := T#50MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_TB1.Q AND tTMR_TimerCA_TB1.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_TB1 := TRUE;
END_IF;
IF tTMR_TimerAB_TB1.Q AND tTMR_TimerBC_TB1.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_TB1 := TRUE;
END_IF;
IF tTMR_TimerBC_TB1.Q AND tTMR_TimerCA_TB1.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_TB1 := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_TB1 := FALSE;
    bTMR_FaultChB_TB1 := FALSE;
    bTMR_FaultChC_TB1 := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_TB1) AND (NOT bTMR_FaultChB_TB1) AND (NOT bTMR_FaultChC_TB1) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_TB1 := FALSE;
    IF ((fRaw_TieBar1_Strain_A_kN >= fRaw_TieBar1_Strain_B_kN) AND (fRaw_TieBar1_Strain_A_kN <= fRaw_TieBar1_Strain_C_kN)) OR ((fRaw_TieBar1_Strain_A_kN >= fRaw_TieBar1_Strain_C_kN) AND (fRaw_TieBar1_Strain_A_kN <= fRaw_TieBar1_Strain_B_kN)) THEN
        fVoted_TieBar1_Strain_kN := fRaw_TieBar1_Strain_A_kN;
    ELSIF ((fRaw_TieBar1_Strain_B_kN >= fRaw_TieBar1_Strain_A_kN) AND (fRaw_TieBar1_Strain_B_kN <= fRaw_TieBar1_Strain_C_kN)) OR ((fRaw_TieBar1_Strain_B_kN >= fRaw_TieBar1_Strain_C_kN) AND (fRaw_TieBar1_Strain_B_kN <= fRaw_TieBar1_Strain_A_kN)) THEN
        fVoted_TieBar1_Strain_kN := fRaw_TieBar1_Strain_B_kN;
    ELSE
        fVoted_TieBar1_Strain_kN := fRaw_TieBar1_Strain_C_kN;
    END_IF;
ELSIF bTMR_FaultChA_TB1 AND (NOT bTMR_FaultChB_TB1) AND (NOT bTMR_FaultChC_TB1) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_TB1 := TRUE;
    fVoted_TieBar1_Strain_kN := (fRaw_TieBar1_Strain_B_kN + fRaw_TieBar1_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChB_TB1 AND (NOT bTMR_FaultChA_TB1) AND (NOT bTMR_FaultChC_TB1) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_TB1 := TRUE;
    fVoted_TieBar1_Strain_kN := (fRaw_TieBar1_Strain_A_kN + fRaw_TieBar1_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChC_TB1 AND (NOT bTMR_FaultChA_TB1) AND (NOT bTMR_FaultChB_TB1) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_TB1 := TRUE;
    fVoted_TieBar1_Strain_kN := (fRaw_TieBar1_Strain_A_kN + fRaw_TieBar1_Strain_B_kN) / 2.0;
ELSIF bTMR_FaultChA_TB1 AND bTMR_FaultChB_TB1 AND (NOT bTMR_FaultChC_TB1) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_TB1 := TRUE;
    fVoted_TieBar1_Strain_kN := fRaw_TieBar1_Strain_C_kN;
ELSIF bTMR_FaultChB_TB1 AND bTMR_FaultChC_TB1 AND (NOT bTMR_FaultChA_TB1) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_TB1 := TRUE;
    fVoted_TieBar1_Strain_kN := fRaw_TieBar1_Strain_A_kN;
ELSIF bTMR_FaultChC_TB1 AND bTMR_FaultChA_TB1 AND (NOT bTMR_FaultChB_TB1) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_TB1 := TRUE;
    fVoted_TieBar1_Strain_kN := fRaw_TieBar1_Strain_B_kN;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_TB1 := TRUE;
    (* Hold existing fVoted_TieBar1_Strain_kN *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: TIE-BAR 2 STRAIN GAUGE LOAD CELL TRIAD [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_TB2_kN := ABS(fRaw_TieBar2_Strain_A_kN - fRaw_TieBar2_Strain_B_kN);
fTMR_DiffBC_TB2_kN := ABS(fRaw_TieBar2_Strain_B_kN - fRaw_TieBar2_Strain_C_kN);
fTMR_DiffCA_TB2_kN := ABS(fRaw_TieBar2_Strain_C_kN - fRaw_TieBar2_Strain_A_kN);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (40.0 [kN]) *)
bTMR_MatchAB_TB2 := (fTMR_DiffAB_TB2_kN <= 40.0);
bTMR_MatchBC_TB2 := (fTMR_DiffBC_TB2_kN <= 40.0);
bTMR_MatchCA_TB2 := (fTMR_DiffCA_TB2_kN <= 40.0);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#50MS) to prevent transient noise tripping *)
tTMR_TimerAB_TB2(IN := NOT bTMR_MatchAB_TB2, PT := T#50MS);
tTMR_TimerBC_TB2(IN := NOT bTMR_MatchBC_TB2, PT := T#50MS);
tTMR_TimerCA_TB2(IN := NOT bTMR_MatchCA_TB2, PT := T#50MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_TB2.Q AND tTMR_TimerCA_TB2.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_TB2 := TRUE;
END_IF;
IF tTMR_TimerAB_TB2.Q AND tTMR_TimerBC_TB2.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_TB2 := TRUE;
END_IF;
IF tTMR_TimerBC_TB2.Q AND tTMR_TimerCA_TB2.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_TB2 := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_TB2 := FALSE;
    bTMR_FaultChB_TB2 := FALSE;
    bTMR_FaultChC_TB2 := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_TB2) AND (NOT bTMR_FaultChB_TB2) AND (NOT bTMR_FaultChC_TB2) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_TB2 := FALSE;
    IF ((fRaw_TieBar2_Strain_A_kN >= fRaw_TieBar2_Strain_B_kN) AND (fRaw_TieBar2_Strain_A_kN <= fRaw_TieBar2_Strain_C_kN)) OR ((fRaw_TieBar2_Strain_A_kN >= fRaw_TieBar2_Strain_C_kN) AND (fRaw_TieBar2_Strain_A_kN <= fRaw_TieBar2_Strain_B_kN)) THEN
        fVoted_TieBar2_Strain_kN := fRaw_TieBar2_Strain_A_kN;
    ELSIF ((fRaw_TieBar2_Strain_B_kN >= fRaw_TieBar2_Strain_A_kN) AND (fRaw_TieBar2_Strain_B_kN <= fRaw_TieBar2_Strain_C_kN)) OR ((fRaw_TieBar2_Strain_B_kN >= fRaw_TieBar2_Strain_C_kN) AND (fRaw_TieBar2_Strain_B_kN <= fRaw_TieBar2_Strain_A_kN)) THEN
        fVoted_TieBar2_Strain_kN := fRaw_TieBar2_Strain_B_kN;
    ELSE
        fVoted_TieBar2_Strain_kN := fRaw_TieBar2_Strain_C_kN;
    END_IF;
ELSIF bTMR_FaultChA_TB2 AND (NOT bTMR_FaultChB_TB2) AND (NOT bTMR_FaultChC_TB2) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_TB2 := TRUE;
    fVoted_TieBar2_Strain_kN := (fRaw_TieBar2_Strain_B_kN + fRaw_TieBar2_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChB_TB2 AND (NOT bTMR_FaultChA_TB2) AND (NOT bTMR_FaultChC_TB2) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_TB2 := TRUE;
    fVoted_TieBar2_Strain_kN := (fRaw_TieBar2_Strain_A_kN + fRaw_TieBar2_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChC_TB2 AND (NOT bTMR_FaultChA_TB2) AND (NOT bTMR_FaultChB_TB2) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_TB2 := TRUE;
    fVoted_TieBar2_Strain_kN := (fRaw_TieBar2_Strain_A_kN + fRaw_TieBar2_Strain_B_kN) / 2.0;
ELSIF bTMR_FaultChA_TB2 AND bTMR_FaultChB_TB2 AND (NOT bTMR_FaultChC_TB2) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_TB2 := TRUE;
    fVoted_TieBar2_Strain_kN := fRaw_TieBar2_Strain_C_kN;
ELSIF bTMR_FaultChB_TB2 AND bTMR_FaultChC_TB2 AND (NOT bTMR_FaultChA_TB2) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_TB2 := TRUE;
    fVoted_TieBar2_Strain_kN := fRaw_TieBar2_Strain_A_kN;
ELSIF bTMR_FaultChC_TB2 AND bTMR_FaultChA_TB2 AND (NOT bTMR_FaultChB_TB2) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_TB2 := TRUE;
    fVoted_TieBar2_Strain_kN := fRaw_TieBar2_Strain_B_kN;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_TB2 := TRUE;
    (* Hold existing fVoted_TieBar2_Strain_kN *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: TIE-BAR 3 STRAIN GAUGE LOAD CELL TRIAD [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_TB3_kN := ABS(fRaw_TieBar3_Strain_A_kN - fRaw_TieBar3_Strain_B_kN);
fTMR_DiffBC_TB3_kN := ABS(fRaw_TieBar3_Strain_B_kN - fRaw_TieBar3_Strain_C_kN);
fTMR_DiffCA_TB3_kN := ABS(fRaw_TieBar3_Strain_C_kN - fRaw_TieBar3_Strain_A_kN);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (40.0 [kN]) *)
bTMR_MatchAB_TB3 := (fTMR_DiffAB_TB3_kN <= 40.0);
bTMR_MatchBC_TB3 := (fTMR_DiffBC_TB3_kN <= 40.0);
bTMR_MatchCA_TB3 := (fTMR_DiffCA_TB3_kN <= 40.0);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#50MS) to prevent transient noise tripping *)
tTMR_TimerAB_TB3(IN := NOT bTMR_MatchAB_TB3, PT := T#50MS);
tTMR_TimerBC_TB3(IN := NOT bTMR_MatchBC_TB3, PT := T#50MS);
tTMR_TimerCA_TB3(IN := NOT bTMR_MatchCA_TB3, PT := T#50MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_TB3.Q AND tTMR_TimerCA_TB3.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_TB3 := TRUE;
END_IF;
IF tTMR_TimerAB_TB3.Q AND tTMR_TimerBC_TB3.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_TB3 := TRUE;
END_IF;
IF tTMR_TimerBC_TB3.Q AND tTMR_TimerCA_TB3.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_TB3 := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_TB3 := FALSE;
    bTMR_FaultChB_TB3 := FALSE;
    bTMR_FaultChC_TB3 := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_TB3) AND (NOT bTMR_FaultChB_TB3) AND (NOT bTMR_FaultChC_TB3) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_TB3 := FALSE;
    IF ((fRaw_TieBar3_Strain_A_kN >= fRaw_TieBar3_Strain_B_kN) AND (fRaw_TieBar3_Strain_A_kN <= fRaw_TieBar3_Strain_C_kN)) OR ((fRaw_TieBar3_Strain_A_kN >= fRaw_TieBar3_Strain_C_kN) AND (fRaw_TieBar3_Strain_A_kN <= fRaw_TieBar3_Strain_B_kN)) THEN
        fVoted_TieBar3_Strain_kN := fRaw_TieBar3_Strain_A_kN;
    ELSIF ((fRaw_TieBar3_Strain_B_kN >= fRaw_TieBar3_Strain_A_kN) AND (fRaw_TieBar3_Strain_B_kN <= fRaw_TieBar3_Strain_C_kN)) OR ((fRaw_TieBar3_Strain_B_kN >= fRaw_TieBar3_Strain_C_kN) AND (fRaw_TieBar3_Strain_B_kN <= fRaw_TieBar3_Strain_A_kN)) THEN
        fVoted_TieBar3_Strain_kN := fRaw_TieBar3_Strain_B_kN;
    ELSE
        fVoted_TieBar3_Strain_kN := fRaw_TieBar3_Strain_C_kN;
    END_IF;
ELSIF bTMR_FaultChA_TB3 AND (NOT bTMR_FaultChB_TB3) AND (NOT bTMR_FaultChC_TB3) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_TB3 := TRUE;
    fVoted_TieBar3_Strain_kN := (fRaw_TieBar3_Strain_B_kN + fRaw_TieBar3_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChB_TB3 AND (NOT bTMR_FaultChA_TB3) AND (NOT bTMR_FaultChC_TB3) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_TB3 := TRUE;
    fVoted_TieBar3_Strain_kN := (fRaw_TieBar3_Strain_A_kN + fRaw_TieBar3_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChC_TB3 AND (NOT bTMR_FaultChA_TB3) AND (NOT bTMR_FaultChB_TB3) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_TB3 := TRUE;
    fVoted_TieBar3_Strain_kN := (fRaw_TieBar3_Strain_A_kN + fRaw_TieBar3_Strain_B_kN) / 2.0;
ELSIF bTMR_FaultChA_TB3 AND bTMR_FaultChB_TB3 AND (NOT bTMR_FaultChC_TB3) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_TB3 := TRUE;
    fVoted_TieBar3_Strain_kN := fRaw_TieBar3_Strain_C_kN;
ELSIF bTMR_FaultChB_TB3 AND bTMR_FaultChC_TB3 AND (NOT bTMR_FaultChA_TB3) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_TB3 := TRUE;
    fVoted_TieBar3_Strain_kN := fRaw_TieBar3_Strain_A_kN;
ELSIF bTMR_FaultChC_TB3 AND bTMR_FaultChA_TB3 AND (NOT bTMR_FaultChB_TB3) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_TB3 := TRUE;
    fVoted_TieBar3_Strain_kN := fRaw_TieBar3_Strain_B_kN;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_TB3 := TRUE;
    (* Hold existing fVoted_TieBar3_Strain_kN *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: TIE-BAR 4 STRAIN GAUGE LOAD CELL TRIAD [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)
fTMR_DiffAB_TB4_kN := ABS(fRaw_TieBar4_Strain_A_kN - fRaw_TieBar4_Strain_B_kN);
fTMR_DiffBC_TB4_kN := ABS(fRaw_TieBar4_Strain_B_kN - fRaw_TieBar4_Strain_C_kN);
fTMR_DiffCA_TB4_kN := ABS(fRaw_TieBar4_Strain_C_kN - fRaw_TieBar4_Strain_A_kN);

(* Step 2: Evaluate channel agreement against strict engineering tolerance (40.0 [kN]) *)
bTMR_MatchAB_TB4 := (fTMR_DiffAB_TB4_kN <= 40.0);
bTMR_MatchBC_TB4 := (fTMR_DiffBC_TB4_kN <= 40.0);
bTMR_MatchCA_TB4 := (fTMR_DiffCA_TB4_kN <= 40.0);

(* Step 3: Execute IEC 61131-3 TON discrepancy timers (T#50MS) to prevent transient noise tripping *)
tTMR_TimerAB_TB4(IN := NOT bTMR_MatchAB_TB4, PT := T#50MS);
tTMR_TimerBC_TB4(IN := NOT bTMR_MatchBC_TB4, PT := T#50MS);
tTMR_TimerCA_TB4(IN := NOT bTMR_MatchCA_TB4, PT := T#50MS);

(* Step 4: Discrepancy fault identification matrix *)
IF tTMR_TimerAB_TB4.Q AND tTMR_TimerCA_TB4.Q THEN
    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)
    bTMR_FaultChA_TB4 := TRUE;
END_IF;
IF tTMR_TimerAB_TB4.Q AND tTMR_TimerBC_TB4.Q THEN
    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)
    bTMR_FaultChB_TB4 := TRUE;
END_IF;
IF tTMR_TimerBC_TB4.Q AND tTMR_TimerCA_TB4.Q THEN
    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)
    bTMR_FaultChC_TB4 := TRUE;
END_IF;

(* Alarm reset hook for transient clearing *)
IF bCmd_ResetAlarms THEN
    bTMR_FaultChA_TB4 := FALSE;
    bTMR_FaultChB_TB4 := FALSE;
    bTMR_FaultChC_TB4 := FALSE;
END_IF;

(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)
IF (NOT bTMR_FaultChA_TB4) AND (NOT bTMR_FaultChB_TB4) AND (NOT bTMR_FaultChC_TB4) THEN
    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)
    bTMR_Degraded_TB4 := FALSE;
    IF ((fRaw_TieBar4_Strain_A_kN >= fRaw_TieBar4_Strain_B_kN) AND (fRaw_TieBar4_Strain_A_kN <= fRaw_TieBar4_Strain_C_kN)) OR ((fRaw_TieBar4_Strain_A_kN >= fRaw_TieBar4_Strain_C_kN) AND (fRaw_TieBar4_Strain_A_kN <= fRaw_TieBar4_Strain_B_kN)) THEN
        fVoted_TieBar4_Strain_kN := fRaw_TieBar4_Strain_A_kN;
    ELSIF ((fRaw_TieBar4_Strain_B_kN >= fRaw_TieBar4_Strain_A_kN) AND (fRaw_TieBar4_Strain_B_kN <= fRaw_TieBar4_Strain_C_kN)) OR ((fRaw_TieBar4_Strain_B_kN >= fRaw_TieBar4_Strain_C_kN) AND (fRaw_TieBar4_Strain_B_kN <= fRaw_TieBar4_Strain_A_kN)) THEN
        fVoted_TieBar4_Strain_kN := fRaw_TieBar4_Strain_B_kN;
    ELSE
        fVoted_TieBar4_Strain_kN := fRaw_TieBar4_Strain_C_kN;
    END_IF;
ELSIF bTMR_FaultChA_TB4 AND (NOT bTMR_FaultChB_TB4) AND (NOT bTMR_FaultChC_TB4) THEN
    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)
    bTMR_Degraded_TB4 := TRUE;
    fVoted_TieBar4_Strain_kN := (fRaw_TieBar4_Strain_B_kN + fRaw_TieBar4_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChB_TB4 AND (NOT bTMR_FaultChA_TB4) AND (NOT bTMR_FaultChC_TB4) THEN
    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)
    bTMR_Degraded_TB4 := TRUE;
    fVoted_TieBar4_Strain_kN := (fRaw_TieBar4_Strain_A_kN + fRaw_TieBar4_Strain_C_kN) / 2.0;
ELSIF bTMR_FaultChC_TB4 AND (NOT bTMR_FaultChA_TB4) AND (NOT bTMR_FaultChB_TB4) THEN
    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)
    bTMR_Degraded_TB4 := TRUE;
    fVoted_TieBar4_Strain_kN := (fRaw_TieBar4_Strain_A_kN + fRaw_TieBar4_Strain_B_kN) / 2.0;
ELSIF bTMR_FaultChA_TB4 AND bTMR_FaultChB_TB4 AND (NOT bTMR_FaultChC_TB4) THEN
    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)
    bTMR_Degraded_TB4 := TRUE;
    fVoted_TieBar4_Strain_kN := fRaw_TieBar4_Strain_C_kN;
ELSIF bTMR_FaultChB_TB4 AND bTMR_FaultChC_TB4 AND (NOT bTMR_FaultChA_TB4) THEN
    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)
    bTMR_Degraded_TB4 := TRUE;
    fVoted_TieBar4_Strain_kN := fRaw_TieBar4_Strain_A_kN;
ELSIF bTMR_FaultChC_TB4 AND bTMR_FaultChA_TB4 AND (NOT bTMR_FaultChB_TB4) THEN
    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)
    bTMR_Degraded_TB4 := TRUE;
    fVoted_TieBar4_Strain_kN := fRaw_TieBar4_Strain_B_kN;
ELSE
    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)
    bTMR_Degraded_TB4 := TRUE;
    (* Hold existing fVoted_TieBar4_Strain_kN *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TOTAL CLAMPING TONNAGE & PLATEN TILT ASYMMETRY CALCULATION                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sum up the 4 voted tie-bar strain loads to compute true mold clamping lockup force *)
fTotalClampingForce_kN := fVoted_TieBar1_Strain_kN + fVoted_TieBar2_Strain_kN + fVoted_TieBar3_Strain_kN + fVoted_TieBar4_Strain_kN;

(* Evaluate Platen Parallelism Tilt via Diagonal Strain Load Deviations *)
(* Diagonal 1: Top-Operator (TB1) vs Bottom-Non-Operator (TB4) *)
(* Diagonal 2: Top-Non-Operator (TB2) vs Bottom-Operator (TB3) *)
fPlatenTiltMax_kN := MAX(ABS(fVoted_TieBar1_Strain_kN - fVoted_TieBar4_Strain_kN), ABS(fVoted_TieBar2_Strain_kN - fVoted_TieBar3_Strain_kN));


(*
 * ====================================================================================================================
 * PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & NON-NEWTONIAN POLYMER THERMODYNAMICS
 * ====================================================================================================================
 * Discrete State-Space Model (Sample Period Ts = 1.0 [ms] / 1000 [Hz] deterministic clock):
 *   State Vector x = [z_screw, v_inj, P_hyd, P_melt, P_cav, x_front, h_skin, T_HR]^T
 *     x1: Screw linear position z_screw [mm]
 *     x2: Injection ram velocity v_inj [mm/s]
 *     x3: Hydraulic cylinder pressure P_hyd [bar]
 *     x4: Barrel nozzle melt pressure P_melt [bar]
 *     x5: 96-Cavity average pressure P_cav [bar]
 *     x6: PET melt front advancing position x_front [mm]
 *     x7: Solidified outer skin layer thickness h_skin [mm]
 *     x8: Hot runner master manifold temperature T_HR [deg C]
 *   Control Vector u = [u_moog_inj, u_servo_rpm, u_backpress, u_hr_pwr]^T
 *   Measurement Vector y = [z_screw, v_inj, P_hyd, P_melt, P_cav]^T
 *   Kalman-Bucy / Luenberger Innovation Correction: x_est = x_pred + L * (y - C * x_pred)
 * Non-Newtonian Cross-WLF Rheology: eta(gamma_dot, T, P) = eta_0 / (1 + (eta_0 * gamma_dot / tau_star)^(1-n))
 * Compressible Tait p-v-T Equation of State: v(P, T) = v_0(T) * [1 - C * ln(1 + P / B(T))]
 * Spencer-Gilmore Polymer Equation of State: (P + pi) * (v - omega) = R_sp * T
 * 12-Zone Hot Runner Manifold Hydraulic Resistance & Viscous Dissipation Network
 * 1D Radial Cylindrical Fourier Heat Conduction: 16-Node Gate Freeze-Off Predictor
 * 1D Planar Fourier Heat Conduction: 16-Node Preform Body Wall Cooling Predictor
 * ====================================================================================================================
 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.1: INITIALIZATION OF 8x8 SYSTEM TRANSITION MATRIX A                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Discrete Continuous-to-Discrete Matrix A via Zero-Order Hold (ZOH) Ts = 0.001 [s] *)
aMatrix_A[1, 1] := 0.99985; (* Cross-coupling state x1 to x1 *)
aMatrix_A[1, 2] := -0.00100; (* Cross-coupling state x1 to x2 *)
aMatrix_A[1, 3] := 0.00000; (* Cross-coupling state x1 to x3 *)
aMatrix_A[1, 4] := 0.00000; (* Cross-coupling state x1 to x4 *)
aMatrix_A[1, 5] := 0.00000; (* Cross-coupling state x1 to x5 *)
aMatrix_A[1, 6] := 0.00000; (* Cross-coupling state x1 to x6 *)
aMatrix_A[1, 7] := 0.00000; (* Cross-coupling state x1 to x7 *)
aMatrix_A[1, 8] := 0.00000; (* Cross-coupling state x1 to x8 *)
aMatrix_A[2, 1] := 0.00000; (* Cross-coupling state x2 to x1 *)
aMatrix_A[2, 2] := 0.96500; (* Cross-coupling state x2 to x2 *)
aMatrix_A[2, 3] := 0.03820; (* Cross-coupling state x2 to x3 *)
aMatrix_A[2, 4] := -0.02150; (* Cross-coupling state x2 to x4 *)
aMatrix_A[2, 5] := 0.00000; (* Cross-coupling state x2 to x5 *)
aMatrix_A[2, 6] := 0.00000; (* Cross-coupling state x2 to x6 *)
aMatrix_A[2, 7] := -0.00045; (* Cross-coupling state x2 to x7 *)
aMatrix_A[2, 8] := 0.00012; (* Cross-coupling state x2 to x8 *)
aMatrix_A[3, 1] := 0.00000; (* Cross-coupling state x3 to x1 *)
aMatrix_A[3, 2] := -0.12400; (* Cross-coupling state x3 to x2 *)
aMatrix_A[3, 3] := 0.94200; (* Cross-coupling state x3 to x3 *)
aMatrix_A[3, 4] := 0.01520; (* Cross-coupling state x3 to x4 *)
aMatrix_A[3, 5] := 0.00000; (* Cross-coupling state x3 to x5 *)
aMatrix_A[3, 6] := 0.00000; (* Cross-coupling state x3 to x6 *)
aMatrix_A[3, 7] := 0.00000; (* Cross-coupling state x3 to x7 *)
aMatrix_A[3, 8] := 0.00000; (* Cross-coupling state x3 to x8 *)
aMatrix_A[4, 1] := 0.00000; (* Cross-coupling state x4 to x1 *)
aMatrix_A[4, 2] := 0.18500; (* Cross-coupling state x4 to x2 *)
aMatrix_A[4, 3] := 0.01180; (* Cross-coupling state x4 to x3 *)
aMatrix_A[4, 4] := 0.92300; (* Cross-coupling state x4 to x4 *)
aMatrix_A[4, 5] := -0.03420; (* Cross-coupling state x4 to x5 *)
aMatrix_A[4, 6] := 0.00000; (* Cross-coupling state x4 to x6 *)
aMatrix_A[4, 7] := 0.00000; (* Cross-coupling state x4 to x7 *)
aMatrix_A[4, 8] := 0.00085; (* Cross-coupling state x4 to x8 *)
aMatrix_A[5, 1] := 0.00000; (* Cross-coupling state x5 to x1 *)
aMatrix_A[5, 2] := 0.00000; (* Cross-coupling state x5 to x2 *)
aMatrix_A[5, 3] := 0.00000; (* Cross-coupling state x5 to x3 *)
aMatrix_A[5, 4] := 0.06200; (* Cross-coupling state x5 to x4 *)
aMatrix_A[5, 5] := 0.89800; (* Cross-coupling state x5 to x5 *)
aMatrix_A[5, 6] := 0.01250; (* Cross-coupling state x5 to x6 *)
aMatrix_A[5, 7] := -0.01850; (* Cross-coupling state x5 to x7 *)
aMatrix_A[5, 8] := 0.00045; (* Cross-coupling state x5 to x8 *)
aMatrix_A[6, 1] := 0.00000; (* Cross-coupling state x6 to x1 *)
aMatrix_A[6, 2] := 0.00185; (* Cross-coupling state x6 to x2 *)
aMatrix_A[6, 3] := 0.00000; (* Cross-coupling state x6 to x3 *)
aMatrix_A[6, 4] := 0.00000; (* Cross-coupling state x6 to x4 *)
aMatrix_A[6, 5] := 0.00420; (* Cross-coupling state x6 to x5 *)
aMatrix_A[6, 6] := 0.98500; (* Cross-coupling state x6 to x6 *)
aMatrix_A[6, 7] := 0.00000; (* Cross-coupling state x6 to x7 *)
aMatrix_A[6, 8] := 0.00000; (* Cross-coupling state x6 to x8 *)
aMatrix_A[7, 1] := 0.00000; (* Cross-coupling state x7 to x1 *)
aMatrix_A[7, 2] := 0.00000; (* Cross-coupling state x7 to x2 *)
aMatrix_A[7, 3] := 0.00000; (* Cross-coupling state x7 to x3 *)
aMatrix_A[7, 4] := 0.00000; (* Cross-coupling state x7 to x4 *)
aMatrix_A[7, 5] := -0.00015; (* Cross-coupling state x7 to x5 *)
aMatrix_A[7, 6] := 0.00000; (* Cross-coupling state x7 to x6 *)
aMatrix_A[7, 7] := 0.99750; (* Cross-coupling state x7 to x7 *)
aMatrix_A[7, 8] := -0.00035; (* Cross-coupling state x7 to x8 *)
aMatrix_A[8, 1] := 0.00000; (* Cross-coupling state x8 to x1 *)
aMatrix_A[8, 2] := 0.00000; (* Cross-coupling state x8 to x2 *)
aMatrix_A[8, 3] := 0.00000; (* Cross-coupling state x8 to x3 *)
aMatrix_A[8, 4] := 0.00000; (* Cross-coupling state x8 to x4 *)
aMatrix_A[8, 5] := 0.00000; (* Cross-coupling state x8 to x5 *)
aMatrix_A[8, 6] := 0.00000; (* Cross-coupling state x8 to x6 *)
aMatrix_A[8, 7] := 0.00000; (* Cross-coupling state x8 to x7 *)
aMatrix_A[8, 8] := 0.99820; (* Cross-coupling state x8 to x8 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.2: INITIALIZATION OF 8x4 CONTROL INPUT MATRIX B                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
aMatrix_B[1, 1] := 0.00000; (* Control input u1 influence on state x1 *)
aMatrix_B[1, 2] := 0.00000; (* Control input u2 influence on state x1 *)
aMatrix_B[1, 3] := 0.00000; (* Control input u3 influence on state x1 *)
aMatrix_B[1, 4] := 0.00000; (* Control input u4 influence on state x1 *)
aMatrix_B[2, 1] := 0.42500; (* Control input u1 influence on state x2 *)
aMatrix_B[2, 2] := -0.00120; (* Control input u2 influence on state x2 *)
aMatrix_B[2, 3] := -0.01850; (* Control input u3 influence on state x2 *)
aMatrix_B[2, 4] := 0.00000; (* Control input u4 influence on state x2 *)
aMatrix_B[3, 1] := 0.85000; (* Control input u1 influence on state x3 *)
aMatrix_B[3, 2] := 0.00000; (* Control input u2 influence on state x3 *)
aMatrix_B[3, 3] := -0.24500; (* Control input u3 influence on state x3 *)
aMatrix_B[3, 4] := 0.00000; (* Control input u4 influence on state x3 *)
aMatrix_B[4, 1] := 0.31200; (* Control input u1 influence on state x4 *)
aMatrix_B[4, 2] := 0.04500; (* Control input u2 influence on state x4 *)
aMatrix_B[4, 3] := -0.11200; (* Control input u3 influence on state x4 *)
aMatrix_B[4, 4] := 0.00150; (* Control input u4 influence on state x4 *)
aMatrix_B[5, 1] := 0.12500; (* Control input u1 influence on state x5 *)
aMatrix_B[5, 2] := 0.00000; (* Control input u2 influence on state x5 *)
aMatrix_B[5, 3] := 0.00000; (* Control input u3 influence on state x5 *)
aMatrix_B[5, 4] := 0.00085; (* Control input u4 influence on state x5 *)
aMatrix_B[6, 1] := 0.01850; (* Control input u1 influence on state x6 *)
aMatrix_B[6, 2] := 0.00000; (* Control input u2 influence on state x6 *)
aMatrix_B[6, 3] := 0.00000; (* Control input u3 influence on state x6 *)
aMatrix_B[6, 4] := 0.00000; (* Control input u4 influence on state x6 *)
aMatrix_B[7, 1] := 0.00000; (* Control input u1 influence on state x7 *)
aMatrix_B[7, 2] := 0.00000; (* Control input u2 influence on state x7 *)
aMatrix_B[7, 3] := 0.00000; (* Control input u3 influence on state x7 *)
aMatrix_B[7, 4] := -0.00045; (* Control input u4 influence on state x7 *)
aMatrix_B[8, 1] := 0.00000; (* Control input u1 influence on state x8 *)
aMatrix_B[8, 2] := 0.00280; (* Control input u2 influence on state x8 *)
aMatrix_B[8, 3] := 0.00000; (* Control input u3 influence on state x8 *)
aMatrix_B[8, 4] := 0.01520; (* Control input u4 influence on state x8 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.3: INITIALIZATION OF 5x8 MEASUREMENT MATRIX C                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
aMatrix_C[1, 1] := 1.0; (* Sensor measurement y1 extraction from state x1 *)
aMatrix_C[1, 2] := 0.0; (* Sensor measurement y1 extraction from state x2 *)
aMatrix_C[1, 3] := 0.0; (* Sensor measurement y1 extraction from state x3 *)
aMatrix_C[1, 4] := 0.0; (* Sensor measurement y1 extraction from state x4 *)
aMatrix_C[1, 5] := 0.0; (* Sensor measurement y1 extraction from state x5 *)
aMatrix_C[1, 6] := 0.0; (* Sensor measurement y1 extraction from state x6 *)
aMatrix_C[1, 7] := 0.0; (* Sensor measurement y1 extraction from state x7 *)
aMatrix_C[1, 8] := 0.0; (* Sensor measurement y1 extraction from state x8 *)
aMatrix_C[2, 1] := 0.0; (* Sensor measurement y2 extraction from state x1 *)
aMatrix_C[2, 2] := 1.0; (* Sensor measurement y2 extraction from state x2 *)
aMatrix_C[2, 3] := 0.0; (* Sensor measurement y2 extraction from state x3 *)
aMatrix_C[2, 4] := 0.0; (* Sensor measurement y2 extraction from state x4 *)
aMatrix_C[2, 5] := 0.0; (* Sensor measurement y2 extraction from state x5 *)
aMatrix_C[2, 6] := 0.0; (* Sensor measurement y2 extraction from state x6 *)
aMatrix_C[2, 7] := 0.0; (* Sensor measurement y2 extraction from state x7 *)
aMatrix_C[2, 8] := 0.0; (* Sensor measurement y2 extraction from state x8 *)
aMatrix_C[3, 1] := 0.0; (* Sensor measurement y3 extraction from state x1 *)
aMatrix_C[3, 2] := 0.0; (* Sensor measurement y3 extraction from state x2 *)
aMatrix_C[3, 3] := 1.0; (* Sensor measurement y3 extraction from state x3 *)
aMatrix_C[3, 4] := 0.0; (* Sensor measurement y3 extraction from state x4 *)
aMatrix_C[3, 5] := 0.0; (* Sensor measurement y3 extraction from state x5 *)
aMatrix_C[3, 6] := 0.0; (* Sensor measurement y3 extraction from state x6 *)
aMatrix_C[3, 7] := 0.0; (* Sensor measurement y3 extraction from state x7 *)
aMatrix_C[3, 8] := 0.0; (* Sensor measurement y3 extraction from state x8 *)
aMatrix_C[4, 1] := 0.0; (* Sensor measurement y4 extraction from state x1 *)
aMatrix_C[4, 2] := 0.0; (* Sensor measurement y4 extraction from state x2 *)
aMatrix_C[4, 3] := 0.0; (* Sensor measurement y4 extraction from state x3 *)
aMatrix_C[4, 4] := 1.0; (* Sensor measurement y4 extraction from state x4 *)
aMatrix_C[4, 5] := 0.0; (* Sensor measurement y4 extraction from state x5 *)
aMatrix_C[4, 6] := 0.0; (* Sensor measurement y4 extraction from state x6 *)
aMatrix_C[4, 7] := 0.0; (* Sensor measurement y4 extraction from state x7 *)
aMatrix_C[4, 8] := 0.0; (* Sensor measurement y4 extraction from state x8 *)
aMatrix_C[5, 1] := 0.0; (* Sensor measurement y5 extraction from state x1 *)
aMatrix_C[5, 2] := 0.0; (* Sensor measurement y5 extraction from state x2 *)
aMatrix_C[5, 3] := 0.0; (* Sensor measurement y5 extraction from state x3 *)
aMatrix_C[5, 4] := 0.0; (* Sensor measurement y5 extraction from state x4 *)
aMatrix_C[5, 5] := 1.0; (* Sensor measurement y5 extraction from state x5 *)
aMatrix_C[5, 6] := 0.0; (* Sensor measurement y5 extraction from state x6 *)
aMatrix_C[5, 7] := 0.0; (* Sensor measurement y5 extraction from state x7 *)
aMatrix_C[5, 8] := 0.0; (* Sensor measurement y5 extraction from state x8 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.4: INITIALIZATION OF 8x5 KALMAN INNOVATION GAIN MATRIX L                               *)
(* ---------------------------------------------------------------------------------------------------- *)
aMatrix_L[1, 1] := 0.1850; (* Kalman innovation gain L[1, 1] *)
aMatrix_L[1, 2] := 0.0025; (* Kalman innovation gain L[1, 2] *)
aMatrix_L[1, 3] := 0.0000; (* Kalman innovation gain L[1, 3] *)
aMatrix_L[1, 4] := 0.0000; (* Kalman innovation gain L[1, 4] *)
aMatrix_L[1, 5] := 0.0000; (* Kalman innovation gain L[1, 5] *)
aMatrix_L[2, 1] := 0.0120; (* Kalman innovation gain L[2, 1] *)
aMatrix_L[2, 2] := 0.2450; (* Kalman innovation gain L[2, 2] *)
aMatrix_L[2, 3] := 0.0185; (* Kalman innovation gain L[2, 3] *)
aMatrix_L[2, 4] := 0.0042; (* Kalman innovation gain L[2, 4] *)
aMatrix_L[2, 5] := 0.0000; (* Kalman innovation gain L[2, 5] *)
aMatrix_L[3, 1] := 0.0000; (* Kalman innovation gain L[3, 1] *)
aMatrix_L[3, 2] := 0.0150; (* Kalman innovation gain L[3, 2] *)
aMatrix_L[3, 3] := 0.3150; (* Kalman innovation gain L[3, 3] *)
aMatrix_L[3, 4] := 0.0210; (* Kalman innovation gain L[3, 4] *)
aMatrix_L[3, 5] := 0.0000; (* Kalman innovation gain L[3, 5] *)
aMatrix_L[4, 1] := 0.0000; (* Kalman innovation gain L[4, 1] *)
aMatrix_L[4, 2] := 0.0085; (* Kalman innovation gain L[4, 2] *)
aMatrix_L[4, 3] := 0.0240; (* Kalman innovation gain L[4, 3] *)
aMatrix_L[4, 4] := 0.2850; (* Kalman innovation gain L[4, 4] *)
aMatrix_L[4, 5] := 0.0145; (* Kalman innovation gain L[4, 5] *)
aMatrix_L[5, 1] := 0.0000; (* Kalman innovation gain L[5, 1] *)
aMatrix_L[5, 2] := 0.0000; (* Kalman innovation gain L[5, 2] *)
aMatrix_L[5, 3] := 0.0000; (* Kalman innovation gain L[5, 3] *)
aMatrix_L[5, 4] := 0.0180; (* Kalman innovation gain L[5, 4] *)
aMatrix_L[5, 5] := 0.3450; (* Kalman innovation gain L[5, 5] *)
aMatrix_L[6, 1] := 0.0045; (* Kalman innovation gain L[6, 1] *)
aMatrix_L[6, 2] := 0.0125; (* Kalman innovation gain L[6, 2] *)
aMatrix_L[6, 3] := 0.0000; (* Kalman innovation gain L[6, 3] *)
aMatrix_L[6, 4] := 0.0000; (* Kalman innovation gain L[6, 4] *)
aMatrix_L[6, 5] := 0.0250; (* Kalman innovation gain L[6, 5] *)
aMatrix_L[7, 1] := 0.0000; (* Kalman innovation gain L[7, 1] *)
aMatrix_L[7, 2] := 0.0000; (* Kalman innovation gain L[7, 2] *)
aMatrix_L[7, 3] := 0.0000; (* Kalman innovation gain L[7, 3] *)
aMatrix_L[7, 4] := 0.0000; (* Kalman innovation gain L[7, 4] *)
aMatrix_L[7, 5] := 0.0085; (* Kalman innovation gain L[7, 5] *)
aMatrix_L[8, 1] := 0.0000; (* Kalman innovation gain L[8, 1] *)
aMatrix_L[8, 2] := 0.0000; (* Kalman innovation gain L[8, 2] *)
aMatrix_L[8, 3] := 0.0000; (* Kalman innovation gain L[8, 3] *)
aMatrix_L[8, 4] := 0.0045; (* Kalman innovation gain L[8, 4] *)
aMatrix_L[8, 5] := 0.0000; (* Kalman innovation gain L[8, 5] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.5: UNROLLED STATE PROPAGATION (x_pred = A * x + B * u)                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Assemble active control vector u *)
aControl_u[1] := fOut_MoogServoInjValve_Pct; (* Moog proportional servo valve command [%] *)
aControl_u[2] := fOut_ScrewSpeedCmd_rpm; (* Electric servo screw rotational velocity [rpm] *)
aControl_u[3] := fOut_ProportionalBackPress_Pct; (* Plasticizing proportional backpressure valve [%] *)
aControl_u[4] := aOut_HRHeater_PWM[1]; (* Hot runner master zone electrical heating duty [%] *)

(* Unrolled state prediction equation term-by-term *)
aState_x_next[1] := (aMatrix_A[1, 1] * aState_x[1]) + (aMatrix_A[1, 2] * aState_x[2]) + (aMatrix_A[1, 3] * aState_x[3]) + (aMatrix_A[1, 4] * aState_x[4]) + (aMatrix_A[1, 5] * aState_x[5]) + (aMatrix_A[1, 6] * aState_x[6]) + (aMatrix_A[1, 7] * aState_x[7]) + (aMatrix_A[1, 8] * aState_x[8]) + (aMatrix_B[1, 1] * aControl_u[1]) + (aMatrix_B[1, 2] * aControl_u[2]) + (aMatrix_B[1, 3] * aControl_u[3]) + (aMatrix_B[1, 4] * aControl_u[4]);
aState_x_next[2] := (aMatrix_A[2, 1] * aState_x[1]) + (aMatrix_A[2, 2] * aState_x[2]) + (aMatrix_A[2, 3] * aState_x[3]) + (aMatrix_A[2, 4] * aState_x[4]) + (aMatrix_A[2, 5] * aState_x[5]) + (aMatrix_A[2, 6] * aState_x[6]) + (aMatrix_A[2, 7] * aState_x[7]) + (aMatrix_A[2, 8] * aState_x[8]) + (aMatrix_B[2, 1] * aControl_u[1]) + (aMatrix_B[2, 2] * aControl_u[2]) + (aMatrix_B[2, 3] * aControl_u[3]) + (aMatrix_B[2, 4] * aControl_u[4]);
aState_x_next[3] := (aMatrix_A[3, 1] * aState_x[1]) + (aMatrix_A[3, 2] * aState_x[2]) + (aMatrix_A[3, 3] * aState_x[3]) + (aMatrix_A[3, 4] * aState_x[4]) + (aMatrix_A[3, 5] * aState_x[5]) + (aMatrix_A[3, 6] * aState_x[6]) + (aMatrix_A[3, 7] * aState_x[7]) + (aMatrix_A[3, 8] * aState_x[8]) + (aMatrix_B[3, 1] * aControl_u[1]) + (aMatrix_B[3, 2] * aControl_u[2]) + (aMatrix_B[3, 3] * aControl_u[3]) + (aMatrix_B[3, 4] * aControl_u[4]);
aState_x_next[4] := (aMatrix_A[4, 1] * aState_x[1]) + (aMatrix_A[4, 2] * aState_x[2]) + (aMatrix_A[4, 3] * aState_x[3]) + (aMatrix_A[4, 4] * aState_x[4]) + (aMatrix_A[4, 5] * aState_x[5]) + (aMatrix_A[4, 6] * aState_x[6]) + (aMatrix_A[4, 7] * aState_x[7]) + (aMatrix_A[4, 8] * aState_x[8]) + (aMatrix_B[4, 1] * aControl_u[1]) + (aMatrix_B[4, 2] * aControl_u[2]) + (aMatrix_B[4, 3] * aControl_u[3]) + (aMatrix_B[4, 4] * aControl_u[4]);
aState_x_next[5] := (aMatrix_A[5, 1] * aState_x[1]) + (aMatrix_A[5, 2] * aState_x[2]) + (aMatrix_A[5, 3] * aState_x[3]) + (aMatrix_A[5, 4] * aState_x[4]) + (aMatrix_A[5, 5] * aState_x[5]) + (aMatrix_A[5, 6] * aState_x[6]) + (aMatrix_A[5, 7] * aState_x[7]) + (aMatrix_A[5, 8] * aState_x[8]) + (aMatrix_B[5, 1] * aControl_u[1]) + (aMatrix_B[5, 2] * aControl_u[2]) + (aMatrix_B[5, 3] * aControl_u[3]) + (aMatrix_B[5, 4] * aControl_u[4]);
aState_x_next[6] := (aMatrix_A[6, 1] * aState_x[1]) + (aMatrix_A[6, 2] * aState_x[2]) + (aMatrix_A[6, 3] * aState_x[3]) + (aMatrix_A[6, 4] * aState_x[4]) + (aMatrix_A[6, 5] * aState_x[5]) + (aMatrix_A[6, 6] * aState_x[6]) + (aMatrix_A[6, 7] * aState_x[7]) + (aMatrix_A[6, 8] * aState_x[8]) + (aMatrix_B[6, 1] * aControl_u[1]) + (aMatrix_B[6, 2] * aControl_u[2]) + (aMatrix_B[6, 3] * aControl_u[3]) + (aMatrix_B[6, 4] * aControl_u[4]);
aState_x_next[7] := (aMatrix_A[7, 1] * aState_x[1]) + (aMatrix_A[7, 2] * aState_x[2]) + (aMatrix_A[7, 3] * aState_x[3]) + (aMatrix_A[7, 4] * aState_x[4]) + (aMatrix_A[7, 5] * aState_x[5]) + (aMatrix_A[7, 6] * aState_x[6]) + (aMatrix_A[7, 7] * aState_x[7]) + (aMatrix_A[7, 8] * aState_x[8]) + (aMatrix_B[7, 1] * aControl_u[1]) + (aMatrix_B[7, 2] * aControl_u[2]) + (aMatrix_B[7, 3] * aControl_u[3]) + (aMatrix_B[7, 4] * aControl_u[4]);
aState_x_next[8] := (aMatrix_A[8, 1] * aState_x[1]) + (aMatrix_A[8, 2] * aState_x[2]) + (aMatrix_A[8, 3] * aState_x[3]) + (aMatrix_A[8, 4] * aState_x[4]) + (aMatrix_A[8, 5] * aState_x[5]) + (aMatrix_A[8, 6] * aState_x[6]) + (aMatrix_A[8, 7] * aState_x[7]) + (aMatrix_A[8, 8] * aState_x[8]) + (aMatrix_B[8, 1] * aControl_u[1]) + (aMatrix_B[8, 2] * aControl_u[2]) + (aMatrix_B[8, 3] * aControl_u[3]) + (aMatrix_B[8, 4] * aControl_u[4]);

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.6: MEASUREMENT VECTOR & KALMAN INNOVATION UPDATE                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Compute arithmetic average across 96 cavity pressure piezo transducers *)
fOut_CavityPressMean_bar := 0.0;
FOR nLoopIdx_Cavity := 1 TO 96 DO
    fOut_CavityPressMean_bar := fOut_CavityPressMean_bar + aRaw_CavityPress_bar[nLoopIdx_Cavity];
END_FOR;
fOut_CavityPressMean_bar := fOut_CavityPressMean_bar / 96.0;

(* Assemble measurement vector y *)
aMeas_y[1] := fVoted_ScrewPos_mm; (* Measurement y1: Screw linear position [mm] *)
aMeas_y[2] := fRaw_ScrewDriveSpeed_rpm * 0.10472 * 0.5; (* Measurement y2: Ram injection velocity [mm/s] *)
aMeas_y[3] := fVoted_InjCylPress_bar; (* Measurement y3: Hydraulic injection cylinder pressure [bar] *)
aMeas_y[4] := fVoted_InjCylPress_bar * 1.875; (* Measurement y4: Nozzle melt pressure [bar] (A_cyl / A_screw ratio) *)
aMeas_y[5] := fOut_CavityPressMean_bar; (* Measurement y5: 96-Cavity mean pressure [bar] *)

(* Calculate innovation residual vector e = y - C * x_pred *)
aInnov_e[1] := aMeas_y[1] - ((aMatrix_C[1, 1] * aState_x_next[1]) + (aMatrix_C[1, 2] * aState_x_next[2]) + (aMatrix_C[1, 3] * aState_x_next[3]) + (aMatrix_C[1, 4] * aState_x_next[4]) + (aMatrix_C[1, 5] * aState_x_next[5]) + (aMatrix_C[1, 6] * aState_x_next[6]) + (aMatrix_C[1, 7] * aState_x_next[7]) + (aMatrix_C[1, 8] * aState_x_next[8]));
aInnov_e[2] := aMeas_y[2] - ((aMatrix_C[2, 1] * aState_x_next[1]) + (aMatrix_C[2, 2] * aState_x_next[2]) + (aMatrix_C[2, 3] * aState_x_next[3]) + (aMatrix_C[2, 4] * aState_x_next[4]) + (aMatrix_C[2, 5] * aState_x_next[5]) + (aMatrix_C[2, 6] * aState_x_next[6]) + (aMatrix_C[2, 7] * aState_x_next[7]) + (aMatrix_C[2, 8] * aState_x_next[8]));
aInnov_e[3] := aMeas_y[3] - ((aMatrix_C[3, 1] * aState_x_next[1]) + (aMatrix_C[3, 2] * aState_x_next[2]) + (aMatrix_C[3, 3] * aState_x_next[3]) + (aMatrix_C[3, 4] * aState_x_next[4]) + (aMatrix_C[3, 5] * aState_x_next[5]) + (aMatrix_C[3, 6] * aState_x_next[6]) + (aMatrix_C[3, 7] * aState_x_next[7]) + (aMatrix_C[3, 8] * aState_x_next[8]));
aInnov_e[4] := aMeas_y[4] - ((aMatrix_C[4, 1] * aState_x_next[1]) + (aMatrix_C[4, 2] * aState_x_next[2]) + (aMatrix_C[4, 3] * aState_x_next[3]) + (aMatrix_C[4, 4] * aState_x_next[4]) + (aMatrix_C[4, 5] * aState_x_next[5]) + (aMatrix_C[4, 6] * aState_x_next[6]) + (aMatrix_C[4, 7] * aState_x_next[7]) + (aMatrix_C[4, 8] * aState_x_next[8]));
aInnov_e[5] := aMeas_y[5] - ((aMatrix_C[5, 1] * aState_x_next[1]) + (aMatrix_C[5, 2] * aState_x_next[2]) + (aMatrix_C[5, 3] * aState_x_next[3]) + (aMatrix_C[5, 4] * aState_x_next[4]) + (aMatrix_C[5, 5] * aState_x_next[5]) + (aMatrix_C[5, 6] * aState_x_next[6]) + (aMatrix_C[5, 7] * aState_x_next[7]) + (aMatrix_C[5, 8] * aState_x_next[8]));

(* Correct state vector with Kalman gain matrix: x_est = x_pred + L * e *)
aState_x_est[1] := aState_x_next[1] + (aMatrix_L[1, 1] * aInnov_e[1]) + (aMatrix_L[1, 2] * aInnov_e[2]) + (aMatrix_L[1, 3] * aInnov_e[3]) + (aMatrix_L[1, 4] * aInnov_e[4]) + (aMatrix_L[1, 5] * aInnov_e[5]);
aState_x_est[2] := aState_x_next[2] + (aMatrix_L[2, 1] * aInnov_e[1]) + (aMatrix_L[2, 2] * aInnov_e[2]) + (aMatrix_L[2, 3] * aInnov_e[3]) + (aMatrix_L[2, 4] * aInnov_e[4]) + (aMatrix_L[2, 5] * aInnov_e[5]);
aState_x_est[3] := aState_x_next[3] + (aMatrix_L[3, 1] * aInnov_e[1]) + (aMatrix_L[3, 2] * aInnov_e[2]) + (aMatrix_L[3, 3] * aInnov_e[3]) + (aMatrix_L[3, 4] * aInnov_e[4]) + (aMatrix_L[3, 5] * aInnov_e[5]);
aState_x_est[4] := aState_x_next[4] + (aMatrix_L[4, 1] * aInnov_e[1]) + (aMatrix_L[4, 2] * aInnov_e[2]) + (aMatrix_L[4, 3] * aInnov_e[3]) + (aMatrix_L[4, 4] * aInnov_e[4]) + (aMatrix_L[4, 5] * aInnov_e[5]);
aState_x_est[5] := aState_x_next[5] + (aMatrix_L[5, 1] * aInnov_e[1]) + (aMatrix_L[5, 2] * aInnov_e[2]) + (aMatrix_L[5, 3] * aInnov_e[3]) + (aMatrix_L[5, 4] * aInnov_e[4]) + (aMatrix_L[5, 5] * aInnov_e[5]);
aState_x_est[6] := aState_x_next[6] + (aMatrix_L[6, 1] * aInnov_e[1]) + (aMatrix_L[6, 2] * aInnov_e[2]) + (aMatrix_L[6, 3] * aInnov_e[3]) + (aMatrix_L[6, 4] * aInnov_e[4]) + (aMatrix_L[6, 5] * aInnov_e[5]);
aState_x_est[7] := aState_x_next[7] + (aMatrix_L[7, 1] * aInnov_e[1]) + (aMatrix_L[7, 2] * aInnov_e[2]) + (aMatrix_L[7, 3] * aInnov_e[3]) + (aMatrix_L[7, 4] * aInnov_e[4]) + (aMatrix_L[7, 5] * aInnov_e[5]);
aState_x_est[8] := aState_x_next[8] + (aMatrix_L[8, 1] * aInnov_e[1]) + (aMatrix_L[8, 2] * aInnov_e[2]) + (aMatrix_L[8, 3] * aInnov_e[3]) + (aMatrix_L[8, 4] * aInnov_e[4]) + (aMatrix_L[8, 5] * aInnov_e[5]);

(* Commit estimated state for next scan cycle *)
aState_x[1] := aState_x_est[1];
aState_x[2] := aState_x_est[2];
aState_x[3] := aState_x_est[3];
aState_x[4] := aState_x_est[4];
aState_x[5] := aState_x_est[5];
aState_x[6] := aState_x_est[6];
aState_x[7] := aState_x_est[7];
aState_x[8] := aState_x_est[8];

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.7: NON-NEWTONIAN CROSS-WLF POLYMER MELT RHEOLOGY MODEL                                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Cross-WLF Characteristic Material Parameters for Injection-Grade PET Resin (Intrinsic Viscosity IV = 0.82 dl/g) *)
fCrossWLF_D1 := 1.85E11; (* Zero-shear viscosity scaling factor D1 [Pa.s] *)
fCrossWLF_D2 := 343.15; (* Reference transition temperature D2 [K] (70.0 [deg C]) *)
fCrossWLF_D3 := 0.000000; (* Pressure dependence coefficient D3 [K/Pa] *)
fCrossWLF_A1 := 28.500; (* WLF empirical temperature shift factor A1 [-] *)
fCrossWLF_A2 := 51.600; (* WLF empirical temperature shift factor A2 [K] *)
fCrossWLF_TauStar := 42000.0; (* Critical shear stress transition threshold tau* [Pa] *)
fCrossWLF_n := 0.320; (* Power-law pseudo-plastic shear thinning index n [-] *)

(* Step 1: Compute apparent shear rate in hot runner nozzle gate orifice *)
(* Gate Orifice Radius R_gate = 1.20 [mm], Screw Cross-Section Area A_screw = 113.10 [cm2] *)
fCalc_MeltShearRate_inv_s := (4.0 * (113.10 * ABS(aState_x[2]) * 0.1)) / (3.14159 * 0.001728);
IF fCalc_MeltShearRate_inv_s < 1.0 THEN
    fCalc_MeltShearRate_inv_s := 1.0; (* Lower clamp to prevent numerical singularity at rest [1/s] *)
END_IF;

(* Step 2: Compute Temperature-Shifted Zero-Shear Viscosity eta_0 via WLF Formulation *)
(* Convert melt temperature from [deg C] to Absolute Kelvin [K] *)
(* Delta T = T_melt - (D2 + D3 * P_melt) *)
fCalc_ZeroShearVisc_Pa_s := fCrossWLF_D1 * EXP(- (fCrossWLF_A1 * ((fVoted_HRMasterTemp_degC + 273.15) - fCrossWLF_D2)) / (fCrossWLF_A2 + ((fVoted_HRMasterTemp_degC + 273.15) - fCrossWLF_D2)));
IF fCalc_ZeroShearVisc_Pa_s < 10.0 THEN
    fCalc_ZeroShearVisc_Pa_s := 10.0; (* Lower physical clamp for super-heated melt [Pa.s] *)
ELSIF fCalc_ZeroShearVisc_Pa_s > 1.0E7 THEN
    fCalc_ZeroShearVisc_Pa_s := 1.0E7; (* Upper physical clamp for solidified resin [Pa.s] *)
END_IF;

(* Step 3: Compute Cross-WLF Effective Dynamic Viscosity eta(gamma_dot, T, P) *)
(* eta = eta_0 / (1.0 + (eta_0 * gamma_dot / tau_star)^(1 - n)) *)
fCalc_EffectiveVisc_Pa_s := fCalc_ZeroShearVisc_Pa_s / (1.0 + EXPT((fCalc_ZeroShearVisc_Pa_s * fCalc_MeltShearRate_inv_s / fCrossWLF_TauStar), (1.0 - fCrossWLF_n)));

(* Step 4: Hot Runner 12-Branch Hydrodynamic Pressure Loss & Shear Heating Dissipation *)
(* Hot Runner Zone 1 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[1] > 100.0 THEN
    fHR_PID_Deriv_1 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 1 [Pa] *)
END_IF;
(* Hot Runner Zone 2 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[2] > 100.0 THEN
    fHR_PID_Deriv_2 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 2 [Pa] *)
END_IF;
(* Hot Runner Zone 3 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[3] > 100.0 THEN
    fHR_PID_Deriv_3 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 3 [Pa] *)
END_IF;
(* Hot Runner Zone 4 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[4] > 100.0 THEN
    fHR_PID_Deriv_4 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 4 [Pa] *)
END_IF;
(* Hot Runner Zone 5 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[5] > 100.0 THEN
    fHR_PID_Deriv_5 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 5 [Pa] *)
END_IF;
(* Hot Runner Zone 6 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[6] > 100.0 THEN
    fHR_PID_Deriv_6 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 6 [Pa] *)
END_IF;
(* Hot Runner Zone 7 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[7] > 100.0 THEN
    fHR_PID_Deriv_7 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 7 [Pa] *)
END_IF;
(* Hot Runner Zone 8 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[8] > 100.0 THEN
    fHR_PID_Deriv_8 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 8 [Pa] *)
END_IF;
(* Hot Runner Zone 9 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[9] > 100.0 THEN
    fHR_PID_Deriv_9 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 9 [Pa] *)
END_IF;
(* Hot Runner Zone 10 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[10] > 100.0 THEN
    fHR_PID_Deriv_10 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 10 [Pa] *)
END_IF;
(* Hot Runner Zone 11 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[11] > 100.0 THEN
    fHR_PID_Deriv_11 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 11 [Pa] *)
END_IF;
(* Hot Runner Zone 12 Branch Rheological Balance *)
(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)
(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)
(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)
IF aRaw_HRZoneTemp_degC[12] > 100.0 THEN
    fHR_PID_Deriv_12 := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone 12 [Pa] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.8: COMPRESSIBLE TAIT EQUATION OF STATE (p-v-T VOLUMETRIC SHRINKAGE)                   *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Tait Equation of State Parameters for Semi-Crystalline PET Polymer *)
fTait_b1m := 0.000825; (* Specific volume intercept b1m [m3/kg] *)
fTait_b2m := 0.00000058; (* Temperature expansion coefficient b2m [m3/(kg.K)] *)
fTait_b3m := 210000000.0; (* Pressure scale coefficient b3m [Pa] (2,100 [bar]) *)
fTait_b4m := 0.00420; (* Pressure thermal decay coefficient b4m [1/K] *)
fTait_C_Universal := 0.0894; (* Dimensionless universal Tait logarithmic constant [-] *)

(* Step 1: Calculate zero-pressure polymer specific volume v_0(T) *)
fCalc_SpecificVolume_cm3_g := (fTait_b1m + fTait_b2m * (fVoted_HRMasterTemp_degC - 20.0)) * 1000.0;

(* Step 2: Compute Tait pressure sensitivity parameter B(T) [Pa] *)
(* B(T) = b3m * exp(-b4m * (T - 20)) *)
(* Step 3: Compressible specific volume v(P, T) under in-cavity packing pressure *)
(* v(P, T) = v_0(T) * [1.0 - C * ln(1.0 + P_cav / B(T))] *)
fCalc_SpecificVolume_cm3_g := fCalc_SpecificVolume_cm3_g * (1.0 - (fTait_C_Universal * LN(1.0 + ((aState_x[5] * 1.0E5) / (fTait_b3m * EXP(- fTait_b4m * (fVoted_HRMasterTemp_degC - 20.0)))))));

(* Step 4: Calculate compressed melt density in mold cavity *)
IF fCalc_SpecificVolume_cm3_g > 0.10 THEN
    fCalc_PolymerDensity_kg_m3 := 1000.0 / fCalc_SpecificVolume_cm3_g;
ELSE
    fCalc_PolymerDensity_kg_m3 := 1335.0; (* Standard nominal solid amorphous PET density [kg/m3] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 2.9: 1D RADIAL FOURIER CYLINDRICAL HEAT CONDUCTION PREFORM GATE FREEZE MESH            *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 16-Node Finite Difference Mesh through Preform Gate Radius R_gate = 1.20 [mm] *)
(* Radial node spacing dr = 1.20 [mm] / 15 = 0.080 [mm] = 8.0E-5 [m] *)
(* PET Thermal Properties: k = 0.24 [W/(m.K)], cp = 2,150.0 [J/(kg.K)], rho = 1,335.0 [kg/m3] *)
(* Thermal Diffusivity alpha = k / (rho * cp) = 0.24 / (1335.0 * 2150.0) = 8.36E-8 [m2/s] *)
fPET_ThermalConductivity_W_mK := 0.24;
fPET_SpecificHeat_J_kgK := 2150.0;

(* Discrete Time-Step Fourier Formulation: Ts = 0.001 [s] *)
(* Node 1: Centerline Symmetry Boundary (r = 0): dT/dt = 4 * alpha * (T_2 - T_1) / dr^2 *)
aGateNodeTemp_degC[1] := aGateNodeTemp_degC[1] + (0.001 * ((4.0 * 8.36E-8) / 0.0000000064) * (aGateNodeTemp_degC[2] - aGateNodeTemp_degC[1]));

(* Nodes 2 to 15: Cylindrical 1D Radial Interior Conduction Nodes *)
(* Node 2: Radial position r = 0.080 [mm] *)
aGateNodeTemp_degC[2] := aGateNodeTemp_degC[2] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[3] - (2.0 * aGateNodeTemp_degC[2]) + aGateNodeTemp_degC[1]) / 0.0000000064) + ((1.0 / 0.000080) * ((aGateNodeTemp_degC[3] - aGateNodeTemp_degC[1]) / 0.000160))));
(* Node 3: Radial position r = 0.160 [mm] *)
aGateNodeTemp_degC[3] := aGateNodeTemp_degC[3] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[4] - (2.0 * aGateNodeTemp_degC[3]) + aGateNodeTemp_degC[2]) / 0.0000000064) + ((1.0 / 0.000160) * ((aGateNodeTemp_degC[4] - aGateNodeTemp_degC[2]) / 0.000160))));
(* Node 4: Radial position r = 0.240 [mm] *)
aGateNodeTemp_degC[4] := aGateNodeTemp_degC[4] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[5] - (2.0 * aGateNodeTemp_degC[4]) + aGateNodeTemp_degC[3]) / 0.0000000064) + ((1.0 / 0.000240) * ((aGateNodeTemp_degC[5] - aGateNodeTemp_degC[3]) / 0.000160))));
(* Node 5: Radial position r = 0.320 [mm] *)
aGateNodeTemp_degC[5] := aGateNodeTemp_degC[5] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[6] - (2.0 * aGateNodeTemp_degC[5]) + aGateNodeTemp_degC[4]) / 0.0000000064) + ((1.0 / 0.000320) * ((aGateNodeTemp_degC[6] - aGateNodeTemp_degC[4]) / 0.000160))));
(* Node 6: Radial position r = 0.400 [mm] *)
aGateNodeTemp_degC[6] := aGateNodeTemp_degC[6] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[7] - (2.0 * aGateNodeTemp_degC[6]) + aGateNodeTemp_degC[5]) / 0.0000000064) + ((1.0 / 0.000400) * ((aGateNodeTemp_degC[7] - aGateNodeTemp_degC[5]) / 0.000160))));
(* Node 7: Radial position r = 0.480 [mm] *)
aGateNodeTemp_degC[7] := aGateNodeTemp_degC[7] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[8] - (2.0 * aGateNodeTemp_degC[7]) + aGateNodeTemp_degC[6]) / 0.0000000064) + ((1.0 / 0.000480) * ((aGateNodeTemp_degC[8] - aGateNodeTemp_degC[6]) / 0.000160))));
(* Node 8: Radial position r = 0.560 [mm] *)
aGateNodeTemp_degC[8] := aGateNodeTemp_degC[8] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[9] - (2.0 * aGateNodeTemp_degC[8]) + aGateNodeTemp_degC[7]) / 0.0000000064) + ((1.0 / 0.000560) * ((aGateNodeTemp_degC[9] - aGateNodeTemp_degC[7]) / 0.000160))));
(* Node 9: Radial position r = 0.640 [mm] *)
aGateNodeTemp_degC[9] := aGateNodeTemp_degC[9] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[10] - (2.0 * aGateNodeTemp_degC[9]) + aGateNodeTemp_degC[8]) / 0.0000000064) + ((1.0 / 0.000640) * ((aGateNodeTemp_degC[10] - aGateNodeTemp_degC[8]) / 0.000160))));
(* Node 10: Radial position r = 0.720 [mm] *)
aGateNodeTemp_degC[10] := aGateNodeTemp_degC[10] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[11] - (2.0 * aGateNodeTemp_degC[10]) + aGateNodeTemp_degC[9]) / 0.0000000064) + ((1.0 / 0.000720) * ((aGateNodeTemp_degC[11] - aGateNodeTemp_degC[9]) / 0.000160))));
(* Node 11: Radial position r = 0.800 [mm] *)
aGateNodeTemp_degC[11] := aGateNodeTemp_degC[11] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[12] - (2.0 * aGateNodeTemp_degC[11]) + aGateNodeTemp_degC[10]) / 0.0000000064) + ((1.0 / 0.000800) * ((aGateNodeTemp_degC[12] - aGateNodeTemp_degC[10]) / 0.000160))));
(* Node 12: Radial position r = 0.880 [mm] *)
aGateNodeTemp_degC[12] := aGateNodeTemp_degC[12] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[13] - (2.0 * aGateNodeTemp_degC[12]) + aGateNodeTemp_degC[11]) / 0.0000000064) + ((1.0 / 0.000880) * ((aGateNodeTemp_degC[13] - aGateNodeTemp_degC[11]) / 0.000160))));
(* Node 13: Radial position r = 0.960 [mm] *)
aGateNodeTemp_degC[13] := aGateNodeTemp_degC[13] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[14] - (2.0 * aGateNodeTemp_degC[13]) + aGateNodeTemp_degC[12]) / 0.0000000064) + ((1.0 / 0.000960) * ((aGateNodeTemp_degC[14] - aGateNodeTemp_degC[12]) / 0.000160))));
(* Node 14: Radial position r = 1.040 [mm] *)
aGateNodeTemp_degC[14] := aGateNodeTemp_degC[14] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[15] - (2.0 * aGateNodeTemp_degC[14]) + aGateNodeTemp_degC[13]) / 0.0000000064) + ((1.0 / 0.001040) * ((aGateNodeTemp_degC[15] - aGateNodeTemp_degC[13]) / 0.000160))));
(* Node 15: Radial position r = 1.120 [mm] *)
aGateNodeTemp_degC[15] := aGateNodeTemp_degC[15] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[16] - (2.0 * aGateNodeTemp_degC[15]) + aGateNodeTemp_degC[14]) / 0.0000000064) + ((1.0 / 0.001120) * ((aGateNodeTemp_degC[16] - aGateNodeTemp_degC[14]) / 0.000160))));

(* Node 16: Outer Surface Contact with Chilled Mold Steel (R_gate = 1.20 [mm]) *)
aGateNodeTemp_degC[16] := fRaw_ChilledWaterSupplyTemp_degC + 2.50; (* Boundary pinned to chilled water temperature [deg C] *)

(* Extract Gate Core Centerline Residual Temperature *)
fGateFreezeCoreTemp_degC := aGateNodeTemp_degC[1];
IF fGateFreezeCoreTemp_degC <= 135.0 THEN
    (* Preform gate has cooled below the crystallization/solidification boundary: Gate is completely frozen *)
    bGateFreezeComplete := TRUE;
ELSE
    bGateFreezeComplete := FALSE;
END_IF;


(*
 * ====================================================================================================================
 * PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) & DYNAMIC V/P SWITCHOVER OBSERVER
 * ====================================================================================================================
 * Receding Horizon Model Predictive Control Formulation:
 *   Prediction Horizon N = 8 time steps (8 [ms] forward prediction window)
 *   State Penalty Matrix Q (8x8 diagonal): [10.0, 50.0, 5.0, 8.0, 25.0, 15.0, 2.0, 1.0]
 *   Actuator Effort Penalty Matrix R (4x4 diagonal): [0.10, 0.05, 0.08, 0.02]
 *   Terminal Cost Matrix P (8x8 diagonal): [20.0, 100.0, 10.0, 16.0, 50.0, 30.0, 4.0, 2.0]
 *   Unrolled Forward State Simulation: x_pred[k+1] = A * x_pred[k] + B * u_plan[k] (k = 0..7)
 *   Unrolled Backward Adjoint Costate Recursion: lambda[k] = A^T * lambda[k+1] + Q * (x[k] - x_ref[k])
 *   Projected Gradient Descent (PGD) Update: u_cand[k] = u_plan[k] - alpha * (R * u[k] + B^T * lambda[k+1])
 * Dynamic Sub-Millisecond Velocity-to-Pressure (V/P) Transfer Switchover Observer:
 *   Continuous evaluation of screw position, hydraulic pressure, cavity peak pressure, and dP/dt derivative
 * Hot Runner Thermal Balancing:
 *   12 Independent Industrial PID Temperature Loops with anti-windup and derivative filter
 * ====================================================================================================================
 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.1: MPC PENALTY MATRICES INITIALIZATION & STEP SIZE DEFINITION                          *)
(* ---------------------------------------------------------------------------------------------------- *)
aMPC_Weight_Q[1] := 10.00; (* State x1 penalty: Screw position error [mm] *)
aMPC_Weight_Q[2] := 50.00; (* State x2 penalty: Ram injection velocity error [mm/s] *)
aMPC_Weight_Q[3] := 5.00;  (* State x3 penalty: Hydraulic injection pressure error [bar] *)
aMPC_Weight_Q[4] := 8.00;  (* State x4 penalty: Barrel nozzle melt pressure error [bar] *)
aMPC_Weight_Q[5] := 25.00; (* State x5 penalty: Mold cavity pressure error [bar] *)
aMPC_Weight_Q[6] := 15.00; (* State x6 penalty: Melt front position error [mm] *)
aMPC_Weight_Q[7] := 2.00;  (* State x7 penalty: Solidified skin shell thickness [mm] *)
aMPC_Weight_Q[8] := 1.00;  (* State x8 penalty: Hot runner temperature error [deg C] *)

aMPC_Weight_R[1] := 0.100; (* Control u1 effort penalty: Moog servo valve command [%] *)
aMPC_Weight_R[2] := 0.050; (* Control u2 effort penalty: Electric screw speed [rpm] *)
aMPC_Weight_R[3] := 0.080; (* Control u3 effort penalty: Proportional backpressure valve [%] *)
aMPC_Weight_R[4] := 0.020; (* Control u4 effort penalty: Hot runner heater power [%] *)

aMPC_Weight_P[1] := 20.00; (* Terminal state x1 penalty [mm] *)
aMPC_Weight_P[2] := 100.00; (* Terminal state x2 penalty [mm/s] *)
aMPC_Weight_P[3] := 10.00; (* Terminal state x3 penalty [bar] *)
aMPC_Weight_P[4] := 16.00; (* Terminal state x4 penalty [bar] *)
aMPC_Weight_P[5] := 50.00; (* Terminal state x5 penalty [bar] *)
aMPC_Weight_P[6] := 30.00; (* Terminal state x6 penalty [mm] *)
aMPC_Weight_P[7] := 4.00;  (* Terminal state x7 penalty [mm] *)
aMPC_Weight_P[8] := 2.00;  (* Terminal state x8 penalty [deg C] *)

fMPC_StepSize_Alpha := 0.00045; (* Projected gradient descent convergence learning rate alpha *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.2: GENERATION OF FORWARD REFERENCE TRAJECTORY (x_ref[0..8])                            *)
(* ---------------------------------------------------------------------------------------------------- *)
FOR nLoopIdx_MPC := 0 TO 8 DO
    (* Screw position reference *)
    aMPC_x_ref[nLoopIdx_MPC, 1] := aState_x[1] - (REAL_TO_REAL(nLoopIdx_MPC) * 0.001 * aState_x[2]);
    (* Velocity reference based on active injection phase *)
    IF (nInjectionMoldingPhase = 4) AND (NOT bOut_VPSwitchoverOccurred) THEN
        (* High-speed filling: Follow active velocity profile step *)
        CASE nActiveInjVelStep OF
            1: aMPC_x_ref[nLoopIdx_MPC, 2] := fSet_InjVel_Step1_mms;
            2: aMPC_x_ref[nLoopIdx_MPC, 2] := fSet_InjVel_Step2_mms;
            3: aMPC_x_ref[nLoopIdx_MPC, 2] := fSet_InjVel_Step3_mms;
            4: aMPC_x_ref[nLoopIdx_MPC, 2] := fSet_InjVel_Step4_mms;
            5: aMPC_x_ref[nLoopIdx_MPC, 2] := fSet_InjVel_Step5_mms;
            ELSE aMPC_x_ref[nLoopIdx_MPC, 2] := 150.0;
        END_CASE;
        aMPC_x_ref[nLoopIdx_MPC, 3] := 120.0; (* Nominal pressure envelope during fill [bar] *)
    ELSIF nInjectionMoldingPhase = 6 THEN
        (* Holding / Packing phase: Velocity decays to zero, track target holding pressure *)
        aMPC_x_ref[nLoopIdx_MPC, 2] := 0.0;
        CASE nActiveHoldPressStep OF
            1: aMPC_x_ref[nLoopIdx_MPC, 3] := fSet_HoldPress_Step1_bar;
            2: aMPC_x_ref[nLoopIdx_MPC, 3] := fSet_HoldPress_Step2_bar;
            3: aMPC_x_ref[nLoopIdx_MPC, 3] := fSet_HoldPress_Step3_bar;
            ELSE aMPC_x_ref[nLoopIdx_MPC, 3] := 600.0;
        END_CASE;
    ELSE
        aMPC_x_ref[nLoopIdx_MPC, 2] := 0.0;
        aMPC_x_ref[nLoopIdx_MPC, 3] := 10.0;
    END_IF;
    aMPC_x_ref[nLoopIdx_MPC, 4] := aMPC_x_ref[nLoopIdx_MPC, 3] * 1.875; (* Target melt pressure [bar] *)
    aMPC_x_ref[nLoopIdx_MPC, 5] := aMPC_x_ref[nLoopIdx_MPC, 4] * 0.450; (* Target cavity pressure [bar] *)
    aMPC_x_ref[nLoopIdx_MPC, 6] := 145.0; (* Full preform cavity flow length [mm] *)
    aMPC_x_ref[nLoopIdx_MPC, 7] := 1.25;  (* Target solidified skin shell thickness [mm] *)
    aMPC_x_ref[nLoopIdx_MPC, 8] := aSet_HRZoneTemp_degC[1]; (* Master hot runner setpoint [deg C] *)
END_FOR;

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.3: UNROLLED FORWARD STATE SIMULATION (k = 0 TO 7)                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Initialize prediction horizon starting point with current cyber-physical state estimate *)
aMPC_x_pred[0, 1] := aState_x[1];
aMPC_x_pred[0, 2] := aState_x[2];
aMPC_x_pred[0, 3] := aState_x[3];
aMPC_x_pred[0, 4] := aState_x[4];
aMPC_x_pred[0, 5] := aState_x[5];
aMPC_x_pred[0, 6] := aState_x[6];
aMPC_x_pred[0, 7] := aState_x[7];
aMPC_x_pred[0, 8] := aState_x[8];

(* Forward Prediction Horizon Step k = 0 -> 1 *)
aMPC_x_pred[1, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[0, 4]);
aMPC_x_pred[1, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[0, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[0, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[0, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[0, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[0, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[0, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[0, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[0, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[0, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[0, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[0, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[0, 4]);

(* Forward Prediction Horizon Step k = 1 -> 2 *)
aMPC_x_pred[2, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[1, 4]);
aMPC_x_pred[2, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[1, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[1, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[1, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[1, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[1, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[1, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[1, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[1, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[1, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[1, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[1, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[1, 4]);

(* Forward Prediction Horizon Step k = 2 -> 3 *)
aMPC_x_pred[3, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[2, 4]);
aMPC_x_pred[3, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[2, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[2, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[2, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[2, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[2, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[2, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[2, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[2, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[2, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[2, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[2, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[2, 4]);

(* Forward Prediction Horizon Step k = 3 -> 4 *)
aMPC_x_pred[4, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[3, 4]);
aMPC_x_pred[4, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[3, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[3, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[3, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[3, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[3, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[3, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[3, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[3, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[3, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[3, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[3, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[3, 4]);

(* Forward Prediction Horizon Step k = 4 -> 5 *)
aMPC_x_pred[5, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[4, 4]);
aMPC_x_pred[5, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[4, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[4, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[4, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[4, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[4, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[4, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[4, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[4, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[4, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[4, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[4, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[4, 4]);

(* Forward Prediction Horizon Step k = 5 -> 6 *)
aMPC_x_pred[6, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[5, 4]);
aMPC_x_pred[6, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[5, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[5, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[5, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[5, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[5, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[5, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[5, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[5, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[5, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[5, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[5, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[5, 4]);

(* Forward Prediction Horizon Step k = 6 -> 7 *)
aMPC_x_pred[7, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[6, 4]);
aMPC_x_pred[7, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[6, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[6, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[6, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[6, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[6, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[6, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[6, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[6, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[6, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[6, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[6, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[6, 4]);

(* Forward Prediction Horizon Step k = 7 -> 8 *)
aMPC_x_pred[8, 1] := (aMatrix_A[1, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[1, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[1, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[1, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[1, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[1, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[1, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[1, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[1, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[1, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[1, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[1, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 2] := (aMatrix_A[2, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[2, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[2, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[2, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[2, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[2, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[2, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[2, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[2, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[2, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[2, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[2, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 3] := (aMatrix_A[3, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[3, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[3, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[3, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[3, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[3, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[3, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[3, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[3, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[3, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[3, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[3, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 4] := (aMatrix_A[4, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[4, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[4, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[4, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[4, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[4, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[4, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[4, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[4, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[4, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[4, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[4, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 5] := (aMatrix_A[5, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[5, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[5, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[5, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[5, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[5, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[5, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[5, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[5, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[5, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[5, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[5, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 6] := (aMatrix_A[6, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[6, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[6, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[6, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[6, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[6, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[6, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[6, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[6, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[6, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[6, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[6, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 7] := (aMatrix_A[7, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[7, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[7, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[7, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[7, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[7, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[7, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[7, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[7, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[7, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[7, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[7, 4] * aMPC_u_plan[7, 4]);
aMPC_x_pred[8, 8] := (aMatrix_A[8, 1] * aMPC_x_pred[7, 1]) + (aMatrix_A[8, 2] * aMPC_x_pred[7, 2]) + (aMatrix_A[8, 3] * aMPC_x_pred[7, 3]) + (aMatrix_A[8, 4] * aMPC_x_pred[7, 4]) + (aMatrix_A[8, 5] * aMPC_x_pred[7, 5]) + (aMatrix_A[8, 6] * aMPC_x_pred[7, 6]) + (aMatrix_A[8, 7] * aMPC_x_pred[7, 7]) + (aMatrix_A[8, 8] * aMPC_x_pred[7, 8]) + (aMatrix_B[8, 1] * aMPC_u_plan[7, 1]) + (aMatrix_B[8, 2] * aMPC_u_plan[7, 2]) + (aMatrix_B[8, 3] * aMPC_u_plan[7, 3]) + (aMatrix_B[8, 4] * aMPC_u_plan[7, 4]);

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.4: UNROLLED BACKWARD ADJOINT COSTATE RECURSION (k = 8 DOWNTO 0)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Terminal Adjoint Costate Condition: lambda[8] = P_term * (x_pred[8] - x_ref[8]) *)
aMPC_lambda[8, 1] := aMPC_Weight_P[1] * (aMPC_x_pred[8, 1] - aMPC_x_ref[8, 1]);
aMPC_lambda[8, 2] := aMPC_Weight_P[2] * (aMPC_x_pred[8, 2] - aMPC_x_ref[8, 2]);
aMPC_lambda[8, 3] := aMPC_Weight_P[3] * (aMPC_x_pred[8, 3] - aMPC_x_ref[8, 3]);
aMPC_lambda[8, 4] := aMPC_Weight_P[4] * (aMPC_x_pred[8, 4] - aMPC_x_ref[8, 4]);
aMPC_lambda[8, 5] := aMPC_Weight_P[5] * (aMPC_x_pred[8, 5] - aMPC_x_ref[8, 5]);
aMPC_lambda[8, 6] := aMPC_Weight_P[6] * (aMPC_x_pred[8, 6] - aMPC_x_ref[8, 6]);
aMPC_lambda[8, 7] := aMPC_Weight_P[7] * (aMPC_x_pred[8, 7] - aMPC_x_ref[8, 7]);
aMPC_lambda[8, 8] := aMPC_Weight_P[8] * (aMPC_x_pred[8, 8] - aMPC_x_ref[8, 8]);

(* Backward Adjoint Step k = 7: lambda[7] = A^T * lambda[8] + Q * (x[7] - x_ref[7]) *)
aMPC_lambda[7, 1] := (aMatrix_A[1, 1] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[7, 1] - aMPC_x_ref[7, 1]));
aMPC_lambda[7, 2] := (aMatrix_A[1, 2] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[7, 2] - aMPC_x_ref[7, 2]));
aMPC_lambda[7, 3] := (aMatrix_A[1, 3] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[7, 3] - aMPC_x_ref[7, 3]));
aMPC_lambda[7, 4] := (aMatrix_A[1, 4] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[7, 4] - aMPC_x_ref[7, 4]));
aMPC_lambda[7, 5] := (aMatrix_A[1, 5] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[7, 5] - aMPC_x_ref[7, 5]));
aMPC_lambda[7, 6] := (aMatrix_A[1, 6] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[7, 6] - aMPC_x_ref[7, 6]));
aMPC_lambda[7, 7] := (aMatrix_A[1, 7] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[7, 7] - aMPC_x_ref[7, 7]));
aMPC_lambda[7, 8] := (aMatrix_A[1, 8] * aMPC_lambda[8, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[8, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[8, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[8, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[8, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[8, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[8, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[8, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[7, 8] - aMPC_x_ref[7, 8]));

(* Backward Adjoint Step k = 6: lambda[6] = A^T * lambda[7] + Q * (x[6] - x_ref[6]) *)
aMPC_lambda[6, 1] := (aMatrix_A[1, 1] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[6, 1] - aMPC_x_ref[6, 1]));
aMPC_lambda[6, 2] := (aMatrix_A[1, 2] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[6, 2] - aMPC_x_ref[6, 2]));
aMPC_lambda[6, 3] := (aMatrix_A[1, 3] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[6, 3] - aMPC_x_ref[6, 3]));
aMPC_lambda[6, 4] := (aMatrix_A[1, 4] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[6, 4] - aMPC_x_ref[6, 4]));
aMPC_lambda[6, 5] := (aMatrix_A[1, 5] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[6, 5] - aMPC_x_ref[6, 5]));
aMPC_lambda[6, 6] := (aMatrix_A[1, 6] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[6, 6] - aMPC_x_ref[6, 6]));
aMPC_lambda[6, 7] := (aMatrix_A[1, 7] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[6, 7] - aMPC_x_ref[6, 7]));
aMPC_lambda[6, 8] := (aMatrix_A[1, 8] * aMPC_lambda[7, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[7, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[7, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[7, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[7, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[7, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[7, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[7, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[6, 8] - aMPC_x_ref[6, 8]));

(* Backward Adjoint Step k = 5: lambda[5] = A^T * lambda[6] + Q * (x[5] - x_ref[5]) *)
aMPC_lambda[5, 1] := (aMatrix_A[1, 1] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[5, 1] - aMPC_x_ref[5, 1]));
aMPC_lambda[5, 2] := (aMatrix_A[1, 2] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[5, 2] - aMPC_x_ref[5, 2]));
aMPC_lambda[5, 3] := (aMatrix_A[1, 3] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[5, 3] - aMPC_x_ref[5, 3]));
aMPC_lambda[5, 4] := (aMatrix_A[1, 4] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[5, 4] - aMPC_x_ref[5, 4]));
aMPC_lambda[5, 5] := (aMatrix_A[1, 5] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[5, 5] - aMPC_x_ref[5, 5]));
aMPC_lambda[5, 6] := (aMatrix_A[1, 6] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[5, 6] - aMPC_x_ref[5, 6]));
aMPC_lambda[5, 7] := (aMatrix_A[1, 7] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[5, 7] - aMPC_x_ref[5, 7]));
aMPC_lambda[5, 8] := (aMatrix_A[1, 8] * aMPC_lambda[6, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[6, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[6, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[6, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[6, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[6, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[6, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[6, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[5, 8] - aMPC_x_ref[5, 8]));

(* Backward Adjoint Step k = 4: lambda[4] = A^T * lambda[5] + Q * (x[4] - x_ref[4]) *)
aMPC_lambda[4, 1] := (aMatrix_A[1, 1] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[4, 1] - aMPC_x_ref[4, 1]));
aMPC_lambda[4, 2] := (aMatrix_A[1, 2] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[4, 2] - aMPC_x_ref[4, 2]));
aMPC_lambda[4, 3] := (aMatrix_A[1, 3] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[4, 3] - aMPC_x_ref[4, 3]));
aMPC_lambda[4, 4] := (aMatrix_A[1, 4] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[4, 4] - aMPC_x_ref[4, 4]));
aMPC_lambda[4, 5] := (aMatrix_A[1, 5] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[4, 5] - aMPC_x_ref[4, 5]));
aMPC_lambda[4, 6] := (aMatrix_A[1, 6] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[4, 6] - aMPC_x_ref[4, 6]));
aMPC_lambda[4, 7] := (aMatrix_A[1, 7] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[4, 7] - aMPC_x_ref[4, 7]));
aMPC_lambda[4, 8] := (aMatrix_A[1, 8] * aMPC_lambda[5, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[5, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[5, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[5, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[5, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[5, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[5, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[5, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[4, 8] - aMPC_x_ref[4, 8]));

(* Backward Adjoint Step k = 3: lambda[3] = A^T * lambda[4] + Q * (x[3] - x_ref[3]) *)
aMPC_lambda[3, 1] := (aMatrix_A[1, 1] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[3, 1] - aMPC_x_ref[3, 1]));
aMPC_lambda[3, 2] := (aMatrix_A[1, 2] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[3, 2] - aMPC_x_ref[3, 2]));
aMPC_lambda[3, 3] := (aMatrix_A[1, 3] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[3, 3] - aMPC_x_ref[3, 3]));
aMPC_lambda[3, 4] := (aMatrix_A[1, 4] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[3, 4] - aMPC_x_ref[3, 4]));
aMPC_lambda[3, 5] := (aMatrix_A[1, 5] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[3, 5] - aMPC_x_ref[3, 5]));
aMPC_lambda[3, 6] := (aMatrix_A[1, 6] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[3, 6] - aMPC_x_ref[3, 6]));
aMPC_lambda[3, 7] := (aMatrix_A[1, 7] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[3, 7] - aMPC_x_ref[3, 7]));
aMPC_lambda[3, 8] := (aMatrix_A[1, 8] * aMPC_lambda[4, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[4, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[4, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[4, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[4, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[4, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[4, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[4, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[3, 8] - aMPC_x_ref[3, 8]));

(* Backward Adjoint Step k = 2: lambda[2] = A^T * lambda[3] + Q * (x[2] - x_ref[2]) *)
aMPC_lambda[2, 1] := (aMatrix_A[1, 1] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[2, 1] - aMPC_x_ref[2, 1]));
aMPC_lambda[2, 2] := (aMatrix_A[1, 2] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[2, 2] - aMPC_x_ref[2, 2]));
aMPC_lambda[2, 3] := (aMatrix_A[1, 3] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[2, 3] - aMPC_x_ref[2, 3]));
aMPC_lambda[2, 4] := (aMatrix_A[1, 4] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[2, 4] - aMPC_x_ref[2, 4]));
aMPC_lambda[2, 5] := (aMatrix_A[1, 5] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[2, 5] - aMPC_x_ref[2, 5]));
aMPC_lambda[2, 6] := (aMatrix_A[1, 6] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[2, 6] - aMPC_x_ref[2, 6]));
aMPC_lambda[2, 7] := (aMatrix_A[1, 7] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[2, 7] - aMPC_x_ref[2, 7]));
aMPC_lambda[2, 8] := (aMatrix_A[1, 8] * aMPC_lambda[3, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[3, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[3, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[3, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[3, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[3, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[3, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[3, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[2, 8] - aMPC_x_ref[2, 8]));

(* Backward Adjoint Step k = 1: lambda[1] = A^T * lambda[2] + Q * (x[1] - x_ref[1]) *)
aMPC_lambda[1, 1] := (aMatrix_A[1, 1] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[1, 1] - aMPC_x_ref[1, 1]));
aMPC_lambda[1, 2] := (aMatrix_A[1, 2] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[1, 2] - aMPC_x_ref[1, 2]));
aMPC_lambda[1, 3] := (aMatrix_A[1, 3] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[1, 3] - aMPC_x_ref[1, 3]));
aMPC_lambda[1, 4] := (aMatrix_A[1, 4] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[1, 4] - aMPC_x_ref[1, 4]));
aMPC_lambda[1, 5] := (aMatrix_A[1, 5] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[1, 5] - aMPC_x_ref[1, 5]));
aMPC_lambda[1, 6] := (aMatrix_A[1, 6] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[1, 6] - aMPC_x_ref[1, 6]));
aMPC_lambda[1, 7] := (aMatrix_A[1, 7] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[1, 7] - aMPC_x_ref[1, 7]));
aMPC_lambda[1, 8] := (aMatrix_A[1, 8] * aMPC_lambda[2, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[2, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[2, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[2, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[2, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[2, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[2, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[2, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[1, 8] - aMPC_x_ref[1, 8]));

(* Backward Adjoint Step k = 0: lambda[0] = A^T * lambda[1] + Q * (x[0] - x_ref[0]) *)
aMPC_lambda[0, 1] := (aMatrix_A[1, 1] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 1] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 1] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 1] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 1] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 1] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 1] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 1] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[1] * (aMPC_x_pred[0, 1] - aMPC_x_ref[0, 1]));
aMPC_lambda[0, 2] := (aMatrix_A[1, 2] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 2] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 2] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 2] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 2] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 2] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 2] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 2] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[2] * (aMPC_x_pred[0, 2] - aMPC_x_ref[0, 2]));
aMPC_lambda[0, 3] := (aMatrix_A[1, 3] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 3] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 3] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 3] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 3] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 3] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 3] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 3] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[3] * (aMPC_x_pred[0, 3] - aMPC_x_ref[0, 3]));
aMPC_lambda[0, 4] := (aMatrix_A[1, 4] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 4] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 4] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 4] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 4] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 4] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 4] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 4] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[4] * (aMPC_x_pred[0, 4] - aMPC_x_ref[0, 4]));
aMPC_lambda[0, 5] := (aMatrix_A[1, 5] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 5] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 5] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 5] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 5] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 5] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 5] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 5] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[5] * (aMPC_x_pred[0, 5] - aMPC_x_ref[0, 5]));
aMPC_lambda[0, 6] := (aMatrix_A[1, 6] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 6] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 6] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 6] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 6] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 6] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 6] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 6] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[6] * (aMPC_x_pred[0, 6] - aMPC_x_ref[0, 6]));
aMPC_lambda[0, 7] := (aMatrix_A[1, 7] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 7] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 7] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 7] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 7] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 7] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 7] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 7] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[7] * (aMPC_x_pred[0, 7] - aMPC_x_ref[0, 7]));
aMPC_lambda[0, 8] := (aMatrix_A[1, 8] * aMPC_lambda[1, 1]) + (aMatrix_A[2, 8] * aMPC_lambda[1, 2]) + (aMatrix_A[3, 8] * aMPC_lambda[1, 3]) + (aMatrix_A[4, 8] * aMPC_lambda[1, 4]) + (aMatrix_A[5, 8] * aMPC_lambda[1, 5]) + (aMatrix_A[6, 8] * aMPC_lambda[1, 6]) + (aMatrix_A[7, 8] * aMPC_lambda[1, 7]) + (aMatrix_A[8, 8] * aMPC_lambda[1, 8]) + (aMPC_Weight_Q[8] * (aMPC_x_pred[0, 8] - aMPC_x_ref[0, 8]));

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.5: PROJECTED GRADIENT DESCENT (PGD) ACTUATOR OPTIMIZATION & SLEW CLAMPING             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Horizon Step k = 0: Compute Gradient grad_u = R * u + B^T * lambda[1] and update u_plan *)
aMPC_grad_u[0, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[0, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[1, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[1, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[1, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[1, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[1, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[1, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[1, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[1, 8]));
aMPC_u_plan[0, 1] := aMPC_u_plan[0, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[0, 1]);
aMPC_grad_u[0, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[0, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[1, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[1, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[1, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[1, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[1, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[1, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[1, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[1, 8]));
aMPC_u_plan[0, 2] := aMPC_u_plan[0, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[0, 2]);
aMPC_grad_u[0, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[0, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[1, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[1, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[1, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[1, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[1, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[1, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[1, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[1, 8]));
aMPC_u_plan[0, 3] := aMPC_u_plan[0, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[0, 3]);
aMPC_grad_u[0, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[0, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[1, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[1, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[1, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[1, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[1, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[1, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[1, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[1, 8]));
aMPC_u_plan[0, 4] := aMPC_u_plan[0, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[0, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 0 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[0, 1] > 100.0 THEN aMPC_u_plan[0, 1] := 100.0; ELSIF aMPC_u_plan[0, 1] < -100.0 THEN aMPC_u_plan[0, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[0, 2] > 140.0 THEN aMPC_u_plan[0, 2] := 140.0; ELSIF aMPC_u_plan[0, 2] < 0.0 THEN aMPC_u_plan[0, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[0, 3] > 100.0 THEN aMPC_u_plan[0, 3] := 100.0; ELSIF aMPC_u_plan[0, 3] < 0.0 THEN aMPC_u_plan[0, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[0, 4] > 100.0 THEN aMPC_u_plan[0, 4] := 100.0; ELSIF aMPC_u_plan[0, 4] < 0.0 THEN aMPC_u_plan[0, 4] := 0.0; END_IF;

(* Horizon Step k = 1: Compute Gradient grad_u = R * u + B^T * lambda[2] and update u_plan *)
aMPC_grad_u[1, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[1, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[2, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[2, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[2, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[2, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[2, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[2, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[2, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[2, 8]));
aMPC_u_plan[1, 1] := aMPC_u_plan[1, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[1, 1]);
aMPC_grad_u[1, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[1, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[2, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[2, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[2, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[2, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[2, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[2, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[2, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[2, 8]));
aMPC_u_plan[1, 2] := aMPC_u_plan[1, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[1, 2]);
aMPC_grad_u[1, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[1, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[2, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[2, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[2, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[2, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[2, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[2, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[2, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[2, 8]));
aMPC_u_plan[1, 3] := aMPC_u_plan[1, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[1, 3]);
aMPC_grad_u[1, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[1, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[2, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[2, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[2, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[2, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[2, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[2, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[2, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[2, 8]));
aMPC_u_plan[1, 4] := aMPC_u_plan[1, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[1, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 1 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[1, 1] > 100.0 THEN aMPC_u_plan[1, 1] := 100.0; ELSIF aMPC_u_plan[1, 1] < -100.0 THEN aMPC_u_plan[1, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[1, 2] > 140.0 THEN aMPC_u_plan[1, 2] := 140.0; ELSIF aMPC_u_plan[1, 2] < 0.0 THEN aMPC_u_plan[1, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[1, 3] > 100.0 THEN aMPC_u_plan[1, 3] := 100.0; ELSIF aMPC_u_plan[1, 3] < 0.0 THEN aMPC_u_plan[1, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[1, 4] > 100.0 THEN aMPC_u_plan[1, 4] := 100.0; ELSIF aMPC_u_plan[1, 4] < 0.0 THEN aMPC_u_plan[1, 4] := 0.0; END_IF;

(* Horizon Step k = 2: Compute Gradient grad_u = R * u + B^T * lambda[3] and update u_plan *)
aMPC_grad_u[2, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[2, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[3, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[3, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[3, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[3, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[3, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[3, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[3, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[3, 8]));
aMPC_u_plan[2, 1] := aMPC_u_plan[2, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[2, 1]);
aMPC_grad_u[2, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[2, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[3, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[3, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[3, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[3, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[3, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[3, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[3, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[3, 8]));
aMPC_u_plan[2, 2] := aMPC_u_plan[2, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[2, 2]);
aMPC_grad_u[2, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[2, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[3, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[3, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[3, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[3, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[3, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[3, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[3, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[3, 8]));
aMPC_u_plan[2, 3] := aMPC_u_plan[2, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[2, 3]);
aMPC_grad_u[2, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[2, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[3, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[3, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[3, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[3, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[3, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[3, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[3, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[3, 8]));
aMPC_u_plan[2, 4] := aMPC_u_plan[2, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[2, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 2 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[2, 1] > 100.0 THEN aMPC_u_plan[2, 1] := 100.0; ELSIF aMPC_u_plan[2, 1] < -100.0 THEN aMPC_u_plan[2, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[2, 2] > 140.0 THEN aMPC_u_plan[2, 2] := 140.0; ELSIF aMPC_u_plan[2, 2] < 0.0 THEN aMPC_u_plan[2, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[2, 3] > 100.0 THEN aMPC_u_plan[2, 3] := 100.0; ELSIF aMPC_u_plan[2, 3] < 0.0 THEN aMPC_u_plan[2, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[2, 4] > 100.0 THEN aMPC_u_plan[2, 4] := 100.0; ELSIF aMPC_u_plan[2, 4] < 0.0 THEN aMPC_u_plan[2, 4] := 0.0; END_IF;

(* Horizon Step k = 3: Compute Gradient grad_u = R * u + B^T * lambda[4] and update u_plan *)
aMPC_grad_u[3, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[3, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[4, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[4, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[4, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[4, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[4, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[4, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[4, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[4, 8]));
aMPC_u_plan[3, 1] := aMPC_u_plan[3, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[3, 1]);
aMPC_grad_u[3, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[3, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[4, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[4, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[4, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[4, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[4, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[4, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[4, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[4, 8]));
aMPC_u_plan[3, 2] := aMPC_u_plan[3, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[3, 2]);
aMPC_grad_u[3, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[3, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[4, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[4, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[4, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[4, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[4, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[4, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[4, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[4, 8]));
aMPC_u_plan[3, 3] := aMPC_u_plan[3, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[3, 3]);
aMPC_grad_u[3, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[3, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[4, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[4, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[4, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[4, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[4, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[4, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[4, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[4, 8]));
aMPC_u_plan[3, 4] := aMPC_u_plan[3, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[3, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 3 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[3, 1] > 100.0 THEN aMPC_u_plan[3, 1] := 100.0; ELSIF aMPC_u_plan[3, 1] < -100.0 THEN aMPC_u_plan[3, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[3, 2] > 140.0 THEN aMPC_u_plan[3, 2] := 140.0; ELSIF aMPC_u_plan[3, 2] < 0.0 THEN aMPC_u_plan[3, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[3, 3] > 100.0 THEN aMPC_u_plan[3, 3] := 100.0; ELSIF aMPC_u_plan[3, 3] < 0.0 THEN aMPC_u_plan[3, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[3, 4] > 100.0 THEN aMPC_u_plan[3, 4] := 100.0; ELSIF aMPC_u_plan[3, 4] < 0.0 THEN aMPC_u_plan[3, 4] := 0.0; END_IF;

(* Horizon Step k = 4: Compute Gradient grad_u = R * u + B^T * lambda[5] and update u_plan *)
aMPC_grad_u[4, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[4, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[5, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[5, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[5, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[5, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[5, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[5, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[5, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[5, 8]));
aMPC_u_plan[4, 1] := aMPC_u_plan[4, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[4, 1]);
aMPC_grad_u[4, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[4, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[5, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[5, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[5, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[5, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[5, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[5, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[5, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[5, 8]));
aMPC_u_plan[4, 2] := aMPC_u_plan[4, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[4, 2]);
aMPC_grad_u[4, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[4, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[5, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[5, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[5, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[5, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[5, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[5, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[5, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[5, 8]));
aMPC_u_plan[4, 3] := aMPC_u_plan[4, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[4, 3]);
aMPC_grad_u[4, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[4, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[5, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[5, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[5, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[5, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[5, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[5, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[5, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[5, 8]));
aMPC_u_plan[4, 4] := aMPC_u_plan[4, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[4, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 4 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[4, 1] > 100.0 THEN aMPC_u_plan[4, 1] := 100.0; ELSIF aMPC_u_plan[4, 1] < -100.0 THEN aMPC_u_plan[4, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[4, 2] > 140.0 THEN aMPC_u_plan[4, 2] := 140.0; ELSIF aMPC_u_plan[4, 2] < 0.0 THEN aMPC_u_plan[4, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[4, 3] > 100.0 THEN aMPC_u_plan[4, 3] := 100.0; ELSIF aMPC_u_plan[4, 3] < 0.0 THEN aMPC_u_plan[4, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[4, 4] > 100.0 THEN aMPC_u_plan[4, 4] := 100.0; ELSIF aMPC_u_plan[4, 4] < 0.0 THEN aMPC_u_plan[4, 4] := 0.0; END_IF;

(* Horizon Step k = 5: Compute Gradient grad_u = R * u + B^T * lambda[6] and update u_plan *)
aMPC_grad_u[5, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[5, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[6, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[6, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[6, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[6, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[6, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[6, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[6, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[6, 8]));
aMPC_u_plan[5, 1] := aMPC_u_plan[5, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[5, 1]);
aMPC_grad_u[5, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[5, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[6, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[6, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[6, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[6, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[6, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[6, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[6, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[6, 8]));
aMPC_u_plan[5, 2] := aMPC_u_plan[5, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[5, 2]);
aMPC_grad_u[5, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[5, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[6, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[6, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[6, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[6, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[6, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[6, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[6, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[6, 8]));
aMPC_u_plan[5, 3] := aMPC_u_plan[5, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[5, 3]);
aMPC_grad_u[5, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[5, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[6, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[6, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[6, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[6, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[6, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[6, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[6, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[6, 8]));
aMPC_u_plan[5, 4] := aMPC_u_plan[5, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[5, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 5 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[5, 1] > 100.0 THEN aMPC_u_plan[5, 1] := 100.0; ELSIF aMPC_u_plan[5, 1] < -100.0 THEN aMPC_u_plan[5, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[5, 2] > 140.0 THEN aMPC_u_plan[5, 2] := 140.0; ELSIF aMPC_u_plan[5, 2] < 0.0 THEN aMPC_u_plan[5, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[5, 3] > 100.0 THEN aMPC_u_plan[5, 3] := 100.0; ELSIF aMPC_u_plan[5, 3] < 0.0 THEN aMPC_u_plan[5, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[5, 4] > 100.0 THEN aMPC_u_plan[5, 4] := 100.0; ELSIF aMPC_u_plan[5, 4] < 0.0 THEN aMPC_u_plan[5, 4] := 0.0; END_IF;

(* Horizon Step k = 6: Compute Gradient grad_u = R * u + B^T * lambda[7] and update u_plan *)
aMPC_grad_u[6, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[6, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[7, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[7, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[7, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[7, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[7, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[7, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[7, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[7, 8]));
aMPC_u_plan[6, 1] := aMPC_u_plan[6, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[6, 1]);
aMPC_grad_u[6, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[6, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[7, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[7, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[7, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[7, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[7, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[7, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[7, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[7, 8]));
aMPC_u_plan[6, 2] := aMPC_u_plan[6, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[6, 2]);
aMPC_grad_u[6, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[6, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[7, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[7, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[7, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[7, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[7, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[7, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[7, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[7, 8]));
aMPC_u_plan[6, 3] := aMPC_u_plan[6, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[6, 3]);
aMPC_grad_u[6, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[6, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[7, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[7, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[7, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[7, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[7, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[7, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[7, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[7, 8]));
aMPC_u_plan[6, 4] := aMPC_u_plan[6, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[6, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 6 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[6, 1] > 100.0 THEN aMPC_u_plan[6, 1] := 100.0; ELSIF aMPC_u_plan[6, 1] < -100.0 THEN aMPC_u_plan[6, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[6, 2] > 140.0 THEN aMPC_u_plan[6, 2] := 140.0; ELSIF aMPC_u_plan[6, 2] < 0.0 THEN aMPC_u_plan[6, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[6, 3] > 100.0 THEN aMPC_u_plan[6, 3] := 100.0; ELSIF aMPC_u_plan[6, 3] < 0.0 THEN aMPC_u_plan[6, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[6, 4] > 100.0 THEN aMPC_u_plan[6, 4] := 100.0; ELSIF aMPC_u_plan[6, 4] < 0.0 THEN aMPC_u_plan[6, 4] := 0.0; END_IF;

(* Horizon Step k = 7: Compute Gradient grad_u = R * u + B^T * lambda[8] and update u_plan *)
aMPC_grad_u[7, 1] := (aMPC_Weight_R[1] * aMPC_u_plan[7, 1]) + ((aMatrix_B[1, 1] * aMPC_lambda[8, 1]) + (aMatrix_B[2, 1] * aMPC_lambda[8, 2]) + (aMatrix_B[3, 1] * aMPC_lambda[8, 3]) + (aMatrix_B[4, 1] * aMPC_lambda[8, 4]) + (aMatrix_B[5, 1] * aMPC_lambda[8, 5]) + (aMatrix_B[6, 1] * aMPC_lambda[8, 6]) + (aMatrix_B[7, 1] * aMPC_lambda[8, 7]) + (aMatrix_B[8, 1] * aMPC_lambda[8, 8]));
aMPC_u_plan[7, 1] := aMPC_u_plan[7, 1] - (fMPC_StepSize_Alpha * aMPC_grad_u[7, 1]);
aMPC_grad_u[7, 2] := (aMPC_Weight_R[2] * aMPC_u_plan[7, 2]) + ((aMatrix_B[1, 2] * aMPC_lambda[8, 1]) + (aMatrix_B[2, 2] * aMPC_lambda[8, 2]) + (aMatrix_B[3, 2] * aMPC_lambda[8, 3]) + (aMatrix_B[4, 2] * aMPC_lambda[8, 4]) + (aMatrix_B[5, 2] * aMPC_lambda[8, 5]) + (aMatrix_B[6, 2] * aMPC_lambda[8, 6]) + (aMatrix_B[7, 2] * aMPC_lambda[8, 7]) + (aMatrix_B[8, 2] * aMPC_lambda[8, 8]));
aMPC_u_plan[7, 2] := aMPC_u_plan[7, 2] - (fMPC_StepSize_Alpha * aMPC_grad_u[7, 2]);
aMPC_grad_u[7, 3] := (aMPC_Weight_R[3] * aMPC_u_plan[7, 3]) + ((aMatrix_B[1, 3] * aMPC_lambda[8, 1]) + (aMatrix_B[2, 3] * aMPC_lambda[8, 2]) + (aMatrix_B[3, 3] * aMPC_lambda[8, 3]) + (aMatrix_B[4, 3] * aMPC_lambda[8, 4]) + (aMatrix_B[5, 3] * aMPC_lambda[8, 5]) + (aMatrix_B[6, 3] * aMPC_lambda[8, 6]) + (aMatrix_B[7, 3] * aMPC_lambda[8, 7]) + (aMatrix_B[8, 3] * aMPC_lambda[8, 8]));
aMPC_u_plan[7, 3] := aMPC_u_plan[7, 3] - (fMPC_StepSize_Alpha * aMPC_grad_u[7, 3]);
aMPC_grad_u[7, 4] := (aMPC_Weight_R[4] * aMPC_u_plan[7, 4]) + ((aMatrix_B[1, 4] * aMPC_lambda[8, 1]) + (aMatrix_B[2, 4] * aMPC_lambda[8, 2]) + (aMatrix_B[3, 4] * aMPC_lambda[8, 3]) + (aMatrix_B[4, 4] * aMPC_lambda[8, 4]) + (aMatrix_B[5, 4] * aMPC_lambda[8, 5]) + (aMatrix_B[6, 4] * aMPC_lambda[8, 6]) + (aMatrix_B[7, 4] * aMPC_lambda[8, 7]) + (aMatrix_B[8, 4] * aMPC_lambda[8, 8]));
aMPC_u_plan[7, 4] := aMPC_u_plan[7, 4] - (fMPC_StepSize_Alpha * aMPC_grad_u[7, 4]);

(* Slew-rate and actuator hard constraint saturation for step k = 7 *)
(* Actuator 1: Moog Servo Injection Valve [-100.0 % to +100.0 %] *)
IF aMPC_u_plan[7, 1] > 100.0 THEN aMPC_u_plan[7, 1] := 100.0; ELSIF aMPC_u_plan[7, 1] < -100.0 THEN aMPC_u_plan[7, 1] := -100.0; END_IF;
(* Actuator 2: Electric Screw Dosing Speed [0.0 rpm to 140.0 rpm] *)
IF aMPC_u_plan[7, 2] > 140.0 THEN aMPC_u_plan[7, 2] := 140.0; ELSIF aMPC_u_plan[7, 2] < 0.0 THEN aMPC_u_plan[7, 2] := 0.0; END_IF;
(* Actuator 3: Proportional Backpressure Valve [0.0 % to 100.0 %] *)
IF aMPC_u_plan[7, 3] > 100.0 THEN aMPC_u_plan[7, 3] := 100.0; ELSIF aMPC_u_plan[7, 3] < 0.0 THEN aMPC_u_plan[7, 3] := 0.0; END_IF;
(* Actuator 4: Hot Runner Master Heating Duty [0.0 % to 100.0 %] *)
IF aMPC_u_plan[7, 4] > 100.0 THEN aMPC_u_plan[7, 4] := 100.0; ELSIF aMPC_u_plan[7, 4] < 0.0 THEN aMPC_u_plan[7, 4] := 0.0; END_IF;

(* Commit first step of optimal MPC control sequence to machine actuators *)
IF nInjectionMoldingPhase = 4 THEN
    (* Fill Phase: Direct command to Moog proportional servo injection valve *)
    fOut_MoogServoInjValve_Pct := aMPC_u_plan[0, 1];
ELSIF nInjectionMoldingPhase = 6 THEN
    (* Pack/Hold Phase: Controlled holding pressure servo valve modulation *)
    fOut_MoogServoInjValve_Pct := aMPC_u_plan[0, 1] * 0.85;
ELSIF nInjectionMoldingPhase = 7 THEN
    (* Plasticizing / Recovery Phase: Electric servo rotation speed & backpressure *)
    fOut_ScrewSpeedCmd_rpm := aMPC_u_plan[0, 2];
    fOut_ProportionalBackPress_Pct := aMPC_u_plan[0, 3];
ELSE
    fOut_MoogServoInjValve_Pct := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.6: ULTRA-FAST DYNAMIC VELOCITY-TO-PRESSURE (V/P) SWITCHOVER OBSERVER                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Compute High-Speed Hydraulic Pressure Derivative dP_hyd/dt [bar/s] *)
fDerivInjHydPress_bar_s := (fVoted_InjCylPress_bar - fPrevInjHydPress_bar) / 0.001;
fPrevInjHydPress_bar := fVoted_InjCylPress_bar;

(* High-Speed Fill Timer monitoring *)
tVP_FillTimer(IN := (nInjectionMoldingPhase = 4) AND (NOT bOut_VPSwitchoverOccurred), PT := REAL_TO_TIME(fSet_VP_MaxInjectionTime_s * 1000.0));

(* Evaluate Dynamic Switchover Criteria *)
(* Criterion 1: Screw Linear Position Threshold Reached *)
bVP_PosTrigger := (fVoted_ScrewPos_mm <= fSet_VP_Position_mm);

(* Criterion 2: Hydraulic Cylinder Pressure Threshold Reached *)
bVP_PressTrigger := (fVoted_InjCylPress_bar >= fSet_VP_HydPress_bar);

(* Criterion 3: In-Cavity Peak Pressure Threshold Reached (Mean or Any Cavity Overload) *)
bVP_CavPeakTrigger := (fOut_CavityPressMean_bar >= fSet_VP_CavPress_bar);
FOR nLoopIdx_Cavity := 1 TO 96 DO
    IF aRaw_CavityPress_bar[nLoopIdx_Cavity] >= (fSet_VP_CavPress_bar * 1.15) THEN
        bVP_CavPeakTrigger := TRUE; (* Preempt switchover to prevent mold flash on cavity spike *)
    END_IF;
END_FOR;

(* Criterion 4: Hydraulic Pressure Derivative Spike dP/dt Reached (Melt front volumetric pack impact) *)
bVP_DerivTrigger := (fDerivInjHydPress_bar_s >= fSet_VP_DerivThreshold_bar_per_s);

(* Dynamic Deterministic V/P Switchover Event Arbiter *)
IF (nInjectionMoldingPhase = 4) AND (NOT bOut_VPSwitchoverOccurred) THEN
    CASE nSet_VPSwitchoverMode OF
        1: (* Mode 1: Pure Screw Position Switchover *)
            IF bVP_PosTrigger OR bVP_CavPeakTrigger THEN
                bOut_VPSwitchoverOccurred := TRUE;
            END_IF;
        2: (* Mode 2: Hydraulic Cylinder Pressure Switchover *)
            IF bVP_PressTrigger OR bVP_PosTrigger THEN
                bOut_VPSwitchoverOccurred := TRUE;
            END_IF;
        3: (* Mode 3: In-Mold Cavity Pressure Switchover *)
            IF bVP_CavPeakTrigger OR bVP_PosTrigger THEN
                bOut_VPSwitchoverOccurred := TRUE;
            END_IF;
        4: (* Mode 4: Pressure Derivative dP/dt Volumetric Shock Switchover *)
            IF (bVP_DerivTrigger AND (fVoted_ScrewPos_mm <= (fSet_VP_Position_mm + 5.0))) OR bVP_PosTrigger THEN
                bOut_VPSwitchoverOccurred := TRUE;
            END_IF;
        ELSE
            IF bVP_PosTrigger THEN
                bOut_VPSwitchoverOccurred := TRUE;
            END_IF;
    END_CASE;

    (* Capture Telemetry at the Exact Millisecond of V/P Switchover *)
    IF bOut_VPSwitchoverOccurred THEN
        fOut_ActualVP_Position_mm := fVoted_ScrewPos_mm;
        fOut_ActualVP_HydPress_bar := fVoted_InjCylPress_bar;
        fOut_ActualVP_CavPress_bar := fOut_CavityPressMean_bar;
        fOut_ActualFillTime_s := TIME_TO_REAL(tVP_FillTimer.ET) / 1000.0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SUB-SECTION 3.7: 12-ZONE HOT RUNNER CLOSED-LOOP PID TEMPERATURE REGULATION                          *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Hot Runner Zone 1 PID Temperature Controller *)
fHR_PID_Err_1_degC := aSet_HRZoneTemp_degC[1] - aRaw_HRZoneTemp_degC[1];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_1 := fHR_PID_Integ_1 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_1_degC);
IF fHR_PID_Integ_1 > 100.0 THEN
    fHR_PID_Integ_1 := 100.0;
ELSIF fHR_PID_Integ_1 < 0.0 THEN
    fHR_PID_Integ_1 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_1 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_1 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[1] - fHR_PID_PrevTemp_1));
fHR_PID_PrevTemp_1 := aRaw_HRZoneTemp_degC[1];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_1_Pct := (3.20 * fHR_PID_Err_1_degC) + fHR_PID_Integ_1 + fHR_PID_Deriv_1 + (0.12 * (aSet_HRZoneTemp_degC[1] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_1_Pct > 100.0 THEN
    aOut_HRHeater_PWM[1] := 100.0;
ELSIF fHR_PID_Out_1_Pct < 0.0 THEN
    aOut_HRHeater_PWM[1] := 0.0;
ELSE
    aOut_HRHeater_PWM[1] := fHR_PID_Out_1_Pct;
END_IF;

(* Hot Runner Zone 2 PID Temperature Controller *)
fHR_PID_Err_2_degC := aSet_HRZoneTemp_degC[2] - aRaw_HRZoneTemp_degC[2];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_2 := fHR_PID_Integ_2 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_2_degC);
IF fHR_PID_Integ_2 > 100.0 THEN
    fHR_PID_Integ_2 := 100.0;
ELSIF fHR_PID_Integ_2 < 0.0 THEN
    fHR_PID_Integ_2 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_2 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_2 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[2] - fHR_PID_PrevTemp_2));
fHR_PID_PrevTemp_2 := aRaw_HRZoneTemp_degC[2];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_2_Pct := (3.20 * fHR_PID_Err_2_degC) + fHR_PID_Integ_2 + fHR_PID_Deriv_2 + (0.12 * (aSet_HRZoneTemp_degC[2] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_2_Pct > 100.0 THEN
    aOut_HRHeater_PWM[2] := 100.0;
ELSIF fHR_PID_Out_2_Pct < 0.0 THEN
    aOut_HRHeater_PWM[2] := 0.0;
ELSE
    aOut_HRHeater_PWM[2] := fHR_PID_Out_2_Pct;
END_IF;

(* Hot Runner Zone 3 PID Temperature Controller *)
fHR_PID_Err_3_degC := aSet_HRZoneTemp_degC[3] - aRaw_HRZoneTemp_degC[3];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_3 := fHR_PID_Integ_3 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_3_degC);
IF fHR_PID_Integ_3 > 100.0 THEN
    fHR_PID_Integ_3 := 100.0;
ELSIF fHR_PID_Integ_3 < 0.0 THEN
    fHR_PID_Integ_3 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_3 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_3 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[3] - fHR_PID_PrevTemp_3));
fHR_PID_PrevTemp_3 := aRaw_HRZoneTemp_degC[3];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_3_Pct := (3.20 * fHR_PID_Err_3_degC) + fHR_PID_Integ_3 + fHR_PID_Deriv_3 + (0.12 * (aSet_HRZoneTemp_degC[3] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_3_Pct > 100.0 THEN
    aOut_HRHeater_PWM[3] := 100.0;
ELSIF fHR_PID_Out_3_Pct < 0.0 THEN
    aOut_HRHeater_PWM[3] := 0.0;
ELSE
    aOut_HRHeater_PWM[3] := fHR_PID_Out_3_Pct;
END_IF;

(* Hot Runner Zone 4 PID Temperature Controller *)
fHR_PID_Err_4_degC := aSet_HRZoneTemp_degC[4] - aRaw_HRZoneTemp_degC[4];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_4 := fHR_PID_Integ_4 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_4_degC);
IF fHR_PID_Integ_4 > 100.0 THEN
    fHR_PID_Integ_4 := 100.0;
ELSIF fHR_PID_Integ_4 < 0.0 THEN
    fHR_PID_Integ_4 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_4 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_4 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[4] - fHR_PID_PrevTemp_4));
fHR_PID_PrevTemp_4 := aRaw_HRZoneTemp_degC[4];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_4_Pct := (3.20 * fHR_PID_Err_4_degC) + fHR_PID_Integ_4 + fHR_PID_Deriv_4 + (0.12 * (aSet_HRZoneTemp_degC[4] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_4_Pct > 100.0 THEN
    aOut_HRHeater_PWM[4] := 100.0;
ELSIF fHR_PID_Out_4_Pct < 0.0 THEN
    aOut_HRHeater_PWM[4] := 0.0;
ELSE
    aOut_HRHeater_PWM[4] := fHR_PID_Out_4_Pct;
END_IF;

(* Hot Runner Zone 5 PID Temperature Controller *)
fHR_PID_Err_5_degC := aSet_HRZoneTemp_degC[5] - aRaw_HRZoneTemp_degC[5];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_5 := fHR_PID_Integ_5 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_5_degC);
IF fHR_PID_Integ_5 > 100.0 THEN
    fHR_PID_Integ_5 := 100.0;
ELSIF fHR_PID_Integ_5 < 0.0 THEN
    fHR_PID_Integ_5 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_5 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_5 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[5] - fHR_PID_PrevTemp_5));
fHR_PID_PrevTemp_5 := aRaw_HRZoneTemp_degC[5];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_5_Pct := (3.20 * fHR_PID_Err_5_degC) + fHR_PID_Integ_5 + fHR_PID_Deriv_5 + (0.12 * (aSet_HRZoneTemp_degC[5] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_5_Pct > 100.0 THEN
    aOut_HRHeater_PWM[5] := 100.0;
ELSIF fHR_PID_Out_5_Pct < 0.0 THEN
    aOut_HRHeater_PWM[5] := 0.0;
ELSE
    aOut_HRHeater_PWM[5] := fHR_PID_Out_5_Pct;
END_IF;

(* Hot Runner Zone 6 PID Temperature Controller *)
fHR_PID_Err_6_degC := aSet_HRZoneTemp_degC[6] - aRaw_HRZoneTemp_degC[6];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_6 := fHR_PID_Integ_6 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_6_degC);
IF fHR_PID_Integ_6 > 100.0 THEN
    fHR_PID_Integ_6 := 100.0;
ELSIF fHR_PID_Integ_6 < 0.0 THEN
    fHR_PID_Integ_6 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_6 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_6 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[6] - fHR_PID_PrevTemp_6));
fHR_PID_PrevTemp_6 := aRaw_HRZoneTemp_degC[6];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_6_Pct := (3.20 * fHR_PID_Err_6_degC) + fHR_PID_Integ_6 + fHR_PID_Deriv_6 + (0.12 * (aSet_HRZoneTemp_degC[6] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_6_Pct > 100.0 THEN
    aOut_HRHeater_PWM[6] := 100.0;
ELSIF fHR_PID_Out_6_Pct < 0.0 THEN
    aOut_HRHeater_PWM[6] := 0.0;
ELSE
    aOut_HRHeater_PWM[6] := fHR_PID_Out_6_Pct;
END_IF;

(* Hot Runner Zone 7 PID Temperature Controller *)
fHR_PID_Err_7_degC := aSet_HRZoneTemp_degC[7] - aRaw_HRZoneTemp_degC[7];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_7 := fHR_PID_Integ_7 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_7_degC);
IF fHR_PID_Integ_7 > 100.0 THEN
    fHR_PID_Integ_7 := 100.0;
ELSIF fHR_PID_Integ_7 < 0.0 THEN
    fHR_PID_Integ_7 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_7 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_7 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[7] - fHR_PID_PrevTemp_7));
fHR_PID_PrevTemp_7 := aRaw_HRZoneTemp_degC[7];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_7_Pct := (3.20 * fHR_PID_Err_7_degC) + fHR_PID_Integ_7 + fHR_PID_Deriv_7 + (0.12 * (aSet_HRZoneTemp_degC[7] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_7_Pct > 100.0 THEN
    aOut_HRHeater_PWM[7] := 100.0;
ELSIF fHR_PID_Out_7_Pct < 0.0 THEN
    aOut_HRHeater_PWM[7] := 0.0;
ELSE
    aOut_HRHeater_PWM[7] := fHR_PID_Out_7_Pct;
END_IF;

(* Hot Runner Zone 8 PID Temperature Controller *)
fHR_PID_Err_8_degC := aSet_HRZoneTemp_degC[8] - aRaw_HRZoneTemp_degC[8];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_8 := fHR_PID_Integ_8 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_8_degC);
IF fHR_PID_Integ_8 > 100.0 THEN
    fHR_PID_Integ_8 := 100.0;
ELSIF fHR_PID_Integ_8 < 0.0 THEN
    fHR_PID_Integ_8 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_8 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_8 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[8] - fHR_PID_PrevTemp_8));
fHR_PID_PrevTemp_8 := aRaw_HRZoneTemp_degC[8];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_8_Pct := (3.20 * fHR_PID_Err_8_degC) + fHR_PID_Integ_8 + fHR_PID_Deriv_8 + (0.12 * (aSet_HRZoneTemp_degC[8] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_8_Pct > 100.0 THEN
    aOut_HRHeater_PWM[8] := 100.0;
ELSIF fHR_PID_Out_8_Pct < 0.0 THEN
    aOut_HRHeater_PWM[8] := 0.0;
ELSE
    aOut_HRHeater_PWM[8] := fHR_PID_Out_8_Pct;
END_IF;

(* Hot Runner Zone 9 PID Temperature Controller *)
fHR_PID_Err_9_degC := aSet_HRZoneTemp_degC[9] - aRaw_HRZoneTemp_degC[9];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_9 := fHR_PID_Integ_9 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_9_degC);
IF fHR_PID_Integ_9 > 100.0 THEN
    fHR_PID_Integ_9 := 100.0;
ELSIF fHR_PID_Integ_9 < 0.0 THEN
    fHR_PID_Integ_9 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_9 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_9 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[9] - fHR_PID_PrevTemp_9));
fHR_PID_PrevTemp_9 := aRaw_HRZoneTemp_degC[9];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_9_Pct := (3.20 * fHR_PID_Err_9_degC) + fHR_PID_Integ_9 + fHR_PID_Deriv_9 + (0.12 * (aSet_HRZoneTemp_degC[9] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_9_Pct > 100.0 THEN
    aOut_HRHeater_PWM[9] := 100.0;
ELSIF fHR_PID_Out_9_Pct < 0.0 THEN
    aOut_HRHeater_PWM[9] := 0.0;
ELSE
    aOut_HRHeater_PWM[9] := fHR_PID_Out_9_Pct;
END_IF;

(* Hot Runner Zone 10 PID Temperature Controller *)
fHR_PID_Err_10_degC := aSet_HRZoneTemp_degC[10] - aRaw_HRZoneTemp_degC[10];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_10 := fHR_PID_Integ_10 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_10_degC);
IF fHR_PID_Integ_10 > 100.0 THEN
    fHR_PID_Integ_10 := 100.0;
ELSIF fHR_PID_Integ_10 < 0.0 THEN
    fHR_PID_Integ_10 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_10 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_10 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[10] - fHR_PID_PrevTemp_10));
fHR_PID_PrevTemp_10 := aRaw_HRZoneTemp_degC[10];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_10_Pct := (3.20 * fHR_PID_Err_10_degC) + fHR_PID_Integ_10 + fHR_PID_Deriv_10 + (0.12 * (aSet_HRZoneTemp_degC[10] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_10_Pct > 100.0 THEN
    aOut_HRHeater_PWM[10] := 100.0;
ELSIF fHR_PID_Out_10_Pct < 0.0 THEN
    aOut_HRHeater_PWM[10] := 0.0;
ELSE
    aOut_HRHeater_PWM[10] := fHR_PID_Out_10_Pct;
END_IF;

(* Hot Runner Zone 11 PID Temperature Controller *)
fHR_PID_Err_11_degC := aSet_HRZoneTemp_degC[11] - aRaw_HRZoneTemp_degC[11];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_11 := fHR_PID_Integ_11 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_11_degC);
IF fHR_PID_Integ_11 > 100.0 THEN
    fHR_PID_Integ_11 := 100.0;
ELSIF fHR_PID_Integ_11 < 0.0 THEN
    fHR_PID_Integ_11 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_11 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_11 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[11] - fHR_PID_PrevTemp_11));
fHR_PID_PrevTemp_11 := aRaw_HRZoneTemp_degC[11];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_11_Pct := (3.20 * fHR_PID_Err_11_degC) + fHR_PID_Integ_11 + fHR_PID_Deriv_11 + (0.12 * (aSet_HRZoneTemp_degC[11] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_11_Pct > 100.0 THEN
    aOut_HRHeater_PWM[11] := 100.0;
ELSIF fHR_PID_Out_11_Pct < 0.0 THEN
    aOut_HRHeater_PWM[11] := 0.0;
ELSE
    aOut_HRHeater_PWM[11] := fHR_PID_Out_11_Pct;
END_IF;

(* Hot Runner Zone 12 PID Temperature Controller *)
fHR_PID_Err_12_degC := aSet_HRZoneTemp_degC[12] - aRaw_HRZoneTemp_degC[12];
(* Proportional Term: Kp = 3.20 *)
(* Integral Term with Anti-Windup: Ti = 45.0 [s], Ts = 0.001 [s] *)
fHR_PID_Integ_12 := fHR_PID_Integ_12 + ((3.20 * 0.001 / 45.0) * fHR_PID_Err_12_degC);
IF fHR_PID_Integ_12 > 100.0 THEN
    fHR_PID_Integ_12 := 100.0;
ELSIF fHR_PID_Integ_12 < 0.0 THEN
    fHR_PID_Integ_12 := 0.0;
END_IF;
(* Filtered Derivative Term: Td = 8.5 [s], Filter coefficient N = 10.0 *)
fHR_PID_Deriv_12 := (8.5 / (8.5 + (10.0 * 0.001))) * fHR_PID_Deriv_12 - ((3.20 * 8.5 * 10.0 / (8.5 + (10.0 * 0.001))) * (aRaw_HRZoneTemp_degC[12] - fHR_PID_PrevTemp_12));
fHR_PID_PrevTemp_12 := aRaw_HRZoneTemp_degC[12];
(* Total PID Duty Calculation with Ambient Feedforward *)
fHR_PID_Out_12_Pct := (3.20 * fHR_PID_Err_12_degC) + fHR_PID_Integ_12 + fHR_PID_Deriv_12 + (0.12 * (aSet_HRZoneTemp_degC[12] - 25.0));
(* Output Saturation Clamp [0.0 % to 100.0 %] *)
IF fHR_PID_Out_12_Pct > 100.0 THEN
    aOut_HRHeater_PWM[12] := 100.0;
ELSIF fHR_PID_Out_12_Pct < 0.0 THEN
    aOut_HRHeater_PWM[12] := 0.0;
ELSE
    aOut_HRHeater_PWM[12] := fHR_PID_Out_12_Pct;
END_IF;


(*
 * ====================================================================================================================
 * PHASE 4: DETERMINISTIC 17-STATE PACKML FINITE STATE MACHINE & 12-PHASE OPERATIONAL EXECUTION ENGINE
 * ====================================================================================================================
 * Industry Standard ISA-TR88.00.02 (PackML) State Model:
 *   State 0:  STOPPED        - Machine stationary, all hydraulic actuators de-energized, safety drop-bar engaged
 *   State 1:  STARTING       - System pre-flight checks, accumulator pre-charge verification, heater zone soak check
 *   State 2:  IDLE           - Machine ready for automatic cycle, waiting for operator start push button
 *   State 3:  SUSPENDING     - Upstream resin feed starvation or downstream robot buffer full suspension entry
 *   State 4:  SUSPENDED      - Machine held in safe suspended dwell, hot runner temperatures maintained
 *   State 5:  UNSUSPENDING   - Resuming from suspended dwell once resin feed or part conveyor cleared
 *   State 6:  HOLDING        - Controlled transition to paused state on operator request
 *   State 7:  HELD           - Safe paused state during active shot cycle
 *   State 8:  UNHOLDING      - Resuming from held state back into active injection cycle
 *   State 9:  COMPLETING     - Active shot cycle finalizing preceding batch stop
 *   State 10: COMPLETE       - Production order shot count reached, machine parked safe
 *   State 11: RESETTING      - Clearing faults and indexing clamp/ejector back to machine home positions
 *   State 12: CLEARING       - Acknowledging critical alarms and resetting safety interlock trip latches
 *   State 13: STOPPING       - Controlled deceleration and shutdown to STOPPED state
 *   State 14: ABORTING       - Emergency fast abort on safety breach, dumping hydraulic pressure
 *   State 15: ABORTED        - Latched emergency state requiring physical clearing and reset
 *   State 16: EXECUTE        - Continuous automatic high-speed PET preform injection molding execution
 *     Phase 1:  Mold Close High-Speed Traverse with Low-Pressure Mold Protection (LPMP < 6.5 [bar])
 *     Phase 2:  Tonnage Build & Hydro-Mechanical Tie-Bar Lockup (5,000 [kN] Clamp Force)
 *     Phase 3:  Injection Carriage Advance & Sprue Bushing Contact Touch Force (80.0 [kN])
 *     Phase 4:  High-Speed Injection Fill Profile (5 Velocity Steps, Max 650 [mm/s])
 *     Phase 5:  Dynamic V/P Switchover Event & Peak Pressure Capture (< 1.0 [ms] deterministic latch)
 *     Phase 6:  Holding Pressure Packing Profile (3 Dwell Steps with Gate Freeze Observer)
 *     Phase 7:  Plasticizing Electric Screw Dosing & Proportional Backpressure Regulation
 *     Phase 8:  Decompression Melt Suck-Back Stroke (5.0 [mm])
 *     Phase 9:  In-Mold Chilled Water Cooling Dwell (8.5 [deg C] Mold Coolant)
 *     Phase 10: Mold Open High-Speed Deceleration Traverse to Daylight Clearance (1,050 [mm])
 *     Phase 11: Side-Entry Robot Traverse Enter & 96-Preform Vacuum Take-Out Handshake
 *     Phase 12: Mechanical Stripper Plate Forward & Core Air Blow Ejection
 * ====================================================================================================================
 *)

(* Top-Level Deterministic PackML Finite State Machine *)
CASE ePackMLState OF

    0: (* -------------------------------------------------------------------------------------- *)
       (* STATE 0: STOPPED                                                                       *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'STOPPED';
       fOut_MoogServoInjValve_Pct := 0.0;
       fOut_ClampFastTraverseValve_Pct := 0.0;
       fOut_ClampLockupValve_Pct := 0.0;
       fOut_CarriageCylValve_Pct := 0.0;
       fOut_ScrewSpeedCmd_rpm := 0.0;
       bOut_SafetyDumpValve_Energize := FALSE;
       bOut_DropBarRelease_Sol := FALSE;
       bOut_RobotTriggerTakeout := FALSE;
       bOut_RobotPermitEnter := FALSE;
       bOut_EjectorAirBlow_Sol := FALSE;
       bOut_StripperPlateForward := FALSE;
       nInjectionMoldingPhase := 0;

       IF bCmd_ResetAlarms AND bSafetyCircuitHealthy THEN
           ePackMLState := 11; (* Transition to RESETTING *)
       END_IF;

    1: (* -------------------------------------------------------------------------------------- *)
       (* STATE 1: STARTING                                                                      *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'STARTING';
       bOut_SafetyDumpValve_Energize := TRUE; (* Energize hydraulic main safety dump block *)
       bOut_DropBarRelease_Sol := TRUE; (* Release mechanical safety drop-bar jammer *)
       tPackML_StateDwell(IN := TRUE, PT := T#1500MS);

       (* Verify Hydraulic Accumulator Pressure & Chilled Water Supply *)
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#1500MS);
           IF (fRaw_InjectionAccumPress_bar >= 180.0) AND (fRaw_ChilledWaterSupplyPress_bar >= 3.5) THEN
               ePackMLState := 2; (* Transition to IDLE *)
           ELSE
               ePackMLState := 0; (* Insufficient pressure, return to STOPPED *)
           END_IF;
       END_IF;

    2: (* -------------------------------------------------------------------------------------- *)
       (* STATE 2: IDLE                                                                          *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'IDLE';
       fOut_MoogServoInjValve_Pct := 0.0;
       fOut_ScrewSpeedCmd_rpm := 0.0;
       nInjectionMoldingPhase := 0;

       IF bCmd_Start AND bSafetyCircuitHealthy AND bRaw_RobotInSafePosition THEN
           nInjectionMoldingPhase := 1; (* Initialize first operational injection phase *)
           ePackMLState := 16; (* Transition to EXECUTE *)
       ELSIF bCmd_Stop THEN
           ePackMLState := 13; (* Transition to STOPPING *)
       ELSIF bCmd_Abort THEN
           ePackMLState := 14; (* Transition to ABORTING *)
       END_IF;

    3: (* -------------------------------------------------------------------------------------- *)
       (* STATE 3: SUSPENDING                                                                    *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'SUSPENDING';
       fOut_MoogServoInjValve_Pct := 0.0;
       fOut_ScrewSpeedCmd_rpm := 0.0;
       tPackML_StateDwell(IN := TRUE, PT := T#500MS);
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#500MS);
           ePackMLState := 4; (* Transition to SUSPENDED *)
       END_IF;

    4: (* -------------------------------------------------------------------------------------- *)
       (* STATE 4: SUSPENDED                                                                     *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'SUSPENDED';
       IF bCmd_Start AND (fRaw_ResinMoisture_ppm < 45.0) THEN
           ePackMLState := 5; (* Transition to UNSUSPENDING *)
       ELSIF bCmd_Abort THEN
           ePackMLState := 14; (* Transition to ABORTING *)
       END_IF;

    5: (* -------------------------------------------------------------------------------------- *)
       (* STATE 5: UNSUSPENDING                                                                  *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'UNSUSPENDING';
       tPackML_StateDwell(IN := TRUE, PT := T#500MS);
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#500MS);
           ePackMLState := 16; (* Return to EXECUTE *)
       END_IF;

    6: (* -------------------------------------------------------------------------------------- *)
       (* STATE 6: HOLDING                                                                       *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'HOLDING';
       fOut_MoogServoInjValve_Pct := 0.0;
       fOut_ScrewSpeedCmd_rpm := 0.0;
       tPackML_StateDwell(IN := TRUE, PT := T#300MS);
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#300MS);
           ePackMLState := 7; (* Transition to HELD *)
       END_IF;

    7: (* -------------------------------------------------------------------------------------- *)
       (* STATE 7: HELD                                                                          *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'HELD';
       IF bCmd_Unhold THEN
           ePackMLState := 8; (* Transition to UNHOLDING *)
       ELSIF bCmd_Abort THEN
           ePackMLState := 14; (* Transition to ABORTING *)
       END_IF;

    8: (* -------------------------------------------------------------------------------------- *)
       (* STATE 8: UNHOLDING                                                                     *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'UNHOLDING';
       tPackML_StateDwell(IN := TRUE, PT := T#300MS);
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#300MS);
           ePackMLState := 16; (* Return to EXECUTE *)
       END_IF;

    9: (* -------------------------------------------------------------------------------------- *)
       (* STATE 9: COMPLETING                                                                    *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'COMPLETING';
       IF nInjectionMoldingPhase = 12 THEN
           ePackMLState := 10; (* Transition to COMPLETE *)
       END_IF;

    10: (* ------------------------------------------------------------------------------------- *)
       (* STATE 10: COMPLETE                                                                     *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'COMPLETE';
       IF bCmd_ResetAlarms THEN
           ePackMLState := 11; (* Transition to RESETTING *)
       END_IF;

    11: (* ------------------------------------------------------------------------------------- *)
       (* STATE 11: RESETTING                                                                    *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'RESETTING';
       bOut_SafetyDumpValve_Energize := TRUE;
       bOut_DropBarRelease_Sol := TRUE;
       tPackML_StateDwell(IN := TRUE, PT := T#1000MS);
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#1000MS);
           ePackMLState := 2; (* Transition to IDLE *)
       END_IF;

    12: (* ------------------------------------------------------------------------------------- *)
       (* STATE 12: CLEARING                                                                     *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'CLEARING';
       bAlarmTrip_InjPressHH := FALSE;
       bAlarmTrip_CushionLL := FALSE;
       bAlarmTrip_VPTimeout := FALSE;
       bAlarmTrip_HRThermalRunaway := FALSE;
       bAlarmTrip_TieBarTilt := FALSE;
       bAlarmTrip_MoldObstruction := FALSE;
       ePackMLState := 0; (* Return to STOPPED *)

    13: (* ------------------------------------------------------------------------------------- *)
       (* STATE 13: STOPPING                                                                     *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'STOPPING';
       fOut_MoogServoInjValve_Pct := 0.0;
       fOut_ClampFastTraverseValve_Pct := 0.0;
       fOut_ScrewSpeedCmd_rpm := 0.0;
       tPackML_StateDwell(IN := TRUE, PT := T#800MS);
       IF tPackML_StateDwell.Q THEN
           tPackML_StateDwell(IN := FALSE, PT := T#800MS);
           ePackMLState := 0; (* Transition to STOPPED *)
       END_IF;

    14: (* ------------------------------------------------------------------------------------- *)
       (* STATE 14: ABORTING                                                                     *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'ABORTING';
       bOut_SafetyDumpValve_Energize := FALSE; (* Immediate de-energize of hydraulic safety dump block *)
       bOut_DropBarRelease_Sol := FALSE; (* Drop gravity mechanical safety bar immediately *)
       fOut_MoogServoInjValve_Pct := 0.0;
       fOut_ClampFastTraverseValve_Pct := 0.0;
       fOut_ClampLockupValve_Pct := 0.0;
       fOut_ScrewSpeedCmd_rpm := 0.0;
       ePackMLState := 15; (* Immediate latch to ABORTED *)

    15: (* ------------------------------------------------------------------------------------- *)
       (* STATE 15: ABORTED                                                                      *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'ABORTED';
       IF bCmd_ResetAlarms AND bSafetyCircuitHealthy THEN
           ePackMLState := 12; (* Transition to CLEARING *)
       END_IF;

    16: (* ------------------------------------------------------------------------------------- *)
       (* STATE 16: EXECUTE (12 HIGH-SPEED INJECTION MOLDING OPERATIONAL SUB-PHASES)             *)
       (* -------------------------------------------------------------------------------------- *)
       sPackMLState_Desc := 'EXECUTE';

       (* Handle supervisory interrupts during EXECUTE *)
       IF bCmd_Stop THEN
           ePackMLState := 13; (* Transition to STOPPING *)
       ELSIF bCmd_Hold THEN
           ePackMLState := 6; (* Transition to HOLDING *)
       ELSIF bCmd_Abort OR (NOT bSafetyCircuitHealthy) THEN
           ePackMLState := 14; (* Transition to ABORTING *)
       END_IF;

       (* 12 Unrolled Sequential Injection Molding Operational Sub-Phases *)
       CASE nInjectionMoldingPhase OF

           1: (* Phase 1: Mold Close High-Speed Traverse with Low-Pressure Mold Protection (LPMP) *)
              IF fRaw_ClampPos_mm > 80.0 THEN
                  (* Rapid closing traverse *)
                  fOut_ClampFastTraverseValve_Pct := fSet_MoldCloseFastSpeed_mms / 8.0; (* Proportional scaling *)
              ELSE
                  (* Low-Pressure Mold Protection (LPMP) Zone (80.0 mm to 0.0 mm) *)
                  fOut_ClampFastTraverseValve_Pct := 15.0; (* Low speed crawl *)
                  tPhase_DwellTimer(IN := TRUE, PT := REAL_TO_TIME(fSet_MoldProtectTime_ms));
                  IF fVoted_ClampPress_bar > fSet_MoldProtectPress_bar THEN
                      (* Foreign body or preform obstruction sensed in mold parting line *)
                      bAlarmTrip_MoldObstruction := TRUE;
                      fOut_ClampFastTraverseValve_Pct := -40.0; (* Reverse mold open immediately *)
                      ePackMLState := 14; (* Abort *)
                  END_IF;
              END_IF;
              IF fRaw_ClampPos_mm <= 2.0 THEN
                  (* Parting line closed, advance to lockup *)
                  fOut_ClampFastTraverseValve_Pct := 0.0;
                  tPhase_DwellTimer(IN := FALSE, PT := T#500MS);
                  nInjectionMoldingPhase := 2;
              END_IF;

           2: (* Phase 2: Tonnage Build & Hydro-Mechanical Tie-Bar Lockup (5,000 [kN]) *)
              fOut_ClampLockupValve_Pct := 100.0; (* Energize 4 short-stroke lockup cylinders *)
              IF fTotalClampingForce_kN >= fSet_ClampTonnage_kN THEN
                  (* 5,000 kN lockup tonnage achieved, verify platen parallelism *)
                  IF fPlatenTiltMax_kN > 150.0 THEN
                      bAlarmTrip_TieBarTilt := TRUE;
                  END_IF;
                  nInjectionMoldingPhase := 3;
              END_IF;

           3: (* Phase 3: Injection Carriage Advance & Sprue Bushing Contact Touch Force *)
              fOut_CarriageCylValve_Pct := 45.0;
              IF fRaw_NozzleContactForce_kN >= 75.0 THEN
                  (* 80 kN nozzle contact force locked, carriage stationary *)
                  fOut_CarriageCylValve_Pct := 5.0; (* Holding bias force *)
                  nActiveInjVelStep := 1;
                  bOut_VPSwitchoverOccurred := FALSE;
                  fOut_PeakInjHydPress_bar := 0.0;
                  fOut_PeakCavityPress_bar := 0.0;
                  nInjectionMoldingPhase := 4;
              END_IF;

           4: (* Phase 4: High-Speed Injection Fill Profile (5 Velocity Steps) *)
              (* Evaluate active step based on screw position *)
              IF fVoted_ScrewPos_mm > fSet_InjPos_Step1_mm THEN
                  nActiveInjVelStep := 1;
              ELSIF fVoted_ScrewPos_mm > fSet_InjPos_Step2_mm THEN
                  nActiveInjVelStep := 2;
              ELSIF fVoted_ScrewPos_mm > fSet_InjPos_Step3_mm THEN
                  nActiveInjVelStep := 3;
              ELSIF fVoted_ScrewPos_mm > fSet_InjPos_Step4_mm THEN
                  nActiveInjVelStep := 4;
              ELSE
                  nActiveInjVelStep := 5;
              END_IF;
              (* Track peak pressures *)
              IF fVoted_InjCylPress_bar > fOut_PeakInjHydPress_bar THEN
                  fOut_PeakInjHydPress_bar := fVoted_InjCylPress_bar;
              END_IF;
              IF fOut_CavityPressMean_bar > fOut_PeakCavityPress_bar THEN
                  fOut_PeakCavityPress_bar := fOut_CavityPressMean_bar;
              END_IF;
              (* Dynamic V/P Switchover transition event *)
              IF bOut_VPSwitchoverOccurred THEN
                  nInjectionMoldingPhase := 5;
              END_IF;

           5: (* Phase 5: Dynamic V/P Switchover Event & Peak Pressure Capture *)
              nActiveHoldPressStep := 1;
              tPhase_DwellTimer(IN := FALSE, PT := T#10MS);
              nInjectionMoldingPhase := 6; (* Immediate seamless progression to pack/hold *)

           6: (* Phase 6: Holding Pressure Profile (3 Dwell Steps with Gate Freeze Observer) *)
              IF nActiveHoldPressStep = 1 THEN
                  tPhase_DwellTimer(IN := TRUE, PT := REAL_TO_TIME(fSet_HoldTime_Step1_s * 1000.0));
                  IF tPhase_DwellTimer.Q THEN
                      tPhase_DwellTimer(IN := FALSE, PT := T#10MS);
                      nActiveHoldPressStep := 2;
                  END_IF;
              ELSIF nActiveHoldPressStep = 2 THEN
                  tPhase_DwellTimer(IN := TRUE, PT := REAL_TO_TIME(fSet_HoldTime_Step2_s * 1000.0));
                  IF tPhase_DwellTimer.Q THEN
                      tPhase_DwellTimer(IN := FALSE, PT := T#10MS);
                      nActiveHoldPressStep := 3;
                  END_IF;
              ELSIF nActiveHoldPressStep = 3 THEN
                  tPhase_DwellTimer(IN := TRUE, PT := REAL_TO_TIME(fSet_HoldTime_Step3_s * 1000.0));
                  IF tPhase_DwellTimer.Q OR bGateFreezeComplete THEN
                      tPhase_DwellTimer(IN := FALSE, PT := T#10MS);
                      fOut_ActualCushionPos_mm := fVoted_ScrewPos_mm; (* Latch final cushion *)
                      nInjectionMoldingPhase := 7;
                  END_IF;
              END_IF;

           7: (* Phase 7: Plasticizing Electric Screw Dosing & Melt Recovery *)
              tCoolingDwellTimer(IN := TRUE, PT := REAL_TO_TIME(fSet_CoolingTime_s * 1000.0));
              IF fVoted_ScrewPos_mm < fSet_ShotSize_mm THEN
                  fOut_ScrewSpeedCmd_rpm := fSet_PlasticizingSpeed_rpm;
                  fOut_ProportionalBackPress_Pct := (fSet_DosingBackPress_bar / 40.0) * 100.0;
              ELSE
                  fOut_ScrewSpeedCmd_rpm := 0.0;
                  fOut_ProportionalBackPress_Pct := 0.0;
                  nInjectionMoldingPhase := 8;
              END_IF;

           8: (* Phase 8: Decompression Melt Suck-Back Stroke (5.0 [mm]) *)
              fOut_MoogServoInjValve_Pct := -12.0; (* Retract injection cylinder without screw rotation *)
              IF fVoted_ScrewPos_mm >= (fSet_ShotSize_mm + fSet_SuckbackPos_mm) THEN
                  fOut_MoogServoInjValve_Pct := 0.0;
                  nInjectionMoldingPhase := 9;
              END_IF;

           9: (* Phase 9: In-Mold Chilled Water Cooling Dwell *)
              IF tCoolingDwellTimer.Q THEN
                  tCoolingDwellTimer(IN := FALSE, PT := T#1000MS);
                  nInjectionMoldingPhase := 10;
              END_IF;

           10: (* Phase 10: Mold Open High-Speed Deceleration Traverse *)
               fOut_ClampLockupValve_Pct := 0.0; (* Release lockup tonnage *)
               IF fRaw_ClampPos_mm < (fSet_MoldOpenStroke_mm - 120.0) THEN
                   fOut_ClampFastTraverseValve_Pct := - (fSet_MoldOpenFastSpeed_mms / 8.0); (* High speed open *)
               ELSE
                   fOut_ClampFastTraverseValve_Pct := - 15.0; (* Deceleration cushion *)
               END_IF;
               IF fRaw_ClampPos_mm >= fSet_MoldOpenStroke_mm THEN
                   fOut_ClampFastTraverseValve_Pct := 0.0;
                   bOut_RobotPermitEnter := TRUE; (* Safe daylight opening reached *)
                   bOut_RobotTriggerTakeout := TRUE; (* Trigger side-entry robot motion *)
                   nInjectionMoldingPhase := 11;
               END_IF;

           11: (* Phase 11: Side-Entry Robot Enter & 96-Preform Vacuum Take-Out Handshake *)
               IF bRaw_RobotInPickPosition THEN
                   bOut_RobotVacuumSol := TRUE; (* Engage 96-cup vacuum *)
                   tRobotTakeoutTimer(IN := TRUE, PT := REAL_TO_TIME(fSet_RobotTakeoutDwell_s * 1000.0));
                   IF tRobotTakeoutTimer.Q AND (fRaw_RobotVacuumPress_bar <= -0.70) THEN
                       tRobotTakeoutTimer(IN := FALSE, PT := T#200MS);
                       nInjectionMoldingPhase := 12;
                   END_IF;
               END_IF;

           12: (* Phase 12: Mechanical Stripper Plate Forward & Core Air Blow Ejection *)
               bOut_StripperPlateForward := TRUE;
               bOut_EjectorAirBlow_Sol := TRUE;
               tPhase_DwellTimer(IN := TRUE, PT := T#350MS);
               IF tPhase_DwellTimer.Q THEN
                   tPhase_DwellTimer(IN := FALSE, PT := T#350MS);
                   bOut_StripperPlateForward := FALSE;
                   bOut_EjectorAirBlow_Sol := FALSE;
                   bOut_RobotPermitEnter := FALSE;
                   bOut_RobotTriggerTakeout := FALSE;
                   IF bRaw_RobotInSafePosition THEN
                       (* Demolding cycle finished, preforms safe in robot cooling tubes *)
                       bCycleCompletePulse := TRUE;
                       nTotalShotCounter := nTotalShotCounter + 1;
                       nGoodShotCounter := nGoodShotCounter + 1;
                       nInjectionMoldingPhase := 1; (* Loop back to Phase 1 for next continuous shot *)
                   END_IF;
               END_IF;

       END_CASE;

END_CASE;


(*
 * ====================================================================================================================
 * PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX & DEADBAND HYSTERESIS ENGINE
 * ====================================================================================================================
 * ANSI/ISA-18.2 Standard Alarm Rationalization & Prioritization:
 *   Priority 1: Diagnostic / Advisory (Operator notification, no cycle interruption)
 *   Priority 2: Yellow Warning (Degraded performance, cycle continues to end-of-shot)
 *   Priority 3: Controlled Machine Hold (Pause at safe phase boundary, suspend cycle)
 *   Priority 4: Emergency Fast Machine Trip (Immediate hydraulic dump & safety drop-bar engage)
 * Deadband hysteresis implemented on all analog comparators to eliminate chatter
 * Independent IEC 61131-3 TON debounce timers on all alarm channels
 * ====================================================================================================================
 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HYDRAULIC INJECTION PEAK PRESSURE OVERLOAD [bar] *)
(* Priority Level: 4 | Limits: LL=20.0, L=50.0, H=2000.0, HH=2200.0 [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fVoted_InjCylPress_bar >= 2200.0) THEN
    bAlarmTrip_InjPressHH := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fVoted_InjCylPress_bar <= (2200.0 - 25.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_InjPressHH := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_InjPressHH(IN := (fVoted_InjCylPress_bar >= 2000.0), PT := T#40MS);
IF tAlarm_InjPressHH.Q THEN
    (* High alarm debounced and verified *)
    IF 4 >= 3 THEN
        bAlarmTrip_InjPressHH := TRUE;
    END_IF;
END_IF;

IF (fVoted_InjCylPress_bar <= 20.0) THEN
    bAlarmTrip_InjPressHH := TRUE; (* Immediate Low-Low critical threshold breach *)
ELSIF (fVoted_InjCylPress_bar >= (20.0 + 25.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_InjPressHH := FALSE; (* Low-Low deadband cleared *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: RESIDUAL MELT CUSHION DEFICIT / FLASH HAZARD [mm] *)
(* Priority Level: 3 | Limits: LL=2.0, L=4.0, H=12.0, HH=16.0 [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fOut_ActualCushionPos_mm >= 16.0) THEN
    bAlarmTrip_CushionLL := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fOut_ActualCushionPos_mm <= (16.0 - 0.50)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_CushionLL := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_CushionLL(IN := (fOut_ActualCushionPos_mm >= 12.0), PT := T#50MS);
IF tAlarm_CushionLL.Q THEN
    (* High alarm debounced and verified *)
    IF 3 >= 3 THEN
        bAlarmTrip_CushionLL := TRUE;
    END_IF;
END_IF;

IF (fOut_ActualCushionPos_mm <= 2.0) THEN
    bAlarmTrip_CushionLL := TRUE; (* Immediate Low-Low critical threshold breach *)
ELSIF (fOut_ActualCushionPos_mm >= (2.0 + 0.50)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_CushionLL := FALSE; (* Low-Low deadband cleared *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: DYNAMIC V/P SWITCHOVER FILL TIMEOUT [s] *)
(* ---------------------------------------------------------------------------------------------------- *)
tAlarm_VPTimeout(IN := (nInjectionMoldingPhase = 4) AND (NOT bOut_VPSwitchoverOccurred), PT := T#2200MS);
IF tAlarm_VPTimeout.Q THEN
    bAlarmTrip_VPTimeout := TRUE; (* Fill duration exceeded maximum limit: Injection short shot trip *)
END_IF;
IF bCmd_ResetAlarms THEN
    bAlarmTrip_VPTimeout := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 1 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[1] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 1 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[1] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[1] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 1 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 2 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[2] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 2 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[2] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[2] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 2 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 3 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[3] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 3 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[3] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[3] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 3 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 4 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[4] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 4 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[4] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[4] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 4 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 5 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[5] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 5 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[5] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[5] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 5 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 6 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[6] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 6 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[6] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[6] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 6 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 7 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[7] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 7 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[7] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[7] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 7 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 8 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[8] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 8 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[8] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[8] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 8 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 9 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[9] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 9 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[9] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[9] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 9 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 10 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[10] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 10 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[10] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[10] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 10 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 11 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[11] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 11 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[11] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[11] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 11 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE 12 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_HRZoneTemp_degC[12] >= 315.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 12 catastrophic thermal runaway HH *)
ELSIF (aRaw_HRZoneTemp_degC[12] <= 308.0) AND bCmd_ResetAlarms THEN
    bAlarmTrip_HRThermalRunaway := FALSE;
END_IF;
IF (aRaw_HRZoneTemp_degC[12] <= 240.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone 12 severe thermal drop LL (melt freeze risk) *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 1 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[1] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 1 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[1] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 2 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[2] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 2 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[2] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 3 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[3] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 3 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[3] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 4 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[4] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 4 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[4] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 5 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[5] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 5 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[5] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 6 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[6] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 6 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[6] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 7 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[7] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 7 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[7] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE 8 TEMPERATURE MONITORING [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aRaw_BarrelTemp_degC[8] >= 310.0) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone 8 over-temperature HH *)
END_IF;
IF (aRaw_BarrelTemp_degC[8] <= 220.0) AND (ePackMLState = 16) THEN
    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: TIE-BAR DIFFERENTIAL PLATEN PARALLELISM TILT ERROR [kN] *)
(* Priority Level: 3 | Limits: LL=0.0, L=0.0, H=120.0, HH=180.0 [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fPlatenTiltMax_kN >= 180.0) THEN
    bAlarmTrip_TieBarTilt := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fPlatenTiltMax_kN <= (180.0 - 15.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_TieBarTilt := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_TieBarTilt(IN := (fPlatenTiltMax_kN >= 120.0), PT := T#80MS);
IF tAlarm_TieBarTilt.Q THEN
    (* High alarm debounced and verified *)
    IF 3 >= 3 THEN
        bAlarmTrip_TieBarTilt := TRUE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: DYNAMIC LOW-PRESSURE MOLD PROTECTION OBSTRUCTION [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bAlarmTrip_MoldObstruction THEN
    (* Latch active until explicit operator alarm reset *)
    IF bCmd_ResetAlarms THEN
        bAlarmTrip_MoldObstruction := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: MOLD CHILLED WATER SUPPLY MANIFOLD TEMPERATURE OVERHEAT [degC] *)
(* Priority Level: 2 | Limits: LL=3.0, L=5.0, H=12.0, HH=16.0 [degC] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fRaw_ChilledWaterSupplyTemp_degC >= 16.0) THEN
    bAlarmTrip_ChilledWaterHH := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fRaw_ChilledWaterSupplyTemp_degC <= (16.0 - 1.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_ChilledWaterHH := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_ChilledWaterHH(IN := (fRaw_ChilledWaterSupplyTemp_degC >= 12.0), PT := T#2000MS);
IF tAlarm_ChilledWaterHH.Q THEN
    (* High alarm debounced and verified *)
    IF 2 >= 3 THEN
        bAlarmTrip_ChilledWaterHH := TRUE;
    END_IF;
END_IF;

IF (fRaw_ChilledWaterSupplyTemp_degC <= 3.0) THEN
    bAlarmTrip_ChilledWaterHH := TRUE; (* Immediate Low-Low critical threshold breach *)
ELSIF (fRaw_ChilledWaterSupplyTemp_degC >= (3.0 + 1.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_ChilledWaterHH := FALSE; (* Low-Low deadband cleared *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: PET RESIN RESIDUAL MOISTURE CONTENT EXCEEDED [ppm] *)
(* Priority Level: 2 | Limits: LL=0.0, L=5.0, H=45.0, HH=60.0 [ppm] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fRaw_ResinMoisture_ppm >= 60.0) THEN
    bAlarmTrip_ResinMoistureHH := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fRaw_ResinMoisture_ppm <= (60.0 - 5.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_ResinMoistureHH := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_ResinMoistureHH(IN := (fRaw_ResinMoisture_ppm >= 45.0), PT := T#5000MS);
IF tAlarm_ResinMoistureHH.Q THEN
    (* High alarm debounced and verified *)
    IF 2 >= 3 THEN
        bAlarmTrip_ResinMoistureHH := TRUE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: EXTRUDER FEED THROAT COOLING JACKET TEMPERATURE OVERHEAT [degC] *)
(* Priority Level: 3 | Limits: LL=10.0, L=15.0, H=50.0, HH=60.0 [degC] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fRaw_FeedThroatTemp_degC >= 60.0) THEN
    bAlarmTrip_FeedThroatHH := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fRaw_FeedThroatTemp_degC <= (60.0 - 2.5)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_FeedThroatHH := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_FeedThroatHH(IN := (fRaw_FeedThroatTemp_degC >= 50.0), PT := T#1000MS);
IF tAlarm_FeedThroatHH.Q THEN
    (* High alarm debounced and verified *)
    IF 3 >= 3 THEN
        bAlarmTrip_FeedThroatHH := TRUE;
    END_IF;
END_IF;

IF (fRaw_FeedThroatTemp_degC <= 10.0) THEN
    bAlarmTrip_FeedThroatHH := TRUE; (* Immediate Low-Low critical threshold breach *)
ELSIF (fRaw_FeedThroatTemp_degC >= (10.0 + 2.5)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_FeedThroatHH := FALSE; (* Low-Low deadband cleared *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: HIGH-SPEED INJECTION PISTON ACCUMULATOR CHARGE PRESSURE DEFICIT [bar] *)
(* Priority Level: 4 | Limits: LL=155.0, L=175.0, H=225.0, HH=240.0 [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (fRaw_InjectionAccumPress_bar >= 240.0) THEN
    bAlarmTrip_AccumPressLL := TRUE; (* Immediate High-High critical threshold breach *)
ELSIF (fRaw_InjectionAccumPress_bar <= (240.0 - 8.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_AccumPressLL := FALSE; (* High-High deadband cleared *)
END_IF;

tAlarm_AccumPressLL(IN := (fRaw_InjectionAccumPress_bar >= 225.0), PT := T#500MS);
IF tAlarm_AccumPressLL.Q THEN
    (* High alarm debounced and verified *)
    IF 4 >= 3 THEN
        bAlarmTrip_AccumPressLL := TRUE;
    END_IF;
END_IF;

IF (fRaw_InjectionAccumPress_bar <= 155.0) THEN
    bAlarmTrip_AccumPressLL := TRUE; (* Immediate Low-Low critical threshold breach *)
ELSIF (fRaw_InjectionAccumPress_bar >= (155.0 + 8.0)) AND bCmd_ResetAlarms THEN
    bAlarmTrip_AccumPressLL := FALSE; (* Low-Low deadband cleared *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: SIDE-ENTRY ROBOT TAKE-OUT HEAD VACUUM DROP FAILURE [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
tAlarm_RobotVacuumFail(IN := (nInjectionMoldingPhase = 11) AND (fRaw_RobotVacuumPress_bar > -0.65), PT := T#400MS);
IF tAlarm_RobotVacuumFail.Q THEN
    bAlarmTrip_RobotVacuumFail := TRUE; (* Preform dropped or vacuum seal failure on take-out plate *)
END_IF;
IF bCmd_ResetAlarms THEN
    bAlarmTrip_RobotVacuumFail := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 PROCESS ALARM: 96-CAVITY PRESSURE DISTRIBUTION SEVERE IMBALANCE [%] *)
(* ---------------------------------------------------------------------------------------------------- *)
tAlarm_CavityImbalance(IN := (fOut_CavityBalanceIndex_Pct < 75.0) AND (nInjectionMoldingPhase >= 5), PT := T#500MS);
IF tAlarm_CavityImbalance.Q THEN
    bAlarmTrip_CavityImbalance := TRUE; (* Blocked hot runner tip or short-shot cavity group *)
END_IF;
IF bCmd_ResetAlarms THEN
    bAlarmTrip_CavityImbalance := FALSE;
END_IF;


(*
 * ====================================================================================================================
 * PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e / SIL 3 INTERLOCKS
 * ====================================================================================================================
 * Rigorous functional safety compliance per ISO 13849-1 (Cat 4, PL e) & IEC 62061 (SIL 3):
 *   SIF 1: Dual-Channel Front Operator Safety Gate with Cross-Monitoring Discrepancy Debounce (50 [ms])
 *   SIF 2: Dual-Channel Rear Non-Operator Safety Gate with Cross-Monitoring Discrepancy Debounce (50 [ms])
 *   SIF 3: Gravity Mechanical Safety Drop-Bar Jammer with Dual Inductive Proximity Sensors (< 15 [ms] drop)
 *   SIF 4: Main Hydraulic Safety Dump Block with External Device Monitoring (EDM) Spool Feedback (< 50 [ms])
 *   SIF 5: Dual-Channel Emergency Stop Safety Circuit with Dynamic Discrepancy Interlock (30 [ms])
 *   SIF 6: Electric Screw Servo Drive Hardware Safe Torque Off (STO) Cross-Monitoring Relays
 *   SIF 7: Hot Runner & Barrel Heater 3-Phase Main Power Shunt Trip Contactor De-Energization
 * ====================================================================================================================
 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 1: DUAL-CHANNEL FRONT OPERATOR SAFETY GATE (ISO 13849-1 CAT 4 PL e)                              *)
(* ---------------------------------------------------------------------------------------------------- *)
tSafety_DiscrepancyFrontGate(IN := (bRaw_SafetyGateFront_ChA XOR bRaw_SafetyGateFront_ChB), PT := T#50MS);
IF tSafety_DiscrepancyFrontGate.Q THEN
    (* Channel mismatch exceeded 50 ms: Switch contact failure or deliberate mechanical bypass *)
    bSafetyGateFront_OK := FALSE;
ELSE
    bSafetyGateFront_OK := bRaw_SafetyGateFront_ChA AND bRaw_SafetyGateFront_ChB;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 2: DUAL-CHANNEL REAR NON-OPERATOR SAFETY GATE (ISO 13849-1 CAT 4 PL e)                          *)
(* ---------------------------------------------------------------------------------------------------- *)
tSafety_DiscrepancyRearGate(IN := (bRaw_SafetyGateRear_ChA XOR bRaw_SafetyGateRear_ChB), PT := T#50MS);
IF tSafety_DiscrepancyRearGate.Q THEN
    (* Channel mismatch exceeded 50 ms: Contact erosion or wiring failure *)
    bSafetyGateRear_OK := FALSE;
ELSE
    bSafetyGateRear_OK := bRaw_SafetyGateRear_ChA AND bRaw_SafetyGateRear_ChB;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 3: GRAVITY MECHANICAL SAFETY DROP-BAR JAMMER (SUB-15 [ms] RESPONSE)                              *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Evaluates mechanical position of safety drop bar to physically prevent mold closing accident *)
tSafety_DiscrepancyDropBar(IN := (bRaw_DropBarJammer_Engaged_ChA XOR bRaw_DropBarJammer_Engaged_ChB), PT := T#40MS);
IF tSafety_DiscrepancyDropBar.Q THEN
    bDropBarJammer_OK := FALSE;
ELSE
    (* When machine is in EXECUTE closing phase, drop bar must be confirmed retracted by both sensors *)
    IF (nInjectionMoldingPhase = 1) OR (nInjectionMoldingPhase = 2) THEN
        bDropBarJammer_OK := (NOT bRaw_DropBarJammer_Engaged_ChA) AND (NOT bRaw_DropBarJammer_Engaged_ChB);
    ELSE
        bDropBarJammer_OK := TRUE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 4: MAIN HYDRAULIC SAFETY DUMP BLOCK WITH EXTERNAL DEVICE MONITORING (EDM)                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* EDM Spool feedback must correlate with solenoid energization state *)
tSafety_DumpValveEDM_Timer(IN := (bOut_SafetyDumpValve_Energize AND (NOT bRaw_SafetyDumpValve_EDM)) OR ((NOT bOut_SafetyDumpValve_Energize) AND bRaw_SafetyDumpValve_EDM), PT := T#60MS);
IF tSafety_DumpValveEDM_Timer.Q THEN
    (* Valve spool sticking or mechanical hydraulic contamination detected *)
    bSafetyDumpValve_OK := FALSE;
ELSE
    bSafetyDumpValve_OK := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 5: DUAL-CHANNEL EMERGENCY STOP SAFETY LOOP (ISO 13849-1 CAT 4 PL e)                              *)
(* ---------------------------------------------------------------------------------------------------- *)
tSafety_DiscrepancyEStop(IN := (bRaw_EStop_ChA XOR bRaw_EStop_ChB), PT := T#30MS);
IF tSafety_DiscrepancyEStop.Q THEN
    bEStopCircuit_OK := FALSE;
ELSE
    bEStopCircuit_OK := bRaw_EStop_ChA AND bRaw_EStop_ChB;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 6: ELECTRIC SERVO PLASTICIZING SCREW DRIVE SAFE TORQUE OFF (STO)                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (NOT bSafetyGateFront_OK) OR (NOT bSafetyGateRear_OK) OR (NOT bEStopCircuit_OK) THEN
    (* Gate open or E-Stop pressed: Hardware de-energization of inverter gate pulses *)
    bOut_ServoDriveSTO_Active := TRUE;
    fOut_ScrewSpeedCmd_rpm := 0.0;
    fOut_ScrewTorqueLimit_Nm := 0.0;
ELSE
    bOut_ServoDriveSTO_Active := FALSE;
    fOut_ScrewTorqueLimit_Nm := 4800.0; (* 4,800 [Nm] max dosing torque *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 7: HOT RUNNER & BARREL HEATER 3-PHASE SHUNT TRIP CONTACTOR                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bAlarmTrip_HRThermalRunaway OR (NOT bEStopCircuit_OK) THEN
    bOut_HeaterMainContactorTrip := TRUE; (* Shunt trip fired to cut primary 480V 3-phase heater supply *)
ELSE
    bOut_HeaterMainContactorTrip := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* MASTER FUNCTIONAL SAFETY HEALTH ARBITER                                                              *)
(* ---------------------------------------------------------------------------------------------------- *)
bSafetyCircuitHealthy := bSafetyGateFront_OK AND bSafetyGateRear_OK AND bDropBarJammer_OK AND bSafetyDumpValve_OK AND bEStopCircuit_OK AND bRaw_RobotSafetyInterlock;
IF NOT bSafetyCircuitHealthy THEN
    (* Force immediate de-energize of hydraulic safety dump block *)
    bOut_SafetyDumpValve_Energize := FALSE;
    bOut_DropBarRelease_Sol := FALSE;
END_IF;


(*
 * ====================================================================================================================
 * PHASE 8: 32-BIT INDUSTRIAL TELEMETRY, 96-CAVITY BALANCE OBSERVER & STATISTICAL PROCESS CONTROL (SPC)
 * ARCHITECTURE: IEEE 754 ROLLING SPC / 96-CAVITY PIEZO PRESSURE BALANCE / REAL-TIME PROCESS CAPABILITY Cpk
 * ====================================================================================================================
 *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.1 32-BIT INDUSTRIAL TELEMETRY BITFIELD STATUS REGISTER ENCODING (dwStatusWord1..4)                 *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := INT_TO_DWORD(ePackMLState) OR SHL(INT_TO_DWORD(nSubState_Execute), 8);
IF bStatus_ClampClosed_Locked THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;
IF bStatus_ClampTonnageReached THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;
IF bStatus_ClampOpen_SoftStop THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF;
IF bStatus_EjectorForward_Limit THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF;
IF bStatus_EjectorRetracted_Limit THEN dwStatusWord1 := dwStatusWord1 OR 16#00100000; END_IF;
IF bStatus_MoldProtectionZoneActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00200000; END_IF;
IF bSafetyCircuitHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00400000; END_IF;
IF bAlarmTrip_TMR_MeltPressDiscrepancy THEN dwStatusWord1 := dwStatusWord1 OR 16#00800000; END_IF;

dwStatusWord2 := 16#00000000;
IF bStatus_CarriageForward_Docked THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bStatus_InjectionAccumulatorCharged THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bStatus_VP_TransferCompleted THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bStatus_PackAndHoldActive THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bStatus_CushionPositionAcceptable THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bStatus_SuckbackActive THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bStatus_PlasticizingActive THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF bStatus_ShotDosingComplete THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;

dwStatusWord3 := 16#00000000;
IF bStatus_RobotInMoldZone THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bStatus_PreformsStrippedSuccessfully THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bStatus_CoolingPlateTubesEngaged THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bStatus_RobotClearOfMold THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bStatus_HotRunnerZonesAtSetpoint THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF bStatus_MoldChillerFlowAcceptable THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF bStatus_DehumidifierDewpointLow THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;
IF bStatus_DegradedModeActive THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;

dwStatusWord4 := 16#00000000;
IF bAlarmTrip_HydraulicOverPress THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bAlarmTrip_HRThermalRunaway THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bAlarmTrip_PlatenSkewHigh THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bAlarmTrip_MoldProtectForceHigh THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF bAlarmTrip_ShortShotDetected THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF bAlarmTrip_FlashBurstDetected THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF bAlarmTrip_RobotInterlockInterrupted THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF bAlarmTrip_SPC_CpkCriticalLow THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.2 UNROLLED 96-CAVITY PEAK PRESSURE BALANCE EVALUATION & FLASH/SHORT-SHOT ANOMALY ISOLATION        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Mold Cavity [01]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[1] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 1 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[1] < 320.0) AND (aCavityPeakPress_History[1] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 1 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[1] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 1 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [02]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[2] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 2 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[2] < 320.0) AND (aCavityPeakPress_History[2] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 2 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[2] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 2 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [03]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[3] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 3 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[3] < 320.0) AND (aCavityPeakPress_History[3] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 3 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[3] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 3 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [04]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[4] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 4 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[4] < 320.0) AND (aCavityPeakPress_History[4] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 4 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[4] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 4 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [05]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[5] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 5 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[5] < 320.0) AND (aCavityPeakPress_History[5] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 5 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[5] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 5 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [06]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[6] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 6 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[6] < 320.0) AND (aCavityPeakPress_History[6] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 6 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[6] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 6 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [07]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[7] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 7 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[7] < 320.0) AND (aCavityPeakPress_History[7] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 7 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[7] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 7 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [08]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[8] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 8 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[8] < 320.0) AND (aCavityPeakPress_History[8] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 8 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[8] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 8 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [09]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[9] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 9 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[9] < 320.0) AND (aCavityPeakPress_History[9] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 9 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[9] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 9 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [10]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[10] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 10 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[10] < 320.0) AND (aCavityPeakPress_History[10] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 10 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[10] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 10 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [11]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[11] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 11 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[11] < 320.0) AND (aCavityPeakPress_History[11] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 11 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[11] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 11 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [12]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[12] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 12 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[12] < 320.0) AND (aCavityPeakPress_History[12] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 12 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[12] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 12 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [13]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[13] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 13 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[13] < 320.0) AND (aCavityPeakPress_History[13] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 13 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[13] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 13 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [14]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[14] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 14 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[14] < 320.0) AND (aCavityPeakPress_History[14] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 14 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[14] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 14 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [15]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[15] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 15 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[15] < 320.0) AND (aCavityPeakPress_History[15] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 15 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[15] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 15 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [16]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[16] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 16 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[16] < 320.0) AND (aCavityPeakPress_History[16] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 16 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[16] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 16 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [17]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[17] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 17 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[17] < 320.0) AND (aCavityPeakPress_History[17] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 17 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[17] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 17 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [18]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[18] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 18 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[18] < 320.0) AND (aCavityPeakPress_History[18] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 18 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[18] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 18 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [19]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[19] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 19 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[19] < 320.0) AND (aCavityPeakPress_History[19] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 19 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[19] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 19 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [20]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[20] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 20 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[20] < 320.0) AND (aCavityPeakPress_History[20] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 20 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[20] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 20 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [21]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[21] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 21 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[21] < 320.0) AND (aCavityPeakPress_History[21] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 21 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[21] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 21 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [22]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[22] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 22 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[22] < 320.0) AND (aCavityPeakPress_History[22] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 22 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[22] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 22 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [23]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[23] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 23 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[23] < 320.0) AND (aCavityPeakPress_History[23] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 23 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[23] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 23 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [24]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[24] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 24 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[24] < 320.0) AND (aCavityPeakPress_History[24] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 24 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[24] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 24 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [25]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[25] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 25 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[25] < 320.0) AND (aCavityPeakPress_History[25] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 25 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[25] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 25 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [26]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[26] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 26 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[26] < 320.0) AND (aCavityPeakPress_History[26] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 26 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[26] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 26 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [27]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[27] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 27 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[27] < 320.0) AND (aCavityPeakPress_History[27] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 27 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[27] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 27 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [28]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[28] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 28 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[28] < 320.0) AND (aCavityPeakPress_History[28] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 28 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[28] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 28 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [29]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[29] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 29 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[29] < 320.0) AND (aCavityPeakPress_History[29] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 29 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[29] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 29 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [30]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[30] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 30 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[30] < 320.0) AND (aCavityPeakPress_History[30] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 30 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[30] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 30 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [31]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[31] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 31 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[31] < 320.0) AND (aCavityPeakPress_History[31] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 31 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[31] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 31 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [32]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[32] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 32 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[32] < 320.0) AND (aCavityPeakPress_History[32] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 32 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[32] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 32 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [33]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[33] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 33 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[33] < 320.0) AND (aCavityPeakPress_History[33] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 33 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[33] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 33 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [34]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[34] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 34 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[34] < 320.0) AND (aCavityPeakPress_History[34] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 34 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[34] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 34 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [35]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[35] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 35 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[35] < 320.0) AND (aCavityPeakPress_History[35] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 35 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[35] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 35 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [36]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[36] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 36 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[36] < 320.0) AND (aCavityPeakPress_History[36] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 36 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[36] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 36 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [37]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[37] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 37 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[37] < 320.0) AND (aCavityPeakPress_History[37] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 37 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[37] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 37 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [38]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[38] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 38 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[38] < 320.0) AND (aCavityPeakPress_History[38] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 38 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[38] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 38 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [39]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[39] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 39 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[39] < 320.0) AND (aCavityPeakPress_History[39] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 39 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[39] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 39 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [40]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[40] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 40 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[40] < 320.0) AND (aCavityPeakPress_History[40] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 40 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[40] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 40 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [41]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[41] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 41 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[41] < 320.0) AND (aCavityPeakPress_History[41] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 41 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[41] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 41 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [42]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[42] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 42 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[42] < 320.0) AND (aCavityPeakPress_History[42] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 42 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[42] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 42 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [43]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[43] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 43 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[43] < 320.0) AND (aCavityPeakPress_History[43] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 43 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[43] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 43 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [44]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[44] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 44 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[44] < 320.0) AND (aCavityPeakPress_History[44] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 44 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[44] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 44 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [45]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[45] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 45 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[45] < 320.0) AND (aCavityPeakPress_History[45] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 45 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[45] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 45 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [46]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[46] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 46 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[46] < 320.0) AND (aCavityPeakPress_History[46] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 46 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[46] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 46 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [47]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[47] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 47 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[47] < 320.0) AND (aCavityPeakPress_History[47] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 47 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[47] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 47 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [48]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[48] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 48 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[48] < 320.0) AND (aCavityPeakPress_History[48] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 48 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[48] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 48 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [49]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[49] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 49 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[49] < 320.0) AND (aCavityPeakPress_History[49] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 49 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[49] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 49 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [50]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[50] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 50 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[50] < 320.0) AND (aCavityPeakPress_History[50] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 50 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[50] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 50 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [51]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[51] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 51 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[51] < 320.0) AND (aCavityPeakPress_History[51] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 51 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[51] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 51 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [52]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[52] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 52 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[52] < 320.0) AND (aCavityPeakPress_History[52] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 52 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[52] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 52 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [53]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[53] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 53 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[53] < 320.0) AND (aCavityPeakPress_History[53] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 53 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[53] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 53 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [54]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[54] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 54 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[54] < 320.0) AND (aCavityPeakPress_History[54] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 54 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[54] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 54 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [55]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[55] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 55 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[55] < 320.0) AND (aCavityPeakPress_History[55] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 55 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[55] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 55 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [56]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[56] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 56 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[56] < 320.0) AND (aCavityPeakPress_History[56] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 56 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[56] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 56 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [57]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[57] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 57 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[57] < 320.0) AND (aCavityPeakPress_History[57] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 57 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[57] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 57 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [58]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[58] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 58 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[58] < 320.0) AND (aCavityPeakPress_History[58] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 58 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[58] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 58 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [59]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[59] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 59 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[59] < 320.0) AND (aCavityPeakPress_History[59] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 59 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[59] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 59 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [60]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[60] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 60 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[60] < 320.0) AND (aCavityPeakPress_History[60] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 60 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[60] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 60 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [61]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[61] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 61 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[61] < 320.0) AND (aCavityPeakPress_History[61] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 61 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[61] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 61 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [62]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[62] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 62 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[62] < 320.0) AND (aCavityPeakPress_History[62] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 62 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[62] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 62 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [63]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[63] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 63 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[63] < 320.0) AND (aCavityPeakPress_History[63] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 63 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[63] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 63 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [64]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[64] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 64 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[64] < 320.0) AND (aCavityPeakPress_History[64] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 64 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[64] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 64 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [65]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[65] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 65 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[65] < 320.0) AND (aCavityPeakPress_History[65] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 65 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[65] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 65 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [66]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[66] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 66 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[66] < 320.0) AND (aCavityPeakPress_History[66] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 66 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[66] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 66 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [67]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[67] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 67 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[67] < 320.0) AND (aCavityPeakPress_History[67] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 67 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[67] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 67 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [68]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[68] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 68 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[68] < 320.0) AND (aCavityPeakPress_History[68] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 68 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[68] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 68 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [69]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[69] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 69 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[69] < 320.0) AND (aCavityPeakPress_History[69] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 69 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[69] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 69 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [70]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[70] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 70 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[70] < 320.0) AND (aCavityPeakPress_History[70] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 70 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[70] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 70 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [71]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[71] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 71 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[71] < 320.0) AND (aCavityPeakPress_History[71] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 71 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[71] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 71 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [72]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[72] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 72 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[72] < 320.0) AND (aCavityPeakPress_History[72] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 72 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[72] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 72 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [73]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[73] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 73 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[73] < 320.0) AND (aCavityPeakPress_History[73] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 73 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[73] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 73 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [74]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[74] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 74 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[74] < 320.0) AND (aCavityPeakPress_History[74] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 74 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[74] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 74 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [75]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[75] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 75 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[75] < 320.0) AND (aCavityPeakPress_History[75] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 75 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[75] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 75 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [76]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[76] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 76 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[76] < 320.0) AND (aCavityPeakPress_History[76] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 76 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[76] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 76 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [77]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[77] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 77 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[77] < 320.0) AND (aCavityPeakPress_History[77] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 77 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[77] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 77 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [78]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[78] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 78 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[78] < 320.0) AND (aCavityPeakPress_History[78] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 78 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[78] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 78 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [79]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[79] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 79 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[79] < 320.0) AND (aCavityPeakPress_History[79] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 79 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[79] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 79 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [80]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[80] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 80 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[80] < 320.0) AND (aCavityPeakPress_History[80] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 80 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[80] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 80 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [81]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[81] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 81 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[81] < 320.0) AND (aCavityPeakPress_History[81] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 81 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[81] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 81 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [82]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[82] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 82 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[82] < 320.0) AND (aCavityPeakPress_History[82] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 82 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[82] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 82 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [83]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[83] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 83 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[83] < 320.0) AND (aCavityPeakPress_History[83] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 83 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[83] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 83 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [84]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[84] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 84 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[84] < 320.0) AND (aCavityPeakPress_History[84] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 84 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[84] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 84 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [85]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[85] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 85 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[85] < 320.0) AND (aCavityPeakPress_History[85] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 85 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[85] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 85 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [86]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[86] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 86 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[86] < 320.0) AND (aCavityPeakPress_History[86] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 86 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[86] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 86 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [87]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[87] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 87 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[87] < 320.0) AND (aCavityPeakPress_History[87] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 87 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[87] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 87 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [88]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[88] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 88 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[88] < 320.0) AND (aCavityPeakPress_History[88] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 88 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[88] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 88 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [89]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[89] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 89 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[89] < 320.0) AND (aCavityPeakPress_History[89] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 89 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[89] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 89 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [90]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[90] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 90 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[90] < 320.0) AND (aCavityPeakPress_History[90] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 90 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[90] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 90 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [91]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[91] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 91 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[91] < 320.0) AND (aCavityPeakPress_History[91] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 91 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[91] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 91 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [92]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[92] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 92 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[92] < 320.0) AND (aCavityPeakPress_History[92] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 92 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[92] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 92 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [93]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[93] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 93 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[93] < 320.0) AND (aCavityPeakPress_History[93] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 93 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[93] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 93 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [94]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[94] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 94 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[94] < 320.0) AND (aCavityPeakPress_History[94] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 94 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[94] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 94 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [95]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[95] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 95 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[95] < 320.0) AND (aCavityPeakPress_History[95] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 95 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[95] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 95 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* Mold Cavity [96]: Peak Cavity Pressure Piezo Transducer Dynamic Quality Evaluation *)
IF aCavityPeakPress_History[96] > 850.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Cavity 96 Over-Pressure Flash Risk [bar] *)
ELSIF (aCavityPeakPress_History[96] < 320.0) AND (aCavityPeakPress_History[96] > 10.0) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Cavity 96 Under-Pressure Short Shot Risk [bar] *)
END_IF;
IF ABS(aCavityPeakPress_History[96] - fEst_MeanCavityPressure_bar) > 75.0 THEN
    bAlarm_CavityImbalanceHigh := TRUE; (* Cavity 96 Exceeds 96-Cavity Mold Balance Delta [bar] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.3 STATISTICAL PROCESS CONTROL (SPC) 50-SHOT ROLLING QUALITY BUFFER & PROCESS CAPABILITY Cpk         *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bShotCompletedTrigger THEN
    aQuality_WeightBuffer[nQuality_BufferIdx] := fCalculated_ShotAverageWeight_g;
    aQuality_CushionBuffer[nQuality_BufferIdx] := fMeasured_FinalCushion_mm;
    aQuality_CycleTimeBuffer[nQuality_BufferIdx] := fMeasured_ActualCycleTime_s;
    aQuality_VP_PressBuffer[nQuality_BufferIdx] := fMeasured_PeakVP_Pressure_bar;
    
    nQuality_BufferIdx := nQuality_BufferIdx + 1;
    IF nQuality_BufferIdx >= 50 THEN nQuality_BufferIdx := 0; END_IF;
    IF nQuality_SampleCount < 50 THEN nQuality_SampleCount := nQuality_SampleCount + 1; END_IF;
    
    (* Arithmetic Mean Calculation across 50 Shots *)
    fQuality_WeightSum := 0.0;
    IF nQuality_SampleCount > 0 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[0];
    END_IF;
    IF nQuality_SampleCount > 1 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[1];
    END_IF;
    IF nQuality_SampleCount > 2 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[2];
    END_IF;
    IF nQuality_SampleCount > 3 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[3];
    END_IF;
    IF nQuality_SampleCount > 4 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[4];
    END_IF;
    IF nQuality_SampleCount > 5 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[5];
    END_IF;
    IF nQuality_SampleCount > 6 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[6];
    END_IF;
    IF nQuality_SampleCount > 7 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[7];
    END_IF;
    IF nQuality_SampleCount > 8 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[8];
    END_IF;
    IF nQuality_SampleCount > 9 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[9];
    END_IF;
    IF nQuality_SampleCount > 10 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[10];
    END_IF;
    IF nQuality_SampleCount > 11 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[11];
    END_IF;
    IF nQuality_SampleCount > 12 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[12];
    END_IF;
    IF nQuality_SampleCount > 13 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[13];
    END_IF;
    IF nQuality_SampleCount > 14 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[14];
    END_IF;
    IF nQuality_SampleCount > 15 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[15];
    END_IF;
    IF nQuality_SampleCount > 16 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[16];
    END_IF;
    IF nQuality_SampleCount > 17 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[17];
    END_IF;
    IF nQuality_SampleCount > 18 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[18];
    END_IF;
    IF nQuality_SampleCount > 19 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[19];
    END_IF;
    IF nQuality_SampleCount > 20 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[20];
    END_IF;
    IF nQuality_SampleCount > 21 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[21];
    END_IF;
    IF nQuality_SampleCount > 22 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[22];
    END_IF;
    IF nQuality_SampleCount > 23 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[23];
    END_IF;
    IF nQuality_SampleCount > 24 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[24];
    END_IF;
    IF nQuality_SampleCount > 25 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[25];
    END_IF;
    IF nQuality_SampleCount > 26 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[26];
    END_IF;
    IF nQuality_SampleCount > 27 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[27];
    END_IF;
    IF nQuality_SampleCount > 28 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[28];
    END_IF;
    IF nQuality_SampleCount > 29 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[29];
    END_IF;
    IF nQuality_SampleCount > 30 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[30];
    END_IF;
    IF nQuality_SampleCount > 31 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[31];
    END_IF;
    IF nQuality_SampleCount > 32 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[32];
    END_IF;
    IF nQuality_SampleCount > 33 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[33];
    END_IF;
    IF nQuality_SampleCount > 34 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[34];
    END_IF;
    IF nQuality_SampleCount > 35 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[35];
    END_IF;
    IF nQuality_SampleCount > 36 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[36];
    END_IF;
    IF nQuality_SampleCount > 37 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[37];
    END_IF;
    IF nQuality_SampleCount > 38 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[38];
    END_IF;
    IF nQuality_SampleCount > 39 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[39];
    END_IF;
    IF nQuality_SampleCount > 40 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[40];
    END_IF;
    IF nQuality_SampleCount > 41 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[41];
    END_IF;
    IF nQuality_SampleCount > 42 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[42];
    END_IF;
    IF nQuality_SampleCount > 43 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[43];
    END_IF;
    IF nQuality_SampleCount > 44 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[44];
    END_IF;
    IF nQuality_SampleCount > 45 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[45];
    END_IF;
    IF nQuality_SampleCount > 46 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[46];
    END_IF;
    IF nQuality_SampleCount > 47 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[47];
    END_IF;
    IF nQuality_SampleCount > 48 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[48];
    END_IF;
    IF nQuality_SampleCount > 49 THEN
        fQuality_WeightSum := fQuality_WeightSum + aQuality_WeightBuffer[49];
    END_IF;
    
    IF nQuality_SampleCount > 0 THEN
        fQuality_WeightMean_g := fQuality_WeightSum / INT_TO_REAL(nQuality_SampleCount);
    END_IF;
    
    (* Statistical Variance and Standard Deviation *)
    IF nQuality_SampleCount > 1 THEN
        fQuality_WeightSumSq := 0.0;
        IF nQuality_SampleCount > 0 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[0] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[0] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 1 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[1] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[1] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 2 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[2] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[2] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 3 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[3] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[3] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 4 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[4] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[4] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 5 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[5] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[5] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 6 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[6] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[6] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 7 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[7] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[7] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 8 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[8] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[8] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 9 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[9] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[9] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 10 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[10] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[10] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 11 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[11] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[11] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 12 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[12] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[12] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 13 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[13] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[13] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 14 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[14] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[14] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 15 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[15] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[15] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 16 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[16] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[16] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 17 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[17] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[17] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 18 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[18] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[18] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 19 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[19] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[19] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 20 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[20] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[20] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 21 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[21] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[21] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 22 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[22] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[22] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 23 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[23] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[23] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 24 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[24] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[24] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 25 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[25] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[25] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 26 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[26] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[26] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 27 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[27] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[27] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 28 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[28] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[28] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 29 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[29] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[29] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 30 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[30] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[30] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 31 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[31] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[31] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 32 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[32] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[32] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 33 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[33] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[33] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 34 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[34] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[34] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 35 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[35] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[35] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 36 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[36] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[36] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 37 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[37] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[37] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 38 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[38] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[38] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 39 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[39] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[39] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 40 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[40] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[40] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 41 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[41] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[41] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 42 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[42] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[42] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 43 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[43] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[43] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 44 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[44] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[44] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 45 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[45] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[45] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 46 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[46] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[46] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 47 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[47] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[47] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 48 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[48] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[48] - fQuality_WeightMean_g));
        END_IF;
        IF nQuality_SampleCount > 49 THEN
            fQuality_WeightSumSq := fQuality_WeightSumSq + ((aQuality_WeightBuffer[49] - fQuality_WeightMean_g) * (aQuality_WeightBuffer[49] - fQuality_WeightMean_g));
        END_IF;
        
        fQuality_WeightStdDev_g := SQRT(fQuality_WeightSumSq / INT_TO_REAL(nQuality_SampleCount - 1));
        
        (* Process Capability Indices Cp and Cpk (Nominal 19.00 g +/- 0.20 g) *)
        IF fQuality_WeightStdDev_g > 0.001 THEN
            fQuality_CalculatedCp := (fQuality_WeightUSL_g - fQuality_WeightLSL_g) / (6.0 * fQuality_WeightStdDev_g);
            IF (fQuality_WeightUSL_g - fQuality_WeightMean_g) < (fQuality_WeightMean_g - fQuality_WeightLSL_g) THEN
                fQuality_CalculatedCpk := (fQuality_WeightUSL_g - fQuality_WeightMean_g) / (3.0 * fQuality_WeightStdDev_g);
            ELSE
                fQuality_CalculatedCpk := (fQuality_WeightMean_g - fQuality_WeightLSL_g) / (3.0 * fQuality_WeightStdDev_g);
            END_IF;
        ELSE
            fQuality_CalculatedCp := 2.0;
            fQuality_CalculatedCpk := 2.0;
        END_IF;
        
        fOut_PartWeightCpk := fQuality_CalculatedCpk;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.4 UNROLLED 50-SHOT PREFORM WEIGHT TOLERANCE BAND EVALUATION                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Shot History Slot [00]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[0] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 0 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[0] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[0] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 0 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[0] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 0 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [01]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[1] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 1 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[1] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[1] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 1 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[1] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 1 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [02]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[2] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 2 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[2] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[2] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 2 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[2] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 2 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [03]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[3] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 3 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[3] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[3] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 3 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[3] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 3 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [04]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[4] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 4 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[4] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[4] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 4 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[4] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 4 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [05]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[5] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 5 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[5] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[5] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 5 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[5] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 5 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [06]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[6] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 6 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[6] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[6] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 6 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[6] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 6 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [07]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[7] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 7 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[7] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[7] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 7 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[7] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 7 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [08]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[8] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 8 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[8] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[8] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 8 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[8] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 8 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [09]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[9] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 9 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[9] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[9] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 9 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[9] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 9 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [10]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[10] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 10 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[10] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[10] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 10 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[10] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 10 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [11]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[11] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 11 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[11] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[11] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 11 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[11] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 11 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [12]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[12] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 12 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[12] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[12] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 12 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[12] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 12 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [13]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[13] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 13 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[13] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[13] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 13 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[13] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 13 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [14]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[14] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 14 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[14] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[14] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 14 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[14] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 14 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [15]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[15] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 15 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[15] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[15] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 15 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[15] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 15 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [16]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[16] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 16 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[16] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[16] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 16 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[16] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 16 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [17]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[17] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 17 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[17] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[17] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 17 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[17] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 17 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [18]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[18] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 18 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[18] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[18] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 18 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[18] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 18 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [19]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[19] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 19 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[19] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[19] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 19 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[19] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 19 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [20]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[20] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 20 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[20] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[20] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 20 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[20] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 20 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [21]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[21] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 21 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[21] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[21] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 21 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[21] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 21 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [22]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[22] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 22 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[22] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[22] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 22 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[22] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 22 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [23]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[23] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 23 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[23] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[23] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 23 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[23] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 23 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [24]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[24] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 24 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[24] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[24] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 24 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[24] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 24 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [25]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[25] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 25 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[25] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[25] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 25 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[25] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 25 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [26]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[26] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 26 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[26] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[26] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 26 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[26] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 26 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [27]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[27] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 27 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[27] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[27] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 27 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[27] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 27 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [28]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[28] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 28 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[28] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[28] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 28 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[28] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 28 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [29]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[29] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 29 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[29] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[29] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 29 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[29] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 29 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [30]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[30] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 30 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[30] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[30] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 30 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[30] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 30 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [31]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[31] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 31 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[31] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[31] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 31 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[31] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 31 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [32]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[32] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 32 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[32] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[32] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 32 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[32] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 32 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [33]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[33] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 33 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[33] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[33] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 33 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[33] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 33 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [34]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[34] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 34 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[34] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[34] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 34 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[34] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 34 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [35]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[35] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 35 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[35] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[35] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 35 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[35] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 35 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [36]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[36] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 36 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[36] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[36] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 36 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[36] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 36 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [37]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[37] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 37 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[37] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[37] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 37 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[37] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 37 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [38]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[38] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 38 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[38] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[38] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 38 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[38] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 38 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [39]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[39] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 39 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[39] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[39] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 39 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[39] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 39 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [40]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[40] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 40 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[40] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[40] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 40 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[40] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 40 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [41]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[41] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 41 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[41] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[41] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 41 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[41] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 41 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [42]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[42] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 42 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[42] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[42] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 42 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[42] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 42 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [43]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[43] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 43 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[43] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[43] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 43 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[43] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 43 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [44]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[44] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 44 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[44] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[44] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 44 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[44] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 44 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [45]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[45] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 45 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[45] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[45] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 45 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[45] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 45 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [46]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[46] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 46 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[46] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[46] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 46 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[46] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 46 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [47]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[47] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 47 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[47] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[47] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 47 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[47] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 47 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [48]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[48] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 48 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[48] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[48] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 48 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[48] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 48 Critical Cushion Loss [mm] *)
END_IF;

(* Shot History Slot [49]: Part Weight Upper/Lower Tolerance Verification *)
IF aQuality_WeightBuffer[49] > fQuality_WeightUSL_g THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Shot 49 Exceeded Weight USL [g] *)
ELSIF (aQuality_WeightBuffer[49] < fQuality_WeightLSL_g) AND (aQuality_WeightBuffer[49] > 1.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Shot 49 Below Weight LSL [g] *)
END_IF;
IF aQuality_CushionBuffer[49] < 2.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Shot 49 Critical Cushion Loss [mm] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.5 PRODUCTION SHOT COUNTERS, RUN-TIME TOTALIZERS & FIRST-SCAN INITIALIZATION                        *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bShotCompletedTrigger THEN
    nTotal_ShotsProduced := nTotal_ShotsProduced + 1;
    nTotal_PreformsProduced := nTotal_PreformsProduced + 96; (* 96 Cavities per Shot *)
    fTotal_ResinConsumed_kg := fTotal_ResinConsumed_kg + (19.00 * 96.0 / 1000.0); (* ~1.824 kg PET / Shot *)
END_IF;
IF ePackMLState = 9 THEN
    fTotal_ProductionHours_h := fTotal_ProductionHours_h + (fCycleTime_s / 3600.0);
END_IF;

(* Reset first scan initialization flag *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK