FUNCTION_BLOCK FB_Automotive_Powertrain_ColdEngineDyno_AcousticFFT
(* ============================================================================ *)
(* LUMINA PRINCIPAL AUTOMATION FELLOW - CYBER-PHYSICAL SYSTEM ARCHITECTURE      *)
(* Domain       : Automotive & Commercial Vehicles - Powertrain End-of-Line     *)
(* Target Asset : Automated Cold Engine Dynamometer Testing Stand + 16-Order FFT*)
(* Standards    : IEC 61131-3 Ed.3, ANSI/ISA-88 PackML, ANSI/ISA-18.2 Alarms,   *)
(*                ISO 13849-1 Category 4 / PL e Safety Instrumented Functions   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- 1. High-Inertia AC Synchronous Dynamometer Motoring Unit (0-3,500 RPM) --- *)
    rDynoSpeedFeedback_RPM          : REAL := 0.0;      (* Measured dyno shaft rotational speed [rpm] *)
    rDynoTorqueFeedback_Nm          : REAL := 0.0;      (* Measured dyno air-gap motoring/braking torque [Nm] *)
    rDynoDCBusVoltage_V             : REAL := 680.0;    (* Inverter DC link bus voltage [V] *)
    rDynoDriveCurrent_A             : REAL := 0.0;      (* Stator phase RMS current [A] *)
    rDynoStatorTemp_degC            : REAL := 35.0;     (* Synchronous motor stator winding temperature [deg C] *)
    rDynoBearingTempDE_degC         : REAL := 32.0;     (* Drive-end ceramic bearing housing temperature [deg C] *)
    rDynoBearingTempNDE_degC        : REAL := 31.0;     (* Non-drive-end bearing housing temperature [deg C] *)
    bDynoDriveReady                 : BOOL := FALSE;    (* AC drive power stage ready and pre-charged *)
    bDynoDriveFault                 : BOOL := FALSE;    (* AC drive hardware fault bit *)

    (* --- 2. Crankshaft Optical Encoder (0.1 deg Angle Resolution, 4-Stroke 720 deg) --- *)
    rCrankAngle_deg                 : REAL := 0.0;      (* Instantaneous 4-stroke crank angle 0.0..719.9 [deg] *)
    rCrankSpeedInstant_RPM          : REAL := 0.0;      (* Encoder-derived instantaneous crankshaft speed [rpm] *)
    bCrankIndexZPulse               : BOOL := FALSE;    (* Cylinder 1 TDC Compression index Z-channel pulse *)
    bCrankEncoderValid              : BOOL := TRUE;     (* Optical encoder quadrature signal integrity OK *)
    udiEncoderPulseCount            : UDINT := 0;       (* Cumulative 3600 PPR quadrature pulse counter *)

    (* --- 3. 2oo3 TMR Triad #1: Engine Lube Oil Main Gallery Pressure [bar] --- *)
    rOilGalleryPress_ChA_bar        : REAL := 0.0;      (* Oil gallery pressure transducer channel A [bar] *)
    rOilGalleryPress_ChB_bar        : REAL := 0.0;      (* Oil gallery pressure transducer channel B [bar] *)
    rOilGalleryPress_ChC_bar        : REAL := 0.0;      (* Oil gallery pressure transducer channel C [bar] *)
    bOilPress_ChA_Healthy           : BOOL := TRUE;     (* Channel A 4-20mA loop health OK *)
    bOilPress_ChB_Healthy           : BOOL := TRUE;     (* Channel B 4-20mA loop health OK *)
    bOilPress_ChC_Healthy           : BOOL := TRUE;     (* Channel C 4-20mA loop health OK *)

    (* --- 4. 2oo3 TMR Triad #2: Master In-Cylinder Piezo Compression Pressure [bar] --- *)
    rCyl1PeakPress_ChA_bar          : REAL := 0.0;      (* Piezo compression peak pressure sensor A [bar] *)
    rCyl1PeakPress_ChB_bar          : REAL := 0.0;      (* Piezo compression peak pressure sensor B [bar] *)
    rCyl1PeakPress_ChC_bar          : REAL := 0.0;      (* Piezo compression peak pressure sensor C [bar] *)
    bCylPress_ChA_Healthy           : BOOL := TRUE;     (* Piezo charge amplifier channel A healthy *)
    bCylPress_ChB_Healthy           : BOOL := TRUE;     (* Piezo charge amplifier channel B healthy *)
    bCylPress_ChC_Healthy           : BOOL := TRUE;     (* Piezo charge amplifier channel C healthy *)
    rCyl1InstPress_bar              : REAL := 1.013;    (* Crank-angle resolved cylinder 1 pressure [bar] *)
    rCyl2InstPress_bar              : REAL := 1.013;    (* Crank-angle resolved cylinder 2 pressure [bar] *)
    rCyl3InstPress_bar              : REAL := 1.013;    (* Crank-angle resolved cylinder 3 pressure [bar] *)
    rCyl4InstPress_bar              : REAL := 1.013;    (* Crank-angle resolved cylinder 4 pressure [bar] *)

    (* --- 5. 2oo3 TMR Triad #3: Coolant Conditioning Supply Pressure [bar] --- *)
    rCoolantPress_ChA_bar           : REAL := 0.0;      (* Coolant supply pressure sensor channel A [bar] *)
    rCoolantPress_ChB_bar           : REAL := 0.0;      (* Coolant supply pressure sensor channel B [bar] *)
    rCoolantPress_ChC_bar           : REAL := 0.0;      (* Coolant supply pressure sensor channel C [bar] *)
    bCoolantPress_ChA_Healthy       : BOOL := TRUE;     (* Coolant pressure channel A loop health *)
    bCoolantPress_ChB_Healthy       : BOOL := TRUE;     (* Coolant pressure channel B loop health *)
    bCoolantPress_ChC_Healthy       : BOOL := TRUE;     (* Coolant pressure channel C loop health *)

    (* --- 6. 2oo3 TMR Triad #4: Rotary Strain-Gauge Shaft Torque Cell [Nm] --- *)
    rTorqueCell_ChA_Nm              : REAL := 0.0;      (* Inline rotary torque transducer bridge A [Nm] *)
    rTorqueCell_ChB_Nm              : REAL := 0.0;      (* Inline rotary torque transducer bridge B [Nm] *)
    rTorqueCell_ChC_Nm              : REAL := 0.0;      (* Inline rotary torque transducer bridge C [Nm] *)
    bTorqueCell_ChA_Healthy         : BOOL := TRUE;     (* Telemetry torque bridge A healthy *)
    bTorqueCell_ChB_Healthy         : BOOL := TRUE;     (* Telemetry torque bridge B healthy *)
    bTorqueCell_ChC_Healthy         : BOOL := TRUE;     (* Telemetry torque bridge C healthy *)

    (* --- 7. Tri-Axial Piezo Accelerometers & Acoustic Microphone (Order Tracking) --- *)
    rAccelHeadX_m_s2                : REAL := 0.0;      (* Cylinder head tri-axial accel X-axis [m/s2] *)
    rAccelHeadY_m_s2                : REAL := 0.0;      (* Cylinder head tri-axial accel Y-axis [m/s2] *)
    rAccelHeadZ_m_s2                : REAL := 0.0;      (* Cylinder head tri-axial accel Z-axis [m/s2] *)
    rAccelBlockX_m_s2               : REAL := 0.0;      (* Crankcase block tri-axial accel X-axis [m/s2] *)
    rAccelBlockY_m_s2               : REAL := 0.0;      (* Crankcase block tri-axial accel Y-axis [m/s2] *)
    rAccelBlockZ_m_s2               : REAL := 0.0;      (* Crankcase block tri-axial accel Z-axis [m/s2] *)
    rAccelFrontCover_m_s2           : REAL := 0.0;      (* Timing chain front cover accelerometer [m/s2] *)
    rAcousticMicSPL_dB              : REAL := 45.0;     (* Near-field acoustic array microphone SPL [dB] *)
    rSampleRate_Hz                  : REAL := 51200.0;  (* High-speed DAQ vibration sampling rate [Hz] *)

    (* --- 8. High-Speed Pneumatic Fluid Docking Connectors & Auxiliary Process Sensors --- *)
    bOilDockLocked_Ch1              : BOOL := FALSE;    (* Oil docking collar reed switch channel 1 *)
    bOilDockLocked_Ch2              : BOOL := FALSE;    (* Oil docking collar reed switch channel 2 *)
    bCoolantDockLocked_Ch1          : BOOL := FALSE;    (* Coolant docking collar reed switch channel 1 *)
    bCoolantDockLocked_Ch2          : BOOL := FALSE;    (* Coolant docking collar reed switch channel 2 *)
    bFuelRailDockLocked_Ch1         : BOOL := FALSE;    (* Fuel rail quick-dock collar switch channel 1 *)
    bFuelRailDockLocked_Ch2         : BOOL := FALSE;    (* Fuel rail quick-dock collar switch channel 2 *)
    bEnginePalletClamped            : BOOL := FALSE;    (* Zero-point hydraulic/pneumatic pallet clamp confirmed *)
    bSplineCouplerEngaged           : BOOL := FALSE;    (* Dyno-to-flywheel spline coupling engaged sensor *)
    rPneumaticDockSupply_bar        : REAL := 6.5;      (* Shop pneumatic header pressure for couplers [bar] *)
    rFluidPurgeVacuum_bar           : REAL := -0.65;    (* Post-test fluid evacuation vacuum level [bar] *)
    rOilSumpTemp_degC               : REAL := 42.0;     (* Conditioned lube oil sump temperature [deg C] *)
    rCoolantInletTemp_degC          : REAL := 40.0;     (* Conditioned coolant inlet temperature [deg C] *)
    rCoolantFlow_Lpm                : REAL := 0.0;      (* Electromagnetic coolant flowmeter [L/min] *)
    rOilFlow_Lpm                    : REAL := 0.0;      (* Positive-displacement oil flowmeter [L/min] *)
    rFuelRailTestPress_bar          : REAL := 0.0;      (* Stoddard solvent / dry test fluid rail pressure [bar] *)
    rIntakeManifoldPress_bar        : REAL := 1.013;    (* Intake manifold absolute pressure MAP [bar] *)
    rExhaustBackPress_bar           : REAL := 1.015;    (* Exhaust manifold dynamic pulse pressure [bar] *)
    rAmbientCellTemp_degC           : REAL := 23.0;     (* Acoustic enclosure ambient air temperature [deg C] *)

    (* --- 9. Cat 4 / PL e Dual-Channel Safety Instrumented System (SIS) Inputs --- *)
    bEStop_ChA                      : BOOL := TRUE;     (* Emergency Stop dual-channel NC loop A (TRUE=OK) *)
    bEStop_ChB                      : BOOL := TRUE;     (* Emergency Stop dual-channel NC loop B (TRUE=OK) *)
    bEnclosureDoorLocked_ChA        : BOOL := FALSE;    (* Acoustic safety cell guard door interlock A *)
    bEnclosureDoorLocked_ChB        : BOOL := FALSE;    (* Acoustic safety cell guard door interlock B *)
    bLightCurtainClear_ChA          : BOOL := TRUE;     (* Operator load station light curtain OSSD A *)
    bLightCurtainClear_ChB          : BOOL := TRUE;     (* Operator load station light curtain OSSD B *)
    bDynoSTO_Active_ChA             : BOOL := TRUE;     (* Drive Safe Torque Off feedback channel A *)
    bDynoSTO_Active_ChB             : BOOL := TRUE;     (* Drive Safe Torque Off feedback channel B *)
    bSafetyResetPulse               : BOOL := FALSE;    (* Momentary safety relay manual reset pushbutton *)

    (* --- 10. PackML Supervisory Commands & Engine Traceability --- *)
    iCmdPackMLMode                  : INT := 1;         (* 1=Production, 2=Maintenance, 3=Calibration *)
    bCmdStart                       : BOOL := FALSE;    (* PackML Start command *)
    bCmdStop                        : BOOL := FALSE;    (* PackML Stop command *)
    bCmdHold                        : BOOL := FALSE;    (* PackML Hold command *)
    bCmdUnhold                      : BOOL := FALSE;    (* PackML Unhold command *)
    bCmdSuspend                     : BOOL := FALSE;    (* PackML Suspend command *)
    bCmdUnsuspend                   : BOOL := FALSE;    (* PackML Unsuspend command *)
    bCmdReset                       : BOOL := FALSE;    (* PackML Reset command *)
    bCmdAbort                       : BOOL := FALSE;    (* PackML Abort command *)
    bCmdClear                       : BOOL := FALSE;    (* PackML Clear command *)
    bCmdAlarmAck                    : BOOL := FALSE;    (* ISA-18.2 Operator Alarm Acknowledge *)
    udiEngineSerialID               : UDINT := 100001;  (* Engine RFID/Barcode serial number *)
    iEngineFamilyCode               : INT := 4;         (* 4=I4_2.0L, 6=V6_3.0L, 8=V8_5.0L *)
    rCycleTime_ms                   : REAL := 10.0;     (* Deterministic PLC scan period dt [ms] *)
END_VAR

VAR_OUTPUT
    (* --- 1. Dynamometer & Fluid Conditioning Actuator Commands --- *)
    rCmdDynoSpeedSetpoint_RPM       : REAL := 0.0;      (* MPC-optimized dyno rotational speed setpoint [rpm] *)
    rCmdDynoTorqueLimit_Nm          : REAL := 0.0;      (* Dynamic motoring torque ceiling [Nm] *)
    rCmdOilPumpVFD_pct              : REAL := 0.0;      (* Conditioned oil supply VFD command 0-100 [%] *)
    rCmdCoolantValve_pct            : REAL := 0.0;      (* Coolant proportional conditioning valve 0-100 [%] *)
    rCmdFuelRailPrV_pct             : REAL := 0.0;      (* High-pressure test rail proportional valve [%] *)
    bCmdDynoDriveEnable             : BOOL := FALSE;    (* AC drive pulse enable command *)
    bCmdSafetySTO_Release           : BOOL := FALSE;    (* Dual-channel Safe Torque Off release output *)
    bCmdEnclosureGuardLock          : BOOL := FALSE;    (* Solenoid safety guard door lock command *)

    (* --- 2. High-Speed Pneumatic Fluid Docking & Spline Coupling Commands --- *)
    bCmdPneumaticOilDockExtend      : BOOL := FALSE;    (* Extend oil gallery quick-disconnect actuator *)
    bCmdPneumaticCoolantDockExtend  : BOOL := FALSE;    (* Extend coolant quick-disconnect actuator *)
    bCmdPneumaticFuelDockExtend     : BOOL := FALSE;    (* Extend fuel rail quick-disconnect actuator *)
    bCmdSplineCouplerExtend         : BOOL := FALSE;    (* Engage flywheel spline shaft actuator *)
    bCmdPurgeVacuumValve            : BOOL := FALSE;    (* Post-test fluid evacuation vacuum valve *)
    bCmdPurgeAirBlast               : BOOL := FALSE;    (* Compressed air purge blast valve *)

    (* --- 3. 2oo3 Voted Primary Process Variables --- *)
    rOilPressVoted_bar              : REAL := 0.0;      (* 2oo3 voted lube oil gallery pressure [bar] *)
    rCylPeakPressVoted_bar          : REAL := 0.0;      (* 2oo3 voted cylinder peak compression [bar] *)
    rCoolantPressVoted_bar          : REAL := 0.0;      (* 2oo3 voted coolant circuit pressure [bar] *)
    rTorqueVoted_Nm                 : REAL := 0.0;      (* 2oo3 voted shaft motoring torque [Nm] *)

    (* --- 4. Real-Time 16-Order Acoustic/Vibration Diagnostic Outputs --- *)
    rOrder05_CamHalf_m_s2           : REAL := 0.0;      (* 0.5x Camshaft/misfire sub-order amplitude [m/s2] *)
    rOrder10_CrankUnbal_m_s2        : REAL := 0.0;      (* 1.0x Crankshaft unbalance amplitude [m/s2] *)
    rOrder20_Firing_m_s2            : REAL := 0.0;      (* 2.0x Primary 4-cyl firing order amplitude [m/s2] *)
    rOrder25_RodBearing_m_s2        : REAL := 0.0;      (* 2.5x Crank/rod bearing clearance knock [m/s2] *)
    rOrder80_ValveLash_m_s2         : REAL := 0.0;      (* 8.0x Valve lash seating impulse amplitude [m/s2] *)
    rOrder100_TimingChain_m_s2      : REAL := 0.0;      (* 10.0x Timing chain sprocket mesh noise [m/s2] *)
    rOrder160_PistonSlap_m_s2       : REAL := 0.0;      (* 16.0x Piston ring/skirt slap amplitude [m/s2] *)
    rOverallAcousticRMS_dB          : REAL := 0.0;      (* Filtered near-field acoustic RMS level [dB] *)
    bFaultValveLashExcess           : BOOL := FALSE;    (* Automated diagnosis: valve lash out of spec *)
    bFaultTimingChainNoise          : BOOL := FALSE;    (* Automated diagnosis: timing chain tensioner/mesh *)
    bFaultBearingClearance          : BOOL := FALSE;    (* Automated diagnosis: main/rod bearing clearance *)
    bFaultCompressionLeak           : BOOL := FALSE;    (* Automated diagnosis: cylinder compression imbalance *)

    (* --- 5. PackML State, EOL Quality Verdict, SPC Cpk & Bit-Packed Telemetry --- *)
    iPackMLState                    : INT := 1;         (* Active PackML state ID 0..16 *)
    iExecuteSubStep                 : INT := 0;         (* Active cold-test sub-phase step *)
    bTestPassFlag                   : BOOL := FALSE;    (* End-of-line cold engine test PASS verdict *)
    bTestFailFlag                   : BOOL := FALSE;    (* End-of-line cold engine test FAIL verdict *)
    bSafetyTripActive               : BOOL := FALSE;    (* Cat 4 / PL e Safety trip latched *)
    rCpk_PeakCompression            : REAL := 1.67;     (* Rolling 50-engine SPC Cpk for compression *)
    rCpk_Order2Vib                  : REAL := 1.67;     (* Rolling 50-engine SPC Cpk for 2.0x vibration *)
    rCpk_FrictionTorque             : REAL := 1.67;     (* Rolling 50-engine SPC Cpk for friction torque *)
    dwAlarmWord1                    : DWORD := 16#00000000; (* ISA-18.2 Alarm register 1 (bits 0..31) *)
    dwAlarmWord2                    : DWORD := 16#00000000; (* ISA-18.2 Alarm register 2 (bits 0..31) *)
    dwTelemetryStatusWord           : DWORD := 16#00000000; (* 32-bit equipment health & PackML status *)
    dwSafetyInterlockWord           : DWORD := 16#00000000; (* 32-bit Cat 4 / PL e diagnostic register *)
    dwOrderHealthWord               : DWORD := 16#00000000; (* 32-bit 16-order FFT threshold status *)
END_VAR

VAR
    (* --- Initialization & Scan Timing --- *)
    bMatricesInitialized            : BOOL := FALSE;    (* One-shot cyber-physical matrix init flag *)
    rDt_s                           : REAL := 0.010;    (* Scan time converted to seconds [s] *)
    udiScanCounter                  : UDINT := 0;       (* Monotonic PLC scan counter *)

    (* --- Phase 1: 2oo3 TMR Voting & Discrepancy State Registers (4 Triads) --- *)
    arrTmrDiscrepTimer_ms           : ARRAY[1..4] OF REAL := [4(0.0)];   (* Pairwise discrepancy timer [ms] *)
    arrTmrHealthMask                : ARRAY[1..4] OF INT := [4(7)];      (* Bitmask 7=ABC, 3=AB, 5=AC, 6=BC *)
    arrTmrMode                      : ARRAY[1..4] OF INT := [4(3)];      (* 3=2oo3, 2=2oo2, 1=1oo1, 0=FAULT *)
    arrTmrPrevVoted                 : ARRAY[1..4] OF REAL := [4(0.0)];   (* Previous scan voted PV for slew *)
    arrTmrRawVoted                  : ARRAY[1..4] OF REAL := [4(0.0)];   (* Unfiltered voted PV *)
    arrTmrFaultLatched              : ARRAY[1..4] OF BOOL := [4(FALSE)]; (* Total triad loss latch *)
    rTmrMaxDelta_Oil_bar            : REAL := 0.35;     (* Oil triad discrepancy tolerance [bar] *)
    rTmrMaxDelta_Cyl_bar            : REAL := 1.20;     (* Piezo compression discrepancy tolerance [bar] *)
    rTmrMaxDelta_Cool_bar           : REAL := 0.25;     (* Coolant pressure discrepancy tolerance [bar] *)
    rTmrMaxDelta_Trq_Nm             : REAL := 6.50;     (* Shaft torque discrepancy tolerance [Nm] *)
    rTmrDiscrepLimit_ms             : REAL := 150.0;    (* Discrepancy confirmation debounce [ms] *)

    (* --- Phase 2: 8x8 Discrete State-Space Observer Matrices & Vectors --- *)
    matA                            : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A *)
    matB                            : ARRAY[1..8, 1..4] OF REAL; (* Discrete input matrix B *)
    matC                            : ARRAY[1..4, 1..8] OF REAL; (* Output measurement matrix C *)
    matD                            : ARRAY[1..4, 1..4] OF REAL; (* Direct feedthrough matrix D *)
    matL                            : ARRAY[1..8, 1..4] OF REAL; (* Luenberger observer correction gain L *)
    vecX                            : ARRAY[1..8] OF REAL := [8(0.0)]; (* Current state estimate x[k] *)
    vecX_Pred                       : ARRAY[1..8] OF REAL := [8(0.0)]; (* A-priori predicted state x_hat[k+1|k] *)
    vecX_Next                       : ARRAY[1..8] OF REAL := [8(0.0)]; (* Corrected posterior state x[k+1] *)
    vecU                            : ARRAY[1..4] OF REAL := [4(0.0)]; (* Applied control vector u[k] *)
    vecY_Meas                       : ARRAY[1..4] OF REAL := [4(0.0)]; (* 2oo3 voted sensor output vector y[k] *)
    vecY_Hat                        : ARRAY[1..4] OF REAL := [4(0.0)]; (* Predicted output y_hat[k] *)
    vecInnov                        : ARRAY[1..4] OF REAL := [4(0.0)]; (* Innovation residual e[k] = y - y_hat *)
    rObserverResidualNorm           : REAL := 0.0;      (* Euclidean norm of observer residual *)

    (* --- Phase 2B: 16-Order Synchronous FFT & Crank-Angle Compression Buffers --- *)
    arrOrderTarget                  : ARRAY[1..16] OF REAL := [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 6.0, 8.0, 10.0, 12.0, 14.0, 16.0, 18.0, 24.0];
    arrOrderHeadReal                : ARRAY[1..16] OF REAL := [16(0.0)]; (* Cylinder head DFT real component *)
    arrOrderHeadImag                : ARRAY[1..16] OF REAL := [16(0.0)]; (* Cylinder head DFT imag component *)
    arrOrderHeadMag                 : ARRAY[1..16] OF REAL := [16(0.0)]; (* Cylinder head order magnitude [m/s2] *)
    arrOrderBlockReal               : ARRAY[1..16] OF REAL := [16(0.0)]; (* Block accelerometer DFT real comp *)
    arrOrderBlockImag               : ARRAY[1..16] OF REAL := [16(0.0)]; (* Block accelerometer DFT imag comp *)
    arrOrderBlockMag                : ARRAY[1..16] OF REAL := [16(0.0)]; (* Block order magnitude [m/s2] *)
    arrOrderFrontReal               : ARRAY[1..16] OF REAL := [16(0.0)]; (* Timing cover DFT real comp *)
    arrOrderFrontImag               : ARRAY[1..16] OF REAL := [16(0.0)]; (* Timing cover DFT imag comp *)
    arrOrderFrontMag                : ARRAY[1..16] OF REAL := [16(0.0)]; (* Timing cover order magnitude [m/s2] *)
    arrOrderMicReal                 : ARRAY[1..16] OF REAL := [16(0.0)]; (* Acoustic mic DFT real comp *)
    arrOrderMicImag                 : ARRAY[1..16] OF REAL := [16(0.0)]; (* Acoustic mic DFT imag comp *)
    arrOrderMicMag                  : ARRAY[1..16] OF REAL := [16(0.0)]; (* Acoustic order magnitude [dB] *)
    arrOrderPeakHold                : ARRAY[1..16] OF REAL := [16(0.0)]; (* Max-hold order amplitude over sweep [m/s2] *)
    arrOrderLimitHH                 : ARRAY[1..16] OF REAL := [1.2, 2.5, 1.4, 4.8, 2.2, 2.8, 1.9, 3.6, 3.2, 5.5, 6.0, 4.5, 3.8, 4.2, 3.5, 3.0];
    arrOrderLimitH                  : ARRAY[1..16] OF REAL := [0.8, 1.8, 1.0, 3.5, 1.5, 2.0, 1.3, 2.6, 2.3, 4.0, 4.3, 3.2, 2.7, 3.0, 2.5, 2.1];
    arrCylPeakRecorded              : ARRAY[1..4] OF REAL := [4(0.0)];   (* Peak compression per cylinder [bar] *)
    arrCylMinExhaust                : ARRAY[1..4] OF REAL := [4(5.0)];   (* Exhaust stroke trough per cylinder [bar] *)
    rCylImbalanceDelta_bar          : REAL := 0.0;      (* Max-to-min cylinder compression spread [bar] *)
    rCrankPhaseRad                  : REAL := 0.0;      (* Current crank angle in radians [rad] *)
    rFftDecayAlpha                  : REAL := 0.94;     (* Exponential forgetting factor per cycle *)
    rAcousticEnergyAccum            : REAL := 0.0;      (* Running acoustic RMS energy accumulator *)

    (* --- Phase 3: Receding-Horizon MPC (N=8) Matrices & PGD Optimization State --- *)
    matQ                            : ARRAY[1..8, 1..8] OF REAL; (* State tracking penalty Q *)
    matR                            : ARRAY[1..4, 1..4] OF REAL; (* Control increment penalty R *)
    matP                            : ARRAY[1..8, 1..8] OF REAL; (* Terminal Riccati penalty P *)
    vecX_Ref                        : ARRAY[1..8] OF REAL := [8(0.0)]; (* Target state trajectory setpoint *)
    arrMpcX                         : ARRAY[0..8, 1..8] OF REAL; (* Predicted trajectory over N=8 horizon *)
    arrMpcU                         : ARRAY[0..7, 1..4] OF REAL; (* Control sequence u[k|t] for k=0..7 *)
    arrMpcLambda                    : ARRAY[0..8, 1..8] OF REAL; (* Costate / adjoint variables *)
    arrMpcGradU                     : ARRAY[0..7, 1..4] OF REAL; (* Cost gradient dJ/du[k] *)
    vecU_Min                        : ARRAY[1..4] OF REAL := [-150.0, 0.0, 0.0, 0.0];
    vecU_Max                        : ARRAY[1..4] OF REAL := [450.0, 100.0, 100.0, 100.0];
    vecDu_SlewMax                   : ARRAY[1..4] OF REAL := [35.0, 12.0, 10.0, 15.0];
    rMpcCostJ                       : REAL := 0.0;      (* Total quadratic MPC objective cost J *)
    rMpcStepAlpha                   : REAL := 0.0025;   (* Projected gradient descent step size *)

    (* --- Phase 4: 17-State PackML Finite State Machine & Test Sequence Timers --- *)
    rPackMLStateTimer_ms            : REAL := 0.0;      (* Time elapsed in current PackML state [ms] *)
    rExecuteStepTimer_ms            : REAL := 0.0;      (* Time elapsed in current cold-test step [ms] *)
    rDockSealVerifyTimer_ms         : REAL := 0.0;      (* Pneumatic fluid coupler lock verification [ms] *)
    rPreLubeHoldTimer_ms            : REAL := 0.0;      (* Low-RPM oil gallery priming dwell [ms] *)
    rTargetDynoSpeed_RPM            : REAL := 0.0;      (* PackML sequence reference speed [rpm] *)
    rTargetOilPress_bar             : REAL := 4.2;      (* Target lube oil gallery pressure [bar] *)
    rTargetCoolantTemp_degC         : REAL := 40.0;     (* Target coolant bulk temperature [deg C] *)
    rTargetFuelRail_bar             : REAL := 3.5;      (* Target fuel rail leak/pressure test [bar] *)
    rCoastDownFriction_Nm           : REAL := 0.0;      (* Measured parasitic engine friction torque [Nm] *)
    rFuelRailDecayRate_bar_s        : REAL := 0.0;      (* Closed-rail pressure decay rate [bar/s] *)
    rFuelRailStartPress_bar         : REAL := 0.0;      (* Fuel rail pressure at start of decay check [bar] *)

    (* --- Phase 5: ANSI/ISA-18.2 Multi-Tier Alarm Arrays (32 Channels) --- *)
    arrAlmActive                    : ARRAY[1..32] OF BOOL := [32(FALSE)];
    arrAlmLatched                   : ARRAY[1..32] OF BOOL := [32(FALSE)];
    arrAlmAcked                     : ARRAY[1..32] OF BOOL := [32(TRUE)];
    arrAlmShelved                   : ARRAY[1..32] OF BOOL := [32(FALSE)];
    arrAlmOnTimer_ms                : ARRAY[1..32] OF REAL := [32(0.0)];
    arrAlmOffTimer_ms               : ARRAY[1..32] OF REAL := [32(0.0)];
    arrAlmPriority                  : ARRAY[1..32] OF INT := [1,1,2,2,1,2,3,1, 2,1,2,1,2,2,1,1, 2,1,2,1,2,1,2,1, 2,1,2,1,2,1,2,3];

    (* --- Phase 6: Cat 4 / PL e Dual-Channel Safety Interlock Registers --- *)
    rSafeEStopDiscrep_ms            : REAL := 0.0;      (* Dual-channel E-Stop discrepancy timer [ms] *)
    rSafeDoorDiscrep_ms             : REAL := 0.0;      (* Guard door interlock discrepancy timer [ms] *)
    rSafeCurtainDiscrep_ms          : REAL := 0.0;      (* Light curtain OSSD discrepancy timer [ms] *)
    rSafeStoDiscrep_ms              : REAL := 0.0;      (* Drive STO feedback discrepancy timer [ms] *)
    rSafeDockDiscrep_ms             : REAL := 0.0;      (* Pneumatic coupler dual-reed discrepancy [ms] *)
    bSafeFaultEStop                 : BOOL := FALSE;    (* E-Stop dual-channel fault or trip *)
    bSafeFaultDoor                  : BOOL := FALSE;    (* Safety enclosure door open or discrepant *)
    bSafeFaultCurtain               : BOOL := FALSE;    (* Light curtain breach or OSSD fault *)
    bSafeFaultSTO                   : BOOL := FALSE;    (* Safe Torque Off feedback mismatch *)
    bSafeFaultDock                  : BOOL := FALSE;    (* High-pressure fluid dock unsafe condition *)
    bPrevSafetyResetPulse           : BOOL := FALSE;    (* Rising-edge detector for safety reset *)

    (* --- Phase 7: Rolling 50-Engine SPC Cpk Buffers & Helper Scalars --- *)
    arrSpcCompression               : ARRAY[1..50] OF REAL := [50(18.5)]; (* 50-engine peak compression [bar] *)
    arrSpcOrder2Vib                 : ARRAY[1..50] OF REAL := [50(1.85)]; (* 50-engine 2.0x firing vib [m/s2] *)
    arrSpcFrictionTorque            : ARRAY[1..50] OF REAL := [50(38.0)]; (* 50-engine friction torque [Nm] *)
    iSpcWriteIdx                    : INT := 1;         (* Circular SPC ring buffer index 1..50 *)
    bPrevTestCompleteEdge           : BOOL := FALSE;    (* One-shot trigger to log engine into SPC *)
    rSpcMeanComp                    : REAL := 18.5;     (* Rolling mean compression [bar] *)
    rSpcStdComp                     : REAL := 0.25;     (* Rolling std dev compression [bar] *)
    rSpcMeanVib                     : REAL := 1.85;     (* Rolling mean 2.0x vibration [m/s2] *)
    rSpcStdVib                      : REAL := 0.15;     (* Rolling std dev 2.0x vibration [m/s2] *)
    rSpcMeanTrq                     : REAL := 38.0;     (* Rolling mean friction torque [Nm] *)
    rSpcStdTrq                      : REAL := 1.20;     (* Rolling std dev friction torque [Nm] *)

    (* --- Loop & Scratch Arithmetic Registers --- *)
    idxA                            : INT := 0;
    idxB                            : INT := 0;
    rTmp1                           : REAL := 0.0;
    rTmp2                           : REAL := 0.0;
    rTmp3                           : REAL := 0.0;
    rTmpSin                         : REAL := 0.0;
    rTmpCos                         : REAL := 0.0;
    rTmpAngle                       : REAL := 0.0;
    rTmpSqrtIn                      : REAL := 0.0;
    rTmpSqrtOut                     : REAL := 0.0;
END_VAR

(* ============================================================================ *)
(* PHASE 0: SCAN TIMING & EXPLICIT 8x8 STATE-SPACE / MPC MATRIX INITIALIZATION  *)
(* ============================================================================ *)
udiScanCounter := udiScanCounter + 1;
IF (rCycleTime_ms >= 1.0) AND (rCycleTime_ms <= 100.0) THEN
    rDt_s := rCycleTime_ms * 0.001;
ELSE
    rDt_s := 0.010;
END_IF;

IF NOT bMatricesInitialized THEN
    (* --- Discrete State Transition Matrix A (8x8) at dt = 10 [ms] --- *)
    (* States: x1=Omega_err [rad/s], x2=ShaftTwist [rad], x3=OilPress [bar], *)
    (*         x4=CylComp [bar], x5=CoolantTemp [deg C], x6=FrictionTrq [Nm], *)
    (*         x7=HeadVibEnv [m/s2], x8=AcousticEnergy [Pa]                  *)
    (* Row 1: Crank angular velocity coupling *)
    matA[1, 1] := 0.962000;
    matA[1, 2] := -0.185000;
    matA[1, 3] := 0.004000;
    matA[1, 4] := -0.012000;
    matA[1, 5] := 0.001000;
    matA[1, 6] := -0.045000;
    matA[1, 7] := 0.000000;
    matA[1, 8] := 0.000000;
    (* Row 2: Dyno-to-flywheel spline torsional stiffness coupling *)
    matA[2, 1] := 0.009800;
    matA[2, 2] := 0.985000;
    matA[2, 3] := 0.000000;
    matA[2, 4] := 0.000500;
    matA[2, 5] := 0.000000;
    matA[2, 6] := -0.001200;
    matA[2, 7] := 0.000000;
    matA[2, 8] := 0.000000;
    (* Row 3: Lube oil gallery pressure hydraulic capacitance *)
    matA[3, 1] := 0.014500;
    matA[3, 2] := 0.000000;
    matA[3, 3] := 0.941000;
    matA[3, 4] := 0.000000;
    matA[3, 5] := -0.008500;
    matA[3, 6] := 0.002000;
    matA[3, 7] := 0.000000;
    matA[3, 8] := 0.000000;
    (* Row 4: In-cylinder compression polytropic blow-by decay *)
    matA[4, 1] := 0.032000;
    matA[4, 2] := 0.004000;
    matA[4, 3] := 0.001500;
    matA[4, 4] := 0.918000;
    matA[4, 5] := -0.003000;
    matA[4, 6] := 0.000000;
    matA[4, 7] := 0.000000;
    matA[4, 8] := 0.000000;
    (* Row 5: Coolant thermal jacket bulk enthalpy retention *)
    matA[5, 1] := 0.000400;
    matA[5, 2] := 0.000000;
    matA[5, 3] := 0.000200;
    matA[5, 4] := 0.000800;
    matA[5, 5] := 0.996500;
    matA[5, 6] := 0.001500;
    matA[5, 7] := 0.000000;
    matA[5, 8] := 0.000000;
    (* Row 6: Stribeck boundary-hydrodynamic engine friction torque *)
    matA[6, 1] := 0.011000;
    matA[6, 2] := 0.002500;
    matA[6, 3] := -0.018000;
    matA[6, 4] := 0.006000;
    matA[6, 5] := -0.014000;
    matA[6, 6] := 0.955000;
    matA[6, 7] := 0.003000;
    matA[6, 8] := 0.000000;
    (* Row 7: Cylinder head high-freq mechanical impact envelope *)
    matA[7, 1] := 0.024000;
    matA[7, 2] := 0.016000;
    matA[7, 3] := -0.009000;
    matA[7, 4] := 0.014000;
    matA[7, 5] := 0.000500;
    matA[7, 6] := 0.008000;
    matA[7, 7] := 0.885000;
    matA[7, 8] := 0.021000;
    (* Row 8: Near-field crankcase acoustic pressure field decay *)
    matA[8, 1] := 0.018000;
    matA[8, 2] := 0.008000;
    matA[8, 3] := -0.004000;
    matA[8, 4] := 0.019000;
    matA[8, 5] := 0.000200;
    matA[8, 6] := 0.006500;
    matA[8, 7] := 0.042000;
    matA[8, 8] := 0.870000;

    (* --- Discrete Input Matrix B (8x4): u1=DynoTrq[Nm], u2=OilPump[%], u3=CoolVlv[%], u4=FuelPrV[%] --- *)
    matB[1, 1] := 0.042000;
    matB[1, 2] := -0.000500;
    matB[1, 3] := 0.000000;
    matB[1, 4] := 0.000000;
    matB[2, 1] := 0.001800;
    matB[2, 2] := 0.000000;
    matB[2, 3] := 0.000000;
    matB[2, 4] := 0.000000;
    matB[3, 1] := 0.000800;
    matB[3, 2] := 0.058000;
    matB[3, 3] := 0.000000;
    matB[3, 4] := 0.000000;
    matB[4, 1] := 0.003500;
    matB[4, 2] := 0.001000;
    matB[4, 3] := 0.000000;
    matB[4, 4] := 0.012000;
    matB[5, 1] := 0.000100;
    matB[5, 2] := 0.000200;
    matB[5, 3] := -0.014500;
    matB[5, 4] := 0.000000;
    matB[6, 1] := -0.001500;
    matB[6, 2] := -0.012000;
    matB[6, 3] := 0.003500;
    matB[6, 4] := 0.000000;
    matB[7, 1] := 0.004200;
    matB[7, 2] := -0.006500;
    matB[7, 3] := 0.000000;
    matB[7, 4] := 0.002500;
    matB[8, 1] := 0.003000;
    matB[8, 2] := -0.004000;
    matB[8, 3] := 0.000000;
    matB[8, 4] := 0.003800;

    (* --- Output Measurement Matrix C (4x8): y1=Speed[rpm], y2=Oil[bar], y3=Torque[Nm], y4=Comp[bar] --- *)
    matC[1, 1] := 9.549300;
    matC[1, 2] := 0.000000;
    matC[1, 3] := 0.000000;
    matC[1, 4] := 0.000000;
    matC[1, 5] := 0.000000;
    matC[1, 6] := 0.000000;
    matC[1, 7] := 0.000000;
    matC[1, 8] := 0.000000;
    matC[2, 1] := 0.000000;
    matC[2, 2] := 0.000000;
    matC[2, 3] := 1.000000;
    matC[2, 4] := 0.000000;
    matC[2, 5] := 0.000000;
    matC[2, 6] := 0.000000;
    matC[2, 7] := 0.000000;
    matC[2, 8] := 0.000000;
    matC[3, 1] := 0.000000;
    matC[3, 2] := 12.500000;
    matC[3, 3] := 0.000000;
    matC[3, 4] := 0.000000;
    matC[3, 5] := 0.000000;
    matC[3, 6] := 1.000000;
    matC[3, 7] := 0.000000;
    matC[3, 8] := 0.000000;
    matC[4, 1] := 0.000000;
    matC[4, 2] := 0.000000;
    matC[4, 3] := 0.000000;
    matC[4, 4] := 1.000000;
    matC[4, 5] := 0.000000;
    matC[4, 6] := 0.000000;
    matC[4, 7] := 0.000000;
    matC[4, 8] := 0.000000;

    (* --- Direct Feedthrough Matrix D (4x4) --- *)
    matD[1, 1] := 0.000000;
    matD[1, 2] := 0.000000;
    matD[1, 3] := 0.000000;
    matD[1, 4] := 0.000000;
    matD[2, 1] := 0.000000;
    matD[2, 2] := 0.012000;
    matD[2, 3] := 0.000000;
    matD[2, 4] := 0.000000;
    matD[3, 1] := 0.025000;
    matD[3, 2] := 0.000000;
    matD[3, 3] := 0.000000;
    matD[3, 4] := 0.000000;
    matD[4, 1] := 0.000000;
    matD[4, 2] := 0.000000;
    matD[4, 3] := 0.000000;
    matD[4, 4] := 0.008000;

    (* --- Luenberger State Observer Correction Gain Matrix L (8x4) --- *)
    matL[1, 1] := 0.048000;
    matL[1, 2] := 0.002000;
    matL[1, 3] := 0.015000;
    matL[1, 4] := 0.001000;
    matL[2, 1] := 0.003500;
    matL[2, 2] := 0.000000;
    matL[2, 3] := 0.028000;
    matL[2, 4] := 0.000000;
    matL[3, 1] := 0.001200;
    matL[3, 2] := 0.340000;
    matL[3, 3] := 0.000000;
    matL[3, 4] := 0.002000;
    matL[4, 1] := 0.002000;
    matL[4, 2] := 0.001000;
    matL[4, 3] := 0.001500;
    matL[4, 4] := 0.380000;
    matL[5, 1] := 0.000200;
    matL[5, 2] := 0.001500;
    matL[5, 3] := 0.000000;
    matL[5, 4] := 0.000500;
    matL[6, 1] := -0.008500;
    matL[6, 2] := -0.012000;
    matL[6, 3] := 0.290000;
    matL[6, 4] := 0.014000;
    matL[7, 1] := 0.004000;
    matL[7, 2] := -0.005000;
    matL[7, 3] := 0.045000;
    matL[7, 4] := 0.032000;
    matL[8, 1] := 0.003000;
    matL[8, 2] := -0.003000;
    matL[8, 3] := 0.028000;
    matL[8, 4] := 0.041000;

    (* --- MPC Quadratic State Cost Matrix Q (8x8) --- *)
    matQ[1, 1] := 18.000000;
    matQ[1, 2] := 0.250000;
    matQ[1, 3] := 0.000000;
    matQ[1, 4] := 0.000000;
    matQ[1, 5] := 0.000000;
    matQ[1, 6] := 0.000000;
    matQ[1, 7] := 0.000000;
    matQ[1, 8] := 0.000000;
    matQ[2, 1] := 0.250000;
    matQ[2, 2] := 25.000000;
    matQ[2, 3] := 0.250000;
    matQ[2, 4] := 0.000000;
    matQ[2, 5] := 0.000000;
    matQ[2, 6] := 0.000000;
    matQ[2, 7] := 0.000000;
    matQ[2, 8] := 0.000000;
    matQ[3, 1] := 0.000000;
    matQ[3, 2] := 0.250000;
    matQ[3, 3] := 42.000000;
    matQ[3, 4] := 0.250000;
    matQ[3, 5] := 0.000000;
    matQ[3, 6] := 0.000000;
    matQ[3, 7] := 0.000000;
    matQ[3, 8] := 0.000000;
    matQ[4, 1] := 0.000000;
    matQ[4, 2] := 0.000000;
    matQ[4, 3] := 0.250000;
    matQ[4, 4] := 12.000000;
    matQ[4, 5] := 0.250000;
    matQ[4, 6] := 0.000000;
    matQ[4, 7] := 0.000000;
    matQ[4, 8] := 0.000000;
    matQ[5, 1] := 0.000000;
    matQ[5, 2] := 0.000000;
    matQ[5, 3] := 0.000000;
    matQ[5, 4] := 0.250000;
    matQ[5, 5] := 8.500000;
    matQ[5, 6] := 0.250000;
    matQ[5, 7] := 0.000000;
    matQ[5, 8] := 0.000000;
    matQ[6, 1] := 0.000000;
    matQ[6, 2] := 0.000000;
    matQ[6, 3] := 0.000000;
    matQ[6, 4] := 0.000000;
    matQ[6, 5] := 0.250000;
    matQ[6, 6] := 6.000000;
    matQ[6, 7] := 0.250000;
    matQ[6, 8] := 0.000000;
    matQ[7, 1] := 0.000000;
    matQ[7, 2] := 0.000000;
    matQ[7, 3] := 0.000000;
    matQ[7, 4] := 0.000000;
    matQ[7, 5] := 0.000000;
    matQ[7, 6] := 0.250000;
    matQ[7, 7] := 15.000000;
    matQ[7, 8] := 0.250000;
    matQ[8, 1] := 0.000000;
    matQ[8, 2] := 0.000000;
    matQ[8, 3] := 0.000000;
    matQ[8, 4] := 0.000000;
    matQ[8, 5] := 0.000000;
    matQ[8, 6] := 0.000000;
    matQ[8, 7] := 0.250000;
    matQ[8, 8] := 10.000000;

    (* --- MPC Actuator Penalty Matrix R (4x4) --- *)
    matR[1, 1] := 0.085000;
    matR[1, 2] := 0.000000;
    matR[1, 3] := 0.000000;
    matR[1, 4] := 0.000000;
    matR[2, 1] := 0.000000;
    matR[2, 2] := 0.240000;
    matR[2, 3] := 0.000000;
    matR[2, 4] := 0.000000;
    matR[3, 1] := 0.000000;
    matR[3, 2] := 0.000000;
    matR[3, 3] := 0.350000;
    matR[3, 4] := 0.000000;
    matR[4, 1] := 0.000000;
    matR[4, 2] := 0.000000;
    matR[4, 3] := 0.000000;
    matR[4, 4] := 0.300000;

    (* --- MPC Terminal Riccati Cost Matrix P (8x8) --- *)
    matP[1, 1] := 36.000000;
    matP[1, 2] := 0.500000;
    matP[1, 3] := 0.000000;
    matP[1, 4] := 0.000000;
    matP[1, 5] := 0.000000;
    matP[1, 6] := 0.000000;
    matP[1, 7] := 0.000000;
    matP[1, 8] := 0.000000;
    matP[2, 1] := 0.500000;
    matP[2, 2] := 50.000000;
    matP[2, 3] := 0.500000;
    matP[2, 4] := 0.000000;
    matP[2, 5] := 0.000000;
    matP[2, 6] := 0.000000;
    matP[2, 7] := 0.000000;
    matP[2, 8] := 0.000000;
    matP[3, 1] := 0.000000;
    matP[3, 2] := 0.500000;
    matP[3, 3] := 84.000000;
    matP[3, 4] := 0.500000;
    matP[3, 5] := 0.000000;
    matP[3, 6] := 0.000000;
    matP[3, 7] := 0.000000;
    matP[3, 8] := 0.000000;
    matP[4, 1] := 0.000000;
    matP[4, 2] := 0.000000;
    matP[4, 3] := 0.500000;
    matP[4, 4] := 24.000000;
    matP[4, 5] := 0.500000;
    matP[4, 6] := 0.000000;
    matP[4, 7] := 0.000000;
    matP[4, 8] := 0.000000;
    matP[5, 1] := 0.000000;
    matP[5, 2] := 0.000000;
    matP[5, 3] := 0.000000;
    matP[5, 4] := 0.500000;
    matP[5, 5] := 17.000000;
    matP[5, 6] := 0.500000;
    matP[5, 7] := 0.000000;
    matP[5, 8] := 0.000000;
    matP[6, 1] := 0.000000;
    matP[6, 2] := 0.000000;
    matP[6, 3] := 0.000000;
    matP[6, 4] := 0.000000;
    matP[6, 5] := 0.500000;
    matP[6, 6] := 12.000000;
    matP[6, 7] := 0.500000;
    matP[6, 8] := 0.000000;
    matP[7, 1] := 0.000000;
    matP[7, 2] := 0.000000;
    matP[7, 3] := 0.000000;
    matP[7, 4] := 0.000000;
    matP[7, 5] := 0.000000;
    matP[7, 6] := 0.500000;
    matP[7, 7] := 30.000000;
    matP[7, 8] := 0.500000;
    matP[8, 1] := 0.000000;
    matP[8, 2] := 0.000000;
    matP[8, 3] := 0.000000;
    matP[8, 4] := 0.000000;
    matP[8, 5] := 0.000000;
    matP[8, 6] := 0.000000;
    matP[8, 7] := 0.500000;
    matP[8, 8] := 20.000000;

    bMatricesInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR VOTING WITH DISCREPANCY TIMERS & SLEW       *)
(* ============================================================================ *)
(* --- TMR Triad #1: Lube Oil Gallery Pressure [bar] --- *)
(* Step 1.1.1: Physical Range Sanity & Hardware Wire-Break Qualification *)
IF bOilPress_ChA_Healthy AND (rOilGalleryPress_ChA_bar >= -0.5) AND (rOilGalleryPress_ChA_bar <= 12.0) THEN
    idxA := 1;
ELSE
    idxA := 0;
END_IF;
IF bOilPress_ChB_Healthy AND (rOilGalleryPress_ChB_bar >= -0.5) AND (rOilGalleryPress_ChB_bar <= 12.0) THEN
    idxB := 1;
ELSE
    idxB := 0;
END_IF;
IF bOilPress_ChC_Healthy AND (rOilGalleryPress_ChC_bar >= -0.5) AND (rOilGalleryPress_ChC_bar <= 12.0) THEN
    arrTmrHealthMask[1] := (idxA * 1) + (idxB * 2) + 4;
ELSE
    arrTmrHealthMask[1] := (idxA * 1) + (idxB * 2);
END_IF;

(* Step 1.1.2: Pairwise Discrepancy Magnitude Evaluation [bar] *)
rTmp1 := ABS(rOilGalleryPress_ChA_bar - rOilGalleryPress_ChB_bar); (* |ChA - ChB| [bar] *)
rTmp2 := ABS(rOilGalleryPress_ChB_bar - rOilGalleryPress_ChC_bar); (* |ChB - ChC| [bar] *)
rTmp3 := ABS(rOilGalleryPress_ChA_bar - rOilGalleryPress_ChC_bar); (* |ChA - ChC| [bar] *)

IF arrTmrHealthMask[1] = 7 THEN
    (* All 3 hardware channels valid: check pairwise discrepancy against rTmrMaxDelta_Oil_bar *)
    IF (rTmp1 > rTmrMaxDelta_Oil_bar) OR (rTmp2 > rTmrMaxDelta_Oil_bar) OR (rTmp3 > rTmrMaxDelta_Oil_bar) THEN
        arrTmrDiscrepTimer_ms[1] := arrTmrDiscrepTimer_ms[1] + rCycleTime_ms;
    ELSE
        IF arrTmrDiscrepTimer_ms[1] > rCycleTime_ms THEN
            arrTmrDiscrepTimer_ms[1] := arrTmrDiscrepTimer_ms[1] - rCycleTime_ms;
        ELSE
            arrTmrDiscrepTimer_ms[1] := 0.0;
        END_IF;
    END_IF;

    (* Isolate rogue channel if discrepancy persists beyond rTmrDiscrepLimit_ms [ms] *)
    IF arrTmrDiscrepTimer_ms[1] >= rTmrDiscrepLimit_ms THEN
        IF (rTmp1 <= rTmrMaxDelta_Oil_bar) AND (rTmp2 > rTmrMaxDelta_Oil_bar) AND (rTmp3 > rTmrMaxDelta_Oil_bar) THEN
            (* ChA and ChB agree; ChC drifted -> degrade to 2oo2 (AB) *)
            arrTmrMode[1] := 2;
            arrTmrRawVoted[1] := 0.5 * (rOilGalleryPress_ChA_bar + rOilGalleryPress_ChB_bar);
        ELSIF (rTmp2 <= rTmrMaxDelta_Oil_bar) AND (rTmp1 > rTmrMaxDelta_Oil_bar) AND (rTmp3 > rTmrMaxDelta_Oil_bar) THEN
            (* ChB and ChC agree; ChA drifted -> degrade to 2oo2 (BC) *)
            arrTmrMode[1] := 2;
            arrTmrRawVoted[1] := 0.5 * (rOilGalleryPress_ChB_bar + rOilGalleryPress_ChC_bar);
        ELSIF (rTmp3 <= rTmrMaxDelta_Oil_bar) AND (rTmp1 > rTmrMaxDelta_Oil_bar) AND (rTmp2 > rTmrMaxDelta_Oil_bar) THEN
            (* ChA and ChC agree; ChB drifted -> degrade to 2oo2 (AC) *)
            arrTmrMode[1] := 2;
            arrTmrRawVoted[1] := 0.5 * (rOilGalleryPress_ChA_bar + rOilGalleryPress_ChC_bar);
        ELSE
            (* All 3 channels diverge simultaneously: median vote + fault latch *)
            arrTmrMode[1] := 0;
            arrTmrFaultLatched[1] := TRUE;
            IF ((rOilGalleryPress_ChA_bar >= rOilGalleryPress_ChB_bar) AND (rOilGalleryPress_ChA_bar <= rOilGalleryPress_ChC_bar)) OR ((rOilGalleryPress_ChA_bar <= rOilGalleryPress_ChB_bar) AND (rOilGalleryPress_ChA_bar >= rOilGalleryPress_ChC_bar)) THEN
                arrTmrRawVoted[1] := rOilGalleryPress_ChA_bar;
            ELSIF ((rOilGalleryPress_ChB_bar >= rOilGalleryPress_ChA_bar) AND (rOilGalleryPress_ChB_bar <= rOilGalleryPress_ChC_bar)) OR ((rOilGalleryPress_ChB_bar <= rOilGalleryPress_ChA_bar) AND (rOilGalleryPress_ChB_bar >= rOilGalleryPress_ChC_bar)) THEN
                arrTmrRawVoted[1] := rOilGalleryPress_ChB_bar;
            ELSE
                arrTmrRawVoted[1] := rOilGalleryPress_ChC_bar;
            END_IF;
        END_IF;
    ELSE
        (* Normal 2oo3 median voting across healthy triad *)
        arrTmrMode[1] := 3;
        arrTmrFaultLatched[1] := FALSE;
        IF ((rOilGalleryPress_ChA_bar >= rOilGalleryPress_ChB_bar) AND (rOilGalleryPress_ChA_bar <= rOilGalleryPress_ChC_bar)) OR ((rOilGalleryPress_ChA_bar <= rOilGalleryPress_ChB_bar) AND (rOilGalleryPress_ChA_bar >= rOilGalleryPress_ChC_bar)) THEN
            arrTmrRawVoted[1] := rOilGalleryPress_ChA_bar;
        ELSIF ((rOilGalleryPress_ChB_bar >= rOilGalleryPress_ChA_bar) AND (rOilGalleryPress_ChB_bar <= rOilGalleryPress_ChC_bar)) OR ((rOilGalleryPress_ChB_bar <= rOilGalleryPress_ChA_bar) AND (rOilGalleryPress_ChB_bar >= rOilGalleryPress_ChC_bar)) THEN
            arrTmrRawVoted[1] := rOilGalleryPress_ChB_bar;
        ELSE
            arrTmrRawVoted[1] := rOilGalleryPress_ChC_bar;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[1] = 3 THEN
    (* Degraded 2oo2 mode: ChA + ChB healthy *)
    arrTmrMode[1] := 2;
    arrTmrRawVoted[1] := 0.5 * (rOilGalleryPress_ChA_bar + rOilGalleryPress_ChB_bar);
    IF rTmp1 > rTmrMaxDelta_Oil_bar THEN
        arrTmrDiscrepTimer_ms[1] := arrTmrDiscrepTimer_ms[1] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[1] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[1] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[1] = 5 THEN
    (* Degraded 2oo2 mode: ChA + ChC healthy *)
    arrTmrMode[1] := 2;
    arrTmrRawVoted[1] := 0.5 * (rOilGalleryPress_ChA_bar + rOilGalleryPress_ChC_bar);
    IF rTmp3 > rTmrMaxDelta_Oil_bar THEN
        arrTmrDiscrepTimer_ms[1] := arrTmrDiscrepTimer_ms[1] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[1] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[1] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[1] = 6 THEN
    (* Degraded 2oo2 mode: ChB + ChC healthy *)
    arrTmrMode[1] := 2;
    arrTmrRawVoted[1] := 0.5 * (rOilGalleryPress_ChB_bar + rOilGalleryPress_ChC_bar);
    IF rTmp2 > rTmrMaxDelta_Oil_bar THEN
        arrTmrDiscrepTimer_ms[1] := arrTmrDiscrepTimer_ms[1] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[1] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[1] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[1] = 1 THEN
    (* Limp 1oo1 mode: only ChA healthy *)
    arrTmrMode[1] := 1;
    arrTmrRawVoted[1] := rOilGalleryPress_ChA_bar;
ELSIF arrTmrHealthMask[1] = 2 THEN
    (* Limp 1oo1 mode: only ChB healthy *)
    arrTmrMode[1] := 1;
    arrTmrRawVoted[1] := rOilGalleryPress_ChB_bar;
ELSIF arrTmrHealthMask[1] = 4 THEN
    (* Limp 1oo1 mode: only ChC healthy *)
    arrTmrMode[1] := 1;
    arrTmrRawVoted[1] := rOilGalleryPress_ChC_bar;
ELSE
    (* Total triad sensor failure 0oo3: hold safe fallback value *)
    arrTmrMode[1] := 0;
    arrTmrFaultLatched[1] := TRUE;
    arrTmrRawVoted[1] := 0.0;
END_IF;

(* Step 1.1.3: Bumpless Transfer Slew-Rate Limiting [bar/s] *)
rTmp1 := 8.0 * rDt_s;
IF (arrTmrRawVoted[1] - arrTmrPrevVoted[1]) > rTmp1 THEN
    rOilPressVoted_bar := arrTmrPrevVoted[1] + rTmp1;
ELSIF (arrTmrPrevVoted[1] - arrTmrRawVoted[1]) > rTmp1 THEN
    rOilPressVoted_bar := arrTmrPrevVoted[1] - rTmp1;
ELSE
    rOilPressVoted_bar := arrTmrRawVoted[1];
END_IF;
arrTmrPrevVoted[1] := rOilPressVoted_bar;

(* --- TMR Triad #2: In-Cylinder Piezo Compression Peak Pressure [bar] --- *)
(* Step 1.2.1: Physical Range Sanity & Hardware Wire-Break Qualification *)
IF bCylPress_ChA_Healthy AND (rCyl1PeakPress_ChA_bar >= 0.0) AND (rCyl1PeakPress_ChA_bar <= 45.0) THEN
    idxA := 1;
ELSE
    idxA := 0;
END_IF;
IF bCylPress_ChB_Healthy AND (rCyl1PeakPress_ChB_bar >= 0.0) AND (rCyl1PeakPress_ChB_bar <= 45.0) THEN
    idxB := 1;
ELSE
    idxB := 0;
END_IF;
IF bCylPress_ChC_Healthy AND (rCyl1PeakPress_ChC_bar >= 0.0) AND (rCyl1PeakPress_ChC_bar <= 45.0) THEN
    arrTmrHealthMask[2] := (idxA * 1) + (idxB * 2) + 4;
ELSE
    arrTmrHealthMask[2] := (idxA * 1) + (idxB * 2);
END_IF;

(* Step 1.2.2: Pairwise Discrepancy Magnitude Evaluation [bar] *)
rTmp1 := ABS(rCyl1PeakPress_ChA_bar - rCyl1PeakPress_ChB_bar); (* |ChA - ChB| [bar] *)
rTmp2 := ABS(rCyl1PeakPress_ChB_bar - rCyl1PeakPress_ChC_bar); (* |ChB - ChC| [bar] *)
rTmp3 := ABS(rCyl1PeakPress_ChA_bar - rCyl1PeakPress_ChC_bar); (* |ChA - ChC| [bar] *)

IF arrTmrHealthMask[2] = 7 THEN
    (* All 3 hardware channels valid: check pairwise discrepancy against rTmrMaxDelta_Cyl_bar *)
    IF (rTmp1 > rTmrMaxDelta_Cyl_bar) OR (rTmp2 > rTmrMaxDelta_Cyl_bar) OR (rTmp3 > rTmrMaxDelta_Cyl_bar) THEN
        arrTmrDiscrepTimer_ms[2] := arrTmrDiscrepTimer_ms[2] + rCycleTime_ms;
    ELSE
        IF arrTmrDiscrepTimer_ms[2] > rCycleTime_ms THEN
            arrTmrDiscrepTimer_ms[2] := arrTmrDiscrepTimer_ms[2] - rCycleTime_ms;
        ELSE
            arrTmrDiscrepTimer_ms[2] := 0.0;
        END_IF;
    END_IF;

    (* Isolate rogue channel if discrepancy persists beyond rTmrDiscrepLimit_ms [ms] *)
    IF arrTmrDiscrepTimer_ms[2] >= rTmrDiscrepLimit_ms THEN
        IF (rTmp1 <= rTmrMaxDelta_Cyl_bar) AND (rTmp2 > rTmrMaxDelta_Cyl_bar) AND (rTmp3 > rTmrMaxDelta_Cyl_bar) THEN
            (* ChA and ChB agree; ChC drifted -> degrade to 2oo2 (AB) *)
            arrTmrMode[2] := 2;
            arrTmrRawVoted[2] := 0.5 * (rCyl1PeakPress_ChA_bar + rCyl1PeakPress_ChB_bar);
        ELSIF (rTmp2 <= rTmrMaxDelta_Cyl_bar) AND (rTmp1 > rTmrMaxDelta_Cyl_bar) AND (rTmp3 > rTmrMaxDelta_Cyl_bar) THEN
            (* ChB and ChC agree; ChA drifted -> degrade to 2oo2 (BC) *)
            arrTmrMode[2] := 2;
            arrTmrRawVoted[2] := 0.5 * (rCyl1PeakPress_ChB_bar + rCyl1PeakPress_ChC_bar);
        ELSIF (rTmp3 <= rTmrMaxDelta_Cyl_bar) AND (rTmp1 > rTmrMaxDelta_Cyl_bar) AND (rTmp2 > rTmrMaxDelta_Cyl_bar) THEN
            (* ChA and ChC agree; ChB drifted -> degrade to 2oo2 (AC) *)
            arrTmrMode[2] := 2;
            arrTmrRawVoted[2] := 0.5 * (rCyl1PeakPress_ChA_bar + rCyl1PeakPress_ChC_bar);
        ELSE
            (* All 3 channels diverge simultaneously: median vote + fault latch *)
            arrTmrMode[2] := 0;
            arrTmrFaultLatched[2] := TRUE;
            IF ((rCyl1PeakPress_ChA_bar >= rCyl1PeakPress_ChB_bar) AND (rCyl1PeakPress_ChA_bar <= rCyl1PeakPress_ChC_bar)) OR ((rCyl1PeakPress_ChA_bar <= rCyl1PeakPress_ChB_bar) AND (rCyl1PeakPress_ChA_bar >= rCyl1PeakPress_ChC_bar)) THEN
                arrTmrRawVoted[2] := rCyl1PeakPress_ChA_bar;
            ELSIF ((rCyl1PeakPress_ChB_bar >= rCyl1PeakPress_ChA_bar) AND (rCyl1PeakPress_ChB_bar <= rCyl1PeakPress_ChC_bar)) OR ((rCyl1PeakPress_ChB_bar <= rCyl1PeakPress_ChA_bar) AND (rCyl1PeakPress_ChB_bar >= rCyl1PeakPress_ChC_bar)) THEN
                arrTmrRawVoted[2] := rCyl1PeakPress_ChB_bar;
            ELSE
                arrTmrRawVoted[2] := rCyl1PeakPress_ChC_bar;
            END_IF;
        END_IF;
    ELSE
        (* Normal 2oo3 median voting across healthy triad *)
        arrTmrMode[2] := 3;
        arrTmrFaultLatched[2] := FALSE;
        IF ((rCyl1PeakPress_ChA_bar >= rCyl1PeakPress_ChB_bar) AND (rCyl1PeakPress_ChA_bar <= rCyl1PeakPress_ChC_bar)) OR ((rCyl1PeakPress_ChA_bar <= rCyl1PeakPress_ChB_bar) AND (rCyl1PeakPress_ChA_bar >= rCyl1PeakPress_ChC_bar)) THEN
            arrTmrRawVoted[2] := rCyl1PeakPress_ChA_bar;
        ELSIF ((rCyl1PeakPress_ChB_bar >= rCyl1PeakPress_ChA_bar) AND (rCyl1PeakPress_ChB_bar <= rCyl1PeakPress_ChC_bar)) OR ((rCyl1PeakPress_ChB_bar <= rCyl1PeakPress_ChA_bar) AND (rCyl1PeakPress_ChB_bar >= rCyl1PeakPress_ChC_bar)) THEN
            arrTmrRawVoted[2] := rCyl1PeakPress_ChB_bar;
        ELSE
            arrTmrRawVoted[2] := rCyl1PeakPress_ChC_bar;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[2] = 3 THEN
    (* Degraded 2oo2 mode: ChA + ChB healthy *)
    arrTmrMode[2] := 2;
    arrTmrRawVoted[2] := 0.5 * (rCyl1PeakPress_ChA_bar + rCyl1PeakPress_ChB_bar);
    IF rTmp1 > rTmrMaxDelta_Cyl_bar THEN
        arrTmrDiscrepTimer_ms[2] := arrTmrDiscrepTimer_ms[2] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[2] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[2] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[2] = 5 THEN
    (* Degraded 2oo2 mode: ChA + ChC healthy *)
    arrTmrMode[2] := 2;
    arrTmrRawVoted[2] := 0.5 * (rCyl1PeakPress_ChA_bar + rCyl1PeakPress_ChC_bar);
    IF rTmp3 > rTmrMaxDelta_Cyl_bar THEN
        arrTmrDiscrepTimer_ms[2] := arrTmrDiscrepTimer_ms[2] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[2] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[2] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[2] = 6 THEN
    (* Degraded 2oo2 mode: ChB + ChC healthy *)
    arrTmrMode[2] := 2;
    arrTmrRawVoted[2] := 0.5 * (rCyl1PeakPress_ChB_bar + rCyl1PeakPress_ChC_bar);
    IF rTmp2 > rTmrMaxDelta_Cyl_bar THEN
        arrTmrDiscrepTimer_ms[2] := arrTmrDiscrepTimer_ms[2] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[2] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[2] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[2] = 1 THEN
    (* Limp 1oo1 mode: only ChA healthy *)
    arrTmrMode[2] := 1;
    arrTmrRawVoted[2] := rCyl1PeakPress_ChA_bar;
ELSIF arrTmrHealthMask[2] = 2 THEN
    (* Limp 1oo1 mode: only ChB healthy *)
    arrTmrMode[2] := 1;
    arrTmrRawVoted[2] := rCyl1PeakPress_ChB_bar;
ELSIF arrTmrHealthMask[2] = 4 THEN
    (* Limp 1oo1 mode: only ChC healthy *)
    arrTmrMode[2] := 1;
    arrTmrRawVoted[2] := rCyl1PeakPress_ChC_bar;
ELSE
    (* Total triad sensor failure 0oo3: hold safe fallback value *)
    arrTmrMode[2] := 0;
    arrTmrFaultLatched[2] := TRUE;
    arrTmrRawVoted[2] := 1.013;
END_IF;

(* Step 1.2.3: Bumpless Transfer Slew-Rate Limiting [bar/s] *)
rTmp1 := 35.0 * rDt_s;
IF (arrTmrRawVoted[2] - arrTmrPrevVoted[2]) > rTmp1 THEN
    rCylPeakPressVoted_bar := arrTmrPrevVoted[2] + rTmp1;
ELSIF (arrTmrPrevVoted[2] - arrTmrRawVoted[2]) > rTmp1 THEN
    rCylPeakPressVoted_bar := arrTmrPrevVoted[2] - rTmp1;
ELSE
    rCylPeakPressVoted_bar := arrTmrRawVoted[2];
END_IF;
arrTmrPrevVoted[2] := rCylPeakPressVoted_bar;

(* --- TMR Triad #3: Coolant Circuit Conditioning Supply Pressure [bar] --- *)
(* Step 1.3.1: Physical Range Sanity & Hardware Wire-Break Qualification *)
IF bCoolantPress_ChA_Healthy AND (rCoolantPress_ChA_bar >= -0.2) AND (rCoolantPress_ChA_bar <= 6.0) THEN
    idxA := 1;
ELSE
    idxA := 0;
END_IF;
IF bCoolantPress_ChB_Healthy AND (rCoolantPress_ChB_bar >= -0.2) AND (rCoolantPress_ChB_bar <= 6.0) THEN
    idxB := 1;
ELSE
    idxB := 0;
END_IF;
IF bCoolantPress_ChC_Healthy AND (rCoolantPress_ChC_bar >= -0.2) AND (rCoolantPress_ChC_bar <= 6.0) THEN
    arrTmrHealthMask[3] := (idxA * 1) + (idxB * 2) + 4;
ELSE
    arrTmrHealthMask[3] := (idxA * 1) + (idxB * 2);
END_IF;

(* Step 1.3.2: Pairwise Discrepancy Magnitude Evaluation [bar] *)
rTmp1 := ABS(rCoolantPress_ChA_bar - rCoolantPress_ChB_bar); (* |ChA - ChB| [bar] *)
rTmp2 := ABS(rCoolantPress_ChB_bar - rCoolantPress_ChC_bar); (* |ChB - ChC| [bar] *)
rTmp3 := ABS(rCoolantPress_ChA_bar - rCoolantPress_ChC_bar); (* |ChA - ChC| [bar] *)

IF arrTmrHealthMask[3] = 7 THEN
    (* All 3 hardware channels valid: check pairwise discrepancy against rTmrMaxDelta_Cool_bar *)
    IF (rTmp1 > rTmrMaxDelta_Cool_bar) OR (rTmp2 > rTmrMaxDelta_Cool_bar) OR (rTmp3 > rTmrMaxDelta_Cool_bar) THEN
        arrTmrDiscrepTimer_ms[3] := arrTmrDiscrepTimer_ms[3] + rCycleTime_ms;
    ELSE
        IF arrTmrDiscrepTimer_ms[3] > rCycleTime_ms THEN
            arrTmrDiscrepTimer_ms[3] := arrTmrDiscrepTimer_ms[3] - rCycleTime_ms;
        ELSE
            arrTmrDiscrepTimer_ms[3] := 0.0;
        END_IF;
    END_IF;

    (* Isolate rogue channel if discrepancy persists beyond rTmrDiscrepLimit_ms [ms] *)
    IF arrTmrDiscrepTimer_ms[3] >= rTmrDiscrepLimit_ms THEN
        IF (rTmp1 <= rTmrMaxDelta_Cool_bar) AND (rTmp2 > rTmrMaxDelta_Cool_bar) AND (rTmp3 > rTmrMaxDelta_Cool_bar) THEN
            (* ChA and ChB agree; ChC drifted -> degrade to 2oo2 (AB) *)
            arrTmrMode[3] := 2;
            arrTmrRawVoted[3] := 0.5 * (rCoolantPress_ChA_bar + rCoolantPress_ChB_bar);
        ELSIF (rTmp2 <= rTmrMaxDelta_Cool_bar) AND (rTmp1 > rTmrMaxDelta_Cool_bar) AND (rTmp3 > rTmrMaxDelta_Cool_bar) THEN
            (* ChB and ChC agree; ChA drifted -> degrade to 2oo2 (BC) *)
            arrTmrMode[3] := 2;
            arrTmrRawVoted[3] := 0.5 * (rCoolantPress_ChB_bar + rCoolantPress_ChC_bar);
        ELSIF (rTmp3 <= rTmrMaxDelta_Cool_bar) AND (rTmp1 > rTmrMaxDelta_Cool_bar) AND (rTmp2 > rTmrMaxDelta_Cool_bar) THEN
            (* ChA and ChC agree; ChB drifted -> degrade to 2oo2 (AC) *)
            arrTmrMode[3] := 2;
            arrTmrRawVoted[3] := 0.5 * (rCoolantPress_ChA_bar + rCoolantPress_ChC_bar);
        ELSE
            (* All 3 channels diverge simultaneously: median vote + fault latch *)
            arrTmrMode[3] := 0;
            arrTmrFaultLatched[3] := TRUE;
            IF ((rCoolantPress_ChA_bar >= rCoolantPress_ChB_bar) AND (rCoolantPress_ChA_bar <= rCoolantPress_ChC_bar)) OR ((rCoolantPress_ChA_bar <= rCoolantPress_ChB_bar) AND (rCoolantPress_ChA_bar >= rCoolantPress_ChC_bar)) THEN
                arrTmrRawVoted[3] := rCoolantPress_ChA_bar;
            ELSIF ((rCoolantPress_ChB_bar >= rCoolantPress_ChA_bar) AND (rCoolantPress_ChB_bar <= rCoolantPress_ChC_bar)) OR ((rCoolantPress_ChB_bar <= rCoolantPress_ChA_bar) AND (rCoolantPress_ChB_bar >= rCoolantPress_ChC_bar)) THEN
                arrTmrRawVoted[3] := rCoolantPress_ChB_bar;
            ELSE
                arrTmrRawVoted[3] := rCoolantPress_ChC_bar;
            END_IF;
        END_IF;
    ELSE
        (* Normal 2oo3 median voting across healthy triad *)
        arrTmrMode[3] := 3;
        arrTmrFaultLatched[3] := FALSE;
        IF ((rCoolantPress_ChA_bar >= rCoolantPress_ChB_bar) AND (rCoolantPress_ChA_bar <= rCoolantPress_ChC_bar)) OR ((rCoolantPress_ChA_bar <= rCoolantPress_ChB_bar) AND (rCoolantPress_ChA_bar >= rCoolantPress_ChC_bar)) THEN
            arrTmrRawVoted[3] := rCoolantPress_ChA_bar;
        ELSIF ((rCoolantPress_ChB_bar >= rCoolantPress_ChA_bar) AND (rCoolantPress_ChB_bar <= rCoolantPress_ChC_bar)) OR ((rCoolantPress_ChB_bar <= rCoolantPress_ChA_bar) AND (rCoolantPress_ChB_bar >= rCoolantPress_ChC_bar)) THEN
            arrTmrRawVoted[3] := rCoolantPress_ChB_bar;
        ELSE
            arrTmrRawVoted[3] := rCoolantPress_ChC_bar;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[3] = 3 THEN
    (* Degraded 2oo2 mode: ChA + ChB healthy *)
    arrTmrMode[3] := 2;
    arrTmrRawVoted[3] := 0.5 * (rCoolantPress_ChA_bar + rCoolantPress_ChB_bar);
    IF rTmp1 > rTmrMaxDelta_Cool_bar THEN
        arrTmrDiscrepTimer_ms[3] := arrTmrDiscrepTimer_ms[3] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[3] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[3] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[3] = 5 THEN
    (* Degraded 2oo2 mode: ChA + ChC healthy *)
    arrTmrMode[3] := 2;
    arrTmrRawVoted[3] := 0.5 * (rCoolantPress_ChA_bar + rCoolantPress_ChC_bar);
    IF rTmp3 > rTmrMaxDelta_Cool_bar THEN
        arrTmrDiscrepTimer_ms[3] := arrTmrDiscrepTimer_ms[3] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[3] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[3] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[3] = 6 THEN
    (* Degraded 2oo2 mode: ChB + ChC healthy *)
    arrTmrMode[3] := 2;
    arrTmrRawVoted[3] := 0.5 * (rCoolantPress_ChB_bar + rCoolantPress_ChC_bar);
    IF rTmp2 > rTmrMaxDelta_Cool_bar THEN
        arrTmrDiscrepTimer_ms[3] := arrTmrDiscrepTimer_ms[3] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[3] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[3] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[3] = 1 THEN
    (* Limp 1oo1 mode: only ChA healthy *)
    arrTmrMode[3] := 1;
    arrTmrRawVoted[3] := rCoolantPress_ChA_bar;
ELSIF arrTmrHealthMask[3] = 2 THEN
    (* Limp 1oo1 mode: only ChB healthy *)
    arrTmrMode[3] := 1;
    arrTmrRawVoted[3] := rCoolantPress_ChB_bar;
ELSIF arrTmrHealthMask[3] = 4 THEN
    (* Limp 1oo1 mode: only ChC healthy *)
    arrTmrMode[3] := 1;
    arrTmrRawVoted[3] := rCoolantPress_ChC_bar;
ELSE
    (* Total triad sensor failure 0oo3: hold safe fallback value *)
    arrTmrMode[3] := 0;
    arrTmrFaultLatched[3] := TRUE;
    arrTmrRawVoted[3] := 0.0;
END_IF;

(* Step 1.3.3: Bumpless Transfer Slew-Rate Limiting [bar/s] *)
rTmp1 := 5.0 * rDt_s;
IF (arrTmrRawVoted[3] - arrTmrPrevVoted[3]) > rTmp1 THEN
    rCoolantPressVoted_bar := arrTmrPrevVoted[3] + rTmp1;
ELSIF (arrTmrPrevVoted[3] - arrTmrRawVoted[3]) > rTmp1 THEN
    rCoolantPressVoted_bar := arrTmrPrevVoted[3] - rTmp1;
ELSE
    rCoolantPressVoted_bar := arrTmrRawVoted[3];
END_IF;
arrTmrPrevVoted[3] := rCoolantPressVoted_bar;

(* --- TMR Triad #4: Rotary Shaft Strain-Gauge Torque Cell [Nm] --- *)
(* Step 1.4.1: Physical Range Sanity & Hardware Wire-Break Qualification *)
IF bTorqueCell_ChA_Healthy AND (rTorqueCell_ChA_Nm >= -250.0) AND (rTorqueCell_ChA_Nm <= 600.0) THEN
    idxA := 1;
ELSE
    idxA := 0;
END_IF;
IF bTorqueCell_ChB_Healthy AND (rTorqueCell_ChB_Nm >= -250.0) AND (rTorqueCell_ChB_Nm <= 600.0) THEN
    idxB := 1;
ELSE
    idxB := 0;
END_IF;
IF bTorqueCell_ChC_Healthy AND (rTorqueCell_ChC_Nm >= -250.0) AND (rTorqueCell_ChC_Nm <= 600.0) THEN
    arrTmrHealthMask[4] := (idxA * 1) + (idxB * 2) + 4;
ELSE
    arrTmrHealthMask[4] := (idxA * 1) + (idxB * 2);
END_IF;

(* Step 1.4.2: Pairwise Discrepancy Magnitude Evaluation [Nm] *)
rTmp1 := ABS(rTorqueCell_ChA_Nm - rTorqueCell_ChB_Nm); (* |ChA - ChB| [Nm] *)
rTmp2 := ABS(rTorqueCell_ChB_Nm - rTorqueCell_ChC_Nm); (* |ChB - ChC| [Nm] *)
rTmp3 := ABS(rTorqueCell_ChA_Nm - rTorqueCell_ChC_Nm); (* |ChA - ChC| [Nm] *)

IF arrTmrHealthMask[4] = 7 THEN
    (* All 3 hardware channels valid: check pairwise discrepancy against rTmrMaxDelta_Trq_Nm *)
    IF (rTmp1 > rTmrMaxDelta_Trq_Nm) OR (rTmp2 > rTmrMaxDelta_Trq_Nm) OR (rTmp3 > rTmrMaxDelta_Trq_Nm) THEN
        arrTmrDiscrepTimer_ms[4] := arrTmrDiscrepTimer_ms[4] + rCycleTime_ms;
    ELSE
        IF arrTmrDiscrepTimer_ms[4] > rCycleTime_ms THEN
            arrTmrDiscrepTimer_ms[4] := arrTmrDiscrepTimer_ms[4] - rCycleTime_ms;
        ELSE
            arrTmrDiscrepTimer_ms[4] := 0.0;
        END_IF;
    END_IF;

    (* Isolate rogue channel if discrepancy persists beyond rTmrDiscrepLimit_ms [ms] *)
    IF arrTmrDiscrepTimer_ms[4] >= rTmrDiscrepLimit_ms THEN
        IF (rTmp1 <= rTmrMaxDelta_Trq_Nm) AND (rTmp2 > rTmrMaxDelta_Trq_Nm) AND (rTmp3 > rTmrMaxDelta_Trq_Nm) THEN
            (* ChA and ChB agree; ChC drifted -> degrade to 2oo2 (AB) *)
            arrTmrMode[4] := 2;
            arrTmrRawVoted[4] := 0.5 * (rTorqueCell_ChA_Nm + rTorqueCell_ChB_Nm);
        ELSIF (rTmp2 <= rTmrMaxDelta_Trq_Nm) AND (rTmp1 > rTmrMaxDelta_Trq_Nm) AND (rTmp3 > rTmrMaxDelta_Trq_Nm) THEN
            (* ChB and ChC agree; ChA drifted -> degrade to 2oo2 (BC) *)
            arrTmrMode[4] := 2;
            arrTmrRawVoted[4] := 0.5 * (rTorqueCell_ChB_Nm + rTorqueCell_ChC_Nm);
        ELSIF (rTmp3 <= rTmrMaxDelta_Trq_Nm) AND (rTmp1 > rTmrMaxDelta_Trq_Nm) AND (rTmp2 > rTmrMaxDelta_Trq_Nm) THEN
            (* ChA and ChC agree; ChB drifted -> degrade to 2oo2 (AC) *)
            arrTmrMode[4] := 2;
            arrTmrRawVoted[4] := 0.5 * (rTorqueCell_ChA_Nm + rTorqueCell_ChC_Nm);
        ELSE
            (* All 3 channels diverge simultaneously: median vote + fault latch *)
            arrTmrMode[4] := 0;
            arrTmrFaultLatched[4] := TRUE;
            IF ((rTorqueCell_ChA_Nm >= rTorqueCell_ChB_Nm) AND (rTorqueCell_ChA_Nm <= rTorqueCell_ChC_Nm)) OR ((rTorqueCell_ChA_Nm <= rTorqueCell_ChB_Nm) AND (rTorqueCell_ChA_Nm >= rTorqueCell_ChC_Nm)) THEN
                arrTmrRawVoted[4] := rTorqueCell_ChA_Nm;
            ELSIF ((rTorqueCell_ChB_Nm >= rTorqueCell_ChA_Nm) AND (rTorqueCell_ChB_Nm <= rTorqueCell_ChC_Nm)) OR ((rTorqueCell_ChB_Nm <= rTorqueCell_ChA_Nm) AND (rTorqueCell_ChB_Nm >= rTorqueCell_ChC_Nm)) THEN
                arrTmrRawVoted[4] := rTorqueCell_ChB_Nm;
            ELSE
                arrTmrRawVoted[4] := rTorqueCell_ChC_Nm;
            END_IF;
        END_IF;
    ELSE
        (* Normal 2oo3 median voting across healthy triad *)
        arrTmrMode[4] := 3;
        arrTmrFaultLatched[4] := FALSE;
        IF ((rTorqueCell_ChA_Nm >= rTorqueCell_ChB_Nm) AND (rTorqueCell_ChA_Nm <= rTorqueCell_ChC_Nm)) OR ((rTorqueCell_ChA_Nm <= rTorqueCell_ChB_Nm) AND (rTorqueCell_ChA_Nm >= rTorqueCell_ChC_Nm)) THEN
            arrTmrRawVoted[4] := rTorqueCell_ChA_Nm;
        ELSIF ((rTorqueCell_ChB_Nm >= rTorqueCell_ChA_Nm) AND (rTorqueCell_ChB_Nm <= rTorqueCell_ChC_Nm)) OR ((rTorqueCell_ChB_Nm <= rTorqueCell_ChA_Nm) AND (rTorqueCell_ChB_Nm >= rTorqueCell_ChC_Nm)) THEN
            arrTmrRawVoted[4] := rTorqueCell_ChB_Nm;
        ELSE
            arrTmrRawVoted[4] := rTorqueCell_ChC_Nm;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[4] = 3 THEN
    (* Degraded 2oo2 mode: ChA + ChB healthy *)
    arrTmrMode[4] := 2;
    arrTmrRawVoted[4] := 0.5 * (rTorqueCell_ChA_Nm + rTorqueCell_ChB_Nm);
    IF rTmp1 > rTmrMaxDelta_Trq_Nm THEN
        arrTmrDiscrepTimer_ms[4] := arrTmrDiscrepTimer_ms[4] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[4] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[4] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[4] = 5 THEN
    (* Degraded 2oo2 mode: ChA + ChC healthy *)
    arrTmrMode[4] := 2;
    arrTmrRawVoted[4] := 0.5 * (rTorqueCell_ChA_Nm + rTorqueCell_ChC_Nm);
    IF rTmp3 > rTmrMaxDelta_Trq_Nm THEN
        arrTmrDiscrepTimer_ms[4] := arrTmrDiscrepTimer_ms[4] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[4] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[4] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[4] = 6 THEN
    (* Degraded 2oo2 mode: ChB + ChC healthy *)
    arrTmrMode[4] := 2;
    arrTmrRawVoted[4] := 0.5 * (rTorqueCell_ChB_Nm + rTorqueCell_ChC_Nm);
    IF rTmp2 > rTmrMaxDelta_Trq_Nm THEN
        arrTmrDiscrepTimer_ms[4] := arrTmrDiscrepTimer_ms[4] + rCycleTime_ms;
        IF arrTmrDiscrepTimer_ms[4] >= rTmrDiscrepLimit_ms THEN
            arrTmrFaultLatched[4] := TRUE;
        END_IF;
    END_IF;
ELSIF arrTmrHealthMask[4] = 1 THEN
    (* Limp 1oo1 mode: only ChA healthy *)
    arrTmrMode[4] := 1;
    arrTmrRawVoted[4] := rTorqueCell_ChA_Nm;
ELSIF arrTmrHealthMask[4] = 2 THEN
    (* Limp 1oo1 mode: only ChB healthy *)
    arrTmrMode[4] := 1;
    arrTmrRawVoted[4] := rTorqueCell_ChB_Nm;
ELSIF arrTmrHealthMask[4] = 4 THEN
    (* Limp 1oo1 mode: only ChC healthy *)
    arrTmrMode[4] := 1;
    arrTmrRawVoted[4] := rTorqueCell_ChC_Nm;
ELSE
    (* Total triad sensor failure 0oo3: hold safe fallback value *)
    arrTmrMode[4] := 0;
    arrTmrFaultLatched[4] := TRUE;
    arrTmrRawVoted[4] := 0.0;
END_IF;

(* Step 1.4.3: Bumpless Transfer Slew-Rate Limiting [Nm/s] *)
rTmp1 := 180.0 * rDt_s;
IF (arrTmrRawVoted[4] - arrTmrPrevVoted[4]) > rTmp1 THEN
    rTorqueVoted_Nm := arrTmrPrevVoted[4] + rTmp1;
ELSIF (arrTmrPrevVoted[4] - arrTmrRawVoted[4]) > rTmp1 THEN
    rTorqueVoted_Nm := arrTmrPrevVoted[4] - rTmp1;
ELSE
    rTorqueVoted_Nm := arrTmrRawVoted[4];
END_IF;
arrTmrPrevVoted[4] := rTorqueVoted_Nm;

(* ============================================================================ *)
(* PHASE 2A: FIRST-PRINCIPLES 8x8 DISCRETE STATE-SPACE LUENBERGER OBSERVER      *)
(*   x_pred[k+1] = A*x[k] + B*u[k],  y_hat[k] = C*x_pred[k+1] + D*u[k]        *)
(*   x[k+1]      = x_pred[k+1] + L*(y_meas[k] - y_hat[k])                     *)
(* ============================================================================ *)
vecU[1] := rCmdDynoTorqueLimit_Nm;
vecU[2] := rCmdOilPumpVFD_pct;
vecU[3] := rCmdCoolantValve_pct;
vecU[4] := rCmdFuelRailPrV_pct;

vecY_Meas[1] := rDynoSpeedFeedback_RPM;
vecY_Meas[2] := rOilPressVoted_bar;
vecY_Meas[3] := rTorqueVoted_Nm;
vecY_Meas[4] := rCylPeakPressVoted_bar;

(* State Prediction x1: Crank Angular Speed Deviation [rad/s] *)
vecX_Pred[1] :=
    (matA[1, 1] * vecX[1]) +
    (matA[1, 2] * vecX[2]) +
    (matA[1, 3] * vecX[3]) +
    (matA[1, 4] * vecX[4]) +
    (matA[1, 5] * vecX[5]) +
    (matA[1, 6] * vecX[6]) +
    (matA[1, 7] * vecX[7]) +
    (matA[1, 8] * vecX[8]) +
    (matB[1, 1] * vecU[1]) +
    (matB[1, 2] * vecU[2]) +
    (matB[1, 3] * vecU[3]) +
    (matB[1, 4] * vecU[4]);

(* State Prediction x2: Dyno-Flywheel Spline Twist [rad] *)
vecX_Pred[2] :=
    (matA[2, 1] * vecX[1]) +
    (matA[2, 2] * vecX[2]) +
    (matA[2, 3] * vecX[3]) +
    (matA[2, 4] * vecX[4]) +
    (matA[2, 5] * vecX[5]) +
    (matA[2, 6] * vecX[6]) +
    (matA[2, 7] * vecX[7]) +
    (matA[2, 8] * vecX[8]) +
    (matB[2, 1] * vecU[1]) +
    (matB[2, 2] * vecU[2]) +
    (matB[2, 3] * vecU[3]) +
    (matB[2, 4] * vecU[4]);

(* State Prediction x3: Lube Oil Main Gallery Pressure [bar] *)
vecX_Pred[3] :=
    (matA[3, 1] * vecX[1]) +
    (matA[3, 2] * vecX[2]) +
    (matA[3, 3] * vecX[3]) +
    (matA[3, 4] * vecX[4]) +
    (matA[3, 5] * vecX[5]) +
    (matA[3, 6] * vecX[6]) +
    (matA[3, 7] * vecX[7]) +
    (matA[3, 8] * vecX[8]) +
    (matB[3, 1] * vecU[1]) +
    (matB[3, 2] * vecU[2]) +
    (matB[3, 3] * vecU[3]) +
    (matB[3, 4] * vecU[4]);

(* State Prediction x4: Mean In-Cylinder Compression Pressure [bar] *)
vecX_Pred[4] :=
    (matA[4, 1] * vecX[1]) +
    (matA[4, 2] * vecX[2]) +
    (matA[4, 3] * vecX[3]) +
    (matA[4, 4] * vecX[4]) +
    (matA[4, 5] * vecX[5]) +
    (matA[4, 6] * vecX[6]) +
    (matA[4, 7] * vecX[7]) +
    (matA[4, 8] * vecX[8]) +
    (matB[4, 1] * vecU[1]) +
    (matB[4, 2] * vecU[2]) +
    (matB[4, 3] * vecU[3]) +
    (matB[4, 4] * vecU[4]);

(* State Prediction x5: Coolant Bulk Jacket Temperature [deg C] *)
vecX_Pred[5] :=
    (matA[5, 1] * vecX[1]) +
    (matA[5, 2] * vecX[2]) +
    (matA[5, 3] * vecX[3]) +
    (matA[5, 4] * vecX[4]) +
    (matA[5, 5] * vecX[5]) +
    (matA[5, 6] * vecX[6]) +
    (matA[5, 7] * vecX[7]) +
    (matA[5, 8] * vecX[8]) +
    (matB[5, 1] * vecU[1]) +
    (matB[5, 2] * vecU[2]) +
    (matB[5, 3] * vecU[3]) +
    (matB[5, 4] * vecU[4]);

(* State Prediction x6: Engine Motoring Friction Torque [Nm] *)
vecX_Pred[6] :=
    (matA[6, 1] * vecX[1]) +
    (matA[6, 2] * vecX[2]) +
    (matA[6, 3] * vecX[3]) +
    (matA[6, 4] * vecX[4]) +
    (matA[6, 5] * vecX[5]) +
    (matA[6, 6] * vecX[6]) +
    (matA[6, 7] * vecX[7]) +
    (matA[6, 8] * vecX[8]) +
    (matB[6, 1] * vecU[1]) +
    (matB[6, 2] * vecU[2]) +
    (matB[6, 3] * vecU[3]) +
    (matB[6, 4] * vecU[4]);

(* State Prediction x7: Cylinder Head High-Freq Vibration [m/s2] *)
vecX_Pred[7] :=
    (matA[7, 1] * vecX[1]) +
    (matA[7, 2] * vecX[2]) +
    (matA[7, 3] * vecX[3]) +
    (matA[7, 4] * vecX[4]) +
    (matA[7, 5] * vecX[5]) +
    (matA[7, 6] * vecX[6]) +
    (matA[7, 7] * vecX[7]) +
    (matA[7, 8] * vecX[8]) +
    (matB[7, 1] * vecU[1]) +
    (matB[7, 2] * vecU[2]) +
    (matB[7, 3] * vecU[3]) +
    (matB[7, 4] * vecU[4]);

(* State Prediction x8: Crankcase Acoustic Field Energy [Pa] *)
vecX_Pred[8] :=
    (matA[8, 1] * vecX[1]) +
    (matA[8, 2] * vecX[2]) +
    (matA[8, 3] * vecX[3]) +
    (matA[8, 4] * vecX[4]) +
    (matA[8, 5] * vecX[5]) +
    (matA[8, 6] * vecX[6]) +
    (matA[8, 7] * vecX[7]) +
    (matA[8, 8] * vecX[8]) +
    (matB[8, 1] * vecU[1]) +
    (matB[8, 2] * vecU[2]) +
    (matB[8, 3] * vecU[3]) +
    (matB[8, 4] * vecU[4]);

(* Output Measurement Prediction y1_hat: Predicted Crankshaft Speed [rpm] *)
vecY_Hat[1] :=
    (matC[1, 1] * vecX_Pred[1]) +
    (matC[1, 2] * vecX_Pred[2]) +
    (matC[1, 3] * vecX_Pred[3]) +
    (matC[1, 4] * vecX_Pred[4]) +
    (matC[1, 5] * vecX_Pred[5]) +
    (matC[1, 6] * vecX_Pred[6]) +
    (matC[1, 7] * vecX_Pred[7]) +
    (matC[1, 8] * vecX_Pred[8]) +
    (matD[1, 1] * vecU[1]) +
    (matD[1, 2] * vecU[2]) +
    (matD[1, 3] * vecU[3]) +
    (matD[1, 4] * vecU[4]);
vecInnov[1] := vecY_Meas[1] - vecY_Hat[1];

(* Output Measurement Prediction y2_hat: Predicted Lube Oil Pressure [bar] *)
vecY_Hat[2] :=
    (matC[2, 1] * vecX_Pred[1]) +
    (matC[2, 2] * vecX_Pred[2]) +
    (matC[2, 3] * vecX_Pred[3]) +
    (matC[2, 4] * vecX_Pred[4]) +
    (matC[2, 5] * vecX_Pred[5]) +
    (matC[2, 6] * vecX_Pred[6]) +
    (matC[2, 7] * vecX_Pred[7]) +
    (matC[2, 8] * vecX_Pred[8]) +
    (matD[2, 1] * vecU[1]) +
    (matD[2, 2] * vecU[2]) +
    (matD[2, 3] * vecU[3]) +
    (matD[2, 4] * vecU[4]);
vecInnov[2] := vecY_Meas[2] - vecY_Hat[2];

(* Output Measurement Prediction y3_hat: Predicted Coupling Torque [Nm] *)
vecY_Hat[3] :=
    (matC[3, 1] * vecX_Pred[1]) +
    (matC[3, 2] * vecX_Pred[2]) +
    (matC[3, 3] * vecX_Pred[3]) +
    (matC[3, 4] * vecX_Pred[4]) +
    (matC[3, 5] * vecX_Pred[5]) +
    (matC[3, 6] * vecX_Pred[6]) +
    (matC[3, 7] * vecX_Pred[7]) +
    (matC[3, 8] * vecX_Pred[8]) +
    (matD[3, 1] * vecU[1]) +
    (matD[3, 2] * vecU[2]) +
    (matD[3, 3] * vecU[3]) +
    (matD[3, 4] * vecU[4]);
vecInnov[3] := vecY_Meas[3] - vecY_Hat[3];

(* Output Measurement Prediction y4_hat: Predicted Peak Compression [bar] *)
vecY_Hat[4] :=
    (matC[4, 1] * vecX_Pred[1]) +
    (matC[4, 2] * vecX_Pred[2]) +
    (matC[4, 3] * vecX_Pred[3]) +
    (matC[4, 4] * vecX_Pred[4]) +
    (matC[4, 5] * vecX_Pred[5]) +
    (matC[4, 6] * vecX_Pred[6]) +
    (matC[4, 7] * vecX_Pred[7]) +
    (matC[4, 8] * vecX_Pred[8]) +
    (matD[4, 1] * vecU[1]) +
    (matD[4, 2] * vecU[2]) +
    (matD[4, 3] * vecU[3]) +
    (matD[4, 4] * vecU[4]);
vecInnov[4] := vecY_Meas[4] - vecY_Hat[4];

(* Posterior Luenberger State Update x1: Crank Angular Speed Deviation [rad/s] *)
vecX_Next[1] := vecX_Pred[1] +
    (matL[1, 1] * vecInnov[1]) +
    (matL[1, 2] * vecInnov[2]) +
    (matL[1, 3] * vecInnov[3]) +
    (matL[1, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x2: Dyno-Flywheel Spline Twist [rad] *)
vecX_Next[2] := vecX_Pred[2] +
    (matL[2, 1] * vecInnov[1]) +
    (matL[2, 2] * vecInnov[2]) +
    (matL[2, 3] * vecInnov[3]) +
    (matL[2, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x3: Lube Oil Main Gallery Pressure [bar] *)
vecX_Next[3] := vecX_Pred[3] +
    (matL[3, 1] * vecInnov[1]) +
    (matL[3, 2] * vecInnov[2]) +
    (matL[3, 3] * vecInnov[3]) +
    (matL[3, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x4: Mean In-Cylinder Compression Pressure [bar] *)
vecX_Next[4] := vecX_Pred[4] +
    (matL[4, 1] * vecInnov[1]) +
    (matL[4, 2] * vecInnov[2]) +
    (matL[4, 3] * vecInnov[3]) +
    (matL[4, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x5: Coolant Bulk Jacket Temperature [deg C] *)
vecX_Next[5] := vecX_Pred[5] +
    (matL[5, 1] * vecInnov[1]) +
    (matL[5, 2] * vecInnov[2]) +
    (matL[5, 3] * vecInnov[3]) +
    (matL[5, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x6: Engine Motoring Friction Torque [Nm] *)
vecX_Next[6] := vecX_Pred[6] +
    (matL[6, 1] * vecInnov[1]) +
    (matL[6, 2] * vecInnov[2]) +
    (matL[6, 3] * vecInnov[3]) +
    (matL[6, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x7: Cylinder Head High-Freq Vibration [m/s2] *)
vecX_Next[7] := vecX_Pred[7] +
    (matL[7, 1] * vecInnov[1]) +
    (matL[7, 2] * vecInnov[2]) +
    (matL[7, 3] * vecInnov[3]) +
    (matL[7, 4] * vecInnov[4]);

(* Posterior Luenberger State Update x8: Crankcase Acoustic Field Energy [Pa] *)
vecX_Next[8] := vecX_Pred[8] +
    (matL[8, 1] * vecInnov[1]) +
    (matL[8, 2] * vecInnov[2]) +
    (matL[8, 3] * vecInnov[3]) +
    (matL[8, 4] * vecInnov[4]);

(* Physical State Domain Clamping & Observer Residual Norm *)
IF vecX_Next[1] < -50.0 THEN
    vecX[1] := -50.0; (* Clamp state 1 min [rad/s] *)
ELSIF vecX_Next[1] > 450.0 THEN
    vecX[1] := 450.0; (* Clamp state 1 max [rad/s] *)
ELSE
    vecX[1] := vecX_Next[1];
END_IF;
IF vecX_Next[2] < -0.5 THEN
    vecX[2] := -0.5; (* Clamp state 2 min [rad] *)
ELSIF vecX_Next[2] > 0.5 THEN
    vecX[2] := 0.5; (* Clamp state 2 max [rad] *)
ELSE
    vecX[2] := vecX_Next[2];
END_IF;
IF vecX_Next[3] < 0.0 THEN
    vecX[3] := 0.0; (* Clamp state 3 min [bar] *)
ELSIF vecX_Next[3] > 12.0 THEN
    vecX[3] := 12.0; (* Clamp state 3 max [bar] *)
ELSE
    vecX[3] := vecX_Next[3];
END_IF;
IF vecX_Next[4] < 0.5 THEN
    vecX[4] := 0.5; (* Clamp state 4 min [bar] *)
ELSIF vecX_Next[4] > 45.0 THEN
    vecX[4] := 45.0; (* Clamp state 4 max [bar] *)
ELSE
    vecX[4] := vecX_Next[4];
END_IF;
IF vecX_Next[5] < 5.0 THEN
    vecX[5] := 5.0; (* Clamp state 5 min [deg C] *)
ELSIF vecX_Next[5] > 120.0 THEN
    vecX[5] := 120.0; (* Clamp state 5 max [deg C] *)
ELSE
    vecX[5] := vecX_Next[5];
END_IF;
IF vecX_Next[6] < -50.0 THEN
    vecX[6] := -50.0; (* Clamp state 6 min [Nm] *)
ELSIF vecX_Next[6] > 250.0 THEN
    vecX[6] := 250.0; (* Clamp state 6 max [Nm] *)
ELSE
    vecX[6] := vecX_Next[6];
END_IF;
IF vecX_Next[7] < 0.0 THEN
    vecX[7] := 0.0; (* Clamp state 7 min [m/s2] *)
ELSIF vecX_Next[7] > 150.0 THEN
    vecX[7] := 150.0; (* Clamp state 7 max [m/s2] *)
ELSE
    vecX[7] := vecX_Next[7];
END_IF;
IF vecX_Next[8] < 0.0 THEN
    vecX[8] := 0.0; (* Clamp state 8 min [Pa] *)
ELSIF vecX_Next[8] > 200.0 THEN
    vecX[8] := 200.0; (* Clamp state 8 max [Pa] *)
ELSE
    vecX[8] := vecX_Next[8];
END_IF;

rTmpSqrtIn := (vecInnov[1] * vecInnov[1] * 0.0001) + (vecInnov[2] * vecInnov[2]) + (vecInnov[3] * vecInnov[3] * 0.01) + (vecInnov[4] * vecInnov[4]);
IF rTmpSqrtIn > 0.000001 THEN
    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));
    FOR idxA := 1 TO 6 DO
        IF rTmpSqrtOut > 0.0001 THEN
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_IF;
    END_FOR;
    rObserverResidualNorm := rTmpSqrtOut;
ELSE
    rObserverResidualNorm := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 2B: CRANK-ANGLE SYNCHRONOUS 16-ORDER FFT TRACKING & CYLINDER WINDOWING *)
(*   0.1 [deg] Angular Resolution across 0..720 [deg] 4-Stroke Thermodynamic    *)
(*   Cycle -> Orders: 0.5x..24.0x (Valve Lash, Timing Chain, Rod Bearing)       *)
(* ============================================================================ *)
(* Normalize instantaneous crank angle to [0.0 .. 720.0) [deg] and [rad] *)
rTmp1 := rCrankAngle_deg;
IF rTmp1 < 0.0 THEN
    rTmp1 := 0.0;
ELSIF rTmp1 >= 720.0 THEN
    rTmp1 := rTmp1 - 720.0;
END_IF;
rCrankPhaseRad := rTmp1 * 0.0174532925; (* deg to rad *)

(* Per-Cylinder Crank-Angle Compression Peak & Exhaust Trough Tracking (1-3-4-2) *)
IF (rTmp1 >= 0.0) AND (rTmp1 < 180.0) THEN
    (* Cylinder 1 Compression/Power Window [0..180 deg] *)
    IF rCyl1InstPress_bar > arrCylPeakRecorded[1] THEN
        arrCylPeakRecorded[1] := rCyl1InstPress_bar;
    END_IF;
    IF rCyl4InstPress_bar < arrCylMinExhaust[4] THEN
        arrCylMinExhaust[4] := rCyl4InstPress_bar;
    END_IF;
ELSIF (rTmp1 >= 180.0) AND (rTmp1 < 360.0) THEN
    (* Cylinder 3 Compression/Power Window [180..360 deg] *)
    IF rCyl3InstPress_bar > arrCylPeakRecorded[3] THEN
        arrCylPeakRecorded[3] := rCyl3InstPress_bar;
    END_IF;
    IF rCyl2InstPress_bar < arrCylMinExhaust[2] THEN
        arrCylMinExhaust[2] := rCyl2InstPress_bar;
    END_IF;
ELSIF (rTmp1 >= 360.0) AND (rTmp1 < 540.0) THEN
    (* Cylinder 4 Compression/Power Window [360..540 deg] *)
    IF rCyl4InstPress_bar > arrCylPeakRecorded[4] THEN
        arrCylPeakRecorded[4] := rCyl4InstPress_bar;
    END_IF;
    IF rCyl1InstPress_bar < arrCylMinExhaust[1] THEN
        arrCylMinExhaust[1] := rCyl1InstPress_bar;
    END_IF;
ELSE
    (* Cylinder 2 Compression/Power Window [540..720 deg] *)
    IF rCyl2InstPress_bar > arrCylPeakRecorded[2] THEN
        arrCylPeakRecorded[2] := rCyl2InstPress_bar;
    END_IF;
    IF rCyl3InstPress_bar < arrCylMinExhaust[3] THEN
        arrCylMinExhaust[3] := rCyl3InstPress_bar;
    END_IF;
END_IF;

(* Compute Max-to-Min Cylinder Compression Imbalance [bar] *)
rTmp1 := arrCylPeakRecorded[1];
rTmp2 := arrCylPeakRecorded[1];
FOR idxA := 2 TO 4 DO
    IF arrCylPeakRecorded[idxA] > rTmp1 THEN
        rTmp1 := arrCylPeakRecorded[idxA];
    END_IF;
    IF arrCylPeakRecorded[idxA] < rTmp2 THEN
        rTmp2 := arrCylPeakRecorded[idxA];
    END_IF;
END_FOR;
rCylImbalanceDelta_bar := rTmp1 - rTmp2;

(* Compute Tri-Axial Vector Norm for Cylinder Head & Crankcase Block [m/s2] *)
(* Head Tri-Axial Norm *)
rTmpSqrtIn := (rAccelHeadX_m_s2 * rAccelHeadX_m_s2) + (rAccelHeadY_m_s2 * rAccelHeadY_m_s2) + (rAccelHeadZ_m_s2 * rAccelHeadZ_m_s2);
IF rTmpSqrtIn > 0.00001 THEN
    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));
    FOR idxA := 1 TO 5 DO
        IF rTmpSqrtOut > 0.0001 THEN
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_IF;
    END_FOR;
    rTmp1 := rTmpSqrtOut; (* Head vibration magnitude [m/s2] *)
ELSE
    rTmp1 := 0.0;
END_IF;

(* Block Tri-Axial Norm *)
rTmpSqrtIn := (rAccelBlockX_m_s2 * rAccelBlockX_m_s2) + (rAccelBlockY_m_s2 * rAccelBlockY_m_s2) + (rAccelBlockZ_m_s2 * rAccelBlockZ_m_s2);
IF rTmpSqrtIn > 0.00001 THEN
    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));
    FOR idxA := 1 TO 5 DO
        IF rTmpSqrtOut > 0.0001 THEN
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_IF;
    END_FOR;
    rTmp2 := rTmpSqrtOut; (* Block vibration magnitude [m/s2] *)
ELSE
    rTmp2 := 0.0;
END_IF;

(* --- Unrolled 16-Order Synchronous DFT Kernel across 4 Sensor Channels --- *)
(* Uses explicit modular phase reduction [-pi, pi] and 7th-order minimax trig *)
IF (rDynoSpeedFeedback_RPM >= 120.0) AND bCrankEncoderValid THEN
    (* Order #01 (0.5x Crank): Camshaft Half-Order / Single-Cylinder Compression Drop *)
    rTmpAngle := rCrankPhaseRad * 0.50;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 0.5x I/Q DFT Update *)
    arrOrderHeadReal[1] := (rFftDecayAlpha * arrOrderHeadReal[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[1] := (rFftDecayAlpha * arrOrderHeadImag[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[1] * arrOrderHeadReal[1]) + (arrOrderHeadImag[1] * arrOrderHeadImag[1]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[1] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[1] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 0.5x I/Q DFT Update *)
    arrOrderBlockReal[1] := (rFftDecayAlpha * arrOrderBlockReal[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[1] := (rFftDecayAlpha * arrOrderBlockImag[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[1] * arrOrderBlockReal[1]) + (arrOrderBlockImag[1] * arrOrderBlockImag[1]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[1] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[1] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 0.5x I/Q DFT Update *)
    arrOrderFrontReal[1] := (rFftDecayAlpha * arrOrderFrontReal[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[1] := (rFftDecayAlpha * arrOrderFrontImag[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[1] * arrOrderFrontReal[1]) + (arrOrderFrontImag[1] * arrOrderFrontImag[1]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[1] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[1] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 0.5x I/Q DFT Update *)
    arrOrderMicReal[1] := (rFftDecayAlpha * arrOrderMicReal[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[1] := (rFftDecayAlpha * arrOrderMicImag[1]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[1] * arrOrderMicReal[1]) + (arrOrderMicImag[1] * arrOrderMicImag[1]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[1] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[1] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[1];
    IF arrOrderBlockMag[1] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[1];
    END_IF;
    IF arrOrderFrontMag[1] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[1];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[1] THEN
        arrOrderPeakHold[1] := rTmp3;
    END_IF;

    (* Order #02 (1.0x Crank): Crankshaft 1.0x Primary Mass Unbalance & Eccentricity *)
    rTmpAngle := rCrankPhaseRad * 1.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 1.0x I/Q DFT Update *)
    arrOrderHeadReal[2] := (rFftDecayAlpha * arrOrderHeadReal[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[2] := (rFftDecayAlpha * arrOrderHeadImag[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[2] * arrOrderHeadReal[2]) + (arrOrderHeadImag[2] * arrOrderHeadImag[2]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[2] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[2] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 1.0x I/Q DFT Update *)
    arrOrderBlockReal[2] := (rFftDecayAlpha * arrOrderBlockReal[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[2] := (rFftDecayAlpha * arrOrderBlockImag[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[2] * arrOrderBlockReal[2]) + (arrOrderBlockImag[2] * arrOrderBlockImag[2]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[2] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[2] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 1.0x I/Q DFT Update *)
    arrOrderFrontReal[2] := (rFftDecayAlpha * arrOrderFrontReal[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[2] := (rFftDecayAlpha * arrOrderFrontImag[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[2] * arrOrderFrontReal[2]) + (arrOrderFrontImag[2] * arrOrderFrontImag[2]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[2] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[2] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 1.0x I/Q DFT Update *)
    arrOrderMicReal[2] := (rFftDecayAlpha * arrOrderMicReal[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[2] := (rFftDecayAlpha * arrOrderMicImag[2]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[2] * arrOrderMicReal[2]) + (arrOrderMicImag[2] * arrOrderMicImag[2]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[2] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[2] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[2];
    IF arrOrderBlockMag[2] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[2];
    END_IF;
    IF arrOrderFrontMag[2] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[2];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[2] THEN
        arrOrderPeakHold[2] := rTmp3;
    END_IF;

    (* Order #03 (1.5x Crank): Valvetrain Subharmonic & Oil Pump Drive Pulsation *)
    rTmpAngle := rCrankPhaseRad * 1.50;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 1.5x I/Q DFT Update *)
    arrOrderHeadReal[3] := (rFftDecayAlpha * arrOrderHeadReal[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[3] := (rFftDecayAlpha * arrOrderHeadImag[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[3] * arrOrderHeadReal[3]) + (arrOrderHeadImag[3] * arrOrderHeadImag[3]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[3] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[3] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 1.5x I/Q DFT Update *)
    arrOrderBlockReal[3] := (rFftDecayAlpha * arrOrderBlockReal[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[3] := (rFftDecayAlpha * arrOrderBlockImag[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[3] * arrOrderBlockReal[3]) + (arrOrderBlockImag[3] * arrOrderBlockImag[3]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[3] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[3] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 1.5x I/Q DFT Update *)
    arrOrderFrontReal[3] := (rFftDecayAlpha * arrOrderFrontReal[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[3] := (rFftDecayAlpha * arrOrderFrontImag[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[3] * arrOrderFrontReal[3]) + (arrOrderFrontImag[3] * arrOrderFrontImag[3]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[3] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[3] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 1.5x I/Q DFT Update *)
    arrOrderMicReal[3] := (rFftDecayAlpha * arrOrderMicReal[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[3] := (rFftDecayAlpha * arrOrderMicImag[3]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[3] * arrOrderMicReal[3]) + (arrOrderMicImag[3] * arrOrderMicImag[3]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[3] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[3] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[3];
    IF arrOrderBlockMag[3] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[3];
    END_IF;
    IF arrOrderFrontMag[3] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[3];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[3] THEN
        arrOrderPeakHold[3] := rTmp3;
    END_IF;

    (* Order #04 (2.0x Crank): 4-Cylinder Primary Firing / Compression Torque Pulsation *)
    rTmpAngle := rCrankPhaseRad * 2.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 2.0x I/Q DFT Update *)
    arrOrderHeadReal[4] := (rFftDecayAlpha * arrOrderHeadReal[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[4] := (rFftDecayAlpha * arrOrderHeadImag[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[4] * arrOrderHeadReal[4]) + (arrOrderHeadImag[4] * arrOrderHeadImag[4]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[4] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[4] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 2.0x I/Q DFT Update *)
    arrOrderBlockReal[4] := (rFftDecayAlpha * arrOrderBlockReal[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[4] := (rFftDecayAlpha * arrOrderBlockImag[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[4] * arrOrderBlockReal[4]) + (arrOrderBlockImag[4] * arrOrderBlockImag[4]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[4] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[4] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 2.0x I/Q DFT Update *)
    arrOrderFrontReal[4] := (rFftDecayAlpha * arrOrderFrontReal[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[4] := (rFftDecayAlpha * arrOrderFrontImag[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[4] * arrOrderFrontReal[4]) + (arrOrderFrontImag[4] * arrOrderFrontImag[4]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[4] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[4] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 2.0x I/Q DFT Update *)
    arrOrderMicReal[4] := (rFftDecayAlpha * arrOrderMicReal[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[4] := (rFftDecayAlpha * arrOrderMicImag[4]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[4] * arrOrderMicReal[4]) + (arrOrderMicImag[4] * arrOrderMicImag[4]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[4] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[4] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[4];
    IF arrOrderBlockMag[4] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[4];
    END_IF;
    IF arrOrderFrontMag[4] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[4];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[4] THEN
        arrOrderPeakHold[4] := rTmp3;
    END_IF;

    (* Order #05 (2.5x Crank): Connecting Rod / Main Bearing Clearance Impact Signature *)
    rTmpAngle := rCrankPhaseRad * 2.50;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 2.5x I/Q DFT Update *)
    arrOrderHeadReal[5] := (rFftDecayAlpha * arrOrderHeadReal[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[5] := (rFftDecayAlpha * arrOrderHeadImag[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[5] * arrOrderHeadReal[5]) + (arrOrderHeadImag[5] * arrOrderHeadImag[5]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[5] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[5] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 2.5x I/Q DFT Update *)
    arrOrderBlockReal[5] := (rFftDecayAlpha * arrOrderBlockReal[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[5] := (rFftDecayAlpha * arrOrderBlockImag[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[5] * arrOrderBlockReal[5]) + (arrOrderBlockImag[5] * arrOrderBlockImag[5]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[5] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[5] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 2.5x I/Q DFT Update *)
    arrOrderFrontReal[5] := (rFftDecayAlpha * arrOrderFrontReal[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[5] := (rFftDecayAlpha * arrOrderFrontImag[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[5] * arrOrderFrontReal[5]) + (arrOrderFrontImag[5] * arrOrderFrontImag[5]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[5] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[5] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 2.5x I/Q DFT Update *)
    arrOrderMicReal[5] := (rFftDecayAlpha * arrOrderMicReal[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[5] := (rFftDecayAlpha * arrOrderMicImag[5]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[5] * arrOrderMicReal[5]) + (arrOrderMicImag[5] * arrOrderMicImag[5]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[5] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[5] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[5];
    IF arrOrderBlockMag[5] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[5];
    END_IF;
    IF arrOrderFrontMag[5] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[5];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[5] THEN
        arrOrderPeakHold[5] := rTmp3;
    END_IF;

    (* Order #06 (3.0x Crank): FEAD Accessory Belt & Alternator Pulley Torsional Harmonic *)
    rTmpAngle := rCrankPhaseRad * 3.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 3.0x I/Q DFT Update *)
    arrOrderHeadReal[6] := (rFftDecayAlpha * arrOrderHeadReal[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[6] := (rFftDecayAlpha * arrOrderHeadImag[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[6] * arrOrderHeadReal[6]) + (arrOrderHeadImag[6] * arrOrderHeadImag[6]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[6] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[6] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 3.0x I/Q DFT Update *)
    arrOrderBlockReal[6] := (rFftDecayAlpha * arrOrderBlockReal[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[6] := (rFftDecayAlpha * arrOrderBlockImag[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[6] * arrOrderBlockReal[6]) + (arrOrderBlockImag[6] * arrOrderBlockImag[6]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[6] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[6] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 3.0x I/Q DFT Update *)
    arrOrderFrontReal[6] := (rFftDecayAlpha * arrOrderFrontReal[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[6] := (rFftDecayAlpha * arrOrderFrontImag[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[6] * arrOrderFrontReal[6]) + (arrOrderFrontImag[6] * arrOrderFrontImag[6]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[6] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[6] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 3.0x I/Q DFT Update *)
    arrOrderMicReal[6] := (rFftDecayAlpha * arrOrderMicReal[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[6] := (rFftDecayAlpha * arrOrderMicImag[6]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[6] * arrOrderMicReal[6]) + (arrOrderMicImag[6] * arrOrderMicImag[6]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[6] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[6] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[6];
    IF arrOrderBlockMag[6] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[6];
    END_IF;
    IF arrOrderFrontMag[6] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[6];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[6] THEN
        arrOrderPeakHold[6] := rTmp3;
    END_IF;

    (* Order #07 (3.5x Crank): Timing Chain Slack & Tensioner Whip Sub-Order *)
    rTmpAngle := rCrankPhaseRad * 3.50;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 3.5x I/Q DFT Update *)
    arrOrderHeadReal[7] := (rFftDecayAlpha * arrOrderHeadReal[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[7] := (rFftDecayAlpha * arrOrderHeadImag[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[7] * arrOrderHeadReal[7]) + (arrOrderHeadImag[7] * arrOrderHeadImag[7]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[7] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[7] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 3.5x I/Q DFT Update *)
    arrOrderBlockReal[7] := (rFftDecayAlpha * arrOrderBlockReal[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[7] := (rFftDecayAlpha * arrOrderBlockImag[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[7] * arrOrderBlockReal[7]) + (arrOrderBlockImag[7] * arrOrderBlockImag[7]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[7] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[7] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 3.5x I/Q DFT Update *)
    arrOrderFrontReal[7] := (rFftDecayAlpha * arrOrderFrontReal[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[7] := (rFftDecayAlpha * arrOrderFrontImag[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[7] * arrOrderFrontReal[7]) + (arrOrderFrontImag[7] * arrOrderFrontImag[7]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[7] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[7] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 3.5x I/Q DFT Update *)
    arrOrderMicReal[7] := (rFftDecayAlpha * arrOrderMicReal[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[7] := (rFftDecayAlpha * arrOrderMicImag[7]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[7] * arrOrderMicReal[7]) + (arrOrderMicImag[7] * arrOrderMicImag[7]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[7] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[7] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[7];
    IF arrOrderBlockMag[7] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[7];
    END_IF;
    IF arrOrderFrontMag[7] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[7];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[7] THEN
        arrOrderPeakHold[7] := rTmp3;
    END_IF;

    (* Order #08 (4.0x Crank): 2nd Firing Harmonic & Crankshaft Bending Mode *)
    rTmpAngle := rCrankPhaseRad * 4.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 4.0x I/Q DFT Update *)
    arrOrderHeadReal[8] := (rFftDecayAlpha * arrOrderHeadReal[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[8] := (rFftDecayAlpha * arrOrderHeadImag[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[8] * arrOrderHeadReal[8]) + (arrOrderHeadImag[8] * arrOrderHeadImag[8]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[8] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[8] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 4.0x I/Q DFT Update *)
    arrOrderBlockReal[8] := (rFftDecayAlpha * arrOrderBlockReal[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[8] := (rFftDecayAlpha * arrOrderBlockImag[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[8] * arrOrderBlockReal[8]) + (arrOrderBlockImag[8] * arrOrderBlockImag[8]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[8] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[8] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 4.0x I/Q DFT Update *)
    arrOrderFrontReal[8] := (rFftDecayAlpha * arrOrderFrontReal[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[8] := (rFftDecayAlpha * arrOrderFrontImag[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[8] * arrOrderFrontReal[8]) + (arrOrderFrontImag[8] * arrOrderFrontImag[8]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[8] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[8] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 4.0x I/Q DFT Update *)
    arrOrderMicReal[8] := (rFftDecayAlpha * arrOrderMicReal[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[8] := (rFftDecayAlpha * arrOrderMicImag[8]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[8] * arrOrderMicReal[8]) + (arrOrderMicImag[8] * arrOrderMicImag[8]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[8] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[8] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[8];
    IF arrOrderBlockMag[8] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[8];
    END_IF;
    IF arrOrderFrontMag[8] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[8];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[8] THEN
        arrOrderPeakHold[8] := rTmp3;
    END_IF;

    (* Order #09 (6.0x Crank): Camshaft Lobe Contact & Roller Follower Impact *)
    rTmpAngle := rCrankPhaseRad * 6.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 6.0x I/Q DFT Update *)
    arrOrderHeadReal[9] := (rFftDecayAlpha * arrOrderHeadReal[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[9] := (rFftDecayAlpha * arrOrderHeadImag[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[9] * arrOrderHeadReal[9]) + (arrOrderHeadImag[9] * arrOrderHeadImag[9]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[9] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[9] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 6.0x I/Q DFT Update *)
    arrOrderBlockReal[9] := (rFftDecayAlpha * arrOrderBlockReal[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[9] := (rFftDecayAlpha * arrOrderBlockImag[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[9] * arrOrderBlockReal[9]) + (arrOrderBlockImag[9] * arrOrderBlockImag[9]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[9] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[9] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 6.0x I/Q DFT Update *)
    arrOrderFrontReal[9] := (rFftDecayAlpha * arrOrderFrontReal[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[9] := (rFftDecayAlpha * arrOrderFrontImag[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[9] * arrOrderFrontReal[9]) + (arrOrderFrontImag[9] * arrOrderFrontImag[9]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[9] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[9] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 6.0x I/Q DFT Update *)
    arrOrderMicReal[9] := (rFftDecayAlpha * arrOrderMicReal[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[9] := (rFftDecayAlpha * arrOrderMicImag[9]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[9] * arrOrderMicReal[9]) + (arrOrderMicImag[9] * arrOrderMicImag[9]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[9] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[9] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[9];
    IF arrOrderBlockMag[9] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[9];
    END_IF;
    IF arrOrderFrontMag[9] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[9];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[9] THEN
        arrOrderPeakHold[9] := rTmp3;
    END_IF;

    (* Order #10 (8.0x Crank): Valve Lash Seating Impulse & Lash Adjuster Bleed-Down *)
    rTmpAngle := rCrankPhaseRad * 8.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 8.0x I/Q DFT Update *)
    arrOrderHeadReal[10] := (rFftDecayAlpha * arrOrderHeadReal[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[10] := (rFftDecayAlpha * arrOrderHeadImag[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[10] * arrOrderHeadReal[10]) + (arrOrderHeadImag[10] * arrOrderHeadImag[10]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[10] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[10] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 8.0x I/Q DFT Update *)
    arrOrderBlockReal[10] := (rFftDecayAlpha * arrOrderBlockReal[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[10] := (rFftDecayAlpha * arrOrderBlockImag[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[10] * arrOrderBlockReal[10]) + (arrOrderBlockImag[10] * arrOrderBlockImag[10]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[10] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[10] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 8.0x I/Q DFT Update *)
    arrOrderFrontReal[10] := (rFftDecayAlpha * arrOrderFrontReal[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[10] := (rFftDecayAlpha * arrOrderFrontImag[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[10] * arrOrderFrontReal[10]) + (arrOrderFrontImag[10] * arrOrderFrontImag[10]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[10] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[10] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 8.0x I/Q DFT Update *)
    arrOrderMicReal[10] := (rFftDecayAlpha * arrOrderMicReal[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[10] := (rFftDecayAlpha * arrOrderMicImag[10]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[10] * arrOrderMicReal[10]) + (arrOrderMicImag[10] * arrOrderMicImag[10]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[10] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[10] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[10];
    IF arrOrderBlockMag[10] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[10];
    END_IF;
    IF arrOrderFrontMag[10] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[10];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[10] THEN
        arrOrderPeakHold[10] := rTmp3;
    END_IF;

    (* Order #11 (10.0x Crank): Timing Chain Sprocket Tooth Mesh Frequency (10-Order) *)
    rTmpAngle := rCrankPhaseRad * 10.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 10.0x I/Q DFT Update *)
    arrOrderHeadReal[11] := (rFftDecayAlpha * arrOrderHeadReal[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[11] := (rFftDecayAlpha * arrOrderHeadImag[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[11] * arrOrderHeadReal[11]) + (arrOrderHeadImag[11] * arrOrderHeadImag[11]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[11] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[11] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 10.0x I/Q DFT Update *)
    arrOrderBlockReal[11] := (rFftDecayAlpha * arrOrderBlockReal[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[11] := (rFftDecayAlpha * arrOrderBlockImag[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[11] * arrOrderBlockReal[11]) + (arrOrderBlockImag[11] * arrOrderBlockImag[11]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[11] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[11] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 10.0x I/Q DFT Update *)
    arrOrderFrontReal[11] := (rFftDecayAlpha * arrOrderFrontReal[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[11] := (rFftDecayAlpha * arrOrderFrontImag[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[11] * arrOrderFrontReal[11]) + (arrOrderFrontImag[11] * arrOrderFrontImag[11]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[11] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[11] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 10.0x I/Q DFT Update *)
    arrOrderMicReal[11] := (rFftDecayAlpha * arrOrderMicReal[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[11] := (rFftDecayAlpha * arrOrderMicImag[11]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[11] * arrOrderMicReal[11]) + (arrOrderMicImag[11] * arrOrderMicImag[11]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[11] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[11] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[11];
    IF arrOrderBlockMag[11] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[11];
    END_IF;
    IF arrOrderFrontMag[11] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[11];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[11] THEN
        arrOrderPeakHold[11] := rTmp3;
    END_IF;

    (* Order #12 (12.0x Crank): High-Pressure Fuel Pump Cam & Oil Pump Gear Mesh *)
    rTmpAngle := rCrankPhaseRad * 12.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 12.0x I/Q DFT Update *)
    arrOrderHeadReal[12] := (rFftDecayAlpha * arrOrderHeadReal[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[12] := (rFftDecayAlpha * arrOrderHeadImag[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[12] * arrOrderHeadReal[12]) + (arrOrderHeadImag[12] * arrOrderHeadImag[12]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[12] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[12] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 12.0x I/Q DFT Update *)
    arrOrderBlockReal[12] := (rFftDecayAlpha * arrOrderBlockReal[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[12] := (rFftDecayAlpha * arrOrderBlockImag[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[12] * arrOrderBlockReal[12]) + (arrOrderBlockImag[12] * arrOrderBlockImag[12]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[12] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[12] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 12.0x I/Q DFT Update *)
    arrOrderFrontReal[12] := (rFftDecayAlpha * arrOrderFrontReal[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[12] := (rFftDecayAlpha * arrOrderFrontImag[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[12] * arrOrderFrontReal[12]) + (arrOrderFrontImag[12] * arrOrderFrontImag[12]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[12] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[12] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 12.0x I/Q DFT Update *)
    arrOrderMicReal[12] := (rFftDecayAlpha * arrOrderMicReal[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[12] := (rFftDecayAlpha * arrOrderMicImag[12]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[12] * arrOrderMicReal[12]) + (arrOrderMicImag[12] * arrOrderMicImag[12]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[12] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[12] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[12];
    IF arrOrderBlockMag[12] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[12];
    END_IF;
    IF arrOrderFrontMag[12] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[12];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[12] THEN
        arrOrderPeakHold[12] := rTmp3;
    END_IF;

    (* Order #13 (14.0x Crank): Bearing Race / Cage Defect Excitation Order *)
    rTmpAngle := rCrankPhaseRad * 14.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 14.0x I/Q DFT Update *)
    arrOrderHeadReal[13] := (rFftDecayAlpha * arrOrderHeadReal[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[13] := (rFftDecayAlpha * arrOrderHeadImag[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[13] * arrOrderHeadReal[13]) + (arrOrderHeadImag[13] * arrOrderHeadImag[13]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[13] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[13] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 14.0x I/Q DFT Update *)
    arrOrderBlockReal[13] := (rFftDecayAlpha * arrOrderBlockReal[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[13] := (rFftDecayAlpha * arrOrderBlockImag[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[13] * arrOrderBlockReal[13]) + (arrOrderBlockImag[13] * arrOrderBlockImag[13]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[13] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[13] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 14.0x I/Q DFT Update *)
    arrOrderFrontReal[13] := (rFftDecayAlpha * arrOrderFrontReal[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[13] := (rFftDecayAlpha * arrOrderFrontImag[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[13] * arrOrderFrontReal[13]) + (arrOrderFrontImag[13] * arrOrderFrontImag[13]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[13] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[13] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 14.0x I/Q DFT Update *)
    arrOrderMicReal[13] := (rFftDecayAlpha * arrOrderMicReal[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[13] := (rFftDecayAlpha * arrOrderMicImag[13]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[13] * arrOrderMicReal[13]) + (arrOrderMicImag[13] * arrOrderMicImag[13]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[13] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[13] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[13];
    IF arrOrderBlockMag[13] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[13];
    END_IF;
    IF arrOrderFrontMag[13] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[13];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[13] THEN
        arrOrderPeakHold[13] := rTmp3;
    END_IF;

    (* Order #14 (16.0x Crank): Piston Skirt Slap & Compression Ring Flutter Harmonic *)
    rTmpAngle := rCrankPhaseRad * 16.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 16.0x I/Q DFT Update *)
    arrOrderHeadReal[14] := (rFftDecayAlpha * arrOrderHeadReal[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[14] := (rFftDecayAlpha * arrOrderHeadImag[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[14] * arrOrderHeadReal[14]) + (arrOrderHeadImag[14] * arrOrderHeadImag[14]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[14] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[14] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 16.0x I/Q DFT Update *)
    arrOrderBlockReal[14] := (rFftDecayAlpha * arrOrderBlockReal[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[14] := (rFftDecayAlpha * arrOrderBlockImag[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[14] * arrOrderBlockReal[14]) + (arrOrderBlockImag[14] * arrOrderBlockImag[14]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[14] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[14] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 16.0x I/Q DFT Update *)
    arrOrderFrontReal[14] := (rFftDecayAlpha * arrOrderFrontReal[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[14] := (rFftDecayAlpha * arrOrderFrontImag[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[14] * arrOrderFrontReal[14]) + (arrOrderFrontImag[14] * arrOrderFrontImag[14]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[14] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[14] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 16.0x I/Q DFT Update *)
    arrOrderMicReal[14] := (rFftDecayAlpha * arrOrderMicReal[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[14] := (rFftDecayAlpha * arrOrderMicImag[14]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[14] * arrOrderMicReal[14]) + (arrOrderMicImag[14] * arrOrderMicImag[14]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[14] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[14] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[14];
    IF arrOrderBlockMag[14] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[14];
    END_IF;
    IF arrOrderFrontMag[14] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[14];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[14] THEN
        arrOrderPeakHold[14] := rTmp3;
    END_IF;

    (* Order #15 (18.0x Crank): Cam Phasing Solenoid & VVT Sprocket Resonance *)
    rTmpAngle := rCrankPhaseRad * 18.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 18.0x I/Q DFT Update *)
    arrOrderHeadReal[15] := (rFftDecayAlpha * arrOrderHeadReal[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[15] := (rFftDecayAlpha * arrOrderHeadImag[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[15] * arrOrderHeadReal[15]) + (arrOrderHeadImag[15] * arrOrderHeadImag[15]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[15] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[15] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 18.0x I/Q DFT Update *)
    arrOrderBlockReal[15] := (rFftDecayAlpha * arrOrderBlockReal[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[15] := (rFftDecayAlpha * arrOrderBlockImag[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[15] * arrOrderBlockReal[15]) + (arrOrderBlockImag[15] * arrOrderBlockImag[15]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[15] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[15] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 18.0x I/Q DFT Update *)
    arrOrderFrontReal[15] := (rFftDecayAlpha * arrOrderFrontReal[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[15] := (rFftDecayAlpha * arrOrderFrontImag[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[15] * arrOrderFrontReal[15]) + (arrOrderFrontImag[15] * arrOrderFrontImag[15]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[15] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[15] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 18.0x I/Q DFT Update *)
    arrOrderMicReal[15] := (rFftDecayAlpha * arrOrderMicReal[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[15] := (rFftDecayAlpha * arrOrderMicImag[15]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[15] * arrOrderMicReal[15]) + (arrOrderMicImag[15] * arrOrderMicImag[15]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[15] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[15] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[15];
    IF arrOrderBlockMag[15] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[15];
    END_IF;
    IF arrOrderFrontMag[15] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[15];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[15] THEN
        arrOrderPeakHold[15] := rTmp3;
    END_IF;

    (* Order #16 (24.0x Crank): High-Frequency Structural Housing Acoustic Resonance *)
    rTmpAngle := rCrankPhaseRad * 24.00;
    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)
    FOR idxA := 1 TO 6 DO
        IF rTmpAngle > 3.14159265 THEN
            rTmpAngle := rTmpAngle - 6.28318531;
        ELSIF rTmpAngle < -3.14159265 THEN
            rTmpAngle := rTmpAngle + 6.28318531;
        END_IF;
    END_FOR;
    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)
    rTmp3 := rTmpAngle * rTmpAngle;
    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));
    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);

    (* Channel A: Cylinder Head Tri-Axial Order 24.0x I/Q DFT Update *)
    arrOrderHeadReal[16] := (rFftDecayAlpha * arrOrderHeadReal[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);
    arrOrderHeadImag[16] := (rFftDecayAlpha * arrOrderHeadImag[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);
    rTmpSqrtIn := (arrOrderHeadReal[16] * arrOrderHeadReal[16]) + (arrOrderHeadImag[16] * arrOrderHeadImag[16]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderHeadMag[16] := rTmpSqrtOut;
    ELSE
        arrOrderHeadMag[16] := 0.0;
    END_IF;
    (* Channel B: Crankcase Block Tri-Axial Order 24.0x I/Q DFT Update *)
    arrOrderBlockReal[16] := (rFftDecayAlpha * arrOrderBlockReal[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);
    arrOrderBlockImag[16] := (rFftDecayAlpha * arrOrderBlockImag[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);
    rTmpSqrtIn := (arrOrderBlockReal[16] * arrOrderBlockReal[16]) + (arrOrderBlockImag[16] * arrOrderBlockImag[16]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderBlockMag[16] := rTmpSqrtOut;
    ELSE
        arrOrderBlockMag[16] := 0.0;
    END_IF;
    (* Channel C: Front Cover Timing Chain Order 24.0x I/Q DFT Update *)
    arrOrderFrontReal[16] := (rFftDecayAlpha * arrOrderFrontReal[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);
    arrOrderFrontImag[16] := (rFftDecayAlpha * arrOrderFrontImag[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);
    rTmpSqrtIn := (arrOrderFrontReal[16] * arrOrderFrontReal[16]) + (arrOrderFrontImag[16] * arrOrderFrontImag[16]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderFrontMag[16] := rTmpSqrtOut;
    ELSE
        arrOrderFrontMag[16] := 0.0;
    END_IF;
    (* Channel D: Near-Field Acoustic Microphone Order 24.0x I/Q DFT Update *)
    arrOrderMicReal[16] := (rFftDecayAlpha * arrOrderMicReal[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);
    arrOrderMicImag[16] := (rFftDecayAlpha * arrOrderMicImag[16]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);
    rTmpSqrtIn := (arrOrderMicReal[16] * arrOrderMicReal[16]) + (arrOrderMicImag[16] * arrOrderMicImag[16]);
    IF rTmpSqrtIn > 0.000001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 4 DO
            IF rTmpSqrtOut > 0.0001 THEN
                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
            END_IF;
        END_FOR;
        arrOrderMicMag[16] := rTmpSqrtOut;
    ELSE
        arrOrderMicMag[16] := 0.0;
    END_IF;
    (* Update Peak-Hold Composite Order Envelope [m/s2] *)
    rTmp3 := arrOrderHeadMag[16];
    IF arrOrderBlockMag[16] > rTmp3 THEN
        rTmp3 := arrOrderBlockMag[16];
    END_IF;
    IF arrOrderFrontMag[16] > rTmp3 THEN
        rTmp3 := arrOrderFrontMag[16];
    END_IF;
    IF rTmp3 > arrOrderPeakHold[16] THEN
        arrOrderPeakHold[16] := rTmp3;
    END_IF;

    (* Map Key Diagnostic Orders to Published Output Variables [m/s2] *)
    rOrder05_CamHalf_m_s2    := arrOrderHeadMag[1];
    rOrder10_CrankUnbal_m_s2 := arrOrderBlockMag[2];
    rOrder20_Firing_m_s2     := arrOrderBlockMag[4];
    rOrder25_RodBearing_m_s2 := arrOrderBlockMag[5];
    rOrder80_ValveLash_m_s2  := arrOrderHeadMag[10];
    rOrder100_TimingChain_m_s2 := arrOrderFrontMag[11];
    rOrder160_PistonSlap_m_s2 := arrOrderBlockMag[14];
    rAcousticEnergyAccum     := (0.90 * rAcousticEnergyAccum) + (0.10 * rAcousticMicSPL_dB);
    rOverallAcousticRMS_dB   := rAcousticEnergyAccum;

    (* Unrolled 16-Order Structural Transmissibility & Threshold Escalation Matrix *)
    (* Order #01 (0.5x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[1] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[1] / arrOrderBlockMag[1]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[1] / arrOrderBlockMag[1]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[1] > arrOrderLimitHH[1]) OR (arrOrderBlockMag[1] > arrOrderLimitHH[1]) OR (arrOrderFrontMag[1] > arrOrderLimitHH[1]) THEN
        (* Critical HH violation on order 0.5x: lock peak hold and escalate *)
        IF arrOrderPeakHold[1] < arrOrderLimitHH[1] THEN
            arrOrderPeakHold[1] := arrOrderLimitHH[1];
        END_IF;
    ELSIF (arrOrderHeadMag[1] > arrOrderLimitH[1]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[1] := arrOrderPeakHold[1] * 1.005;
    ELSIF (arrOrderFrontMag[1] > arrOrderLimitH[1]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[1] := arrOrderPeakHold[1] * 1.005;
    END_IF;

    (* Order #02 (1.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[2] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[2] / arrOrderBlockMag[2]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[2] / arrOrderBlockMag[2]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[2] > arrOrderLimitHH[2]) OR (arrOrderBlockMag[2] > arrOrderLimitHH[2]) OR (arrOrderFrontMag[2] > arrOrderLimitHH[2]) THEN
        (* Critical HH violation on order 1.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[2] < arrOrderLimitHH[2] THEN
            arrOrderPeakHold[2] := arrOrderLimitHH[2];
        END_IF;
    ELSIF (arrOrderHeadMag[2] > arrOrderLimitH[2]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[2] := arrOrderPeakHold[2] * 1.005;
    ELSIF (arrOrderFrontMag[2] > arrOrderLimitH[2]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[2] := arrOrderPeakHold[2] * 1.005;
    END_IF;

    (* Order #03 (1.5x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[3] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[3] / arrOrderBlockMag[3]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[3] / arrOrderBlockMag[3]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[3] > arrOrderLimitHH[3]) OR (arrOrderBlockMag[3] > arrOrderLimitHH[3]) OR (arrOrderFrontMag[3] > arrOrderLimitHH[3]) THEN
        (* Critical HH violation on order 1.5x: lock peak hold and escalate *)
        IF arrOrderPeakHold[3] < arrOrderLimitHH[3] THEN
            arrOrderPeakHold[3] := arrOrderLimitHH[3];
        END_IF;
    ELSIF (arrOrderHeadMag[3] > arrOrderLimitH[3]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[3] := arrOrderPeakHold[3] * 1.005;
    ELSIF (arrOrderFrontMag[3] > arrOrderLimitH[3]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[3] := arrOrderPeakHold[3] * 1.005;
    END_IF;

    (* Order #04 (2.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[4] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[4] / arrOrderBlockMag[4]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[4] / arrOrderBlockMag[4]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[4] > arrOrderLimitHH[4]) OR (arrOrderBlockMag[4] > arrOrderLimitHH[4]) OR (arrOrderFrontMag[4] > arrOrderLimitHH[4]) THEN
        (* Critical HH violation on order 2.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[4] < arrOrderLimitHH[4] THEN
            arrOrderPeakHold[4] := arrOrderLimitHH[4];
        END_IF;
    ELSIF (arrOrderHeadMag[4] > arrOrderLimitH[4]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[4] := arrOrderPeakHold[4] * 1.005;
    ELSIF (arrOrderFrontMag[4] > arrOrderLimitH[4]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[4] := arrOrderPeakHold[4] * 1.005;
    END_IF;

    (* Order #05 (2.5x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[5] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[5] / arrOrderBlockMag[5]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[5] / arrOrderBlockMag[5]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[5] > arrOrderLimitHH[5]) OR (arrOrderBlockMag[5] > arrOrderLimitHH[5]) OR (arrOrderFrontMag[5] > arrOrderLimitHH[5]) THEN
        (* Critical HH violation on order 2.5x: lock peak hold and escalate *)
        IF arrOrderPeakHold[5] < arrOrderLimitHH[5] THEN
            arrOrderPeakHold[5] := arrOrderLimitHH[5];
        END_IF;
    ELSIF (arrOrderHeadMag[5] > arrOrderLimitH[5]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[5] := arrOrderPeakHold[5] * 1.005;
    ELSIF (arrOrderFrontMag[5] > arrOrderLimitH[5]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[5] := arrOrderPeakHold[5] * 1.005;
    END_IF;

    (* Order #06 (3.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[6] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[6] / arrOrderBlockMag[6]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[6] / arrOrderBlockMag[6]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[6] > arrOrderLimitHH[6]) OR (arrOrderBlockMag[6] > arrOrderLimitHH[6]) OR (arrOrderFrontMag[6] > arrOrderLimitHH[6]) THEN
        (* Critical HH violation on order 3.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[6] < arrOrderLimitHH[6] THEN
            arrOrderPeakHold[6] := arrOrderLimitHH[6];
        END_IF;
    ELSIF (arrOrderHeadMag[6] > arrOrderLimitH[6]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[6] := arrOrderPeakHold[6] * 1.005;
    ELSIF (arrOrderFrontMag[6] > arrOrderLimitH[6]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[6] := arrOrderPeakHold[6] * 1.005;
    END_IF;

    (* Order #07 (3.5x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[7] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[7] / arrOrderBlockMag[7]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[7] / arrOrderBlockMag[7]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[7] > arrOrderLimitHH[7]) OR (arrOrderBlockMag[7] > arrOrderLimitHH[7]) OR (arrOrderFrontMag[7] > arrOrderLimitHH[7]) THEN
        (* Critical HH violation on order 3.5x: lock peak hold and escalate *)
        IF arrOrderPeakHold[7] < arrOrderLimitHH[7] THEN
            arrOrderPeakHold[7] := arrOrderLimitHH[7];
        END_IF;
    ELSIF (arrOrderHeadMag[7] > arrOrderLimitH[7]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[7] := arrOrderPeakHold[7] * 1.005;
    ELSIF (arrOrderFrontMag[7] > arrOrderLimitH[7]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[7] := arrOrderPeakHold[7] * 1.005;
    END_IF;

    (* Order #08 (4.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[8] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[8] / arrOrderBlockMag[8]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[8] / arrOrderBlockMag[8]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[8] > arrOrderLimitHH[8]) OR (arrOrderBlockMag[8] > arrOrderLimitHH[8]) OR (arrOrderFrontMag[8] > arrOrderLimitHH[8]) THEN
        (* Critical HH violation on order 4.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[8] < arrOrderLimitHH[8] THEN
            arrOrderPeakHold[8] := arrOrderLimitHH[8];
        END_IF;
    ELSIF (arrOrderHeadMag[8] > arrOrderLimitH[8]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[8] := arrOrderPeakHold[8] * 1.005;
    ELSIF (arrOrderFrontMag[8] > arrOrderLimitH[8]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[8] := arrOrderPeakHold[8] * 1.005;
    END_IF;

    (* Order #09 (6.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[9] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[9] / arrOrderBlockMag[9]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[9] / arrOrderBlockMag[9]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[9] > arrOrderLimitHH[9]) OR (arrOrderBlockMag[9] > arrOrderLimitHH[9]) OR (arrOrderFrontMag[9] > arrOrderLimitHH[9]) THEN
        (* Critical HH violation on order 6.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[9] < arrOrderLimitHH[9] THEN
            arrOrderPeakHold[9] := arrOrderLimitHH[9];
        END_IF;
    ELSIF (arrOrderHeadMag[9] > arrOrderLimitH[9]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[9] := arrOrderPeakHold[9] * 1.005;
    ELSIF (arrOrderFrontMag[9] > arrOrderLimitH[9]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[9] := arrOrderPeakHold[9] * 1.005;
    END_IF;

    (* Order #10 (8.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[10] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[10] / arrOrderBlockMag[10]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[10] / arrOrderBlockMag[10]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[10] > arrOrderLimitHH[10]) OR (arrOrderBlockMag[10] > arrOrderLimitHH[10]) OR (arrOrderFrontMag[10] > arrOrderLimitHH[10]) THEN
        (* Critical HH violation on order 8.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[10] < arrOrderLimitHH[10] THEN
            arrOrderPeakHold[10] := arrOrderLimitHH[10];
        END_IF;
    ELSIF (arrOrderHeadMag[10] > arrOrderLimitH[10]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[10] := arrOrderPeakHold[10] * 1.005;
    ELSIF (arrOrderFrontMag[10] > arrOrderLimitH[10]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[10] := arrOrderPeakHold[10] * 1.005;
    END_IF;

    (* Order #11 (10.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[11] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[11] / arrOrderBlockMag[11]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[11] / arrOrderBlockMag[11]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[11] > arrOrderLimitHH[11]) OR (arrOrderBlockMag[11] > arrOrderLimitHH[11]) OR (arrOrderFrontMag[11] > arrOrderLimitHH[11]) THEN
        (* Critical HH violation on order 10.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[11] < arrOrderLimitHH[11] THEN
            arrOrderPeakHold[11] := arrOrderLimitHH[11];
        END_IF;
    ELSIF (arrOrderHeadMag[11] > arrOrderLimitH[11]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[11] := arrOrderPeakHold[11] * 1.005;
    ELSIF (arrOrderFrontMag[11] > arrOrderLimitH[11]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[11] := arrOrderPeakHold[11] * 1.005;
    END_IF;

    (* Order #12 (12.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[12] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[12] / arrOrderBlockMag[12]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[12] / arrOrderBlockMag[12]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[12] > arrOrderLimitHH[12]) OR (arrOrderBlockMag[12] > arrOrderLimitHH[12]) OR (arrOrderFrontMag[12] > arrOrderLimitHH[12]) THEN
        (* Critical HH violation on order 12.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[12] < arrOrderLimitHH[12] THEN
            arrOrderPeakHold[12] := arrOrderLimitHH[12];
        END_IF;
    ELSIF (arrOrderHeadMag[12] > arrOrderLimitH[12]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[12] := arrOrderPeakHold[12] * 1.005;
    ELSIF (arrOrderFrontMag[12] > arrOrderLimitH[12]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[12] := arrOrderPeakHold[12] * 1.005;
    END_IF;

    (* Order #13 (14.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[13] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[13] / arrOrderBlockMag[13]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[13] / arrOrderBlockMag[13]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[13] > arrOrderLimitHH[13]) OR (arrOrderBlockMag[13] > arrOrderLimitHH[13]) OR (arrOrderFrontMag[13] > arrOrderLimitHH[13]) THEN
        (* Critical HH violation on order 14.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[13] < arrOrderLimitHH[13] THEN
            arrOrderPeakHold[13] := arrOrderLimitHH[13];
        END_IF;
    ELSIF (arrOrderHeadMag[13] > arrOrderLimitH[13]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[13] := arrOrderPeakHold[13] * 1.005;
    ELSIF (arrOrderFrontMag[13] > arrOrderLimitH[13]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[13] := arrOrderPeakHold[13] * 1.005;
    END_IF;

    (* Order #14 (16.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[14] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[14] / arrOrderBlockMag[14]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[14] / arrOrderBlockMag[14]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[14] > arrOrderLimitHH[14]) OR (arrOrderBlockMag[14] > arrOrderLimitHH[14]) OR (arrOrderFrontMag[14] > arrOrderLimitHH[14]) THEN
        (* Critical HH violation on order 16.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[14] < arrOrderLimitHH[14] THEN
            arrOrderPeakHold[14] := arrOrderLimitHH[14];
        END_IF;
    ELSIF (arrOrderHeadMag[14] > arrOrderLimitH[14]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[14] := arrOrderPeakHold[14] * 1.005;
    ELSIF (arrOrderFrontMag[14] > arrOrderLimitH[14]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[14] := arrOrderPeakHold[14] * 1.005;
    END_IF;

    (* Order #15 (18.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[15] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[15] / arrOrderBlockMag[15]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[15] / arrOrderBlockMag[15]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[15] > arrOrderLimitHH[15]) OR (arrOrderBlockMag[15] > arrOrderLimitHH[15]) OR (arrOrderFrontMag[15] > arrOrderLimitHH[15]) THEN
        (* Critical HH violation on order 18.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[15] < arrOrderLimitHH[15] THEN
            arrOrderPeakHold[15] := arrOrderLimitHH[15];
        END_IF;
    ELSIF (arrOrderHeadMag[15] > arrOrderLimitH[15]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[15] := arrOrderPeakHold[15] * 1.005;
    ELSIF (arrOrderFrontMag[15] > arrOrderLimitH[15]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[15] := arrOrderPeakHold[15] * 1.005;
    END_IF;

    (* Order #16 (24.0x) Structural Transmissibility & Severity Score *)
    IF arrOrderBlockMag[16] > 0.05 THEN
        rTmp1 := arrOrderHeadMag[16] / arrOrderBlockMag[16]; (* Head/Block ratio *)
        rTmp2 := arrOrderFrontMag[16] / arrOrderBlockMag[16]; (* Front/Block ratio *)
    ELSE
        rTmp1 := 1.0;
        rTmp2 := 1.0;
    END_IF;
    IF (arrOrderHeadMag[16] > arrOrderLimitHH[16]) OR (arrOrderBlockMag[16] > arrOrderLimitHH[16]) OR (arrOrderFrontMag[16] > arrOrderLimitHH[16]) THEN
        (* Critical HH violation on order 24.0x: lock peak hold and escalate *)
        IF arrOrderPeakHold[16] < arrOrderLimitHH[16] THEN
            arrOrderPeakHold[16] := arrOrderLimitHH[16];
        END_IF;
    ELSIF (arrOrderHeadMag[16] > arrOrderLimitH[16]) AND (rTmp1 > 1.35) THEN
        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)
        arrOrderPeakHold[16] := arrOrderPeakHold[16] * 1.005;
    ELSIF (arrOrderFrontMag[16] > arrOrderLimitH[16]) AND (rTmp2 > 1.40) THEN
        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)
        arrOrderPeakHold[16] := arrOrderPeakHold[16] * 1.005;
    END_IF;

    (* Automated NVH Mechanical Defect Pattern Classification *)
    bFaultValveLashExcess   := (arrOrderHeadMag[10] > arrOrderLimitHH[10]) OR (arrOrderHeadMag[9] > arrOrderLimitHH[9]);
    bFaultTimingChainNoise  := (arrOrderFrontMag[11] > arrOrderLimitHH[11]) OR (arrOrderFrontMag[7] > arrOrderLimitHH[7]);
    bFaultBearingClearance  := (arrOrderBlockMag[5] > arrOrderLimitHH[5]) OR (arrOrderBlockMag[13] > arrOrderLimitHH[13]);
    bFaultCompressionLeak   := (rCylImbalanceDelta_bar > 2.20) OR (arrOrderHeadMag[1] > arrOrderLimitHH[1]);
ELSE
    (* Below 120 [rpm] cranking threshold: decay DFT accumulators cleanly *)
    FOR idxA := 1 TO 16 DO
        arrOrderHeadReal[idxA] := arrOrderHeadReal[idxA] * 0.85;
        arrOrderHeadImag[idxA] := arrOrderHeadImag[idxA] * 0.85;
        arrOrderHeadMag[idxA]  := arrOrderHeadMag[idxA] * 0.85;
        arrOrderBlockReal[idxA] := arrOrderBlockReal[idxA] * 0.85;
        arrOrderBlockImag[idxA] := arrOrderBlockImag[idxA] * 0.85;
        arrOrderBlockMag[idxA]  := arrOrderBlockMag[idxA] * 0.85;
        arrOrderFrontReal[idxA] := arrOrderFrontReal[idxA] * 0.85;
        arrOrderFrontImag[idxA] := arrOrderFrontImag[idxA] * 0.85;
        arrOrderFrontMag[idxA]  := arrOrderFrontMag[idxA] * 0.85;
        arrOrderMicReal[idxA]  := arrOrderMicReal[idxA] * 0.85;
        arrOrderMicImag[idxA]  := arrOrderMicImag[idxA] * 0.85;
        arrOrderMicMag[idxA]   := arrOrderMicMag[idxA] * 0.85;
    END_FOR;
    rOrder05_CamHalf_m_s2 := 0.0;
    rOrder10_CrankUnbal_m_s2 := 0.0;
    rOrder20_Firing_m_s2 := 0.0;
    rOrder25_RodBearing_m_s2 := 0.0;
    rOrder80_ValveLash_m_s2 := 0.0;
    rOrder100_TimingChain_m_s2 := 0.0;
    rOrder160_PistonSlap_m_s2 := 0.0;
    rOverallAcousticRMS_dB := rAcousticMicSPL_dB;
END_IF;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8) WITH UNROLLED PGD         *)
(*   Minimize J = sum_{k=0}^{7} (e[k]^T Q e[k] + u[k]^T R u[k]) + e[8]^T P e[8] *)
(*   Subject to: x[k+1] = A x[k] + B u[k], u_min <= u[k] <= u_max, |du| <= slew *)
(* ============================================================================ *)

(* Step 3.0: Construct Target Reference Vector x_ref from PackML Sequence *)
vecX_Ref[1] := rTargetDynoSpeed_RPM * 0.10471976; (* Target angular velocity [rad/s] *)
vecX_Ref[2] := 0.0;                              (* Zero steady torsional windup [rad] *)
vecX_Ref[3] := rTargetOilPress_bar;              (* Target lube oil gallery pressure [bar] *)
vecX_Ref[4] := 18.50;                            (* Nominal motoring peak compression [bar] *)
vecX_Ref[5] := rTargetCoolantTemp_degC;          (* Conditioned coolant bulk temp [deg C] *)
vecX_Ref[6] := 38.0;                             (* Nominal cold friction torque [Nm] *)
vecX_Ref[7] := 1.5;                              (* Nominal baseline head vibration [m/s2] *)
vecX_Ref[8] := 12.0;                             (* Nominal baseline acoustic energy [Pa] *)

(* Warm-start initial MPC horizon state x[0|t] and shift previous control sequence *)
arrMpcX[0, 1] := vecX[1];
arrMpcX[0, 2] := vecX[2];
arrMpcX[0, 3] := vecX[3];
arrMpcX[0, 4] := vecX[4];
arrMpcX[0, 5] := vecX[5];
arrMpcX[0, 6] := vecX[6];
arrMpcX[0, 7] := vecX[7];
arrMpcX[0, 8] := vecX[8];

arrMpcU[0, 1] := arrMpcU[1, 1];
arrMpcU[0, 2] := arrMpcU[1, 2];
arrMpcU[0, 3] := arrMpcU[1, 3];
arrMpcU[0, 4] := arrMpcU[1, 4];
arrMpcU[1, 1] := arrMpcU[2, 1];
arrMpcU[1, 2] := arrMpcU[2, 2];
arrMpcU[1, 3] := arrMpcU[2, 3];
arrMpcU[1, 4] := arrMpcU[2, 4];
arrMpcU[2, 1] := arrMpcU[3, 1];
arrMpcU[2, 2] := arrMpcU[3, 2];
arrMpcU[2, 3] := arrMpcU[3, 3];
arrMpcU[2, 4] := arrMpcU[3, 4];
arrMpcU[3, 1] := arrMpcU[4, 1];
arrMpcU[3, 2] := arrMpcU[4, 2];
arrMpcU[3, 3] := arrMpcU[4, 3];
arrMpcU[3, 4] := arrMpcU[4, 4];
arrMpcU[4, 1] := arrMpcU[5, 1];
arrMpcU[4, 2] := arrMpcU[5, 2];
arrMpcU[4, 3] := arrMpcU[5, 3];
arrMpcU[4, 4] := arrMpcU[5, 4];
arrMpcU[5, 1] := arrMpcU[6, 1];
arrMpcU[5, 2] := arrMpcU[6, 2];
arrMpcU[5, 3] := arrMpcU[6, 3];
arrMpcU[5, 4] := arrMpcU[6, 4];
arrMpcU[6, 1] := arrMpcU[7, 1];
arrMpcU[6, 2] := arrMpcU[7, 2];
arrMpcU[6, 3] := arrMpcU[7, 3];
arrMpcU[6, 4] := arrMpcU[7, 4];
arrMpcU[7, 1] := arrMpcU[6, 1];
arrMpcU[7, 2] := arrMpcU[6, 2];
arrMpcU[7, 3] := arrMpcU[6, 3];
arrMpcU[7, 4] := arrMpcU[6, 4];

(* --- MPC Projected Gradient Descent Iteration #1 (Horizon N = 8) --- *)
(* Horizon Step k=0: Forward State Rollout arrMpcX[1, i] = A*x[0] + B*u[0] *)
arrMpcX[1, 1] :=
    (matA[1, 1] * arrMpcX[0, 1]) +
    (matA[1, 2] * arrMpcX[0, 2]) +
    (matA[1, 3] * arrMpcX[0, 3]) +
    (matA[1, 4] * arrMpcX[0, 4]) +
    (matA[1, 5] * arrMpcX[0, 5]) +
    (matA[1, 6] * arrMpcX[0, 6]) +
    (matA[1, 7] * arrMpcX[0, 7]) +
    (matA[1, 8] * arrMpcX[0, 8]) +
    (matB[1, 1] * arrMpcU[0, 1]) +
    (matB[1, 2] * arrMpcU[0, 2]) +
    (matB[1, 3] * arrMpcU[0, 3]) +
    (matB[1, 4] * arrMpcU[0, 4]);
arrMpcX[1, 2] :=
    (matA[2, 1] * arrMpcX[0, 1]) +
    (matA[2, 2] * arrMpcX[0, 2]) +
    (matA[2, 3] * arrMpcX[0, 3]) +
    (matA[2, 4] * arrMpcX[0, 4]) +
    (matA[2, 5] * arrMpcX[0, 5]) +
    (matA[2, 6] * arrMpcX[0, 6]) +
    (matA[2, 7] * arrMpcX[0, 7]) +
    (matA[2, 8] * arrMpcX[0, 8]) +
    (matB[2, 1] * arrMpcU[0, 1]) +
    (matB[2, 2] * arrMpcU[0, 2]) +
    (matB[2, 3] * arrMpcU[0, 3]) +
    (matB[2, 4] * arrMpcU[0, 4]);
arrMpcX[1, 3] :=
    (matA[3, 1] * arrMpcX[0, 1]) +
    (matA[3, 2] * arrMpcX[0, 2]) +
    (matA[3, 3] * arrMpcX[0, 3]) +
    (matA[3, 4] * arrMpcX[0, 4]) +
    (matA[3, 5] * arrMpcX[0, 5]) +
    (matA[3, 6] * arrMpcX[0, 6]) +
    (matA[3, 7] * arrMpcX[0, 7]) +
    (matA[3, 8] * arrMpcX[0, 8]) +
    (matB[3, 1] * arrMpcU[0, 1]) +
    (matB[3, 2] * arrMpcU[0, 2]) +
    (matB[3, 3] * arrMpcU[0, 3]) +
    (matB[3, 4] * arrMpcU[0, 4]);
arrMpcX[1, 4] :=
    (matA[4, 1] * arrMpcX[0, 1]) +
    (matA[4, 2] * arrMpcX[0, 2]) +
    (matA[4, 3] * arrMpcX[0, 3]) +
    (matA[4, 4] * arrMpcX[0, 4]) +
    (matA[4, 5] * arrMpcX[0, 5]) +
    (matA[4, 6] * arrMpcX[0, 6]) +
    (matA[4, 7] * arrMpcX[0, 7]) +
    (matA[4, 8] * arrMpcX[0, 8]) +
    (matB[4, 1] * arrMpcU[0, 1]) +
    (matB[4, 2] * arrMpcU[0, 2]) +
    (matB[4, 3] * arrMpcU[0, 3]) +
    (matB[4, 4] * arrMpcU[0, 4]);
arrMpcX[1, 5] :=
    (matA[5, 1] * arrMpcX[0, 1]) +
    (matA[5, 2] * arrMpcX[0, 2]) +
    (matA[5, 3] * arrMpcX[0, 3]) +
    (matA[5, 4] * arrMpcX[0, 4]) +
    (matA[5, 5] * arrMpcX[0, 5]) +
    (matA[5, 6] * arrMpcX[0, 6]) +
    (matA[5, 7] * arrMpcX[0, 7]) +
    (matA[5, 8] * arrMpcX[0, 8]) +
    (matB[5, 1] * arrMpcU[0, 1]) +
    (matB[5, 2] * arrMpcU[0, 2]) +
    (matB[5, 3] * arrMpcU[0, 3]) +
    (matB[5, 4] * arrMpcU[0, 4]);
arrMpcX[1, 6] :=
    (matA[6, 1] * arrMpcX[0, 1]) +
    (matA[6, 2] * arrMpcX[0, 2]) +
    (matA[6, 3] * arrMpcX[0, 3]) +
    (matA[6, 4] * arrMpcX[0, 4]) +
    (matA[6, 5] * arrMpcX[0, 5]) +
    (matA[6, 6] * arrMpcX[0, 6]) +
    (matA[6, 7] * arrMpcX[0, 7]) +
    (matA[6, 8] * arrMpcX[0, 8]) +
    (matB[6, 1] * arrMpcU[0, 1]) +
    (matB[6, 2] * arrMpcU[0, 2]) +
    (matB[6, 3] * arrMpcU[0, 3]) +
    (matB[6, 4] * arrMpcU[0, 4]);
arrMpcX[1, 7] :=
    (matA[7, 1] * arrMpcX[0, 1]) +
    (matA[7, 2] * arrMpcX[0, 2]) +
    (matA[7, 3] * arrMpcX[0, 3]) +
    (matA[7, 4] * arrMpcX[0, 4]) +
    (matA[7, 5] * arrMpcX[0, 5]) +
    (matA[7, 6] * arrMpcX[0, 6]) +
    (matA[7, 7] * arrMpcX[0, 7]) +
    (matA[7, 8] * arrMpcX[0, 8]) +
    (matB[7, 1] * arrMpcU[0, 1]) +
    (matB[7, 2] * arrMpcU[0, 2]) +
    (matB[7, 3] * arrMpcU[0, 3]) +
    (matB[7, 4] * arrMpcU[0, 4]);
arrMpcX[1, 8] :=
    (matA[8, 1] * arrMpcX[0, 1]) +
    (matA[8, 2] * arrMpcX[0, 2]) +
    (matA[8, 3] * arrMpcX[0, 3]) +
    (matA[8, 4] * arrMpcX[0, 4]) +
    (matA[8, 5] * arrMpcX[0, 5]) +
    (matA[8, 6] * arrMpcX[0, 6]) +
    (matA[8, 7] * arrMpcX[0, 7]) +
    (matA[8, 8] * arrMpcX[0, 8]) +
    (matB[8, 1] * arrMpcU[0, 1]) +
    (matB[8, 2] * arrMpcU[0, 2]) +
    (matB[8, 3] * arrMpcU[0, 3]) +
    (matB[8, 4] * arrMpcU[0, 4]);

(* Horizon Step k=1: Forward State Rollout arrMpcX[2, i] = A*x[1] + B*u[1] *)
arrMpcX[2, 1] :=
    (matA[1, 1] * arrMpcX[1, 1]) +
    (matA[1, 2] * arrMpcX[1, 2]) +
    (matA[1, 3] * arrMpcX[1, 3]) +
    (matA[1, 4] * arrMpcX[1, 4]) +
    (matA[1, 5] * arrMpcX[1, 5]) +
    (matA[1, 6] * arrMpcX[1, 6]) +
    (matA[1, 7] * arrMpcX[1, 7]) +
    (matA[1, 8] * arrMpcX[1, 8]) +
    (matB[1, 1] * arrMpcU[1, 1]) +
    (matB[1, 2] * arrMpcU[1, 2]) +
    (matB[1, 3] * arrMpcU[1, 3]) +
    (matB[1, 4] * arrMpcU[1, 4]);
arrMpcX[2, 2] :=
    (matA[2, 1] * arrMpcX[1, 1]) +
    (matA[2, 2] * arrMpcX[1, 2]) +
    (matA[2, 3] * arrMpcX[1, 3]) +
    (matA[2, 4] * arrMpcX[1, 4]) +
    (matA[2, 5] * arrMpcX[1, 5]) +
    (matA[2, 6] * arrMpcX[1, 6]) +
    (matA[2, 7] * arrMpcX[1, 7]) +
    (matA[2, 8] * arrMpcX[1, 8]) +
    (matB[2, 1] * arrMpcU[1, 1]) +
    (matB[2, 2] * arrMpcU[1, 2]) +
    (matB[2, 3] * arrMpcU[1, 3]) +
    (matB[2, 4] * arrMpcU[1, 4]);
arrMpcX[2, 3] :=
    (matA[3, 1] * arrMpcX[1, 1]) +
    (matA[3, 2] * arrMpcX[1, 2]) +
    (matA[3, 3] * arrMpcX[1, 3]) +
    (matA[3, 4] * arrMpcX[1, 4]) +
    (matA[3, 5] * arrMpcX[1, 5]) +
    (matA[3, 6] * arrMpcX[1, 6]) +
    (matA[3, 7] * arrMpcX[1, 7]) +
    (matA[3, 8] * arrMpcX[1, 8]) +
    (matB[3, 1] * arrMpcU[1, 1]) +
    (matB[3, 2] * arrMpcU[1, 2]) +
    (matB[3, 3] * arrMpcU[1, 3]) +
    (matB[3, 4] * arrMpcU[1, 4]);
arrMpcX[2, 4] :=
    (matA[4, 1] * arrMpcX[1, 1]) +
    (matA[4, 2] * arrMpcX[1, 2]) +
    (matA[4, 3] * arrMpcX[1, 3]) +
    (matA[4, 4] * arrMpcX[1, 4]) +
    (matA[4, 5] * arrMpcX[1, 5]) +
    (matA[4, 6] * arrMpcX[1, 6]) +
    (matA[4, 7] * arrMpcX[1, 7]) +
    (matA[4, 8] * arrMpcX[1, 8]) +
    (matB[4, 1] * arrMpcU[1, 1]) +
    (matB[4, 2] * arrMpcU[1, 2]) +
    (matB[4, 3] * arrMpcU[1, 3]) +
    (matB[4, 4] * arrMpcU[1, 4]);
arrMpcX[2, 5] :=
    (matA[5, 1] * arrMpcX[1, 1]) +
    (matA[5, 2] * arrMpcX[1, 2]) +
    (matA[5, 3] * arrMpcX[1, 3]) +
    (matA[5, 4] * arrMpcX[1, 4]) +
    (matA[5, 5] * arrMpcX[1, 5]) +
    (matA[5, 6] * arrMpcX[1, 6]) +
    (matA[5, 7] * arrMpcX[1, 7]) +
    (matA[5, 8] * arrMpcX[1, 8]) +
    (matB[5, 1] * arrMpcU[1, 1]) +
    (matB[5, 2] * arrMpcU[1, 2]) +
    (matB[5, 3] * arrMpcU[1, 3]) +
    (matB[5, 4] * arrMpcU[1, 4]);
arrMpcX[2, 6] :=
    (matA[6, 1] * arrMpcX[1, 1]) +
    (matA[6, 2] * arrMpcX[1, 2]) +
    (matA[6, 3] * arrMpcX[1, 3]) +
    (matA[6, 4] * arrMpcX[1, 4]) +
    (matA[6, 5] * arrMpcX[1, 5]) +
    (matA[6, 6] * arrMpcX[1, 6]) +
    (matA[6, 7] * arrMpcX[1, 7]) +
    (matA[6, 8] * arrMpcX[1, 8]) +
    (matB[6, 1] * arrMpcU[1, 1]) +
    (matB[6, 2] * arrMpcU[1, 2]) +
    (matB[6, 3] * arrMpcU[1, 3]) +
    (matB[6, 4] * arrMpcU[1, 4]);
arrMpcX[2, 7] :=
    (matA[7, 1] * arrMpcX[1, 1]) +
    (matA[7, 2] * arrMpcX[1, 2]) +
    (matA[7, 3] * arrMpcX[1, 3]) +
    (matA[7, 4] * arrMpcX[1, 4]) +
    (matA[7, 5] * arrMpcX[1, 5]) +
    (matA[7, 6] * arrMpcX[1, 6]) +
    (matA[7, 7] * arrMpcX[1, 7]) +
    (matA[7, 8] * arrMpcX[1, 8]) +
    (matB[7, 1] * arrMpcU[1, 1]) +
    (matB[7, 2] * arrMpcU[1, 2]) +
    (matB[7, 3] * arrMpcU[1, 3]) +
    (matB[7, 4] * arrMpcU[1, 4]);
arrMpcX[2, 8] :=
    (matA[8, 1] * arrMpcX[1, 1]) +
    (matA[8, 2] * arrMpcX[1, 2]) +
    (matA[8, 3] * arrMpcX[1, 3]) +
    (matA[8, 4] * arrMpcX[1, 4]) +
    (matA[8, 5] * arrMpcX[1, 5]) +
    (matA[8, 6] * arrMpcX[1, 6]) +
    (matA[8, 7] * arrMpcX[1, 7]) +
    (matA[8, 8] * arrMpcX[1, 8]) +
    (matB[8, 1] * arrMpcU[1, 1]) +
    (matB[8, 2] * arrMpcU[1, 2]) +
    (matB[8, 3] * arrMpcU[1, 3]) +
    (matB[8, 4] * arrMpcU[1, 4]);

(* Horizon Step k=2: Forward State Rollout arrMpcX[3, i] = A*x[2] + B*u[2] *)
arrMpcX[3, 1] :=
    (matA[1, 1] * arrMpcX[2, 1]) +
    (matA[1, 2] * arrMpcX[2, 2]) +
    (matA[1, 3] * arrMpcX[2, 3]) +
    (matA[1, 4] * arrMpcX[2, 4]) +
    (matA[1, 5] * arrMpcX[2, 5]) +
    (matA[1, 6] * arrMpcX[2, 6]) +
    (matA[1, 7] * arrMpcX[2, 7]) +
    (matA[1, 8] * arrMpcX[2, 8]) +
    (matB[1, 1] * arrMpcU[2, 1]) +
    (matB[1, 2] * arrMpcU[2, 2]) +
    (matB[1, 3] * arrMpcU[2, 3]) +
    (matB[1, 4] * arrMpcU[2, 4]);
arrMpcX[3, 2] :=
    (matA[2, 1] * arrMpcX[2, 1]) +
    (matA[2, 2] * arrMpcX[2, 2]) +
    (matA[2, 3] * arrMpcX[2, 3]) +
    (matA[2, 4] * arrMpcX[2, 4]) +
    (matA[2, 5] * arrMpcX[2, 5]) +
    (matA[2, 6] * arrMpcX[2, 6]) +
    (matA[2, 7] * arrMpcX[2, 7]) +
    (matA[2, 8] * arrMpcX[2, 8]) +
    (matB[2, 1] * arrMpcU[2, 1]) +
    (matB[2, 2] * arrMpcU[2, 2]) +
    (matB[2, 3] * arrMpcU[2, 3]) +
    (matB[2, 4] * arrMpcU[2, 4]);
arrMpcX[3, 3] :=
    (matA[3, 1] * arrMpcX[2, 1]) +
    (matA[3, 2] * arrMpcX[2, 2]) +
    (matA[3, 3] * arrMpcX[2, 3]) +
    (matA[3, 4] * arrMpcX[2, 4]) +
    (matA[3, 5] * arrMpcX[2, 5]) +
    (matA[3, 6] * arrMpcX[2, 6]) +
    (matA[3, 7] * arrMpcX[2, 7]) +
    (matA[3, 8] * arrMpcX[2, 8]) +
    (matB[3, 1] * arrMpcU[2, 1]) +
    (matB[3, 2] * arrMpcU[2, 2]) +
    (matB[3, 3] * arrMpcU[2, 3]) +
    (matB[3, 4] * arrMpcU[2, 4]);
arrMpcX[3, 4] :=
    (matA[4, 1] * arrMpcX[2, 1]) +
    (matA[4, 2] * arrMpcX[2, 2]) +
    (matA[4, 3] * arrMpcX[2, 3]) +
    (matA[4, 4] * arrMpcX[2, 4]) +
    (matA[4, 5] * arrMpcX[2, 5]) +
    (matA[4, 6] * arrMpcX[2, 6]) +
    (matA[4, 7] * arrMpcX[2, 7]) +
    (matA[4, 8] * arrMpcX[2, 8]) +
    (matB[4, 1] * arrMpcU[2, 1]) +
    (matB[4, 2] * arrMpcU[2, 2]) +
    (matB[4, 3] * arrMpcU[2, 3]) +
    (matB[4, 4] * arrMpcU[2, 4]);
arrMpcX[3, 5] :=
    (matA[5, 1] * arrMpcX[2, 1]) +
    (matA[5, 2] * arrMpcX[2, 2]) +
    (matA[5, 3] * arrMpcX[2, 3]) +
    (matA[5, 4] * arrMpcX[2, 4]) +
    (matA[5, 5] * arrMpcX[2, 5]) +
    (matA[5, 6] * arrMpcX[2, 6]) +
    (matA[5, 7] * arrMpcX[2, 7]) +
    (matA[5, 8] * arrMpcX[2, 8]) +
    (matB[5, 1] * arrMpcU[2, 1]) +
    (matB[5, 2] * arrMpcU[2, 2]) +
    (matB[5, 3] * arrMpcU[2, 3]) +
    (matB[5, 4] * arrMpcU[2, 4]);
arrMpcX[3, 6] :=
    (matA[6, 1] * arrMpcX[2, 1]) +
    (matA[6, 2] * arrMpcX[2, 2]) +
    (matA[6, 3] * arrMpcX[2, 3]) +
    (matA[6, 4] * arrMpcX[2, 4]) +
    (matA[6, 5] * arrMpcX[2, 5]) +
    (matA[6, 6] * arrMpcX[2, 6]) +
    (matA[6, 7] * arrMpcX[2, 7]) +
    (matA[6, 8] * arrMpcX[2, 8]) +
    (matB[6, 1] * arrMpcU[2, 1]) +
    (matB[6, 2] * arrMpcU[2, 2]) +
    (matB[6, 3] * arrMpcU[2, 3]) +
    (matB[6, 4] * arrMpcU[2, 4]);
arrMpcX[3, 7] :=
    (matA[7, 1] * arrMpcX[2, 1]) +
    (matA[7, 2] * arrMpcX[2, 2]) +
    (matA[7, 3] * arrMpcX[2, 3]) +
    (matA[7, 4] * arrMpcX[2, 4]) +
    (matA[7, 5] * arrMpcX[2, 5]) +
    (matA[7, 6] * arrMpcX[2, 6]) +
    (matA[7, 7] * arrMpcX[2, 7]) +
    (matA[7, 8] * arrMpcX[2, 8]) +
    (matB[7, 1] * arrMpcU[2, 1]) +
    (matB[7, 2] * arrMpcU[2, 2]) +
    (matB[7, 3] * arrMpcU[2, 3]) +
    (matB[7, 4] * arrMpcU[2, 4]);
arrMpcX[3, 8] :=
    (matA[8, 1] * arrMpcX[2, 1]) +
    (matA[8, 2] * arrMpcX[2, 2]) +
    (matA[8, 3] * arrMpcX[2, 3]) +
    (matA[8, 4] * arrMpcX[2, 4]) +
    (matA[8, 5] * arrMpcX[2, 5]) +
    (matA[8, 6] * arrMpcX[2, 6]) +
    (matA[8, 7] * arrMpcX[2, 7]) +
    (matA[8, 8] * arrMpcX[2, 8]) +
    (matB[8, 1] * arrMpcU[2, 1]) +
    (matB[8, 2] * arrMpcU[2, 2]) +
    (matB[8, 3] * arrMpcU[2, 3]) +
    (matB[8, 4] * arrMpcU[2, 4]);

(* Horizon Step k=3: Forward State Rollout arrMpcX[4, i] = A*x[3] + B*u[3] *)
arrMpcX[4, 1] :=
    (matA[1, 1] * arrMpcX[3, 1]) +
    (matA[1, 2] * arrMpcX[3, 2]) +
    (matA[1, 3] * arrMpcX[3, 3]) +
    (matA[1, 4] * arrMpcX[3, 4]) +
    (matA[1, 5] * arrMpcX[3, 5]) +
    (matA[1, 6] * arrMpcX[3, 6]) +
    (matA[1, 7] * arrMpcX[3, 7]) +
    (matA[1, 8] * arrMpcX[3, 8]) +
    (matB[1, 1] * arrMpcU[3, 1]) +
    (matB[1, 2] * arrMpcU[3, 2]) +
    (matB[1, 3] * arrMpcU[3, 3]) +
    (matB[1, 4] * arrMpcU[3, 4]);
arrMpcX[4, 2] :=
    (matA[2, 1] * arrMpcX[3, 1]) +
    (matA[2, 2] * arrMpcX[3, 2]) +
    (matA[2, 3] * arrMpcX[3, 3]) +
    (matA[2, 4] * arrMpcX[3, 4]) +
    (matA[2, 5] * arrMpcX[3, 5]) +
    (matA[2, 6] * arrMpcX[3, 6]) +
    (matA[2, 7] * arrMpcX[3, 7]) +
    (matA[2, 8] * arrMpcX[3, 8]) +
    (matB[2, 1] * arrMpcU[3, 1]) +
    (matB[2, 2] * arrMpcU[3, 2]) +
    (matB[2, 3] * arrMpcU[3, 3]) +
    (matB[2, 4] * arrMpcU[3, 4]);
arrMpcX[4, 3] :=
    (matA[3, 1] * arrMpcX[3, 1]) +
    (matA[3, 2] * arrMpcX[3, 2]) +
    (matA[3, 3] * arrMpcX[3, 3]) +
    (matA[3, 4] * arrMpcX[3, 4]) +
    (matA[3, 5] * arrMpcX[3, 5]) +
    (matA[3, 6] * arrMpcX[3, 6]) +
    (matA[3, 7] * arrMpcX[3, 7]) +
    (matA[3, 8] * arrMpcX[3, 8]) +
    (matB[3, 1] * arrMpcU[3, 1]) +
    (matB[3, 2] * arrMpcU[3, 2]) +
    (matB[3, 3] * arrMpcU[3, 3]) +
    (matB[3, 4] * arrMpcU[3, 4]);
arrMpcX[4, 4] :=
    (matA[4, 1] * arrMpcX[3, 1]) +
    (matA[4, 2] * arrMpcX[3, 2]) +
    (matA[4, 3] * arrMpcX[3, 3]) +
    (matA[4, 4] * arrMpcX[3, 4]) +
    (matA[4, 5] * arrMpcX[3, 5]) +
    (matA[4, 6] * arrMpcX[3, 6]) +
    (matA[4, 7] * arrMpcX[3, 7]) +
    (matA[4, 8] * arrMpcX[3, 8]) +
    (matB[4, 1] * arrMpcU[3, 1]) +
    (matB[4, 2] * arrMpcU[3, 2]) +
    (matB[4, 3] * arrMpcU[3, 3]) +
    (matB[4, 4] * arrMpcU[3, 4]);
arrMpcX[4, 5] :=
    (matA[5, 1] * arrMpcX[3, 1]) +
    (matA[5, 2] * arrMpcX[3, 2]) +
    (matA[5, 3] * arrMpcX[3, 3]) +
    (matA[5, 4] * arrMpcX[3, 4]) +
    (matA[5, 5] * arrMpcX[3, 5]) +
    (matA[5, 6] * arrMpcX[3, 6]) +
    (matA[5, 7] * arrMpcX[3, 7]) +
    (matA[5, 8] * arrMpcX[3, 8]) +
    (matB[5, 1] * arrMpcU[3, 1]) +
    (matB[5, 2] * arrMpcU[3, 2]) +
    (matB[5, 3] * arrMpcU[3, 3]) +
    (matB[5, 4] * arrMpcU[3, 4]);
arrMpcX[4, 6] :=
    (matA[6, 1] * arrMpcX[3, 1]) +
    (matA[6, 2] * arrMpcX[3, 2]) +
    (matA[6, 3] * arrMpcX[3, 3]) +
    (matA[6, 4] * arrMpcX[3, 4]) +
    (matA[6, 5] * arrMpcX[3, 5]) +
    (matA[6, 6] * arrMpcX[3, 6]) +
    (matA[6, 7] * arrMpcX[3, 7]) +
    (matA[6, 8] * arrMpcX[3, 8]) +
    (matB[6, 1] * arrMpcU[3, 1]) +
    (matB[6, 2] * arrMpcU[3, 2]) +
    (matB[6, 3] * arrMpcU[3, 3]) +
    (matB[6, 4] * arrMpcU[3, 4]);
arrMpcX[4, 7] :=
    (matA[7, 1] * arrMpcX[3, 1]) +
    (matA[7, 2] * arrMpcX[3, 2]) +
    (matA[7, 3] * arrMpcX[3, 3]) +
    (matA[7, 4] * arrMpcX[3, 4]) +
    (matA[7, 5] * arrMpcX[3, 5]) +
    (matA[7, 6] * arrMpcX[3, 6]) +
    (matA[7, 7] * arrMpcX[3, 7]) +
    (matA[7, 8] * arrMpcX[3, 8]) +
    (matB[7, 1] * arrMpcU[3, 1]) +
    (matB[7, 2] * arrMpcU[3, 2]) +
    (matB[7, 3] * arrMpcU[3, 3]) +
    (matB[7, 4] * arrMpcU[3, 4]);
arrMpcX[4, 8] :=
    (matA[8, 1] * arrMpcX[3, 1]) +
    (matA[8, 2] * arrMpcX[3, 2]) +
    (matA[8, 3] * arrMpcX[3, 3]) +
    (matA[8, 4] * arrMpcX[3, 4]) +
    (matA[8, 5] * arrMpcX[3, 5]) +
    (matA[8, 6] * arrMpcX[3, 6]) +
    (matA[8, 7] * arrMpcX[3, 7]) +
    (matA[8, 8] * arrMpcX[3, 8]) +
    (matB[8, 1] * arrMpcU[3, 1]) +
    (matB[8, 2] * arrMpcU[3, 2]) +
    (matB[8, 3] * arrMpcU[3, 3]) +
    (matB[8, 4] * arrMpcU[3, 4]);

(* Horizon Step k=4: Forward State Rollout arrMpcX[5, i] = A*x[4] + B*u[4] *)
arrMpcX[5, 1] :=
    (matA[1, 1] * arrMpcX[4, 1]) +
    (matA[1, 2] * arrMpcX[4, 2]) +
    (matA[1, 3] * arrMpcX[4, 3]) +
    (matA[1, 4] * arrMpcX[4, 4]) +
    (matA[1, 5] * arrMpcX[4, 5]) +
    (matA[1, 6] * arrMpcX[4, 6]) +
    (matA[1, 7] * arrMpcX[4, 7]) +
    (matA[1, 8] * arrMpcX[4, 8]) +
    (matB[1, 1] * arrMpcU[4, 1]) +
    (matB[1, 2] * arrMpcU[4, 2]) +
    (matB[1, 3] * arrMpcU[4, 3]) +
    (matB[1, 4] * arrMpcU[4, 4]);
arrMpcX[5, 2] :=
    (matA[2, 1] * arrMpcX[4, 1]) +
    (matA[2, 2] * arrMpcX[4, 2]) +
    (matA[2, 3] * arrMpcX[4, 3]) +
    (matA[2, 4] * arrMpcX[4, 4]) +
    (matA[2, 5] * arrMpcX[4, 5]) +
    (matA[2, 6] * arrMpcX[4, 6]) +
    (matA[2, 7] * arrMpcX[4, 7]) +
    (matA[2, 8] * arrMpcX[4, 8]) +
    (matB[2, 1] * arrMpcU[4, 1]) +
    (matB[2, 2] * arrMpcU[4, 2]) +
    (matB[2, 3] * arrMpcU[4, 3]) +
    (matB[2, 4] * arrMpcU[4, 4]);
arrMpcX[5, 3] :=
    (matA[3, 1] * arrMpcX[4, 1]) +
    (matA[3, 2] * arrMpcX[4, 2]) +
    (matA[3, 3] * arrMpcX[4, 3]) +
    (matA[3, 4] * arrMpcX[4, 4]) +
    (matA[3, 5] * arrMpcX[4, 5]) +
    (matA[3, 6] * arrMpcX[4, 6]) +
    (matA[3, 7] * arrMpcX[4, 7]) +
    (matA[3, 8] * arrMpcX[4, 8]) +
    (matB[3, 1] * arrMpcU[4, 1]) +
    (matB[3, 2] * arrMpcU[4, 2]) +
    (matB[3, 3] * arrMpcU[4, 3]) +
    (matB[3, 4] * arrMpcU[4, 4]);
arrMpcX[5, 4] :=
    (matA[4, 1] * arrMpcX[4, 1]) +
    (matA[4, 2] * arrMpcX[4, 2]) +
    (matA[4, 3] * arrMpcX[4, 3]) +
    (matA[4, 4] * arrMpcX[4, 4]) +
    (matA[4, 5] * arrMpcX[4, 5]) +
    (matA[4, 6] * arrMpcX[4, 6]) +
    (matA[4, 7] * arrMpcX[4, 7]) +
    (matA[4, 8] * arrMpcX[4, 8]) +
    (matB[4, 1] * arrMpcU[4, 1]) +
    (matB[4, 2] * arrMpcU[4, 2]) +
    (matB[4, 3] * arrMpcU[4, 3]) +
    (matB[4, 4] * arrMpcU[4, 4]);
arrMpcX[5, 5] :=
    (matA[5, 1] * arrMpcX[4, 1]) +
    (matA[5, 2] * arrMpcX[4, 2]) +
    (matA[5, 3] * arrMpcX[4, 3]) +
    (matA[5, 4] * arrMpcX[4, 4]) +
    (matA[5, 5] * arrMpcX[4, 5]) +
    (matA[5, 6] * arrMpcX[4, 6]) +
    (matA[5, 7] * arrMpcX[4, 7]) +
    (matA[5, 8] * arrMpcX[4, 8]) +
    (matB[5, 1] * arrMpcU[4, 1]) +
    (matB[5, 2] * arrMpcU[4, 2]) +
    (matB[5, 3] * arrMpcU[4, 3]) +
    (matB[5, 4] * arrMpcU[4, 4]);
arrMpcX[5, 6] :=
    (matA[6, 1] * arrMpcX[4, 1]) +
    (matA[6, 2] * arrMpcX[4, 2]) +
    (matA[6, 3] * arrMpcX[4, 3]) +
    (matA[6, 4] * arrMpcX[4, 4]) +
    (matA[6, 5] * arrMpcX[4, 5]) +
    (matA[6, 6] * arrMpcX[4, 6]) +
    (matA[6, 7] * arrMpcX[4, 7]) +
    (matA[6, 8] * arrMpcX[4, 8]) +
    (matB[6, 1] * arrMpcU[4, 1]) +
    (matB[6, 2] * arrMpcU[4, 2]) +
    (matB[6, 3] * arrMpcU[4, 3]) +
    (matB[6, 4] * arrMpcU[4, 4]);
arrMpcX[5, 7] :=
    (matA[7, 1] * arrMpcX[4, 1]) +
    (matA[7, 2] * arrMpcX[4, 2]) +
    (matA[7, 3] * arrMpcX[4, 3]) +
    (matA[7, 4] * arrMpcX[4, 4]) +
    (matA[7, 5] * arrMpcX[4, 5]) +
    (matA[7, 6] * arrMpcX[4, 6]) +
    (matA[7, 7] * arrMpcX[4, 7]) +
    (matA[7, 8] * arrMpcX[4, 8]) +
    (matB[7, 1] * arrMpcU[4, 1]) +
    (matB[7, 2] * arrMpcU[4, 2]) +
    (matB[7, 3] * arrMpcU[4, 3]) +
    (matB[7, 4] * arrMpcU[4, 4]);
arrMpcX[5, 8] :=
    (matA[8, 1] * arrMpcX[4, 1]) +
    (matA[8, 2] * arrMpcX[4, 2]) +
    (matA[8, 3] * arrMpcX[4, 3]) +
    (matA[8, 4] * arrMpcX[4, 4]) +
    (matA[8, 5] * arrMpcX[4, 5]) +
    (matA[8, 6] * arrMpcX[4, 6]) +
    (matA[8, 7] * arrMpcX[4, 7]) +
    (matA[8, 8] * arrMpcX[4, 8]) +
    (matB[8, 1] * arrMpcU[4, 1]) +
    (matB[8, 2] * arrMpcU[4, 2]) +
    (matB[8, 3] * arrMpcU[4, 3]) +
    (matB[8, 4] * arrMpcU[4, 4]);

(* Horizon Step k=5: Forward State Rollout arrMpcX[6, i] = A*x[5] + B*u[5] *)
arrMpcX[6, 1] :=
    (matA[1, 1] * arrMpcX[5, 1]) +
    (matA[1, 2] * arrMpcX[5, 2]) +
    (matA[1, 3] * arrMpcX[5, 3]) +
    (matA[1, 4] * arrMpcX[5, 4]) +
    (matA[1, 5] * arrMpcX[5, 5]) +
    (matA[1, 6] * arrMpcX[5, 6]) +
    (matA[1, 7] * arrMpcX[5, 7]) +
    (matA[1, 8] * arrMpcX[5, 8]) +
    (matB[1, 1] * arrMpcU[5, 1]) +
    (matB[1, 2] * arrMpcU[5, 2]) +
    (matB[1, 3] * arrMpcU[5, 3]) +
    (matB[1, 4] * arrMpcU[5, 4]);
arrMpcX[6, 2] :=
    (matA[2, 1] * arrMpcX[5, 1]) +
    (matA[2, 2] * arrMpcX[5, 2]) +
    (matA[2, 3] * arrMpcX[5, 3]) +
    (matA[2, 4] * arrMpcX[5, 4]) +
    (matA[2, 5] * arrMpcX[5, 5]) +
    (matA[2, 6] * arrMpcX[5, 6]) +
    (matA[2, 7] * arrMpcX[5, 7]) +
    (matA[2, 8] * arrMpcX[5, 8]) +
    (matB[2, 1] * arrMpcU[5, 1]) +
    (matB[2, 2] * arrMpcU[5, 2]) +
    (matB[2, 3] * arrMpcU[5, 3]) +
    (matB[2, 4] * arrMpcU[5, 4]);
arrMpcX[6, 3] :=
    (matA[3, 1] * arrMpcX[5, 1]) +
    (matA[3, 2] * arrMpcX[5, 2]) +
    (matA[3, 3] * arrMpcX[5, 3]) +
    (matA[3, 4] * arrMpcX[5, 4]) +
    (matA[3, 5] * arrMpcX[5, 5]) +
    (matA[3, 6] * arrMpcX[5, 6]) +
    (matA[3, 7] * arrMpcX[5, 7]) +
    (matA[3, 8] * arrMpcX[5, 8]) +
    (matB[3, 1] * arrMpcU[5, 1]) +
    (matB[3, 2] * arrMpcU[5, 2]) +
    (matB[3, 3] * arrMpcU[5, 3]) +
    (matB[3, 4] * arrMpcU[5, 4]);
arrMpcX[6, 4] :=
    (matA[4, 1] * arrMpcX[5, 1]) +
    (matA[4, 2] * arrMpcX[5, 2]) +
    (matA[4, 3] * arrMpcX[5, 3]) +
    (matA[4, 4] * arrMpcX[5, 4]) +
    (matA[4, 5] * arrMpcX[5, 5]) +
    (matA[4, 6] * arrMpcX[5, 6]) +
    (matA[4, 7] * arrMpcX[5, 7]) +
    (matA[4, 8] * arrMpcX[5, 8]) +
    (matB[4, 1] * arrMpcU[5, 1]) +
    (matB[4, 2] * arrMpcU[5, 2]) +
    (matB[4, 3] * arrMpcU[5, 3]) +
    (matB[4, 4] * arrMpcU[5, 4]);
arrMpcX[6, 5] :=
    (matA[5, 1] * arrMpcX[5, 1]) +
    (matA[5, 2] * arrMpcX[5, 2]) +
    (matA[5, 3] * arrMpcX[5, 3]) +
    (matA[5, 4] * arrMpcX[5, 4]) +
    (matA[5, 5] * arrMpcX[5, 5]) +
    (matA[5, 6] * arrMpcX[5, 6]) +
    (matA[5, 7] * arrMpcX[5, 7]) +
    (matA[5, 8] * arrMpcX[5, 8]) +
    (matB[5, 1] * arrMpcU[5, 1]) +
    (matB[5, 2] * arrMpcU[5, 2]) +
    (matB[5, 3] * arrMpcU[5, 3]) +
    (matB[5, 4] * arrMpcU[5, 4]);
arrMpcX[6, 6] :=
    (matA[6, 1] * arrMpcX[5, 1]) +
    (matA[6, 2] * arrMpcX[5, 2]) +
    (matA[6, 3] * arrMpcX[5, 3]) +
    (matA[6, 4] * arrMpcX[5, 4]) +
    (matA[6, 5] * arrMpcX[5, 5]) +
    (matA[6, 6] * arrMpcX[5, 6]) +
    (matA[6, 7] * arrMpcX[5, 7]) +
    (matA[6, 8] * arrMpcX[5, 8]) +
    (matB[6, 1] * arrMpcU[5, 1]) +
    (matB[6, 2] * arrMpcU[5, 2]) +
    (matB[6, 3] * arrMpcU[5, 3]) +
    (matB[6, 4] * arrMpcU[5, 4]);
arrMpcX[6, 7] :=
    (matA[7, 1] * arrMpcX[5, 1]) +
    (matA[7, 2] * arrMpcX[5, 2]) +
    (matA[7, 3] * arrMpcX[5, 3]) +
    (matA[7, 4] * arrMpcX[5, 4]) +
    (matA[7, 5] * arrMpcX[5, 5]) +
    (matA[7, 6] * arrMpcX[5, 6]) +
    (matA[7, 7] * arrMpcX[5, 7]) +
    (matA[7, 8] * arrMpcX[5, 8]) +
    (matB[7, 1] * arrMpcU[5, 1]) +
    (matB[7, 2] * arrMpcU[5, 2]) +
    (matB[7, 3] * arrMpcU[5, 3]) +
    (matB[7, 4] * arrMpcU[5, 4]);
arrMpcX[6, 8] :=
    (matA[8, 1] * arrMpcX[5, 1]) +
    (matA[8, 2] * arrMpcX[5, 2]) +
    (matA[8, 3] * arrMpcX[5, 3]) +
    (matA[8, 4] * arrMpcX[5, 4]) +
    (matA[8, 5] * arrMpcX[5, 5]) +
    (matA[8, 6] * arrMpcX[5, 6]) +
    (matA[8, 7] * arrMpcX[5, 7]) +
    (matA[8, 8] * arrMpcX[5, 8]) +
    (matB[8, 1] * arrMpcU[5, 1]) +
    (matB[8, 2] * arrMpcU[5, 2]) +
    (matB[8, 3] * arrMpcU[5, 3]) +
    (matB[8, 4] * arrMpcU[5, 4]);

(* Horizon Step k=6: Forward State Rollout arrMpcX[7, i] = A*x[6] + B*u[6] *)
arrMpcX[7, 1] :=
    (matA[1, 1] * arrMpcX[6, 1]) +
    (matA[1, 2] * arrMpcX[6, 2]) +
    (matA[1, 3] * arrMpcX[6, 3]) +
    (matA[1, 4] * arrMpcX[6, 4]) +
    (matA[1, 5] * arrMpcX[6, 5]) +
    (matA[1, 6] * arrMpcX[6, 6]) +
    (matA[1, 7] * arrMpcX[6, 7]) +
    (matA[1, 8] * arrMpcX[6, 8]) +
    (matB[1, 1] * arrMpcU[6, 1]) +
    (matB[1, 2] * arrMpcU[6, 2]) +
    (matB[1, 3] * arrMpcU[6, 3]) +
    (matB[1, 4] * arrMpcU[6, 4]);
arrMpcX[7, 2] :=
    (matA[2, 1] * arrMpcX[6, 1]) +
    (matA[2, 2] * arrMpcX[6, 2]) +
    (matA[2, 3] * arrMpcX[6, 3]) +
    (matA[2, 4] * arrMpcX[6, 4]) +
    (matA[2, 5] * arrMpcX[6, 5]) +
    (matA[2, 6] * arrMpcX[6, 6]) +
    (matA[2, 7] * arrMpcX[6, 7]) +
    (matA[2, 8] * arrMpcX[6, 8]) +
    (matB[2, 1] * arrMpcU[6, 1]) +
    (matB[2, 2] * arrMpcU[6, 2]) +
    (matB[2, 3] * arrMpcU[6, 3]) +
    (matB[2, 4] * arrMpcU[6, 4]);
arrMpcX[7, 3] :=
    (matA[3, 1] * arrMpcX[6, 1]) +
    (matA[3, 2] * arrMpcX[6, 2]) +
    (matA[3, 3] * arrMpcX[6, 3]) +
    (matA[3, 4] * arrMpcX[6, 4]) +
    (matA[3, 5] * arrMpcX[6, 5]) +
    (matA[3, 6] * arrMpcX[6, 6]) +
    (matA[3, 7] * arrMpcX[6, 7]) +
    (matA[3, 8] * arrMpcX[6, 8]) +
    (matB[3, 1] * arrMpcU[6, 1]) +
    (matB[3, 2] * arrMpcU[6, 2]) +
    (matB[3, 3] * arrMpcU[6, 3]) +
    (matB[3, 4] * arrMpcU[6, 4]);
arrMpcX[7, 4] :=
    (matA[4, 1] * arrMpcX[6, 1]) +
    (matA[4, 2] * arrMpcX[6, 2]) +
    (matA[4, 3] * arrMpcX[6, 3]) +
    (matA[4, 4] * arrMpcX[6, 4]) +
    (matA[4, 5] * arrMpcX[6, 5]) +
    (matA[4, 6] * arrMpcX[6, 6]) +
    (matA[4, 7] * arrMpcX[6, 7]) +
    (matA[4, 8] * arrMpcX[6, 8]) +
    (matB[4, 1] * arrMpcU[6, 1]) +
    (matB[4, 2] * arrMpcU[6, 2]) +
    (matB[4, 3] * arrMpcU[6, 3]) +
    (matB[4, 4] * arrMpcU[6, 4]);
arrMpcX[7, 5] :=
    (matA[5, 1] * arrMpcX[6, 1]) +
    (matA[5, 2] * arrMpcX[6, 2]) +
    (matA[5, 3] * arrMpcX[6, 3]) +
    (matA[5, 4] * arrMpcX[6, 4]) +
    (matA[5, 5] * arrMpcX[6, 5]) +
    (matA[5, 6] * arrMpcX[6, 6]) +
    (matA[5, 7] * arrMpcX[6, 7]) +
    (matA[5, 8] * arrMpcX[6, 8]) +
    (matB[5, 1] * arrMpcU[6, 1]) +
    (matB[5, 2] * arrMpcU[6, 2]) +
    (matB[5, 3] * arrMpcU[6, 3]) +
    (matB[5, 4] * arrMpcU[6, 4]);
arrMpcX[7, 6] :=
    (matA[6, 1] * arrMpcX[6, 1]) +
    (matA[6, 2] * arrMpcX[6, 2]) +
    (matA[6, 3] * arrMpcX[6, 3]) +
    (matA[6, 4] * arrMpcX[6, 4]) +
    (matA[6, 5] * arrMpcX[6, 5]) +
    (matA[6, 6] * arrMpcX[6, 6]) +
    (matA[6, 7] * arrMpcX[6, 7]) +
    (matA[6, 8] * arrMpcX[6, 8]) +
    (matB[6, 1] * arrMpcU[6, 1]) +
    (matB[6, 2] * arrMpcU[6, 2]) +
    (matB[6, 3] * arrMpcU[6, 3]) +
    (matB[6, 4] * arrMpcU[6, 4]);
arrMpcX[7, 7] :=
    (matA[7, 1] * arrMpcX[6, 1]) +
    (matA[7, 2] * arrMpcX[6, 2]) +
    (matA[7, 3] * arrMpcX[6, 3]) +
    (matA[7, 4] * arrMpcX[6, 4]) +
    (matA[7, 5] * arrMpcX[6, 5]) +
    (matA[7, 6] * arrMpcX[6, 6]) +
    (matA[7, 7] * arrMpcX[6, 7]) +
    (matA[7, 8] * arrMpcX[6, 8]) +
    (matB[7, 1] * arrMpcU[6, 1]) +
    (matB[7, 2] * arrMpcU[6, 2]) +
    (matB[7, 3] * arrMpcU[6, 3]) +
    (matB[7, 4] * arrMpcU[6, 4]);
arrMpcX[7, 8] :=
    (matA[8, 1] * arrMpcX[6, 1]) +
    (matA[8, 2] * arrMpcX[6, 2]) +
    (matA[8, 3] * arrMpcX[6, 3]) +
    (matA[8, 4] * arrMpcX[6, 4]) +
    (matA[8, 5] * arrMpcX[6, 5]) +
    (matA[8, 6] * arrMpcX[6, 6]) +
    (matA[8, 7] * arrMpcX[6, 7]) +
    (matA[8, 8] * arrMpcX[6, 8]) +
    (matB[8, 1] * arrMpcU[6, 1]) +
    (matB[8, 2] * arrMpcU[6, 2]) +
    (matB[8, 3] * arrMpcU[6, 3]) +
    (matB[8, 4] * arrMpcU[6, 4]);

(* Horizon Step k=7: Forward State Rollout arrMpcX[8, i] = A*x[7] + B*u[7] *)
arrMpcX[8, 1] :=
    (matA[1, 1] * arrMpcX[7, 1]) +
    (matA[1, 2] * arrMpcX[7, 2]) +
    (matA[1, 3] * arrMpcX[7, 3]) +
    (matA[1, 4] * arrMpcX[7, 4]) +
    (matA[1, 5] * arrMpcX[7, 5]) +
    (matA[1, 6] * arrMpcX[7, 6]) +
    (matA[1, 7] * arrMpcX[7, 7]) +
    (matA[1, 8] * arrMpcX[7, 8]) +
    (matB[1, 1] * arrMpcU[7, 1]) +
    (matB[1, 2] * arrMpcU[7, 2]) +
    (matB[1, 3] * arrMpcU[7, 3]) +
    (matB[1, 4] * arrMpcU[7, 4]);
arrMpcX[8, 2] :=
    (matA[2, 1] * arrMpcX[7, 1]) +
    (matA[2, 2] * arrMpcX[7, 2]) +
    (matA[2, 3] * arrMpcX[7, 3]) +
    (matA[2, 4] * arrMpcX[7, 4]) +
    (matA[2, 5] * arrMpcX[7, 5]) +
    (matA[2, 6] * arrMpcX[7, 6]) +
    (matA[2, 7] * arrMpcX[7, 7]) +
    (matA[2, 8] * arrMpcX[7, 8]) +
    (matB[2, 1] * arrMpcU[7, 1]) +
    (matB[2, 2] * arrMpcU[7, 2]) +
    (matB[2, 3] * arrMpcU[7, 3]) +
    (matB[2, 4] * arrMpcU[7, 4]);
arrMpcX[8, 3] :=
    (matA[3, 1] * arrMpcX[7, 1]) +
    (matA[3, 2] * arrMpcX[7, 2]) +
    (matA[3, 3] * arrMpcX[7, 3]) +
    (matA[3, 4] * arrMpcX[7, 4]) +
    (matA[3, 5] * arrMpcX[7, 5]) +
    (matA[3, 6] * arrMpcX[7, 6]) +
    (matA[3, 7] * arrMpcX[7, 7]) +
    (matA[3, 8] * arrMpcX[7, 8]) +
    (matB[3, 1] * arrMpcU[7, 1]) +
    (matB[3, 2] * arrMpcU[7, 2]) +
    (matB[3, 3] * arrMpcU[7, 3]) +
    (matB[3, 4] * arrMpcU[7, 4]);
arrMpcX[8, 4] :=
    (matA[4, 1] * arrMpcX[7, 1]) +
    (matA[4, 2] * arrMpcX[7, 2]) +
    (matA[4, 3] * arrMpcX[7, 3]) +
    (matA[4, 4] * arrMpcX[7, 4]) +
    (matA[4, 5] * arrMpcX[7, 5]) +
    (matA[4, 6] * arrMpcX[7, 6]) +
    (matA[4, 7] * arrMpcX[7, 7]) +
    (matA[4, 8] * arrMpcX[7, 8]) +
    (matB[4, 1] * arrMpcU[7, 1]) +
    (matB[4, 2] * arrMpcU[7, 2]) +
    (matB[4, 3] * arrMpcU[7, 3]) +
    (matB[4, 4] * arrMpcU[7, 4]);
arrMpcX[8, 5] :=
    (matA[5, 1] * arrMpcX[7, 1]) +
    (matA[5, 2] * arrMpcX[7, 2]) +
    (matA[5, 3] * arrMpcX[7, 3]) +
    (matA[5, 4] * arrMpcX[7, 4]) +
    (matA[5, 5] * arrMpcX[7, 5]) +
    (matA[5, 6] * arrMpcX[7, 6]) +
    (matA[5, 7] * arrMpcX[7, 7]) +
    (matA[5, 8] * arrMpcX[7, 8]) +
    (matB[5, 1] * arrMpcU[7, 1]) +
    (matB[5, 2] * arrMpcU[7, 2]) +
    (matB[5, 3] * arrMpcU[7, 3]) +
    (matB[5, 4] * arrMpcU[7, 4]);
arrMpcX[8, 6] :=
    (matA[6, 1] * arrMpcX[7, 1]) +
    (matA[6, 2] * arrMpcX[7, 2]) +
    (matA[6, 3] * arrMpcX[7, 3]) +
    (matA[6, 4] * arrMpcX[7, 4]) +
    (matA[6, 5] * arrMpcX[7, 5]) +
    (matA[6, 6] * arrMpcX[7, 6]) +
    (matA[6, 7] * arrMpcX[7, 7]) +
    (matA[6, 8] * arrMpcX[7, 8]) +
    (matB[6, 1] * arrMpcU[7, 1]) +
    (matB[6, 2] * arrMpcU[7, 2]) +
    (matB[6, 3] * arrMpcU[7, 3]) +
    (matB[6, 4] * arrMpcU[7, 4]);
arrMpcX[8, 7] :=
    (matA[7, 1] * arrMpcX[7, 1]) +
    (matA[7, 2] * arrMpcX[7, 2]) +
    (matA[7, 3] * arrMpcX[7, 3]) +
    (matA[7, 4] * arrMpcX[7, 4]) +
    (matA[7, 5] * arrMpcX[7, 5]) +
    (matA[7, 6] * arrMpcX[7, 6]) +
    (matA[7, 7] * arrMpcX[7, 7]) +
    (matA[7, 8] * arrMpcX[7, 8]) +
    (matB[7, 1] * arrMpcU[7, 1]) +
    (matB[7, 2] * arrMpcU[7, 2]) +
    (matB[7, 3] * arrMpcU[7, 3]) +
    (matB[7, 4] * arrMpcU[7, 4]);
arrMpcX[8, 8] :=
    (matA[8, 1] * arrMpcX[7, 1]) +
    (matA[8, 2] * arrMpcX[7, 2]) +
    (matA[8, 3] * arrMpcX[7, 3]) +
    (matA[8, 4] * arrMpcX[7, 4]) +
    (matA[8, 5] * arrMpcX[7, 5]) +
    (matA[8, 6] * arrMpcX[7, 6]) +
    (matA[8, 7] * arrMpcX[7, 7]) +
    (matA[8, 8] * arrMpcX[7, 8]) +
    (matB[8, 1] * arrMpcU[7, 1]) +
    (matB[8, 2] * arrMpcU[7, 2]) +
    (matB[8, 3] * arrMpcU[7, 3]) +
    (matB[8, 4] * arrMpcU[7, 4]);

(* Iteration #1: Terminal Costate Adjoint Vector lambda[8] = P * (x[8] - x_ref) *)
arrMpcLambda[8, 1] :=
    (matP[1, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[1, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[1, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[1, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[1, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[1, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[1, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[1, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 2] :=
    (matP[2, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[2, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[2, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[2, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[2, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[2, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[2, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[2, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 3] :=
    (matP[3, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[3, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[3, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[3, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[3, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[3, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[3, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[3, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 4] :=
    (matP[4, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[4, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[4, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[4, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[4, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[4, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[4, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[4, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 5] :=
    (matP[5, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[5, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[5, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[5, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[5, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[5, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[5, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[5, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 6] :=
    (matP[6, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[6, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[6, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[6, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[6, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[6, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[6, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[6, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 7] :=
    (matP[7, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[7, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[7, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[7, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[7, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[7, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[7, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[7, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));
arrMpcLambda[8, 8] :=
    (matP[8, 1] * (arrMpcX[8, 1] - vecX_Ref[1])) +
    (matP[8, 2] * (arrMpcX[8, 2] - vecX_Ref[2])) +
    (matP[8, 3] * (arrMpcX[8, 3] - vecX_Ref[3])) +
    (matP[8, 4] * (arrMpcX[8, 4] - vecX_Ref[4])) +
    (matP[8, 5] * (arrMpcX[8, 5] - vecX_Ref[5])) +
    (matP[8, 6] * (arrMpcX[8, 6] - vecX_Ref[6])) +
    (matP[8, 7] * (arrMpcX[8, 7] - vecX_Ref[7])) +
    (matP[8, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));

(* Iteration #1: Backward Adjoint Step k=7: lambda[7] = Q*e[7] + A^T*lambda[8] *)
arrMpcLambda[7, 1] :=
    (matQ[1, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[8, 1]) +
    (matA[2, 1] * arrMpcLambda[8, 2]) +
    (matA[3, 1] * arrMpcLambda[8, 3]) +
    (matA[4, 1] * arrMpcLambda[8, 4]) +
    (matA[5, 1] * arrMpcLambda[8, 5]) +
    (matA[6, 1] * arrMpcLambda[8, 6]) +
    (matA[7, 1] * arrMpcLambda[8, 7]) +
    (matA[8, 1] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 2] :=
    (matQ[2, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[8, 1]) +
    (matA[2, 2] * arrMpcLambda[8, 2]) +
    (matA[3, 2] * arrMpcLambda[8, 3]) +
    (matA[4, 2] * arrMpcLambda[8, 4]) +
    (matA[5, 2] * arrMpcLambda[8, 5]) +
    (matA[6, 2] * arrMpcLambda[8, 6]) +
    (matA[7, 2] * arrMpcLambda[8, 7]) +
    (matA[8, 2] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 3] :=
    (matQ[3, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[8, 1]) +
    (matA[2, 3] * arrMpcLambda[8, 2]) +
    (matA[3, 3] * arrMpcLambda[8, 3]) +
    (matA[4, 3] * arrMpcLambda[8, 4]) +
    (matA[5, 3] * arrMpcLambda[8, 5]) +
    (matA[6, 3] * arrMpcLambda[8, 6]) +
    (matA[7, 3] * arrMpcLambda[8, 7]) +
    (matA[8, 3] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 4] :=
    (matQ[4, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[8, 1]) +
    (matA[2, 4] * arrMpcLambda[8, 2]) +
    (matA[3, 4] * arrMpcLambda[8, 3]) +
    (matA[4, 4] * arrMpcLambda[8, 4]) +
    (matA[5, 4] * arrMpcLambda[8, 5]) +
    (matA[6, 4] * arrMpcLambda[8, 6]) +
    (matA[7, 4] * arrMpcLambda[8, 7]) +
    (matA[8, 4] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 5] :=
    (matQ[5, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[8, 1]) +
    (matA[2, 5] * arrMpcLambda[8, 2]) +
    (matA[3, 5] * arrMpcLambda[8, 3]) +
    (matA[4, 5] * arrMpcLambda[8, 4]) +
    (matA[5, 5] * arrMpcLambda[8, 5]) +
    (matA[6, 5] * arrMpcLambda[8, 6]) +
    (matA[7, 5] * arrMpcLambda[8, 7]) +
    (matA[8, 5] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 6] :=
    (matQ[6, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[8, 1]) +
    (matA[2, 6] * arrMpcLambda[8, 2]) +
    (matA[3, 6] * arrMpcLambda[8, 3]) +
    (matA[4, 6] * arrMpcLambda[8, 4]) +
    (matA[5, 6] * arrMpcLambda[8, 5]) +
    (matA[6, 6] * arrMpcLambda[8, 6]) +
    (matA[7, 6] * arrMpcLambda[8, 7]) +
    (matA[8, 6] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 7] :=
    (matQ[7, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[8, 1]) +
    (matA[2, 7] * arrMpcLambda[8, 2]) +
    (matA[3, 7] * arrMpcLambda[8, 3]) +
    (matA[4, 7] * arrMpcLambda[8, 4]) +
    (matA[5, 7] * arrMpcLambda[8, 5]) +
    (matA[6, 7] * arrMpcLambda[8, 6]) +
    (matA[7, 7] * arrMpcLambda[8, 7]) +
    (matA[8, 7] * arrMpcLambda[8, 8]);
arrMpcLambda[7, 8] :=
    (matQ[8, 1] * (arrMpcX[7, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[7, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[7, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[7, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[7, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[7, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[7, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[7, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[8, 1]) +
    (matA[2, 8] * arrMpcLambda[8, 2]) +
    (matA[3, 8] * arrMpcLambda[8, 3]) +
    (matA[4, 8] * arrMpcLambda[8, 4]) +
    (matA[5, 8] * arrMpcLambda[8, 5]) +
    (matA[6, 8] * arrMpcLambda[8, 6]) +
    (matA[7, 8] * arrMpcLambda[8, 7]) +
    (matA[8, 8] * arrMpcLambda[8, 8]);

(* Iteration #1: Control Gradient grad_u[7] = R*u[7] + B^T*lambda[8] & Box Projection *)
arrMpcGradU[7, 1] :=
    (matR[1, 1] * arrMpcU[7, 1]) +
    (matR[1, 2] * arrMpcU[7, 2]) +
    (matR[1, 3] * arrMpcU[7, 3]) +
    (matR[1, 4] * arrMpcU[7, 4]) +
    (matB[1, 1] * arrMpcLambda[8, 1]) +
    (matB[2, 1] * arrMpcLambda[8, 2]) +
    (matB[3, 1] * arrMpcLambda[8, 3]) +
    (matB[4, 1] * arrMpcLambda[8, 4]) +
    (matB[5, 1] * arrMpcLambda[8, 5]) +
    (matB[6, 1] * arrMpcLambda[8, 6]) +
    (matB[7, 1] * arrMpcLambda[8, 7]) +
    (matB[8, 1] * arrMpcLambda[8, 8]);
arrMpcU[7, 1] := arrMpcU[7, 1] - (rMpcStepAlpha * arrMpcGradU[7, 1]);
IF arrMpcU[7, 1] < vecU_Min[1] THEN
    arrMpcU[7, 1] := vecU_Min[1];
ELSIF arrMpcU[7, 1] > vecU_Max[1] THEN
    arrMpcU[7, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[7, 2] :=
    (matR[2, 1] * arrMpcU[7, 1]) +
    (matR[2, 2] * arrMpcU[7, 2]) +
    (matR[2, 3] * arrMpcU[7, 3]) +
    (matR[2, 4] * arrMpcU[7, 4]) +
    (matB[1, 2] * arrMpcLambda[8, 1]) +
    (matB[2, 2] * arrMpcLambda[8, 2]) +
    (matB[3, 2] * arrMpcLambda[8, 3]) +
    (matB[4, 2] * arrMpcLambda[8, 4]) +
    (matB[5, 2] * arrMpcLambda[8, 5]) +
    (matB[6, 2] * arrMpcLambda[8, 6]) +
    (matB[7, 2] * arrMpcLambda[8, 7]) +
    (matB[8, 2] * arrMpcLambda[8, 8]);
arrMpcU[7, 2] := arrMpcU[7, 2] - (rMpcStepAlpha * arrMpcGradU[7, 2]);
IF arrMpcU[7, 2] < vecU_Min[2] THEN
    arrMpcU[7, 2] := vecU_Min[2];
ELSIF arrMpcU[7, 2] > vecU_Max[2] THEN
    arrMpcU[7, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[7, 3] :=
    (matR[3, 1] * arrMpcU[7, 1]) +
    (matR[3, 2] * arrMpcU[7, 2]) +
    (matR[3, 3] * arrMpcU[7, 3]) +
    (matR[3, 4] * arrMpcU[7, 4]) +
    (matB[1, 3] * arrMpcLambda[8, 1]) +
    (matB[2, 3] * arrMpcLambda[8, 2]) +
    (matB[3, 3] * arrMpcLambda[8, 3]) +
    (matB[4, 3] * arrMpcLambda[8, 4]) +
    (matB[5, 3] * arrMpcLambda[8, 5]) +
    (matB[6, 3] * arrMpcLambda[8, 6]) +
    (matB[7, 3] * arrMpcLambda[8, 7]) +
    (matB[8, 3] * arrMpcLambda[8, 8]);
arrMpcU[7, 3] := arrMpcU[7, 3] - (rMpcStepAlpha * arrMpcGradU[7, 3]);
IF arrMpcU[7, 3] < vecU_Min[3] THEN
    arrMpcU[7, 3] := vecU_Min[3];
ELSIF arrMpcU[7, 3] > vecU_Max[3] THEN
    arrMpcU[7, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[7, 4] :=
    (matR[4, 1] * arrMpcU[7, 1]) +
    (matR[4, 2] * arrMpcU[7, 2]) +
    (matR[4, 3] * arrMpcU[7, 3]) +
    (matR[4, 4] * arrMpcU[7, 4]) +
    (matB[1, 4] * arrMpcLambda[8, 1]) +
    (matB[2, 4] * arrMpcLambda[8, 2]) +
    (matB[3, 4] * arrMpcLambda[8, 3]) +
    (matB[4, 4] * arrMpcLambda[8, 4]) +
    (matB[5, 4] * arrMpcLambda[8, 5]) +
    (matB[6, 4] * arrMpcLambda[8, 6]) +
    (matB[7, 4] * arrMpcLambda[8, 7]) +
    (matB[8, 4] * arrMpcLambda[8, 8]);
arrMpcU[7, 4] := arrMpcU[7, 4] - (rMpcStepAlpha * arrMpcGradU[7, 4]);
IF arrMpcU[7, 4] < vecU_Min[4] THEN
    arrMpcU[7, 4] := vecU_Min[4];
ELSIF arrMpcU[7, 4] > vecU_Max[4] THEN
    arrMpcU[7, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=6: lambda[6] = Q*e[6] + A^T*lambda[7] *)
arrMpcLambda[6, 1] :=
    (matQ[1, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[7, 1]) +
    (matA[2, 1] * arrMpcLambda[7, 2]) +
    (matA[3, 1] * arrMpcLambda[7, 3]) +
    (matA[4, 1] * arrMpcLambda[7, 4]) +
    (matA[5, 1] * arrMpcLambda[7, 5]) +
    (matA[6, 1] * arrMpcLambda[7, 6]) +
    (matA[7, 1] * arrMpcLambda[7, 7]) +
    (matA[8, 1] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 2] :=
    (matQ[2, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[7, 1]) +
    (matA[2, 2] * arrMpcLambda[7, 2]) +
    (matA[3, 2] * arrMpcLambda[7, 3]) +
    (matA[4, 2] * arrMpcLambda[7, 4]) +
    (matA[5, 2] * arrMpcLambda[7, 5]) +
    (matA[6, 2] * arrMpcLambda[7, 6]) +
    (matA[7, 2] * arrMpcLambda[7, 7]) +
    (matA[8, 2] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 3] :=
    (matQ[3, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[7, 1]) +
    (matA[2, 3] * arrMpcLambda[7, 2]) +
    (matA[3, 3] * arrMpcLambda[7, 3]) +
    (matA[4, 3] * arrMpcLambda[7, 4]) +
    (matA[5, 3] * arrMpcLambda[7, 5]) +
    (matA[6, 3] * arrMpcLambda[7, 6]) +
    (matA[7, 3] * arrMpcLambda[7, 7]) +
    (matA[8, 3] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 4] :=
    (matQ[4, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[7, 1]) +
    (matA[2, 4] * arrMpcLambda[7, 2]) +
    (matA[3, 4] * arrMpcLambda[7, 3]) +
    (matA[4, 4] * arrMpcLambda[7, 4]) +
    (matA[5, 4] * arrMpcLambda[7, 5]) +
    (matA[6, 4] * arrMpcLambda[7, 6]) +
    (matA[7, 4] * arrMpcLambda[7, 7]) +
    (matA[8, 4] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 5] :=
    (matQ[5, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[7, 1]) +
    (matA[2, 5] * arrMpcLambda[7, 2]) +
    (matA[3, 5] * arrMpcLambda[7, 3]) +
    (matA[4, 5] * arrMpcLambda[7, 4]) +
    (matA[5, 5] * arrMpcLambda[7, 5]) +
    (matA[6, 5] * arrMpcLambda[7, 6]) +
    (matA[7, 5] * arrMpcLambda[7, 7]) +
    (matA[8, 5] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 6] :=
    (matQ[6, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[7, 1]) +
    (matA[2, 6] * arrMpcLambda[7, 2]) +
    (matA[3, 6] * arrMpcLambda[7, 3]) +
    (matA[4, 6] * arrMpcLambda[7, 4]) +
    (matA[5, 6] * arrMpcLambda[7, 5]) +
    (matA[6, 6] * arrMpcLambda[7, 6]) +
    (matA[7, 6] * arrMpcLambda[7, 7]) +
    (matA[8, 6] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 7] :=
    (matQ[7, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[7, 1]) +
    (matA[2, 7] * arrMpcLambda[7, 2]) +
    (matA[3, 7] * arrMpcLambda[7, 3]) +
    (matA[4, 7] * arrMpcLambda[7, 4]) +
    (matA[5, 7] * arrMpcLambda[7, 5]) +
    (matA[6, 7] * arrMpcLambda[7, 6]) +
    (matA[7, 7] * arrMpcLambda[7, 7]) +
    (matA[8, 7] * arrMpcLambda[7, 8]);
arrMpcLambda[6, 8] :=
    (matQ[8, 1] * (arrMpcX[6, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[6, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[6, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[6, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[6, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[6, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[6, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[6, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[7, 1]) +
    (matA[2, 8] * arrMpcLambda[7, 2]) +
    (matA[3, 8] * arrMpcLambda[7, 3]) +
    (matA[4, 8] * arrMpcLambda[7, 4]) +
    (matA[5, 8] * arrMpcLambda[7, 5]) +
    (matA[6, 8] * arrMpcLambda[7, 6]) +
    (matA[7, 8] * arrMpcLambda[7, 7]) +
    (matA[8, 8] * arrMpcLambda[7, 8]);

(* Iteration #1: Control Gradient grad_u[6] = R*u[6] + B^T*lambda[7] & Box Projection *)
arrMpcGradU[6, 1] :=
    (matR[1, 1] * arrMpcU[6, 1]) +
    (matR[1, 2] * arrMpcU[6, 2]) +
    (matR[1, 3] * arrMpcU[6, 3]) +
    (matR[1, 4] * arrMpcU[6, 4]) +
    (matB[1, 1] * arrMpcLambda[7, 1]) +
    (matB[2, 1] * arrMpcLambda[7, 2]) +
    (matB[3, 1] * arrMpcLambda[7, 3]) +
    (matB[4, 1] * arrMpcLambda[7, 4]) +
    (matB[5, 1] * arrMpcLambda[7, 5]) +
    (matB[6, 1] * arrMpcLambda[7, 6]) +
    (matB[7, 1] * arrMpcLambda[7, 7]) +
    (matB[8, 1] * arrMpcLambda[7, 8]);
arrMpcU[6, 1] := arrMpcU[6, 1] - (rMpcStepAlpha * arrMpcGradU[6, 1]);
IF arrMpcU[6, 1] < vecU_Min[1] THEN
    arrMpcU[6, 1] := vecU_Min[1];
ELSIF arrMpcU[6, 1] > vecU_Max[1] THEN
    arrMpcU[6, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[6, 2] :=
    (matR[2, 1] * arrMpcU[6, 1]) +
    (matR[2, 2] * arrMpcU[6, 2]) +
    (matR[2, 3] * arrMpcU[6, 3]) +
    (matR[2, 4] * arrMpcU[6, 4]) +
    (matB[1, 2] * arrMpcLambda[7, 1]) +
    (matB[2, 2] * arrMpcLambda[7, 2]) +
    (matB[3, 2] * arrMpcLambda[7, 3]) +
    (matB[4, 2] * arrMpcLambda[7, 4]) +
    (matB[5, 2] * arrMpcLambda[7, 5]) +
    (matB[6, 2] * arrMpcLambda[7, 6]) +
    (matB[7, 2] * arrMpcLambda[7, 7]) +
    (matB[8, 2] * arrMpcLambda[7, 8]);
arrMpcU[6, 2] := arrMpcU[6, 2] - (rMpcStepAlpha * arrMpcGradU[6, 2]);
IF arrMpcU[6, 2] < vecU_Min[2] THEN
    arrMpcU[6, 2] := vecU_Min[2];
ELSIF arrMpcU[6, 2] > vecU_Max[2] THEN
    arrMpcU[6, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[6, 3] :=
    (matR[3, 1] * arrMpcU[6, 1]) +
    (matR[3, 2] * arrMpcU[6, 2]) +
    (matR[3, 3] * arrMpcU[6, 3]) +
    (matR[3, 4] * arrMpcU[6, 4]) +
    (matB[1, 3] * arrMpcLambda[7, 1]) +
    (matB[2, 3] * arrMpcLambda[7, 2]) +
    (matB[3, 3] * arrMpcLambda[7, 3]) +
    (matB[4, 3] * arrMpcLambda[7, 4]) +
    (matB[5, 3] * arrMpcLambda[7, 5]) +
    (matB[6, 3] * arrMpcLambda[7, 6]) +
    (matB[7, 3] * arrMpcLambda[7, 7]) +
    (matB[8, 3] * arrMpcLambda[7, 8]);
arrMpcU[6, 3] := arrMpcU[6, 3] - (rMpcStepAlpha * arrMpcGradU[6, 3]);
IF arrMpcU[6, 3] < vecU_Min[3] THEN
    arrMpcU[6, 3] := vecU_Min[3];
ELSIF arrMpcU[6, 3] > vecU_Max[3] THEN
    arrMpcU[6, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[6, 4] :=
    (matR[4, 1] * arrMpcU[6, 1]) +
    (matR[4, 2] * arrMpcU[6, 2]) +
    (matR[4, 3] * arrMpcU[6, 3]) +
    (matR[4, 4] * arrMpcU[6, 4]) +
    (matB[1, 4] * arrMpcLambda[7, 1]) +
    (matB[2, 4] * arrMpcLambda[7, 2]) +
    (matB[3, 4] * arrMpcLambda[7, 3]) +
    (matB[4, 4] * arrMpcLambda[7, 4]) +
    (matB[5, 4] * arrMpcLambda[7, 5]) +
    (matB[6, 4] * arrMpcLambda[7, 6]) +
    (matB[7, 4] * arrMpcLambda[7, 7]) +
    (matB[8, 4] * arrMpcLambda[7, 8]);
arrMpcU[6, 4] := arrMpcU[6, 4] - (rMpcStepAlpha * arrMpcGradU[6, 4]);
IF arrMpcU[6, 4] < vecU_Min[4] THEN
    arrMpcU[6, 4] := vecU_Min[4];
ELSIF arrMpcU[6, 4] > vecU_Max[4] THEN
    arrMpcU[6, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=5: lambda[5] = Q*e[5] + A^T*lambda[6] *)
arrMpcLambda[5, 1] :=
    (matQ[1, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[6, 1]) +
    (matA[2, 1] * arrMpcLambda[6, 2]) +
    (matA[3, 1] * arrMpcLambda[6, 3]) +
    (matA[4, 1] * arrMpcLambda[6, 4]) +
    (matA[5, 1] * arrMpcLambda[6, 5]) +
    (matA[6, 1] * arrMpcLambda[6, 6]) +
    (matA[7, 1] * arrMpcLambda[6, 7]) +
    (matA[8, 1] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 2] :=
    (matQ[2, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[6, 1]) +
    (matA[2, 2] * arrMpcLambda[6, 2]) +
    (matA[3, 2] * arrMpcLambda[6, 3]) +
    (matA[4, 2] * arrMpcLambda[6, 4]) +
    (matA[5, 2] * arrMpcLambda[6, 5]) +
    (matA[6, 2] * arrMpcLambda[6, 6]) +
    (matA[7, 2] * arrMpcLambda[6, 7]) +
    (matA[8, 2] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 3] :=
    (matQ[3, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[6, 1]) +
    (matA[2, 3] * arrMpcLambda[6, 2]) +
    (matA[3, 3] * arrMpcLambda[6, 3]) +
    (matA[4, 3] * arrMpcLambda[6, 4]) +
    (matA[5, 3] * arrMpcLambda[6, 5]) +
    (matA[6, 3] * arrMpcLambda[6, 6]) +
    (matA[7, 3] * arrMpcLambda[6, 7]) +
    (matA[8, 3] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 4] :=
    (matQ[4, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[6, 1]) +
    (matA[2, 4] * arrMpcLambda[6, 2]) +
    (matA[3, 4] * arrMpcLambda[6, 3]) +
    (matA[4, 4] * arrMpcLambda[6, 4]) +
    (matA[5, 4] * arrMpcLambda[6, 5]) +
    (matA[6, 4] * arrMpcLambda[6, 6]) +
    (matA[7, 4] * arrMpcLambda[6, 7]) +
    (matA[8, 4] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 5] :=
    (matQ[5, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[6, 1]) +
    (matA[2, 5] * arrMpcLambda[6, 2]) +
    (matA[3, 5] * arrMpcLambda[6, 3]) +
    (matA[4, 5] * arrMpcLambda[6, 4]) +
    (matA[5, 5] * arrMpcLambda[6, 5]) +
    (matA[6, 5] * arrMpcLambda[6, 6]) +
    (matA[7, 5] * arrMpcLambda[6, 7]) +
    (matA[8, 5] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 6] :=
    (matQ[6, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[6, 1]) +
    (matA[2, 6] * arrMpcLambda[6, 2]) +
    (matA[3, 6] * arrMpcLambda[6, 3]) +
    (matA[4, 6] * arrMpcLambda[6, 4]) +
    (matA[5, 6] * arrMpcLambda[6, 5]) +
    (matA[6, 6] * arrMpcLambda[6, 6]) +
    (matA[7, 6] * arrMpcLambda[6, 7]) +
    (matA[8, 6] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 7] :=
    (matQ[7, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[6, 1]) +
    (matA[2, 7] * arrMpcLambda[6, 2]) +
    (matA[3, 7] * arrMpcLambda[6, 3]) +
    (matA[4, 7] * arrMpcLambda[6, 4]) +
    (matA[5, 7] * arrMpcLambda[6, 5]) +
    (matA[6, 7] * arrMpcLambda[6, 6]) +
    (matA[7, 7] * arrMpcLambda[6, 7]) +
    (matA[8, 7] * arrMpcLambda[6, 8]);
arrMpcLambda[5, 8] :=
    (matQ[8, 1] * (arrMpcX[5, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[5, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[5, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[5, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[5, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[5, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[5, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[5, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[6, 1]) +
    (matA[2, 8] * arrMpcLambda[6, 2]) +
    (matA[3, 8] * arrMpcLambda[6, 3]) +
    (matA[4, 8] * arrMpcLambda[6, 4]) +
    (matA[5, 8] * arrMpcLambda[6, 5]) +
    (matA[6, 8] * arrMpcLambda[6, 6]) +
    (matA[7, 8] * arrMpcLambda[6, 7]) +
    (matA[8, 8] * arrMpcLambda[6, 8]);

(* Iteration #1: Control Gradient grad_u[5] = R*u[5] + B^T*lambda[6] & Box Projection *)
arrMpcGradU[5, 1] :=
    (matR[1, 1] * arrMpcU[5, 1]) +
    (matR[1, 2] * arrMpcU[5, 2]) +
    (matR[1, 3] * arrMpcU[5, 3]) +
    (matR[1, 4] * arrMpcU[5, 4]) +
    (matB[1, 1] * arrMpcLambda[6, 1]) +
    (matB[2, 1] * arrMpcLambda[6, 2]) +
    (matB[3, 1] * arrMpcLambda[6, 3]) +
    (matB[4, 1] * arrMpcLambda[6, 4]) +
    (matB[5, 1] * arrMpcLambda[6, 5]) +
    (matB[6, 1] * arrMpcLambda[6, 6]) +
    (matB[7, 1] * arrMpcLambda[6, 7]) +
    (matB[8, 1] * arrMpcLambda[6, 8]);
arrMpcU[5, 1] := arrMpcU[5, 1] - (rMpcStepAlpha * arrMpcGradU[5, 1]);
IF arrMpcU[5, 1] < vecU_Min[1] THEN
    arrMpcU[5, 1] := vecU_Min[1];
ELSIF arrMpcU[5, 1] > vecU_Max[1] THEN
    arrMpcU[5, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[5, 2] :=
    (matR[2, 1] * arrMpcU[5, 1]) +
    (matR[2, 2] * arrMpcU[5, 2]) +
    (matR[2, 3] * arrMpcU[5, 3]) +
    (matR[2, 4] * arrMpcU[5, 4]) +
    (matB[1, 2] * arrMpcLambda[6, 1]) +
    (matB[2, 2] * arrMpcLambda[6, 2]) +
    (matB[3, 2] * arrMpcLambda[6, 3]) +
    (matB[4, 2] * arrMpcLambda[6, 4]) +
    (matB[5, 2] * arrMpcLambda[6, 5]) +
    (matB[6, 2] * arrMpcLambda[6, 6]) +
    (matB[7, 2] * arrMpcLambda[6, 7]) +
    (matB[8, 2] * arrMpcLambda[6, 8]);
arrMpcU[5, 2] := arrMpcU[5, 2] - (rMpcStepAlpha * arrMpcGradU[5, 2]);
IF arrMpcU[5, 2] < vecU_Min[2] THEN
    arrMpcU[5, 2] := vecU_Min[2];
ELSIF arrMpcU[5, 2] > vecU_Max[2] THEN
    arrMpcU[5, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[5, 3] :=
    (matR[3, 1] * arrMpcU[5, 1]) +
    (matR[3, 2] * arrMpcU[5, 2]) +
    (matR[3, 3] * arrMpcU[5, 3]) +
    (matR[3, 4] * arrMpcU[5, 4]) +
    (matB[1, 3] * arrMpcLambda[6, 1]) +
    (matB[2, 3] * arrMpcLambda[6, 2]) +
    (matB[3, 3] * arrMpcLambda[6, 3]) +
    (matB[4, 3] * arrMpcLambda[6, 4]) +
    (matB[5, 3] * arrMpcLambda[6, 5]) +
    (matB[6, 3] * arrMpcLambda[6, 6]) +
    (matB[7, 3] * arrMpcLambda[6, 7]) +
    (matB[8, 3] * arrMpcLambda[6, 8]);
arrMpcU[5, 3] := arrMpcU[5, 3] - (rMpcStepAlpha * arrMpcGradU[5, 3]);
IF arrMpcU[5, 3] < vecU_Min[3] THEN
    arrMpcU[5, 3] := vecU_Min[3];
ELSIF arrMpcU[5, 3] > vecU_Max[3] THEN
    arrMpcU[5, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[5, 4] :=
    (matR[4, 1] * arrMpcU[5, 1]) +
    (matR[4, 2] * arrMpcU[5, 2]) +
    (matR[4, 3] * arrMpcU[5, 3]) +
    (matR[4, 4] * arrMpcU[5, 4]) +
    (matB[1, 4] * arrMpcLambda[6, 1]) +
    (matB[2, 4] * arrMpcLambda[6, 2]) +
    (matB[3, 4] * arrMpcLambda[6, 3]) +
    (matB[4, 4] * arrMpcLambda[6, 4]) +
    (matB[5, 4] * arrMpcLambda[6, 5]) +
    (matB[6, 4] * arrMpcLambda[6, 6]) +
    (matB[7, 4] * arrMpcLambda[6, 7]) +
    (matB[8, 4] * arrMpcLambda[6, 8]);
arrMpcU[5, 4] := arrMpcU[5, 4] - (rMpcStepAlpha * arrMpcGradU[5, 4]);
IF arrMpcU[5, 4] < vecU_Min[4] THEN
    arrMpcU[5, 4] := vecU_Min[4];
ELSIF arrMpcU[5, 4] > vecU_Max[4] THEN
    arrMpcU[5, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=4: lambda[4] = Q*e[4] + A^T*lambda[5] *)
arrMpcLambda[4, 1] :=
    (matQ[1, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[5, 1]) +
    (matA[2, 1] * arrMpcLambda[5, 2]) +
    (matA[3, 1] * arrMpcLambda[5, 3]) +
    (matA[4, 1] * arrMpcLambda[5, 4]) +
    (matA[5, 1] * arrMpcLambda[5, 5]) +
    (matA[6, 1] * arrMpcLambda[5, 6]) +
    (matA[7, 1] * arrMpcLambda[5, 7]) +
    (matA[8, 1] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 2] :=
    (matQ[2, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[5, 1]) +
    (matA[2, 2] * arrMpcLambda[5, 2]) +
    (matA[3, 2] * arrMpcLambda[5, 3]) +
    (matA[4, 2] * arrMpcLambda[5, 4]) +
    (matA[5, 2] * arrMpcLambda[5, 5]) +
    (matA[6, 2] * arrMpcLambda[5, 6]) +
    (matA[7, 2] * arrMpcLambda[5, 7]) +
    (matA[8, 2] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 3] :=
    (matQ[3, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[5, 1]) +
    (matA[2, 3] * arrMpcLambda[5, 2]) +
    (matA[3, 3] * arrMpcLambda[5, 3]) +
    (matA[4, 3] * arrMpcLambda[5, 4]) +
    (matA[5, 3] * arrMpcLambda[5, 5]) +
    (matA[6, 3] * arrMpcLambda[5, 6]) +
    (matA[7, 3] * arrMpcLambda[5, 7]) +
    (matA[8, 3] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 4] :=
    (matQ[4, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[5, 1]) +
    (matA[2, 4] * arrMpcLambda[5, 2]) +
    (matA[3, 4] * arrMpcLambda[5, 3]) +
    (matA[4, 4] * arrMpcLambda[5, 4]) +
    (matA[5, 4] * arrMpcLambda[5, 5]) +
    (matA[6, 4] * arrMpcLambda[5, 6]) +
    (matA[7, 4] * arrMpcLambda[5, 7]) +
    (matA[8, 4] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 5] :=
    (matQ[5, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[5, 1]) +
    (matA[2, 5] * arrMpcLambda[5, 2]) +
    (matA[3, 5] * arrMpcLambda[5, 3]) +
    (matA[4, 5] * arrMpcLambda[5, 4]) +
    (matA[5, 5] * arrMpcLambda[5, 5]) +
    (matA[6, 5] * arrMpcLambda[5, 6]) +
    (matA[7, 5] * arrMpcLambda[5, 7]) +
    (matA[8, 5] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 6] :=
    (matQ[6, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[5, 1]) +
    (matA[2, 6] * arrMpcLambda[5, 2]) +
    (matA[3, 6] * arrMpcLambda[5, 3]) +
    (matA[4, 6] * arrMpcLambda[5, 4]) +
    (matA[5, 6] * arrMpcLambda[5, 5]) +
    (matA[6, 6] * arrMpcLambda[5, 6]) +
    (matA[7, 6] * arrMpcLambda[5, 7]) +
    (matA[8, 6] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 7] :=
    (matQ[7, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[5, 1]) +
    (matA[2, 7] * arrMpcLambda[5, 2]) +
    (matA[3, 7] * arrMpcLambda[5, 3]) +
    (matA[4, 7] * arrMpcLambda[5, 4]) +
    (matA[5, 7] * arrMpcLambda[5, 5]) +
    (matA[6, 7] * arrMpcLambda[5, 6]) +
    (matA[7, 7] * arrMpcLambda[5, 7]) +
    (matA[8, 7] * arrMpcLambda[5, 8]);
arrMpcLambda[4, 8] :=
    (matQ[8, 1] * (arrMpcX[4, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[4, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[4, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[4, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[4, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[4, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[4, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[4, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[5, 1]) +
    (matA[2, 8] * arrMpcLambda[5, 2]) +
    (matA[3, 8] * arrMpcLambda[5, 3]) +
    (matA[4, 8] * arrMpcLambda[5, 4]) +
    (matA[5, 8] * arrMpcLambda[5, 5]) +
    (matA[6, 8] * arrMpcLambda[5, 6]) +
    (matA[7, 8] * arrMpcLambda[5, 7]) +
    (matA[8, 8] * arrMpcLambda[5, 8]);

(* Iteration #1: Control Gradient grad_u[4] = R*u[4] + B^T*lambda[5] & Box Projection *)
arrMpcGradU[4, 1] :=
    (matR[1, 1] * arrMpcU[4, 1]) +
    (matR[1, 2] * arrMpcU[4, 2]) +
    (matR[1, 3] * arrMpcU[4, 3]) +
    (matR[1, 4] * arrMpcU[4, 4]) +
    (matB[1, 1] * arrMpcLambda[5, 1]) +
    (matB[2, 1] * arrMpcLambda[5, 2]) +
    (matB[3, 1] * arrMpcLambda[5, 3]) +
    (matB[4, 1] * arrMpcLambda[5, 4]) +
    (matB[5, 1] * arrMpcLambda[5, 5]) +
    (matB[6, 1] * arrMpcLambda[5, 6]) +
    (matB[7, 1] * arrMpcLambda[5, 7]) +
    (matB[8, 1] * arrMpcLambda[5, 8]);
arrMpcU[4, 1] := arrMpcU[4, 1] - (rMpcStepAlpha * arrMpcGradU[4, 1]);
IF arrMpcU[4, 1] < vecU_Min[1] THEN
    arrMpcU[4, 1] := vecU_Min[1];
ELSIF arrMpcU[4, 1] > vecU_Max[1] THEN
    arrMpcU[4, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[4, 2] :=
    (matR[2, 1] * arrMpcU[4, 1]) +
    (matR[2, 2] * arrMpcU[4, 2]) +
    (matR[2, 3] * arrMpcU[4, 3]) +
    (matR[2, 4] * arrMpcU[4, 4]) +
    (matB[1, 2] * arrMpcLambda[5, 1]) +
    (matB[2, 2] * arrMpcLambda[5, 2]) +
    (matB[3, 2] * arrMpcLambda[5, 3]) +
    (matB[4, 2] * arrMpcLambda[5, 4]) +
    (matB[5, 2] * arrMpcLambda[5, 5]) +
    (matB[6, 2] * arrMpcLambda[5, 6]) +
    (matB[7, 2] * arrMpcLambda[5, 7]) +
    (matB[8, 2] * arrMpcLambda[5, 8]);
arrMpcU[4, 2] := arrMpcU[4, 2] - (rMpcStepAlpha * arrMpcGradU[4, 2]);
IF arrMpcU[4, 2] < vecU_Min[2] THEN
    arrMpcU[4, 2] := vecU_Min[2];
ELSIF arrMpcU[4, 2] > vecU_Max[2] THEN
    arrMpcU[4, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[4, 3] :=
    (matR[3, 1] * arrMpcU[4, 1]) +
    (matR[3, 2] * arrMpcU[4, 2]) +
    (matR[3, 3] * arrMpcU[4, 3]) +
    (matR[3, 4] * arrMpcU[4, 4]) +
    (matB[1, 3] * arrMpcLambda[5, 1]) +
    (matB[2, 3] * arrMpcLambda[5, 2]) +
    (matB[3, 3] * arrMpcLambda[5, 3]) +
    (matB[4, 3] * arrMpcLambda[5, 4]) +
    (matB[5, 3] * arrMpcLambda[5, 5]) +
    (matB[6, 3] * arrMpcLambda[5, 6]) +
    (matB[7, 3] * arrMpcLambda[5, 7]) +
    (matB[8, 3] * arrMpcLambda[5, 8]);
arrMpcU[4, 3] := arrMpcU[4, 3] - (rMpcStepAlpha * arrMpcGradU[4, 3]);
IF arrMpcU[4, 3] < vecU_Min[3] THEN
    arrMpcU[4, 3] := vecU_Min[3];
ELSIF arrMpcU[4, 3] > vecU_Max[3] THEN
    arrMpcU[4, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[4, 4] :=
    (matR[4, 1] * arrMpcU[4, 1]) +
    (matR[4, 2] * arrMpcU[4, 2]) +
    (matR[4, 3] * arrMpcU[4, 3]) +
    (matR[4, 4] * arrMpcU[4, 4]) +
    (matB[1, 4] * arrMpcLambda[5, 1]) +
    (matB[2, 4] * arrMpcLambda[5, 2]) +
    (matB[3, 4] * arrMpcLambda[5, 3]) +
    (matB[4, 4] * arrMpcLambda[5, 4]) +
    (matB[5, 4] * arrMpcLambda[5, 5]) +
    (matB[6, 4] * arrMpcLambda[5, 6]) +
    (matB[7, 4] * arrMpcLambda[5, 7]) +
    (matB[8, 4] * arrMpcLambda[5, 8]);
arrMpcU[4, 4] := arrMpcU[4, 4] - (rMpcStepAlpha * arrMpcGradU[4, 4]);
IF arrMpcU[4, 4] < vecU_Min[4] THEN
    arrMpcU[4, 4] := vecU_Min[4];
ELSIF arrMpcU[4, 4] > vecU_Max[4] THEN
    arrMpcU[4, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=3: lambda[3] = Q*e[3] + A^T*lambda[4] *)
arrMpcLambda[3, 1] :=
    (matQ[1, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[4, 1]) +
    (matA[2, 1] * arrMpcLambda[4, 2]) +
    (matA[3, 1] * arrMpcLambda[4, 3]) +
    (matA[4, 1] * arrMpcLambda[4, 4]) +
    (matA[5, 1] * arrMpcLambda[4, 5]) +
    (matA[6, 1] * arrMpcLambda[4, 6]) +
    (matA[7, 1] * arrMpcLambda[4, 7]) +
    (matA[8, 1] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 2] :=
    (matQ[2, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[4, 1]) +
    (matA[2, 2] * arrMpcLambda[4, 2]) +
    (matA[3, 2] * arrMpcLambda[4, 3]) +
    (matA[4, 2] * arrMpcLambda[4, 4]) +
    (matA[5, 2] * arrMpcLambda[4, 5]) +
    (matA[6, 2] * arrMpcLambda[4, 6]) +
    (matA[7, 2] * arrMpcLambda[4, 7]) +
    (matA[8, 2] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 3] :=
    (matQ[3, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[4, 1]) +
    (matA[2, 3] * arrMpcLambda[4, 2]) +
    (matA[3, 3] * arrMpcLambda[4, 3]) +
    (matA[4, 3] * arrMpcLambda[4, 4]) +
    (matA[5, 3] * arrMpcLambda[4, 5]) +
    (matA[6, 3] * arrMpcLambda[4, 6]) +
    (matA[7, 3] * arrMpcLambda[4, 7]) +
    (matA[8, 3] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 4] :=
    (matQ[4, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[4, 1]) +
    (matA[2, 4] * arrMpcLambda[4, 2]) +
    (matA[3, 4] * arrMpcLambda[4, 3]) +
    (matA[4, 4] * arrMpcLambda[4, 4]) +
    (matA[5, 4] * arrMpcLambda[4, 5]) +
    (matA[6, 4] * arrMpcLambda[4, 6]) +
    (matA[7, 4] * arrMpcLambda[4, 7]) +
    (matA[8, 4] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 5] :=
    (matQ[5, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[4, 1]) +
    (matA[2, 5] * arrMpcLambda[4, 2]) +
    (matA[3, 5] * arrMpcLambda[4, 3]) +
    (matA[4, 5] * arrMpcLambda[4, 4]) +
    (matA[5, 5] * arrMpcLambda[4, 5]) +
    (matA[6, 5] * arrMpcLambda[4, 6]) +
    (matA[7, 5] * arrMpcLambda[4, 7]) +
    (matA[8, 5] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 6] :=
    (matQ[6, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[4, 1]) +
    (matA[2, 6] * arrMpcLambda[4, 2]) +
    (matA[3, 6] * arrMpcLambda[4, 3]) +
    (matA[4, 6] * arrMpcLambda[4, 4]) +
    (matA[5, 6] * arrMpcLambda[4, 5]) +
    (matA[6, 6] * arrMpcLambda[4, 6]) +
    (matA[7, 6] * arrMpcLambda[4, 7]) +
    (matA[8, 6] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 7] :=
    (matQ[7, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[4, 1]) +
    (matA[2, 7] * arrMpcLambda[4, 2]) +
    (matA[3, 7] * arrMpcLambda[4, 3]) +
    (matA[4, 7] * arrMpcLambda[4, 4]) +
    (matA[5, 7] * arrMpcLambda[4, 5]) +
    (matA[6, 7] * arrMpcLambda[4, 6]) +
    (matA[7, 7] * arrMpcLambda[4, 7]) +
    (matA[8, 7] * arrMpcLambda[4, 8]);
arrMpcLambda[3, 8] :=
    (matQ[8, 1] * (arrMpcX[3, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[3, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[3, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[3, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[3, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[3, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[3, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[3, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[4, 1]) +
    (matA[2, 8] * arrMpcLambda[4, 2]) +
    (matA[3, 8] * arrMpcLambda[4, 3]) +
    (matA[4, 8] * arrMpcLambda[4, 4]) +
    (matA[5, 8] * arrMpcLambda[4, 5]) +
    (matA[6, 8] * arrMpcLambda[4, 6]) +
    (matA[7, 8] * arrMpcLambda[4, 7]) +
    (matA[8, 8] * arrMpcLambda[4, 8]);

(* Iteration #1: Control Gradient grad_u[3] = R*u[3] + B^T*lambda[4] & Box Projection *)
arrMpcGradU[3, 1] :=
    (matR[1, 1] * arrMpcU[3, 1]) +
    (matR[1, 2] * arrMpcU[3, 2]) +
    (matR[1, 3] * arrMpcU[3, 3]) +
    (matR[1, 4] * arrMpcU[3, 4]) +
    (matB[1, 1] * arrMpcLambda[4, 1]) +
    (matB[2, 1] * arrMpcLambda[4, 2]) +
    (matB[3, 1] * arrMpcLambda[4, 3]) +
    (matB[4, 1] * arrMpcLambda[4, 4]) +
    (matB[5, 1] * arrMpcLambda[4, 5]) +
    (matB[6, 1] * arrMpcLambda[4, 6]) +
    (matB[7, 1] * arrMpcLambda[4, 7]) +
    (matB[8, 1] * arrMpcLambda[4, 8]);
arrMpcU[3, 1] := arrMpcU[3, 1] - (rMpcStepAlpha * arrMpcGradU[3, 1]);
IF arrMpcU[3, 1] < vecU_Min[1] THEN
    arrMpcU[3, 1] := vecU_Min[1];
ELSIF arrMpcU[3, 1] > vecU_Max[1] THEN
    arrMpcU[3, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[3, 2] :=
    (matR[2, 1] * arrMpcU[3, 1]) +
    (matR[2, 2] * arrMpcU[3, 2]) +
    (matR[2, 3] * arrMpcU[3, 3]) +
    (matR[2, 4] * arrMpcU[3, 4]) +
    (matB[1, 2] * arrMpcLambda[4, 1]) +
    (matB[2, 2] * arrMpcLambda[4, 2]) +
    (matB[3, 2] * arrMpcLambda[4, 3]) +
    (matB[4, 2] * arrMpcLambda[4, 4]) +
    (matB[5, 2] * arrMpcLambda[4, 5]) +
    (matB[6, 2] * arrMpcLambda[4, 6]) +
    (matB[7, 2] * arrMpcLambda[4, 7]) +
    (matB[8, 2] * arrMpcLambda[4, 8]);
arrMpcU[3, 2] := arrMpcU[3, 2] - (rMpcStepAlpha * arrMpcGradU[3, 2]);
IF arrMpcU[3, 2] < vecU_Min[2] THEN
    arrMpcU[3, 2] := vecU_Min[2];
ELSIF arrMpcU[3, 2] > vecU_Max[2] THEN
    arrMpcU[3, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[3, 3] :=
    (matR[3, 1] * arrMpcU[3, 1]) +
    (matR[3, 2] * arrMpcU[3, 2]) +
    (matR[3, 3] * arrMpcU[3, 3]) +
    (matR[3, 4] * arrMpcU[3, 4]) +
    (matB[1, 3] * arrMpcLambda[4, 1]) +
    (matB[2, 3] * arrMpcLambda[4, 2]) +
    (matB[3, 3] * arrMpcLambda[4, 3]) +
    (matB[4, 3] * arrMpcLambda[4, 4]) +
    (matB[5, 3] * arrMpcLambda[4, 5]) +
    (matB[6, 3] * arrMpcLambda[4, 6]) +
    (matB[7, 3] * arrMpcLambda[4, 7]) +
    (matB[8, 3] * arrMpcLambda[4, 8]);
arrMpcU[3, 3] := arrMpcU[3, 3] - (rMpcStepAlpha * arrMpcGradU[3, 3]);
IF arrMpcU[3, 3] < vecU_Min[3] THEN
    arrMpcU[3, 3] := vecU_Min[3];
ELSIF arrMpcU[3, 3] > vecU_Max[3] THEN
    arrMpcU[3, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[3, 4] :=
    (matR[4, 1] * arrMpcU[3, 1]) +
    (matR[4, 2] * arrMpcU[3, 2]) +
    (matR[4, 3] * arrMpcU[3, 3]) +
    (matR[4, 4] * arrMpcU[3, 4]) +
    (matB[1, 4] * arrMpcLambda[4, 1]) +
    (matB[2, 4] * arrMpcLambda[4, 2]) +
    (matB[3, 4] * arrMpcLambda[4, 3]) +
    (matB[4, 4] * arrMpcLambda[4, 4]) +
    (matB[5, 4] * arrMpcLambda[4, 5]) +
    (matB[6, 4] * arrMpcLambda[4, 6]) +
    (matB[7, 4] * arrMpcLambda[4, 7]) +
    (matB[8, 4] * arrMpcLambda[4, 8]);
arrMpcU[3, 4] := arrMpcU[3, 4] - (rMpcStepAlpha * arrMpcGradU[3, 4]);
IF arrMpcU[3, 4] < vecU_Min[4] THEN
    arrMpcU[3, 4] := vecU_Min[4];
ELSIF arrMpcU[3, 4] > vecU_Max[4] THEN
    arrMpcU[3, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=2: lambda[2] = Q*e[2] + A^T*lambda[3] *)
arrMpcLambda[2, 1] :=
    (matQ[1, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[3, 1]) +
    (matA[2, 1] * arrMpcLambda[3, 2]) +
    (matA[3, 1] * arrMpcLambda[3, 3]) +
    (matA[4, 1] * arrMpcLambda[3, 4]) +
    (matA[5, 1] * arrMpcLambda[3, 5]) +
    (matA[6, 1] * arrMpcLambda[3, 6]) +
    (matA[7, 1] * arrMpcLambda[3, 7]) +
    (matA[8, 1] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 2] :=
    (matQ[2, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[3, 1]) +
    (matA[2, 2] * arrMpcLambda[3, 2]) +
    (matA[3, 2] * arrMpcLambda[3, 3]) +
    (matA[4, 2] * arrMpcLambda[3, 4]) +
    (matA[5, 2] * arrMpcLambda[3, 5]) +
    (matA[6, 2] * arrMpcLambda[3, 6]) +
    (matA[7, 2] * arrMpcLambda[3, 7]) +
    (matA[8, 2] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 3] :=
    (matQ[3, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[3, 1]) +
    (matA[2, 3] * arrMpcLambda[3, 2]) +
    (matA[3, 3] * arrMpcLambda[3, 3]) +
    (matA[4, 3] * arrMpcLambda[3, 4]) +
    (matA[5, 3] * arrMpcLambda[3, 5]) +
    (matA[6, 3] * arrMpcLambda[3, 6]) +
    (matA[7, 3] * arrMpcLambda[3, 7]) +
    (matA[8, 3] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 4] :=
    (matQ[4, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[3, 1]) +
    (matA[2, 4] * arrMpcLambda[3, 2]) +
    (matA[3, 4] * arrMpcLambda[3, 3]) +
    (matA[4, 4] * arrMpcLambda[3, 4]) +
    (matA[5, 4] * arrMpcLambda[3, 5]) +
    (matA[6, 4] * arrMpcLambda[3, 6]) +
    (matA[7, 4] * arrMpcLambda[3, 7]) +
    (matA[8, 4] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 5] :=
    (matQ[5, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[3, 1]) +
    (matA[2, 5] * arrMpcLambda[3, 2]) +
    (matA[3, 5] * arrMpcLambda[3, 3]) +
    (matA[4, 5] * arrMpcLambda[3, 4]) +
    (matA[5, 5] * arrMpcLambda[3, 5]) +
    (matA[6, 5] * arrMpcLambda[3, 6]) +
    (matA[7, 5] * arrMpcLambda[3, 7]) +
    (matA[8, 5] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 6] :=
    (matQ[6, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[3, 1]) +
    (matA[2, 6] * arrMpcLambda[3, 2]) +
    (matA[3, 6] * arrMpcLambda[3, 3]) +
    (matA[4, 6] * arrMpcLambda[3, 4]) +
    (matA[5, 6] * arrMpcLambda[3, 5]) +
    (matA[6, 6] * arrMpcLambda[3, 6]) +
    (matA[7, 6] * arrMpcLambda[3, 7]) +
    (matA[8, 6] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 7] :=
    (matQ[7, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[3, 1]) +
    (matA[2, 7] * arrMpcLambda[3, 2]) +
    (matA[3, 7] * arrMpcLambda[3, 3]) +
    (matA[4, 7] * arrMpcLambda[3, 4]) +
    (matA[5, 7] * arrMpcLambda[3, 5]) +
    (matA[6, 7] * arrMpcLambda[3, 6]) +
    (matA[7, 7] * arrMpcLambda[3, 7]) +
    (matA[8, 7] * arrMpcLambda[3, 8]);
arrMpcLambda[2, 8] :=
    (matQ[8, 1] * (arrMpcX[2, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[2, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[2, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[2, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[2, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[2, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[2, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[2, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[3, 1]) +
    (matA[2, 8] * arrMpcLambda[3, 2]) +
    (matA[3, 8] * arrMpcLambda[3, 3]) +
    (matA[4, 8] * arrMpcLambda[3, 4]) +
    (matA[5, 8] * arrMpcLambda[3, 5]) +
    (matA[6, 8] * arrMpcLambda[3, 6]) +
    (matA[7, 8] * arrMpcLambda[3, 7]) +
    (matA[8, 8] * arrMpcLambda[3, 8]);

(* Iteration #1: Control Gradient grad_u[2] = R*u[2] + B^T*lambda[3] & Box Projection *)
arrMpcGradU[2, 1] :=
    (matR[1, 1] * arrMpcU[2, 1]) +
    (matR[1, 2] * arrMpcU[2, 2]) +
    (matR[1, 3] * arrMpcU[2, 3]) +
    (matR[1, 4] * arrMpcU[2, 4]) +
    (matB[1, 1] * arrMpcLambda[3, 1]) +
    (matB[2, 1] * arrMpcLambda[3, 2]) +
    (matB[3, 1] * arrMpcLambda[3, 3]) +
    (matB[4, 1] * arrMpcLambda[3, 4]) +
    (matB[5, 1] * arrMpcLambda[3, 5]) +
    (matB[6, 1] * arrMpcLambda[3, 6]) +
    (matB[7, 1] * arrMpcLambda[3, 7]) +
    (matB[8, 1] * arrMpcLambda[3, 8]);
arrMpcU[2, 1] := arrMpcU[2, 1] - (rMpcStepAlpha * arrMpcGradU[2, 1]);
IF arrMpcU[2, 1] < vecU_Min[1] THEN
    arrMpcU[2, 1] := vecU_Min[1];
ELSIF arrMpcU[2, 1] > vecU_Max[1] THEN
    arrMpcU[2, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[2, 2] :=
    (matR[2, 1] * arrMpcU[2, 1]) +
    (matR[2, 2] * arrMpcU[2, 2]) +
    (matR[2, 3] * arrMpcU[2, 3]) +
    (matR[2, 4] * arrMpcU[2, 4]) +
    (matB[1, 2] * arrMpcLambda[3, 1]) +
    (matB[2, 2] * arrMpcLambda[3, 2]) +
    (matB[3, 2] * arrMpcLambda[3, 3]) +
    (matB[4, 2] * arrMpcLambda[3, 4]) +
    (matB[5, 2] * arrMpcLambda[3, 5]) +
    (matB[6, 2] * arrMpcLambda[3, 6]) +
    (matB[7, 2] * arrMpcLambda[3, 7]) +
    (matB[8, 2] * arrMpcLambda[3, 8]);
arrMpcU[2, 2] := arrMpcU[2, 2] - (rMpcStepAlpha * arrMpcGradU[2, 2]);
IF arrMpcU[2, 2] < vecU_Min[2] THEN
    arrMpcU[2, 2] := vecU_Min[2];
ELSIF arrMpcU[2, 2] > vecU_Max[2] THEN
    arrMpcU[2, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[2, 3] :=
    (matR[3, 1] * arrMpcU[2, 1]) +
    (matR[3, 2] * arrMpcU[2, 2]) +
    (matR[3, 3] * arrMpcU[2, 3]) +
    (matR[3, 4] * arrMpcU[2, 4]) +
    (matB[1, 3] * arrMpcLambda[3, 1]) +
    (matB[2, 3] * arrMpcLambda[3, 2]) +
    (matB[3, 3] * arrMpcLambda[3, 3]) +
    (matB[4, 3] * arrMpcLambda[3, 4]) +
    (matB[5, 3] * arrMpcLambda[3, 5]) +
    (matB[6, 3] * arrMpcLambda[3, 6]) +
    (matB[7, 3] * arrMpcLambda[3, 7]) +
    (matB[8, 3] * arrMpcLambda[3, 8]);
arrMpcU[2, 3] := arrMpcU[2, 3] - (rMpcStepAlpha * arrMpcGradU[2, 3]);
IF arrMpcU[2, 3] < vecU_Min[3] THEN
    arrMpcU[2, 3] := vecU_Min[3];
ELSIF arrMpcU[2, 3] > vecU_Max[3] THEN
    arrMpcU[2, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[2, 4] :=
    (matR[4, 1] * arrMpcU[2, 1]) +
    (matR[4, 2] * arrMpcU[2, 2]) +
    (matR[4, 3] * arrMpcU[2, 3]) +
    (matR[4, 4] * arrMpcU[2, 4]) +
    (matB[1, 4] * arrMpcLambda[3, 1]) +
    (matB[2, 4] * arrMpcLambda[3, 2]) +
    (matB[3, 4] * arrMpcLambda[3, 3]) +
    (matB[4, 4] * arrMpcLambda[3, 4]) +
    (matB[5, 4] * arrMpcLambda[3, 5]) +
    (matB[6, 4] * arrMpcLambda[3, 6]) +
    (matB[7, 4] * arrMpcLambda[3, 7]) +
    (matB[8, 4] * arrMpcLambda[3, 8]);
arrMpcU[2, 4] := arrMpcU[2, 4] - (rMpcStepAlpha * arrMpcGradU[2, 4]);
IF arrMpcU[2, 4] < vecU_Min[4] THEN
    arrMpcU[2, 4] := vecU_Min[4];
ELSIF arrMpcU[2, 4] > vecU_Max[4] THEN
    arrMpcU[2, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=1: lambda[1] = Q*e[1] + A^T*lambda[2] *)
arrMpcLambda[1, 1] :=
    (matQ[1, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[2, 1]) +
    (matA[2, 1] * arrMpcLambda[2, 2]) +
    (matA[3, 1] * arrMpcLambda[2, 3]) +
    (matA[4, 1] * arrMpcLambda[2, 4]) +
    (matA[5, 1] * arrMpcLambda[2, 5]) +
    (matA[6, 1] * arrMpcLambda[2, 6]) +
    (matA[7, 1] * arrMpcLambda[2, 7]) +
    (matA[8, 1] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 2] :=
    (matQ[2, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[2, 1]) +
    (matA[2, 2] * arrMpcLambda[2, 2]) +
    (matA[3, 2] * arrMpcLambda[2, 3]) +
    (matA[4, 2] * arrMpcLambda[2, 4]) +
    (matA[5, 2] * arrMpcLambda[2, 5]) +
    (matA[6, 2] * arrMpcLambda[2, 6]) +
    (matA[7, 2] * arrMpcLambda[2, 7]) +
    (matA[8, 2] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 3] :=
    (matQ[3, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[2, 1]) +
    (matA[2, 3] * arrMpcLambda[2, 2]) +
    (matA[3, 3] * arrMpcLambda[2, 3]) +
    (matA[4, 3] * arrMpcLambda[2, 4]) +
    (matA[5, 3] * arrMpcLambda[2, 5]) +
    (matA[6, 3] * arrMpcLambda[2, 6]) +
    (matA[7, 3] * arrMpcLambda[2, 7]) +
    (matA[8, 3] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 4] :=
    (matQ[4, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[2, 1]) +
    (matA[2, 4] * arrMpcLambda[2, 2]) +
    (matA[3, 4] * arrMpcLambda[2, 3]) +
    (matA[4, 4] * arrMpcLambda[2, 4]) +
    (matA[5, 4] * arrMpcLambda[2, 5]) +
    (matA[6, 4] * arrMpcLambda[2, 6]) +
    (matA[7, 4] * arrMpcLambda[2, 7]) +
    (matA[8, 4] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 5] :=
    (matQ[5, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[2, 1]) +
    (matA[2, 5] * arrMpcLambda[2, 2]) +
    (matA[3, 5] * arrMpcLambda[2, 3]) +
    (matA[4, 5] * arrMpcLambda[2, 4]) +
    (matA[5, 5] * arrMpcLambda[2, 5]) +
    (matA[6, 5] * arrMpcLambda[2, 6]) +
    (matA[7, 5] * arrMpcLambda[2, 7]) +
    (matA[8, 5] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 6] :=
    (matQ[6, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[2, 1]) +
    (matA[2, 6] * arrMpcLambda[2, 2]) +
    (matA[3, 6] * arrMpcLambda[2, 3]) +
    (matA[4, 6] * arrMpcLambda[2, 4]) +
    (matA[5, 6] * arrMpcLambda[2, 5]) +
    (matA[6, 6] * arrMpcLambda[2, 6]) +
    (matA[7, 6] * arrMpcLambda[2, 7]) +
    (matA[8, 6] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 7] :=
    (matQ[7, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[2, 1]) +
    (matA[2, 7] * arrMpcLambda[2, 2]) +
    (matA[3, 7] * arrMpcLambda[2, 3]) +
    (matA[4, 7] * arrMpcLambda[2, 4]) +
    (matA[5, 7] * arrMpcLambda[2, 5]) +
    (matA[6, 7] * arrMpcLambda[2, 6]) +
    (matA[7, 7] * arrMpcLambda[2, 7]) +
    (matA[8, 7] * arrMpcLambda[2, 8]);
arrMpcLambda[1, 8] :=
    (matQ[8, 1] * (arrMpcX[1, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[1, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[1, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[1, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[1, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[1, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[1, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[1, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[2, 1]) +
    (matA[2, 8] * arrMpcLambda[2, 2]) +
    (matA[3, 8] * arrMpcLambda[2, 3]) +
    (matA[4, 8] * arrMpcLambda[2, 4]) +
    (matA[5, 8] * arrMpcLambda[2, 5]) +
    (matA[6, 8] * arrMpcLambda[2, 6]) +
    (matA[7, 8] * arrMpcLambda[2, 7]) +
    (matA[8, 8] * arrMpcLambda[2, 8]);

(* Iteration #1: Control Gradient grad_u[1] = R*u[1] + B^T*lambda[2] & Box Projection *)
arrMpcGradU[1, 1] :=
    (matR[1, 1] * arrMpcU[1, 1]) +
    (matR[1, 2] * arrMpcU[1, 2]) +
    (matR[1, 3] * arrMpcU[1, 3]) +
    (matR[1, 4] * arrMpcU[1, 4]) +
    (matB[1, 1] * arrMpcLambda[2, 1]) +
    (matB[2, 1] * arrMpcLambda[2, 2]) +
    (matB[3, 1] * arrMpcLambda[2, 3]) +
    (matB[4, 1] * arrMpcLambda[2, 4]) +
    (matB[5, 1] * arrMpcLambda[2, 5]) +
    (matB[6, 1] * arrMpcLambda[2, 6]) +
    (matB[7, 1] * arrMpcLambda[2, 7]) +
    (matB[8, 1] * arrMpcLambda[2, 8]);
arrMpcU[1, 1] := arrMpcU[1, 1] - (rMpcStepAlpha * arrMpcGradU[1, 1]);
IF arrMpcU[1, 1] < vecU_Min[1] THEN
    arrMpcU[1, 1] := vecU_Min[1];
ELSIF arrMpcU[1, 1] > vecU_Max[1] THEN
    arrMpcU[1, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[1, 2] :=
    (matR[2, 1] * arrMpcU[1, 1]) +
    (matR[2, 2] * arrMpcU[1, 2]) +
    (matR[2, 3] * arrMpcU[1, 3]) +
    (matR[2, 4] * arrMpcU[1, 4]) +
    (matB[1, 2] * arrMpcLambda[2, 1]) +
    (matB[2, 2] * arrMpcLambda[2, 2]) +
    (matB[3, 2] * arrMpcLambda[2, 3]) +
    (matB[4, 2] * arrMpcLambda[2, 4]) +
    (matB[5, 2] * arrMpcLambda[2, 5]) +
    (matB[6, 2] * arrMpcLambda[2, 6]) +
    (matB[7, 2] * arrMpcLambda[2, 7]) +
    (matB[8, 2] * arrMpcLambda[2, 8]);
arrMpcU[1, 2] := arrMpcU[1, 2] - (rMpcStepAlpha * arrMpcGradU[1, 2]);
IF arrMpcU[1, 2] < vecU_Min[2] THEN
    arrMpcU[1, 2] := vecU_Min[2];
ELSIF arrMpcU[1, 2] > vecU_Max[2] THEN
    arrMpcU[1, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[1, 3] :=
    (matR[3, 1] * arrMpcU[1, 1]) +
    (matR[3, 2] * arrMpcU[1, 2]) +
    (matR[3, 3] * arrMpcU[1, 3]) +
    (matR[3, 4] * arrMpcU[1, 4]) +
    (matB[1, 3] * arrMpcLambda[2, 1]) +
    (matB[2, 3] * arrMpcLambda[2, 2]) +
    (matB[3, 3] * arrMpcLambda[2, 3]) +
    (matB[4, 3] * arrMpcLambda[2, 4]) +
    (matB[5, 3] * arrMpcLambda[2, 5]) +
    (matB[6, 3] * arrMpcLambda[2, 6]) +
    (matB[7, 3] * arrMpcLambda[2, 7]) +
    (matB[8, 3] * arrMpcLambda[2, 8]);
arrMpcU[1, 3] := arrMpcU[1, 3] - (rMpcStepAlpha * arrMpcGradU[1, 3]);
IF arrMpcU[1, 3] < vecU_Min[3] THEN
    arrMpcU[1, 3] := vecU_Min[3];
ELSIF arrMpcU[1, 3] > vecU_Max[3] THEN
    arrMpcU[1, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[1, 4] :=
    (matR[4, 1] * arrMpcU[1, 1]) +
    (matR[4, 2] * arrMpcU[1, 2]) +
    (matR[4, 3] * arrMpcU[1, 3]) +
    (matR[4, 4] * arrMpcU[1, 4]) +
    (matB[1, 4] * arrMpcLambda[2, 1]) +
    (matB[2, 4] * arrMpcLambda[2, 2]) +
    (matB[3, 4] * arrMpcLambda[2, 3]) +
    (matB[4, 4] * arrMpcLambda[2, 4]) +
    (matB[5, 4] * arrMpcLambda[2, 5]) +
    (matB[6, 4] * arrMpcLambda[2, 6]) +
    (matB[7, 4] * arrMpcLambda[2, 7]) +
    (matB[8, 4] * arrMpcLambda[2, 8]);
arrMpcU[1, 4] := arrMpcU[1, 4] - (rMpcStepAlpha * arrMpcGradU[1, 4]);
IF arrMpcU[1, 4] < vecU_Min[4] THEN
    arrMpcU[1, 4] := vecU_Min[4];
ELSIF arrMpcU[1, 4] > vecU_Max[4] THEN
    arrMpcU[1, 4] := vecU_Max[4];
END_IF;

(* Iteration #1: Backward Adjoint Step k=0: lambda[0] = Q*e[0] + A^T*lambda[1] *)
arrMpcLambda[0, 1] :=
    (matQ[1, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[1, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[1, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[1, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[1, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[1, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[1, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[1, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 1] * arrMpcLambda[1, 1]) +
    (matA[2, 1] * arrMpcLambda[1, 2]) +
    (matA[3, 1] * arrMpcLambda[1, 3]) +
    (matA[4, 1] * arrMpcLambda[1, 4]) +
    (matA[5, 1] * arrMpcLambda[1, 5]) +
    (matA[6, 1] * arrMpcLambda[1, 6]) +
    (matA[7, 1] * arrMpcLambda[1, 7]) +
    (matA[8, 1] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 2] :=
    (matQ[2, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[2, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[2, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[2, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[2, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[2, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[2, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[2, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 2] * arrMpcLambda[1, 1]) +
    (matA[2, 2] * arrMpcLambda[1, 2]) +
    (matA[3, 2] * arrMpcLambda[1, 3]) +
    (matA[4, 2] * arrMpcLambda[1, 4]) +
    (matA[5, 2] * arrMpcLambda[1, 5]) +
    (matA[6, 2] * arrMpcLambda[1, 6]) +
    (matA[7, 2] * arrMpcLambda[1, 7]) +
    (matA[8, 2] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 3] :=
    (matQ[3, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[3, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[3, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[3, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[3, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[3, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[3, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[3, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 3] * arrMpcLambda[1, 1]) +
    (matA[2, 3] * arrMpcLambda[1, 2]) +
    (matA[3, 3] * arrMpcLambda[1, 3]) +
    (matA[4, 3] * arrMpcLambda[1, 4]) +
    (matA[5, 3] * arrMpcLambda[1, 5]) +
    (matA[6, 3] * arrMpcLambda[1, 6]) +
    (matA[7, 3] * arrMpcLambda[1, 7]) +
    (matA[8, 3] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 4] :=
    (matQ[4, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[4, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[4, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[4, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[4, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[4, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[4, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[4, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 4] * arrMpcLambda[1, 1]) +
    (matA[2, 4] * arrMpcLambda[1, 2]) +
    (matA[3, 4] * arrMpcLambda[1, 3]) +
    (matA[4, 4] * arrMpcLambda[1, 4]) +
    (matA[5, 4] * arrMpcLambda[1, 5]) +
    (matA[6, 4] * arrMpcLambda[1, 6]) +
    (matA[7, 4] * arrMpcLambda[1, 7]) +
    (matA[8, 4] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 5] :=
    (matQ[5, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[5, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[5, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[5, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[5, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[5, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[5, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[5, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 5] * arrMpcLambda[1, 1]) +
    (matA[2, 5] * arrMpcLambda[1, 2]) +
    (matA[3, 5] * arrMpcLambda[1, 3]) +
    (matA[4, 5] * arrMpcLambda[1, 4]) +
    (matA[5, 5] * arrMpcLambda[1, 5]) +
    (matA[6, 5] * arrMpcLambda[1, 6]) +
    (matA[7, 5] * arrMpcLambda[1, 7]) +
    (matA[8, 5] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 6] :=
    (matQ[6, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[6, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[6, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[6, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[6, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[6, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[6, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[6, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 6] * arrMpcLambda[1, 1]) +
    (matA[2, 6] * arrMpcLambda[1, 2]) +
    (matA[3, 6] * arrMpcLambda[1, 3]) +
    (matA[4, 6] * arrMpcLambda[1, 4]) +
    (matA[5, 6] * arrMpcLambda[1, 5]) +
    (matA[6, 6] * arrMpcLambda[1, 6]) +
    (matA[7, 6] * arrMpcLambda[1, 7]) +
    (matA[8, 6] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 7] :=
    (matQ[7, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[7, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[7, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[7, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[7, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[7, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[7, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[7, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 7] * arrMpcLambda[1, 1]) +
    (matA[2, 7] * arrMpcLambda[1, 2]) +
    (matA[3, 7] * arrMpcLambda[1, 3]) +
    (matA[4, 7] * arrMpcLambda[1, 4]) +
    (matA[5, 7] * arrMpcLambda[1, 5]) +
    (matA[6, 7] * arrMpcLambda[1, 6]) +
    (matA[7, 7] * arrMpcLambda[1, 7]) +
    (matA[8, 7] * arrMpcLambda[1, 8]);
arrMpcLambda[0, 8] :=
    (matQ[8, 1] * (arrMpcX[0, 1] - vecX_Ref[1])) +
    (matQ[8, 2] * (arrMpcX[0, 2] - vecX_Ref[2])) +
    (matQ[8, 3] * (arrMpcX[0, 3] - vecX_Ref[3])) +
    (matQ[8, 4] * (arrMpcX[0, 4] - vecX_Ref[4])) +
    (matQ[8, 5] * (arrMpcX[0, 5] - vecX_Ref[5])) +
    (matQ[8, 6] * (arrMpcX[0, 6] - vecX_Ref[6])) +
    (matQ[8, 7] * (arrMpcX[0, 7] - vecX_Ref[7])) +
    (matQ[8, 8] * (arrMpcX[0, 8] - vecX_Ref[8])) +
    (matA[1, 8] * arrMpcLambda[1, 1]) +
    (matA[2, 8] * arrMpcLambda[1, 2]) +
    (matA[3, 8] * arrMpcLambda[1, 3]) +
    (matA[4, 8] * arrMpcLambda[1, 4]) +
    (matA[5, 8] * arrMpcLambda[1, 5]) +
    (matA[6, 8] * arrMpcLambda[1, 6]) +
    (matA[7, 8] * arrMpcLambda[1, 7]) +
    (matA[8, 8] * arrMpcLambda[1, 8]);

(* Iteration #1: Control Gradient grad_u[0] = R*u[0] + B^T*lambda[1] & Box Projection *)
arrMpcGradU[0, 1] :=
    (matR[1, 1] * arrMpcU[0, 1]) +
    (matR[1, 2] * arrMpcU[0, 2]) +
    (matR[1, 3] * arrMpcU[0, 3]) +
    (matR[1, 4] * arrMpcU[0, 4]) +
    (matB[1, 1] * arrMpcLambda[1, 1]) +
    (matB[2, 1] * arrMpcLambda[1, 2]) +
    (matB[3, 1] * arrMpcLambda[1, 3]) +
    (matB[4, 1] * arrMpcLambda[1, 4]) +
    (matB[5, 1] * arrMpcLambda[1, 5]) +
    (matB[6, 1] * arrMpcLambda[1, 6]) +
    (matB[7, 1] * arrMpcLambda[1, 7]) +
    (matB[8, 1] * arrMpcLambda[1, 8]);
arrMpcU[0, 1] := arrMpcU[0, 1] - (rMpcStepAlpha * arrMpcGradU[0, 1]);
IF arrMpcU[0, 1] < vecU_Min[1] THEN
    arrMpcU[0, 1] := vecU_Min[1];
ELSIF arrMpcU[0, 1] > vecU_Max[1] THEN
    arrMpcU[0, 1] := vecU_Max[1];
END_IF;
arrMpcGradU[0, 2] :=
    (matR[2, 1] * arrMpcU[0, 1]) +
    (matR[2, 2] * arrMpcU[0, 2]) +
    (matR[2, 3] * arrMpcU[0, 3]) +
    (matR[2, 4] * arrMpcU[0, 4]) +
    (matB[1, 2] * arrMpcLambda[1, 1]) +
    (matB[2, 2] * arrMpcLambda[1, 2]) +
    (matB[3, 2] * arrMpcLambda[1, 3]) +
    (matB[4, 2] * arrMpcLambda[1, 4]) +
    (matB[5, 2] * arrMpcLambda[1, 5]) +
    (matB[6, 2] * arrMpcLambda[1, 6]) +
    (matB[7, 2] * arrMpcLambda[1, 7]) +
    (matB[8, 2] * arrMpcLambda[1, 8]);
arrMpcU[0, 2] := arrMpcU[0, 2] - (rMpcStepAlpha * arrMpcGradU[0, 2]);
IF arrMpcU[0, 2] < vecU_Min[2] THEN
    arrMpcU[0, 2] := vecU_Min[2];
ELSIF arrMpcU[0, 2] > vecU_Max[2] THEN
    arrMpcU[0, 2] := vecU_Max[2];
END_IF;
arrMpcGradU[0, 3] :=
    (matR[3, 1] * arrMpcU[0, 1]) +
    (matR[3, 2] * arrMpcU[0, 2]) +
    (matR[3, 3] * arrMpcU[0, 3]) +
    (matR[3, 4] * arrMpcU[0, 4]) +
    (matB[1, 3] * arrMpcLambda[1, 1]) +
    (matB[2, 3] * arrMpcLambda[1, 2]) +
    (matB[3, 3] * arrMpcLambda[1, 3]) +
    (matB[4, 3] * arrMpcLambda[1, 4]) +
    (matB[5, 3] * arrMpcLambda[1, 5]) +
    (matB[6, 3] * arrMpcLambda[1, 6]) +
    (matB[7, 3] * arrMpcLambda[1, 7]) +
    (matB[8, 3] * arrMpcLambda[1, 8]);
arrMpcU[0, 3] := arrMpcU[0, 3] - (rMpcStepAlpha * arrMpcGradU[0, 3]);
IF arrMpcU[0, 3] < vecU_Min[3] THEN
    arrMpcU[0, 3] := vecU_Min[3];
ELSIF arrMpcU[0, 3] > vecU_Max[3] THEN
    arrMpcU[0, 3] := vecU_Max[3];
END_IF;
arrMpcGradU[0, 4] :=
    (matR[4, 1] * arrMpcU[0, 1]) +
    (matR[4, 2] * arrMpcU[0, 2]) +
    (matR[4, 3] * arrMpcU[0, 3]) +
    (matR[4, 4] * arrMpcU[0, 4]) +
    (matB[1, 4] * arrMpcLambda[1, 1]) +
    (matB[2, 4] * arrMpcLambda[1, 2]) +
    (matB[3, 4] * arrMpcLambda[1, 3]) +
    (matB[4, 4] * arrMpcLambda[1, 4]) +
    (matB[5, 4] * arrMpcLambda[1, 5]) +
    (matB[6, 4] * arrMpcLambda[1, 6]) +
    (matB[7, 4] * arrMpcLambda[1, 7]) +
    (matB[8, 4] * arrMpcLambda[1, 8]);
arrMpcU[0, 4] := arrMpcU[0, 4] - (rMpcStepAlpha * arrMpcGradU[0, 4]);
IF arrMpcU[0, 4] < vecU_Min[4] THEN
    arrMpcU[0, 4] := vecU_Min[4];
ELSIF arrMpcU[0, 4] > vecU_Max[4] THEN
    arrMpcU[0, 4] := vecU_Max[4];
END_IF;

(* --- Final Horizon Rollout & Total Quadratic MPC Cost J Evaluation --- *)
(* Final Rollout Step k=0: Evaluate state trajectory under updated control *)
arrMpcX[1, 1] :=
    (matA[1, 1] * arrMpcX[0, 1]) +
    (matA[1, 2] * arrMpcX[0, 2]) +
    (matA[1, 3] * arrMpcX[0, 3]) +
    (matA[1, 4] * arrMpcX[0, 4]) +
    (matA[1, 5] * arrMpcX[0, 5]) +
    (matA[1, 6] * arrMpcX[0, 6]) +
    (matA[1, 7] * arrMpcX[0, 7]) +
    (matA[1, 8] * arrMpcX[0, 8]) +
    (matB[1, 1] * arrMpcU[0, 1]) +
    (matB[1, 2] * arrMpcU[0, 2]) +
    (matB[1, 3] * arrMpcU[0, 3]) +
    (matB[1, 4] * arrMpcU[0, 4]);
arrMpcX[1, 2] :=
    (matA[2, 1] * arrMpcX[0, 1]) +
    (matA[2, 2] * arrMpcX[0, 2]) +
    (matA[2, 3] * arrMpcX[0, 3]) +
    (matA[2, 4] * arrMpcX[0, 4]) +
    (matA[2, 5] * arrMpcX[0, 5]) +
    (matA[2, 6] * arrMpcX[0, 6]) +
    (matA[2, 7] * arrMpcX[0, 7]) +
    (matA[2, 8] * arrMpcX[0, 8]) +
    (matB[2, 1] * arrMpcU[0, 1]) +
    (matB[2, 2] * arrMpcU[0, 2]) +
    (matB[2, 3] * arrMpcU[0, 3]) +
    (matB[2, 4] * arrMpcU[0, 4]);
arrMpcX[1, 3] :=
    (matA[3, 1] * arrMpcX[0, 1]) +
    (matA[3, 2] * arrMpcX[0, 2]) +
    (matA[3, 3] * arrMpcX[0, 3]) +
    (matA[3, 4] * arrMpcX[0, 4]) +
    (matA[3, 5] * arrMpcX[0, 5]) +
    (matA[3, 6] * arrMpcX[0, 6]) +
    (matA[3, 7] * arrMpcX[0, 7]) +
    (matA[3, 8] * arrMpcX[0, 8]) +
    (matB[3, 1] * arrMpcU[0, 1]) +
    (matB[3, 2] * arrMpcU[0, 2]) +
    (matB[3, 3] * arrMpcU[0, 3]) +
    (matB[3, 4] * arrMpcU[0, 4]);
arrMpcX[1, 4] :=
    (matA[4, 1] * arrMpcX[0, 1]) +
    (matA[4, 2] * arrMpcX[0, 2]) +
    (matA[4, 3] * arrMpcX[0, 3]) +
    (matA[4, 4] * arrMpcX[0, 4]) +
    (matA[4, 5] * arrMpcX[0, 5]) +
    (matA[4, 6] * arrMpcX[0, 6]) +
    (matA[4, 7] * arrMpcX[0, 7]) +
    (matA[4, 8] * arrMpcX[0, 8]) +
    (matB[4, 1] * arrMpcU[0, 1]) +
    (matB[4, 2] * arrMpcU[0, 2]) +
    (matB[4, 3] * arrMpcU[0, 3]) +
    (matB[4, 4] * arrMpcU[0, 4]);
arrMpcX[1, 5] :=
    (matA[5, 1] * arrMpcX[0, 1]) +
    (matA[5, 2] * arrMpcX[0, 2]) +
    (matA[5, 3] * arrMpcX[0, 3]) +
    (matA[5, 4] * arrMpcX[0, 4]) +
    (matA[5, 5] * arrMpcX[0, 5]) +
    (matA[5, 6] * arrMpcX[0, 6]) +
    (matA[5, 7] * arrMpcX[0, 7]) +
    (matA[5, 8] * arrMpcX[0, 8]) +
    (matB[5, 1] * arrMpcU[0, 1]) +
    (matB[5, 2] * arrMpcU[0, 2]) +
    (matB[5, 3] * arrMpcU[0, 3]) +
    (matB[5, 4] * arrMpcU[0, 4]);
arrMpcX[1, 6] :=
    (matA[6, 1] * arrMpcX[0, 1]) +
    (matA[6, 2] * arrMpcX[0, 2]) +
    (matA[6, 3] * arrMpcX[0, 3]) +
    (matA[6, 4] * arrMpcX[0, 4]) +
    (matA[6, 5] * arrMpcX[0, 5]) +
    (matA[6, 6] * arrMpcX[0, 6]) +
    (matA[6, 7] * arrMpcX[0, 7]) +
    (matA[6, 8] * arrMpcX[0, 8]) +
    (matB[6, 1] * arrMpcU[0, 1]) +
    (matB[6, 2] * arrMpcU[0, 2]) +
    (matB[6, 3] * arrMpcU[0, 3]) +
    (matB[6, 4] * arrMpcU[0, 4]);
arrMpcX[1, 7] :=
    (matA[7, 1] * arrMpcX[0, 1]) +
    (matA[7, 2] * arrMpcX[0, 2]) +
    (matA[7, 3] * arrMpcX[0, 3]) +
    (matA[7, 4] * arrMpcX[0, 4]) +
    (matA[7, 5] * arrMpcX[0, 5]) +
    (matA[7, 6] * arrMpcX[0, 6]) +
    (matA[7, 7] * arrMpcX[0, 7]) +
    (matA[7, 8] * arrMpcX[0, 8]) +
    (matB[7, 1] * arrMpcU[0, 1]) +
    (matB[7, 2] * arrMpcU[0, 2]) +
    (matB[7, 3] * arrMpcU[0, 3]) +
    (matB[7, 4] * arrMpcU[0, 4]);
arrMpcX[1, 8] :=
    (matA[8, 1] * arrMpcX[0, 1]) +
    (matA[8, 2] * arrMpcX[0, 2]) +
    (matA[8, 3] * arrMpcX[0, 3]) +
    (matA[8, 4] * arrMpcX[0, 4]) +
    (matA[8, 5] * arrMpcX[0, 5]) +
    (matA[8, 6] * arrMpcX[0, 6]) +
    (matA[8, 7] * arrMpcX[0, 7]) +
    (matA[8, 8] * arrMpcX[0, 8]) +
    (matB[8, 1] * arrMpcU[0, 1]) +
    (matB[8, 2] * arrMpcU[0, 2]) +
    (matB[8, 3] * arrMpcU[0, 3]) +
    (matB[8, 4] * arrMpcU[0, 4]);

(* Final Rollout Step k=1: Evaluate state trajectory under updated control *)
arrMpcX[2, 1] :=
    (matA[1, 1] * arrMpcX[1, 1]) +
    (matA[1, 2] * arrMpcX[1, 2]) +
    (matA[1, 3] * arrMpcX[1, 3]) +
    (matA[1, 4] * arrMpcX[1, 4]) +
    (matA[1, 5] * arrMpcX[1, 5]) +
    (matA[1, 6] * arrMpcX[1, 6]) +
    (matA[1, 7] * arrMpcX[1, 7]) +
    (matA[1, 8] * arrMpcX[1, 8]) +
    (matB[1, 1] * arrMpcU[1, 1]) +
    (matB[1, 2] * arrMpcU[1, 2]) +
    (matB[1, 3] * arrMpcU[1, 3]) +
    (matB[1, 4] * arrMpcU[1, 4]);
arrMpcX[2, 2] :=
    (matA[2, 1] * arrMpcX[1, 1]) +
    (matA[2, 2] * arrMpcX[1, 2]) +
    (matA[2, 3] * arrMpcX[1, 3]) +
    (matA[2, 4] * arrMpcX[1, 4]) +
    (matA[2, 5] * arrMpcX[1, 5]) +
    (matA[2, 6] * arrMpcX[1, 6]) +
    (matA[2, 7] * arrMpcX[1, 7]) +
    (matA[2, 8] * arrMpcX[1, 8]) +
    (matB[2, 1] * arrMpcU[1, 1]) +
    (matB[2, 2] * arrMpcU[1, 2]) +
    (matB[2, 3] * arrMpcU[1, 3]) +
    (matB[2, 4] * arrMpcU[1, 4]);
arrMpcX[2, 3] :=
    (matA[3, 1] * arrMpcX[1, 1]) +
    (matA[3, 2] * arrMpcX[1, 2]) +
    (matA[3, 3] * arrMpcX[1, 3]) +
    (matA[3, 4] * arrMpcX[1, 4]) +
    (matA[3, 5] * arrMpcX[1, 5]) +
    (matA[3, 6] * arrMpcX[1, 6]) +
    (matA[3, 7] * arrMpcX[1, 7]) +
    (matA[3, 8] * arrMpcX[1, 8]) +
    (matB[3, 1] * arrMpcU[1, 1]) +
    (matB[3, 2] * arrMpcU[1, 2]) +
    (matB[3, 3] * arrMpcU[1, 3]) +
    (matB[3, 4] * arrMpcU[1, 4]);
arrMpcX[2, 4] :=
    (matA[4, 1] * arrMpcX[1, 1]) +
    (matA[4, 2] * arrMpcX[1, 2]) +
    (matA[4, 3] * arrMpcX[1, 3]) +
    (matA[4, 4] * arrMpcX[1, 4]) +
    (matA[4, 5] * arrMpcX[1, 5]) +
    (matA[4, 6] * arrMpcX[1, 6]) +
    (matA[4, 7] * arrMpcX[1, 7]) +
    (matA[4, 8] * arrMpcX[1, 8]) +
    (matB[4, 1] * arrMpcU[1, 1]) +
    (matB[4, 2] * arrMpcU[1, 2]) +
    (matB[4, 3] * arrMpcU[1, 3]) +
    (matB[4, 4] * arrMpcU[1, 4]);
arrMpcX[2, 5] :=
    (matA[5, 1] * arrMpcX[1, 1]) +
    (matA[5, 2] * arrMpcX[1, 2]) +
    (matA[5, 3] * arrMpcX[1, 3]) +
    (matA[5, 4] * arrMpcX[1, 4]) +
    (matA[5, 5] * arrMpcX[1, 5]) +
    (matA[5, 6] * arrMpcX[1, 6]) +
    (matA[5, 7] * arrMpcX[1, 7]) +
    (matA[5, 8] * arrMpcX[1, 8]) +
    (matB[5, 1] * arrMpcU[1, 1]) +
    (matB[5, 2] * arrMpcU[1, 2]) +
    (matB[5, 3] * arrMpcU[1, 3]) +
    (matB[5, 4] * arrMpcU[1, 4]);
arrMpcX[2, 6] :=
    (matA[6, 1] * arrMpcX[1, 1]) +
    (matA[6, 2] * arrMpcX[1, 2]) +
    (matA[6, 3] * arrMpcX[1, 3]) +
    (matA[6, 4] * arrMpcX[1, 4]) +
    (matA[6, 5] * arrMpcX[1, 5]) +
    (matA[6, 6] * arrMpcX[1, 6]) +
    (matA[6, 7] * arrMpcX[1, 7]) +
    (matA[6, 8] * arrMpcX[1, 8]) +
    (matB[6, 1] * arrMpcU[1, 1]) +
    (matB[6, 2] * arrMpcU[1, 2]) +
    (matB[6, 3] * arrMpcU[1, 3]) +
    (matB[6, 4] * arrMpcU[1, 4]);
arrMpcX[2, 7] :=
    (matA[7, 1] * arrMpcX[1, 1]) +
    (matA[7, 2] * arrMpcX[1, 2]) +
    (matA[7, 3] * arrMpcX[1, 3]) +
    (matA[7, 4] * arrMpcX[1, 4]) +
    (matA[7, 5] * arrMpcX[1, 5]) +
    (matA[7, 6] * arrMpcX[1, 6]) +
    (matA[7, 7] * arrMpcX[1, 7]) +
    (matA[7, 8] * arrMpcX[1, 8]) +
    (matB[7, 1] * arrMpcU[1, 1]) +
    (matB[7, 2] * arrMpcU[1, 2]) +
    (matB[7, 3] * arrMpcU[1, 3]) +
    (matB[7, 4] * arrMpcU[1, 4]);
arrMpcX[2, 8] :=
    (matA[8, 1] * arrMpcX[1, 1]) +
    (matA[8, 2] * arrMpcX[1, 2]) +
    (matA[8, 3] * arrMpcX[1, 3]) +
    (matA[8, 4] * arrMpcX[1, 4]) +
    (matA[8, 5] * arrMpcX[1, 5]) +
    (matA[8, 6] * arrMpcX[1, 6]) +
    (matA[8, 7] * arrMpcX[1, 7]) +
    (matA[8, 8] * arrMpcX[1, 8]) +
    (matB[8, 1] * arrMpcU[1, 1]) +
    (matB[8, 2] * arrMpcU[1, 2]) +
    (matB[8, 3] * arrMpcU[1, 3]) +
    (matB[8, 4] * arrMpcU[1, 4]);

(* Final Rollout Step k=2: Evaluate state trajectory under updated control *)
arrMpcX[3, 1] :=
    (matA[1, 1] * arrMpcX[2, 1]) +
    (matA[1, 2] * arrMpcX[2, 2]) +
    (matA[1, 3] * arrMpcX[2, 3]) +
    (matA[1, 4] * arrMpcX[2, 4]) +
    (matA[1, 5] * arrMpcX[2, 5]) +
    (matA[1, 6] * arrMpcX[2, 6]) +
    (matA[1, 7] * arrMpcX[2, 7]) +
    (matA[1, 8] * arrMpcX[2, 8]) +
    (matB[1, 1] * arrMpcU[2, 1]) +
    (matB[1, 2] * arrMpcU[2, 2]) +
    (matB[1, 3] * arrMpcU[2, 3]) +
    (matB[1, 4] * arrMpcU[2, 4]);
arrMpcX[3, 2] :=
    (matA[2, 1] * arrMpcX[2, 1]) +
    (matA[2, 2] * arrMpcX[2, 2]) +
    (matA[2, 3] * arrMpcX[2, 3]) +
    (matA[2, 4] * arrMpcX[2, 4]) +
    (matA[2, 5] * arrMpcX[2, 5]) +
    (matA[2, 6] * arrMpcX[2, 6]) +
    (matA[2, 7] * arrMpcX[2, 7]) +
    (matA[2, 8] * arrMpcX[2, 8]) +
    (matB[2, 1] * arrMpcU[2, 1]) +
    (matB[2, 2] * arrMpcU[2, 2]) +
    (matB[2, 3] * arrMpcU[2, 3]) +
    (matB[2, 4] * arrMpcU[2, 4]);
arrMpcX[3, 3] :=
    (matA[3, 1] * arrMpcX[2, 1]) +
    (matA[3, 2] * arrMpcX[2, 2]) +
    (matA[3, 3] * arrMpcX[2, 3]) +
    (matA[3, 4] * arrMpcX[2, 4]) +
    (matA[3, 5] * arrMpcX[2, 5]) +
    (matA[3, 6] * arrMpcX[2, 6]) +
    (matA[3, 7] * arrMpcX[2, 7]) +
    (matA[3, 8] * arrMpcX[2, 8]) +
    (matB[3, 1] * arrMpcU[2, 1]) +
    (matB[3, 2] * arrMpcU[2, 2]) +
    (matB[3, 3] * arrMpcU[2, 3]) +
    (matB[3, 4] * arrMpcU[2, 4]);
arrMpcX[3, 4] :=
    (matA[4, 1] * arrMpcX[2, 1]) +
    (matA[4, 2] * arrMpcX[2, 2]) +
    (matA[4, 3] * arrMpcX[2, 3]) +
    (matA[4, 4] * arrMpcX[2, 4]) +
    (matA[4, 5] * arrMpcX[2, 5]) +
    (matA[4, 6] * arrMpcX[2, 6]) +
    (matA[4, 7] * arrMpcX[2, 7]) +
    (matA[4, 8] * arrMpcX[2, 8]) +
    (matB[4, 1] * arrMpcU[2, 1]) +
    (matB[4, 2] * arrMpcU[2, 2]) +
    (matB[4, 3] * arrMpcU[2, 3]) +
    (matB[4, 4] * arrMpcU[2, 4]);
arrMpcX[3, 5] :=
    (matA[5, 1] * arrMpcX[2, 1]) +
    (matA[5, 2] * arrMpcX[2, 2]) +
    (matA[5, 3] * arrMpcX[2, 3]) +
    (matA[5, 4] * arrMpcX[2, 4]) +
    (matA[5, 5] * arrMpcX[2, 5]) +
    (matA[5, 6] * arrMpcX[2, 6]) +
    (matA[5, 7] * arrMpcX[2, 7]) +
    (matA[5, 8] * arrMpcX[2, 8]) +
    (matB[5, 1] * arrMpcU[2, 1]) +
    (matB[5, 2] * arrMpcU[2, 2]) +
    (matB[5, 3] * arrMpcU[2, 3]) +
    (matB[5, 4] * arrMpcU[2, 4]);
arrMpcX[3, 6] :=
    (matA[6, 1] * arrMpcX[2, 1]) +
    (matA[6, 2] * arrMpcX[2, 2]) +
    (matA[6, 3] * arrMpcX[2, 3]) +
    (matA[6, 4] * arrMpcX[2, 4]) +
    (matA[6, 5] * arrMpcX[2, 5]) +
    (matA[6, 6] * arrMpcX[2, 6]) +
    (matA[6, 7] * arrMpcX[2, 7]) +
    (matA[6, 8] * arrMpcX[2, 8]) +
    (matB[6, 1] * arrMpcU[2, 1]) +
    (matB[6, 2] * arrMpcU[2, 2]) +
    (matB[6, 3] * arrMpcU[2, 3]) +
    (matB[6, 4] * arrMpcU[2, 4]);
arrMpcX[3, 7] :=
    (matA[7, 1] * arrMpcX[2, 1]) +
    (matA[7, 2] * arrMpcX[2, 2]) +
    (matA[7, 3] * arrMpcX[2, 3]) +
    (matA[7, 4] * arrMpcX[2, 4]) +
    (matA[7, 5] * arrMpcX[2, 5]) +
    (matA[7, 6] * arrMpcX[2, 6]) +
    (matA[7, 7] * arrMpcX[2, 7]) +
    (matA[7, 8] * arrMpcX[2, 8]) +
    (matB[7, 1] * arrMpcU[2, 1]) +
    (matB[7, 2] * arrMpcU[2, 2]) +
    (matB[7, 3] * arrMpcU[2, 3]) +
    (matB[7, 4] * arrMpcU[2, 4]);
arrMpcX[3, 8] :=
    (matA[8, 1] * arrMpcX[2, 1]) +
    (matA[8, 2] * arrMpcX[2, 2]) +
    (matA[8, 3] * arrMpcX[2, 3]) +
    (matA[8, 4] * arrMpcX[2, 4]) +
    (matA[8, 5] * arrMpcX[2, 5]) +
    (matA[8, 6] * arrMpcX[2, 6]) +
    (matA[8, 7] * arrMpcX[2, 7]) +
    (matA[8, 8] * arrMpcX[2, 8]) +
    (matB[8, 1] * arrMpcU[2, 1]) +
    (matB[8, 2] * arrMpcU[2, 2]) +
    (matB[8, 3] * arrMpcU[2, 3]) +
    (matB[8, 4] * arrMpcU[2, 4]);

(* Final Rollout Step k=3: Evaluate state trajectory under updated control *)
arrMpcX[4, 1] :=
    (matA[1, 1] * arrMpcX[3, 1]) +
    (matA[1, 2] * arrMpcX[3, 2]) +
    (matA[1, 3] * arrMpcX[3, 3]) +
    (matA[1, 4] * arrMpcX[3, 4]) +
    (matA[1, 5] * arrMpcX[3, 5]) +
    (matA[1, 6] * arrMpcX[3, 6]) +
    (matA[1, 7] * arrMpcX[3, 7]) +
    (matA[1, 8] * arrMpcX[3, 8]) +
    (matB[1, 1] * arrMpcU[3, 1]) +
    (matB[1, 2] * arrMpcU[3, 2]) +
    (matB[1, 3] * arrMpcU[3, 3]) +
    (matB[1, 4] * arrMpcU[3, 4]);
arrMpcX[4, 2] :=
    (matA[2, 1] * arrMpcX[3, 1]) +
    (matA[2, 2] * arrMpcX[3, 2]) +
    (matA[2, 3] * arrMpcX[3, 3]) +
    (matA[2, 4] * arrMpcX[3, 4]) +
    (matA[2, 5] * arrMpcX[3, 5]) +
    (matA[2, 6] * arrMpcX[3, 6]) +
    (matA[2, 7] * arrMpcX[3, 7]) +
    (matA[2, 8] * arrMpcX[3, 8]) +
    (matB[2, 1] * arrMpcU[3, 1]) +
    (matB[2, 2] * arrMpcU[3, 2]) +
    (matB[2, 3] * arrMpcU[3, 3]) +
    (matB[2, 4] * arrMpcU[3, 4]);
arrMpcX[4, 3] :=
    (matA[3, 1] * arrMpcX[3, 1]) +
    (matA[3, 2] * arrMpcX[3, 2]) +
    (matA[3, 3] * arrMpcX[3, 3]) +
    (matA[3, 4] * arrMpcX[3, 4]) +
    (matA[3, 5] * arrMpcX[3, 5]) +
    (matA[3, 6] * arrMpcX[3, 6]) +
    (matA[3, 7] * arrMpcX[3, 7]) +
    (matA[3, 8] * arrMpcX[3, 8]) +
    (matB[3, 1] * arrMpcU[3, 1]) +
    (matB[3, 2] * arrMpcU[3, 2]) +
    (matB[3, 3] * arrMpcU[3, 3]) +
    (matB[3, 4] * arrMpcU[3, 4]);
arrMpcX[4, 4] :=
    (matA[4, 1] * arrMpcX[3, 1]) +
    (matA[4, 2] * arrMpcX[3, 2]) +
    (matA[4, 3] * arrMpcX[3, 3]) +
    (matA[4, 4] * arrMpcX[3, 4]) +
    (matA[4, 5] * arrMpcX[3, 5]) +
    (matA[4, 6] * arrMpcX[3, 6]) +
    (matA[4, 7] * arrMpcX[3, 7]) +
    (matA[4, 8] * arrMpcX[3, 8]) +
    (matB[4, 1] * arrMpcU[3, 1]) +
    (matB[4, 2] * arrMpcU[3, 2]) +
    (matB[4, 3] * arrMpcU[3, 3]) +
    (matB[4, 4] * arrMpcU[3, 4]);
arrMpcX[4, 5] :=
    (matA[5, 1] * arrMpcX[3, 1]) +
    (matA[5, 2] * arrMpcX[3, 2]) +
    (matA[5, 3] * arrMpcX[3, 3]) +
    (matA[5, 4] * arrMpcX[3, 4]) +
    (matA[5, 5] * arrMpcX[3, 5]) +
    (matA[5, 6] * arrMpcX[3, 6]) +
    (matA[5, 7] * arrMpcX[3, 7]) +
    (matA[5, 8] * arrMpcX[3, 8]) +
    (matB[5, 1] * arrMpcU[3, 1]) +
    (matB[5, 2] * arrMpcU[3, 2]) +
    (matB[5, 3] * arrMpcU[3, 3]) +
    (matB[5, 4] * arrMpcU[3, 4]);
arrMpcX[4, 6] :=
    (matA[6, 1] * arrMpcX[3, 1]) +
    (matA[6, 2] * arrMpcX[3, 2]) +
    (matA[6, 3] * arrMpcX[3, 3]) +
    (matA[6, 4] * arrMpcX[3, 4]) +
    (matA[6, 5] * arrMpcX[3, 5]) +
    (matA[6, 6] * arrMpcX[3, 6]) +
    (matA[6, 7] * arrMpcX[3, 7]) +
    (matA[6, 8] * arrMpcX[3, 8]) +
    (matB[6, 1] * arrMpcU[3, 1]) +
    (matB[6, 2] * arrMpcU[3, 2]) +
    (matB[6, 3] * arrMpcU[3, 3]) +
    (matB[6, 4] * arrMpcU[3, 4]);
arrMpcX[4, 7] :=
    (matA[7, 1] * arrMpcX[3, 1]) +
    (matA[7, 2] * arrMpcX[3, 2]) +
    (matA[7, 3] * arrMpcX[3, 3]) +
    (matA[7, 4] * arrMpcX[3, 4]) +
    (matA[7, 5] * arrMpcX[3, 5]) +
    (matA[7, 6] * arrMpcX[3, 6]) +
    (matA[7, 7] * arrMpcX[3, 7]) +
    (matA[7, 8] * arrMpcX[3, 8]) +
    (matB[7, 1] * arrMpcU[3, 1]) +
    (matB[7, 2] * arrMpcU[3, 2]) +
    (matB[7, 3] * arrMpcU[3, 3]) +
    (matB[7, 4] * arrMpcU[3, 4]);
arrMpcX[4, 8] :=
    (matA[8, 1] * arrMpcX[3, 1]) +
    (matA[8, 2] * arrMpcX[3, 2]) +
    (matA[8, 3] * arrMpcX[3, 3]) +
    (matA[8, 4] * arrMpcX[3, 4]) +
    (matA[8, 5] * arrMpcX[3, 5]) +
    (matA[8, 6] * arrMpcX[3, 6]) +
    (matA[8, 7] * arrMpcX[3, 7]) +
    (matA[8, 8] * arrMpcX[3, 8]) +
    (matB[8, 1] * arrMpcU[3, 1]) +
    (matB[8, 2] * arrMpcU[3, 2]) +
    (matB[8, 3] * arrMpcU[3, 3]) +
    (matB[8, 4] * arrMpcU[3, 4]);

(* Final Rollout Step k=4: Evaluate state trajectory under updated control *)
arrMpcX[5, 1] :=
    (matA[1, 1] * arrMpcX[4, 1]) +
    (matA[1, 2] * arrMpcX[4, 2]) +
    (matA[1, 3] * arrMpcX[4, 3]) +
    (matA[1, 4] * arrMpcX[4, 4]) +
    (matA[1, 5] * arrMpcX[4, 5]) +
    (matA[1, 6] * arrMpcX[4, 6]) +
    (matA[1, 7] * arrMpcX[4, 7]) +
    (matA[1, 8] * arrMpcX[4, 8]) +
    (matB[1, 1] * arrMpcU[4, 1]) +
    (matB[1, 2] * arrMpcU[4, 2]) +
    (matB[1, 3] * arrMpcU[4, 3]) +
    (matB[1, 4] * arrMpcU[4, 4]);
arrMpcX[5, 2] :=
    (matA[2, 1] * arrMpcX[4, 1]) +
    (matA[2, 2] * arrMpcX[4, 2]) +
    (matA[2, 3] * arrMpcX[4, 3]) +
    (matA[2, 4] * arrMpcX[4, 4]) +
    (matA[2, 5] * arrMpcX[4, 5]) +
    (matA[2, 6] * arrMpcX[4, 6]) +
    (matA[2, 7] * arrMpcX[4, 7]) +
    (matA[2, 8] * arrMpcX[4, 8]) +
    (matB[2, 1] * arrMpcU[4, 1]) +
    (matB[2, 2] * arrMpcU[4, 2]) +
    (matB[2, 3] * arrMpcU[4, 3]) +
    (matB[2, 4] * arrMpcU[4, 4]);
arrMpcX[5, 3] :=
    (matA[3, 1] * arrMpcX[4, 1]) +
    (matA[3, 2] * arrMpcX[4, 2]) +
    (matA[3, 3] * arrMpcX[4, 3]) +
    (matA[3, 4] * arrMpcX[4, 4]) +
    (matA[3, 5] * arrMpcX[4, 5]) +
    (matA[3, 6] * arrMpcX[4, 6]) +
    (matA[3, 7] * arrMpcX[4, 7]) +
    (matA[3, 8] * arrMpcX[4, 8]) +
    (matB[3, 1] * arrMpcU[4, 1]) +
    (matB[3, 2] * arrMpcU[4, 2]) +
    (matB[3, 3] * arrMpcU[4, 3]) +
    (matB[3, 4] * arrMpcU[4, 4]);
arrMpcX[5, 4] :=
    (matA[4, 1] * arrMpcX[4, 1]) +
    (matA[4, 2] * arrMpcX[4, 2]) +
    (matA[4, 3] * arrMpcX[4, 3]) +
    (matA[4, 4] * arrMpcX[4, 4]) +
    (matA[4, 5] * arrMpcX[4, 5]) +
    (matA[4, 6] * arrMpcX[4, 6]) +
    (matA[4, 7] * arrMpcX[4, 7]) +
    (matA[4, 8] * arrMpcX[4, 8]) +
    (matB[4, 1] * arrMpcU[4, 1]) +
    (matB[4, 2] * arrMpcU[4, 2]) +
    (matB[4, 3] * arrMpcU[4, 3]) +
    (matB[4, 4] * arrMpcU[4, 4]);
arrMpcX[5, 5] :=
    (matA[5, 1] * arrMpcX[4, 1]) +
    (matA[5, 2] * arrMpcX[4, 2]) +
    (matA[5, 3] * arrMpcX[4, 3]) +
    (matA[5, 4] * arrMpcX[4, 4]) +
    (matA[5, 5] * arrMpcX[4, 5]) +
    (matA[5, 6] * arrMpcX[4, 6]) +
    (matA[5, 7] * arrMpcX[4, 7]) +
    (matA[5, 8] * arrMpcX[4, 8]) +
    (matB[5, 1] * arrMpcU[4, 1]) +
    (matB[5, 2] * arrMpcU[4, 2]) +
    (matB[5, 3] * arrMpcU[4, 3]) +
    (matB[5, 4] * arrMpcU[4, 4]);
arrMpcX[5, 6] :=
    (matA[6, 1] * arrMpcX[4, 1]) +
    (matA[6, 2] * arrMpcX[4, 2]) +
    (matA[6, 3] * arrMpcX[4, 3]) +
    (matA[6, 4] * arrMpcX[4, 4]) +
    (matA[6, 5] * arrMpcX[4, 5]) +
    (matA[6, 6] * arrMpcX[4, 6]) +
    (matA[6, 7] * arrMpcX[4, 7]) +
    (matA[6, 8] * arrMpcX[4, 8]) +
    (matB[6, 1] * arrMpcU[4, 1]) +
    (matB[6, 2] * arrMpcU[4, 2]) +
    (matB[6, 3] * arrMpcU[4, 3]) +
    (matB[6, 4] * arrMpcU[4, 4]);
arrMpcX[5, 7] :=
    (matA[7, 1] * arrMpcX[4, 1]) +
    (matA[7, 2] * arrMpcX[4, 2]) +
    (matA[7, 3] * arrMpcX[4, 3]) +
    (matA[7, 4] * arrMpcX[4, 4]) +
    (matA[7, 5] * arrMpcX[4, 5]) +
    (matA[7, 6] * arrMpcX[4, 6]) +
    (matA[7, 7] * arrMpcX[4, 7]) +
    (matA[7, 8] * arrMpcX[4, 8]) +
    (matB[7, 1] * arrMpcU[4, 1]) +
    (matB[7, 2] * arrMpcU[4, 2]) +
    (matB[7, 3] * arrMpcU[4, 3]) +
    (matB[7, 4] * arrMpcU[4, 4]);
arrMpcX[5, 8] :=
    (matA[8, 1] * arrMpcX[4, 1]) +
    (matA[8, 2] * arrMpcX[4, 2]) +
    (matA[8, 3] * arrMpcX[4, 3]) +
    (matA[8, 4] * arrMpcX[4, 4]) +
    (matA[8, 5] * arrMpcX[4, 5]) +
    (matA[8, 6] * arrMpcX[4, 6]) +
    (matA[8, 7] * arrMpcX[4, 7]) +
    (matA[8, 8] * arrMpcX[4, 8]) +
    (matB[8, 1] * arrMpcU[4, 1]) +
    (matB[8, 2] * arrMpcU[4, 2]) +
    (matB[8, 3] * arrMpcU[4, 3]) +
    (matB[8, 4] * arrMpcU[4, 4]);

(* Final Rollout Step k=5: Evaluate state trajectory under updated control *)
arrMpcX[6, 1] :=
    (matA[1, 1] * arrMpcX[5, 1]) +
    (matA[1, 2] * arrMpcX[5, 2]) +
    (matA[1, 3] * arrMpcX[5, 3]) +
    (matA[1, 4] * arrMpcX[5, 4]) +
    (matA[1, 5] * arrMpcX[5, 5]) +
    (matA[1, 6] * arrMpcX[5, 6]) +
    (matA[1, 7] * arrMpcX[5, 7]) +
    (matA[1, 8] * arrMpcX[5, 8]) +
    (matB[1, 1] * arrMpcU[5, 1]) +
    (matB[1, 2] * arrMpcU[5, 2]) +
    (matB[1, 3] * arrMpcU[5, 3]) +
    (matB[1, 4] * arrMpcU[5, 4]);
arrMpcX[6, 2] :=
    (matA[2, 1] * arrMpcX[5, 1]) +
    (matA[2, 2] * arrMpcX[5, 2]) +
    (matA[2, 3] * arrMpcX[5, 3]) +
    (matA[2, 4] * arrMpcX[5, 4]) +
    (matA[2, 5] * arrMpcX[5, 5]) +
    (matA[2, 6] * arrMpcX[5, 6]) +
    (matA[2, 7] * arrMpcX[5, 7]) +
    (matA[2, 8] * arrMpcX[5, 8]) +
    (matB[2, 1] * arrMpcU[5, 1]) +
    (matB[2, 2] * arrMpcU[5, 2]) +
    (matB[2, 3] * arrMpcU[5, 3]) +
    (matB[2, 4] * arrMpcU[5, 4]);
arrMpcX[6, 3] :=
    (matA[3, 1] * arrMpcX[5, 1]) +
    (matA[3, 2] * arrMpcX[5, 2]) +
    (matA[3, 3] * arrMpcX[5, 3]) +
    (matA[3, 4] * arrMpcX[5, 4]) +
    (matA[3, 5] * arrMpcX[5, 5]) +
    (matA[3, 6] * arrMpcX[5, 6]) +
    (matA[3, 7] * arrMpcX[5, 7]) +
    (matA[3, 8] * arrMpcX[5, 8]) +
    (matB[3, 1] * arrMpcU[5, 1]) +
    (matB[3, 2] * arrMpcU[5, 2]) +
    (matB[3, 3] * arrMpcU[5, 3]) +
    (matB[3, 4] * arrMpcU[5, 4]);
arrMpcX[6, 4] :=
    (matA[4, 1] * arrMpcX[5, 1]) +
    (matA[4, 2] * arrMpcX[5, 2]) +
    (matA[4, 3] * arrMpcX[5, 3]) +
    (matA[4, 4] * arrMpcX[5, 4]) +
    (matA[4, 5] * arrMpcX[5, 5]) +
    (matA[4, 6] * arrMpcX[5, 6]) +
    (matA[4, 7] * arrMpcX[5, 7]) +
    (matA[4, 8] * arrMpcX[5, 8]) +
    (matB[4, 1] * arrMpcU[5, 1]) +
    (matB[4, 2] * arrMpcU[5, 2]) +
    (matB[4, 3] * arrMpcU[5, 3]) +
    (matB[4, 4] * arrMpcU[5, 4]);
arrMpcX[6, 5] :=
    (matA[5, 1] * arrMpcX[5, 1]) +
    (matA[5, 2] * arrMpcX[5, 2]) +
    (matA[5, 3] * arrMpcX[5, 3]) +
    (matA[5, 4] * arrMpcX[5, 4]) +
    (matA[5, 5] * arrMpcX[5, 5]) +
    (matA[5, 6] * arrMpcX[5, 6]) +
    (matA[5, 7] * arrMpcX[5, 7]) +
    (matA[5, 8] * arrMpcX[5, 8]) +
    (matB[5, 1] * arrMpcU[5, 1]) +
    (matB[5, 2] * arrMpcU[5, 2]) +
    (matB[5, 3] * arrMpcU[5, 3]) +
    (matB[5, 4] * arrMpcU[5, 4]);
arrMpcX[6, 6] :=
    (matA[6, 1] * arrMpcX[5, 1]) +
    (matA[6, 2] * arrMpcX[5, 2]) +
    (matA[6, 3] * arrMpcX[5, 3]) +
    (matA[6, 4] * arrMpcX[5, 4]) +
    (matA[6, 5] * arrMpcX[5, 5]) +
    (matA[6, 6] * arrMpcX[5, 6]) +
    (matA[6, 7] * arrMpcX[5, 7]) +
    (matA[6, 8] * arrMpcX[5, 8]) +
    (matB[6, 1] * arrMpcU[5, 1]) +
    (matB[6, 2] * arrMpcU[5, 2]) +
    (matB[6, 3] * arrMpcU[5, 3]) +
    (matB[6, 4] * arrMpcU[5, 4]);
arrMpcX[6, 7] :=
    (matA[7, 1] * arrMpcX[5, 1]) +
    (matA[7, 2] * arrMpcX[5, 2]) +
    (matA[7, 3] * arrMpcX[5, 3]) +
    (matA[7, 4] * arrMpcX[5, 4]) +
    (matA[7, 5] * arrMpcX[5, 5]) +
    (matA[7, 6] * arrMpcX[5, 6]) +
    (matA[7, 7] * arrMpcX[5, 7]) +
    (matA[7, 8] * arrMpcX[5, 8]) +
    (matB[7, 1] * arrMpcU[5, 1]) +
    (matB[7, 2] * arrMpcU[5, 2]) +
    (matB[7, 3] * arrMpcU[5, 3]) +
    (matB[7, 4] * arrMpcU[5, 4]);
arrMpcX[6, 8] :=
    (matA[8, 1] * arrMpcX[5, 1]) +
    (matA[8, 2] * arrMpcX[5, 2]) +
    (matA[8, 3] * arrMpcX[5, 3]) +
    (matA[8, 4] * arrMpcX[5, 4]) +
    (matA[8, 5] * arrMpcX[5, 5]) +
    (matA[8, 6] * arrMpcX[5, 6]) +
    (matA[8, 7] * arrMpcX[5, 7]) +
    (matA[8, 8] * arrMpcX[5, 8]) +
    (matB[8, 1] * arrMpcU[5, 1]) +
    (matB[8, 2] * arrMpcU[5, 2]) +
    (matB[8, 3] * arrMpcU[5, 3]) +
    (matB[8, 4] * arrMpcU[5, 4]);

(* Final Rollout Step k=6: Evaluate state trajectory under updated control *)
arrMpcX[7, 1] :=
    (matA[1, 1] * arrMpcX[6, 1]) +
    (matA[1, 2] * arrMpcX[6, 2]) +
    (matA[1, 3] * arrMpcX[6, 3]) +
    (matA[1, 4] * arrMpcX[6, 4]) +
    (matA[1, 5] * arrMpcX[6, 5]) +
    (matA[1, 6] * arrMpcX[6, 6]) +
    (matA[1, 7] * arrMpcX[6, 7]) +
    (matA[1, 8] * arrMpcX[6, 8]) +
    (matB[1, 1] * arrMpcU[6, 1]) +
    (matB[1, 2] * arrMpcU[6, 2]) +
    (matB[1, 3] * arrMpcU[6, 3]) +
    (matB[1, 4] * arrMpcU[6, 4]);
arrMpcX[7, 2] :=
    (matA[2, 1] * arrMpcX[6, 1]) +
    (matA[2, 2] * arrMpcX[6, 2]) +
    (matA[2, 3] * arrMpcX[6, 3]) +
    (matA[2, 4] * arrMpcX[6, 4]) +
    (matA[2, 5] * arrMpcX[6, 5]) +
    (matA[2, 6] * arrMpcX[6, 6]) +
    (matA[2, 7] * arrMpcX[6, 7]) +
    (matA[2, 8] * arrMpcX[6, 8]) +
    (matB[2, 1] * arrMpcU[6, 1]) +
    (matB[2, 2] * arrMpcU[6, 2]) +
    (matB[2, 3] * arrMpcU[6, 3]) +
    (matB[2, 4] * arrMpcU[6, 4]);
arrMpcX[7, 3] :=
    (matA[3, 1] * arrMpcX[6, 1]) +
    (matA[3, 2] * arrMpcX[6, 2]) +
    (matA[3, 3] * arrMpcX[6, 3]) +
    (matA[3, 4] * arrMpcX[6, 4]) +
    (matA[3, 5] * arrMpcX[6, 5]) +
    (matA[3, 6] * arrMpcX[6, 6]) +
    (matA[3, 7] * arrMpcX[6, 7]) +
    (matA[3, 8] * arrMpcX[6, 8]) +
    (matB[3, 1] * arrMpcU[6, 1]) +
    (matB[3, 2] * arrMpcU[6, 2]) +
    (matB[3, 3] * arrMpcU[6, 3]) +
    (matB[3, 4] * arrMpcU[6, 4]);
arrMpcX[7, 4] :=
    (matA[4, 1] * arrMpcX[6, 1]) +
    (matA[4, 2] * arrMpcX[6, 2]) +
    (matA[4, 3] * arrMpcX[6, 3]) +
    (matA[4, 4] * arrMpcX[6, 4]) +
    (matA[4, 5] * arrMpcX[6, 5]) +
    (matA[4, 6] * arrMpcX[6, 6]) +
    (matA[4, 7] * arrMpcX[6, 7]) +
    (matA[4, 8] * arrMpcX[6, 8]) +
    (matB[4, 1] * arrMpcU[6, 1]) +
    (matB[4, 2] * arrMpcU[6, 2]) +
    (matB[4, 3] * arrMpcU[6, 3]) +
    (matB[4, 4] * arrMpcU[6, 4]);
arrMpcX[7, 5] :=
    (matA[5, 1] * arrMpcX[6, 1]) +
    (matA[5, 2] * arrMpcX[6, 2]) +
    (matA[5, 3] * arrMpcX[6, 3]) +
    (matA[5, 4] * arrMpcX[6, 4]) +
    (matA[5, 5] * arrMpcX[6, 5]) +
    (matA[5, 6] * arrMpcX[6, 6]) +
    (matA[5, 7] * arrMpcX[6, 7]) +
    (matA[5, 8] * arrMpcX[6, 8]) +
    (matB[5, 1] * arrMpcU[6, 1]) +
    (matB[5, 2] * arrMpcU[6, 2]) +
    (matB[5, 3] * arrMpcU[6, 3]) +
    (matB[5, 4] * arrMpcU[6, 4]);
arrMpcX[7, 6] :=
    (matA[6, 1] * arrMpcX[6, 1]) +
    (matA[6, 2] * arrMpcX[6, 2]) +
    (matA[6, 3] * arrMpcX[6, 3]) +
    (matA[6, 4] * arrMpcX[6, 4]) +
    (matA[6, 5] * arrMpcX[6, 5]) +
    (matA[6, 6] * arrMpcX[6, 6]) +
    (matA[6, 7] * arrMpcX[6, 7]) +
    (matA[6, 8] * arrMpcX[6, 8]) +
    (matB[6, 1] * arrMpcU[6, 1]) +
    (matB[6, 2] * arrMpcU[6, 2]) +
    (matB[6, 3] * arrMpcU[6, 3]) +
    (matB[6, 4] * arrMpcU[6, 4]);
arrMpcX[7, 7] :=
    (matA[7, 1] * arrMpcX[6, 1]) +
    (matA[7, 2] * arrMpcX[6, 2]) +
    (matA[7, 3] * arrMpcX[6, 3]) +
    (matA[7, 4] * arrMpcX[6, 4]) +
    (matA[7, 5] * arrMpcX[6, 5]) +
    (matA[7, 6] * arrMpcX[6, 6]) +
    (matA[7, 7] * arrMpcX[6, 7]) +
    (matA[7, 8] * arrMpcX[6, 8]) +
    (matB[7, 1] * arrMpcU[6, 1]) +
    (matB[7, 2] * arrMpcU[6, 2]) +
    (matB[7, 3] * arrMpcU[6, 3]) +
    (matB[7, 4] * arrMpcU[6, 4]);
arrMpcX[7, 8] :=
    (matA[8, 1] * arrMpcX[6, 1]) +
    (matA[8, 2] * arrMpcX[6, 2]) +
    (matA[8, 3] * arrMpcX[6, 3]) +
    (matA[8, 4] * arrMpcX[6, 4]) +
    (matA[8, 5] * arrMpcX[6, 5]) +
    (matA[8, 6] * arrMpcX[6, 6]) +
    (matA[8, 7] * arrMpcX[6, 7]) +
    (matA[8, 8] * arrMpcX[6, 8]) +
    (matB[8, 1] * arrMpcU[6, 1]) +
    (matB[8, 2] * arrMpcU[6, 2]) +
    (matB[8, 3] * arrMpcU[6, 3]) +
    (matB[8, 4] * arrMpcU[6, 4]);

(* Final Rollout Step k=7: Evaluate state trajectory under updated control *)
arrMpcX[8, 1] :=
    (matA[1, 1] * arrMpcX[7, 1]) +
    (matA[1, 2] * arrMpcX[7, 2]) +
    (matA[1, 3] * arrMpcX[7, 3]) +
    (matA[1, 4] * arrMpcX[7, 4]) +
    (matA[1, 5] * arrMpcX[7, 5]) +
    (matA[1, 6] * arrMpcX[7, 6]) +
    (matA[1, 7] * arrMpcX[7, 7]) +
    (matA[1, 8] * arrMpcX[7, 8]) +
    (matB[1, 1] * arrMpcU[7, 1]) +
    (matB[1, 2] * arrMpcU[7, 2]) +
    (matB[1, 3] * arrMpcU[7, 3]) +
    (matB[1, 4] * arrMpcU[7, 4]);
arrMpcX[8, 2] :=
    (matA[2, 1] * arrMpcX[7, 1]) +
    (matA[2, 2] * arrMpcX[7, 2]) +
    (matA[2, 3] * arrMpcX[7, 3]) +
    (matA[2, 4] * arrMpcX[7, 4]) +
    (matA[2, 5] * arrMpcX[7, 5]) +
    (matA[2, 6] * arrMpcX[7, 6]) +
    (matA[2, 7] * arrMpcX[7, 7]) +
    (matA[2, 8] * arrMpcX[7, 8]) +
    (matB[2, 1] * arrMpcU[7, 1]) +
    (matB[2, 2] * arrMpcU[7, 2]) +
    (matB[2, 3] * arrMpcU[7, 3]) +
    (matB[2, 4] * arrMpcU[7, 4]);
arrMpcX[8, 3] :=
    (matA[3, 1] * arrMpcX[7, 1]) +
    (matA[3, 2] * arrMpcX[7, 2]) +
    (matA[3, 3] * arrMpcX[7, 3]) +
    (matA[3, 4] * arrMpcX[7, 4]) +
    (matA[3, 5] * arrMpcX[7, 5]) +
    (matA[3, 6] * arrMpcX[7, 6]) +
    (matA[3, 7] * arrMpcX[7, 7]) +
    (matA[3, 8] * arrMpcX[7, 8]) +
    (matB[3, 1] * arrMpcU[7, 1]) +
    (matB[3, 2] * arrMpcU[7, 2]) +
    (matB[3, 3] * arrMpcU[7, 3]) +
    (matB[3, 4] * arrMpcU[7, 4]);
arrMpcX[8, 4] :=
    (matA[4, 1] * arrMpcX[7, 1]) +
    (matA[4, 2] * arrMpcX[7, 2]) +
    (matA[4, 3] * arrMpcX[7, 3]) +
    (matA[4, 4] * arrMpcX[7, 4]) +
    (matA[4, 5] * arrMpcX[7, 5]) +
    (matA[4, 6] * arrMpcX[7, 6]) +
    (matA[4, 7] * arrMpcX[7, 7]) +
    (matA[4, 8] * arrMpcX[7, 8]) +
    (matB[4, 1] * arrMpcU[7, 1]) +
    (matB[4, 2] * arrMpcU[7, 2]) +
    (matB[4, 3] * arrMpcU[7, 3]) +
    (matB[4, 4] * arrMpcU[7, 4]);
arrMpcX[8, 5] :=
    (matA[5, 1] * arrMpcX[7, 1]) +
    (matA[5, 2] * arrMpcX[7, 2]) +
    (matA[5, 3] * arrMpcX[7, 3]) +
    (matA[5, 4] * arrMpcX[7, 4]) +
    (matA[5, 5] * arrMpcX[7, 5]) +
    (matA[5, 6] * arrMpcX[7, 6]) +
    (matA[5, 7] * arrMpcX[7, 7]) +
    (matA[5, 8] * arrMpcX[7, 8]) +
    (matB[5, 1] * arrMpcU[7, 1]) +
    (matB[5, 2] * arrMpcU[7, 2]) +
    (matB[5, 3] * arrMpcU[7, 3]) +
    (matB[5, 4] * arrMpcU[7, 4]);
arrMpcX[8, 6] :=
    (matA[6, 1] * arrMpcX[7, 1]) +
    (matA[6, 2] * arrMpcX[7, 2]) +
    (matA[6, 3] * arrMpcX[7, 3]) +
    (matA[6, 4] * arrMpcX[7, 4]) +
    (matA[6, 5] * arrMpcX[7, 5]) +
    (matA[6, 6] * arrMpcX[7, 6]) +
    (matA[6, 7] * arrMpcX[7, 7]) +
    (matA[6, 8] * arrMpcX[7, 8]) +
    (matB[6, 1] * arrMpcU[7, 1]) +
    (matB[6, 2] * arrMpcU[7, 2]) +
    (matB[6, 3] * arrMpcU[7, 3]) +
    (matB[6, 4] * arrMpcU[7, 4]);
arrMpcX[8, 7] :=
    (matA[7, 1] * arrMpcX[7, 1]) +
    (matA[7, 2] * arrMpcX[7, 2]) +
    (matA[7, 3] * arrMpcX[7, 3]) +
    (matA[7, 4] * arrMpcX[7, 4]) +
    (matA[7, 5] * arrMpcX[7, 5]) +
    (matA[7, 6] * arrMpcX[7, 6]) +
    (matA[7, 7] * arrMpcX[7, 7]) +
    (matA[7, 8] * arrMpcX[7, 8]) +
    (matB[7, 1] * arrMpcU[7, 1]) +
    (matB[7, 2] * arrMpcU[7, 2]) +
    (matB[7, 3] * arrMpcU[7, 3]) +
    (matB[7, 4] * arrMpcU[7, 4]);
arrMpcX[8, 8] :=
    (matA[8, 1] * arrMpcX[7, 1]) +
    (matA[8, 2] * arrMpcX[7, 2]) +
    (matA[8, 3] * arrMpcX[7, 3]) +
    (matA[8, 4] * arrMpcX[7, 4]) +
    (matA[8, 5] * arrMpcX[7, 5]) +
    (matA[8, 6] * arrMpcX[7, 6]) +
    (matA[8, 7] * arrMpcX[7, 7]) +
    (matA[8, 8] * arrMpcX[7, 8]) +
    (matB[8, 1] * arrMpcU[7, 1]) +
    (matB[8, 2] * arrMpcU[7, 2]) +
    (matB[8, 3] * arrMpcU[7, 3]) +
    (matB[8, 4] * arrMpcU[7, 4]);

rMpcCostJ := 0.0;
(* Cost contribution at stage k=0 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[0, 1] - vecX_Ref[1]) * (arrMpcX[0, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[0, 2] - vecX_Ref[2]) * (arrMpcX[0, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[0, 3] - vecX_Ref[3]) * (arrMpcX[0, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[0, 4] - vecX_Ref[4]) * (arrMpcX[0, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[0, 5] - vecX_Ref[5]) * (arrMpcX[0, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[0, 6] - vecX_Ref[6]) * (arrMpcX[0, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[0, 7] - vecX_Ref[7]) * (arrMpcX[0, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[0, 8] - vecX_Ref[8]) * (arrMpcX[0, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[0, 1] * arrMpcU[0, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[0, 2] * arrMpcU[0, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[0, 3] * arrMpcU[0, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[0, 4] * arrMpcU[0, 4]);
(* Cost contribution at stage k=1 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[1, 1] - vecX_Ref[1]) * (arrMpcX[1, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[1, 2] - vecX_Ref[2]) * (arrMpcX[1, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[1, 3] - vecX_Ref[3]) * (arrMpcX[1, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[1, 4] - vecX_Ref[4]) * (arrMpcX[1, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[1, 5] - vecX_Ref[5]) * (arrMpcX[1, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[1, 6] - vecX_Ref[6]) * (arrMpcX[1, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[1, 7] - vecX_Ref[7]) * (arrMpcX[1, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[1, 8] - vecX_Ref[8]) * (arrMpcX[1, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[1, 1] * arrMpcU[1, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[1, 2] * arrMpcU[1, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[1, 3] * arrMpcU[1, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[1, 4] * arrMpcU[1, 4]);
(* Cost contribution at stage k=2 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[2, 1] - vecX_Ref[1]) * (arrMpcX[2, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[2, 2] - vecX_Ref[2]) * (arrMpcX[2, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[2, 3] - vecX_Ref[3]) * (arrMpcX[2, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[2, 4] - vecX_Ref[4]) * (arrMpcX[2, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[2, 5] - vecX_Ref[5]) * (arrMpcX[2, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[2, 6] - vecX_Ref[6]) * (arrMpcX[2, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[2, 7] - vecX_Ref[7]) * (arrMpcX[2, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[2, 8] - vecX_Ref[8]) * (arrMpcX[2, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[2, 1] * arrMpcU[2, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[2, 2] * arrMpcU[2, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[2, 3] * arrMpcU[2, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[2, 4] * arrMpcU[2, 4]);
(* Cost contribution at stage k=3 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[3, 1] - vecX_Ref[1]) * (arrMpcX[3, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[3, 2] - vecX_Ref[2]) * (arrMpcX[3, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[3, 3] - vecX_Ref[3]) * (arrMpcX[3, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[3, 4] - vecX_Ref[4]) * (arrMpcX[3, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[3, 5] - vecX_Ref[5]) * (arrMpcX[3, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[3, 6] - vecX_Ref[6]) * (arrMpcX[3, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[3, 7] - vecX_Ref[7]) * (arrMpcX[3, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[3, 8] - vecX_Ref[8]) * (arrMpcX[3, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[3, 1] * arrMpcU[3, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[3, 2] * arrMpcU[3, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[3, 3] * arrMpcU[3, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[3, 4] * arrMpcU[3, 4]);
(* Cost contribution at stage k=4 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[4, 1] - vecX_Ref[1]) * (arrMpcX[4, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[4, 2] - vecX_Ref[2]) * (arrMpcX[4, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[4, 3] - vecX_Ref[3]) * (arrMpcX[4, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[4, 4] - vecX_Ref[4]) * (arrMpcX[4, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[4, 5] - vecX_Ref[5]) * (arrMpcX[4, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[4, 6] - vecX_Ref[6]) * (arrMpcX[4, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[4, 7] - vecX_Ref[7]) * (arrMpcX[4, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[4, 8] - vecX_Ref[8]) * (arrMpcX[4, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[4, 1] * arrMpcU[4, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[4, 2] * arrMpcU[4, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[4, 3] * arrMpcU[4, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[4, 4] * arrMpcU[4, 4]);
(* Cost contribution at stage k=5 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[5, 1] - vecX_Ref[1]) * (arrMpcX[5, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[5, 2] - vecX_Ref[2]) * (arrMpcX[5, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[5, 3] - vecX_Ref[3]) * (arrMpcX[5, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[5, 4] - vecX_Ref[4]) * (arrMpcX[5, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[5, 5] - vecX_Ref[5]) * (arrMpcX[5, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[5, 6] - vecX_Ref[6]) * (arrMpcX[5, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[5, 7] - vecX_Ref[7]) * (arrMpcX[5, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[5, 8] - vecX_Ref[8]) * (arrMpcX[5, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[5, 1] * arrMpcU[5, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[5, 2] * arrMpcU[5, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[5, 3] * arrMpcU[5, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[5, 4] * arrMpcU[5, 4]);
(* Cost contribution at stage k=6 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[6, 1] - vecX_Ref[1]) * (arrMpcX[6, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[6, 2] - vecX_Ref[2]) * (arrMpcX[6, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[6, 3] - vecX_Ref[3]) * (arrMpcX[6, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[6, 4] - vecX_Ref[4]) * (arrMpcX[6, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[6, 5] - vecX_Ref[5]) * (arrMpcX[6, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[6, 6] - vecX_Ref[6]) * (arrMpcX[6, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[6, 7] - vecX_Ref[7]) * (arrMpcX[6, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[6, 8] - vecX_Ref[8]) * (arrMpcX[6, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[6, 1] * arrMpcU[6, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[6, 2] * arrMpcU[6, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[6, 3] * arrMpcU[6, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[6, 4] * arrMpcU[6, 4]);
(* Cost contribution at stage k=7 *)
rMpcCostJ := rMpcCostJ + (matQ[1, 1] * (arrMpcX[7, 1] - vecX_Ref[1]) * (arrMpcX[7, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matQ[2, 2] * (arrMpcX[7, 2] - vecX_Ref[2]) * (arrMpcX[7, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matQ[3, 3] * (arrMpcX[7, 3] - vecX_Ref[3]) * (arrMpcX[7, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matQ[4, 4] * (arrMpcX[7, 4] - vecX_Ref[4]) * (arrMpcX[7, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matQ[5, 5] * (arrMpcX[7, 5] - vecX_Ref[5]) * (arrMpcX[7, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matQ[6, 6] * (arrMpcX[7, 6] - vecX_Ref[6]) * (arrMpcX[7, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matQ[7, 7] * (arrMpcX[7, 7] - vecX_Ref[7]) * (arrMpcX[7, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matQ[8, 8] * (arrMpcX[7, 8] - vecX_Ref[8]) * (arrMpcX[7, 8] - vecX_Ref[8]));
rMpcCostJ := rMpcCostJ + (matR[1, 1] * arrMpcU[7, 1] * arrMpcU[7, 1]);
rMpcCostJ := rMpcCostJ + (matR[2, 2] * arrMpcU[7, 2] * arrMpcU[7, 2]);
rMpcCostJ := rMpcCostJ + (matR[3, 3] * arrMpcU[7, 3] * arrMpcU[7, 3]);
rMpcCostJ := rMpcCostJ + (matR[4, 4] * arrMpcU[7, 4] * arrMpcU[7, 4]);
(* Terminal state cost contribution at k=8 *)
rMpcCostJ := rMpcCostJ + (matP[1, 1] * (arrMpcX[8, 1] - vecX_Ref[1]) * (arrMpcX[8, 1] - vecX_Ref[1]));
rMpcCostJ := rMpcCostJ + (matP[2, 2] * (arrMpcX[8, 2] - vecX_Ref[2]) * (arrMpcX[8, 2] - vecX_Ref[2]));
rMpcCostJ := rMpcCostJ + (matP[3, 3] * (arrMpcX[8, 3] - vecX_Ref[3]) * (arrMpcX[8, 3] - vecX_Ref[3]));
rMpcCostJ := rMpcCostJ + (matP[4, 4] * (arrMpcX[8, 4] - vecX_Ref[4]) * (arrMpcX[8, 4] - vecX_Ref[4]));
rMpcCostJ := rMpcCostJ + (matP[5, 5] * (arrMpcX[8, 5] - vecX_Ref[5]) * (arrMpcX[8, 5] - vecX_Ref[5]));
rMpcCostJ := rMpcCostJ + (matP[6, 6] * (arrMpcX[8, 6] - vecX_Ref[6]) * (arrMpcX[8, 6] - vecX_Ref[6]));
rMpcCostJ := rMpcCostJ + (matP[7, 7] * (arrMpcX[8, 7] - vecX_Ref[7]) * (arrMpcX[8, 7] - vecX_Ref[7]));
rMpcCostJ := rMpcCostJ + (matP[8, 8] * (arrMpcX[8, 8] - vecX_Ref[8]) * (arrMpcX[8, 8] - vecX_Ref[8]));

(* --- Apply First-Step Optimal Control u[0|t] with Actuator Slew-Rate Clamping --- *)
IF (iPackMLState = 5) AND bCmdDynoDriveEnable AND NOT bSafetyTripActive THEN
    (* Slew-rate clamp actuator #1: rCmdDynoTorqueLimit_Nm [Nm] *)
    rTmp1 := arrMpcU[0, 1] - rCmdDynoTorqueLimit_Nm;
    IF rTmp1 > vecDu_SlewMax[1] THEN
        rCmdDynoTorqueLimit_Nm := rCmdDynoTorqueLimit_Nm + vecDu_SlewMax[1];
    ELSIF rTmp1 < (-vecDu_SlewMax[1]) THEN
        rCmdDynoTorqueLimit_Nm := rCmdDynoTorqueLimit_Nm - vecDu_SlewMax[1];
    ELSE
        rCmdDynoTorqueLimit_Nm := arrMpcU[0, 1];
    END_IF;
    IF rCmdDynoTorqueLimit_Nm < vecU_Min[1] THEN
        rCmdDynoTorqueLimit_Nm := vecU_Min[1];
    ELSIF rCmdDynoTorqueLimit_Nm > vecU_Max[1] THEN
        rCmdDynoTorqueLimit_Nm := vecU_Max[1];
    END_IF;
    (* Slew-rate clamp actuator #2: rCmdOilPumpVFD_pct [pct] *)
    rTmp1 := arrMpcU[0, 2] - rCmdOilPumpVFD_pct;
    IF rTmp1 > vecDu_SlewMax[2] THEN
        rCmdOilPumpVFD_pct := rCmdOilPumpVFD_pct + vecDu_SlewMax[2];
    ELSIF rTmp1 < (-vecDu_SlewMax[2]) THEN
        rCmdOilPumpVFD_pct := rCmdOilPumpVFD_pct - vecDu_SlewMax[2];
    ELSE
        rCmdOilPumpVFD_pct := arrMpcU[0, 2];
    END_IF;
    IF rCmdOilPumpVFD_pct < vecU_Min[2] THEN
        rCmdOilPumpVFD_pct := vecU_Min[2];
    ELSIF rCmdOilPumpVFD_pct > vecU_Max[2] THEN
        rCmdOilPumpVFD_pct := vecU_Max[2];
    END_IF;
    (* Slew-rate clamp actuator #3: rCmdCoolantValve_pct [pct] *)
    rTmp1 := arrMpcU[0, 3] - rCmdCoolantValve_pct;
    IF rTmp1 > vecDu_SlewMax[3] THEN
        rCmdCoolantValve_pct := rCmdCoolantValve_pct + vecDu_SlewMax[3];
    ELSIF rTmp1 < (-vecDu_SlewMax[3]) THEN
        rCmdCoolantValve_pct := rCmdCoolantValve_pct - vecDu_SlewMax[3];
    ELSE
        rCmdCoolantValve_pct := arrMpcU[0, 3];
    END_IF;
    IF rCmdCoolantValve_pct < vecU_Min[3] THEN
        rCmdCoolantValve_pct := vecU_Min[3];
    ELSIF rCmdCoolantValve_pct > vecU_Max[3] THEN
        rCmdCoolantValve_pct := vecU_Max[3];
    END_IF;
    (* Slew-rate clamp actuator #4: rCmdFuelRailPrV_pct [pct] *)
    rTmp1 := arrMpcU[0, 4] - rCmdFuelRailPrV_pct;
    IF rTmp1 > vecDu_SlewMax[4] THEN
        rCmdFuelRailPrV_pct := rCmdFuelRailPrV_pct + vecDu_SlewMax[4];
    ELSIF rTmp1 < (-vecDu_SlewMax[4]) THEN
        rCmdFuelRailPrV_pct := rCmdFuelRailPrV_pct - vecDu_SlewMax[4];
    ELSE
        rCmdFuelRailPrV_pct := arrMpcU[0, 4];
    END_IF;
    IF rCmdFuelRailPrV_pct < vecU_Min[4] THEN
        rCmdFuelRailPrV_pct := vecU_Min[4];
    ELSIF rCmdFuelRailPrV_pct > vecU_Max[4] THEN
        rCmdFuelRailPrV_pct := vecU_Max[4];
    END_IF;
    rCmdDynoSpeedSetpoint_RPM := rTargetDynoSpeed_RPM;
ELSE
    (* Non-EXECUTE or Safety-Tripped State: Zero motoring torque & ramp down *)
    rCmdDynoSpeedSetpoint_RPM := 0.0;
    rCmdDynoTorqueLimit_Nm    := 0.0;
    rCmdOilPumpVFD_pct        := 0.0;
    rCmdCoolantValve_pct      := 0.0;
    rCmdFuelRailPrV_pct       := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC ANSI/ISA-88 PACKML FINITE STATE MACHINE      *)
(*   States 0..16 with High-Speed Pneumatic Fluid Docking & 8-Step Cold-Test    *)
(* ============================================================================ *)
rPackMLStateTimer_ms := rPackMLStateTimer_ms + rCycleTime_ms;

(* Global Safety Abort Override into PackML State 7 (ABORTING) *)
IF (bSafetyTripActive OR bCmdAbort) AND (iPackMLState <> 7) AND (iPackMLState <> 8) THEN
    iPackMLState := 7;
    rPackMLStateTimer_ms := 0.0;
    iExecuteSubStep := 0;
END_IF;

CASE iPackMLState OF
    0: (* UNDEFINED -> Automatic transition to STOPPED *)
        bCmdDynoDriveEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        bCmdPneumaticOilDockExtend := FALSE;
        bCmdPneumaticCoolantDockExtend := FALSE;
        bCmdPneumaticFuelDockExtend := FALSE;
        bCmdSplineCouplerExtend := FALSE;
        iPackMLState := 1;
        rPackMLStateTimer_ms := 0.0;

    1: (* STOPPED *)
        bCmdDynoDriveEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        bCmdEnclosureGuardLock := FALSE;
        bCmdPurgeVacuumValve := FALSE;
        bCmdPurgeAirBlast := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        rTargetOilPress_bar := 0.0;
        IF bCmdReset AND NOT bSafetyTripActive THEN
            iPackMLState := 14; (* Transition to RESETTING *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    2: (* STARTING: Lock Enclosure, Engage Spline & Pneumatic Fluid Docking *)
        bCmdEnclosureGuardLock := TRUE;
        IF bEnclosureDoorLocked_ChA AND bEnclosureDoorLocked_ChB AND bEnginePalletClamped THEN
            bCmdSplineCouplerExtend := TRUE;
            bCmdPneumaticOilDockExtend := TRUE;
            bCmdPneumaticCoolantDockExtend := TRUE;
            bCmdPneumaticFuelDockExtend := TRUE;
        END_IF;

        IF bOilDockLocked_Ch1 AND bOilDockLocked_Ch2 AND bCoolantDockLocked_Ch1 AND bCoolantDockLocked_Ch2 AND bFuelRailDockLocked_Ch1 AND bFuelRailDockLocked_Ch2 AND bSplineCouplerEngaged THEN
            rDockSealVerifyTimer_ms := rDockSealVerifyTimer_ms + rCycleTime_ms;
            IF (rDockSealVerifyTimer_ms >= 500.0) AND (rPneumaticDockSupply_bar >= 5.5) THEN
                bCmdSafetySTO_Release := TRUE;
                IF NOT bDynoSTO_Active_ChA AND NOT bDynoSTO_Active_ChB AND bDynoDriveReady THEN
                    bCmdDynoDriveEnable := TRUE;
                    iExecuteSubStep := 10;
                    rExecuteStepTimer_ms := 0.0;
                    iPackMLState := 5; (* Transition to EXECUTE *)
                    rPackMLStateTimer_ms := 0.0;
                END_IF;
            END_IF;
        ELSE
            rDockSealVerifyTimer_ms := 0.0;
            IF rPackMLStateTimer_ms > 8000.0 THEN
                (* Pneumatic docking timeout -> transition to ABORTING *)
                iPackMLState := 7;
                rPackMLStateTimer_ms := 0.0;
            END_IF;
        END_IF;
        IF bCmdStop THEN
            iPackMLState := 6;
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    3: (* IDLE: Ready for Automated Cold Test Cycle *)
        bCmdDynoDriveEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        IF bCmdStart AND NOT bSafetyTripActive AND bEnginePalletClamped THEN
            bTestPassFlag := FALSE;
            bTestFailFlag := FALSE;
            rDockSealVerifyTimer_ms := 0.0;
            iPackMLState := 2; (* Transition to STARTING *)
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdStop THEN
            iPackMLState := 6;
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    4: (* SUSPENDED: Waiting for Upstream Cell or Fluid Conditioning *)
        rTargetDynoSpeed_RPM := 0.0;
        IF bCmdUnsuspend THEN
            iPackMLState := 13; (* UNSUSPENDING *)
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdStop THEN
            iPackMLState := 6;
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    5: (* EXECUTE: 8-Stage Deterministic Cold Engine Motoring & Acoustic FFT Sequence *)
        rExecuteStepTimer_ms := rExecuteStepTimer_ms + rCycleTime_ms;
        IF bCmdStop THEN
            iPackMLState := 6;
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdHold THEN
            iPackMLState := 9;
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdSuspend THEN
            iPackMLState := 12;
            rPackMLStateTimer_ms := 0.0;
        ELSE
            CASE iExecuteSubStep OF
                10: (* SubStep 10: Optical Encoder Z-Pulse Sync & 250 [rpm] Breakaway *)
                    rTargetDynoSpeed_RPM := 250.0;
                    rTargetOilPress_bar := 2.8;
                    rTargetCoolantTemp_degC := 40.0;
                    rTargetFuelRail_bar := 0.5;
                    IF (ABS(rDynoSpeedFeedback_RPM - 250.0) <= 15.0) AND bCrankEncoderValid AND (rExecuteStepTimer_ms >= 1500.0) THEN
                        (* Clear per-cylinder compression buffers prior to sweep *)
                        FOR idxA := 1 TO 4 DO
                            arrCylPeakRecorded[idxA] := 0.0;
                            arrCylMinExhaust[idxA] := 5.0;
                        END_FOR;
                        FOR idxA := 1 TO 16 DO
                            arrOrderPeakHold[idxA] := 0.0;
                        END_FOR;
                        iExecuteSubStep := 20;
                        rExecuteStepTimer_ms := 0.0;
                    ELSIF rExecuteStepTimer_ms > 6000.0 THEN
                        bTestFailFlag := TRUE;
                        iPackMLState := 15;
                        rPackMLStateTimer_ms := 0.0;
                    END_IF;

                20: (* SubStep 20: 450 [rpm] Lube Oil Gallery Pre-Lube & Pressure Stabilization *)
                    rTargetDynoSpeed_RPM := 450.0;
                    rTargetOilPress_bar := 4.2;
                    rTargetCoolantTemp_degC := 40.0;
                    IF rOilPressVoted_bar >= 3.2 THEN
                        rPreLubeHoldTimer_ms := rPreLubeHoldTimer_ms + rCycleTime_ms;
                    ELSE
                        rPreLubeHoldTimer_ms := 0.0;
                    END_IF;
                    IF (rPreLubeHoldTimer_ms >= 2000.0) AND (rOilFlow_Lpm >= 8.5) THEN
                        rFuelRailStartPress_bar := rFuelRailTestPress_bar;
                        iExecuteSubStep := 30;
                        rExecuteStepTimer_ms := 0.0;
                    ELSIF rExecuteStepTimer_ms > 8000.0 THEN
                        bTestFailFlag := TRUE;
                        iPackMLState := 15;
                        rPackMLStateTimer_ms := 0.0;
                    END_IF;

                30: (* SubStep 30: 300 [rpm] Fuel Rail Pressure Decay & Seal Integrity Check *)
                    rTargetDynoSpeed_RPM := 300.0;
                    rTargetOilPress_bar := 4.0;
                    rTargetFuelRail_bar := 3.5;
                    IF rExecuteStepTimer_ms >= 2500.0 THEN
                        rFuelRailDecayRate_bar_s := (rFuelRailStartPress_bar - rFuelRailTestPress_bar) / 2.5;
                        IF (rFuelRailTestPress_bar >= 3.10) AND (ABS(rFuelRailDecayRate_bar_s) <= 0.08) THEN
                            iExecuteSubStep := 40;
                            rExecuteStepTimer_ms := 0.0;
                        ELSE
                            bTestFailFlag := TRUE;
                            iExecuteSubStep := 80;
                            rExecuteStepTimer_ms := 0.0;
                        END_IF;
                    END_IF;

                40: (* SubStep 40: 900 [rpm] Piezo In-Cylinder Compression & Balance Verification *)
                    rTargetDynoSpeed_RPM := 900.0;
                    rTargetOilPress_bar := 4.4;
                    IF (ABS(rDynoSpeedFeedback_RPM - 900.0) <= 20.0) AND (rExecuteStepTimer_ms >= 3500.0) THEN
                        IF (rCylPeakPressVoted_bar >= 16.5) AND (rCylImbalanceDelta_bar <= 1.8) THEN
                            iExecuteSubStep := 50;
                            rExecuteStepTimer_ms := 0.0;
                        ELSE
                            bTestFailFlag := TRUE;
                            iExecuteSubStep := 80;
                            rExecuteStepTimer_ms := 0.0;
                        END_IF;
                    END_IF;

                50: (* SubStep 50: 1800 [rpm] Valve Lash (8x) & Timing Chain (10x) Acoustic Sweep *)
                    rTargetDynoSpeed_RPM := 1800.0;
                    rTargetOilPress_bar := 4.8;
                    IF (ABS(rDynoSpeedFeedback_RPM - 1800.0) <= 30.0) AND (rExecuteStepTimer_ms >= 4000.0) THEN
                        iExecuteSubStep := 60;
                        rExecuteStepTimer_ms := 0.0;
                    END_IF;

                60: (* SubStep 60: 3200 [rpm] Bearing Clearance (2.5x) & Piston Slap (16x) NVH Sweep *)
                    rTargetDynoSpeed_RPM := 3200.0;
                    rTargetOilPress_bar := 5.2;
                    IF (ABS(rDynoSpeedFeedback_RPM - 3200.0) <= 45.0) AND (rExecuteStepTimer_ms >= 4000.0) THEN
                        iExecuteSubStep := 70;
                        rExecuteStepTimer_ms := 0.0;
                    END_IF;

                70: (* SubStep 70: 3200->600 [rpm] Coast-Down Parasitic Friction Torque Capture *)
                    rTargetDynoSpeed_RPM := 600.0;
                    rTargetOilPress_bar := 3.8;
                    IF (rDynoSpeedFeedback_RPM >= 1450.0) AND (rDynoSpeedFeedback_RPM <= 1550.0) THEN
                        rCoastDownFriction_Nm := ABS(rTorqueVoted_Nm);
                    END_IF;
                    IF (rDynoSpeedFeedback_RPM <= 650.0) OR (rExecuteStepTimer_ms >= 4500.0) THEN
                        iExecuteSubStep := 80;
                        rExecuteStepTimer_ms := 0.0;
                    END_IF;

                80: (* SubStep 80: Final End-Of-Line Pass/Fail NVH & Thermodynamic Verdict *)
                    rTargetDynoSpeed_RPM := 0.0;
                    IF bFaultValveLashExcess OR bFaultTimingChainNoise OR bFaultBearingClearance OR bFaultCompressionLeak OR bTestFailFlag THEN
                        bTestPassFlag := FALSE;
                        bTestFailFlag := TRUE;
                    ELSIF (rCoastDownFriction_Nm <= 48.0) AND (rOverallAcousticRMS_dB <= 89.5) AND (rCylPeakPressVoted_bar >= 16.5) THEN
                        bTestPassFlag := TRUE;
                        bTestFailFlag := FALSE;
                    ELSE
                        bTestPassFlag := FALSE;
                        bTestFailFlag := TRUE;
                    END_IF;
                    iPackMLState := 15; (* Transition to COMPLETING *)
                    rPackMLStateTimer_ms := 0.0;

                ELSE
                    iExecuteSubStep := 10;
                    rExecuteStepTimer_ms := 0.0;
            END_CASE;
        END_IF;

    6: (* STOPPING: Controlled Dyno Ramp-Down & Fluid Depressurization *)
        rTargetDynoSpeed_RPM := 0.0;
        rTargetOilPress_bar := 0.0;
        IF rDynoSpeedFeedback_RPM <= 10.0 THEN
            bCmdDynoDriveEnable := FALSE;
            bCmdSafetySTO_Release := FALSE;
            bCmdPneumaticOilDockExtend := FALSE;
            bCmdPneumaticCoolantDockExtend := FALSE;
            bCmdPneumaticFuelDockExtend := FALSE;
            bCmdSplineCouplerExtend := FALSE;
            iPackMLState := 1; (* Transition to STOPPED *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    7: (* ABORTING: Immediate Torque Zero, STO Assert & Safety Ramp *)
        bCmdDynoDriveEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        rTargetDynoSpeed_RPM := 0.0;
        rTargetOilPress_bar := 0.0;
        bCmdPurgeVacuumValve := FALSE;
        bCmdPurgeAirBlast := FALSE;
        IF (rDynoSpeedFeedback_RPM <= 15.0) AND bDynoSTO_Active_ChA AND bDynoSTO_Active_ChB THEN
            bCmdPneumaticOilDockExtend := FALSE;
            bCmdPneumaticCoolantDockExtend := FALSE;
            bCmdPneumaticFuelDockExtend := FALSE;
            bCmdSplineCouplerExtend := FALSE;
            iPackMLState := 8; (* Transition to ABORTED *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    8: (* ABORTED: Safe Post-Trip State awaiting Clear Command *)
        bCmdDynoDriveEnable := FALSE;
        bCmdSafetySTO_Release := FALSE;
        bCmdEnclosureGuardLock := FALSE;
        IF bCmdClear AND NOT bSafetyTripActive THEN
            iPackMLState := 1; (* Transition to STOPPED *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    9: (* HOLDING: Decelerate to Safe Hold Speed 0 [rpm] *)
        rTargetDynoSpeed_RPM := 0.0;
        IF rDynoSpeedFeedback_RPM <= 10.0 THEN
            iPackMLState := 10; (* HELD *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    10: (* HELD *)
        rTargetDynoSpeed_RPM := 0.0;
        IF bCmdUnhold THEN
            iPackMLState := 11; (* UNHOLDING *)
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdStop THEN
            iPackMLState := 6;
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    11: (* UNHOLDING *)
        IF rPackMLStateTimer_ms >= 300.0 THEN
            iPackMLState := 5; (* Resume EXECUTE *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    12: (* SUSPENDING *)
        rTargetDynoSpeed_RPM := 0.0;
        IF rDynoSpeedFeedback_RPM <= 10.0 THEN
            iPackMLState := 4; (* SUSPENDED *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    13: (* UNSUSPENDING *)
        IF rPackMLStateTimer_ms >= 300.0 THEN
            iPackMLState := 5; (* Resume EXECUTE *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    14: (* RESETTING: Clear Latches, Initialize Buffers & Prepare Stand *)
        bTestPassFlag := FALSE;
        bTestFailFlag := FALSE;
        bFaultValveLashExcess := FALSE;
        bFaultTimingChainNoise := FALSE;
        bFaultBearingClearance := FALSE;
        bFaultCompressionLeak := FALSE;
        rPreLubeHoldTimer_ms := 0.0;
        rDockSealVerifyTimer_ms := 0.0;
        FOR idxA := 1 TO 4 DO
            arrTmrFaultLatched[idxA] := FALSE;
            arrCylPeakRecorded[idxA] := 0.0;
        END_FOR;
        IF rPackMLStateTimer_ms >= 400.0 THEN
            iPackMLState := 3; (* Transition to IDLE *)
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    15: (* COMPLETING: Fluid Vacuum Evacuation, Air Blast & Coupler Retract *)
        rTargetDynoSpeed_RPM := 0.0;
        IF rDynoSpeedFeedback_RPM <= 10.0 THEN
            bCmdDynoDriveEnable := FALSE;
            bCmdSafetySTO_Release := FALSE;
            IF rPackMLStateTimer_ms < 2000.0 THEN
                bCmdPurgeVacuumValve := TRUE;
                bCmdPurgeAirBlast := TRUE;
            ELSE
                bCmdPurgeVacuumValve := FALSE;
                bCmdPurgeAirBlast := FALSE;
                bCmdPneumaticOilDockExtend := FALSE;
                bCmdPneumaticCoolantDockExtend := FALSE;
                bCmdPneumaticFuelDockExtend := FALSE;
                bCmdSplineCouplerExtend := FALSE;
                bCmdEnclosureGuardLock := FALSE;
                IF NOT bOilDockLocked_Ch1 AND NOT bCoolantDockLocked_Ch1 AND NOT bFuelRailDockLocked_Ch1 AND NOT bSplineCouplerEngaged THEN
                    iPackMLState := 16; (* Transition to COMPLETE *)
                    rPackMLStateTimer_ms := 0.0;
                END_IF;
            END_IF;
        END_IF;

    16: (* COMPLETE: Engine Ready for Unload Conveyance *)
        bCmdDynoDriveEnable := FALSE;
        bCmdEnclosureGuardLock := FALSE;
        IF bCmdReset THEN
            iPackMLState := 14; (* Transition to RESETTING *)
            rPackMLStateTimer_ms := 0.0;
        ELSIF bCmdStop THEN
            iPackMLState := 6;
            rPackMLStateTimer_ms := 0.0;
        END_IF;

    ELSE
        iPackMLState := 1;
        rPackMLStateTimer_ms := 0.0;
END_CASE;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS & NVH ALARMS (32 CHANNELS)         *)
(*   Deadband Hysteresis, On/Off Debounce Timers [ms], Latching & Escalation  *)
(* ============================================================================ *)
(* ISA-18.2 Channel #01: ALM_OIL_PRESS_HH - Lube Oil Gallery Over-Pressure Critical [bar] *)
IF NOT arrAlmShelved[1] AND (TRUE) THEN
    IF rOilPressVoted_bar >= 7.80 THEN
        arrAlmOnTimer_ms[1] := arrAlmOnTimer_ms[1] + rCycleTime_ms;
        arrAlmOffTimer_ms[1] := 0.0;
        IF arrAlmOnTimer_ms[1] >= 100.0 THEN
            arrAlmActive[1] := TRUE;
            arrAlmLatched[1] := TRUE;
            arrAlmAcked[1] := FALSE;
        END_IF;
    ELSIF rOilPressVoted_bar <= (7.80 - 0.30) THEN
        arrAlmOnTimer_ms[1] := 0.0;
        arrAlmOffTimer_ms[1] := arrAlmOffTimer_ms[1] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[1] >= 250.0 THEN
            arrAlmActive[1] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[1] := 0.0;
    arrAlmActive[1] := FALSE;
END_IF;

(* ISA-18.2 Channel #02: ALM_OIL_PRESS_H - Lube Oil Gallery Pressure High Warning [bar] *)
IF NOT arrAlmShelved[2] AND (TRUE) THEN
    IF rOilPressVoted_bar >= 6.50 THEN
        arrAlmOnTimer_ms[2] := arrAlmOnTimer_ms[2] + rCycleTime_ms;
        arrAlmOffTimer_ms[2] := 0.0;
        IF arrAlmOnTimer_ms[2] >= 200.0 THEN
            arrAlmActive[2] := TRUE;
            arrAlmLatched[2] := TRUE;
            arrAlmAcked[2] := FALSE;
        END_IF;
    ELSIF rOilPressVoted_bar <= (6.50 - 0.25) THEN
        arrAlmOnTimer_ms[2] := 0.0;
        arrAlmOffTimer_ms[2] := arrAlmOffTimer_ms[2] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[2] >= 300.0 THEN
            arrAlmActive[2] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[2] := 0.0;
    arrAlmActive[2] := FALSE;
END_IF;

(* ISA-18.2 Channel #03: ALM_OIL_PRESS_L - Lube Oil Gallery Pressure Low Warning [bar] *)
IF NOT arrAlmShelved[3] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 20)) THEN
    IF rOilPressVoted_bar <= 2.20 THEN
        arrAlmOnTimer_ms[3] := arrAlmOnTimer_ms[3] + rCycleTime_ms;
        arrAlmOffTimer_ms[3] := 0.0;
        IF arrAlmOnTimer_ms[3] >= 300.0 THEN
            arrAlmActive[3] := TRUE;
            arrAlmLatched[3] := TRUE;
            arrAlmAcked[3] := FALSE;
        END_IF;
    ELSIF rOilPressVoted_bar >= (2.20 + 0.20) THEN
        arrAlmOnTimer_ms[3] := 0.0;
        arrAlmOffTimer_ms[3] := arrAlmOffTimer_ms[3] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[3] >= 300.0 THEN
            arrAlmActive[3] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[3] := 0.0;
    arrAlmActive[3] := FALSE;
END_IF;

(* ISA-18.2 Channel #04: ALM_OIL_PRESS_LL - Lube Oil Gallery Pressure Critical Loss [bar] *)
IF NOT arrAlmShelved[4] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 20)) THEN
    IF rOilPressVoted_bar <= 1.40 THEN
        arrAlmOnTimer_ms[4] := arrAlmOnTimer_ms[4] + rCycleTime_ms;
        arrAlmOffTimer_ms[4] := 0.0;
        IF arrAlmOnTimer_ms[4] >= 150.0 THEN
            arrAlmActive[4] := TRUE;
            arrAlmLatched[4] := TRUE;
            arrAlmAcked[4] := FALSE;
        END_IF;
    ELSIF rOilPressVoted_bar >= (1.40 + 0.15) THEN
        arrAlmOnTimer_ms[4] := 0.0;
        arrAlmOffTimer_ms[4] := arrAlmOffTimer_ms[4] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[4] >= 250.0 THEN
            arrAlmActive[4] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[4] := 0.0;
    arrAlmActive[4] := FALSE;
END_IF;

(* ISA-18.2 Channel #05: ALM_CYL_COMP_H - In-Cylinder Peak Compression High Hydro-Lock [bar] *)
IF NOT arrAlmShelved[5] AND (iPackMLState = 5) THEN
    IF rCylPeakPressVoted_bar >= 28.50 THEN
        arrAlmOnTimer_ms[5] := arrAlmOnTimer_ms[5] + rCycleTime_ms;
        arrAlmOffTimer_ms[5] := 0.0;
        IF arrAlmOnTimer_ms[5] >= 50.0 THEN
            arrAlmActive[5] := TRUE;
            arrAlmLatched[5] := TRUE;
            arrAlmAcked[5] := FALSE;
        END_IF;
    ELSIF rCylPeakPressVoted_bar <= (28.50 - 1.00) THEN
        arrAlmOnTimer_ms[5] := 0.0;
        arrAlmOffTimer_ms[5] := arrAlmOffTimer_ms[5] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[5] >= 200.0 THEN
            arrAlmActive[5] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[5] := 0.0;
    arrAlmActive[5] := FALSE;
END_IF;

(* ISA-18.2 Channel #06: ALM_CYL_COMP_L - In-Cylinder Peak Compression Low Ring/Valve Leak [bar] *)
IF NOT arrAlmShelved[6] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rCylPeakPressVoted_bar <= 16.50 THEN
        arrAlmOnTimer_ms[6] := arrAlmOnTimer_ms[6] + rCycleTime_ms;
        arrAlmOffTimer_ms[6] := 0.0;
        IF arrAlmOnTimer_ms[6] >= 400.0 THEN
            arrAlmActive[6] := TRUE;
            arrAlmLatched[6] := TRUE;
            arrAlmAcked[6] := FALSE;
        END_IF;
    ELSIF rCylPeakPressVoted_bar >= (16.50 + 0.60) THEN
        arrAlmOnTimer_ms[6] := 0.0;
        arrAlmOffTimer_ms[6] := arrAlmOffTimer_ms[6] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[6] >= 300.0 THEN
            arrAlmActive[6] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[6] := 0.0;
    arrAlmActive[6] := FALSE;
END_IF;

(* ISA-18.2 Channel #07: ALM_CYL_COMP_LL - In-Cylinder Peak Compression Critical Blow-By [bar] *)
IF NOT arrAlmShelved[7] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rCylPeakPressVoted_bar <= 12.00 THEN
        arrAlmOnTimer_ms[7] := arrAlmOnTimer_ms[7] + rCycleTime_ms;
        arrAlmOffTimer_ms[7] := 0.0;
        IF arrAlmOnTimer_ms[7] >= 200.0 THEN
            arrAlmActive[7] := TRUE;
            arrAlmLatched[7] := TRUE;
            arrAlmAcked[7] := FALSE;
        END_IF;
    ELSIF rCylPeakPressVoted_bar >= (12.00 + 0.50) THEN
        arrAlmOnTimer_ms[7] := 0.0;
        arrAlmOffTimer_ms[7] := arrAlmOffTimer_ms[7] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[7] >= 200.0 THEN
            arrAlmActive[7] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[7] := 0.0;
    arrAlmActive[7] := FALSE;
END_IF;

(* ISA-18.2 Channel #08: ALM_CYL_IMBAL_H - Multi-Cylinder Compression Spread Imbalance [bar] *)
IF NOT arrAlmShelved[8] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rCylImbalanceDelta_bar >= 2.20 THEN
        arrAlmOnTimer_ms[8] := arrAlmOnTimer_ms[8] + rCycleTime_ms;
        arrAlmOffTimer_ms[8] := 0.0;
        IF arrAlmOnTimer_ms[8] >= 300.0 THEN
            arrAlmActive[8] := TRUE;
            arrAlmLatched[8] := TRUE;
            arrAlmAcked[8] := FALSE;
        END_IF;
    ELSIF rCylImbalanceDelta_bar <= (2.20 - 0.20) THEN
        arrAlmOnTimer_ms[8] := 0.0;
        arrAlmOffTimer_ms[8] := arrAlmOffTimer_ms[8] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[8] >= 300.0 THEN
            arrAlmActive[8] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[8] := 0.0;
    arrAlmActive[8] := FALSE;
END_IF;

(* ISA-18.2 Channel #09: ALM_COOL_PRESS_H - Coolant Circuit Over-Pressure [bar] *)
IF NOT arrAlmShelved[9] AND (TRUE) THEN
    IF rCoolantPressVoted_bar >= 3.80 THEN
        arrAlmOnTimer_ms[9] := arrAlmOnTimer_ms[9] + rCycleTime_ms;
        arrAlmOffTimer_ms[9] := 0.0;
        IF arrAlmOnTimer_ms[9] >= 150.0 THEN
            arrAlmActive[9] := TRUE;
            arrAlmLatched[9] := TRUE;
            arrAlmAcked[9] := FALSE;
        END_IF;
    ELSIF rCoolantPressVoted_bar <= (3.80 - 0.15) THEN
        arrAlmOnTimer_ms[9] := 0.0;
        arrAlmOffTimer_ms[9] := arrAlmOffTimer_ms[9] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[9] >= 250.0 THEN
            arrAlmActive[9] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[9] := 0.0;
    arrAlmActive[9] := FALSE;
END_IF;

(* ISA-18.2 Channel #10: ALM_COOL_PRESS_L - Coolant Circuit Pressure Drop / Dock Leak [bar] *)
IF NOT arrAlmShelved[10] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 20)) THEN
    IF rCoolantPressVoted_bar <= 0.80 THEN
        arrAlmOnTimer_ms[10] := arrAlmOnTimer_ms[10] + rCycleTime_ms;
        arrAlmOffTimer_ms[10] := 0.0;
        IF arrAlmOnTimer_ms[10] >= 300.0 THEN
            arrAlmActive[10] := TRUE;
            arrAlmLatched[10] := TRUE;
            arrAlmAcked[10] := FALSE;
        END_IF;
    ELSIF rCoolantPressVoted_bar >= (0.80 + 0.10) THEN
        arrAlmOnTimer_ms[10] := 0.0;
        arrAlmOffTimer_ms[10] := arrAlmOffTimer_ms[10] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[10] >= 250.0 THEN
            arrAlmActive[10] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[10] := 0.0;
    arrAlmActive[10] := FALSE;
END_IF;

(* ISA-18.2 Channel #11: ALM_DYNO_SPD_HH - Dynamometer Over-Speed Critical Trip [rpm] *)
IF NOT arrAlmShelved[11] AND (TRUE) THEN
    IF rDynoSpeedFeedback_RPM >= 3650.0 THEN
        arrAlmOnTimer_ms[11] := arrAlmOnTimer_ms[11] + rCycleTime_ms;
        arrAlmOffTimer_ms[11] := 0.0;
        IF arrAlmOnTimer_ms[11] >= 40.0 THEN
            arrAlmActive[11] := TRUE;
            arrAlmLatched[11] := TRUE;
            arrAlmAcked[11] := FALSE;
        END_IF;
    ELSIF rDynoSpeedFeedback_RPM <= (3650.0 - 80.0) THEN
        arrAlmOnTimer_ms[11] := 0.0;
        arrAlmOffTimer_ms[11] := arrAlmOffTimer_ms[11] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[11] >= 200.0 THEN
            arrAlmActive[11] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[11] := 0.0;
    arrAlmActive[11] := FALSE;
END_IF;

(* ISA-18.2 Channel #12: ALM_DYNO_SPD_H - Dynamometer Over-Speed High Warning [rpm] *)
IF NOT arrAlmShelved[12] AND (TRUE) THEN
    IF rDynoSpeedFeedback_RPM >= 3450.0 THEN
        arrAlmOnTimer_ms[12] := arrAlmOnTimer_ms[12] + rCycleTime_ms;
        arrAlmOffTimer_ms[12] := 0.0;
        IF arrAlmOnTimer_ms[12] >= 120.0 THEN
            arrAlmActive[12] := TRUE;
            arrAlmLatched[12] := TRUE;
            arrAlmAcked[12] := FALSE;
        END_IF;
    ELSIF rDynoSpeedFeedback_RPM <= (3450.0 - 60.0) THEN
        arrAlmOnTimer_ms[12] := 0.0;
        arrAlmOffTimer_ms[12] := arrAlmOffTimer_ms[12] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[12] >= 200.0 THEN
            arrAlmActive[12] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[12] := 0.0;
    arrAlmActive[12] := FALSE;
END_IF;

(* ISA-18.2 Channel #13: ALM_DYNO_TRQ_HH - Shaft Torque Overload Seizure Protection [Nm] *)
IF NOT arrAlmShelved[13] AND (TRUE) THEN
    IF rTorqueVoted_Nm >= 320.0 THEN
        arrAlmOnTimer_ms[13] := arrAlmOnTimer_ms[13] + rCycleTime_ms;
        arrAlmOffTimer_ms[13] := 0.0;
        IF arrAlmOnTimer_ms[13] >= 30.0 THEN
            arrAlmActive[13] := TRUE;
            arrAlmLatched[13] := TRUE;
            arrAlmAcked[13] := FALSE;
        END_IF;
    ELSIF rTorqueVoted_Nm <= (320.0 - 15.0) THEN
        arrAlmOnTimer_ms[13] := 0.0;
        arrAlmOffTimer_ms[13] := arrAlmOffTimer_ms[13] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[13] >= 200.0 THEN
            arrAlmActive[13] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[13] := 0.0;
    arrAlmActive[13] := FALSE;
END_IF;

(* ISA-18.2 Channel #14: ALM_DYNO_TRQ_H - Engine Motoring Friction Torque High [Nm] *)
IF NOT arrAlmShelved[14] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rTorqueVoted_Nm >= 110.0 THEN
        arrAlmOnTimer_ms[14] := arrAlmOnTimer_ms[14] + rCycleTime_ms;
        arrAlmOffTimer_ms[14] := 0.0;
        IF arrAlmOnTimer_ms[14] >= 250.0 THEN
            arrAlmActive[14] := TRUE;
            arrAlmLatched[14] := TRUE;
            arrAlmAcked[14] := FALSE;
        END_IF;
    ELSIF rTorqueVoted_Nm <= (110.0 - 8.0) THEN
        arrAlmOnTimer_ms[14] := 0.0;
        arrAlmOffTimer_ms[14] := arrAlmOffTimer_ms[14] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[14] >= 300.0 THEN
            arrAlmActive[14] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[14] := 0.0;
    arrAlmActive[14] := FALSE;
END_IF;

(* ISA-18.2 Channel #15: ALM_STATOR_T_HH - Dyno Synchronous Stator Winding Over-Temp [deg C] *)
IF NOT arrAlmShelved[15] AND (TRUE) THEN
    IF rDynoStatorTemp_degC >= 135.0 THEN
        arrAlmOnTimer_ms[15] := arrAlmOnTimer_ms[15] + rCycleTime_ms;
        arrAlmOffTimer_ms[15] := 0.0;
        IF arrAlmOnTimer_ms[15] >= 500.0 THEN
            arrAlmActive[15] := TRUE;
            arrAlmLatched[15] := TRUE;
            arrAlmAcked[15] := FALSE;
        END_IF;
    ELSIF rDynoStatorTemp_degC <= (135.0 - 5.0) THEN
        arrAlmOnTimer_ms[15] := 0.0;
        arrAlmOffTimer_ms[15] := arrAlmOffTimer_ms[15] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[15] >= 1000.0 THEN
            arrAlmActive[15] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[15] := 0.0;
    arrAlmActive[15] := FALSE;
END_IF;

(* ISA-18.2 Channel #16: ALM_STATOR_T_H - Dyno Synchronous Stator Winding High Temp [deg C] *)
IF NOT arrAlmShelved[16] AND (TRUE) THEN
    IF rDynoStatorTemp_degC >= 115.0 THEN
        arrAlmOnTimer_ms[16] := arrAlmOnTimer_ms[16] + rCycleTime_ms;
        arrAlmOffTimer_ms[16] := 0.0;
        IF arrAlmOnTimer_ms[16] >= 500.0 THEN
            arrAlmActive[16] := TRUE;
            arrAlmLatched[16] := TRUE;
            arrAlmAcked[16] := FALSE;
        END_IF;
    ELSIF rDynoStatorTemp_degC <= (115.0 - 4.0) THEN
        arrAlmOnTimer_ms[16] := 0.0;
        arrAlmOffTimer_ms[16] := arrAlmOffTimer_ms[16] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[16] >= 1000.0 THEN
            arrAlmActive[16] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[16] := 0.0;
    arrAlmActive[16] := FALSE;
END_IF;

(* ISA-18.2 Channel #17: ALM_OIL_TEMP_H - Conditioned Lube Oil Sump High Temp [deg C] *)
IF NOT arrAlmShelved[17] AND (TRUE) THEN
    IF rOilSumpTemp_degC >= 65.0 THEN
        arrAlmOnTimer_ms[17] := arrAlmOnTimer_ms[17] + rCycleTime_ms;
        arrAlmOffTimer_ms[17] := 0.0;
        IF arrAlmOnTimer_ms[17] >= 500.0 THEN
            arrAlmActive[17] := TRUE;
            arrAlmLatched[17] := TRUE;
            arrAlmAcked[17] := FALSE;
        END_IF;
    ELSIF rOilSumpTemp_degC <= (65.0 - 2.0) THEN
        arrAlmOnTimer_ms[17] := 0.0;
        arrAlmOffTimer_ms[17] := arrAlmOffTimer_ms[17] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[17] >= 1000.0 THEN
            arrAlmActive[17] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[17] := 0.0;
    arrAlmActive[17] := FALSE;
END_IF;

(* ISA-18.2 Channel #18: ALM_OIL_TEMP_L - Conditioned Lube Oil Sump Low Viscosity Temp [deg C] *)
IF NOT arrAlmShelved[18] AND (iPackMLState = 5) THEN
    IF rOilSumpTemp_degC <= 25.0 THEN
        arrAlmOnTimer_ms[18] := arrAlmOnTimer_ms[18] + rCycleTime_ms;
        arrAlmOffTimer_ms[18] := 0.0;
        IF arrAlmOnTimer_ms[18] >= 500.0 THEN
            arrAlmActive[18] := TRUE;
            arrAlmLatched[18] := TRUE;
            arrAlmAcked[18] := FALSE;
        END_IF;
    ELSIF rOilSumpTemp_degC >= (25.0 + 1.5) THEN
        arrAlmOnTimer_ms[18] := 0.0;
        arrAlmOffTimer_ms[18] := arrAlmOffTimer_ms[18] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[18] >= 1000.0 THEN
            arrAlmActive[18] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[18] := 0.0;
    arrAlmActive[18] := FALSE;
END_IF;

(* ISA-18.2 Channel #19: ALM_PNEU_SUP_L - Pneumatic Fluid Docking Header Pressure Low [bar] *)
IF NOT arrAlmShelved[19] AND (TRUE) THEN
    IF rPneumaticDockSupply_bar <= 5.20 THEN
        arrAlmOnTimer_ms[19] := arrAlmOnTimer_ms[19] + rCycleTime_ms;
        arrAlmOffTimer_ms[19] := 0.0;
        IF arrAlmOnTimer_ms[19] >= 200.0 THEN
            arrAlmActive[19] := TRUE;
            arrAlmLatched[19] := TRUE;
            arrAlmAcked[19] := FALSE;
        END_IF;
    ELSIF rPneumaticDockSupply_bar >= (5.20 + 0.25) THEN
        arrAlmOnTimer_ms[19] := 0.0;
        arrAlmOffTimer_ms[19] := arrAlmOffTimer_ms[19] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[19] >= 400.0 THEN
            arrAlmActive[19] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[19] := 0.0;
    arrAlmActive[19] := FALSE;
END_IF;

(* ISA-18.2 Channel #20: ALM_FUEL_DECAY_H - Fuel Rail Pressure Leak Decay Rate High [bar/s] *)
IF NOT arrAlmShelved[20] AND ((iPackMLState = 5) AND (iExecuteSubStep = 30)) THEN
    IF rFuelRailDecayRate_bar_s >= 0.08 THEN
        arrAlmOnTimer_ms[20] := arrAlmOnTimer_ms[20] + rCycleTime_ms;
        arrAlmOffTimer_ms[20] := 0.0;
        IF arrAlmOnTimer_ms[20] >= 100.0 THEN
            arrAlmActive[20] := TRUE;
            arrAlmLatched[20] := TRUE;
            arrAlmAcked[20] := FALSE;
        END_IF;
    ELSIF rFuelRailDecayRate_bar_s <= (0.08 - 0.01) THEN
        arrAlmOnTimer_ms[20] := 0.0;
        arrAlmOffTimer_ms[20] := arrAlmOffTimer_ms[20] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[20] >= 200.0 THEN
            arrAlmActive[20] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[20] := 0.0;
    arrAlmActive[20] := FALSE;
END_IF;

(* ISA-18.2 Channel #21: ALM_ORD05_CAM_H - Order 0.5x Camshaft Sub-Harmonic High [m/s2] *)
IF NOT arrAlmShelved[21] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 40)) THEN
    IF rOrder05_CamHalf_m_s2 >= 1.20 THEN
        arrAlmOnTimer_ms[21] := arrAlmOnTimer_ms[21] + rCycleTime_ms;
        arrAlmOffTimer_ms[21] := 0.0;
        IF arrAlmOnTimer_ms[21] >= 250.0 THEN
            arrAlmActive[21] := TRUE;
            arrAlmLatched[21] := TRUE;
            arrAlmAcked[21] := FALSE;
        END_IF;
    ELSIF rOrder05_CamHalf_m_s2 <= (1.20 - 0.10) THEN
        arrAlmOnTimer_ms[21] := 0.0;
        arrAlmOffTimer_ms[21] := arrAlmOffTimer_ms[21] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[21] >= 300.0 THEN
            arrAlmActive[21] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[21] := 0.0;
    arrAlmActive[21] := FALSE;
END_IF;

(* ISA-18.2 Channel #22: ALM_ORD10_UNB_H - Order 1.0x Crankshaft Unbalance High [m/s2] *)
IF NOT arrAlmShelved[22] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF rOrder10_CrankUnbal_m_s2 >= 2.50 THEN
        arrAlmOnTimer_ms[22] := arrAlmOnTimer_ms[22] + rCycleTime_ms;
        arrAlmOffTimer_ms[22] := 0.0;
        IF arrAlmOnTimer_ms[22] >= 250.0 THEN
            arrAlmActive[22] := TRUE;
            arrAlmLatched[22] := TRUE;
            arrAlmAcked[22] := FALSE;
        END_IF;
    ELSIF rOrder10_CrankUnbal_m_s2 <= (2.50 - 0.20) THEN
        arrAlmOnTimer_ms[22] := 0.0;
        arrAlmOffTimer_ms[22] := arrAlmOffTimer_ms[22] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[22] >= 300.0 THEN
            arrAlmActive[22] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[22] := 0.0;
    arrAlmActive[22] := FALSE;
END_IF;

(* ISA-18.2 Channel #23: ALM_ORD20_FIR_H - Order 2.0x Primary Firing Vibration High [m/s2] *)
IF NOT arrAlmShelved[23] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF rOrder20_Firing_m_s2 >= 4.80 THEN
        arrAlmOnTimer_ms[23] := arrAlmOnTimer_ms[23] + rCycleTime_ms;
        arrAlmOffTimer_ms[23] := 0.0;
        IF arrAlmOnTimer_ms[23] >= 200.0 THEN
            arrAlmActive[23] := TRUE;
            arrAlmLatched[23] := TRUE;
            arrAlmAcked[23] := FALSE;
        END_IF;
    ELSIF rOrder20_Firing_m_s2 <= (4.80 - 0.30) THEN
        arrAlmOnTimer_ms[23] := 0.0;
        arrAlmOffTimer_ms[23] := arrAlmOffTimer_ms[23] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[23] >= 300.0 THEN
            arrAlmActive[23] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[23] := 0.0;
    arrAlmActive[23] := FALSE;
END_IF;

(* ISA-18.2 Channel #24: ALM_ORD25_BRG_HH - Order 2.5x Rod/Main Bearing Clearance Knock [m/s2] *)
IF NOT arrAlmShelved[24] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF rOrder25_RodBearing_m_s2 >= 2.20 THEN
        arrAlmOnTimer_ms[24] := arrAlmOnTimer_ms[24] + rCycleTime_ms;
        arrAlmOffTimer_ms[24] := 0.0;
        IF arrAlmOnTimer_ms[24] >= 150.0 THEN
            arrAlmActive[24] := TRUE;
            arrAlmLatched[24] := TRUE;
            arrAlmAcked[24] := FALSE;
        END_IF;
    ELSIF rOrder25_RodBearing_m_s2 <= (2.20 - 0.15) THEN
        arrAlmOnTimer_ms[24] := 0.0;
        arrAlmOffTimer_ms[24] := arrAlmOffTimer_ms[24] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[24] >= 250.0 THEN
            arrAlmActive[24] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[24] := 0.0;
    arrAlmActive[24] := FALSE;
END_IF;

(* ISA-18.2 Channel #25: ALM_ORD80_VLV_HH - Order 8.0x Valve Lash Seating Impulse Fault [m/s2] *)
IF NOT arrAlmShelved[25] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF rOrder80_ValveLash_m_s2 >= 5.50 THEN
        arrAlmOnTimer_ms[25] := arrAlmOnTimer_ms[25] + rCycleTime_ms;
        arrAlmOffTimer_ms[25] := 0.0;
        IF arrAlmOnTimer_ms[25] >= 200.0 THEN
            arrAlmActive[25] := TRUE;
            arrAlmLatched[25] := TRUE;
            arrAlmAcked[25] := FALSE;
        END_IF;
    ELSIF rOrder80_ValveLash_m_s2 <= (5.50 - 0.35) THEN
        arrAlmOnTimer_ms[25] := 0.0;
        arrAlmOffTimer_ms[25] := arrAlmOffTimer_ms[25] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[25] >= 250.0 THEN
            arrAlmActive[25] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[25] := 0.0;
    arrAlmActive[25] := FALSE;
END_IF;

(* ISA-18.2 Channel #26: ALM_ORD100_CHN_HH - Order 10.0x Timing Chain Sprocket Noise Fault [m/s2] *)
IF NOT arrAlmShelved[26] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF rOrder100_TimingChain_m_s2 >= 6.00 THEN
        arrAlmOnTimer_ms[26] := arrAlmOnTimer_ms[26] + rCycleTime_ms;
        arrAlmOffTimer_ms[26] := 0.0;
        IF arrAlmOnTimer_ms[26] >= 200.0 THEN
            arrAlmActive[26] := TRUE;
            arrAlmLatched[26] := TRUE;
            arrAlmAcked[26] := FALSE;
        END_IF;
    ELSIF rOrder100_TimingChain_m_s2 <= (6.00 - 0.40) THEN
        arrAlmOnTimer_ms[26] := 0.0;
        arrAlmOffTimer_ms[26] := arrAlmOffTimer_ms[26] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[26] >= 250.0 THEN
            arrAlmActive[26] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[26] := 0.0;
    arrAlmActive[26] := FALSE;
END_IF;

(* ISA-18.2 Channel #27: ALM_ORD160_PST_H - Order 16.0x Piston Skirt Slap High [m/s2] *)
IF NOT arrAlmShelved[27] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 60)) THEN
    IF rOrder160_PistonSlap_m_s2 >= 4.20 THEN
        arrAlmOnTimer_ms[27] := arrAlmOnTimer_ms[27] + rCycleTime_ms;
        arrAlmOffTimer_ms[27] := 0.0;
        IF arrAlmOnTimer_ms[27] >= 200.0 THEN
            arrAlmActive[27] := TRUE;
            arrAlmLatched[27] := TRUE;
            arrAlmAcked[27] := FALSE;
        END_IF;
    ELSIF rOrder160_PistonSlap_m_s2 <= (4.20 - 0.25) THEN
        arrAlmOnTimer_ms[27] := 0.0;
        arrAlmOffTimer_ms[27] := arrAlmOffTimer_ms[27] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[27] >= 250.0 THEN
            arrAlmActive[27] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[27] := 0.0;
    arrAlmActive[27] := FALSE;
END_IF;

(* ISA-18.2 Channel #28: ALM_ACOUSTIC_HH - Near-Field Acoustic Array SPL Critical [dB] *)
IF NOT arrAlmShelved[28] AND ((iPackMLState = 5) AND (iExecuteSubStep >= 50)) THEN
    IF rOverallAcousticRMS_dB >= 92.0 THEN
        arrAlmOnTimer_ms[28] := arrAlmOnTimer_ms[28] + rCycleTime_ms;
        arrAlmOffTimer_ms[28] := 0.0;
        IF arrAlmOnTimer_ms[28] >= 200.0 THEN
            arrAlmActive[28] := TRUE;
            arrAlmLatched[28] := TRUE;
            arrAlmAcked[28] := FALSE;
        END_IF;
    ELSIF rOverallAcousticRMS_dB <= (92.0 - 1.5) THEN
        arrAlmOnTimer_ms[28] := 0.0;
        arrAlmOffTimer_ms[28] := arrAlmOffTimer_ms[28] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[28] >= 300.0 THEN
            arrAlmActive[28] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[28] := 0.0;
    arrAlmActive[28] := FALSE;
END_IF;

(* ISA-18.2 Channel #29: ALM_TMR_DEGRADE - 2oo3 TMR Sensor Triad Degraded Mode Active *)
IF NOT arrAlmShelved[29] AND (TRUE) THEN
    IF INT_TO_REAL(arrTmrMode[1]) <= 3.0 THEN
        arrAlmOnTimer_ms[29] := arrAlmOnTimer_ms[29] + rCycleTime_ms;
        arrAlmOffTimer_ms[29] := 0.0;
        IF arrAlmOnTimer_ms[29] >= 200.0 THEN
            arrAlmActive[29] := TRUE;
            arrAlmLatched[29] := TRUE;
            arrAlmAcked[29] := FALSE;
        END_IF;
    ELSIF INT_TO_REAL(arrTmrMode[1]) >= (3.0 + 0.1) THEN
        arrAlmOnTimer_ms[29] := 0.0;
        arrAlmOffTimer_ms[29] := arrAlmOffTimer_ms[29] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[29] >= 200.0 THEN
            arrAlmActive[29] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[29] := 0.0;
    arrAlmActive[29] := FALSE;
END_IF;

(* ISA-18.2 Channel #30: ALM_OBS_RESID_H - State-Space Observer Innovation Residual High *)
IF NOT arrAlmShelved[30] AND (iPackMLState = 5) THEN
    IF rObserverResidualNorm >= 12.0 THEN
        arrAlmOnTimer_ms[30] := arrAlmOnTimer_ms[30] + rCycleTime_ms;
        arrAlmOffTimer_ms[30] := 0.0;
        IF arrAlmOnTimer_ms[30] >= 300.0 THEN
            arrAlmActive[30] := TRUE;
            arrAlmLatched[30] := TRUE;
            arrAlmAcked[30] := FALSE;
        END_IF;
    ELSIF rObserverResidualNorm <= (12.0 - 1.0) THEN
        arrAlmOnTimer_ms[30] := 0.0;
        arrAlmOffTimer_ms[30] := arrAlmOffTimer_ms[30] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[30] >= 300.0 THEN
            arrAlmActive[30] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[30] := 0.0;
    arrAlmActive[30] := FALSE;
END_IF;

(* ISA-18.2 Channel #31: ALM_DCBUS_VOLT_L - Dyno Inverter DC Bus Undervoltage [V] *)
IF NOT arrAlmShelved[31] AND (bCmdDynoDriveEnable) THEN
    IF rDynoDCBusVoltage_V <= 560.0 THEN
        arrAlmOnTimer_ms[31] := arrAlmOnTimer_ms[31] + rCycleTime_ms;
        arrAlmOffTimer_ms[31] := 0.0;
        IF arrAlmOnTimer_ms[31] >= 100.0 THEN
            arrAlmActive[31] := TRUE;
            arrAlmLatched[31] := TRUE;
            arrAlmAcked[31] := FALSE;
        END_IF;
    ELSIF rDynoDCBusVoltage_V >= (560.0 + 15.0) THEN
        arrAlmOnTimer_ms[31] := 0.0;
        arrAlmOffTimer_ms[31] := arrAlmOffTimer_ms[31] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[31] >= 250.0 THEN
            arrAlmActive[31] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[31] := 0.0;
    arrAlmActive[31] := FALSE;
END_IF;

(* ISA-18.2 Channel #32: ALM_COOL_TEMP_H - Coolant Conditioning Bulk Inlet Over-Temp [deg C] *)
IF NOT arrAlmShelved[32] AND (TRUE) THEN
    IF rCoolantInletTemp_degC >= 58.0 THEN
        arrAlmOnTimer_ms[32] := arrAlmOnTimer_ms[32] + rCycleTime_ms;
        arrAlmOffTimer_ms[32] := 0.0;
        IF arrAlmOnTimer_ms[32] >= 500.0 THEN
            arrAlmActive[32] := TRUE;
            arrAlmLatched[32] := TRUE;
            arrAlmAcked[32] := FALSE;
        END_IF;
    ELSIF rCoolantInletTemp_degC <= (58.0 - 2.0) THEN
        arrAlmOnTimer_ms[32] := 0.0;
        arrAlmOffTimer_ms[32] := arrAlmOffTimer_ms[32] + rCycleTime_ms;
        IF arrAlmOffTimer_ms[32] >= 1000.0 THEN
            arrAlmActive[32] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnTimer_ms[32] := 0.0;
    arrAlmActive[32] := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation Sweep *)
IF bCmdAlarmAck THEN
    FOR idxA := 1 TO 32 DO
        arrAlmAcked[idxA] := TRUE;
        IF NOT arrAlmActive[idxA] THEN
            arrAlmLatched[idxA] := FALSE;
        END_IF;
    END_FOR;
END_IF;

(* Escalate persistent unacknowledged Priority 2 alarms after 3000 [ms] *)
FOR idxA := 1 TO 32 DO
    IF arrAlmActive[idxA] AND NOT arrAlmAcked[idxA] AND (arrAlmOnTimer_ms[idxA] > 3000.0) AND (arrAlmPriority[idxA] > 1) THEN
        arrAlmPriority[idxA] := 1;
    END_IF;
END_FOR;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 / PL e     *)
(*   50 [ms] Dual-Channel Cross-Monitoring Discrepancy & Fail-Safe STO Latching *)
(* ============================================================================ *)

(* --- SIF-01: Dual-Channel Emergency Stop Loop (bEStop_ChA / bEStop_ChB) --- *)
IF NOT bEStop_ChA OR NOT bEStop_ChB THEN
    bSafeFaultEStop := TRUE;
END_IF;
IF bEStop_ChA <> bEStop_ChB THEN
    rSafeEStopDiscrep_ms := rSafeEStopDiscrep_ms + rCycleTime_ms;
    IF rSafeEStopDiscrep_ms >= 50.0 THEN
        bSafeFaultEStop := TRUE;
    END_IF;
ELSE
    rSafeEStopDiscrep_ms := 0.0;
END_IF;

(* --- SIF-02: Acoustic Safety Enclosure Guard Door Interlock --- *)
IF (bCmdDynoDriveEnable OR (rDynoSpeedFeedback_RPM > 5.0)) AND (NOT bEnclosureDoorLocked_ChA OR NOT bEnclosureDoorLocked_ChB) THEN
    bSafeFaultDoor := TRUE;
END_IF;
IF bEnclosureDoorLocked_ChA <> bEnclosureDoorLocked_ChB THEN
    rSafeDoorDiscrep_ms := rSafeDoorDiscrep_ms + rCycleTime_ms;
    IF rSafeDoorDiscrep_ms >= 50.0 THEN
        bSafeFaultDoor := TRUE;
    END_IF;
ELSE
    rSafeDoorDiscrep_ms := 0.0;
END_IF;

(* --- SIF-03: Load/Unload Zone Optical Light Curtain OSSD Monitoring --- *)
IF (bCmdPneumaticOilDockExtend OR bCmdDynoDriveEnable) AND (NOT bLightCurtainClear_ChA OR NOT bLightCurtainClear_ChB) THEN
    bSafeFaultCurtain := TRUE;
END_IF;
IF bLightCurtainClear_ChA <> bLightCurtainClear_ChB THEN
    rSafeCurtainDiscrep_ms := rSafeCurtainDiscrep_ms + rCycleTime_ms;
    IF rSafeCurtainDiscrep_ms >= 50.0 THEN
        bSafeFaultCurtain := TRUE;
    END_IF;
ELSE
    rSafeCurtainDiscrep_ms := 0.0;
END_IF;

(* --- SIF-04: High-Inertia Dyno Safe Torque Off (STO) Cross-Check --- *)
IF bDynoSTO_Active_ChA <> bDynoSTO_Active_ChB THEN
    rSafeStoDiscrep_ms := rSafeStoDiscrep_ms + rCycleTime_ms;
    IF rSafeStoDiscrep_ms >= 50.0 THEN
        bSafeFaultSTO := TRUE;
    END_IF;
ELSE
    rSafeStoDiscrep_ms := 0.0;
END_IF;
IF NOT bCmdSafetySTO_Release AND (NOT bDynoSTO_Active_ChA OR NOT bDynoSTO_Active_ChB) AND (rPackMLStateTimer_ms > 200.0) THEN
    bSafeFaultSTO := TRUE;
END_IF;

(* --- SIF-05: High-Speed Pneumatic Fluid Docking Collar Discrepancy & Burst Guard --- *)
IF (bOilDockLocked_Ch1 <> bOilDockLocked_Ch2) OR (bCoolantDockLocked_Ch1 <> bCoolantDockLocked_Ch2) OR (bFuelRailDockLocked_Ch1 <> bFuelRailDockLocked_Ch2) THEN
    rSafeDockDiscrep_ms := rSafeDockDiscrep_ms + rCycleTime_ms;
    IF rSafeDockDiscrep_ms >= 100.0 THEN
        bSafeFaultDock := TRUE;
    END_IF;
ELSE
    rSafeDockDiscrep_ms := 0.0;
END_IF;
IF ((rOilPressVoted_bar > 0.5) AND NOT (bOilDockLocked_Ch1 AND bOilDockLocked_Ch2)) OR ((rFuelRailTestPress_bar > 0.5) AND NOT (bFuelRailDockLocked_Ch1 AND bFuelRailDockLocked_Ch2)) THEN
    bSafeFaultDock := TRUE;
END_IF;

(* --- Aggregate Safety Trip & Rising-Edge Manual Reset Evaluation --- *)
IF bSafeFaultEStop OR bSafeFaultDoor OR bSafeFaultCurtain OR bSafeFaultSTO OR bSafeFaultDock OR bDynoDriveFault OR arrAlmActive[11] OR arrAlmActive[13] THEN
    bSafetyTripActive := TRUE;
    bCmdSafetySTO_Release := FALSE;
    bCmdDynoDriveEnable := FALSE;
END_IF;

IF bSafetyResetPulse AND NOT bPrevSafetyResetPulse THEN
    IF bEStop_ChA AND bEStop_ChB AND bLightCurtainClear_ChA AND bLightCurtainClear_ChB AND (rDynoSpeedFeedback_RPM < 5.0) AND NOT bDynoDriveFault THEN
        bSafeFaultEStop := FALSE;
        bSafeFaultDoor := FALSE;
        bSafeFaultCurtain := FALSE;
        bSafeFaultSTO := FALSE;
        bSafeFaultDock := FALSE;
        bSafetyTripActive := FALSE;
    END_IF;
END_IF;
bPrevSafetyResetPulse := bSafetyResetPulse;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY & ROLLING 50-ENGINE SPC Cpk ENGINE      *)
(* ============================================================================ *)

(* --- Step 7.1: Rolling 50-Engine SPC Cpk Ring Buffer Update on Test Completion --- *)
IF (iPackMLState = 16) AND NOT bPrevTestCompleteEdge THEN
    arrSpcCompression[iSpcWriteIdx]    := rCylPeakPressVoted_bar;
    arrSpcOrder2Vib[iSpcWriteIdx]      := arrOrderPeakHold[4];
    arrSpcFrictionTorque[iSpcWriteIdx] := rCoastDownFriction_Nm;
    iSpcWriteIdx := iSpcWriteIdx + 1;
    IF iSpcWriteIdx > 50 THEN
        iSpcWriteIdx := 1;
    END_IF;

    (* Compute 50-Sample Mean & StdDev for Peak Compression [bar] (LSL=16.5, USL=23.5) *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcCompression[idxA];
    END_FOR;
    rSpcMeanComp := rTmp1 / 50.0;
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcCompression[idxA] - rSpcMeanComp;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0;
    IF rTmpSqrtIn > 0.0001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdComp := rTmpSqrtOut;
    ELSE
        rSpcStdComp := 0.01;
    END_IF;
    rTmp1 := (23.5 - rSpcMeanComp) / (3.0 * rSpcStdComp);
    rTmp2 := (rSpcMeanComp - 16.5) / (3.0 * rSpcStdComp);
    IF rTmp1 < rTmp2 THEN
        rCpk_PeakCompression := rTmp1;
    ELSE
        rCpk_PeakCompression := rTmp2;
    END_IF;

    (* Compute 50-Sample Mean & StdDev for 2.0x Firing Vibration [m/s2] (LSL=0.0, USL=4.8) *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcOrder2Vib[idxA];
    END_FOR;
    rSpcMeanVib := rTmp1 / 50.0;
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcOrder2Vib[idxA] - rSpcMeanVib;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0;
    IF rTmpSqrtIn > 0.0001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdVib := rTmpSqrtOut;
    ELSE
        rSpcStdVib := 0.01;
    END_IF;
    rCpk_Order2Vib := (4.8 - rSpcMeanVib) / (3.0 * rSpcStdVib);

    (* Compute 50-Sample Mean & StdDev for Friction Torque [Nm] (LSL=18.0, USL=48.0) *)
    rTmp1 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp1 := rTmp1 + arrSpcFrictionTorque[idxA];
    END_FOR;
    rSpcMeanTrq := rTmp1 / 50.0;
    rTmp2 := 0.0;
    FOR idxA := 1 TO 50 DO
        rTmp3 := arrSpcFrictionTorque[idxA] - rSpcMeanTrq;
        rTmp2 := rTmp2 + (rTmp3 * rTmp3);
    END_FOR;
    rTmpSqrtIn := rTmp2 / 49.0;
    IF rTmpSqrtIn > 0.0001 THEN
        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);
        FOR idxA := 1 TO 6 DO
            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));
        END_FOR;
        rSpcStdTrq := rTmpSqrtOut;
    ELSE
        rSpcStdTrq := 0.05;
    END_IF;
    rTmp1 := (48.0 - rSpcMeanTrq) / (3.0 * rSpcStdTrq);
    rTmp2 := (rSpcMeanTrq - 18.0) / (3.0 * rSpcStdTrq);
    IF rTmp1 < rTmp2 THEN
        rCpk_FrictionTorque := rTmp1;
    ELSE
        rCpk_FrictionTorque := rTmp2;
    END_IF;
END_IF;
bPrevTestCompleteEdge := (iPackMLState = 16);

(* --- Step 7.2: 32-Bit Bit-Packed Industrial Telemetry Registers --- *)
dwAlarmWord1 := 16#00000000;
FOR idxA := 1 TO 32 DO
    IF arrAlmActive[idxA] THEN
        dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, idxA - 1);
    END_IF;
END_FOR;

dwAlarmWord2 := 16#00000000;
FOR idxA := 1 TO 32 DO
    IF arrAlmLatched[idxA] THEN
        dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, idxA - 1);
    END_IF;
END_FOR;

dwTelemetryStatusWord := 16#00000000;
dwTelemetryStatusWord := dwTelemetryStatusWord OR (INT_TO_DWORD(iPackMLState) AND 16#0000001F);
dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(INT_TO_DWORD(iExecuteSubStep) AND 16#0000007F, 5);
IF bDynoDriveReady THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 12); END_IF;
IF bCmdDynoDriveEnable THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 13); END_IF;
IF bCrankEncoderValid THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 14); END_IF;
IF bEnginePalletClamped THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 15); END_IF;
IF bSplineCouplerEngaged THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 16); END_IF;
IF bOilDockLocked_Ch1 AND bOilDockLocked_Ch2 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 17); END_IF;
IF bCoolantDockLocked_Ch1 AND bCoolantDockLocked_Ch2 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 18); END_IF;
IF bFuelRailDockLocked_Ch1 AND bFuelRailDockLocked_Ch2 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 19); END_IF;
IF bTestPassFlag THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 20); END_IF;
IF bTestFailFlag THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 21); END_IF;
IF arrTmrMode[1] = 3 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 22); END_IF;
IF arrTmrMode[2] = 3 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 23); END_IF;
IF arrTmrMode[3] = 3 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 24); END_IF;
IF arrTmrMode[4] = 3 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 25); END_IF;
IF rCpk_PeakCompression >= 1.33 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 26); END_IF;
IF rCpk_Order2Vib >= 1.33 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 27); END_IF;
IF rCpk_FrictionTorque >= 1.33 THEN dwTelemetryStatusWord := dwTelemetryStatusWord OR SHL(DWORD#1, 28); END_IF;

dwSafetyInterlockWord := 16#00000000;
IF bEStop_ChA THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 0); END_IF;
IF bEStop_ChB THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 1); END_IF;
IF bEnclosureDoorLocked_ChA THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 2); END_IF;
IF bEnclosureDoorLocked_ChB THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 3); END_IF;
IF bLightCurtainClear_ChA THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 4); END_IF;
IF bLightCurtainClear_ChB THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 5); END_IF;
IF bDynoSTO_Active_ChA THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 6); END_IF;
IF bDynoSTO_Active_ChB THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 7); END_IF;
IF bSafeFaultEStop THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 8); END_IF;
IF bSafeFaultDoor THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 9); END_IF;
IF bSafeFaultCurtain THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 10); END_IF;
IF bSafeFaultSTO THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 11); END_IF;
IF bSafeFaultDock THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 12); END_IF;
IF bSafetyTripActive THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR SHL(DWORD#1, 15); END_IF;

dwOrderHealthWord := 16#00000000;
FOR idxA := 1 TO 16 DO
    IF arrOrderPeakHold[idxA] > arrOrderLimitH[idxA] THEN
        dwOrderHealthWord := dwOrderHealthWord OR SHL(DWORD#1, idxA - 1);
    END_IF;
    IF arrOrderPeakHold[idxA] > arrOrderLimitHH[idxA] THEN
        dwOrderHealthWord := dwOrderHealthWord OR SHL(DWORD#1, idxA + 15);
    END_IF;
END_FOR;

END_FUNCTION_BLOCK