FUNCTION_BLOCK FB_FoodBev_Aseptic_EBeamSterilizer_RotaryMonoblock
(* ============================================================================ *)
(* LUMINA V7 CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE                        *)
(* ASSET: High-Speed Rotary Bottle E-Beam Sterilizer & Aseptic Monoblock        *)
(* NOMINAL CAPACITY: 48,000 Bottles/hour [bph] | 60-Station Rotary Carousel     *)
(* RADIATION SOURCE: Dual Low-Energy Electron Emitters (200 [keV], 30 [mA])     *)
(* ISOLATOR: Class ISO 5 Sterile Air Overpressure Cascade (> 40 [Pa]) + VHP     *)
(* SAFETY STANDARD: ISO 13849-1 Category 4 / PL e | IEC 61511 SIL 3 SIF         *)
(* ALARM STANDARD: ANSI/ISA-18.2 Lifecycle Management with Deadband Hysteresis  *)
(* STATE CONTROL: ISA-88 / PackML 17-State Deterministic FSM                    *)
(* ============================================================================ *)

VAR_INPUT
    (* --- 1. SYSTEM TIMING & MASTER CAROUSEL SYNCHRONIZATION --- *)
    rIn_ScanTime_ms                  : REAL := 10.0;      (* PLC deterministic cyclic OB scan period [ms] *)
    bIn_SystemEnable                 : BOOL := FALSE;     (* Master automation enable from line supervisory PLC *)
    rIn_TargetThroughput_bph         : REAL := 48000.0;   (* Production setpoint bottle throughput [bph] *)
    rIn_CarouselVelocity_bph         : REAL := 0.0;       (* Measured rotary carousel encoder speed [bph] *)
    rIn_CarouselAngle_deg            : REAL := 0.0;       (* Absolute multi-turn carousel resolver angle [deg] *)
    rIn_CarouselDriveTorque_Pct      : REAL := 0.0;       (* Servo main drive torque utilization [%] *)
    bIn_InfeedBottlePresent          : BOOL := FALSE;     (* Optical neck-ring bottle detection at infeed starwheel *)
    bIn_OutfeedBottleTransferOK      : BOOL := TRUE;      (* Discharge starwheel to aseptic filler handoff sensor *)
    bIn_StarwheelJamSwitch           : BOOL := FALSE;     (* Mechanical torque-limiter jam switch on transfer starwheel *)
    rIn_InfeedAirConveyor_Pa         : REAL := 120.0;     (* Neck-guiding air conveyor plenum pressure [Pa] *)

    (* --- 2. EMITTER #1 (EXTERIOR BOTTLE WALL) 2oo3 TMR SENSORS --- *)
    rIn_Emit1_HV_ChA_keV             : REAL := 0.0;       (* Emitter 1 HV cathode potential Ch A [keV] *)
    rIn_Emit1_HV_ChB_keV             : REAL := 0.0;       (* Emitter 1 HV cathode potential Ch B [keV] *)
    rIn_Emit1_HV_ChC_keV             : REAL := 0.0;       (* Emitter 1 HV cathode potential Ch C [keV] *)
    rIn_Emit1_BeamCurr_ChA_mA        : REAL := 0.0;       (* Emitter 1 electron beam current Ch A [mA] *)
    rIn_Emit1_BeamCurr_ChB_mA        : REAL := 0.0;       (* Emitter 1 electron beam current Ch B [mA] *)
    rIn_Emit1_BeamCurr_ChC_mA        : REAL := 0.0;       (* Emitter 1 electron beam current Ch C [mA] *)
    rIn_Emit1_FilamentCurr_mA        : REAL := 0.0;       (* Emitter 1 tungsten cathode heating current [mA] *)
    rIn_Emit1_VacuumPress_Pa         : REAL := 0.001;     (* Emitter 1 acceleration chamber high vacuum [Pa] *)
    rIn_Emit1_FoilTemp_degC          : REAL := 35.0;      (* Emitter 1 10-um titanium exit window temperature [deg C] *)
    rIn_Emit1_CoolingN2Press_bar     : REAL := 4.5;       (* Emitter 1 exit-window sterile N2 cooling jet pressure [bar] *)
    rIn_Emit1_SF6_InsulPress_bar     : REAL := 5.2;       (* Emitter 1 HV tank SF6 dielectric gas pressure [bar] *)

    (* --- 3. EMITTER #2 (INTERIOR NECK/NOZZLE) 2oo3 TMR SENSORS --- *)
    rIn_Emit2_HV_ChA_keV             : REAL := 0.0;       (* Emitter 2 HV cathode potential Ch A [keV] *)
    rIn_Emit2_HV_ChB_keV             : REAL := 0.0;       (* Emitter 2 HV cathode potential Ch B [keV] *)
    rIn_Emit2_HV_ChC_keV             : REAL := 0.0;       (* Emitter 2 HV cathode potential Ch C [keV] *)
    rIn_Emit2_BeamCurr_ChA_mA        : REAL := 0.0;       (* Emitter 2 electron beam current Ch A [mA] *)
    rIn_Emit2_BeamCurr_ChB_mA        : REAL := 0.0;       (* Emitter 2 electron beam current Ch B [mA] *)
    rIn_Emit2_BeamCurr_ChC_mA        : REAL := 0.0;       (* Emitter 2 electron beam current Ch C [mA] *)
    rIn_Emit2_FilamentCurr_mA        : REAL := 0.0;       (* Emitter 2 internal lance cathode current [mA] *)
    rIn_Emit2_VacuumPress_Pa         : REAL := 0.001;     (* Emitter 2 lance tube turbo vacuum [Pa] *)
    rIn_Emit2_FoilTemp_degC          : REAL := 36.0;      (* Emitter 2 cylindrical titanium nozzle window temp [deg C] *)
    rIn_Emit2_CoolingN2Press_bar     : REAL := 4.5;       (* Emitter 2 sterile N2 window cooling pressure [bar] *)
    rIn_Emit2_SF6_InsulPress_bar     : REAL := 5.2;       (* Emitter 2 HV feedthrough SF6 pressure [bar] *)

    (* --- 4. REAL-TIME DOSIMETRY & PENETRATION DEPTH SENSORS --- *)
    rIn_DoseTarget_kGy               : REAL := 25.0;      (* Validated target surface sterilization dose [kGy] *)
    rIn_FaradayDose_ChA_kGy          : REAL := 0.0;       (* Inline Faraday cup calorimeter equivalent dose Ch A [kGy] *)
    rIn_FaradayDose_ChB_kGy          : REAL := 0.0;       (* Inline Faraday cup calorimeter equivalent dose Ch B [kGy] *)
    rIn_FaradayDose_ChC_kGy          : REAL := 0.0;       (* Inline Faraday cup calorimeter equivalent dose Ch C [kGy] *)
    rIn_PET_WallThickness_um         : REAL := 320.0;     (* Optical interferometer PET preform/bottle wall thickness [um] *)
    rIn_OzoneExhaust_ppm             : REAL := 12.0;      (* E-beam radiolytic ozone off-gas concentration [ppm] *)

    (* --- 5. STERILE AIR OVERPRESSURE ISOLATOR CASCADE --- *)
    rIn_IsoZ1_EBeamDP_ChA_Pa         : REAL := 55.0;      (* Zone 1 E-Beam tunnel differential pressure Ch A [Pa] *)
    rIn_IsoZ1_EBeamDP_ChB_Pa         : REAL := 55.0;      (* Zone 1 E-Beam tunnel differential pressure Ch B [Pa] *)
    rIn_IsoZ1_EBeamDP_ChC_Pa         : REAL := 55.0;      (* Zone 1 E-Beam tunnel differential pressure Ch C [Pa] *)
    rIn_IsoZ2_RinseDP_Pa             : REAL := 50.0;      (* Zone 2 Rotary Rinsing Carousel differential pressure [Pa] *)
    rIn_IsoZ3_TransferDP_Pa          : REAL := 46.0;      (* Zone 3 Discharge Starwheel differential pressure [Pa] *)
    rIn_IsoZ4_FillerIntfDP_Pa        : REAL := 42.0;      (* Zone 4 Filler Interface plenum differential pressure [Pa] *)
    rIn_HEPA_FilterDP_Pa             : REAL := 180.0;     (* H14 ULPA/HEPA supply bank pressure drop [Pa] *)
    rIn_IsolatorTemp_degC            : REAL := 22.0;      (* Isolator sterile air temperature [deg C] *)
    rIn_IsolatorRH_Pct               : REAL := 35.0;      (* Isolator sterile air relative humidity [%] *)
    rIn_LaminarVelocity_mps          : REAL := 0.45;      (* Vertical ISO 5 unidirectional airflow velocity [m/s] *)

    (* --- 6. ROTARY RINSING NOZZLE CAROUSEL & ASEPTIC WATER --- *)
    rIn_RinseWaterPress_bar          : REAL := 3.2;       (* Sterile 0.2-um filtered rinsing water header pressure [bar] *)
    rIn_RinseWaterTemp_degC          : REAL := 24.0;      (* Aseptic rinsing water temperature [deg C] *)
    rIn_RinseWaterFlow_Lpm           : REAL := 160.0;     (* Total rotary rinsing manifold flowrate [L/min] *)
    rIn_RinseWaterCond_uScm          : REAL := 1.1;       (* Sterile water conductivity quality monitor [uS/cm] *)
    rIn_SterileN2BlowPress_bar       : REAL := 3.8;       (* Post-rinse sterile nitrogen bottle drying pressure [bar] *)
    bIn_RinseSIP_Completed           : BOOL := TRUE;      (* Steam-in-Place manifold sterilization validated flag *)

    (* --- 7. AUTOMATED VHP ISOLATOR BIO-DECONTAMINATION CYCLE --- *)
    bIn_VHP_CycleRequest             : BOOL := FALSE;     (* Trigger automated VHP bio-decontamination cycle *)
    rIn_VHP_Conc_ChA_ppm             : REAL := 0.0;       (* Isolator H2O2 vapor sensor Ch A [ppm] *)
    rIn_VHP_Conc_ChB_ppm             : REAL := 0.0;       (* Isolator H2O2 vapor sensor Ch B [ppm] *)
    rIn_VHP_Conc_ChC_ppm             : REAL := 0.0;       (* Isolator H2O2 vapor sensor Ch C [ppm] *)
    rIn_VHP_VaporizerTemp_degC       : REAL := 125.0;     (* Flash evaporator plate temperature [deg C] *)
    rIn_VHP_LiquidMassFlow_gmin      : REAL := 0.0;       (* 35% w/w H2O2 peristaltic dosing rate [g/min] *)
    rIn_VHP_ExhaustCatalyst_ppm      : REAL := 0.1;       (* Post-scrubber residual H2O2 exhaust concentration [ppm] *)

    (* --- 8. ISO 13849-1 CAT 4 PL e DUAL-CHANNEL SAFETY INPUTS --- *)
    bIn_SIF_ShieldDoorClosed_ChA     : BOOL := TRUE;      (* Lead/Tungsten radiation shield door interlock Ch A *)
    bIn_SIF_ShieldDoorClosed_ChB     : BOOL := TRUE;      (* Lead/Tungsten radiation shield door interlock Ch B *)
    bIn_SIF_EStopHealthy_ChA         : BOOL := TRUE;      (* Dual-channel emergency stop loop Ch A (NC) *)
    bIn_SIF_EStopHealthy_ChB         : BOOL := TRUE;      (* Dual-channel emergency stop loop Ch B (NC) *)
    rIn_SIF_AreaRad_ChA_uSvh         : REAL := 0.12;      (* Perimeter Geiger-Mueller radiation monitor Ch A [uSv/h] *)
    rIn_SIF_AreaRad_ChB_uSvh         : REAL := 0.12;      (* Perimeter Geiger-Mueller radiation monitor Ch B [uSv/h] *)
    bIn_SIF_HVCrowbar_EDM            : BOOL := TRUE;      (* HV crowbar & safety contactor External Device Monitoring *)
    bIn_SIF_SafetyReset              : BOOL := FALSE;     (* Rising-edge safety latch reset pushbutton *)

    (* --- 9. PACKML COMMANDS & ISA-18.2 OPERATOR INTERFACE --- *)
    bIn_Cmd_Start                    : BOOL := FALSE;     (* PackML Start command *)
    bIn_Cmd_Stop                     : BOOL := FALSE;     (* PackML Stop command *)
    bIn_Cmd_Hold                     : BOOL := FALSE;     (* PackML Hold command *)
    bIn_Cmd_Unhold                   : BOOL := FALSE;     (* PackML Unhold command *)
    bIn_Cmd_Suspend                  : BOOL := FALSE;     (* PackML Suspend command *)
    bIn_Cmd_Unsuspend                : BOOL := FALSE;     (* PackML Unsuspend command *)
    bIn_Cmd_Abort                    : BOOL := FALSE;     (* PackML Abort command *)
    bIn_Cmd_Clear                    : BOOL := FALSE;     (* PackML Clear command *)
    bIn_Cmd_Reset                    : BOOL := FALSE;     (* PackML Reset command *)
    bIn_Alarm_AckAll                 : BOOL := FALSE;     (* ISA-18.2 global alarm acknowledge *)
    bIn_Alarm_ShelveReq              : BOOL := FALSE;     (* ISA-18.2 temporary maintenance alarm shelve request *)
    iIn_RecipeID                     : INT  := 1;         (* Active PET bottle SKU recipe identifier *)
    dwIn_BatchID                     : DWORD := 16#0001;  (* Current aseptic production batch serial *)
END_VAR

VAR_OUTPUT
    (* --- 1. E-BEAM DUAL EMITTER ACTUATOR COMMANDS --- *)
    rOut_Emit1_HV_SP_keV             : REAL := 0.0;       (* Emitter 1 HV cathode setpoint [keV] *)
    rOut_Emit1_BeamCurr_SP_mA        : REAL := 0.0;       (* Emitter 1 beam current setpoint [mA] *)
    bOut_Emit1_HV_Enable             : BOOL := FALSE;     (* Emitter 1 HV PSU enable command *)
    rOut_Emit2_HV_SP_keV             : REAL := 0.0;       (* Emitter 2 HV cathode setpoint [keV] *)
    rOut_Emit2_BeamCurr_SP_mA        : REAL := 0.0;       (* Emitter 2 beam current setpoint [mA] *)
    bOut_Emit2_HV_Enable             : BOOL := FALSE;     (* Emitter 2 HV PSU enable command *)
    rOut_FoilCoolingN2Valve_Pct      : REAL := 0.0;       (* Titanium foil sterile N2 cooling proportional valve [%] *)
    rOut_MagneticScanAmp_mA          : REAL := 0.0;       (* Beam raster magnetic coil current amplitude [mA] *)

    (* --- 2. CAROUSEL, RINSING & ISOLATOR OVERPRESSURE ACTUATORS --- *)
    rOut_CarouselSpeed_SP_bph        : REAL := 0.0;       (* Rotary carousel servo drive velocity setpoint [bph] *)
    rOut_RinseWaterValve_Pct         : REAL := 0.0;       (* Aseptic rinsing water manifold control valve [%] *)
    rOut_SterileN2BlowValve_Pct      : REAL := 0.0;       (* Post-rinse sterile N2 drying valve [%] *)
    rOut_HEPA_SupplyBlower_Pct       : REAL := 0.0;       (* Main ISO 5 sterile air supply VFD command [%] *)
    rOut_IsoZ1_ExhaustDamper_Pct     : REAL := 0.0;       (* Zone 1 isolator exhaust modulating damper [%] *)
    rOut_IsoZ2_ExhaustDamper_Pct     : REAL := 0.0;       (* Zone 2 isolator exhaust modulating damper [%] *)
    rOut_IsoZ3_ExhaustDamper_Pct     : REAL := 0.0;       (* Zone 3 isolator exhaust modulating damper [%] *)
    dwOut_NozzleSectorMask_Low       : DWORD := 0;        (* Active rinsing nozzles 1..32 firing bitmask *)
    dwOut_NozzleSectorMask_High      : DWORD := 0;        (* Active rinsing nozzles 33..60 firing bitmask *)

    (* --- 3. VHP BIO-DECONTAMINATION ACTUATORS --- *)
    rOut_VHP_InjectionRate_gmin      : REAL := 0.0;       (* 35% H2O2 dosing pump command [g/min] *)
    rOut_VHP_VaporizerTemp_SP_degC   : REAL := 25.0;      (* Flash vaporizer PID setpoint [deg C] *)
    bOut_VHP_CatalyticLoopActive     : BOOL := FALSE;     (* Engage catalytic H2O2 scrubber recirculation *)

    (* --- 4. CAT 4 PL e SAFETY INSTRUMENTED OUTPUTS --- *)
    bOut_SIF_HV_STO_ChA              : BOOL := FALSE;     (* Safe Torque / HV Off channel A (TRUE=Energize Permit) *)
    bOut_SIF_HV_STO_ChB              : BOOL := FALSE;     (* Safe Torque / HV Off channel B (TRUE=Energize Permit) *)
    bOut_SIF_BeamShutter_Close       : BOOL := TRUE;      (* Mechanical tungsten beam shutter fail-safe close *)
    bOut_SIF_Carousel_STO            : BOOL := FALSE;     (* Carousel servo Safe Torque Off permit *)
    bOut_SIF_VHP_Lockout             : BOOL := TRUE;      (* Hardware VHP injection lockout valve (TRUE=Locked) *)
    bOut_SIF_SafeStateLatched        : BOOL := FALSE;     (* Cat 4 PL e safety trip latched *)

    (* --- 5. CYBER-PHYSICAL ESTIMATES, SPC, PACKML & TELEMETRY --- *)
    rOut_Est_SurfaceDose_kGy         : REAL := 0.0;       (* Kalman-observed outer/inner bottle surface dose [kGy] *)
    rOut_Est_InnerWallDose_kGy       : REAL := 0.0;       (* Observed interior neck & shoulder dose [kGy] *)
    rOut_Est_PenetrationDepth_um     : REAL := 0.0;       (* Bethe-Bloch CSDA electron penetration depth in PET [um] *)
    rOut_Est_LogReduction_SLR        : REAL := 0.0;       (* Sterility Log Reduction factor (Bacillus pumilus) [log10] *)
    rOut_Est_IsolatorCascade_Pa      : REAL := 0.0;       (* Minimum isolator cascade overpressure margin [Pa] *)
    rOut_SPC_Dose_Cpk                : REAL := 0.0;       (* 50-batch rolling capability index Cpk *)
    rOut_SPC_Dose_Mean_kGy           : REAL := 0.0;       (* 50-batch rolling mean absorbed dose [kGy] *)
    rOut_SPC_Dose_StdDev_kGy         : REAL := 0.0;       (* 50-batch rolling standard deviation [kGy] *)
    bOut_BatchSterilityValid         : BOOL := FALSE;     (* FDA 21 CFR 113/179 compliant batch sterility release *)
    iOut_PackML_State                : INT  := 2;         (* Active PackML state (0..17) *)
    iOut_VHP_Phase                   : INT  := 0;         (* Active VHP cycle phase (0=Off, 1..5=Cycle) *)
    iOut_ActiveAlarmCount            : INT  := 0;         (* Number of active ISA-18.2 alarms *)
    iOut_FirstOutAlarmID             : INT  := 0;         (* First-out root cause alarm ID *)
    dwOut_Telemetry_StatusWord0      : DWORD := 0;        (* 32-bit packed operational status register 0 *)
    dwOut_Telemetry_StatusWord1      : DWORD := 0;        (* 32-bit packed VHP & SPC diagnostic register 1 *)
    dwOut_AlarmWord_Crit_HH          : DWORD := 0;        (* 32-bit packed Critical HH/LL alarm bitfield *)
    dwOut_AlarmWord_Warn_HL          : DWORD := 0;        (* 32-bit packed Warning H/L alarm bitfield *)
    dwOut_TMR_HealthWord             : DWORD := 0;        (* 32-bit packed 2oo3 TMR voting channel health *)
    dwOut_SIF_DiagWord               : DWORD := 0;        (* 32-bit packed Cat 4 PL e SIF diagnostic register *)
END_VAR

VAR
    (* ======================================================================== *)
    (* INTERNAL CYBER-PHYSICAL CONSTANTS, STATE MATRICES & CONTROL BUFFERS      *)
    (* ======================================================================== *)
    bInitDone                        : BOOL := FALSE;     (* One-scan matrix & parameter initialization latch *)
    rDt_s                            : REAL := 0.01;      (* Scan period converted to seconds [s] *)
    iScanCounter                     : DINT := 0;         (* Monotonic PLC cycle counter *)

    (* --- PACKML 17-STATE ENUMERATION CONSTANTS --- *)
    cPACKML_UNDEFINED                : INT := 0;
    cPACKML_CLEARING                 : INT := 1;
    cPACKML_STOPPED                  : INT := 2;
    cPACKML_STARTING                 : INT := 3;
    cPACKML_IDLE                     : INT := 4;
    cPACKML_SUSPENDED                : INT := 5;
    cPACKML_EXECUTE                  : INT := 6;
    cPACKML_STOPPING                 : INT := 7;
    cPACKML_ABORTING                 : INT := 8;
    cPACKML_ABORTED                  : INT := 9;
    cPACKML_HOLDING                  : INT := 10;
    cPACKML_HELD                     : INT := 11;
    cPACKML_UNHOLDING                : INT := 12;
    cPACKML_SUSPENDING               : INT := 13;
    cPACKML_UNSUSPENDING             : INT := 14;
    cPACKML_RESETTING                : INT := 15;
    cPACKML_COMPLETING               : INT := 16;
    cPACKML_COMPLETE                 : INT := 17;

    (* --- PACKML & VHP STATE REGISTERS --- *)
    iState_PackML                    : INT := 2;          (* Current PackML state *)
    iPrevState_PackML                : INT := 2;          (* Previous scan PackML state *)
    rPackML_DwellTimer_s             : REAL := 0.0;       (* Active state dwell timer [s] *)
    iVHP_Phase                       : INT := 0;          (* 0=Idle,1=Cond,2=Gas,3=Dwell,4=Aeration,5=Verify *)
    rVHP_PhaseTimer_s                : REAL := 0.0;       (* VHP phase elapsed timer [s] *)
    rVHP_IntegralDose_ppm_s          : REAL := 0.0;       (* Integrated H2O2 CT exposure [ppm*s] *)
    bVHP_SterileValid                : BOOL := FALSE;     (* Isolator 6-log sporicidal bio-decon certified *)

    (* --- 2oo3 TMR VOTING STRUCTURES FOR 6 CRITICAL TRIADS --- *)
    (* Triad 1: Emitter 1 HV [keV] | Triad 2: Emitter 1 Current [mA] *)
    (* Triad 3: Emitter 2 HV [keV] | Triad 4: Emitter 2 Current [mA] *)
    (* Triad 5: Zone 1 Isolator dP [Pa] | Triad 6: VHP H2O2 [ppm]    *)
    (* Triad 7: Faraday Dose [kGy]                                   *)
    arTMR_Voted                      : ARRAY[1..7] OF REAL;
    abTMR_ChA_Valid                  : ARRAY[1..7] OF BOOL;
    abTMR_ChB_Valid                  : ARRAY[1..7] OF BOOL;
    abTMR_ChC_Valid                  : ARRAY[1..7] OF BOOL;
    arTMR_DiscrepTimer_AB_s          : ARRAY[1..7] OF REAL;
    arTMR_DiscrepTimer_BC_s          : ARRAY[1..7] OF REAL;
    arTMR_DiscrepTimer_AC_s          : ARRAY[1..7] OF REAL;
    aiTMR_Mode                       : ARRAY[1..7] OF INT;  (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=Fault *)
    arTMR_PrevVoted                  : ARRAY[1..7] OF REAL;
    arTMR_BumplessBias               : ARRAY[1..7] OF REAL;
    arTMR_DiscrepLimit               : ARRAY[1..7] OF REAL;
    arTMR_MinScale                   : ARRAY[1..7] OF REAL;
    arTMR_MaxScale                   : ARRAY[1..7] OF REAL;

    (* --- 8x8 DISCRETE STATE-SPACE & LUENBERGER OBSERVER MATRICES --- *)
    (* States x[1..8]: *)
    (*   x1: Emitter 1 Surface Dose Rate [kGy/s] *)
    (*   x2: Emitter 2 Inner-Wall Dose Rate [kGy/s] *)
    (*   x3: Emitter 1 Titanium Window Temp [deg C] *)
    (*   x4: Emitter 2 Titanium Window Temp [deg C] *)
    (*   x5: Isolator Zone 1 Overpressure [Pa] *)
    (*   x6: Isolator Zone 2 Rinse Overpressure [Pa] *)
    (*   x7: Radiolytic Ozone Concentration [ppm] *)
    (*   x8: Cumulative Bottle Sterility Log Reduction [log10] *)
    (* Inputs u[1..6]: *)
    (*   u1: Emitter 1 Beam Current SP [mA] *)
    (*   u2: Emitter 2 Beam Current SP [mA] *)
    (*   u3: Foil N2 Cooling Valve [%] *)
    (*   u4: HEPA Supply Blower VFD [%] *)
    (*   u5: Zone 1 Exhaust Damper [%] *)
    (*   u6: Carousel Velocity [bph/1000] *)
    (* Outputs y[1..6]: *)
    (*   y1: Faraday Integrated Dose [kGy] *)
    (*   y2: Emitter 1 Foil Temp [deg C] *)
    (*   y3: Emitter 2 Foil Temp [deg C] *)
    (*   y4: Zone 1 Isolator dP [Pa] *)
    (*   y5: Zone 2 Isolator dP [Pa] *)
    (*   y6: Exhaust Ozone [ppm] *)
    aA_mat                           : ARRAY[1..8, 1..8] OF REAL;
    aB_mat                           : ARRAY[1..8, 1..6] OF REAL;
    aC_mat                           : ARRAY[1..6, 1..8] OF REAL;
    aD_mat                           : ARRAY[1..6, 1..6] OF REAL;
    aL_obs                           : ARRAY[1..8, 1..6] OF REAL;
    arX_hat                          : ARRAY[1..8] OF REAL;
    arX_next                         : ARRAY[1..8] OF REAL;
    arU_curr                         : ARRAY[1..6] OF REAL;
    arU_prev                         : ARRAY[1..6] OF REAL;
    arY_meas                         : ARRAY[1..6] OF REAL;
    arY_hat                          : ARRAY[1..6] OF REAL;
    arY_innov                        : ARRAY[1..6] OF REAL;
    arX_ref                          : ARRAY[1..8] OF REAL;
    arU_ref                          : ARRAY[1..6] OF REAL;
    rPhys_PenetrationDepth_um        : REAL := 265.0;     (* Bethe-Bloch CSDA range in PET [um] *)
    rPhys_DwellTimeBottle_ms         : REAL := 75.0;      (* Single-bottle beam residence time [ms] *)

    (* --- RECEDING-HORIZON MPC (N=8) MATRICES & UNROLLED BUFFERS --- *)
    aQ_mpc                           : ARRAY[1..8, 1..8] OF REAL;
    aR_mpc                           : ARRAY[1..6, 1..6] OF REAL;
    aS_slew                          : ARRAY[1..6] OF REAL;
    aP_term                          : ARRAY[1..8, 1..8] OF REAL;
    arU_min                          : ARRAY[1..6] OF REAL;
    arU_max                          : ARRAY[1..6] OF REAL;
    arDU_max                         : ARRAY[1..6] OF REAL;
    aX_pred                          : ARRAY[1..8, 1..8] OF REAL;   (* [horizon k=1..8, state i=1..8] *)
    aE_pred                          : ARRAY[1..8, 1..8] OF REAL;   (* [horizon k=1..8, state i=1..8] *)
    aU_seq                           : ARRAY[1..8, 1..6] OF REAL;   (* [horizon k=1..8, input j=1..6] *)
    aLambda_adj                      : ARRAY[1..8, 1..8] OF REAL;   (* Adjoint costate vectors *)
    aGrad_u                          : ARRAY[1..8, 1..6] OF REAL;   (* Control gradient *)
    rMPC_PGD_StepSize                : REAL := 0.0025;    (* Projected gradient descent alpha *)
    rMPC_Cost_State                  : REAL := 0.0;       (* Stage state tracking cost J_x *)
    rMPC_Cost_Control                : REAL := 0.0;       (* Stage control effort cost J_u *)
    rMPC_Cost_Slew                   : REAL := 0.0;       (* Actuator slew penalty cost J_du *)
    rMPC_Cost_Terminal               : REAL := 0.0;       (* Terminal Riccati cost J_term *)
    rMPC_Cost_Total                  : REAL := 0.0;       (* Total receding-horizon cost J_N *)

    (* --- 60-STATION ROTARY BOTTLE POCKET SHIFT REGISTER --- *)
    arPocket_Dose_kGy                : ARRAY[1..60] OF REAL;
    abPocket_Present                 : ARRAY[1..60] OF BOOL;
    abPocket_RinseOK                 : ARRAY[1..60] OF BOOL;
    abPocket_SterilePass             : ARRAY[1..60] OF BOOL;
    iActiveIndexPocket               : INT := 1;
    iPrevIndexPocket                 : INT := 1;
    rBottleRejectCount               : DINT := 0;
    rBottleAcceptCount               : DINT := 0;

    (* --- ANSI/ISA-18.2 24-POINT MULTI-TIER ALARM ARRAYS --- *)
    arAlm_PV                         : ARRAY[1..24] OF REAL;
    arAlm_HH_SP                      : ARRAY[1..24] OF REAL;
    arAlm_H_SP                       : ARRAY[1..24] OF REAL;
    arAlm_L_SP                       : ARRAY[1..24] OF REAL;
    arAlm_LL_SP                      : ARRAY[1..24] OF REAL;
    arAlm_Deadband                   : ARRAY[1..24] OF REAL;
    arAlm_OnDelay_s                  : ARRAY[1..24] OF REAL;
    arAlm_Timer_HH_s                 : ARRAY[1..24] OF REAL;
    arAlm_Timer_H_s                  : ARRAY[1..24] OF REAL;
    arAlm_Timer_L_s                  : ARRAY[1..24] OF REAL;
    arAlm_Timer_LL_s                 : ARRAY[1..24] OF REAL;
    abAlm_Raw_HH                     : ARRAY[1..24] OF BOOL;
    abAlm_Raw_H                      : ARRAY[1..24] OF BOOL;
    abAlm_Raw_L                      : ARRAY[1..24] OF BOOL;
    abAlm_Raw_LL                     : ARRAY[1..24] OF BOOL;
    aiAlm_ISA_State                  : ARRAY[1..24] OF INT;  (* 0=NORM,1=UNACK,2=ACK,3=RTN_UNACK,4=SHELVED,5=SUPPR *)
    aiAlm_ChatterCount               : ARRAY[1..24] OF INT;
    abAlm_Escalated                  : ARRAY[1..24] OF BOOL;
    iFirstOutAlarmID                 : INT := 0;

    (* --- CAT 4 PL e DUAL-CHANNEL SAFETY DIAGNOSTIC VARIABLES --- *)
    rSIF_DiscrepTimer_Door_s         : REAL := 0.0;
    rSIF_DiscrepTimer_EStop_s        : REAL := 0.0;
    rSIF_DiscrepTimer_Rad_s          : REAL := 0.0;
    bSIF_DoorFault                   : BOOL := FALSE;
    bSIF_EStopFault                  : BOOL := FALSE;
    bSIF_RadFault                    : BOOL := FALSE;
    bSIF_EDMFault                    : BOOL := FALSE;
    bSIF_SafeLatch                   : BOOL := FALSE;
    bSIF_PrevReset                   : BOOL := FALSE;
    rSIF_ProofTestTimer_h            : REAL := 0.0;

    (* --- 50-BATCH ROLLING SPC Cpk RING BUFFER --- *)
    arSPC_DoseBuf_kGy                : ARRAY[1..50] OF REAL;
    arSPC_LogRedBuf                  : ARRAY[1..50] OF REAL;
    iSPC_HeadIdx                     : INT := 1;
    iSPC_SampleCount                 : INT := 0;
    rSPC_LSL_Dose_kGy                : REAL := 22.0;      (* FDA validated minimum sterilization dose [kGy] *)
    rSPC_USL_Dose_kGy                : REAL := 32.0;      (* Polymer embrittlement upper dose limit [kGy] *)
    bSPC_NelsonRule1                 : BOOL := FALSE;     (* Point beyond 3-sigma control limit *)
    bSPC_NelsonRule2                 : BOOL := FALSE;     (* 9 consecutive points on same side of mean *)
    bSPC_PrevRecordTrigger           : BOOL := FALSE;
    iIdx                             : INT := 0;
    iJdx                             : INT := 0;
    rTmp_Sum                         : REAL := 0.0;
    rTmp_Var                         : REAL := 0.0;
    rTmp_Cpu                         : REAL := 0.0;
    rTmp_Cpl                         : REAL := 0.0;
    rTmp_Mean                        : REAL := 0.0;
    rTmp_Std                         : REAL := 0.0;
    rTmp_Diff                        : REAL := 0.0;
END_VAR

(* ============================================================================ *)
(* PHASE 0: ONE-SCAN DETERMINISTIC INITIALIZATION OF MATRICES & SETPOINTS       *)
(* ============================================================================ *)
iScanCounter := iScanCounter + 1;
IF rIn_ScanTime_ms < 1.0 THEN
    rDt_s := 0.001; (* Clamp minimum cycle time 1.0 [ms] *)
ELSIF rIn_ScanTime_ms > 200.0 THEN
    rDt_s := 0.200; (* Clamp maximum cycle time 200.0 [ms] *)
ELSE
    rDt_s := rIn_ScanTime_ms * 0.001;
END_IF;

IF NOT bInitDone THEN
    (* --- Initialize 2oo3 TMR Discrepancy & Range Parameters --- *)
    (* Triad 1: Emitter 1 HV [keV] *)
    arTMR_DiscrepLimit[1] := 5.00;
    arTMR_MinScale[1] := 0.00;
    arTMR_MaxScale[1] := 250.00;
    aiTMR_Mode[1] := 3;
    abTMR_ChA_Valid[1] := TRUE;
    abTMR_ChB_Valid[1] := TRUE;
    abTMR_ChC_Valid[1] := TRUE;
    arTMR_DiscrepTimer_AB_s[1] := 0.0;
    arTMR_DiscrepTimer_BC_s[1] := 0.0;
    arTMR_DiscrepTimer_AC_s[1] := 0.0;
    arTMR_PrevVoted[1] := 0.0;
    arTMR_BumplessBias[1] := 0.0;
    (* Triad 2: Emitter 1 Beam Current [mA] *)
    arTMR_DiscrepLimit[2] := 1.50;
    arTMR_MinScale[2] := 0.00;
    arTMR_MaxScale[2] := 45.00;
    aiTMR_Mode[2] := 3;
    abTMR_ChA_Valid[2] := TRUE;
    abTMR_ChB_Valid[2] := TRUE;
    abTMR_ChC_Valid[2] := TRUE;
    arTMR_DiscrepTimer_AB_s[2] := 0.0;
    arTMR_DiscrepTimer_BC_s[2] := 0.0;
    arTMR_DiscrepTimer_AC_s[2] := 0.0;
    arTMR_PrevVoted[2] := 0.0;
    arTMR_BumplessBias[2] := 0.0;
    (* Triad 3: Emitter 2 HV [keV] *)
    arTMR_DiscrepLimit[3] := 5.00;
    arTMR_MinScale[3] := 0.00;
    arTMR_MaxScale[3] := 250.00;
    aiTMR_Mode[3] := 3;
    abTMR_ChA_Valid[3] := TRUE;
    abTMR_ChB_Valid[3] := TRUE;
    abTMR_ChC_Valid[3] := TRUE;
    arTMR_DiscrepTimer_AB_s[3] := 0.0;
    arTMR_DiscrepTimer_BC_s[3] := 0.0;
    arTMR_DiscrepTimer_AC_s[3] := 0.0;
    arTMR_PrevVoted[3] := 0.0;
    arTMR_BumplessBias[3] := 0.0;
    (* Triad 4: Emitter 2 Beam Current [mA] *)
    arTMR_DiscrepLimit[4] := 1.20;
    arTMR_MinScale[4] := 0.00;
    arTMR_MaxScale[4] := 35.00;
    aiTMR_Mode[4] := 3;
    abTMR_ChA_Valid[4] := TRUE;
    abTMR_ChB_Valid[4] := TRUE;
    abTMR_ChC_Valid[4] := TRUE;
    arTMR_DiscrepTimer_AB_s[4] := 0.0;
    arTMR_DiscrepTimer_BC_s[4] := 0.0;
    arTMR_DiscrepTimer_AC_s[4] := 0.0;
    arTMR_PrevVoted[4] := 0.0;
    arTMR_BumplessBias[4] := 0.0;
    (* Triad 5: Isolator Zone 1 dP [Pa] *)
    arTMR_DiscrepLimit[5] := 4.00;
    arTMR_MinScale[5] := -50.00;
    arTMR_MaxScale[5] := 250.00;
    aiTMR_Mode[5] := 3;
    abTMR_ChA_Valid[5] := TRUE;
    abTMR_ChB_Valid[5] := TRUE;
    abTMR_ChC_Valid[5] := TRUE;
    arTMR_DiscrepTimer_AB_s[5] := 0.0;
    arTMR_DiscrepTimer_BC_s[5] := 0.0;
    arTMR_DiscrepTimer_AC_s[5] := 0.0;
    arTMR_PrevVoted[5] := 0.0;
    arTMR_BumplessBias[5] := 0.0;
    (* Triad 6: VHP H2O2 Concentration [ppm] *)
    arTMR_DiscrepLimit[6] := 25.00;
    arTMR_MinScale[6] := 0.00;
    arTMR_MaxScale[6] := 2000.00;
    aiTMR_Mode[6] := 3;
    abTMR_ChA_Valid[6] := TRUE;
    abTMR_ChB_Valid[6] := TRUE;
    abTMR_ChC_Valid[6] := TRUE;
    arTMR_DiscrepTimer_AB_s[6] := 0.0;
    arTMR_DiscrepTimer_BC_s[6] := 0.0;
    arTMR_DiscrepTimer_AC_s[6] := 0.0;
    arTMR_PrevVoted[6] := 0.0;
    arTMR_BumplessBias[6] := 0.0;
    (* Triad 7: Faraday Cup Dose [kGy] *)
    arTMR_DiscrepLimit[7] := 1.50;
    arTMR_MinScale[7] := 0.00;
    arTMR_MaxScale[7] := 60.00;
    aiTMR_Mode[7] := 3;
    abTMR_ChA_Valid[7] := TRUE;
    abTMR_ChB_Valid[7] := TRUE;
    abTMR_ChC_Valid[7] := TRUE;
    arTMR_DiscrepTimer_AB_s[7] := 0.0;
    arTMR_DiscrepTimer_BC_s[7] := 0.0;
    arTMR_DiscrepTimer_AC_s[7] := 0.0;
    arTMR_PrevVoted[7] := 0.0;
    arTMR_BumplessBias[7] := 0.0;

    (* --- Initialize Discrete 8x8 State-Space Matrix A (Ts = 10 [ms]) --- *)
    aA_mat[1,1] := 0.92000;
    aA_mat[1,2] := 0.01500;
    aA_mat[1,3] := -0.00200;
    aA_mat[1,4] := 0.00000;
    aA_mat[1,5] := 0.00000;
    aA_mat[1,6] := 0.00000;
    aA_mat[1,7] := -0.00050;
    aA_mat[1,8] := 0.00000;
    aA_mat[2,1] := 0.01200;
    aA_mat[2,2] := 0.91500;
    aA_mat[2,3] := 0.00000;
    aA_mat[2,4] := -0.00220;
    aA_mat[2,5] := 0.00000;
    aA_mat[2,6] := 0.00000;
    aA_mat[2,7] := -0.00040;
    aA_mat[2,8] := 0.00000;
    aA_mat[3,1] := 0.08500;
    aA_mat[3,2] := 0.00000;
    aA_mat[3,3] := 0.96500;
    aA_mat[3,4] := 0.00400;
    aA_mat[3,5] := -0.00100;
    aA_mat[3,6] := 0.00000;
    aA_mat[3,7] := 0.00000;
    aA_mat[3,8] := 0.00000;
    aA_mat[4,1] := 0.00000;
    aA_mat[4,2] := 0.09200;
    aA_mat[4,3] := 0.00400;
    aA_mat[4,4] := 0.96200;
    aA_mat[4,5] := -0.00120;
    aA_mat[4,6] := 0.00000;
    aA_mat[4,7] := 0.00000;
    aA_mat[4,8] := 0.00000;
    aA_mat[5,1] := 0.00000;
    aA_mat[5,2] := 0.00000;
    aA_mat[5,3] := 0.00150;
    aA_mat[5,4] := 0.00100;
    aA_mat[5,5] := 0.94000;
    aA_mat[5,6] := 0.02800;
    aA_mat[5,7] := -0.00020;
    aA_mat[5,8] := 0.00000;
    aA_mat[6,1] := 0.00000;
    aA_mat[6,2] := 0.00000;
    aA_mat[6,3] := 0.00000;
    aA_mat[6,4] := 0.00000;
    aA_mat[6,5] := 0.03200;
    aA_mat[6,6] := 0.93500;
    aA_mat[6,7] := 0.00000;
    aA_mat[6,8] := 0.00000;
    aA_mat[7,1] := 0.14000;
    aA_mat[7,2] := 0.11000;
    aA_mat[7,3] := 0.00500;
    aA_mat[7,4] := 0.00400;
    aA_mat[7,5] := -0.01800;
    aA_mat[7,6] := -0.01200;
    aA_mat[7,7] := 0.91000;
    aA_mat[7,8] := 0.00000;
    aA_mat[8,1] := 0.06800;
    aA_mat[8,2] := 0.05900;
    aA_mat[8,3] := -0.00040;
    aA_mat[8,4] := -0.00040;
    aA_mat[8,5] := 0.00080;
    aA_mat[8,6] := 0.00040;
    aA_mat[8,7] := 0.00000;
    aA_mat[8,8] := 0.88500;

    (* --- Initialize Discrete 8x6 Input Matrix B --- *)
    aB_mat[1,1] := 0.14500;
    aB_mat[1,2] := 0.00800;
    aB_mat[1,3] := -0.00100;
    aB_mat[1,4] := 0.00000;
    aB_mat[1,5] := 0.00000;
    aB_mat[1,6] := -0.04200;
    aB_mat[2,1] := 0.00600;
    aB_mat[2,2] := 0.15200;
    aB_mat[2,3] := -0.00120;
    aB_mat[2,4] := 0.00000;
    aB_mat[2,5] := 0.00000;
    aB_mat[2,6] := -0.03800;
    aB_mat[3,1] := 0.04200;
    aB_mat[3,2] := 0.00000;
    aB_mat[3,3] := -0.06800;
    aB_mat[3,4] := -0.00500;
    aB_mat[3,5] := 0.00000;
    aB_mat[3,6] := 0.00200;
    aB_mat[4,1] := 0.00000;
    aB_mat[4,2] := 0.04800;
    aB_mat[4,3] := -0.07100;
    aB_mat[4,4] := -0.00400;
    aB_mat[4,5] := 0.00000;
    aB_mat[4,6] := 0.00200;
    aB_mat[5,1] := 0.00000;
    aB_mat[5,2] := 0.00000;
    aB_mat[5,3] := 0.01800;
    aB_mat[5,4] := 0.09500;
    aB_mat[5,5] := -0.08200;
    aB_mat[5,6] := -0.00500;
    aB_mat[6,1] := 0.00000;
    aB_mat[6,2] := 0.00000;
    aB_mat[6,3] := 0.00500;
    aB_mat[6,4] := 0.08400;
    aB_mat[6,5] := -0.04500;
    aB_mat[6,6] := -0.00400;
    aB_mat[7,1] := 0.06200;
    aB_mat[7,2] := 0.05500;
    aB_mat[7,3] := 0.00000;
    aB_mat[7,4] := -0.03400;
    aB_mat[7,5] := -0.02800;
    aB_mat[7,6] := 0.00100;
    aB_mat[8,1] := 0.01900;
    aB_mat[8,2] := 0.01750;
    aB_mat[8,3] := 0.00000;
    aB_mat[8,4] := 0.00050;
    aB_mat[8,5] := 0.00000;
    aB_mat[8,6] := -0.01450;

    (* --- Initialize 6x8 Output Observation Matrix C & 6x6 Feedthrough D --- *)
    aC_mat[1,1] := 0.07500;
    aC_mat[1,2] := 0.06500;
    aC_mat[1,3] := 0.00000;
    aC_mat[1,4] := 0.00000;
    aC_mat[1,5] := 0.00000;
    aC_mat[1,6] := 0.00000;
    aC_mat[1,7] := 0.00000;
    aC_mat[1,8] := 0.31000;
    aC_mat[2,1] := 0.00000;
    aC_mat[2,2] := 0.00000;
    aC_mat[2,3] := 1.00000;
    aC_mat[2,4] := 0.00000;
    aC_mat[2,5] := 0.00000;
    aC_mat[2,6] := 0.00000;
    aC_mat[2,7] := 0.00000;
    aC_mat[2,8] := 0.00000;
    aC_mat[3,1] := 0.00000;
    aC_mat[3,2] := 0.00000;
    aC_mat[3,3] := 0.00000;
    aC_mat[3,4] := 1.00000;
    aC_mat[3,5] := 0.00000;
    aC_mat[3,6] := 0.00000;
    aC_mat[3,7] := 0.00000;
    aC_mat[3,8] := 0.00000;
    aC_mat[4,1] := 0.00000;
    aC_mat[4,2] := 0.00000;
    aC_mat[4,3] := 0.00000;
    aC_mat[4,4] := 0.00000;
    aC_mat[4,5] := 1.00000;
    aC_mat[4,6] := 0.00000;
    aC_mat[4,7] := 0.00000;
    aC_mat[4,8] := 0.00000;
    aC_mat[5,1] := 0.00000;
    aC_mat[5,2] := 0.00000;
    aC_mat[5,3] := 0.00000;
    aC_mat[5,4] := 0.00000;
    aC_mat[5,5] := 0.00000;
    aC_mat[5,6] := 1.00000;
    aC_mat[5,7] := 0.00000;
    aC_mat[5,8] := 0.00000;
    aC_mat[6,1] := 0.00000;
    aC_mat[6,2] := 0.00000;
    aC_mat[6,3] := 0.00000;
    aC_mat[6,4] := 0.00000;
    aC_mat[6,5] := 0.00000;
    aC_mat[6,6] := 0.00000;
    aC_mat[6,7] := 1.00000;
    aC_mat[6,8] := 0.00000;
    aD_mat[1,1] := 0.01200;
    aD_mat[1,2] := 0.01200;
    aD_mat[1,3] := 0.00000;
    aD_mat[1,4] := 0.00000;
    aD_mat[1,5] := 0.00000;
    aD_mat[1,6] := 0.00000;
    aD_mat[2,1] := 0.00000;
    aD_mat[2,2] := 0.00000;
    aD_mat[2,3] := 0.00000;
    aD_mat[2,4] := 0.00000;
    aD_mat[2,5] := 0.00000;
    aD_mat[2,6] := 0.00000;
    aD_mat[3,1] := 0.00000;
    aD_mat[3,2] := 0.00000;
    aD_mat[3,3] := 0.00000;
    aD_mat[3,4] := 0.00000;
    aD_mat[3,5] := 0.00000;
    aD_mat[3,6] := 0.00000;
    aD_mat[4,1] := 0.00000;
    aD_mat[4,2] := 0.00000;
    aD_mat[4,3] := 0.00000;
    aD_mat[4,4] := 0.00000;
    aD_mat[4,5] := 0.00000;
    aD_mat[4,6] := 0.00000;
    aD_mat[5,1] := 0.00000;
    aD_mat[5,2] := 0.00000;
    aD_mat[5,3] := 0.00000;
    aD_mat[5,4] := 0.00000;
    aD_mat[5,5] := 0.00000;
    aD_mat[5,6] := 0.00000;
    aD_mat[6,1] := 0.00000;
    aD_mat[6,2] := 0.00000;
    aD_mat[6,3] := 0.00000;
    aD_mat[6,4] := 0.00000;
    aD_mat[6,5] := 0.00000;
    aD_mat[6,6] := 0.00000;

    (* --- Initialize 8x6 Luenberger Observer Gain Matrix L_obs --- *)
    aL_obs[1,1] := 0.24000;
    aL_obs[1,2] := -0.00500;
    aL_obs[1,3] := 0.00000;
    aL_obs[1,4] := 0.00000;
    aL_obs[1,5] := 0.00000;
    aL_obs[1,6] := -0.01000;
    aL_obs[2,1] := 0.21000;
    aL_obs[2,2] := 0.00000;
    aL_obs[2,3] := -0.00500;
    aL_obs[2,4] := 0.00000;
    aL_obs[2,5] := 0.00000;
    aL_obs[2,6] := -0.00900;
    aL_obs[3,1] := 0.01000;
    aL_obs[3,2] := 0.35000;
    aL_obs[3,3] := 0.00000;
    aL_obs[3,4] := -0.00200;
    aL_obs[3,5] := 0.00000;
    aL_obs[3,6] := 0.00000;
    aL_obs[4,1] := 0.01000;
    aL_obs[4,2] := 0.00000;
    aL_obs[4,3] := 0.35000;
    aL_obs[4,4] := -0.00200;
    aL_obs[4,5] := 0.00000;
    aL_obs[4,6] := 0.00000;
    aL_obs[5,1] := 0.00000;
    aL_obs[5,2] := 0.00200;
    aL_obs[5,3] := 0.00200;
    aL_obs[5,4] := 0.42000;
    aL_obs[5,5] := 0.03500;
    aL_obs[5,6] := 0.00000;
    aL_obs[6,1] := 0.00000;
    aL_obs[6,2] := 0.00000;
    aL_obs[6,3] := 0.00000;
    aL_obs[6,4] := 0.04500;
    aL_obs[6,5] := 0.41000;
    aL_obs[6,6] := 0.00000;
    aL_obs[7,1] := 0.08500;
    aL_obs[7,2] := 0.00000;
    aL_obs[7,3] := 0.00000;
    aL_obs[7,4] := -0.01500;
    aL_obs[7,5] := -0.01000;
    aL_obs[7,6] := 0.38000;
    aL_obs[8,1] := 0.18500;
    aL_obs[8,2] := 0.00000;
    aL_obs[8,3] := 0.00000;
    aL_obs[8,4] := 0.00200;
    aL_obs[8,5] := 0.00100;
    aL_obs[8,6] := 0.00000;

    (* --- Initialize MPC Cost Weights Q (8x8), R (6x6), S_slew (6), P_term (8x8) --- *)
    aQ_mpc[1,1] := 18.0000;
    aP_term[1,1] := 42.3000;
    aQ_mpc[1,2] := 1.8000;
    aP_term[1,2] := 4.2300;
    aQ_mpc[1,3] := 0.0000;
    aP_term[1,3] := 0.0000;
    aQ_mpc[1,4] := 0.0000;
    aP_term[1,4] := 0.0000;
    aQ_mpc[1,5] := 0.0000;
    aP_term[1,5] := 0.0000;
    aQ_mpc[1,6] := 0.0000;
    aP_term[1,6] := 0.0000;
    aQ_mpc[1,7] := 0.0000;
    aP_term[1,7] := 0.0000;
    aQ_mpc[1,8] := 2.4000;
    aP_term[1,8] := 5.6400;
    aQ_mpc[2,1] := 1.8000;
    aP_term[2,1] := 4.2300;
    aQ_mpc[2,2] := 18.0000;
    aP_term[2,2] := 42.3000;
    aQ_mpc[2,3] := 0.0000;
    aP_term[2,3] := 0.0000;
    aQ_mpc[2,4] := 0.0000;
    aP_term[2,4] := 0.0000;
    aQ_mpc[2,5] := 0.0000;
    aP_term[2,5] := 0.0000;
    aQ_mpc[2,6] := 0.0000;
    aP_term[2,6] := 0.0000;
    aQ_mpc[2,7] := 0.0000;
    aP_term[2,7] := 0.0000;
    aQ_mpc[2,8] := 2.4000;
    aP_term[2,8] := 5.6400;
    aQ_mpc[3,1] := 0.0000;
    aP_term[3,1] := 0.0000;
    aQ_mpc[3,2] := 0.0000;
    aP_term[3,2] := 0.0000;
    aQ_mpc[3,3] := 2.5000;
    aP_term[3,3] := 5.8750;
    aQ_mpc[3,4] := 0.0000;
    aP_term[3,4] := 0.0000;
    aQ_mpc[3,5] := 0.0000;
    aP_term[3,5] := 0.0000;
    aQ_mpc[3,6] := 0.0000;
    aP_term[3,6] := 0.0000;
    aQ_mpc[3,7] := 0.0000;
    aP_term[3,7] := 0.0000;
    aQ_mpc[3,8] := 0.0000;
    aP_term[3,8] := 0.0000;
    aQ_mpc[4,1] := 0.0000;
    aP_term[4,1] := 0.0000;
    aQ_mpc[4,2] := 0.0000;
    aP_term[4,2] := 0.0000;
    aQ_mpc[4,3] := 0.0000;
    aP_term[4,3] := 0.0000;
    aQ_mpc[4,4] := 2.5000;
    aP_term[4,4] := 5.8750;
    aQ_mpc[4,5] := 0.0000;
    aP_term[4,5] := 0.0000;
    aQ_mpc[4,6] := 0.0000;
    aP_term[4,6] := 0.0000;
    aQ_mpc[4,7] := 0.0000;
    aP_term[4,7] := 0.0000;
    aQ_mpc[4,8] := 0.0000;
    aP_term[4,8] := 0.0000;
    aQ_mpc[5,1] := 0.0000;
    aP_term[5,1] := 0.0000;
    aQ_mpc[5,2] := 0.0000;
    aP_term[5,2] := 0.0000;
    aQ_mpc[5,3] := 0.0000;
    aP_term[5,3] := 0.0000;
    aQ_mpc[5,4] := 0.0000;
    aP_term[5,4] := 0.0000;
    aQ_mpc[5,5] := 8.5000;
    aP_term[5,5] := 19.9750;
    aQ_mpc[5,6] := 1.2000;
    aP_term[5,6] := 2.8200;
    aQ_mpc[5,7] := 0.0000;
    aP_term[5,7] := 0.0000;
    aQ_mpc[5,8] := 0.0000;
    aP_term[5,8] := 0.0000;
    aQ_mpc[6,1] := 0.0000;
    aP_term[6,1] := 0.0000;
    aQ_mpc[6,2] := 0.0000;
    aP_term[6,2] := 0.0000;
    aQ_mpc[6,3] := 0.0000;
    aP_term[6,3] := 0.0000;
    aQ_mpc[6,4] := 0.0000;
    aP_term[6,4] := 0.0000;
    aQ_mpc[6,5] := 1.2000;
    aP_term[6,5] := 2.8200;
    aQ_mpc[6,6] := 6.0000;
    aP_term[6,6] := 14.1000;
    aQ_mpc[6,7] := 0.0000;
    aP_term[6,7] := 0.0000;
    aQ_mpc[6,8] := 0.0000;
    aP_term[6,8] := 0.0000;
    aQ_mpc[7,1] := 0.0000;
    aP_term[7,1] := 0.0000;
    aQ_mpc[7,2] := 0.0000;
    aP_term[7,2] := 0.0000;
    aQ_mpc[7,3] := 0.0000;
    aP_term[7,3] := 0.0000;
    aQ_mpc[7,4] := 0.0000;
    aP_term[7,4] := 0.0000;
    aQ_mpc[7,5] := 0.0000;
    aP_term[7,5] := 0.0000;
    aQ_mpc[7,6] := 0.0000;
    aP_term[7,6] := 0.0000;
    aQ_mpc[7,7] := 1.5000;
    aP_term[7,7] := 3.5250;
    aQ_mpc[7,8] := 0.0000;
    aP_term[7,8] := 0.0000;
    aQ_mpc[8,1] := 2.4000;
    aP_term[8,1] := 5.6400;
    aQ_mpc[8,2] := 2.4000;
    aP_term[8,2] := 5.6400;
    aQ_mpc[8,3] := 0.0000;
    aP_term[8,3] := 0.0000;
    aQ_mpc[8,4] := 0.0000;
    aP_term[8,4] := 0.0000;
    aQ_mpc[8,5] := 0.0000;
    aP_term[8,5] := 0.0000;
    aQ_mpc[8,6] := 0.0000;
    aP_term[8,6] := 0.0000;
    aQ_mpc[8,7] := 0.0000;
    aP_term[8,7] := 0.0000;
    aQ_mpc[8,8] := 45.0000;
    aP_term[8,8] := 105.7500;
    aR_mpc[1,1] := 0.4500;
    aR_mpc[1,2] := 0.0400;
    aR_mpc[1,3] := 0.0000;
    aR_mpc[1,4] := 0.0000;
    aR_mpc[1,5] := 0.0000;
    aR_mpc[1,6] := 0.0000;
    aS_slew[1] := 1.8000;
    arU_min[1] := 0.0000;
    arU_max[1] := 30.0000;
    arDU_max[1] := 1.5000;
    arU_curr[1] := 0.0;
    arU_prev[1] := 0.0;
    arU_ref[1] := 0.0;
    aR_mpc[2,1] := 0.0400;
    aR_mpc[2,2] := 0.4500;
    aR_mpc[2,3] := 0.0000;
    aR_mpc[2,4] := 0.0000;
    aR_mpc[2,5] := 0.0000;
    aR_mpc[2,6] := 0.0000;
    aS_slew[2] := 1.8000;
    arU_min[2] := 0.0000;
    arU_max[2] := 25.0000;
    arDU_max[2] := 1.2000;
    arU_curr[2] := 0.0;
    arU_prev[2] := 0.0;
    arU_ref[2] := 0.0;
    aR_mpc[3,1] := 0.0000;
    aR_mpc[3,2] := 0.0000;
    aR_mpc[3,3] := 0.2500;
    aR_mpc[3,4] := 0.0000;
    aR_mpc[3,5] := 0.0000;
    aR_mpc[3,6] := 0.0000;
    aS_slew[3] := 0.8500;
    arU_min[3] := 10.0000;
    arU_max[3] := 100.0000;
    arDU_max[3] := 5.0000;
    arU_curr[3] := 0.0;
    arU_prev[3] := 0.0;
    arU_ref[3] := 0.0;
    aR_mpc[4,1] := 0.0000;
    aR_mpc[4,2] := 0.0000;
    aR_mpc[4,3] := 0.0000;
    aR_mpc[4,4] := 0.3000;
    aR_mpc[4,5] := 0.0400;
    aR_mpc[4,6] := 0.0000;
    aS_slew[4] := 1.1000;
    arU_min[4] := 20.0000;
    arU_max[4] := 100.0000;
    arDU_max[4] := 4.0000;
    arU_curr[4] := 0.0;
    arU_prev[4] := 0.0;
    arU_ref[4] := 0.0;
    aR_mpc[5,1] := 0.0000;
    aR_mpc[5,2] := 0.0000;
    aR_mpc[5,3] := 0.0000;
    aR_mpc[5,4] := 0.0400;
    aR_mpc[5,5] := 0.3500;
    aR_mpc[5,6] := 0.0000;
    aS_slew[5] := 0.9500;
    arU_min[5] := 10.0000;
    arU_max[5] := 95.0000;
    arDU_max[5] := 4.5000;
    arU_curr[5] := 0.0;
    arU_prev[5] := 0.0;
    arU_ref[5] := 0.0;
    aR_mpc[6,1] := 0.0000;
    aR_mpc[6,2] := 0.0000;
    aR_mpc[6,3] := 0.0000;
    aR_mpc[6,4] := 0.0000;
    aR_mpc[6,5] := 0.0000;
    aR_mpc[6,6] := 1.2000;
    aS_slew[6] := 3.5000;
    arU_min[6] := 0.0000;
    arU_max[6] := 52.0000;
    arDU_max[6] := 2.0000;
    arU_curr[6] := 0.0;
    arU_prev[6] := 0.0;
    arU_ref[6] := 0.0;

    (* --- Initialize State Estimates & MPC Prediction Buffers --- *)
    arX_hat[1] := 0.000;
    arX_next[1] := 0.000;
    arX_ref[1] := 25.000;
    aX_pred[1,1] := 0.000;
    aE_pred[1,1] := 0.0;
    aLambda_adj[1,1] := 0.0;
    aX_pred[2,1] := 0.000;
    aE_pred[2,1] := 0.0;
    aLambda_adj[2,1] := 0.0;
    aX_pred[3,1] := 0.000;
    aE_pred[3,1] := 0.0;
    aLambda_adj[3,1] := 0.0;
    aX_pred[4,1] := 0.000;
    aE_pred[4,1] := 0.0;
    aLambda_adj[4,1] := 0.0;
    aX_pred[5,1] := 0.000;
    aE_pred[5,1] := 0.0;
    aLambda_adj[5,1] := 0.0;
    aX_pred[6,1] := 0.000;
    aE_pred[6,1] := 0.0;
    aLambda_adj[6,1] := 0.0;
    aX_pred[7,1] := 0.000;
    aE_pred[7,1] := 0.0;
    aLambda_adj[7,1] := 0.0;
    aX_pred[8,1] := 0.000;
    aE_pred[8,1] := 0.0;
    aLambda_adj[8,1] := 0.0;
    arX_hat[2] := 0.000;
    arX_next[2] := 0.000;
    arX_ref[2] := 22.000;
    aX_pred[1,2] := 0.000;
    aE_pred[1,2] := 0.0;
    aLambda_adj[1,2] := 0.0;
    aX_pred[2,2] := 0.000;
    aE_pred[2,2] := 0.0;
    aLambda_adj[2,2] := 0.0;
    aX_pred[3,2] := 0.000;
    aE_pred[3,2] := 0.0;
    aLambda_adj[3,2] := 0.0;
    aX_pred[4,2] := 0.000;
    aE_pred[4,2] := 0.0;
    aLambda_adj[4,2] := 0.0;
    aX_pred[5,2] := 0.000;
    aE_pred[5,2] := 0.0;
    aLambda_adj[5,2] := 0.0;
    aX_pred[6,2] := 0.000;
    aE_pred[6,2] := 0.0;
    aLambda_adj[6,2] := 0.0;
    aX_pred[7,2] := 0.000;
    aE_pred[7,2] := 0.0;
    aLambda_adj[7,2] := 0.0;
    aX_pred[8,2] := 0.000;
    aE_pred[8,2] := 0.0;
    aLambda_adj[8,2] := 0.0;
    arX_hat[3] := 35.000;
    arX_next[3] := 35.000;
    arX_ref[3] := 58.000;
    aX_pred[1,3] := 35.000;
    aE_pred[1,3] := 0.0;
    aLambda_adj[1,3] := 0.0;
    aX_pred[2,3] := 35.000;
    aE_pred[2,3] := 0.0;
    aLambda_adj[2,3] := 0.0;
    aX_pred[3,3] := 35.000;
    aE_pred[3,3] := 0.0;
    aLambda_adj[3,3] := 0.0;
    aX_pred[4,3] := 35.000;
    aE_pred[4,3] := 0.0;
    aLambda_adj[4,3] := 0.0;
    aX_pred[5,3] := 35.000;
    aE_pred[5,3] := 0.0;
    aLambda_adj[5,3] := 0.0;
    aX_pred[6,3] := 35.000;
    aE_pred[6,3] := 0.0;
    aLambda_adj[6,3] := 0.0;
    aX_pred[7,3] := 35.000;
    aE_pred[7,3] := 0.0;
    aLambda_adj[7,3] := 0.0;
    aX_pred[8,3] := 35.000;
    aE_pred[8,3] := 0.0;
    aLambda_adj[8,3] := 0.0;
    arX_hat[4] := 36.000;
    arX_next[4] := 36.000;
    arX_ref[4] := 60.000;
    aX_pred[1,4] := 36.000;
    aE_pred[1,4] := 0.0;
    aLambda_adj[1,4] := 0.0;
    aX_pred[2,4] := 36.000;
    aE_pred[2,4] := 0.0;
    aLambda_adj[2,4] := 0.0;
    aX_pred[3,4] := 36.000;
    aE_pred[3,4] := 0.0;
    aLambda_adj[3,4] := 0.0;
    aX_pred[4,4] := 36.000;
    aE_pred[4,4] := 0.0;
    aLambda_adj[4,4] := 0.0;
    aX_pred[5,4] := 36.000;
    aE_pred[5,4] := 0.0;
    aLambda_adj[5,4] := 0.0;
    aX_pred[6,4] := 36.000;
    aE_pred[6,4] := 0.0;
    aLambda_adj[6,4] := 0.0;
    aX_pred[7,4] := 36.000;
    aE_pred[7,4] := 0.0;
    aLambda_adj[7,4] := 0.0;
    aX_pred[8,4] := 36.000;
    aE_pred[8,4] := 0.0;
    aLambda_adj[8,4] := 0.0;
    arX_hat[5] := 55.000;
    arX_next[5] := 55.000;
    arX_ref[5] := 58.000;
    aX_pred[1,5] := 55.000;
    aE_pred[1,5] := 0.0;
    aLambda_adj[1,5] := 0.0;
    aX_pred[2,5] := 55.000;
    aE_pred[2,5] := 0.0;
    aLambda_adj[2,5] := 0.0;
    aX_pred[3,5] := 55.000;
    aE_pred[3,5] := 0.0;
    aLambda_adj[3,5] := 0.0;
    aX_pred[4,5] := 55.000;
    aE_pred[4,5] := 0.0;
    aLambda_adj[4,5] := 0.0;
    aX_pred[5,5] := 55.000;
    aE_pred[5,5] := 0.0;
    aLambda_adj[5,5] := 0.0;
    aX_pred[6,5] := 55.000;
    aE_pred[6,5] := 0.0;
    aLambda_adj[6,5] := 0.0;
    aX_pred[7,5] := 55.000;
    aE_pred[7,5] := 0.0;
    aLambda_adj[7,5] := 0.0;
    aX_pred[8,5] := 55.000;
    aE_pred[8,5] := 0.0;
    aLambda_adj[8,5] := 0.0;
    arX_hat[6] := 50.000;
    arX_next[6] := 50.000;
    arX_ref[6] := 52.000;
    aX_pred[1,6] := 50.000;
    aE_pred[1,6] := 0.0;
    aLambda_adj[1,6] := 0.0;
    aX_pred[2,6] := 50.000;
    aE_pred[2,6] := 0.0;
    aLambda_adj[2,6] := 0.0;
    aX_pred[3,6] := 50.000;
    aE_pred[3,6] := 0.0;
    aLambda_adj[3,6] := 0.0;
    aX_pred[4,6] := 50.000;
    aE_pred[4,6] := 0.0;
    aLambda_adj[4,6] := 0.0;
    aX_pred[5,6] := 50.000;
    aE_pred[5,6] := 0.0;
    aLambda_adj[5,6] := 0.0;
    aX_pred[6,6] := 50.000;
    aE_pred[6,6] := 0.0;
    aLambda_adj[6,6] := 0.0;
    aX_pred[7,6] := 50.000;
    aE_pred[7,6] := 0.0;
    aLambda_adj[7,6] := 0.0;
    aX_pred[8,6] := 50.000;
    aE_pred[8,6] := 0.0;
    aLambda_adj[8,6] := 0.0;
    arX_hat[7] := 0.500;
    arX_next[7] := 0.500;
    arX_ref[7] := 15.000;
    aX_pred[1,7] := 0.500;
    aE_pred[1,7] := 0.0;
    aLambda_adj[1,7] := 0.0;
    aX_pred[2,7] := 0.500;
    aE_pred[2,7] := 0.0;
    aLambda_adj[2,7] := 0.0;
    aX_pred[3,7] := 0.500;
    aE_pred[3,7] := 0.0;
    aLambda_adj[3,7] := 0.0;
    aX_pred[4,7] := 0.500;
    aE_pred[4,7] := 0.0;
    aLambda_adj[4,7] := 0.0;
    aX_pred[5,7] := 0.500;
    aE_pred[5,7] := 0.0;
    aLambda_adj[5,7] := 0.0;
    aX_pred[6,7] := 0.500;
    aE_pred[6,7] := 0.0;
    aLambda_adj[6,7] := 0.0;
    aX_pred[7,7] := 0.500;
    aE_pred[7,7] := 0.0;
    aLambda_adj[7,7] := 0.0;
    aX_pred[8,7] := 0.500;
    aE_pred[8,7] := 0.0;
    aLambda_adj[8,7] := 0.0;
    arX_hat[8] := 0.000;
    arX_next[8] := 0.000;
    arX_ref[8] := 6.500;
    aX_pred[1,8] := 0.000;
    aE_pred[1,8] := 0.0;
    aLambda_adj[1,8] := 0.0;
    aX_pred[2,8] := 0.000;
    aE_pred[2,8] := 0.0;
    aLambda_adj[2,8] := 0.0;
    aX_pred[3,8] := 0.000;
    aE_pred[3,8] := 0.0;
    aLambda_adj[3,8] := 0.0;
    aX_pred[4,8] := 0.000;
    aE_pred[4,8] := 0.0;
    aLambda_adj[4,8] := 0.0;
    aX_pred[5,8] := 0.000;
    aE_pred[5,8] := 0.0;
    aLambda_adj[5,8] := 0.0;
    aX_pred[6,8] := 0.000;
    aE_pred[6,8] := 0.0;
    aLambda_adj[6,8] := 0.0;
    aX_pred[7,8] := 0.000;
    aE_pred[7,8] := 0.0;
    aLambda_adj[7,8] := 0.0;
    aX_pred[8,8] := 0.000;
    aE_pred[8,8] := 0.0;
    aLambda_adj[8,8] := 0.0;
    aU_seq[1,1] := 0.0;
    aGrad_u[1,1] := 0.0;
    aU_seq[1,2] := 0.0;
    aGrad_u[1,2] := 0.0;
    aU_seq[1,3] := 0.0;
    aGrad_u[1,3] := 0.0;
    aU_seq[1,4] := 0.0;
    aGrad_u[1,4] := 0.0;
    aU_seq[1,5] := 0.0;
    aGrad_u[1,5] := 0.0;
    aU_seq[1,6] := 0.0;
    aGrad_u[1,6] := 0.0;
    aU_seq[2,1] := 0.0;
    aGrad_u[2,1] := 0.0;
    aU_seq[2,2] := 0.0;
    aGrad_u[2,2] := 0.0;
    aU_seq[2,3] := 0.0;
    aGrad_u[2,3] := 0.0;
    aU_seq[2,4] := 0.0;
    aGrad_u[2,4] := 0.0;
    aU_seq[2,5] := 0.0;
    aGrad_u[2,5] := 0.0;
    aU_seq[2,6] := 0.0;
    aGrad_u[2,6] := 0.0;
    aU_seq[3,1] := 0.0;
    aGrad_u[3,1] := 0.0;
    aU_seq[3,2] := 0.0;
    aGrad_u[3,2] := 0.0;
    aU_seq[3,3] := 0.0;
    aGrad_u[3,3] := 0.0;
    aU_seq[3,4] := 0.0;
    aGrad_u[3,4] := 0.0;
    aU_seq[3,5] := 0.0;
    aGrad_u[3,5] := 0.0;
    aU_seq[3,6] := 0.0;
    aGrad_u[3,6] := 0.0;
    aU_seq[4,1] := 0.0;
    aGrad_u[4,1] := 0.0;
    aU_seq[4,2] := 0.0;
    aGrad_u[4,2] := 0.0;
    aU_seq[4,3] := 0.0;
    aGrad_u[4,3] := 0.0;
    aU_seq[4,4] := 0.0;
    aGrad_u[4,4] := 0.0;
    aU_seq[4,5] := 0.0;
    aGrad_u[4,5] := 0.0;
    aU_seq[4,6] := 0.0;
    aGrad_u[4,6] := 0.0;
    aU_seq[5,1] := 0.0;
    aGrad_u[5,1] := 0.0;
    aU_seq[5,2] := 0.0;
    aGrad_u[5,2] := 0.0;
    aU_seq[5,3] := 0.0;
    aGrad_u[5,3] := 0.0;
    aU_seq[5,4] := 0.0;
    aGrad_u[5,4] := 0.0;
    aU_seq[5,5] := 0.0;
    aGrad_u[5,5] := 0.0;
    aU_seq[5,6] := 0.0;
    aGrad_u[5,6] := 0.0;
    aU_seq[6,1] := 0.0;
    aGrad_u[6,1] := 0.0;
    aU_seq[6,2] := 0.0;
    aGrad_u[6,2] := 0.0;
    aU_seq[6,3] := 0.0;
    aGrad_u[6,3] := 0.0;
    aU_seq[6,4] := 0.0;
    aGrad_u[6,4] := 0.0;
    aU_seq[6,5] := 0.0;
    aGrad_u[6,5] := 0.0;
    aU_seq[6,6] := 0.0;
    aGrad_u[6,6] := 0.0;
    aU_seq[7,1] := 0.0;
    aGrad_u[7,1] := 0.0;
    aU_seq[7,2] := 0.0;
    aGrad_u[7,2] := 0.0;
    aU_seq[7,3] := 0.0;
    aGrad_u[7,3] := 0.0;
    aU_seq[7,4] := 0.0;
    aGrad_u[7,4] := 0.0;
    aU_seq[7,5] := 0.0;
    aGrad_u[7,5] := 0.0;
    aU_seq[7,6] := 0.0;
    aGrad_u[7,6] := 0.0;
    aU_seq[8,1] := 0.0;
    aGrad_u[8,1] := 0.0;
    aU_seq[8,2] := 0.0;
    aGrad_u[8,2] := 0.0;
    aU_seq[8,3] := 0.0;
    aGrad_u[8,3] := 0.0;
    aU_seq[8,4] := 0.0;
    aGrad_u[8,4] := 0.0;
    aU_seq[8,5] := 0.0;
    aGrad_u[8,5] := 0.0;
    aU_seq[8,6] := 0.0;
    aGrad_u[8,6] := 0.0;

    (* --- Initialize 24-Point ANSI/ISA-18.2 Alarm Threshold Matrix --- *)
    (* Alarm 1: Emitter 1 HV [keV] *)
    arAlm_HH_SP[1] := 240.00000;
    arAlm_H_SP[1] := 220.00000;
    arAlm_L_SP[1] := 180.00000;
    arAlm_LL_SP[1] := 165.00000;
    arAlm_Deadband[1] := 2.00000;
    arAlm_OnDelay_s[1] := 0.200;
    arAlm_Timer_HH_s[1] := 0.0;
    arAlm_Timer_H_s[1] := 0.0;
    arAlm_Timer_L_s[1] := 0.0;
    arAlm_Timer_LL_s[1] := 0.0;
    abAlm_Raw_HH[1] := FALSE;
    abAlm_Raw_H[1] := FALSE;
    abAlm_Raw_L[1] := FALSE;
    abAlm_Raw_LL[1] := FALSE;
    aiAlm_ISA_State[1] := 0;
    aiAlm_ChatterCount[1] := 0;
    abAlm_Escalated[1] := FALSE;
    (* Alarm 2: Emitter 1 Beam Current [mA] *)
    arAlm_HH_SP[2] := 34.00000;
    arAlm_H_SP[2] := 31.00000;
    arAlm_L_SP[2] := 8.00000;
    arAlm_LL_SP[2] := 5.00000;
    arAlm_Deadband[2] := 0.50000;
    arAlm_OnDelay_s[2] := 0.200;
    arAlm_Timer_HH_s[2] := 0.0;
    arAlm_Timer_H_s[2] := 0.0;
    arAlm_Timer_L_s[2] := 0.0;
    arAlm_Timer_LL_s[2] := 0.0;
    abAlm_Raw_HH[2] := FALSE;
    abAlm_Raw_H[2] := FALSE;
    abAlm_Raw_L[2] := FALSE;
    abAlm_Raw_LL[2] := FALSE;
    aiAlm_ISA_State[2] := 0;
    aiAlm_ChatterCount[2] := 0;
    abAlm_Escalated[2] := FALSE;
    (* Alarm 3: Emitter 2 HV [keV] *)
    arAlm_HH_SP[3] := 240.00000;
    arAlm_H_SP[3] := 220.00000;
    arAlm_L_SP[3] := 180.00000;
    arAlm_LL_SP[3] := 165.00000;
    arAlm_Deadband[3] := 2.00000;
    arAlm_OnDelay_s[3] := 0.200;
    arAlm_Timer_HH_s[3] := 0.0;
    arAlm_Timer_H_s[3] := 0.0;
    arAlm_Timer_L_s[3] := 0.0;
    arAlm_Timer_LL_s[3] := 0.0;
    abAlm_Raw_HH[3] := FALSE;
    abAlm_Raw_H[3] := FALSE;
    abAlm_Raw_L[3] := FALSE;
    abAlm_Raw_LL[3] := FALSE;
    aiAlm_ISA_State[3] := 0;
    aiAlm_ChatterCount[3] := 0;
    abAlm_Escalated[3] := FALSE;
    (* Alarm 4: Emitter 2 Beam Current [mA] *)
    arAlm_HH_SP[4] := 28.00000;
    arAlm_H_SP[4] := 25.50000;
    arAlm_L_SP[4] := 6.00000;
    arAlm_LL_SP[4] := 4.00000;
    arAlm_Deadband[4] := 0.40000;
    arAlm_OnDelay_s[4] := 0.200;
    arAlm_Timer_HH_s[4] := 0.0;
    arAlm_Timer_H_s[4] := 0.0;
    arAlm_Timer_L_s[4] := 0.0;
    arAlm_Timer_LL_s[4] := 0.0;
    abAlm_Raw_HH[4] := FALSE;
    abAlm_Raw_H[4] := FALSE;
    abAlm_Raw_L[4] := FALSE;
    abAlm_Raw_LL[4] := FALSE;
    aiAlm_ISA_State[4] := 0;
    aiAlm_ChatterCount[4] := 0;
    abAlm_Escalated[4] := FALSE;
    (* Alarm 5: Emitter 1 Titanium Foil Temp [deg C] *)
    arAlm_HH_SP[5] := 115.00000;
    arAlm_H_SP[5] := 95.00000;
    arAlm_L_SP[5] := 15.00000;
    arAlm_LL_SP[5] := 10.00000;
    arAlm_Deadband[5] := 2.00000;
    arAlm_OnDelay_s[5] := 0.500;
    arAlm_Timer_HH_s[5] := 0.0;
    arAlm_Timer_H_s[5] := 0.0;
    arAlm_Timer_L_s[5] := 0.0;
    arAlm_Timer_LL_s[5] := 0.0;
    abAlm_Raw_HH[5] := FALSE;
    abAlm_Raw_H[5] := FALSE;
    abAlm_Raw_L[5] := FALSE;
    abAlm_Raw_LL[5] := FALSE;
    aiAlm_ISA_State[5] := 0;
    aiAlm_ChatterCount[5] := 0;
    abAlm_Escalated[5] := FALSE;
    (* Alarm 6: Emitter 2 Titanium Foil Temp [deg C] *)
    arAlm_HH_SP[6] := 115.00000;
    arAlm_H_SP[6] := 95.00000;
    arAlm_L_SP[6] := 15.00000;
    arAlm_LL_SP[6] := 10.00000;
    arAlm_Deadband[6] := 2.00000;
    arAlm_OnDelay_s[6] := 0.500;
    arAlm_Timer_HH_s[6] := 0.0;
    arAlm_Timer_H_s[6] := 0.0;
    arAlm_Timer_L_s[6] := 0.0;
    arAlm_Timer_LL_s[6] := 0.0;
    abAlm_Raw_HH[6] := FALSE;
    abAlm_Raw_H[6] := FALSE;
    abAlm_Raw_L[6] := FALSE;
    abAlm_Raw_LL[6] := FALSE;
    aiAlm_ISA_State[6] := 0;
    aiAlm_ChatterCount[6] := 0;
    abAlm_Escalated[6] := FALSE;
    (* Alarm 7: Emitter 1 Vacuum Chamber [Pa] *)
    arAlm_HH_SP[7] := 0.10000;
    arAlm_H_SP[7] := 0.05000;
    arAlm_L_SP[7] := 0.00010;
    arAlm_LL_SP[7] := 0.00001;
    arAlm_Deadband[7] := 0.00500;
    arAlm_OnDelay_s[7] := 0.300;
    arAlm_Timer_HH_s[7] := 0.0;
    arAlm_Timer_H_s[7] := 0.0;
    arAlm_Timer_L_s[7] := 0.0;
    arAlm_Timer_LL_s[7] := 0.0;
    abAlm_Raw_HH[7] := FALSE;
    abAlm_Raw_H[7] := FALSE;
    abAlm_Raw_L[7] := FALSE;
    abAlm_Raw_LL[7] := FALSE;
    aiAlm_ISA_State[7] := 0;
    aiAlm_ChatterCount[7] := 0;
    abAlm_Escalated[7] := FALSE;
    (* Alarm 8: Emitter 2 Vacuum Chamber [Pa] *)
    arAlm_HH_SP[8] := 0.10000;
    arAlm_H_SP[8] := 0.05000;
    arAlm_L_SP[8] := 0.00010;
    arAlm_LL_SP[8] := 0.00001;
    arAlm_Deadband[8] := 0.00500;
    arAlm_OnDelay_s[8] := 0.300;
    arAlm_Timer_HH_s[8] := 0.0;
    arAlm_Timer_H_s[8] := 0.0;
    arAlm_Timer_L_s[8] := 0.0;
    arAlm_Timer_LL_s[8] := 0.0;
    abAlm_Raw_HH[8] := FALSE;
    abAlm_Raw_H[8] := FALSE;
    abAlm_Raw_L[8] := FALSE;
    abAlm_Raw_LL[8] := FALSE;
    aiAlm_ISA_State[8] := 0;
    aiAlm_ChatterCount[8] := 0;
    abAlm_Escalated[8] := FALSE;
    (* Alarm 9: Emitter 1 SF6 Dielectric [bar] *)
    arAlm_HH_SP[9] := 6.50000;
    arAlm_H_SP[9] := 6.00000;
    arAlm_L_SP[9] := 3.50000;
    arAlm_LL_SP[9] := 3.00000;
    arAlm_Deadband[9] := 0.10000;
    arAlm_OnDelay_s[9] := 0.500;
    arAlm_Timer_HH_s[9] := 0.0;
    arAlm_Timer_H_s[9] := 0.0;
    arAlm_Timer_L_s[9] := 0.0;
    arAlm_Timer_LL_s[9] := 0.0;
    abAlm_Raw_HH[9] := FALSE;
    abAlm_Raw_H[9] := FALSE;
    abAlm_Raw_L[9] := FALSE;
    abAlm_Raw_LL[9] := FALSE;
    aiAlm_ISA_State[9] := 0;
    aiAlm_ChatterCount[9] := 0;
    abAlm_Escalated[9] := FALSE;
    (* Alarm 10: Emitter 2 SF6 Dielectric [bar] *)
    arAlm_HH_SP[10] := 6.50000;
    arAlm_H_SP[10] := 6.00000;
    arAlm_L_SP[10] := 3.50000;
    arAlm_LL_SP[10] := 3.00000;
    arAlm_Deadband[10] := 0.10000;
    arAlm_OnDelay_s[10] := 0.500;
    arAlm_Timer_HH_s[10] := 0.0;
    arAlm_Timer_H_s[10] := 0.0;
    arAlm_Timer_L_s[10] := 0.0;
    arAlm_Timer_LL_s[10] := 0.0;
    abAlm_Raw_HH[10] := FALSE;
    abAlm_Raw_H[10] := FALSE;
    abAlm_Raw_L[10] := FALSE;
    abAlm_Raw_LL[10] := FALSE;
    aiAlm_ISA_State[10] := 0;
    aiAlm_ChatterCount[10] := 0;
    abAlm_Escalated[10] := FALSE;
    (* Alarm 11: Voted Faraday Surface Dose [kGy] *)
    arAlm_HH_SP[11] := 35.00000;
    arAlm_H_SP[11] := 31.00000;
    arAlm_L_SP[11] := 22.00000;
    arAlm_LL_SP[11] := 19.00000;
    arAlm_Deadband[11] := 0.50000;
    arAlm_OnDelay_s[11] := 0.200;
    arAlm_Timer_HH_s[11] := 0.0;
    arAlm_Timer_H_s[11] := 0.0;
    arAlm_Timer_L_s[11] := 0.0;
    arAlm_Timer_LL_s[11] := 0.0;
    abAlm_Raw_HH[11] := FALSE;
    abAlm_Raw_H[11] := FALSE;
    abAlm_Raw_L[11] := FALSE;
    abAlm_Raw_LL[11] := FALSE;
    aiAlm_ISA_State[11] := 0;
    aiAlm_ChatterCount[11] := 0;
    abAlm_Escalated[11] := FALSE;
    (* Alarm 12: PET Bottle Wall Thickness [um] *)
    arAlm_HH_SP[12] := 420.00000;
    arAlm_H_SP[12] := 380.00000;
    arAlm_L_SP[12] := 260.00000;
    arAlm_LL_SP[12] := 230.00000;
    arAlm_Deadband[12] := 5.00000;
    arAlm_OnDelay_s[12] := 0.300;
    arAlm_Timer_HH_s[12] := 0.0;
    arAlm_Timer_H_s[12] := 0.0;
    arAlm_Timer_L_s[12] := 0.0;
    arAlm_Timer_LL_s[12] := 0.0;
    abAlm_Raw_HH[12] := FALSE;
    abAlm_Raw_H[12] := FALSE;
    abAlm_Raw_L[12] := FALSE;
    abAlm_Raw_LL[12] := FALSE;
    aiAlm_ISA_State[12] := 0;
    aiAlm_ChatterCount[12] := 0;
    abAlm_Escalated[12] := FALSE;
    (* Alarm 13: Radiolytic Ozone Off-Gas [ppm] *)
    arAlm_HH_SP[13] := 85.00000;
    arAlm_H_SP[13] := 60.00000;
    arAlm_L_SP[13] := 5.00000;
    arAlm_LL_SP[13] := 0.50000;
    arAlm_Deadband[13] := 2.00000;
    arAlm_OnDelay_s[13] := 0.500;
    arAlm_Timer_HH_s[13] := 0.0;
    arAlm_Timer_H_s[13] := 0.0;
    arAlm_Timer_L_s[13] := 0.0;
    arAlm_Timer_LL_s[13] := 0.0;
    abAlm_Raw_HH[13] := FALSE;
    abAlm_Raw_H[13] := FALSE;
    abAlm_Raw_L[13] := FALSE;
    abAlm_Raw_LL[13] := FALSE;
    aiAlm_ISA_State[13] := 0;
    aiAlm_ChatterCount[13] := 0;
    abAlm_Escalated[13] := FALSE;
    (* Alarm 14: Isolator Zone 1 E-Beam dP [Pa] *)
    arAlm_HH_SP[14] := 110.00000;
    arAlm_H_SP[14] := 85.00000;
    arAlm_L_SP[14] := 42.00000;
    arAlm_LL_SP[14] := 38.00000;
    arAlm_Deadband[14] := 1.50000;
    arAlm_OnDelay_s[14] := 0.300;
    arAlm_Timer_HH_s[14] := 0.0;
    arAlm_Timer_H_s[14] := 0.0;
    arAlm_Timer_L_s[14] := 0.0;
    arAlm_Timer_LL_s[14] := 0.0;
    abAlm_Raw_HH[14] := FALSE;
    abAlm_Raw_H[14] := FALSE;
    abAlm_Raw_L[14] := FALSE;
    abAlm_Raw_LL[14] := FALSE;
    aiAlm_ISA_State[14] := 0;
    aiAlm_ChatterCount[14] := 0;
    abAlm_Escalated[14] := FALSE;
    (* Alarm 15: Isolator Zone 2 Rinse dP [Pa] *)
    arAlm_HH_SP[15] := 95.00000;
    arAlm_H_SP[15] := 75.00000;
    arAlm_L_SP[15] := 38.00000;
    arAlm_LL_SP[15] := 34.00000;
    arAlm_Deadband[15] := 1.50000;
    arAlm_OnDelay_s[15] := 0.300;
    arAlm_Timer_HH_s[15] := 0.0;
    arAlm_Timer_H_s[15] := 0.0;
    arAlm_Timer_L_s[15] := 0.0;
    arAlm_Timer_LL_s[15] := 0.0;
    abAlm_Raw_HH[15] := FALSE;
    abAlm_Raw_H[15] := FALSE;
    abAlm_Raw_L[15] := FALSE;
    abAlm_Raw_LL[15] := FALSE;
    aiAlm_ISA_State[15] := 0;
    aiAlm_ChatterCount[15] := 0;
    abAlm_Escalated[15] := FALSE;
    (* Alarm 16: Isolator Zone 3 Transfer dP [Pa] *)
    arAlm_HH_SP[16] := 85.00000;
    arAlm_H_SP[16] := 70.00000;
    arAlm_L_SP[16] := 35.00000;
    arAlm_LL_SP[16] := 30.00000;
    arAlm_Deadband[16] := 1.50000;
    arAlm_OnDelay_s[16] := 0.300;
    arAlm_Timer_HH_s[16] := 0.0;
    arAlm_Timer_H_s[16] := 0.0;
    arAlm_Timer_L_s[16] := 0.0;
    arAlm_Timer_LL_s[16] := 0.0;
    abAlm_Raw_HH[16] := FALSE;
    abAlm_Raw_H[16] := FALSE;
    abAlm_Raw_L[16] := FALSE;
    abAlm_Raw_LL[16] := FALSE;
    aiAlm_ISA_State[16] := 0;
    aiAlm_ChatterCount[16] := 0;
    abAlm_Escalated[16] := FALSE;
    (* Alarm 17: Isolator Zone 4 Filler Intf dP [Pa] *)
    arAlm_HH_SP[17] := 75.00000;
    arAlm_H_SP[17] := 65.00000;
    arAlm_L_SP[17] := 32.00000;
    arAlm_LL_SP[17] := 28.00000;
    arAlm_Deadband[17] := 1.50000;
    arAlm_OnDelay_s[17] := 0.300;
    arAlm_Timer_HH_s[17] := 0.0;
    arAlm_Timer_H_s[17] := 0.0;
    arAlm_Timer_L_s[17] := 0.0;
    arAlm_Timer_LL_s[17] := 0.0;
    abAlm_Raw_HH[17] := FALSE;
    abAlm_Raw_H[17] := FALSE;
    abAlm_Raw_L[17] := FALSE;
    abAlm_Raw_LL[17] := FALSE;
    aiAlm_ISA_State[17] := 0;
    aiAlm_ChatterCount[17] := 0;
    abAlm_Escalated[17] := FALSE;
    (* Alarm 18: HEPA H14 Filter dP [Pa] *)
    arAlm_HH_SP[18] := 450.00000;
    arAlm_H_SP[18] := 380.00000;
    arAlm_L_SP[18] := 50.00000;
    arAlm_LL_SP[18] := 25.00000;
    arAlm_Deadband[18] := 10.00000;
    arAlm_OnDelay_s[18] := 1.000;
    arAlm_Timer_HH_s[18] := 0.0;
    arAlm_Timer_H_s[18] := 0.0;
    arAlm_Timer_L_s[18] := 0.0;
    arAlm_Timer_LL_s[18] := 0.0;
    abAlm_Raw_HH[18] := FALSE;
    abAlm_Raw_H[18] := FALSE;
    abAlm_Raw_L[18] := FALSE;
    abAlm_Raw_LL[18] := FALSE;
    aiAlm_ISA_State[18] := 0;
    aiAlm_ChatterCount[18] := 0;
    abAlm_Escalated[18] := FALSE;
    (* Alarm 19: Isolator Sterile Air Temp [deg C] *)
    arAlm_HH_SP[19] := 30.00000;
    arAlm_H_SP[19] := 27.00000;
    arAlm_L_SP[19] := 17.00000;
    arAlm_LL_SP[19] := 15.00000;
    arAlm_Deadband[19] := 0.50000;
    arAlm_OnDelay_s[19] := 1.000;
    arAlm_Timer_HH_s[19] := 0.0;
    arAlm_Timer_H_s[19] := 0.0;
    arAlm_Timer_L_s[19] := 0.0;
    arAlm_Timer_LL_s[19] := 0.0;
    abAlm_Raw_HH[19] := FALSE;
    abAlm_Raw_H[19] := FALSE;
    abAlm_Raw_L[19] := FALSE;
    abAlm_Raw_LL[19] := FALSE;
    aiAlm_ISA_State[19] := 0;
    aiAlm_ChatterCount[19] := 0;
    abAlm_Escalated[19] := FALSE;
    (* Alarm 20: Aseptic Rinse Water Pressure [bar] *)
    arAlm_HH_SP[20] := 4.80000;
    arAlm_H_SP[20] := 4.20000;
    arAlm_L_SP[20] := 2.20000;
    arAlm_LL_SP[20] := 1.80000;
    arAlm_Deadband[20] := 0.10000;
    arAlm_OnDelay_s[20] := 0.400;
    arAlm_Timer_HH_s[20] := 0.0;
    arAlm_Timer_H_s[20] := 0.0;
    arAlm_Timer_L_s[20] := 0.0;
    arAlm_Timer_LL_s[20] := 0.0;
    abAlm_Raw_HH[20] := FALSE;
    abAlm_Raw_H[20] := FALSE;
    abAlm_Raw_L[20] := FALSE;
    abAlm_Raw_LL[20] := FALSE;
    aiAlm_ISA_State[20] := 0;
    aiAlm_ChatterCount[20] := 0;
    abAlm_Escalated[20] := FALSE;
    (* Alarm 21: Rinse Water Conductivity [uS/cm] *)
    arAlm_HH_SP[21] := 5.00000;
    arAlm_H_SP[21] := 2.50000;
    arAlm_L_SP[21] := 0.10000;
    arAlm_LL_SP[21] := 0.02000;
    arAlm_Deadband[21] := 0.10000;
    arAlm_OnDelay_s[21] := 1.000;
    arAlm_Timer_HH_s[21] := 0.0;
    arAlm_Timer_H_s[21] := 0.0;
    arAlm_Timer_L_s[21] := 0.0;
    arAlm_Timer_LL_s[21] := 0.0;
    abAlm_Raw_HH[21] := FALSE;
    abAlm_Raw_H[21] := FALSE;
    abAlm_Raw_L[21] := FALSE;
    abAlm_Raw_LL[21] := FALSE;
    aiAlm_ISA_State[21] := 0;
    aiAlm_ChatterCount[21] := 0;
    abAlm_Escalated[21] := FALSE;
    (* Alarm 22: VHP Isolator H2O2 Conc [ppm] *)
    arAlm_HH_SP[22] := 1200.00000;
    arAlm_H_SP[22] := 950.00000;
    arAlm_L_SP[22] := 50.00000;
    arAlm_LL_SP[22] := 10.00000;
    arAlm_Deadband[22] := 15.00000;
    arAlm_OnDelay_s[22] := 0.500;
    arAlm_Timer_HH_s[22] := 0.0;
    arAlm_Timer_H_s[22] := 0.0;
    arAlm_Timer_L_s[22] := 0.0;
    arAlm_Timer_LL_s[22] := 0.0;
    abAlm_Raw_HH[22] := FALSE;
    abAlm_Raw_H[22] := FALSE;
    abAlm_Raw_L[22] := FALSE;
    abAlm_Raw_LL[22] := FALSE;
    aiAlm_ISA_State[22] := 0;
    aiAlm_ChatterCount[22] := 0;
    abAlm_Escalated[22] := FALSE;
    (* Alarm 23: VHP Exhaust Post-Catalyst [ppm] *)
    arAlm_HH_SP[23] := 5.00000;
    arAlm_H_SP[23] := 1.00000;
    arAlm_L_SP[23] := 0.00000;
    arAlm_LL_SP[23] := 0.00000;
    arAlm_Deadband[23] := 0.10000;
    arAlm_OnDelay_s[23] := 0.200;
    arAlm_Timer_HH_s[23] := 0.0;
    arAlm_Timer_H_s[23] := 0.0;
    arAlm_Timer_L_s[23] := 0.0;
    arAlm_Timer_LL_s[23] := 0.0;
    abAlm_Raw_HH[23] := FALSE;
    abAlm_Raw_H[23] := FALSE;
    abAlm_Raw_L[23] := FALSE;
    abAlm_Raw_LL[23] := FALSE;
    aiAlm_ISA_State[23] := 0;
    aiAlm_ChatterCount[23] := 0;
    abAlm_Escalated[23] := FALSE;
    (* Alarm 24: Perimeter Area Radiation [uSv/h] *)
    arAlm_HH_SP[24] := 1.50000;
    arAlm_H_SP[24] := 0.80000;
    arAlm_L_SP[24] := 0.00000;
    arAlm_LL_SP[24] := 0.00000;
    arAlm_Deadband[24] := 0.05000;
    arAlm_OnDelay_s[24] := 0.100;
    arAlm_Timer_HH_s[24] := 0.0;
    arAlm_Timer_H_s[24] := 0.0;
    arAlm_Timer_L_s[24] := 0.0;
    arAlm_Timer_LL_s[24] := 0.0;
    abAlm_Raw_HH[24] := FALSE;
    abAlm_Raw_H[24] := FALSE;
    abAlm_Raw_L[24] := FALSE;
    abAlm_Raw_LL[24] := FALSE;
    aiAlm_ISA_State[24] := 0;
    aiAlm_ChatterCount[24] := 0;
    abAlm_Escalated[24] := FALSE;

    (* --- Initialize 60-Pocket Rotary Carousel & 50-Batch SPC Buffers --- *)
    FOR iIdx := 1 TO 60 DO
        arPocket_Dose_kGy[iIdx] := 0.0;
        abPocket_Present[iIdx] := FALSE;
        abPocket_RinseOK[iIdx] := FALSE;
        abPocket_SterilePass[iIdx] := FALSE;
    END_FOR;
    FOR iIdx := 1 TO 50 DO
        arSPC_DoseBuf_kGy[iIdx] := 25.0;
        arSPC_LogRedBuf[iIdx] := 6.5;
    END_FOR;
    bInitDone := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION         *)
(* ============================================================================ *)
(* --- TMR TRIAD 1: Emitter 1 HV Potential [keV] --- *)
(* Step 1.1.1: Range & Hardware Sanity Qualification *)
IF (rIn_Emit1_HV_ChA_keV >= arTMR_MinScale[1]) AND (rIn_Emit1_HV_ChA_keV <= arTMR_MaxScale[1]) THEN
    abTMR_ChA_Valid[1] := TRUE;
ELSE
    abTMR_ChA_Valid[1] := FALSE;
END_IF;
IF (rIn_Emit1_HV_ChB_keV >= arTMR_MinScale[1]) AND (rIn_Emit1_HV_ChB_keV <= arTMR_MaxScale[1]) THEN
    abTMR_ChB_Valid[1] := TRUE;
ELSE
    abTMR_ChB_Valid[1] := FALSE;
END_IF;
IF (rIn_Emit1_HV_ChC_keV >= arTMR_MinScale[1]) AND (rIn_Emit1_HV_ChC_keV <= arTMR_MaxScale[1]) THEN
    abTMR_ChC_Valid[1] := TRUE;
ELSE
    abTMR_ChC_Valid[1] := FALSE;
END_IF;

(* Step 1.1.2: Pairwise Absolute Discrepancy Timers (Trip = 0.25 [s]) *)
IF abTMR_ChA_Valid[1] AND abTMR_ChB_Valid[1] THEN
    rTmp_Diff := ABS(rIn_Emit1_HV_ChA_keV - rIn_Emit1_HV_ChB_keV);
    IF rTmp_Diff > arTMR_DiscrepLimit[1] THEN
        arTMR_DiscrepTimer_AB_s[1] := arTMR_DiscrepTimer_AB_s[1] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[1] := MAX(0.0, arTMR_DiscrepTimer_AB_s[1] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[1] := arTMR_DiscrepTimer_AB_s[1] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[1] AND abTMR_ChC_Valid[1] THEN
    rTmp_Diff := ABS(rIn_Emit1_HV_ChB_keV - rIn_Emit1_HV_ChC_keV);
    IF rTmp_Diff > arTMR_DiscrepLimit[1] THEN
        arTMR_DiscrepTimer_BC_s[1] := arTMR_DiscrepTimer_BC_s[1] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[1] := MAX(0.0, arTMR_DiscrepTimer_BC_s[1] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[1] := arTMR_DiscrepTimer_BC_s[1] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[1] AND abTMR_ChC_Valid[1] THEN
    rTmp_Diff := ABS(rIn_Emit1_HV_ChA_keV - rIn_Emit1_HV_ChC_keV);
    IF rTmp_Diff > arTMR_DiscrepLimit[1] THEN
        arTMR_DiscrepTimer_AC_s[1] := arTMR_DiscrepTimer_AC_s[1] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[1] := MAX(0.0, arTMR_DiscrepTimer_AC_s[1] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[1] := arTMR_DiscrepTimer_AC_s[1] + rDt_s;
END_IF;

(* Step 1.1.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[1] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[1] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[1] < 0.25) THEN
    abTMR_ChA_Valid[1] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[1] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[1] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[1] < 0.25) THEN
    abTMR_ChB_Valid[1] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[1] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[1] >= 0.25) AND (arTMR_DiscrepTimer_AB_s[1] < 0.25) THEN
    abTMR_ChC_Valid[1] := FALSE;
END_IF;

(* Step 1.1.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[1] AND abTMR_ChB_Valid[1] AND abTMR_ChC_Valid[1] THEN
    aiTMR_Mode[1] := 3;
    IF ((rIn_Emit1_HV_ChA_keV >= rIn_Emit1_HV_ChB_keV) AND (rIn_Emit1_HV_ChA_keV <= rIn_Emit1_HV_ChC_keV)) OR ((rIn_Emit1_HV_ChA_keV <= rIn_Emit1_HV_ChB_keV) AND (rIn_Emit1_HV_ChA_keV >= rIn_Emit1_HV_ChC_keV)) THEN
        arTMR_Voted[1] := rIn_Emit1_HV_ChA_keV;
    ELSIF ((rIn_Emit1_HV_ChB_keV >= rIn_Emit1_HV_ChA_keV) AND (rIn_Emit1_HV_ChB_keV <= rIn_Emit1_HV_ChC_keV)) OR ((rIn_Emit1_HV_ChB_keV <= rIn_Emit1_HV_ChA_keV) AND (rIn_Emit1_HV_ChB_keV >= rIn_Emit1_HV_ChC_keV)) THEN
        arTMR_Voted[1] := rIn_Emit1_HV_ChB_keV;
    ELSE
        arTMR_Voted[1] := rIn_Emit1_HV_ChC_keV;
    END_IF;
    arTMR_BumplessBias[1] := 0.0;
ELSIF abTMR_ChA_Valid[1] AND abTMR_ChB_Valid[1] THEN
    IF aiTMR_Mode[1] = 3 THEN
        arTMR_BumplessBias[1] := arTMR_PrevVoted[1] - (0.5 * (rIn_Emit1_HV_ChA_keV + rIn_Emit1_HV_ChB_keV));
    END_IF;
    aiTMR_Mode[1] := 2;
    arTMR_BumplessBias[1] := arTMR_BumplessBias[1] * 0.985;
    arTMR_Voted[1] := (0.5 * (rIn_Emit1_HV_ChA_keV + rIn_Emit1_HV_ChB_keV)) + arTMR_BumplessBias[1];
ELSIF abTMR_ChB_Valid[1] AND abTMR_ChC_Valid[1] THEN
    IF aiTMR_Mode[1] = 3 THEN
        arTMR_BumplessBias[1] := arTMR_PrevVoted[1] - (0.5 * (rIn_Emit1_HV_ChB_keV + rIn_Emit1_HV_ChC_keV));
    END_IF;
    aiTMR_Mode[1] := 2;
    arTMR_BumplessBias[1] := arTMR_BumplessBias[1] * 0.985;
    arTMR_Voted[1] := (0.5 * (rIn_Emit1_HV_ChB_keV + rIn_Emit1_HV_ChC_keV)) + arTMR_BumplessBias[1];
ELSIF abTMR_ChA_Valid[1] AND abTMR_ChC_Valid[1] THEN
    IF aiTMR_Mode[1] = 3 THEN
        arTMR_BumplessBias[1] := arTMR_PrevVoted[1] - (0.5 * (rIn_Emit1_HV_ChA_keV + rIn_Emit1_HV_ChC_keV));
    END_IF;
    aiTMR_Mode[1] := 2;
    arTMR_BumplessBias[1] := arTMR_BumplessBias[1] * 0.985;
    arTMR_Voted[1] := (0.5 * (rIn_Emit1_HV_ChA_keV + rIn_Emit1_HV_ChC_keV)) + arTMR_BumplessBias[1];
ELSIF abTMR_ChA_Valid[1] THEN
    IF aiTMR_Mode[1] >= 2 THEN
        arTMR_BumplessBias[1] := arTMR_PrevVoted[1] - rIn_Emit1_HV_ChA_keV;
    END_IF;
    aiTMR_Mode[1] := 1;
    arTMR_BumplessBias[1] := arTMR_BumplessBias[1] * 0.990;
    arTMR_Voted[1] := rIn_Emit1_HV_ChA_keV + arTMR_BumplessBias[1];
ELSIF abTMR_ChB_Valid[1] THEN
    IF aiTMR_Mode[1] >= 2 THEN
        arTMR_BumplessBias[1] := arTMR_PrevVoted[1] - rIn_Emit1_HV_ChB_keV;
    END_IF;
    aiTMR_Mode[1] := 1;
    arTMR_BumplessBias[1] := arTMR_BumplessBias[1] * 0.990;
    arTMR_Voted[1] := rIn_Emit1_HV_ChB_keV + arTMR_BumplessBias[1];
ELSIF abTMR_ChC_Valid[1] THEN
    IF aiTMR_Mode[1] >= 2 THEN
        arTMR_BumplessBias[1] := arTMR_PrevVoted[1] - rIn_Emit1_HV_ChC_keV;
    END_IF;
    aiTMR_Mode[1] := 1;
    arTMR_BumplessBias[1] := arTMR_BumplessBias[1] * 0.990;
    arTMR_Voted[1] := rIn_Emit1_HV_ChC_keV + arTMR_BumplessBias[1];
ELSE
    aiTMR_Mode[1] := 0;
    arTMR_Voted[1] := arTMR_PrevVoted[1];
END_IF;
arTMR_PrevVoted[1] := arTMR_Voted[1];

(* --- TMR TRIAD 2: Emitter 1 Beam Current [mA] --- *)
(* Step 1.2.1: Range & Hardware Sanity Qualification *)
IF (rIn_Emit1_BeamCurr_ChA_mA >= arTMR_MinScale[2]) AND (rIn_Emit1_BeamCurr_ChA_mA <= arTMR_MaxScale[2]) THEN
    abTMR_ChA_Valid[2] := TRUE;
ELSE
    abTMR_ChA_Valid[2] := FALSE;
END_IF;
IF (rIn_Emit1_BeamCurr_ChB_mA >= arTMR_MinScale[2]) AND (rIn_Emit1_BeamCurr_ChB_mA <= arTMR_MaxScale[2]) THEN
    abTMR_ChB_Valid[2] := TRUE;
ELSE
    abTMR_ChB_Valid[2] := FALSE;
END_IF;
IF (rIn_Emit1_BeamCurr_ChC_mA >= arTMR_MinScale[2]) AND (rIn_Emit1_BeamCurr_ChC_mA <= arTMR_MaxScale[2]) THEN
    abTMR_ChC_Valid[2] := TRUE;
ELSE
    abTMR_ChC_Valid[2] := FALSE;
END_IF;

(* Step 1.2.2: Pairwise Absolute Discrepancy Timers (Trip = 0.25 [s]) *)
IF abTMR_ChA_Valid[2] AND abTMR_ChB_Valid[2] THEN
    rTmp_Diff := ABS(rIn_Emit1_BeamCurr_ChA_mA - rIn_Emit1_BeamCurr_ChB_mA);
    IF rTmp_Diff > arTMR_DiscrepLimit[2] THEN
        arTMR_DiscrepTimer_AB_s[2] := arTMR_DiscrepTimer_AB_s[2] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[2] := MAX(0.0, arTMR_DiscrepTimer_AB_s[2] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[2] := arTMR_DiscrepTimer_AB_s[2] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[2] AND abTMR_ChC_Valid[2] THEN
    rTmp_Diff := ABS(rIn_Emit1_BeamCurr_ChB_mA - rIn_Emit1_BeamCurr_ChC_mA);
    IF rTmp_Diff > arTMR_DiscrepLimit[2] THEN
        arTMR_DiscrepTimer_BC_s[2] := arTMR_DiscrepTimer_BC_s[2] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[2] := MAX(0.0, arTMR_DiscrepTimer_BC_s[2] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[2] := arTMR_DiscrepTimer_BC_s[2] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[2] AND abTMR_ChC_Valid[2] THEN
    rTmp_Diff := ABS(rIn_Emit1_BeamCurr_ChA_mA - rIn_Emit1_BeamCurr_ChC_mA);
    IF rTmp_Diff > arTMR_DiscrepLimit[2] THEN
        arTMR_DiscrepTimer_AC_s[2] := arTMR_DiscrepTimer_AC_s[2] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[2] := MAX(0.0, arTMR_DiscrepTimer_AC_s[2] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[2] := arTMR_DiscrepTimer_AC_s[2] + rDt_s;
END_IF;

(* Step 1.2.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[2] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[2] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[2] < 0.25) THEN
    abTMR_ChA_Valid[2] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[2] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[2] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[2] < 0.25) THEN
    abTMR_ChB_Valid[2] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[2] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[2] >= 0.25) AND (arTMR_DiscrepTimer_AB_s[2] < 0.25) THEN
    abTMR_ChC_Valid[2] := FALSE;
END_IF;

(* Step 1.2.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[2] AND abTMR_ChB_Valid[2] AND abTMR_ChC_Valid[2] THEN
    aiTMR_Mode[2] := 3;
    IF ((rIn_Emit1_BeamCurr_ChA_mA >= rIn_Emit1_BeamCurr_ChB_mA) AND (rIn_Emit1_BeamCurr_ChA_mA <= rIn_Emit1_BeamCurr_ChC_mA)) OR ((rIn_Emit1_BeamCurr_ChA_mA <= rIn_Emit1_BeamCurr_ChB_mA) AND (rIn_Emit1_BeamCurr_ChA_mA >= rIn_Emit1_BeamCurr_ChC_mA)) THEN
        arTMR_Voted[2] := rIn_Emit1_BeamCurr_ChA_mA;
    ELSIF ((rIn_Emit1_BeamCurr_ChB_mA >= rIn_Emit1_BeamCurr_ChA_mA) AND (rIn_Emit1_BeamCurr_ChB_mA <= rIn_Emit1_BeamCurr_ChC_mA)) OR ((rIn_Emit1_BeamCurr_ChB_mA <= rIn_Emit1_BeamCurr_ChA_mA) AND (rIn_Emit1_BeamCurr_ChB_mA >= rIn_Emit1_BeamCurr_ChC_mA)) THEN
        arTMR_Voted[2] := rIn_Emit1_BeamCurr_ChB_mA;
    ELSE
        arTMR_Voted[2] := rIn_Emit1_BeamCurr_ChC_mA;
    END_IF;
    arTMR_BumplessBias[2] := 0.0;
ELSIF abTMR_ChA_Valid[2] AND abTMR_ChB_Valid[2] THEN
    IF aiTMR_Mode[2] = 3 THEN
        arTMR_BumplessBias[2] := arTMR_PrevVoted[2] - (0.5 * (rIn_Emit1_BeamCurr_ChA_mA + rIn_Emit1_BeamCurr_ChB_mA));
    END_IF;
    aiTMR_Mode[2] := 2;
    arTMR_BumplessBias[2] := arTMR_BumplessBias[2] * 0.985;
    arTMR_Voted[2] := (0.5 * (rIn_Emit1_BeamCurr_ChA_mA + rIn_Emit1_BeamCurr_ChB_mA)) + arTMR_BumplessBias[2];
ELSIF abTMR_ChB_Valid[2] AND abTMR_ChC_Valid[2] THEN
    IF aiTMR_Mode[2] = 3 THEN
        arTMR_BumplessBias[2] := arTMR_PrevVoted[2] - (0.5 * (rIn_Emit1_BeamCurr_ChB_mA + rIn_Emit1_BeamCurr_ChC_mA));
    END_IF;
    aiTMR_Mode[2] := 2;
    arTMR_BumplessBias[2] := arTMR_BumplessBias[2] * 0.985;
    arTMR_Voted[2] := (0.5 * (rIn_Emit1_BeamCurr_ChB_mA + rIn_Emit1_BeamCurr_ChC_mA)) + arTMR_BumplessBias[2];
ELSIF abTMR_ChA_Valid[2] AND abTMR_ChC_Valid[2] THEN
    IF aiTMR_Mode[2] = 3 THEN
        arTMR_BumplessBias[2] := arTMR_PrevVoted[2] - (0.5 * (rIn_Emit1_BeamCurr_ChA_mA + rIn_Emit1_BeamCurr_ChC_mA));
    END_IF;
    aiTMR_Mode[2] := 2;
    arTMR_BumplessBias[2] := arTMR_BumplessBias[2] * 0.985;
    arTMR_Voted[2] := (0.5 * (rIn_Emit1_BeamCurr_ChA_mA + rIn_Emit1_BeamCurr_ChC_mA)) + arTMR_BumplessBias[2];
ELSIF abTMR_ChA_Valid[2] THEN
    IF aiTMR_Mode[2] >= 2 THEN
        arTMR_BumplessBias[2] := arTMR_PrevVoted[2] - rIn_Emit1_BeamCurr_ChA_mA;
    END_IF;
    aiTMR_Mode[2] := 1;
    arTMR_BumplessBias[2] := arTMR_BumplessBias[2] * 0.990;
    arTMR_Voted[2] := rIn_Emit1_BeamCurr_ChA_mA + arTMR_BumplessBias[2];
ELSIF abTMR_ChB_Valid[2] THEN
    IF aiTMR_Mode[2] >= 2 THEN
        arTMR_BumplessBias[2] := arTMR_PrevVoted[2] - rIn_Emit1_BeamCurr_ChB_mA;
    END_IF;
    aiTMR_Mode[2] := 1;
    arTMR_BumplessBias[2] := arTMR_BumplessBias[2] * 0.990;
    arTMR_Voted[2] := rIn_Emit1_BeamCurr_ChB_mA + arTMR_BumplessBias[2];
ELSIF abTMR_ChC_Valid[2] THEN
    IF aiTMR_Mode[2] >= 2 THEN
        arTMR_BumplessBias[2] := arTMR_PrevVoted[2] - rIn_Emit1_BeamCurr_ChC_mA;
    END_IF;
    aiTMR_Mode[2] := 1;
    arTMR_BumplessBias[2] := arTMR_BumplessBias[2] * 0.990;
    arTMR_Voted[2] := rIn_Emit1_BeamCurr_ChC_mA + arTMR_BumplessBias[2];
ELSE
    aiTMR_Mode[2] := 0;
    arTMR_Voted[2] := arTMR_PrevVoted[2];
END_IF;
arTMR_PrevVoted[2] := arTMR_Voted[2];

(* --- TMR TRIAD 3: Emitter 2 HV Potential [keV] --- *)
(* Step 1.3.1: Range & Hardware Sanity Qualification *)
IF (rIn_Emit2_HV_ChA_keV >= arTMR_MinScale[3]) AND (rIn_Emit2_HV_ChA_keV <= arTMR_MaxScale[3]) THEN
    abTMR_ChA_Valid[3] := TRUE;
ELSE
    abTMR_ChA_Valid[3] := FALSE;
END_IF;
IF (rIn_Emit2_HV_ChB_keV >= arTMR_MinScale[3]) AND (rIn_Emit2_HV_ChB_keV <= arTMR_MaxScale[3]) THEN
    abTMR_ChB_Valid[3] := TRUE;
ELSE
    abTMR_ChB_Valid[3] := FALSE;
END_IF;
IF (rIn_Emit2_HV_ChC_keV >= arTMR_MinScale[3]) AND (rIn_Emit2_HV_ChC_keV <= arTMR_MaxScale[3]) THEN
    abTMR_ChC_Valid[3] := TRUE;
ELSE
    abTMR_ChC_Valid[3] := FALSE;
END_IF;

(* Step 1.3.2: Pairwise Absolute Discrepancy Timers (Trip = 0.25 [s]) *)
IF abTMR_ChA_Valid[3] AND abTMR_ChB_Valid[3] THEN
    rTmp_Diff := ABS(rIn_Emit2_HV_ChA_keV - rIn_Emit2_HV_ChB_keV);
    IF rTmp_Diff > arTMR_DiscrepLimit[3] THEN
        arTMR_DiscrepTimer_AB_s[3] := arTMR_DiscrepTimer_AB_s[3] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[3] := MAX(0.0, arTMR_DiscrepTimer_AB_s[3] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[3] := arTMR_DiscrepTimer_AB_s[3] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[3] AND abTMR_ChC_Valid[3] THEN
    rTmp_Diff := ABS(rIn_Emit2_HV_ChB_keV - rIn_Emit2_HV_ChC_keV);
    IF rTmp_Diff > arTMR_DiscrepLimit[3] THEN
        arTMR_DiscrepTimer_BC_s[3] := arTMR_DiscrepTimer_BC_s[3] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[3] := MAX(0.0, arTMR_DiscrepTimer_BC_s[3] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[3] := arTMR_DiscrepTimer_BC_s[3] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[3] AND abTMR_ChC_Valid[3] THEN
    rTmp_Diff := ABS(rIn_Emit2_HV_ChA_keV - rIn_Emit2_HV_ChC_keV);
    IF rTmp_Diff > arTMR_DiscrepLimit[3] THEN
        arTMR_DiscrepTimer_AC_s[3] := arTMR_DiscrepTimer_AC_s[3] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[3] := MAX(0.0, arTMR_DiscrepTimer_AC_s[3] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[3] := arTMR_DiscrepTimer_AC_s[3] + rDt_s;
END_IF;

(* Step 1.3.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[3] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[3] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[3] < 0.25) THEN
    abTMR_ChA_Valid[3] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[3] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[3] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[3] < 0.25) THEN
    abTMR_ChB_Valid[3] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[3] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[3] >= 0.25) AND (arTMR_DiscrepTimer_AB_s[3] < 0.25) THEN
    abTMR_ChC_Valid[3] := FALSE;
END_IF;

(* Step 1.3.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[3] AND abTMR_ChB_Valid[3] AND abTMR_ChC_Valid[3] THEN
    aiTMR_Mode[3] := 3;
    IF ((rIn_Emit2_HV_ChA_keV >= rIn_Emit2_HV_ChB_keV) AND (rIn_Emit2_HV_ChA_keV <= rIn_Emit2_HV_ChC_keV)) OR ((rIn_Emit2_HV_ChA_keV <= rIn_Emit2_HV_ChB_keV) AND (rIn_Emit2_HV_ChA_keV >= rIn_Emit2_HV_ChC_keV)) THEN
        arTMR_Voted[3] := rIn_Emit2_HV_ChA_keV;
    ELSIF ((rIn_Emit2_HV_ChB_keV >= rIn_Emit2_HV_ChA_keV) AND (rIn_Emit2_HV_ChB_keV <= rIn_Emit2_HV_ChC_keV)) OR ((rIn_Emit2_HV_ChB_keV <= rIn_Emit2_HV_ChA_keV) AND (rIn_Emit2_HV_ChB_keV >= rIn_Emit2_HV_ChC_keV)) THEN
        arTMR_Voted[3] := rIn_Emit2_HV_ChB_keV;
    ELSE
        arTMR_Voted[3] := rIn_Emit2_HV_ChC_keV;
    END_IF;
    arTMR_BumplessBias[3] := 0.0;
ELSIF abTMR_ChA_Valid[3] AND abTMR_ChB_Valid[3] THEN
    IF aiTMR_Mode[3] = 3 THEN
        arTMR_BumplessBias[3] := arTMR_PrevVoted[3] - (0.5 * (rIn_Emit2_HV_ChA_keV + rIn_Emit2_HV_ChB_keV));
    END_IF;
    aiTMR_Mode[3] := 2;
    arTMR_BumplessBias[3] := arTMR_BumplessBias[3] * 0.985;
    arTMR_Voted[3] := (0.5 * (rIn_Emit2_HV_ChA_keV + rIn_Emit2_HV_ChB_keV)) + arTMR_BumplessBias[3];
ELSIF abTMR_ChB_Valid[3] AND abTMR_ChC_Valid[3] THEN
    IF aiTMR_Mode[3] = 3 THEN
        arTMR_BumplessBias[3] := arTMR_PrevVoted[3] - (0.5 * (rIn_Emit2_HV_ChB_keV + rIn_Emit2_HV_ChC_keV));
    END_IF;
    aiTMR_Mode[3] := 2;
    arTMR_BumplessBias[3] := arTMR_BumplessBias[3] * 0.985;
    arTMR_Voted[3] := (0.5 * (rIn_Emit2_HV_ChB_keV + rIn_Emit2_HV_ChC_keV)) + arTMR_BumplessBias[3];
ELSIF abTMR_ChA_Valid[3] AND abTMR_ChC_Valid[3] THEN
    IF aiTMR_Mode[3] = 3 THEN
        arTMR_BumplessBias[3] := arTMR_PrevVoted[3] - (0.5 * (rIn_Emit2_HV_ChA_keV + rIn_Emit2_HV_ChC_keV));
    END_IF;
    aiTMR_Mode[3] := 2;
    arTMR_BumplessBias[3] := arTMR_BumplessBias[3] * 0.985;
    arTMR_Voted[3] := (0.5 * (rIn_Emit2_HV_ChA_keV + rIn_Emit2_HV_ChC_keV)) + arTMR_BumplessBias[3];
ELSIF abTMR_ChA_Valid[3] THEN
    IF aiTMR_Mode[3] >= 2 THEN
        arTMR_BumplessBias[3] := arTMR_PrevVoted[3] - rIn_Emit2_HV_ChA_keV;
    END_IF;
    aiTMR_Mode[3] := 1;
    arTMR_BumplessBias[3] := arTMR_BumplessBias[3] * 0.990;
    arTMR_Voted[3] := rIn_Emit2_HV_ChA_keV + arTMR_BumplessBias[3];
ELSIF abTMR_ChB_Valid[3] THEN
    IF aiTMR_Mode[3] >= 2 THEN
        arTMR_BumplessBias[3] := arTMR_PrevVoted[3] - rIn_Emit2_HV_ChB_keV;
    END_IF;
    aiTMR_Mode[3] := 1;
    arTMR_BumplessBias[3] := arTMR_BumplessBias[3] * 0.990;
    arTMR_Voted[3] := rIn_Emit2_HV_ChB_keV + arTMR_BumplessBias[3];
ELSIF abTMR_ChC_Valid[3] THEN
    IF aiTMR_Mode[3] >= 2 THEN
        arTMR_BumplessBias[3] := arTMR_PrevVoted[3] - rIn_Emit2_HV_ChC_keV;
    END_IF;
    aiTMR_Mode[3] := 1;
    arTMR_BumplessBias[3] := arTMR_BumplessBias[3] * 0.990;
    arTMR_Voted[3] := rIn_Emit2_HV_ChC_keV + arTMR_BumplessBias[3];
ELSE
    aiTMR_Mode[3] := 0;
    arTMR_Voted[3] := arTMR_PrevVoted[3];
END_IF;
arTMR_PrevVoted[3] := arTMR_Voted[3];

(* --- TMR TRIAD 4: Emitter 2 Beam Current [mA] --- *)
(* Step 1.4.1: Range & Hardware Sanity Qualification *)
IF (rIn_Emit2_BeamCurr_ChA_mA >= arTMR_MinScale[4]) AND (rIn_Emit2_BeamCurr_ChA_mA <= arTMR_MaxScale[4]) THEN
    abTMR_ChA_Valid[4] := TRUE;
ELSE
    abTMR_ChA_Valid[4] := FALSE;
END_IF;
IF (rIn_Emit2_BeamCurr_ChB_mA >= arTMR_MinScale[4]) AND (rIn_Emit2_BeamCurr_ChB_mA <= arTMR_MaxScale[4]) THEN
    abTMR_ChB_Valid[4] := TRUE;
ELSE
    abTMR_ChB_Valid[4] := FALSE;
END_IF;
IF (rIn_Emit2_BeamCurr_ChC_mA >= arTMR_MinScale[4]) AND (rIn_Emit2_BeamCurr_ChC_mA <= arTMR_MaxScale[4]) THEN
    abTMR_ChC_Valid[4] := TRUE;
ELSE
    abTMR_ChC_Valid[4] := FALSE;
END_IF;

(* Step 1.4.2: Pairwise Absolute Discrepancy Timers (Trip = 0.25 [s]) *)
IF abTMR_ChA_Valid[4] AND abTMR_ChB_Valid[4] THEN
    rTmp_Diff := ABS(rIn_Emit2_BeamCurr_ChA_mA - rIn_Emit2_BeamCurr_ChB_mA);
    IF rTmp_Diff > arTMR_DiscrepLimit[4] THEN
        arTMR_DiscrepTimer_AB_s[4] := arTMR_DiscrepTimer_AB_s[4] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[4] := MAX(0.0, arTMR_DiscrepTimer_AB_s[4] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[4] := arTMR_DiscrepTimer_AB_s[4] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[4] AND abTMR_ChC_Valid[4] THEN
    rTmp_Diff := ABS(rIn_Emit2_BeamCurr_ChB_mA - rIn_Emit2_BeamCurr_ChC_mA);
    IF rTmp_Diff > arTMR_DiscrepLimit[4] THEN
        arTMR_DiscrepTimer_BC_s[4] := arTMR_DiscrepTimer_BC_s[4] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[4] := MAX(0.0, arTMR_DiscrepTimer_BC_s[4] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[4] := arTMR_DiscrepTimer_BC_s[4] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[4] AND abTMR_ChC_Valid[4] THEN
    rTmp_Diff := ABS(rIn_Emit2_BeamCurr_ChA_mA - rIn_Emit2_BeamCurr_ChC_mA);
    IF rTmp_Diff > arTMR_DiscrepLimit[4] THEN
        arTMR_DiscrepTimer_AC_s[4] := arTMR_DiscrepTimer_AC_s[4] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[4] := MAX(0.0, arTMR_DiscrepTimer_AC_s[4] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[4] := arTMR_DiscrepTimer_AC_s[4] + rDt_s;
END_IF;

(* Step 1.4.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[4] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[4] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[4] < 0.25) THEN
    abTMR_ChA_Valid[4] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[4] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[4] >= 0.25) AND (arTMR_DiscrepTimer_AC_s[4] < 0.25) THEN
    abTMR_ChB_Valid[4] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[4] >= 0.25) AND (arTMR_DiscrepTimer_BC_s[4] >= 0.25) AND (arTMR_DiscrepTimer_AB_s[4] < 0.25) THEN
    abTMR_ChC_Valid[4] := FALSE;
END_IF;

(* Step 1.4.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[4] AND abTMR_ChB_Valid[4] AND abTMR_ChC_Valid[4] THEN
    aiTMR_Mode[4] := 3;
    IF ((rIn_Emit2_BeamCurr_ChA_mA >= rIn_Emit2_BeamCurr_ChB_mA) AND (rIn_Emit2_BeamCurr_ChA_mA <= rIn_Emit2_BeamCurr_ChC_mA)) OR ((rIn_Emit2_BeamCurr_ChA_mA <= rIn_Emit2_BeamCurr_ChB_mA) AND (rIn_Emit2_BeamCurr_ChA_mA >= rIn_Emit2_BeamCurr_ChC_mA)) THEN
        arTMR_Voted[4] := rIn_Emit2_BeamCurr_ChA_mA;
    ELSIF ((rIn_Emit2_BeamCurr_ChB_mA >= rIn_Emit2_BeamCurr_ChA_mA) AND (rIn_Emit2_BeamCurr_ChB_mA <= rIn_Emit2_BeamCurr_ChC_mA)) OR ((rIn_Emit2_BeamCurr_ChB_mA <= rIn_Emit2_BeamCurr_ChA_mA) AND (rIn_Emit2_BeamCurr_ChB_mA >= rIn_Emit2_BeamCurr_ChC_mA)) THEN
        arTMR_Voted[4] := rIn_Emit2_BeamCurr_ChB_mA;
    ELSE
        arTMR_Voted[4] := rIn_Emit2_BeamCurr_ChC_mA;
    END_IF;
    arTMR_BumplessBias[4] := 0.0;
ELSIF abTMR_ChA_Valid[4] AND abTMR_ChB_Valid[4] THEN
    IF aiTMR_Mode[4] = 3 THEN
        arTMR_BumplessBias[4] := arTMR_PrevVoted[4] - (0.5 * (rIn_Emit2_BeamCurr_ChA_mA + rIn_Emit2_BeamCurr_ChB_mA));
    END_IF;
    aiTMR_Mode[4] := 2;
    arTMR_BumplessBias[4] := arTMR_BumplessBias[4] * 0.985;
    arTMR_Voted[4] := (0.5 * (rIn_Emit2_BeamCurr_ChA_mA + rIn_Emit2_BeamCurr_ChB_mA)) + arTMR_BumplessBias[4];
ELSIF abTMR_ChB_Valid[4] AND abTMR_ChC_Valid[4] THEN
    IF aiTMR_Mode[4] = 3 THEN
        arTMR_BumplessBias[4] := arTMR_PrevVoted[4] - (0.5 * (rIn_Emit2_BeamCurr_ChB_mA + rIn_Emit2_BeamCurr_ChC_mA));
    END_IF;
    aiTMR_Mode[4] := 2;
    arTMR_BumplessBias[4] := arTMR_BumplessBias[4] * 0.985;
    arTMR_Voted[4] := (0.5 * (rIn_Emit2_BeamCurr_ChB_mA + rIn_Emit2_BeamCurr_ChC_mA)) + arTMR_BumplessBias[4];
ELSIF abTMR_ChA_Valid[4] AND abTMR_ChC_Valid[4] THEN
    IF aiTMR_Mode[4] = 3 THEN
        arTMR_BumplessBias[4] := arTMR_PrevVoted[4] - (0.5 * (rIn_Emit2_BeamCurr_ChA_mA + rIn_Emit2_BeamCurr_ChC_mA));
    END_IF;
    aiTMR_Mode[4] := 2;
    arTMR_BumplessBias[4] := arTMR_BumplessBias[4] * 0.985;
    arTMR_Voted[4] := (0.5 * (rIn_Emit2_BeamCurr_ChA_mA + rIn_Emit2_BeamCurr_ChC_mA)) + arTMR_BumplessBias[4];
ELSIF abTMR_ChA_Valid[4] THEN
    IF aiTMR_Mode[4] >= 2 THEN
        arTMR_BumplessBias[4] := arTMR_PrevVoted[4] - rIn_Emit2_BeamCurr_ChA_mA;
    END_IF;
    aiTMR_Mode[4] := 1;
    arTMR_BumplessBias[4] := arTMR_BumplessBias[4] * 0.990;
    arTMR_Voted[4] := rIn_Emit2_BeamCurr_ChA_mA + arTMR_BumplessBias[4];
ELSIF abTMR_ChB_Valid[4] THEN
    IF aiTMR_Mode[4] >= 2 THEN
        arTMR_BumplessBias[4] := arTMR_PrevVoted[4] - rIn_Emit2_BeamCurr_ChB_mA;
    END_IF;
    aiTMR_Mode[4] := 1;
    arTMR_BumplessBias[4] := arTMR_BumplessBias[4] * 0.990;
    arTMR_Voted[4] := rIn_Emit2_BeamCurr_ChB_mA + arTMR_BumplessBias[4];
ELSIF abTMR_ChC_Valid[4] THEN
    IF aiTMR_Mode[4] >= 2 THEN
        arTMR_BumplessBias[4] := arTMR_PrevVoted[4] - rIn_Emit2_BeamCurr_ChC_mA;
    END_IF;
    aiTMR_Mode[4] := 1;
    arTMR_BumplessBias[4] := arTMR_BumplessBias[4] * 0.990;
    arTMR_Voted[4] := rIn_Emit2_BeamCurr_ChC_mA + arTMR_BumplessBias[4];
ELSE
    aiTMR_Mode[4] := 0;
    arTMR_Voted[4] := arTMR_PrevVoted[4];
END_IF;
arTMR_PrevVoted[4] := arTMR_Voted[4];

(* --- TMR TRIAD 5: Isolator Zone 1 dP [Pa] --- *)
(* Step 1.5.1: Range & Hardware Sanity Qualification *)
IF (rIn_IsoZ1_EBeamDP_ChA_Pa >= arTMR_MinScale[5]) AND (rIn_IsoZ1_EBeamDP_ChA_Pa <= arTMR_MaxScale[5]) THEN
    abTMR_ChA_Valid[5] := TRUE;
ELSE
    abTMR_ChA_Valid[5] := FALSE;
END_IF;
IF (rIn_IsoZ1_EBeamDP_ChB_Pa >= arTMR_MinScale[5]) AND (rIn_IsoZ1_EBeamDP_ChB_Pa <= arTMR_MaxScale[5]) THEN
    abTMR_ChB_Valid[5] := TRUE;
ELSE
    abTMR_ChB_Valid[5] := FALSE;
END_IF;
IF (rIn_IsoZ1_EBeamDP_ChC_Pa >= arTMR_MinScale[5]) AND (rIn_IsoZ1_EBeamDP_ChC_Pa <= arTMR_MaxScale[5]) THEN
    abTMR_ChC_Valid[5] := TRUE;
ELSE
    abTMR_ChC_Valid[5] := FALSE;
END_IF;

(* Step 1.5.2: Pairwise Absolute Discrepancy Timers (Trip = 0.40 [s]) *)
IF abTMR_ChA_Valid[5] AND abTMR_ChB_Valid[5] THEN
    rTmp_Diff := ABS(rIn_IsoZ1_EBeamDP_ChA_Pa - rIn_IsoZ1_EBeamDP_ChB_Pa);
    IF rTmp_Diff > arTMR_DiscrepLimit[5] THEN
        arTMR_DiscrepTimer_AB_s[5] := arTMR_DiscrepTimer_AB_s[5] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[5] := MAX(0.0, arTMR_DiscrepTimer_AB_s[5] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[5] := arTMR_DiscrepTimer_AB_s[5] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[5] AND abTMR_ChC_Valid[5] THEN
    rTmp_Diff := ABS(rIn_IsoZ1_EBeamDP_ChB_Pa - rIn_IsoZ1_EBeamDP_ChC_Pa);
    IF rTmp_Diff > arTMR_DiscrepLimit[5] THEN
        arTMR_DiscrepTimer_BC_s[5] := arTMR_DiscrepTimer_BC_s[5] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[5] := MAX(0.0, arTMR_DiscrepTimer_BC_s[5] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[5] := arTMR_DiscrepTimer_BC_s[5] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[5] AND abTMR_ChC_Valid[5] THEN
    rTmp_Diff := ABS(rIn_IsoZ1_EBeamDP_ChA_Pa - rIn_IsoZ1_EBeamDP_ChC_Pa);
    IF rTmp_Diff > arTMR_DiscrepLimit[5] THEN
        arTMR_DiscrepTimer_AC_s[5] := arTMR_DiscrepTimer_AC_s[5] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[5] := MAX(0.0, arTMR_DiscrepTimer_AC_s[5] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[5] := arTMR_DiscrepTimer_AC_s[5] + rDt_s;
END_IF;

(* Step 1.5.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[5] >= 0.40) AND (arTMR_DiscrepTimer_AC_s[5] >= 0.40) AND (arTMR_DiscrepTimer_BC_s[5] < 0.40) THEN
    abTMR_ChA_Valid[5] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[5] >= 0.40) AND (arTMR_DiscrepTimer_BC_s[5] >= 0.40) AND (arTMR_DiscrepTimer_AC_s[5] < 0.40) THEN
    abTMR_ChB_Valid[5] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[5] >= 0.40) AND (arTMR_DiscrepTimer_BC_s[5] >= 0.40) AND (arTMR_DiscrepTimer_AB_s[5] < 0.40) THEN
    abTMR_ChC_Valid[5] := FALSE;
END_IF;

(* Step 1.5.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[5] AND abTMR_ChB_Valid[5] AND abTMR_ChC_Valid[5] THEN
    aiTMR_Mode[5] := 3;
    IF ((rIn_IsoZ1_EBeamDP_ChA_Pa >= rIn_IsoZ1_EBeamDP_ChB_Pa) AND (rIn_IsoZ1_EBeamDP_ChA_Pa <= rIn_IsoZ1_EBeamDP_ChC_Pa)) OR ((rIn_IsoZ1_EBeamDP_ChA_Pa <= rIn_IsoZ1_EBeamDP_ChB_Pa) AND (rIn_IsoZ1_EBeamDP_ChA_Pa >= rIn_IsoZ1_EBeamDP_ChC_Pa)) THEN
        arTMR_Voted[5] := rIn_IsoZ1_EBeamDP_ChA_Pa;
    ELSIF ((rIn_IsoZ1_EBeamDP_ChB_Pa >= rIn_IsoZ1_EBeamDP_ChA_Pa) AND (rIn_IsoZ1_EBeamDP_ChB_Pa <= rIn_IsoZ1_EBeamDP_ChC_Pa)) OR ((rIn_IsoZ1_EBeamDP_ChB_Pa <= rIn_IsoZ1_EBeamDP_ChA_Pa) AND (rIn_IsoZ1_EBeamDP_ChB_Pa >= rIn_IsoZ1_EBeamDP_ChC_Pa)) THEN
        arTMR_Voted[5] := rIn_IsoZ1_EBeamDP_ChB_Pa;
    ELSE
        arTMR_Voted[5] := rIn_IsoZ1_EBeamDP_ChC_Pa;
    END_IF;
    arTMR_BumplessBias[5] := 0.0;
ELSIF abTMR_ChA_Valid[5] AND abTMR_ChB_Valid[5] THEN
    IF aiTMR_Mode[5] = 3 THEN
        arTMR_BumplessBias[5] := arTMR_PrevVoted[5] - (0.5 * (rIn_IsoZ1_EBeamDP_ChA_Pa + rIn_IsoZ1_EBeamDP_ChB_Pa));
    END_IF;
    aiTMR_Mode[5] := 2;
    arTMR_BumplessBias[5] := arTMR_BumplessBias[5] * 0.985;
    arTMR_Voted[5] := (0.5 * (rIn_IsoZ1_EBeamDP_ChA_Pa + rIn_IsoZ1_EBeamDP_ChB_Pa)) + arTMR_BumplessBias[5];
ELSIF abTMR_ChB_Valid[5] AND abTMR_ChC_Valid[5] THEN
    IF aiTMR_Mode[5] = 3 THEN
        arTMR_BumplessBias[5] := arTMR_PrevVoted[5] - (0.5 * (rIn_IsoZ1_EBeamDP_ChB_Pa + rIn_IsoZ1_EBeamDP_ChC_Pa));
    END_IF;
    aiTMR_Mode[5] := 2;
    arTMR_BumplessBias[5] := arTMR_BumplessBias[5] * 0.985;
    arTMR_Voted[5] := (0.5 * (rIn_IsoZ1_EBeamDP_ChB_Pa + rIn_IsoZ1_EBeamDP_ChC_Pa)) + arTMR_BumplessBias[5];
ELSIF abTMR_ChA_Valid[5] AND abTMR_ChC_Valid[5] THEN
    IF aiTMR_Mode[5] = 3 THEN
        arTMR_BumplessBias[5] := arTMR_PrevVoted[5] - (0.5 * (rIn_IsoZ1_EBeamDP_ChA_Pa + rIn_IsoZ1_EBeamDP_ChC_Pa));
    END_IF;
    aiTMR_Mode[5] := 2;
    arTMR_BumplessBias[5] := arTMR_BumplessBias[5] * 0.985;
    arTMR_Voted[5] := (0.5 * (rIn_IsoZ1_EBeamDP_ChA_Pa + rIn_IsoZ1_EBeamDP_ChC_Pa)) + arTMR_BumplessBias[5];
ELSIF abTMR_ChA_Valid[5] THEN
    IF aiTMR_Mode[5] >= 2 THEN
        arTMR_BumplessBias[5] := arTMR_PrevVoted[5] - rIn_IsoZ1_EBeamDP_ChA_Pa;
    END_IF;
    aiTMR_Mode[5] := 1;
    arTMR_BumplessBias[5] := arTMR_BumplessBias[5] * 0.990;
    arTMR_Voted[5] := rIn_IsoZ1_EBeamDP_ChA_Pa + arTMR_BumplessBias[5];
ELSIF abTMR_ChB_Valid[5] THEN
    IF aiTMR_Mode[5] >= 2 THEN
        arTMR_BumplessBias[5] := arTMR_PrevVoted[5] - rIn_IsoZ1_EBeamDP_ChB_Pa;
    END_IF;
    aiTMR_Mode[5] := 1;
    arTMR_BumplessBias[5] := arTMR_BumplessBias[5] * 0.990;
    arTMR_Voted[5] := rIn_IsoZ1_EBeamDP_ChB_Pa + arTMR_BumplessBias[5];
ELSIF abTMR_ChC_Valid[5] THEN
    IF aiTMR_Mode[5] >= 2 THEN
        arTMR_BumplessBias[5] := arTMR_PrevVoted[5] - rIn_IsoZ1_EBeamDP_ChC_Pa;
    END_IF;
    aiTMR_Mode[5] := 1;
    arTMR_BumplessBias[5] := arTMR_BumplessBias[5] * 0.990;
    arTMR_Voted[5] := rIn_IsoZ1_EBeamDP_ChC_Pa + arTMR_BumplessBias[5];
ELSE
    aiTMR_Mode[5] := 0;
    arTMR_Voted[5] := arTMR_PrevVoted[5];
END_IF;
arTMR_PrevVoted[5] := arTMR_Voted[5];

(* --- TMR TRIAD 6: VHP H2O2 Vapor [ppm] --- *)
(* Step 1.6.1: Range & Hardware Sanity Qualification *)
IF (rIn_VHP_Conc_ChA_ppm >= arTMR_MinScale[6]) AND (rIn_VHP_Conc_ChA_ppm <= arTMR_MaxScale[6]) THEN
    abTMR_ChA_Valid[6] := TRUE;
ELSE
    abTMR_ChA_Valid[6] := FALSE;
END_IF;
IF (rIn_VHP_Conc_ChB_ppm >= arTMR_MinScale[6]) AND (rIn_VHP_Conc_ChB_ppm <= arTMR_MaxScale[6]) THEN
    abTMR_ChB_Valid[6] := TRUE;
ELSE
    abTMR_ChB_Valid[6] := FALSE;
END_IF;
IF (rIn_VHP_Conc_ChC_ppm >= arTMR_MinScale[6]) AND (rIn_VHP_Conc_ChC_ppm <= arTMR_MaxScale[6]) THEN
    abTMR_ChC_Valid[6] := TRUE;
ELSE
    abTMR_ChC_Valid[6] := FALSE;
END_IF;

(* Step 1.6.2: Pairwise Absolute Discrepancy Timers (Trip = 0.50 [s]) *)
IF abTMR_ChA_Valid[6] AND abTMR_ChB_Valid[6] THEN
    rTmp_Diff := ABS(rIn_VHP_Conc_ChA_ppm - rIn_VHP_Conc_ChB_ppm);
    IF rTmp_Diff > arTMR_DiscrepLimit[6] THEN
        arTMR_DiscrepTimer_AB_s[6] := arTMR_DiscrepTimer_AB_s[6] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[6] := MAX(0.0, arTMR_DiscrepTimer_AB_s[6] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[6] := arTMR_DiscrepTimer_AB_s[6] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[6] AND abTMR_ChC_Valid[6] THEN
    rTmp_Diff := ABS(rIn_VHP_Conc_ChB_ppm - rIn_VHP_Conc_ChC_ppm);
    IF rTmp_Diff > arTMR_DiscrepLimit[6] THEN
        arTMR_DiscrepTimer_BC_s[6] := arTMR_DiscrepTimer_BC_s[6] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[6] := MAX(0.0, arTMR_DiscrepTimer_BC_s[6] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[6] := arTMR_DiscrepTimer_BC_s[6] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[6] AND abTMR_ChC_Valid[6] THEN
    rTmp_Diff := ABS(rIn_VHP_Conc_ChA_ppm - rIn_VHP_Conc_ChC_ppm);
    IF rTmp_Diff > arTMR_DiscrepLimit[6] THEN
        arTMR_DiscrepTimer_AC_s[6] := arTMR_DiscrepTimer_AC_s[6] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[6] := MAX(0.0, arTMR_DiscrepTimer_AC_s[6] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[6] := arTMR_DiscrepTimer_AC_s[6] + rDt_s;
END_IF;

(* Step 1.6.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[6] >= 0.50) AND (arTMR_DiscrepTimer_AC_s[6] >= 0.50) AND (arTMR_DiscrepTimer_BC_s[6] < 0.50) THEN
    abTMR_ChA_Valid[6] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[6] >= 0.50) AND (arTMR_DiscrepTimer_BC_s[6] >= 0.50) AND (arTMR_DiscrepTimer_AC_s[6] < 0.50) THEN
    abTMR_ChB_Valid[6] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[6] >= 0.50) AND (arTMR_DiscrepTimer_BC_s[6] >= 0.50) AND (arTMR_DiscrepTimer_AB_s[6] < 0.50) THEN
    abTMR_ChC_Valid[6] := FALSE;
END_IF;

(* Step 1.6.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[6] AND abTMR_ChB_Valid[6] AND abTMR_ChC_Valid[6] THEN
    aiTMR_Mode[6] := 3;
    IF ((rIn_VHP_Conc_ChA_ppm >= rIn_VHP_Conc_ChB_ppm) AND (rIn_VHP_Conc_ChA_ppm <= rIn_VHP_Conc_ChC_ppm)) OR ((rIn_VHP_Conc_ChA_ppm <= rIn_VHP_Conc_ChB_ppm) AND (rIn_VHP_Conc_ChA_ppm >= rIn_VHP_Conc_ChC_ppm)) THEN
        arTMR_Voted[6] := rIn_VHP_Conc_ChA_ppm;
    ELSIF ((rIn_VHP_Conc_ChB_ppm >= rIn_VHP_Conc_ChA_ppm) AND (rIn_VHP_Conc_ChB_ppm <= rIn_VHP_Conc_ChC_ppm)) OR ((rIn_VHP_Conc_ChB_ppm <= rIn_VHP_Conc_ChA_ppm) AND (rIn_VHP_Conc_ChB_ppm >= rIn_VHP_Conc_ChC_ppm)) THEN
        arTMR_Voted[6] := rIn_VHP_Conc_ChB_ppm;
    ELSE
        arTMR_Voted[6] := rIn_VHP_Conc_ChC_ppm;
    END_IF;
    arTMR_BumplessBias[6] := 0.0;
ELSIF abTMR_ChA_Valid[6] AND abTMR_ChB_Valid[6] THEN
    IF aiTMR_Mode[6] = 3 THEN
        arTMR_BumplessBias[6] := arTMR_PrevVoted[6] - (0.5 * (rIn_VHP_Conc_ChA_ppm + rIn_VHP_Conc_ChB_ppm));
    END_IF;
    aiTMR_Mode[6] := 2;
    arTMR_BumplessBias[6] := arTMR_BumplessBias[6] * 0.985;
    arTMR_Voted[6] := (0.5 * (rIn_VHP_Conc_ChA_ppm + rIn_VHP_Conc_ChB_ppm)) + arTMR_BumplessBias[6];
ELSIF abTMR_ChB_Valid[6] AND abTMR_ChC_Valid[6] THEN
    IF aiTMR_Mode[6] = 3 THEN
        arTMR_BumplessBias[6] := arTMR_PrevVoted[6] - (0.5 * (rIn_VHP_Conc_ChB_ppm + rIn_VHP_Conc_ChC_ppm));
    END_IF;
    aiTMR_Mode[6] := 2;
    arTMR_BumplessBias[6] := arTMR_BumplessBias[6] * 0.985;
    arTMR_Voted[6] := (0.5 * (rIn_VHP_Conc_ChB_ppm + rIn_VHP_Conc_ChC_ppm)) + arTMR_BumplessBias[6];
ELSIF abTMR_ChA_Valid[6] AND abTMR_ChC_Valid[6] THEN
    IF aiTMR_Mode[6] = 3 THEN
        arTMR_BumplessBias[6] := arTMR_PrevVoted[6] - (0.5 * (rIn_VHP_Conc_ChA_ppm + rIn_VHP_Conc_ChC_ppm));
    END_IF;
    aiTMR_Mode[6] := 2;
    arTMR_BumplessBias[6] := arTMR_BumplessBias[6] * 0.985;
    arTMR_Voted[6] := (0.5 * (rIn_VHP_Conc_ChA_ppm + rIn_VHP_Conc_ChC_ppm)) + arTMR_BumplessBias[6];
ELSIF abTMR_ChA_Valid[6] THEN
    IF aiTMR_Mode[6] >= 2 THEN
        arTMR_BumplessBias[6] := arTMR_PrevVoted[6] - rIn_VHP_Conc_ChA_ppm;
    END_IF;
    aiTMR_Mode[6] := 1;
    arTMR_BumplessBias[6] := arTMR_BumplessBias[6] * 0.990;
    arTMR_Voted[6] := rIn_VHP_Conc_ChA_ppm + arTMR_BumplessBias[6];
ELSIF abTMR_ChB_Valid[6] THEN
    IF aiTMR_Mode[6] >= 2 THEN
        arTMR_BumplessBias[6] := arTMR_PrevVoted[6] - rIn_VHP_Conc_ChB_ppm;
    END_IF;
    aiTMR_Mode[6] := 1;
    arTMR_BumplessBias[6] := arTMR_BumplessBias[6] * 0.990;
    arTMR_Voted[6] := rIn_VHP_Conc_ChB_ppm + arTMR_BumplessBias[6];
ELSIF abTMR_ChC_Valid[6] THEN
    IF aiTMR_Mode[6] >= 2 THEN
        arTMR_BumplessBias[6] := arTMR_PrevVoted[6] - rIn_VHP_Conc_ChC_ppm;
    END_IF;
    aiTMR_Mode[6] := 1;
    arTMR_BumplessBias[6] := arTMR_BumplessBias[6] * 0.990;
    arTMR_Voted[6] := rIn_VHP_Conc_ChC_ppm + arTMR_BumplessBias[6];
ELSE
    aiTMR_Mode[6] := 0;
    arTMR_Voted[6] := arTMR_PrevVoted[6];
END_IF;
arTMR_PrevVoted[6] := arTMR_Voted[6];

(* --- TMR TRIAD 7: Faraday Dosimetry [kGy] --- *)
(* Step 1.7.1: Range & Hardware Sanity Qualification *)
IF (rIn_FaradayDose_ChA_kGy >= arTMR_MinScale[7]) AND (rIn_FaradayDose_ChA_kGy <= arTMR_MaxScale[7]) THEN
    abTMR_ChA_Valid[7] := TRUE;
ELSE
    abTMR_ChA_Valid[7] := FALSE;
END_IF;
IF (rIn_FaradayDose_ChB_kGy >= arTMR_MinScale[7]) AND (rIn_FaradayDose_ChB_kGy <= arTMR_MaxScale[7]) THEN
    abTMR_ChB_Valid[7] := TRUE;
ELSE
    abTMR_ChB_Valid[7] := FALSE;
END_IF;
IF (rIn_FaradayDose_ChC_kGy >= arTMR_MinScale[7]) AND (rIn_FaradayDose_ChC_kGy <= arTMR_MaxScale[7]) THEN
    abTMR_ChC_Valid[7] := TRUE;
ELSE
    abTMR_ChC_Valid[7] := FALSE;
END_IF;

(* Step 1.7.2: Pairwise Absolute Discrepancy Timers (Trip = 0.20 [s]) *)
IF abTMR_ChA_Valid[7] AND abTMR_ChB_Valid[7] THEN
    rTmp_Diff := ABS(rIn_FaradayDose_ChA_kGy - rIn_FaradayDose_ChB_kGy);
    IF rTmp_Diff > arTMR_DiscrepLimit[7] THEN
        arTMR_DiscrepTimer_AB_s[7] := arTMR_DiscrepTimer_AB_s[7] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[7] := MAX(0.0, arTMR_DiscrepTimer_AB_s[7] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[7] := arTMR_DiscrepTimer_AB_s[7] + rDt_s;
END_IF;

IF abTMR_ChB_Valid[7] AND abTMR_ChC_Valid[7] THEN
    rTmp_Diff := ABS(rIn_FaradayDose_ChB_kGy - rIn_FaradayDose_ChC_kGy);
    IF rTmp_Diff > arTMR_DiscrepLimit[7] THEN
        arTMR_DiscrepTimer_BC_s[7] := arTMR_DiscrepTimer_BC_s[7] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[7] := MAX(0.0, arTMR_DiscrepTimer_BC_s[7] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[7] := arTMR_DiscrepTimer_BC_s[7] + rDt_s;
END_IF;

IF abTMR_ChA_Valid[7] AND abTMR_ChC_Valid[7] THEN
    rTmp_Diff := ABS(rIn_FaradayDose_ChA_kGy - rIn_FaradayDose_ChC_kGy);
    IF rTmp_Diff > arTMR_DiscrepLimit[7] THEN
        arTMR_DiscrepTimer_AC_s[7] := arTMR_DiscrepTimer_AC_s[7] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AC_s[7] := MAX(0.0, arTMR_DiscrepTimer_AC_s[7] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AC_s[7] := arTMR_DiscrepTimer_AC_s[7] + rDt_s;
END_IF;

(* Step 1.7.3: Outlier Isolation When Two Channels Agree *)
IF (arTMR_DiscrepTimer_AB_s[7] >= 0.20) AND (arTMR_DiscrepTimer_AC_s[7] >= 0.20) AND (arTMR_DiscrepTimer_BC_s[7] < 0.20) THEN
    abTMR_ChA_Valid[7] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AB_s[7] >= 0.20) AND (arTMR_DiscrepTimer_BC_s[7] >= 0.20) AND (arTMR_DiscrepTimer_AC_s[7] < 0.20) THEN
    abTMR_ChB_Valid[7] := FALSE;
END_IF;
IF (arTMR_DiscrepTimer_AC_s[7] >= 0.20) AND (arTMR_DiscrepTimer_BC_s[7] >= 0.20) AND (arTMR_DiscrepTimer_AB_s[7] < 0.20) THEN
    abTMR_ChC_Valid[7] := FALSE;
END_IF;

(* Step 1.7.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)
IF abTMR_ChA_Valid[7] AND abTMR_ChB_Valid[7] AND abTMR_ChC_Valid[7] THEN
    aiTMR_Mode[7] := 3;
    IF ((rIn_FaradayDose_ChA_kGy >= rIn_FaradayDose_ChB_kGy) AND (rIn_FaradayDose_ChA_kGy <= rIn_FaradayDose_ChC_kGy)) OR ((rIn_FaradayDose_ChA_kGy <= rIn_FaradayDose_ChB_kGy) AND (rIn_FaradayDose_ChA_kGy >= rIn_FaradayDose_ChC_kGy)) THEN
        arTMR_Voted[7] := rIn_FaradayDose_ChA_kGy;
    ELSIF ((rIn_FaradayDose_ChB_kGy >= rIn_FaradayDose_ChA_kGy) AND (rIn_FaradayDose_ChB_kGy <= rIn_FaradayDose_ChC_kGy)) OR ((rIn_FaradayDose_ChB_kGy <= rIn_FaradayDose_ChA_kGy) AND (rIn_FaradayDose_ChB_kGy >= rIn_FaradayDose_ChC_kGy)) THEN
        arTMR_Voted[7] := rIn_FaradayDose_ChB_kGy;
    ELSE
        arTMR_Voted[7] := rIn_FaradayDose_ChC_kGy;
    END_IF;
    arTMR_BumplessBias[7] := 0.0;
ELSIF abTMR_ChA_Valid[7] AND abTMR_ChB_Valid[7] THEN
    IF aiTMR_Mode[7] = 3 THEN
        arTMR_BumplessBias[7] := arTMR_PrevVoted[7] - (0.5 * (rIn_FaradayDose_ChA_kGy + rIn_FaradayDose_ChB_kGy));
    END_IF;
    aiTMR_Mode[7] := 2;
    arTMR_BumplessBias[7] := arTMR_BumplessBias[7] * 0.985;
    arTMR_Voted[7] := (0.5 * (rIn_FaradayDose_ChA_kGy + rIn_FaradayDose_ChB_kGy)) + arTMR_BumplessBias[7];
ELSIF abTMR_ChB_Valid[7] AND abTMR_ChC_Valid[7] THEN
    IF aiTMR_Mode[7] = 3 THEN
        arTMR_BumplessBias[7] := arTMR_PrevVoted[7] - (0.5 * (rIn_FaradayDose_ChB_kGy + rIn_FaradayDose_ChC_kGy));
    END_IF;
    aiTMR_Mode[7] := 2;
    arTMR_BumplessBias[7] := arTMR_BumplessBias[7] * 0.985;
    arTMR_Voted[7] := (0.5 * (rIn_FaradayDose_ChB_kGy + rIn_FaradayDose_ChC_kGy)) + arTMR_BumplessBias[7];
ELSIF abTMR_ChA_Valid[7] AND abTMR_ChC_Valid[7] THEN
    IF aiTMR_Mode[7] = 3 THEN
        arTMR_BumplessBias[7] := arTMR_PrevVoted[7] - (0.5 * (rIn_FaradayDose_ChA_kGy + rIn_FaradayDose_ChC_kGy));
    END_IF;
    aiTMR_Mode[7] := 2;
    arTMR_BumplessBias[7] := arTMR_BumplessBias[7] * 0.985;
    arTMR_Voted[7] := (0.5 * (rIn_FaradayDose_ChA_kGy + rIn_FaradayDose_ChC_kGy)) + arTMR_BumplessBias[7];
ELSIF abTMR_ChA_Valid[7] THEN
    IF aiTMR_Mode[7] >= 2 THEN
        arTMR_BumplessBias[7] := arTMR_PrevVoted[7] - rIn_FaradayDose_ChA_kGy;
    END_IF;
    aiTMR_Mode[7] := 1;
    arTMR_BumplessBias[7] := arTMR_BumplessBias[7] * 0.990;
    arTMR_Voted[7] := rIn_FaradayDose_ChA_kGy + arTMR_BumplessBias[7];
ELSIF abTMR_ChB_Valid[7] THEN
    IF aiTMR_Mode[7] >= 2 THEN
        arTMR_BumplessBias[7] := arTMR_PrevVoted[7] - rIn_FaradayDose_ChB_kGy;
    END_IF;
    aiTMR_Mode[7] := 1;
    arTMR_BumplessBias[7] := arTMR_BumplessBias[7] * 0.990;
    arTMR_Voted[7] := rIn_FaradayDose_ChB_kGy + arTMR_BumplessBias[7];
ELSIF abTMR_ChC_Valid[7] THEN
    IF aiTMR_Mode[7] >= 2 THEN
        arTMR_BumplessBias[7] := arTMR_PrevVoted[7] - rIn_FaradayDose_ChC_kGy;
    END_IF;
    aiTMR_Mode[7] := 1;
    arTMR_BumplessBias[7] := arTMR_BumplessBias[7] * 0.990;
    arTMR_Voted[7] := rIn_FaradayDose_ChC_kGy + arTMR_BumplessBias[7];
ELSE
    aiTMR_Mode[7] := 0;
    arTMR_Voted[7] := arTMR_PrevVoted[7];
END_IF;
arTMR_PrevVoted[7] := arTMR_Voted[7];

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OBSERVER   *)
(* Discrete Dynamics: x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - y_hat[k])       *)
(* Observation Model: y_hat[k] = C*x[k] + D*u[k]                                *)
(* ============================================================================ *)

(* --- 2.1 Map Voted Sensor Measurements to Observation Vector y_meas[1..6] --- *)
arY_meas[1] := arTMR_Voted[7];               (* Faraday equivalent dose [kGy] *)
arY_meas[2] := rIn_Emit1_FoilTemp_degC;      (* Emitter 1 Ti foil window temp [deg C] *)
arY_meas[3] := rIn_Emit2_FoilTemp_degC;      (* Emitter 2 Ti foil window temp [deg C] *)
arY_meas[4] := arTMR_Voted[5];               (* Zone 1 isolator differential pressure [Pa] *)
arY_meas[5] := rIn_IsoZ2_RinseDP_Pa;         (* Zone 2 rinse differential pressure [Pa] *)
arY_meas[6] := rIn_OzoneExhaust_ppm;         (* Radiolytic ozone off-gas [ppm] *)

(* --- 2.2 Map Active Plant Actuator Feedback / Command to Input Vector u[1..6] --- *)
arU_curr[1] := arTMR_Voted[2];               (* Emitter 1 beam current [mA] *)
arU_curr[2] := arTMR_Voted[4];               (* Emitter 2 beam current [mA] *)
arU_curr[3] := rOut_FoilCoolingN2Valve_Pct;  (* Foil cooling N2 valve [%] *)
arU_curr[4] := rOut_HEPA_SupplyBlower_Pct;   (* HEPA supply blower VFD [%] *)
arU_curr[5] := rOut_IsoZ1_ExhaustDamper_Pct; (* Zone 1 exhaust damper [%] *)
arU_curr[6] := rIn_CarouselVelocity_bph * 0.001; (* Throughput scaled [1000 bph] *)

(* --- 2.3 Online Velocity & Bethe-Bloch Penetration Depth Adaptation --- *)
(* CSDA Electron Stopping Range R_csda in PET (rho = 1.38 [g/cm3]) at E [keV] *)
(* Empirical Katz-Penfold relation: R_csda = 412 * (E_MeV)^(1.265 - 0.0954*ln(E_MeV)) / rho *)
IF arTMR_Voted[1] > 50.0 THEN
    rPhys_PenetrationDepth_um := (1.35 * arTMR_Voted[1]) - (0.00045 * arTMR_Voted[1] * arTMR_Voted[1]) - 8.5;
    IF rPhys_PenetrationDepth_um < 20.0 THEN
        rPhys_PenetrationDepth_um := 20.0;
    END_IF;
ELSE
    rPhys_PenetrationDepth_um := 0.0;
END_IF;

IF rIn_CarouselVelocity_bph > 500.0 THEN
    (* 60-station rotary pitch residence time in 150 [mm] E-beam irradiation window [ms] *)
    rPhys_DwellTimeBottle_ms := (3600000.0 / rIn_CarouselVelocity_bph);
    (* Velocity-coupled dose sensitivity adaptation in B[1,6] and B[2,6] *)
    aB_mat[1,6] := -0.0420 * (48.0 / MAX(10.0, rIn_CarouselVelocity_bph * 0.001));
    aB_mat[2,6] := -0.0380 * (48.0 / MAX(10.0, rIn_CarouselVelocity_bph * 0.001));
ELSE
    rPhys_DwellTimeBottle_ms := 0.0;
    aB_mat[1,6] := -0.0420;
    aB_mat[2,6] := -0.0380;
END_IF;

(* --- 2.4 Explicit Unrolled Output Prediction: y_hat[i] = Sum(C[i,j]*x[j]) + Sum(D[i,m]*u[m]) --- *)
arY_hat[1] := ((aC_mat[1,1] * arX_hat[1]) + (aC_mat[1,2] * arX_hat[2]) + (aC_mat[1,3] * arX_hat[3]) + (aC_mat[1,4] * arX_hat[4]) + (aC_mat[1,5] * arX_hat[5]) + (aC_mat[1,6] * arX_hat[6]) + (aC_mat[1,7] * arX_hat[7]) + (aC_mat[1,8] * arX_hat[8])) + ((aD_mat[1,1] * arU_curr[1]) + (aD_mat[1,2] * arU_curr[2]) + (aD_mat[1,3] * arU_curr[3]) + (aD_mat[1,4] * arU_curr[4]) + (aD_mat[1,5] * arU_curr[5]) + (aD_mat[1,6] * arU_curr[6]));
arY_innov[1] := arY_meas[1] - arY_hat[1];
arY_hat[2] := ((aC_mat[2,1] * arX_hat[1]) + (aC_mat[2,2] * arX_hat[2]) + (aC_mat[2,3] * arX_hat[3]) + (aC_mat[2,4] * arX_hat[4]) + (aC_mat[2,5] * arX_hat[5]) + (aC_mat[2,6] * arX_hat[6]) + (aC_mat[2,7] * arX_hat[7]) + (aC_mat[2,8] * arX_hat[8])) + ((aD_mat[2,1] * arU_curr[1]) + (aD_mat[2,2] * arU_curr[2]) + (aD_mat[2,3] * arU_curr[3]) + (aD_mat[2,4] * arU_curr[4]) + (aD_mat[2,5] * arU_curr[5]) + (aD_mat[2,6] * arU_curr[6]));
arY_innov[2] := arY_meas[2] - arY_hat[2];
arY_hat[3] := ((aC_mat[3,1] * arX_hat[1]) + (aC_mat[3,2] * arX_hat[2]) + (aC_mat[3,3] * arX_hat[3]) + (aC_mat[3,4] * arX_hat[4]) + (aC_mat[3,5] * arX_hat[5]) + (aC_mat[3,6] * arX_hat[6]) + (aC_mat[3,7] * arX_hat[7]) + (aC_mat[3,8] * arX_hat[8])) + ((aD_mat[3,1] * arU_curr[1]) + (aD_mat[3,2] * arU_curr[2]) + (aD_mat[3,3] * arU_curr[3]) + (aD_mat[3,4] * arU_curr[4]) + (aD_mat[3,5] * arU_curr[5]) + (aD_mat[3,6] * arU_curr[6]));
arY_innov[3] := arY_meas[3] - arY_hat[3];
arY_hat[4] := ((aC_mat[4,1] * arX_hat[1]) + (aC_mat[4,2] * arX_hat[2]) + (aC_mat[4,3] * arX_hat[3]) + (aC_mat[4,4] * arX_hat[4]) + (aC_mat[4,5] * arX_hat[5]) + (aC_mat[4,6] * arX_hat[6]) + (aC_mat[4,7] * arX_hat[7]) + (aC_mat[4,8] * arX_hat[8])) + ((aD_mat[4,1] * arU_curr[1]) + (aD_mat[4,2] * arU_curr[2]) + (aD_mat[4,3] * arU_curr[3]) + (aD_mat[4,4] * arU_curr[4]) + (aD_mat[4,5] * arU_curr[5]) + (aD_mat[4,6] * arU_curr[6]));
arY_innov[4] := arY_meas[4] - arY_hat[4];
arY_hat[5] := ((aC_mat[5,1] * arX_hat[1]) + (aC_mat[5,2] * arX_hat[2]) + (aC_mat[5,3] * arX_hat[3]) + (aC_mat[5,4] * arX_hat[4]) + (aC_mat[5,5] * arX_hat[5]) + (aC_mat[5,6] * arX_hat[6]) + (aC_mat[5,7] * arX_hat[7]) + (aC_mat[5,8] * arX_hat[8])) + ((aD_mat[5,1] * arU_curr[1]) + (aD_mat[5,2] * arU_curr[2]) + (aD_mat[5,3] * arU_curr[3]) + (aD_mat[5,4] * arU_curr[4]) + (aD_mat[5,5] * arU_curr[5]) + (aD_mat[5,6] * arU_curr[6]));
arY_innov[5] := arY_meas[5] - arY_hat[5];
arY_hat[6] := ((aC_mat[6,1] * arX_hat[1]) + (aC_mat[6,2] * arX_hat[2]) + (aC_mat[6,3] * arX_hat[3]) + (aC_mat[6,4] * arX_hat[4]) + (aC_mat[6,5] * arX_hat[5]) + (aC_mat[6,6] * arX_hat[6]) + (aC_mat[6,7] * arX_hat[7]) + (aC_mat[6,8] * arX_hat[8])) + ((aD_mat[6,1] * arU_curr[1]) + (aD_mat[6,2] * arU_curr[2]) + (aD_mat[6,3] * arU_curr[3]) + (aD_mat[6,4] * arU_curr[4]) + (aD_mat[6,5] * arU_curr[5]) + (aD_mat[6,6] * arU_curr[6]));
arY_innov[6] := arY_meas[6] - arY_hat[6];

(* --- 2.5 Explicit Unrolled 8x8 State-Space Propagation & Luenberger Correction --- *)
(* State x[1]: Emitter 1 Surface Dose Rate [kGy/s] *)
arX_next[1] :=
        (aA_mat[1,1] * arX_hat[1])
        + (aA_mat[1,2] * arX_hat[2])
        + (aA_mat[1,3] * arX_hat[3])
        + (aA_mat[1,4] * arX_hat[4])
        + (aA_mat[1,5] * arX_hat[5])
        + (aA_mat[1,6] * arX_hat[6])
        + (aA_mat[1,7] * arX_hat[7])
        + (aA_mat[1,8] * arX_hat[8])
        + (aB_mat[1,1] * arU_curr[1])
        + (aB_mat[1,2] * arU_curr[2])
        + (aB_mat[1,3] * arU_curr[3])
        + (aB_mat[1,4] * arU_curr[4])
        + (aB_mat[1,5] * arU_curr[5])
        + (aB_mat[1,6] * arU_curr[6])
        + (aL_obs[1,1] * arY_innov[1])
        + (aL_obs[1,2] * arY_innov[2])
        + (aL_obs[1,3] * arY_innov[3])
        + (aL_obs[1,4] * arY_innov[4])
        + (aL_obs[1,5] * arY_innov[5])
        + (aL_obs[1,6] * arY_innov[6]);

(* State x[2]: Emitter 2 Inner-Wall Dose Rate [kGy/s] *)
arX_next[2] :=
        (aA_mat[2,1] * arX_hat[1])
        + (aA_mat[2,2] * arX_hat[2])
        + (aA_mat[2,3] * arX_hat[3])
        + (aA_mat[2,4] * arX_hat[4])
        + (aA_mat[2,5] * arX_hat[5])
        + (aA_mat[2,6] * arX_hat[6])
        + (aA_mat[2,7] * arX_hat[7])
        + (aA_mat[2,8] * arX_hat[8])
        + (aB_mat[2,1] * arU_curr[1])
        + (aB_mat[2,2] * arU_curr[2])
        + (aB_mat[2,3] * arU_curr[3])
        + (aB_mat[2,4] * arU_curr[4])
        + (aB_mat[2,5] * arU_curr[5])
        + (aB_mat[2,6] * arU_curr[6])
        + (aL_obs[2,1] * arY_innov[1])
        + (aL_obs[2,2] * arY_innov[2])
        + (aL_obs[2,3] * arY_innov[3])
        + (aL_obs[2,4] * arY_innov[4])
        + (aL_obs[2,5] * arY_innov[5])
        + (aL_obs[2,6] * arY_innov[6]);

(* State x[3]: Emitter 1 Titanium Window Temp [deg C] *)
arX_next[3] :=
        (aA_mat[3,1] * arX_hat[1])
        + (aA_mat[3,2] * arX_hat[2])
        + (aA_mat[3,3] * arX_hat[3])
        + (aA_mat[3,4] * arX_hat[4])
        + (aA_mat[3,5] * arX_hat[5])
        + (aA_mat[3,6] * arX_hat[6])
        + (aA_mat[3,7] * arX_hat[7])
        + (aA_mat[3,8] * arX_hat[8])
        + (aB_mat[3,1] * arU_curr[1])
        + (aB_mat[3,2] * arU_curr[2])
        + (aB_mat[3,3] * arU_curr[3])
        + (aB_mat[3,4] * arU_curr[4])
        + (aB_mat[3,5] * arU_curr[5])
        + (aB_mat[3,6] * arU_curr[6])
        + (aL_obs[3,1] * arY_innov[1])
        + (aL_obs[3,2] * arY_innov[2])
        + (aL_obs[3,3] * arY_innov[3])
        + (aL_obs[3,4] * arY_innov[4])
        + (aL_obs[3,5] * arY_innov[5])
        + (aL_obs[3,6] * arY_innov[6]);

(* State x[4]: Emitter 2 Titanium Window Temp [deg C] *)
arX_next[4] :=
        (aA_mat[4,1] * arX_hat[1])
        + (aA_mat[4,2] * arX_hat[2])
        + (aA_mat[4,3] * arX_hat[3])
        + (aA_mat[4,4] * arX_hat[4])
        + (aA_mat[4,5] * arX_hat[5])
        + (aA_mat[4,6] * arX_hat[6])
        + (aA_mat[4,7] * arX_hat[7])
        + (aA_mat[4,8] * arX_hat[8])
        + (aB_mat[4,1] * arU_curr[1])
        + (aB_mat[4,2] * arU_curr[2])
        + (aB_mat[4,3] * arU_curr[3])
        + (aB_mat[4,4] * arU_curr[4])
        + (aB_mat[4,5] * arU_curr[5])
        + (aB_mat[4,6] * arU_curr[6])
        + (aL_obs[4,1] * arY_innov[1])
        + (aL_obs[4,2] * arY_innov[2])
        + (aL_obs[4,3] * arY_innov[3])
        + (aL_obs[4,4] * arY_innov[4])
        + (aL_obs[4,5] * arY_innov[5])
        + (aL_obs[4,6] * arY_innov[6]);

(* State x[5]: Isolator Zone 1 Overpressure [Pa] *)
arX_next[5] :=
        (aA_mat[5,1] * arX_hat[1])
        + (aA_mat[5,2] * arX_hat[2])
        + (aA_mat[5,3] * arX_hat[3])
        + (aA_mat[5,4] * arX_hat[4])
        + (aA_mat[5,5] * arX_hat[5])
        + (aA_mat[5,6] * arX_hat[6])
        + (aA_mat[5,7] * arX_hat[7])
        + (aA_mat[5,8] * arX_hat[8])
        + (aB_mat[5,1] * arU_curr[1])
        + (aB_mat[5,2] * arU_curr[2])
        + (aB_mat[5,3] * arU_curr[3])
        + (aB_mat[5,4] * arU_curr[4])
        + (aB_mat[5,5] * arU_curr[5])
        + (aB_mat[5,6] * arU_curr[6])
        + (aL_obs[5,1] * arY_innov[1])
        + (aL_obs[5,2] * arY_innov[2])
        + (aL_obs[5,3] * arY_innov[3])
        + (aL_obs[5,4] * arY_innov[4])
        + (aL_obs[5,5] * arY_innov[5])
        + (aL_obs[5,6] * arY_innov[6]);

(* State x[6]: Isolator Zone 2 Rinse Overpressure [Pa] *)
arX_next[6] :=
        (aA_mat[6,1] * arX_hat[1])
        + (aA_mat[6,2] * arX_hat[2])
        + (aA_mat[6,3] * arX_hat[3])
        + (aA_mat[6,4] * arX_hat[4])
        + (aA_mat[6,5] * arX_hat[5])
        + (aA_mat[6,6] * arX_hat[6])
        + (aA_mat[6,7] * arX_hat[7])
        + (aA_mat[6,8] * arX_hat[8])
        + (aB_mat[6,1] * arU_curr[1])
        + (aB_mat[6,2] * arU_curr[2])
        + (aB_mat[6,3] * arU_curr[3])
        + (aB_mat[6,4] * arU_curr[4])
        + (aB_mat[6,5] * arU_curr[5])
        + (aB_mat[6,6] * arU_curr[6])
        + (aL_obs[6,1] * arY_innov[1])
        + (aL_obs[6,2] * arY_innov[2])
        + (aL_obs[6,3] * arY_innov[3])
        + (aL_obs[6,4] * arY_innov[4])
        + (aL_obs[6,5] * arY_innov[5])
        + (aL_obs[6,6] * arY_innov[6]);

(* State x[7]: Radiolytic Ozone Off-Gas Concentration [ppm] *)
arX_next[7] :=
        (aA_mat[7,1] * arX_hat[1])
        + (aA_mat[7,2] * arX_hat[2])
        + (aA_mat[7,3] * arX_hat[3])
        + (aA_mat[7,4] * arX_hat[4])
        + (aA_mat[7,5] * arX_hat[5])
        + (aA_mat[7,6] * arX_hat[6])
        + (aA_mat[7,7] * arX_hat[7])
        + (aA_mat[7,8] * arX_hat[8])
        + (aB_mat[7,1] * arU_curr[1])
        + (aB_mat[7,2] * arU_curr[2])
        + (aB_mat[7,3] * arU_curr[3])
        + (aB_mat[7,4] * arU_curr[4])
        + (aB_mat[7,5] * arU_curr[5])
        + (aB_mat[7,6] * arU_curr[6])
        + (aL_obs[7,1] * arY_innov[1])
        + (aL_obs[7,2] * arY_innov[2])
        + (aL_obs[7,3] * arY_innov[3])
        + (aL_obs[7,4] * arY_innov[4])
        + (aL_obs[7,5] * arY_innov[5])
        + (aL_obs[7,6] * arY_innov[6]);

(* State x[8]: Cumulative Bacillus pumilus Sterility Log Reduction [log10] *)
arX_next[8] :=
        (aA_mat[8,1] * arX_hat[1])
        + (aA_mat[8,2] * arX_hat[2])
        + (aA_mat[8,3] * arX_hat[3])
        + (aA_mat[8,4] * arX_hat[4])
        + (aA_mat[8,5] * arX_hat[5])
        + (aA_mat[8,6] * arX_hat[6])
        + (aA_mat[8,7] * arX_hat[7])
        + (aA_mat[8,8] * arX_hat[8])
        + (aB_mat[8,1] * arU_curr[1])
        + (aB_mat[8,2] * arU_curr[2])
        + (aB_mat[8,3] * arU_curr[3])
        + (aB_mat[8,4] * arU_curr[4])
        + (aB_mat[8,5] * arU_curr[5])
        + (aB_mat[8,6] * arU_curr[6])
        + (aL_obs[8,1] * arY_innov[1])
        + (aL_obs[8,2] * arY_innov[2])
        + (aL_obs[8,3] * arY_innov[3])
        + (aL_obs[8,4] * arY_innov[4])
        + (aL_obs[8,5] * arY_innov[5])
        + (aL_obs[8,6] * arY_innov[6]);

(* --- 2.6 Physical Non-Negativity & Thermodynamic State Bounds --- *)
IF arX_next[1] < 0.00 THEN
    arX_hat[1] := 0.00; (* Lower physical bound: Emitter 1 Surface Dose Rate [kGy/s] *)
ELSIF arX_next[1] > 80.00 THEN
    arX_hat[1] := 80.00; (* Upper physical bound: Emitter 1 Surface Dose Rate [kGy/s] *)
ELSE
    arX_hat[1] := arX_next[1];
END_IF;
IF arX_next[2] < 0.00 THEN
    arX_hat[2] := 0.00; (* Lower physical bound: Emitter 2 Inner-Wall Dose Rate [kGy/s] *)
ELSIF arX_next[2] > 80.00 THEN
    arX_hat[2] := 80.00; (* Upper physical bound: Emitter 2 Inner-Wall Dose Rate [kGy/s] *)
ELSE
    arX_hat[2] := arX_next[2];
END_IF;
IF arX_next[3] < 10.00 THEN
    arX_hat[3] := 10.00; (* Lower physical bound: Emitter 1 Ti Window Temp [deg C] *)
ELSIF arX_next[3] > 220.00 THEN
    arX_hat[3] := 220.00; (* Upper physical bound: Emitter 1 Ti Window Temp [deg C] *)
ELSE
    arX_hat[3] := arX_next[3];
END_IF;
IF arX_next[4] < 10.00 THEN
    arX_hat[4] := 10.00; (* Lower physical bound: Emitter 2 Ti Window Temp [deg C] *)
ELSIF arX_next[4] > 220.00 THEN
    arX_hat[4] := 220.00; (* Upper physical bound: Emitter 2 Ti Window Temp [deg C] *)
ELSE
    arX_hat[4] := arX_next[4];
END_IF;
IF arX_next[5] < -20.00 THEN
    arX_hat[5] := -20.00; (* Lower physical bound: Isolator Zone 1 dP [Pa] *)
ELSIF arX_next[5] > 200.00 THEN
    arX_hat[5] := 200.00; (* Upper physical bound: Isolator Zone 1 dP [Pa] *)
ELSE
    arX_hat[5] := arX_next[5];
END_IF;
IF arX_next[6] < -20.00 THEN
    arX_hat[6] := -20.00; (* Lower physical bound: Isolator Zone 2 dP [Pa] *)
ELSIF arX_next[6] > 200.00 THEN
    arX_hat[6] := 200.00; (* Upper physical bound: Isolator Zone 2 dP [Pa] *)
ELSE
    arX_hat[6] := arX_next[6];
END_IF;
IF arX_next[7] < 0.00 THEN
    arX_hat[7] := 0.00; (* Lower physical bound: Ozone Concentration [ppm] *)
ELSIF arX_next[7] > 500.00 THEN
    arX_hat[7] := 500.00; (* Upper physical bound: Ozone Concentration [ppm] *)
ELSE
    arX_hat[7] := arX_next[7];
END_IF;
IF arX_next[8] < 0.00 THEN
    arX_hat[8] := 0.00; (* Lower physical bound: Log10 Sterility Reduction [log10] *)
ELSIF arX_next[8] > 12.00 THEN
    arX_hat[8] := 12.00; (* Upper physical bound: Log10 Sterility Reduction [log10] *)
ELSE
    arX_hat[8] := arX_next[8];
END_IF;

(* --- 2.7 Derived First-Principles Dosimetry & Isolator Cascade Margins --- *)
(* Surface Dose = Integrated beam flux weighted by HV stopping efficiency and dwell time *)
IF (rIn_CarouselVelocity_bph > 1000.0) AND bOut_Emit1_HV_Enable THEN
    rOut_Est_SurfaceDose_kGy := (0.72 * arX_hat[1]) + (0.28 * arTMR_Voted[7]) + (0.015 * (arTMR_Voted[1] - 180.0));
ELSE
    rOut_Est_SurfaceDose_kGy := 0.0;
END_IF;

IF (rIn_CarouselVelocity_bph > 1000.0) AND bOut_Emit2_HV_Enable THEN
    (* Inner bottle neck/shoulder receives Emitter 2 lance flux attenuated by air gap *)
    rOut_Est_InnerWallDose_kGy := (0.68 * arX_hat[2]) + (0.22 * arTMR_Voted[7]) - (0.008 * MAX(0.0, rIn_PET_WallThickness_um - 320.0));
ELSE
    rOut_Est_InnerWallDose_kGy := 0.0;
END_IF;

rOut_Est_PenetrationDepth_um := rPhys_PenetrationDepth_um;
rOut_Est_LogReduction_SLR := arX_hat[8];
rOut_Est_IsolatorCascade_Pa := MIN(MIN(arX_hat[5], arX_hat[6]), MIN(rIn_IsoZ3_TransferDP_Pa, rIn_IsoZ4_FillerIntfDP_Pa));

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 UNROLLED PGD SOLVER)        *)
(* Objective: min Sum_{k=1..8} (e_k^T Q e_k + du_k^T R du_k + Slew) + e_8^T P e_8 *)
(* ============================================================================ *)

(* --- 3.1 Dynamic Reference Trajectory Adaptation from Recipe & Throughput --- *)
arX_ref[1] := MAX(18.0, MIN(32.0, rIn_DoseTarget_kGy));              (* Target surface dose rate [kGy/s] *)
arX_ref[2] := MAX(16.0, MIN(28.0, rIn_DoseTarget_kGy * 0.88));       (* Target inner-wall dose [kGy/s] *)
arX_ref[3] := 58.0;                                                   (* Optimal Ti window temp Emitter 1 [deg C] *)
arX_ref[4] := 60.0;                                                   (* Optimal Ti window temp Emitter 2 [deg C] *)
arX_ref[5] := 58.0;                                                   (* Target Zone 1 overpressure [Pa] *)
arX_ref[6] := 52.0;                                                   (* Target Zone 2 overpressure [Pa] *)
arX_ref[7] := 12.0;                                                   (* Target ozone sweep baseline [ppm] *)
arX_ref[8] := 6.5;                                                    (* FDA >6-log sterility target [log10] *)

arU_ref[1] := MAX(5.0, MIN(28.0, rIn_DoseTarget_kGy * 0.82 * (rIn_TargetThroughput_bph / 48000.0)));
arU_ref[2] := MAX(4.0, MIN(24.0, rIn_DoseTarget_kGy * 0.68 * (rIn_TargetThroughput_bph / 48000.0)));
arU_ref[3] := 55.0;
arU_ref[4] := 68.0;
arU_ref[5] := 42.0;
arU_ref[6] := MAX(0.0, MIN(52.0, rIn_TargetThroughput_bph * 0.001));

(* --- 3.2 Receding-Horizon Warm-Start Shift (u_seq[k] <- u_seq[k+1]) --- *)
aU_seq[1,1] := aU_seq[2,1];
aU_seq[1,2] := aU_seq[2,2];
aU_seq[1,3] := aU_seq[2,3];
aU_seq[1,4] := aU_seq[2,4];
aU_seq[1,5] := aU_seq[2,5];
aU_seq[1,6] := aU_seq[2,6];
aU_seq[2,1] := aU_seq[3,1];
aU_seq[2,2] := aU_seq[3,2];
aU_seq[2,3] := aU_seq[3,3];
aU_seq[2,4] := aU_seq[3,4];
aU_seq[2,5] := aU_seq[3,5];
aU_seq[2,6] := aU_seq[3,6];
aU_seq[3,1] := aU_seq[4,1];
aU_seq[3,2] := aU_seq[4,2];
aU_seq[3,3] := aU_seq[4,3];
aU_seq[3,4] := aU_seq[4,4];
aU_seq[3,5] := aU_seq[4,5];
aU_seq[3,6] := aU_seq[4,6];
aU_seq[4,1] := aU_seq[5,1];
aU_seq[4,2] := aU_seq[5,2];
aU_seq[4,3] := aU_seq[5,3];
aU_seq[4,4] := aU_seq[5,4];
aU_seq[4,5] := aU_seq[5,5];
aU_seq[4,6] := aU_seq[5,6];
aU_seq[5,1] := aU_seq[6,1];
aU_seq[5,2] := aU_seq[6,2];
aU_seq[5,3] := aU_seq[6,3];
aU_seq[5,4] := aU_seq[6,4];
aU_seq[5,5] := aU_seq[6,5];
aU_seq[5,6] := aU_seq[6,6];
aU_seq[6,1] := aU_seq[7,1];
aU_seq[6,2] := aU_seq[7,2];
aU_seq[6,3] := aU_seq[7,3];
aU_seq[6,4] := aU_seq[7,4];
aU_seq[6,5] := aU_seq[7,5];
aU_seq[6,6] := aU_seq[7,6];
aU_seq[7,1] := aU_seq[8,1];
aU_seq[7,2] := aU_seq[8,2];
aU_seq[7,3] := aU_seq[8,3];
aU_seq[7,4] := aU_seq[8,4];
aU_seq[7,5] := aU_seq[8,5];
aU_seq[7,6] := aU_seq[8,6];
aU_seq[8,1] := arU_ref[1];
aU_seq[8,2] := arU_ref[2];
aU_seq[8,3] := arU_ref[3];
aU_seq[8,4] := arU_ref[4];
aU_seq[8,5] := arU_ref[5];
aU_seq[8,6] := arU_ref[6];

IF iState_PackML <> cPACKML_EXECUTE THEN
    (* Hold MPC input sequence anchored to current physical actuators when not in EXECUTE *)
    aU_seq[1,1] := arU_curr[1];
    aU_seq[1,2] := arU_curr[2];
    aU_seq[1,3] := arU_curr[3];
    aU_seq[1,4] := arU_curr[4];
    aU_seq[1,5] := arU_curr[5];
    aU_seq[1,6] := arU_curr[6];
    aU_seq[2,1] := arU_curr[1];
    aU_seq[2,2] := arU_curr[2];
    aU_seq[2,3] := arU_curr[3];
    aU_seq[2,4] := arU_curr[4];
    aU_seq[2,5] := arU_curr[5];
    aU_seq[2,6] := arU_curr[6];
    aU_seq[3,1] := arU_curr[1];
    aU_seq[3,2] := arU_curr[2];
    aU_seq[3,3] := arU_curr[3];
    aU_seq[3,4] := arU_curr[4];
    aU_seq[3,5] := arU_curr[5];
    aU_seq[3,6] := arU_curr[6];
    aU_seq[4,1] := arU_curr[1];
    aU_seq[4,2] := arU_curr[2];
    aU_seq[4,3] := arU_curr[3];
    aU_seq[4,4] := arU_curr[4];
    aU_seq[4,5] := arU_curr[5];
    aU_seq[4,6] := arU_curr[6];
    aU_seq[5,1] := arU_curr[1];
    aU_seq[5,2] := arU_curr[2];
    aU_seq[5,3] := arU_curr[3];
    aU_seq[5,4] := arU_curr[4];
    aU_seq[5,5] := arU_curr[5];
    aU_seq[5,6] := arU_curr[6];
    aU_seq[6,1] := arU_curr[1];
    aU_seq[6,2] := arU_curr[2];
    aU_seq[6,3] := arU_curr[3];
    aU_seq[6,4] := arU_curr[4];
    aU_seq[6,5] := arU_curr[5];
    aU_seq[6,6] := arU_curr[6];
    aU_seq[7,1] := arU_curr[1];
    aU_seq[7,2] := arU_curr[2];
    aU_seq[7,3] := arU_curr[3];
    aU_seq[7,4] := arU_curr[4];
    aU_seq[7,5] := arU_curr[5];
    aU_seq[7,6] := arU_curr[6];
    aU_seq[8,1] := arU_curr[1];
    aU_seq[8,2] := arU_curr[2];
    aU_seq[8,3] := arU_curr[3];
    aU_seq[8,4] := arU_curr[4];
    aU_seq[8,5] := arU_curr[5];
    aU_seq[8,6] := arU_curr[6];
END_IF;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS #1 (UNROLLED HORIZON N=8)       *)
(* ======================================================================== *)
(* --- Pass 1.A: Unrolled Forward Prediction Rollout k = 1..8 --- *)
(* Horizon Step k = 1 *)
aX_pred[1,1] := ((aA_mat[1,1] * arX_hat[1]) + (aA_mat[1,2] * arX_hat[2]) + (aA_mat[1,3] * arX_hat[3]) + (aA_mat[1,4] * arX_hat[4]) + (aA_mat[1,5] * arX_hat[5]) + (aA_mat[1,6] * arX_hat[6]) + (aA_mat[1,7] * arX_hat[7]) + (aA_mat[1,8] * arX_hat[8])) + ((aB_mat[1,1] * aU_seq[1,1]) + (aB_mat[1,2] * aU_seq[1,2]) + (aB_mat[1,3] * aU_seq[1,3]) + (aB_mat[1,4] * aU_seq[1,4]) + (aB_mat[1,5] * aU_seq[1,5]) + (aB_mat[1,6] * aU_seq[1,6]));
aE_pred[1,1] := aX_pred[1,1] - arX_ref[1];
aX_pred[1,2] := ((aA_mat[2,1] * arX_hat[1]) + (aA_mat[2,2] * arX_hat[2]) + (aA_mat[2,3] * arX_hat[3]) + (aA_mat[2,4] * arX_hat[4]) + (aA_mat[2,5] * arX_hat[5]) + (aA_mat[2,6] * arX_hat[6]) + (aA_mat[2,7] * arX_hat[7]) + (aA_mat[2,8] * arX_hat[8])) + ((aB_mat[2,1] * aU_seq[1,1]) + (aB_mat[2,2] * aU_seq[1,2]) + (aB_mat[2,3] * aU_seq[1,3]) + (aB_mat[2,4] * aU_seq[1,4]) + (aB_mat[2,5] * aU_seq[1,5]) + (aB_mat[2,6] * aU_seq[1,6]));
aE_pred[1,2] := aX_pred[1,2] - arX_ref[2];
aX_pred[1,3] := ((aA_mat[3,1] * arX_hat[1]) + (aA_mat[3,2] * arX_hat[2]) + (aA_mat[3,3] * arX_hat[3]) + (aA_mat[3,4] * arX_hat[4]) + (aA_mat[3,5] * arX_hat[5]) + (aA_mat[3,6] * arX_hat[6]) + (aA_mat[3,7] * arX_hat[7]) + (aA_mat[3,8] * arX_hat[8])) + ((aB_mat[3,1] * aU_seq[1,1]) + (aB_mat[3,2] * aU_seq[1,2]) + (aB_mat[3,3] * aU_seq[1,3]) + (aB_mat[3,4] * aU_seq[1,4]) + (aB_mat[3,5] * aU_seq[1,5]) + (aB_mat[3,6] * aU_seq[1,6]));
aE_pred[1,3] := aX_pred[1,3] - arX_ref[3];
aX_pred[1,4] := ((aA_mat[4,1] * arX_hat[1]) + (aA_mat[4,2] * arX_hat[2]) + (aA_mat[4,3] * arX_hat[3]) + (aA_mat[4,4] * arX_hat[4]) + (aA_mat[4,5] * arX_hat[5]) + (aA_mat[4,6] * arX_hat[6]) + (aA_mat[4,7] * arX_hat[7]) + (aA_mat[4,8] * arX_hat[8])) + ((aB_mat[4,1] * aU_seq[1,1]) + (aB_mat[4,2] * aU_seq[1,2]) + (aB_mat[4,3] * aU_seq[1,3]) + (aB_mat[4,4] * aU_seq[1,4]) + (aB_mat[4,5] * aU_seq[1,5]) + (aB_mat[4,6] * aU_seq[1,6]));
aE_pred[1,4] := aX_pred[1,4] - arX_ref[4];
aX_pred[1,5] := ((aA_mat[5,1] * arX_hat[1]) + (aA_mat[5,2] * arX_hat[2]) + (aA_mat[5,3] * arX_hat[3]) + (aA_mat[5,4] * arX_hat[4]) + (aA_mat[5,5] * arX_hat[5]) + (aA_mat[5,6] * arX_hat[6]) + (aA_mat[5,7] * arX_hat[7]) + (aA_mat[5,8] * arX_hat[8])) + ((aB_mat[5,1] * aU_seq[1,1]) + (aB_mat[5,2] * aU_seq[1,2]) + (aB_mat[5,3] * aU_seq[1,3]) + (aB_mat[5,4] * aU_seq[1,4]) + (aB_mat[5,5] * aU_seq[1,5]) + (aB_mat[5,6] * aU_seq[1,6]));
aE_pred[1,5] := aX_pred[1,5] - arX_ref[5];
aX_pred[1,6] := ((aA_mat[6,1] * arX_hat[1]) + (aA_mat[6,2] * arX_hat[2]) + (aA_mat[6,3] * arX_hat[3]) + (aA_mat[6,4] * arX_hat[4]) + (aA_mat[6,5] * arX_hat[5]) + (aA_mat[6,6] * arX_hat[6]) + (aA_mat[6,7] * arX_hat[7]) + (aA_mat[6,8] * arX_hat[8])) + ((aB_mat[6,1] * aU_seq[1,1]) + (aB_mat[6,2] * aU_seq[1,2]) + (aB_mat[6,3] * aU_seq[1,3]) + (aB_mat[6,4] * aU_seq[1,4]) + (aB_mat[6,5] * aU_seq[1,5]) + (aB_mat[6,6] * aU_seq[1,6]));
aE_pred[1,6] := aX_pred[1,6] - arX_ref[6];
aX_pred[1,7] := ((aA_mat[7,1] * arX_hat[1]) + (aA_mat[7,2] * arX_hat[2]) + (aA_mat[7,3] * arX_hat[3]) + (aA_mat[7,4] * arX_hat[4]) + (aA_mat[7,5] * arX_hat[5]) + (aA_mat[7,6] * arX_hat[6]) + (aA_mat[7,7] * arX_hat[7]) + (aA_mat[7,8] * arX_hat[8])) + ((aB_mat[7,1] * aU_seq[1,1]) + (aB_mat[7,2] * aU_seq[1,2]) + (aB_mat[7,3] * aU_seq[1,3]) + (aB_mat[7,4] * aU_seq[1,4]) + (aB_mat[7,5] * aU_seq[1,5]) + (aB_mat[7,6] * aU_seq[1,6]));
aE_pred[1,7] := aX_pred[1,7] - arX_ref[7];
aX_pred[1,8] := ((aA_mat[8,1] * arX_hat[1]) + (aA_mat[8,2] * arX_hat[2]) + (aA_mat[8,3] * arX_hat[3]) + (aA_mat[8,4] * arX_hat[4]) + (aA_mat[8,5] * arX_hat[5]) + (aA_mat[8,6] * arX_hat[6]) + (aA_mat[8,7] * arX_hat[7]) + (aA_mat[8,8] * arX_hat[8])) + ((aB_mat[8,1] * aU_seq[1,1]) + (aB_mat[8,2] * aU_seq[1,2]) + (aB_mat[8,3] * aU_seq[1,3]) + (aB_mat[8,4] * aU_seq[1,4]) + (aB_mat[8,5] * aU_seq[1,5]) + (aB_mat[8,6] * aU_seq[1,6]));
aE_pred[1,8] := aX_pred[1,8] - arX_ref[8];

(* Horizon Step k = 2 *)
aX_pred[2,1] := ((aA_mat[1,1] * aX_pred[1,1]) + (aA_mat[1,2] * aX_pred[1,2]) + (aA_mat[1,3] * aX_pred[1,3]) + (aA_mat[1,4] * aX_pred[1,4]) + (aA_mat[1,5] * aX_pred[1,5]) + (aA_mat[1,6] * aX_pred[1,6]) + (aA_mat[1,7] * aX_pred[1,7]) + (aA_mat[1,8] * aX_pred[1,8])) + ((aB_mat[1,1] * aU_seq[2,1]) + (aB_mat[1,2] * aU_seq[2,2]) + (aB_mat[1,3] * aU_seq[2,3]) + (aB_mat[1,4] * aU_seq[2,4]) + (aB_mat[1,5] * aU_seq[2,5]) + (aB_mat[1,6] * aU_seq[2,6]));
aE_pred[2,1] := aX_pred[2,1] - arX_ref[1];
aX_pred[2,2] := ((aA_mat[2,1] * aX_pred[1,1]) + (aA_mat[2,2] * aX_pred[1,2]) + (aA_mat[2,3] * aX_pred[1,3]) + (aA_mat[2,4] * aX_pred[1,4]) + (aA_mat[2,5] * aX_pred[1,5]) + (aA_mat[2,6] * aX_pred[1,6]) + (aA_mat[2,7] * aX_pred[1,7]) + (aA_mat[2,8] * aX_pred[1,8])) + ((aB_mat[2,1] * aU_seq[2,1]) + (aB_mat[2,2] * aU_seq[2,2]) + (aB_mat[2,3] * aU_seq[2,3]) + (aB_mat[2,4] * aU_seq[2,4]) + (aB_mat[2,5] * aU_seq[2,5]) + (aB_mat[2,6] * aU_seq[2,6]));
aE_pred[2,2] := aX_pred[2,2] - arX_ref[2];
aX_pred[2,3] := ((aA_mat[3,1] * aX_pred[1,1]) + (aA_mat[3,2] * aX_pred[1,2]) + (aA_mat[3,3] * aX_pred[1,3]) + (aA_mat[3,4] * aX_pred[1,4]) + (aA_mat[3,5] * aX_pred[1,5]) + (aA_mat[3,6] * aX_pred[1,6]) + (aA_mat[3,7] * aX_pred[1,7]) + (aA_mat[3,8] * aX_pred[1,8])) + ((aB_mat[3,1] * aU_seq[2,1]) + (aB_mat[3,2] * aU_seq[2,2]) + (aB_mat[3,3] * aU_seq[2,3]) + (aB_mat[3,4] * aU_seq[2,4]) + (aB_mat[3,5] * aU_seq[2,5]) + (aB_mat[3,6] * aU_seq[2,6]));
aE_pred[2,3] := aX_pred[2,3] - arX_ref[3];
aX_pred[2,4] := ((aA_mat[4,1] * aX_pred[1,1]) + (aA_mat[4,2] * aX_pred[1,2]) + (aA_mat[4,3] * aX_pred[1,3]) + (aA_mat[4,4] * aX_pred[1,4]) + (aA_mat[4,5] * aX_pred[1,5]) + (aA_mat[4,6] * aX_pred[1,6]) + (aA_mat[4,7] * aX_pred[1,7]) + (aA_mat[4,8] * aX_pred[1,8])) + ((aB_mat[4,1] * aU_seq[2,1]) + (aB_mat[4,2] * aU_seq[2,2]) + (aB_mat[4,3] * aU_seq[2,3]) + (aB_mat[4,4] * aU_seq[2,4]) + (aB_mat[4,5] * aU_seq[2,5]) + (aB_mat[4,6] * aU_seq[2,6]));
aE_pred[2,4] := aX_pred[2,4] - arX_ref[4];
aX_pred[2,5] := ((aA_mat[5,1] * aX_pred[1,1]) + (aA_mat[5,2] * aX_pred[1,2]) + (aA_mat[5,3] * aX_pred[1,3]) + (aA_mat[5,4] * aX_pred[1,4]) + (aA_mat[5,5] * aX_pred[1,5]) + (aA_mat[5,6] * aX_pred[1,6]) + (aA_mat[5,7] * aX_pred[1,7]) + (aA_mat[5,8] * aX_pred[1,8])) + ((aB_mat[5,1] * aU_seq[2,1]) + (aB_mat[5,2] * aU_seq[2,2]) + (aB_mat[5,3] * aU_seq[2,3]) + (aB_mat[5,4] * aU_seq[2,4]) + (aB_mat[5,5] * aU_seq[2,5]) + (aB_mat[5,6] * aU_seq[2,6]));
aE_pred[2,5] := aX_pred[2,5] - arX_ref[5];
aX_pred[2,6] := ((aA_mat[6,1] * aX_pred[1,1]) + (aA_mat[6,2] * aX_pred[1,2]) + (aA_mat[6,3] * aX_pred[1,3]) + (aA_mat[6,4] * aX_pred[1,4]) + (aA_mat[6,5] * aX_pred[1,5]) + (aA_mat[6,6] * aX_pred[1,6]) + (aA_mat[6,7] * aX_pred[1,7]) + (aA_mat[6,8] * aX_pred[1,8])) + ((aB_mat[6,1] * aU_seq[2,1]) + (aB_mat[6,2] * aU_seq[2,2]) + (aB_mat[6,3] * aU_seq[2,3]) + (aB_mat[6,4] * aU_seq[2,4]) + (aB_mat[6,5] * aU_seq[2,5]) + (aB_mat[6,6] * aU_seq[2,6]));
aE_pred[2,6] := aX_pred[2,6] - arX_ref[6];
aX_pred[2,7] := ((aA_mat[7,1] * aX_pred[1,1]) + (aA_mat[7,2] * aX_pred[1,2]) + (aA_mat[7,3] * aX_pred[1,3]) + (aA_mat[7,4] * aX_pred[1,4]) + (aA_mat[7,5] * aX_pred[1,5]) + (aA_mat[7,6] * aX_pred[1,6]) + (aA_mat[7,7] * aX_pred[1,7]) + (aA_mat[7,8] * aX_pred[1,8])) + ((aB_mat[7,1] * aU_seq[2,1]) + (aB_mat[7,2] * aU_seq[2,2]) + (aB_mat[7,3] * aU_seq[2,3]) + (aB_mat[7,4] * aU_seq[2,4]) + (aB_mat[7,5] * aU_seq[2,5]) + (aB_mat[7,6] * aU_seq[2,6]));
aE_pred[2,7] := aX_pred[2,7] - arX_ref[7];
aX_pred[2,8] := ((aA_mat[8,1] * aX_pred[1,1]) + (aA_mat[8,2] * aX_pred[1,2]) + (aA_mat[8,3] * aX_pred[1,3]) + (aA_mat[8,4] * aX_pred[1,4]) + (aA_mat[8,5] * aX_pred[1,5]) + (aA_mat[8,6] * aX_pred[1,6]) + (aA_mat[8,7] * aX_pred[1,7]) + (aA_mat[8,8] * aX_pred[1,8])) + ((aB_mat[8,1] * aU_seq[2,1]) + (aB_mat[8,2] * aU_seq[2,2]) + (aB_mat[8,3] * aU_seq[2,3]) + (aB_mat[8,4] * aU_seq[2,4]) + (aB_mat[8,5] * aU_seq[2,5]) + (aB_mat[8,6] * aU_seq[2,6]));
aE_pred[2,8] := aX_pred[2,8] - arX_ref[8];

(* Horizon Step k = 3 *)
aX_pred[3,1] := ((aA_mat[1,1] * aX_pred[2,1]) + (aA_mat[1,2] * aX_pred[2,2]) + (aA_mat[1,3] * aX_pred[2,3]) + (aA_mat[1,4] * aX_pred[2,4]) + (aA_mat[1,5] * aX_pred[2,5]) + (aA_mat[1,6] * aX_pred[2,6]) + (aA_mat[1,7] * aX_pred[2,7]) + (aA_mat[1,8] * aX_pred[2,8])) + ((aB_mat[1,1] * aU_seq[3,1]) + (aB_mat[1,2] * aU_seq[3,2]) + (aB_mat[1,3] * aU_seq[3,3]) + (aB_mat[1,4] * aU_seq[3,4]) + (aB_mat[1,5] * aU_seq[3,5]) + (aB_mat[1,6] * aU_seq[3,6]));
aE_pred[3,1] := aX_pred[3,1] - arX_ref[1];
aX_pred[3,2] := ((aA_mat[2,1] * aX_pred[2,1]) + (aA_mat[2,2] * aX_pred[2,2]) + (aA_mat[2,3] * aX_pred[2,3]) + (aA_mat[2,4] * aX_pred[2,4]) + (aA_mat[2,5] * aX_pred[2,5]) + (aA_mat[2,6] * aX_pred[2,6]) + (aA_mat[2,7] * aX_pred[2,7]) + (aA_mat[2,8] * aX_pred[2,8])) + ((aB_mat[2,1] * aU_seq[3,1]) + (aB_mat[2,2] * aU_seq[3,2]) + (aB_mat[2,3] * aU_seq[3,3]) + (aB_mat[2,4] * aU_seq[3,4]) + (aB_mat[2,5] * aU_seq[3,5]) + (aB_mat[2,6] * aU_seq[3,6]));
aE_pred[3,2] := aX_pred[3,2] - arX_ref[2];
aX_pred[3,3] := ((aA_mat[3,1] * aX_pred[2,1]) + (aA_mat[3,2] * aX_pred[2,2]) + (aA_mat[3,3] * aX_pred[2,3]) + (aA_mat[3,4] * aX_pred[2,4]) + (aA_mat[3,5] * aX_pred[2,5]) + (aA_mat[3,6] * aX_pred[2,6]) + (aA_mat[3,7] * aX_pred[2,7]) + (aA_mat[3,8] * aX_pred[2,8])) + ((aB_mat[3,1] * aU_seq[3,1]) + (aB_mat[3,2] * aU_seq[3,2]) + (aB_mat[3,3] * aU_seq[3,3]) + (aB_mat[3,4] * aU_seq[3,4]) + (aB_mat[3,5] * aU_seq[3,5]) + (aB_mat[3,6] * aU_seq[3,6]));
aE_pred[3,3] := aX_pred[3,3] - arX_ref[3];
aX_pred[3,4] := ((aA_mat[4,1] * aX_pred[2,1]) + (aA_mat[4,2] * aX_pred[2,2]) + (aA_mat[4,3] * aX_pred[2,3]) + (aA_mat[4,4] * aX_pred[2,4]) + (aA_mat[4,5] * aX_pred[2,5]) + (aA_mat[4,6] * aX_pred[2,6]) + (aA_mat[4,7] * aX_pred[2,7]) + (aA_mat[4,8] * aX_pred[2,8])) + ((aB_mat[4,1] * aU_seq[3,1]) + (aB_mat[4,2] * aU_seq[3,2]) + (aB_mat[4,3] * aU_seq[3,3]) + (aB_mat[4,4] * aU_seq[3,4]) + (aB_mat[4,5] * aU_seq[3,5]) + (aB_mat[4,6] * aU_seq[3,6]));
aE_pred[3,4] := aX_pred[3,4] - arX_ref[4];
aX_pred[3,5] := ((aA_mat[5,1] * aX_pred[2,1]) + (aA_mat[5,2] * aX_pred[2,2]) + (aA_mat[5,3] * aX_pred[2,3]) + (aA_mat[5,4] * aX_pred[2,4]) + (aA_mat[5,5] * aX_pred[2,5]) + (aA_mat[5,6] * aX_pred[2,6]) + (aA_mat[5,7] * aX_pred[2,7]) + (aA_mat[5,8] * aX_pred[2,8])) + ((aB_mat[5,1] * aU_seq[3,1]) + (aB_mat[5,2] * aU_seq[3,2]) + (aB_mat[5,3] * aU_seq[3,3]) + (aB_mat[5,4] * aU_seq[3,4]) + (aB_mat[5,5] * aU_seq[3,5]) + (aB_mat[5,6] * aU_seq[3,6]));
aE_pred[3,5] := aX_pred[3,5] - arX_ref[5];
aX_pred[3,6] := ((aA_mat[6,1] * aX_pred[2,1]) + (aA_mat[6,2] * aX_pred[2,2]) + (aA_mat[6,3] * aX_pred[2,3]) + (aA_mat[6,4] * aX_pred[2,4]) + (aA_mat[6,5] * aX_pred[2,5]) + (aA_mat[6,6] * aX_pred[2,6]) + (aA_mat[6,7] * aX_pred[2,7]) + (aA_mat[6,8] * aX_pred[2,8])) + ((aB_mat[6,1] * aU_seq[3,1]) + (aB_mat[6,2] * aU_seq[3,2]) + (aB_mat[6,3] * aU_seq[3,3]) + (aB_mat[6,4] * aU_seq[3,4]) + (aB_mat[6,5] * aU_seq[3,5]) + (aB_mat[6,6] * aU_seq[3,6]));
aE_pred[3,6] := aX_pred[3,6] - arX_ref[6];
aX_pred[3,7] := ((aA_mat[7,1] * aX_pred[2,1]) + (aA_mat[7,2] * aX_pred[2,2]) + (aA_mat[7,3] * aX_pred[2,3]) + (aA_mat[7,4] * aX_pred[2,4]) + (aA_mat[7,5] * aX_pred[2,5]) + (aA_mat[7,6] * aX_pred[2,6]) + (aA_mat[7,7] * aX_pred[2,7]) + (aA_mat[7,8] * aX_pred[2,8])) + ((aB_mat[7,1] * aU_seq[3,1]) + (aB_mat[7,2] * aU_seq[3,2]) + (aB_mat[7,3] * aU_seq[3,3]) + (aB_mat[7,4] * aU_seq[3,4]) + (aB_mat[7,5] * aU_seq[3,5]) + (aB_mat[7,6] * aU_seq[3,6]));
aE_pred[3,7] := aX_pred[3,7] - arX_ref[7];
aX_pred[3,8] := ((aA_mat[8,1] * aX_pred[2,1]) + (aA_mat[8,2] * aX_pred[2,2]) + (aA_mat[8,3] * aX_pred[2,3]) + (aA_mat[8,4] * aX_pred[2,4]) + (aA_mat[8,5] * aX_pred[2,5]) + (aA_mat[8,6] * aX_pred[2,6]) + (aA_mat[8,7] * aX_pred[2,7]) + (aA_mat[8,8] * aX_pred[2,8])) + ((aB_mat[8,1] * aU_seq[3,1]) + (aB_mat[8,2] * aU_seq[3,2]) + (aB_mat[8,3] * aU_seq[3,3]) + (aB_mat[8,4] * aU_seq[3,4]) + (aB_mat[8,5] * aU_seq[3,5]) + (aB_mat[8,6] * aU_seq[3,6]));
aE_pred[3,8] := aX_pred[3,8] - arX_ref[8];

(* Horizon Step k = 4 *)
aX_pred[4,1] := ((aA_mat[1,1] * aX_pred[3,1]) + (aA_mat[1,2] * aX_pred[3,2]) + (aA_mat[1,3] * aX_pred[3,3]) + (aA_mat[1,4] * aX_pred[3,4]) + (aA_mat[1,5] * aX_pred[3,5]) + (aA_mat[1,6] * aX_pred[3,6]) + (aA_mat[1,7] * aX_pred[3,7]) + (aA_mat[1,8] * aX_pred[3,8])) + ((aB_mat[1,1] * aU_seq[4,1]) + (aB_mat[1,2] * aU_seq[4,2]) + (aB_mat[1,3] * aU_seq[4,3]) + (aB_mat[1,4] * aU_seq[4,4]) + (aB_mat[1,5] * aU_seq[4,5]) + (aB_mat[1,6] * aU_seq[4,6]));
aE_pred[4,1] := aX_pred[4,1] - arX_ref[1];
aX_pred[4,2] := ((aA_mat[2,1] * aX_pred[3,1]) + (aA_mat[2,2] * aX_pred[3,2]) + (aA_mat[2,3] * aX_pred[3,3]) + (aA_mat[2,4] * aX_pred[3,4]) + (aA_mat[2,5] * aX_pred[3,5]) + (aA_mat[2,6] * aX_pred[3,6]) + (aA_mat[2,7] * aX_pred[3,7]) + (aA_mat[2,8] * aX_pred[3,8])) + ((aB_mat[2,1] * aU_seq[4,1]) + (aB_mat[2,2] * aU_seq[4,2]) + (aB_mat[2,3] * aU_seq[4,3]) + (aB_mat[2,4] * aU_seq[4,4]) + (aB_mat[2,5] * aU_seq[4,5]) + (aB_mat[2,6] * aU_seq[4,6]));
aE_pred[4,2] := aX_pred[4,2] - arX_ref[2];
aX_pred[4,3] := ((aA_mat[3,1] * aX_pred[3,1]) + (aA_mat[3,2] * aX_pred[3,2]) + (aA_mat[3,3] * aX_pred[3,3]) + (aA_mat[3,4] * aX_pred[3,4]) + (aA_mat[3,5] * aX_pred[3,5]) + (aA_mat[3,6] * aX_pred[3,6]) + (aA_mat[3,7] * aX_pred[3,7]) + (aA_mat[3,8] * aX_pred[3,8])) + ((aB_mat[3,1] * aU_seq[4,1]) + (aB_mat[3,2] * aU_seq[4,2]) + (aB_mat[3,3] * aU_seq[4,3]) + (aB_mat[3,4] * aU_seq[4,4]) + (aB_mat[3,5] * aU_seq[4,5]) + (aB_mat[3,6] * aU_seq[4,6]));
aE_pred[4,3] := aX_pred[4,3] - arX_ref[3];
aX_pred[4,4] := ((aA_mat[4,1] * aX_pred[3,1]) + (aA_mat[4,2] * aX_pred[3,2]) + (aA_mat[4,3] * aX_pred[3,3]) + (aA_mat[4,4] * aX_pred[3,4]) + (aA_mat[4,5] * aX_pred[3,5]) + (aA_mat[4,6] * aX_pred[3,6]) + (aA_mat[4,7] * aX_pred[3,7]) + (aA_mat[4,8] * aX_pred[3,8])) + ((aB_mat[4,1] * aU_seq[4,1]) + (aB_mat[4,2] * aU_seq[4,2]) + (aB_mat[4,3] * aU_seq[4,3]) + (aB_mat[4,4] * aU_seq[4,4]) + (aB_mat[4,5] * aU_seq[4,5]) + (aB_mat[4,6] * aU_seq[4,6]));
aE_pred[4,4] := aX_pred[4,4] - arX_ref[4];
aX_pred[4,5] := ((aA_mat[5,1] * aX_pred[3,1]) + (aA_mat[5,2] * aX_pred[3,2]) + (aA_mat[5,3] * aX_pred[3,3]) + (aA_mat[5,4] * aX_pred[3,4]) + (aA_mat[5,5] * aX_pred[3,5]) + (aA_mat[5,6] * aX_pred[3,6]) + (aA_mat[5,7] * aX_pred[3,7]) + (aA_mat[5,8] * aX_pred[3,8])) + ((aB_mat[5,1] * aU_seq[4,1]) + (aB_mat[5,2] * aU_seq[4,2]) + (aB_mat[5,3] * aU_seq[4,3]) + (aB_mat[5,4] * aU_seq[4,4]) + (aB_mat[5,5] * aU_seq[4,5]) + (aB_mat[5,6] * aU_seq[4,6]));
aE_pred[4,5] := aX_pred[4,5] - arX_ref[5];
aX_pred[4,6] := ((aA_mat[6,1] * aX_pred[3,1]) + (aA_mat[6,2] * aX_pred[3,2]) + (aA_mat[6,3] * aX_pred[3,3]) + (aA_mat[6,4] * aX_pred[3,4]) + (aA_mat[6,5] * aX_pred[3,5]) + (aA_mat[6,6] * aX_pred[3,6]) + (aA_mat[6,7] * aX_pred[3,7]) + (aA_mat[6,8] * aX_pred[3,8])) + ((aB_mat[6,1] * aU_seq[4,1]) + (aB_mat[6,2] * aU_seq[4,2]) + (aB_mat[6,3] * aU_seq[4,3]) + (aB_mat[6,4] * aU_seq[4,4]) + (aB_mat[6,5] * aU_seq[4,5]) + (aB_mat[6,6] * aU_seq[4,6]));
aE_pred[4,6] := aX_pred[4,6] - arX_ref[6];
aX_pred[4,7] := ((aA_mat[7,1] * aX_pred[3,1]) + (aA_mat[7,2] * aX_pred[3,2]) + (aA_mat[7,3] * aX_pred[3,3]) + (aA_mat[7,4] * aX_pred[3,4]) + (aA_mat[7,5] * aX_pred[3,5]) + (aA_mat[7,6] * aX_pred[3,6]) + (aA_mat[7,7] * aX_pred[3,7]) + (aA_mat[7,8] * aX_pred[3,8])) + ((aB_mat[7,1] * aU_seq[4,1]) + (aB_mat[7,2] * aU_seq[4,2]) + (aB_mat[7,3] * aU_seq[4,3]) + (aB_mat[7,4] * aU_seq[4,4]) + (aB_mat[7,5] * aU_seq[4,5]) + (aB_mat[7,6] * aU_seq[4,6]));
aE_pred[4,7] := aX_pred[4,7] - arX_ref[7];
aX_pred[4,8] := ((aA_mat[8,1] * aX_pred[3,1]) + (aA_mat[8,2] * aX_pred[3,2]) + (aA_mat[8,3] * aX_pred[3,3]) + (aA_mat[8,4] * aX_pred[3,4]) + (aA_mat[8,5] * aX_pred[3,5]) + (aA_mat[8,6] * aX_pred[3,6]) + (aA_mat[8,7] * aX_pred[3,7]) + (aA_mat[8,8] * aX_pred[3,8])) + ((aB_mat[8,1] * aU_seq[4,1]) + (aB_mat[8,2] * aU_seq[4,2]) + (aB_mat[8,3] * aU_seq[4,3]) + (aB_mat[8,4] * aU_seq[4,4]) + (aB_mat[8,5] * aU_seq[4,5]) + (aB_mat[8,6] * aU_seq[4,6]));
aE_pred[4,8] := aX_pred[4,8] - arX_ref[8];

(* Horizon Step k = 5 *)
aX_pred[5,1] := ((aA_mat[1,1] * aX_pred[4,1]) + (aA_mat[1,2] * aX_pred[4,2]) + (aA_mat[1,3] * aX_pred[4,3]) + (aA_mat[1,4] * aX_pred[4,4]) + (aA_mat[1,5] * aX_pred[4,5]) + (aA_mat[1,6] * aX_pred[4,6]) + (aA_mat[1,7] * aX_pred[4,7]) + (aA_mat[1,8] * aX_pred[4,8])) + ((aB_mat[1,1] * aU_seq[5,1]) + (aB_mat[1,2] * aU_seq[5,2]) + (aB_mat[1,3] * aU_seq[5,3]) + (aB_mat[1,4] * aU_seq[5,4]) + (aB_mat[1,5] * aU_seq[5,5]) + (aB_mat[1,6] * aU_seq[5,6]));
aE_pred[5,1] := aX_pred[5,1] - arX_ref[1];
aX_pred[5,2] := ((aA_mat[2,1] * aX_pred[4,1]) + (aA_mat[2,2] * aX_pred[4,2]) + (aA_mat[2,3] * aX_pred[4,3]) + (aA_mat[2,4] * aX_pred[4,4]) + (aA_mat[2,5] * aX_pred[4,5]) + (aA_mat[2,6] * aX_pred[4,6]) + (aA_mat[2,7] * aX_pred[4,7]) + (aA_mat[2,8] * aX_pred[4,8])) + ((aB_mat[2,1] * aU_seq[5,1]) + (aB_mat[2,2] * aU_seq[5,2]) + (aB_mat[2,3] * aU_seq[5,3]) + (aB_mat[2,4] * aU_seq[5,4]) + (aB_mat[2,5] * aU_seq[5,5]) + (aB_mat[2,6] * aU_seq[5,6]));
aE_pred[5,2] := aX_pred[5,2] - arX_ref[2];
aX_pred[5,3] := ((aA_mat[3,1] * aX_pred[4,1]) + (aA_mat[3,2] * aX_pred[4,2]) + (aA_mat[3,3] * aX_pred[4,3]) + (aA_mat[3,4] * aX_pred[4,4]) + (aA_mat[3,5] * aX_pred[4,5]) + (aA_mat[3,6] * aX_pred[4,6]) + (aA_mat[3,7] * aX_pred[4,7]) + (aA_mat[3,8] * aX_pred[4,8])) + ((aB_mat[3,1] * aU_seq[5,1]) + (aB_mat[3,2] * aU_seq[5,2]) + (aB_mat[3,3] * aU_seq[5,3]) + (aB_mat[3,4] * aU_seq[5,4]) + (aB_mat[3,5] * aU_seq[5,5]) + (aB_mat[3,6] * aU_seq[5,6]));
aE_pred[5,3] := aX_pred[5,3] - arX_ref[3];
aX_pred[5,4] := ((aA_mat[4,1] * aX_pred[4,1]) + (aA_mat[4,2] * aX_pred[4,2]) + (aA_mat[4,3] * aX_pred[4,3]) + (aA_mat[4,4] * aX_pred[4,4]) + (aA_mat[4,5] * aX_pred[4,5]) + (aA_mat[4,6] * aX_pred[4,6]) + (aA_mat[4,7] * aX_pred[4,7]) + (aA_mat[4,8] * aX_pred[4,8])) + ((aB_mat[4,1] * aU_seq[5,1]) + (aB_mat[4,2] * aU_seq[5,2]) + (aB_mat[4,3] * aU_seq[5,3]) + (aB_mat[4,4] * aU_seq[5,4]) + (aB_mat[4,5] * aU_seq[5,5]) + (aB_mat[4,6] * aU_seq[5,6]));
aE_pred[5,4] := aX_pred[5,4] - arX_ref[4];
aX_pred[5,5] := ((aA_mat[5,1] * aX_pred[4,1]) + (aA_mat[5,2] * aX_pred[4,2]) + (aA_mat[5,3] * aX_pred[4,3]) + (aA_mat[5,4] * aX_pred[4,4]) + (aA_mat[5,5] * aX_pred[4,5]) + (aA_mat[5,6] * aX_pred[4,6]) + (aA_mat[5,7] * aX_pred[4,7]) + (aA_mat[5,8] * aX_pred[4,8])) + ((aB_mat[5,1] * aU_seq[5,1]) + (aB_mat[5,2] * aU_seq[5,2]) + (aB_mat[5,3] * aU_seq[5,3]) + (aB_mat[5,4] * aU_seq[5,4]) + (aB_mat[5,5] * aU_seq[5,5]) + (aB_mat[5,6] * aU_seq[5,6]));
aE_pred[5,5] := aX_pred[5,5] - arX_ref[5];
aX_pred[5,6] := ((aA_mat[6,1] * aX_pred[4,1]) + (aA_mat[6,2] * aX_pred[4,2]) + (aA_mat[6,3] * aX_pred[4,3]) + (aA_mat[6,4] * aX_pred[4,4]) + (aA_mat[6,5] * aX_pred[4,5]) + (aA_mat[6,6] * aX_pred[4,6]) + (aA_mat[6,7] * aX_pred[4,7]) + (aA_mat[6,8] * aX_pred[4,8])) + ((aB_mat[6,1] * aU_seq[5,1]) + (aB_mat[6,2] * aU_seq[5,2]) + (aB_mat[6,3] * aU_seq[5,3]) + (aB_mat[6,4] * aU_seq[5,4]) + (aB_mat[6,5] * aU_seq[5,5]) + (aB_mat[6,6] * aU_seq[5,6]));
aE_pred[5,6] := aX_pred[5,6] - arX_ref[6];
aX_pred[5,7] := ((aA_mat[7,1] * aX_pred[4,1]) + (aA_mat[7,2] * aX_pred[4,2]) + (aA_mat[7,3] * aX_pred[4,3]) + (aA_mat[7,4] * aX_pred[4,4]) + (aA_mat[7,5] * aX_pred[4,5]) + (aA_mat[7,6] * aX_pred[4,6]) + (aA_mat[7,7] * aX_pred[4,7]) + (aA_mat[7,8] * aX_pred[4,8])) + ((aB_mat[7,1] * aU_seq[5,1]) + (aB_mat[7,2] * aU_seq[5,2]) + (aB_mat[7,3] * aU_seq[5,3]) + (aB_mat[7,4] * aU_seq[5,4]) + (aB_mat[7,5] * aU_seq[5,5]) + (aB_mat[7,6] * aU_seq[5,6]));
aE_pred[5,7] := aX_pred[5,7] - arX_ref[7];
aX_pred[5,8] := ((aA_mat[8,1] * aX_pred[4,1]) + (aA_mat[8,2] * aX_pred[4,2]) + (aA_mat[8,3] * aX_pred[4,3]) + (aA_mat[8,4] * aX_pred[4,4]) + (aA_mat[8,5] * aX_pred[4,5]) + (aA_mat[8,6] * aX_pred[4,6]) + (aA_mat[8,7] * aX_pred[4,7]) + (aA_mat[8,8] * aX_pred[4,8])) + ((aB_mat[8,1] * aU_seq[5,1]) + (aB_mat[8,2] * aU_seq[5,2]) + (aB_mat[8,3] * aU_seq[5,3]) + (aB_mat[8,4] * aU_seq[5,4]) + (aB_mat[8,5] * aU_seq[5,5]) + (aB_mat[8,6] * aU_seq[5,6]));
aE_pred[5,8] := aX_pred[5,8] - arX_ref[8];

(* Horizon Step k = 6 *)
aX_pred[6,1] := ((aA_mat[1,1] * aX_pred[5,1]) + (aA_mat[1,2] * aX_pred[5,2]) + (aA_mat[1,3] * aX_pred[5,3]) + (aA_mat[1,4] * aX_pred[5,4]) + (aA_mat[1,5] * aX_pred[5,5]) + (aA_mat[1,6] * aX_pred[5,6]) + (aA_mat[1,7] * aX_pred[5,7]) + (aA_mat[1,8] * aX_pred[5,8])) + ((aB_mat[1,1] * aU_seq[6,1]) + (aB_mat[1,2] * aU_seq[6,2]) + (aB_mat[1,3] * aU_seq[6,3]) + (aB_mat[1,4] * aU_seq[6,4]) + (aB_mat[1,5] * aU_seq[6,5]) + (aB_mat[1,6] * aU_seq[6,6]));
aE_pred[6,1] := aX_pred[6,1] - arX_ref[1];
aX_pred[6,2] := ((aA_mat[2,1] * aX_pred[5,1]) + (aA_mat[2,2] * aX_pred[5,2]) + (aA_mat[2,3] * aX_pred[5,3]) + (aA_mat[2,4] * aX_pred[5,4]) + (aA_mat[2,5] * aX_pred[5,5]) + (aA_mat[2,6] * aX_pred[5,6]) + (aA_mat[2,7] * aX_pred[5,7]) + (aA_mat[2,8] * aX_pred[5,8])) + ((aB_mat[2,1] * aU_seq[6,1]) + (aB_mat[2,2] * aU_seq[6,2]) + (aB_mat[2,3] * aU_seq[6,3]) + (aB_mat[2,4] * aU_seq[6,4]) + (aB_mat[2,5] * aU_seq[6,5]) + (aB_mat[2,6] * aU_seq[6,6]));
aE_pred[6,2] := aX_pred[6,2] - arX_ref[2];
aX_pred[6,3] := ((aA_mat[3,1] * aX_pred[5,1]) + (aA_mat[3,2] * aX_pred[5,2]) + (aA_mat[3,3] * aX_pred[5,3]) + (aA_mat[3,4] * aX_pred[5,4]) + (aA_mat[3,5] * aX_pred[5,5]) + (aA_mat[3,6] * aX_pred[5,6]) + (aA_mat[3,7] * aX_pred[5,7]) + (aA_mat[3,8] * aX_pred[5,8])) + ((aB_mat[3,1] * aU_seq[6,1]) + (aB_mat[3,2] * aU_seq[6,2]) + (aB_mat[3,3] * aU_seq[6,3]) + (aB_mat[3,4] * aU_seq[6,4]) + (aB_mat[3,5] * aU_seq[6,5]) + (aB_mat[3,6] * aU_seq[6,6]));
aE_pred[6,3] := aX_pred[6,3] - arX_ref[3];
aX_pred[6,4] := ((aA_mat[4,1] * aX_pred[5,1]) + (aA_mat[4,2] * aX_pred[5,2]) + (aA_mat[4,3] * aX_pred[5,3]) + (aA_mat[4,4] * aX_pred[5,4]) + (aA_mat[4,5] * aX_pred[5,5]) + (aA_mat[4,6] * aX_pred[5,6]) + (aA_mat[4,7] * aX_pred[5,7]) + (aA_mat[4,8] * aX_pred[5,8])) + ((aB_mat[4,1] * aU_seq[6,1]) + (aB_mat[4,2] * aU_seq[6,2]) + (aB_mat[4,3] * aU_seq[6,3]) + (aB_mat[4,4] * aU_seq[6,4]) + (aB_mat[4,5] * aU_seq[6,5]) + (aB_mat[4,6] * aU_seq[6,6]));
aE_pred[6,4] := aX_pred[6,4] - arX_ref[4];
aX_pred[6,5] := ((aA_mat[5,1] * aX_pred[5,1]) + (aA_mat[5,2] * aX_pred[5,2]) + (aA_mat[5,3] * aX_pred[5,3]) + (aA_mat[5,4] * aX_pred[5,4]) + (aA_mat[5,5] * aX_pred[5,5]) + (aA_mat[5,6] * aX_pred[5,6]) + (aA_mat[5,7] * aX_pred[5,7]) + (aA_mat[5,8] * aX_pred[5,8])) + ((aB_mat[5,1] * aU_seq[6,1]) + (aB_mat[5,2] * aU_seq[6,2]) + (aB_mat[5,3] * aU_seq[6,3]) + (aB_mat[5,4] * aU_seq[6,4]) + (aB_mat[5,5] * aU_seq[6,5]) + (aB_mat[5,6] * aU_seq[6,6]));
aE_pred[6,5] := aX_pred[6,5] - arX_ref[5];
aX_pred[6,6] := ((aA_mat[6,1] * aX_pred[5,1]) + (aA_mat[6,2] * aX_pred[5,2]) + (aA_mat[6,3] * aX_pred[5,3]) + (aA_mat[6,4] * aX_pred[5,4]) + (aA_mat[6,5] * aX_pred[5,5]) + (aA_mat[6,6] * aX_pred[5,6]) + (aA_mat[6,7] * aX_pred[5,7]) + (aA_mat[6,8] * aX_pred[5,8])) + ((aB_mat[6,1] * aU_seq[6,1]) + (aB_mat[6,2] * aU_seq[6,2]) + (aB_mat[6,3] * aU_seq[6,3]) + (aB_mat[6,4] * aU_seq[6,4]) + (aB_mat[6,5] * aU_seq[6,5]) + (aB_mat[6,6] * aU_seq[6,6]));
aE_pred[6,6] := aX_pred[6,6] - arX_ref[6];
aX_pred[6,7] := ((aA_mat[7,1] * aX_pred[5,1]) + (aA_mat[7,2] * aX_pred[5,2]) + (aA_mat[7,3] * aX_pred[5,3]) + (aA_mat[7,4] * aX_pred[5,4]) + (aA_mat[7,5] * aX_pred[5,5]) + (aA_mat[7,6] * aX_pred[5,6]) + (aA_mat[7,7] * aX_pred[5,7]) + (aA_mat[7,8] * aX_pred[5,8])) + ((aB_mat[7,1] * aU_seq[6,1]) + (aB_mat[7,2] * aU_seq[6,2]) + (aB_mat[7,3] * aU_seq[6,3]) + (aB_mat[7,4] * aU_seq[6,4]) + (aB_mat[7,5] * aU_seq[6,5]) + (aB_mat[7,6] * aU_seq[6,6]));
aE_pred[6,7] := aX_pred[6,7] - arX_ref[7];
aX_pred[6,8] := ((aA_mat[8,1] * aX_pred[5,1]) + (aA_mat[8,2] * aX_pred[5,2]) + (aA_mat[8,3] * aX_pred[5,3]) + (aA_mat[8,4] * aX_pred[5,4]) + (aA_mat[8,5] * aX_pred[5,5]) + (aA_mat[8,6] * aX_pred[5,6]) + (aA_mat[8,7] * aX_pred[5,7]) + (aA_mat[8,8] * aX_pred[5,8])) + ((aB_mat[8,1] * aU_seq[6,1]) + (aB_mat[8,2] * aU_seq[6,2]) + (aB_mat[8,3] * aU_seq[6,3]) + (aB_mat[8,4] * aU_seq[6,4]) + (aB_mat[8,5] * aU_seq[6,5]) + (aB_mat[8,6] * aU_seq[6,6]));
aE_pred[6,8] := aX_pred[6,8] - arX_ref[8];

(* Horizon Step k = 7 *)
aX_pred[7,1] := ((aA_mat[1,1] * aX_pred[6,1]) + (aA_mat[1,2] * aX_pred[6,2]) + (aA_mat[1,3] * aX_pred[6,3]) + (aA_mat[1,4] * aX_pred[6,4]) + (aA_mat[1,5] * aX_pred[6,5]) + (aA_mat[1,6] * aX_pred[6,6]) + (aA_mat[1,7] * aX_pred[6,7]) + (aA_mat[1,8] * aX_pred[6,8])) + ((aB_mat[1,1] * aU_seq[7,1]) + (aB_mat[1,2] * aU_seq[7,2]) + (aB_mat[1,3] * aU_seq[7,3]) + (aB_mat[1,4] * aU_seq[7,4]) + (aB_mat[1,5] * aU_seq[7,5]) + (aB_mat[1,6] * aU_seq[7,6]));
aE_pred[7,1] := aX_pred[7,1] - arX_ref[1];
aX_pred[7,2] := ((aA_mat[2,1] * aX_pred[6,1]) + (aA_mat[2,2] * aX_pred[6,2]) + (aA_mat[2,3] * aX_pred[6,3]) + (aA_mat[2,4] * aX_pred[6,4]) + (aA_mat[2,5] * aX_pred[6,5]) + (aA_mat[2,6] * aX_pred[6,6]) + (aA_mat[2,7] * aX_pred[6,7]) + (aA_mat[2,8] * aX_pred[6,8])) + ((aB_mat[2,1] * aU_seq[7,1]) + (aB_mat[2,2] * aU_seq[7,2]) + (aB_mat[2,3] * aU_seq[7,3]) + (aB_mat[2,4] * aU_seq[7,4]) + (aB_mat[2,5] * aU_seq[7,5]) + (aB_mat[2,6] * aU_seq[7,6]));
aE_pred[7,2] := aX_pred[7,2] - arX_ref[2];
aX_pred[7,3] := ((aA_mat[3,1] * aX_pred[6,1]) + (aA_mat[3,2] * aX_pred[6,2]) + (aA_mat[3,3] * aX_pred[6,3]) + (aA_mat[3,4] * aX_pred[6,4]) + (aA_mat[3,5] * aX_pred[6,5]) + (aA_mat[3,6] * aX_pred[6,6]) + (aA_mat[3,7] * aX_pred[6,7]) + (aA_mat[3,8] * aX_pred[6,8])) + ((aB_mat[3,1] * aU_seq[7,1]) + (aB_mat[3,2] * aU_seq[7,2]) + (aB_mat[3,3] * aU_seq[7,3]) + (aB_mat[3,4] * aU_seq[7,4]) + (aB_mat[3,5] * aU_seq[7,5]) + (aB_mat[3,6] * aU_seq[7,6]));
aE_pred[7,3] := aX_pred[7,3] - arX_ref[3];
aX_pred[7,4] := ((aA_mat[4,1] * aX_pred[6,1]) + (aA_mat[4,2] * aX_pred[6,2]) + (aA_mat[4,3] * aX_pred[6,3]) + (aA_mat[4,4] * aX_pred[6,4]) + (aA_mat[4,5] * aX_pred[6,5]) + (aA_mat[4,6] * aX_pred[6,6]) + (aA_mat[4,7] * aX_pred[6,7]) + (aA_mat[4,8] * aX_pred[6,8])) + ((aB_mat[4,1] * aU_seq[7,1]) + (aB_mat[4,2] * aU_seq[7,2]) + (aB_mat[4,3] * aU_seq[7,3]) + (aB_mat[4,4] * aU_seq[7,4]) + (aB_mat[4,5] * aU_seq[7,5]) + (aB_mat[4,6] * aU_seq[7,6]));
aE_pred[7,4] := aX_pred[7,4] - arX_ref[4];
aX_pred[7,5] := ((aA_mat[5,1] * aX_pred[6,1]) + (aA_mat[5,2] * aX_pred[6,2]) + (aA_mat[5,3] * aX_pred[6,3]) + (aA_mat[5,4] * aX_pred[6,4]) + (aA_mat[5,5] * aX_pred[6,5]) + (aA_mat[5,6] * aX_pred[6,6]) + (aA_mat[5,7] * aX_pred[6,7]) + (aA_mat[5,8] * aX_pred[6,8])) + ((aB_mat[5,1] * aU_seq[7,1]) + (aB_mat[5,2] * aU_seq[7,2]) + (aB_mat[5,3] * aU_seq[7,3]) + (aB_mat[5,4] * aU_seq[7,4]) + (aB_mat[5,5] * aU_seq[7,5]) + (aB_mat[5,6] * aU_seq[7,6]));
aE_pred[7,5] := aX_pred[7,5] - arX_ref[5];
aX_pred[7,6] := ((aA_mat[6,1] * aX_pred[6,1]) + (aA_mat[6,2] * aX_pred[6,2]) + (aA_mat[6,3] * aX_pred[6,3]) + (aA_mat[6,4] * aX_pred[6,4]) + (aA_mat[6,5] * aX_pred[6,5]) + (aA_mat[6,6] * aX_pred[6,6]) + (aA_mat[6,7] * aX_pred[6,7]) + (aA_mat[6,8] * aX_pred[6,8])) + ((aB_mat[6,1] * aU_seq[7,1]) + (aB_mat[6,2] * aU_seq[7,2]) + (aB_mat[6,3] * aU_seq[7,3]) + (aB_mat[6,4] * aU_seq[7,4]) + (aB_mat[6,5] * aU_seq[7,5]) + (aB_mat[6,6] * aU_seq[7,6]));
aE_pred[7,6] := aX_pred[7,6] - arX_ref[6];
aX_pred[7,7] := ((aA_mat[7,1] * aX_pred[6,1]) + (aA_mat[7,2] * aX_pred[6,2]) + (aA_mat[7,3] * aX_pred[6,3]) + (aA_mat[7,4] * aX_pred[6,4]) + (aA_mat[7,5] * aX_pred[6,5]) + (aA_mat[7,6] * aX_pred[6,6]) + (aA_mat[7,7] * aX_pred[6,7]) + (aA_mat[7,8] * aX_pred[6,8])) + ((aB_mat[7,1] * aU_seq[7,1]) + (aB_mat[7,2] * aU_seq[7,2]) + (aB_mat[7,3] * aU_seq[7,3]) + (aB_mat[7,4] * aU_seq[7,4]) + (aB_mat[7,5] * aU_seq[7,5]) + (aB_mat[7,6] * aU_seq[7,6]));
aE_pred[7,7] := aX_pred[7,7] - arX_ref[7];
aX_pred[7,8] := ((aA_mat[8,1] * aX_pred[6,1]) + (aA_mat[8,2] * aX_pred[6,2]) + (aA_mat[8,3] * aX_pred[6,3]) + (aA_mat[8,4] * aX_pred[6,4]) + (aA_mat[8,5] * aX_pred[6,5]) + (aA_mat[8,6] * aX_pred[6,6]) + (aA_mat[8,7] * aX_pred[6,7]) + (aA_mat[8,8] * aX_pred[6,8])) + ((aB_mat[8,1] * aU_seq[7,1]) + (aB_mat[8,2] * aU_seq[7,2]) + (aB_mat[8,3] * aU_seq[7,3]) + (aB_mat[8,4] * aU_seq[7,4]) + (aB_mat[8,5] * aU_seq[7,5]) + (aB_mat[8,6] * aU_seq[7,6]));
aE_pred[7,8] := aX_pred[7,8] - arX_ref[8];

(* Horizon Step k = 8 *)
aX_pred[8,1] := ((aA_mat[1,1] * aX_pred[7,1]) + (aA_mat[1,2] * aX_pred[7,2]) + (aA_mat[1,3] * aX_pred[7,3]) + (aA_mat[1,4] * aX_pred[7,4]) + (aA_mat[1,5] * aX_pred[7,5]) + (aA_mat[1,6] * aX_pred[7,6]) + (aA_mat[1,7] * aX_pred[7,7]) + (aA_mat[1,8] * aX_pred[7,8])) + ((aB_mat[1,1] * aU_seq[8,1]) + (aB_mat[1,2] * aU_seq[8,2]) + (aB_mat[1,3] * aU_seq[8,3]) + (aB_mat[1,4] * aU_seq[8,4]) + (aB_mat[1,5] * aU_seq[8,5]) + (aB_mat[1,6] * aU_seq[8,6]));
aE_pred[8,1] := aX_pred[8,1] - arX_ref[1];
aX_pred[8,2] := ((aA_mat[2,1] * aX_pred[7,1]) + (aA_mat[2,2] * aX_pred[7,2]) + (aA_mat[2,3] * aX_pred[7,3]) + (aA_mat[2,4] * aX_pred[7,4]) + (aA_mat[2,5] * aX_pred[7,5]) + (aA_mat[2,6] * aX_pred[7,6]) + (aA_mat[2,7] * aX_pred[7,7]) + (aA_mat[2,8] * aX_pred[7,8])) + ((aB_mat[2,1] * aU_seq[8,1]) + (aB_mat[2,2] * aU_seq[8,2]) + (aB_mat[2,3] * aU_seq[8,3]) + (aB_mat[2,4] * aU_seq[8,4]) + (aB_mat[2,5] * aU_seq[8,5]) + (aB_mat[2,6] * aU_seq[8,6]));
aE_pred[8,2] := aX_pred[8,2] - arX_ref[2];
aX_pred[8,3] := ((aA_mat[3,1] * aX_pred[7,1]) + (aA_mat[3,2] * aX_pred[7,2]) + (aA_mat[3,3] * aX_pred[7,3]) + (aA_mat[3,4] * aX_pred[7,4]) + (aA_mat[3,5] * aX_pred[7,5]) + (aA_mat[3,6] * aX_pred[7,6]) + (aA_mat[3,7] * aX_pred[7,7]) + (aA_mat[3,8] * aX_pred[7,8])) + ((aB_mat[3,1] * aU_seq[8,1]) + (aB_mat[3,2] * aU_seq[8,2]) + (aB_mat[3,3] * aU_seq[8,3]) + (aB_mat[3,4] * aU_seq[8,4]) + (aB_mat[3,5] * aU_seq[8,5]) + (aB_mat[3,6] * aU_seq[8,6]));
aE_pred[8,3] := aX_pred[8,3] - arX_ref[3];
aX_pred[8,4] := ((aA_mat[4,1] * aX_pred[7,1]) + (aA_mat[4,2] * aX_pred[7,2]) + (aA_mat[4,3] * aX_pred[7,3]) + (aA_mat[4,4] * aX_pred[7,4]) + (aA_mat[4,5] * aX_pred[7,5]) + (aA_mat[4,6] * aX_pred[7,6]) + (aA_mat[4,7] * aX_pred[7,7]) + (aA_mat[4,8] * aX_pred[7,8])) + ((aB_mat[4,1] * aU_seq[8,1]) + (aB_mat[4,2] * aU_seq[8,2]) + (aB_mat[4,3] * aU_seq[8,3]) + (aB_mat[4,4] * aU_seq[8,4]) + (aB_mat[4,5] * aU_seq[8,5]) + (aB_mat[4,6] * aU_seq[8,6]));
aE_pred[8,4] := aX_pred[8,4] - arX_ref[4];
aX_pred[8,5] := ((aA_mat[5,1] * aX_pred[7,1]) + (aA_mat[5,2] * aX_pred[7,2]) + (aA_mat[5,3] * aX_pred[7,3]) + (aA_mat[5,4] * aX_pred[7,4]) + (aA_mat[5,5] * aX_pred[7,5]) + (aA_mat[5,6] * aX_pred[7,6]) + (aA_mat[5,7] * aX_pred[7,7]) + (aA_mat[5,8] * aX_pred[7,8])) + ((aB_mat[5,1] * aU_seq[8,1]) + (aB_mat[5,2] * aU_seq[8,2]) + (aB_mat[5,3] * aU_seq[8,3]) + (aB_mat[5,4] * aU_seq[8,4]) + (aB_mat[5,5] * aU_seq[8,5]) + (aB_mat[5,6] * aU_seq[8,6]));
aE_pred[8,5] := aX_pred[8,5] - arX_ref[5];
aX_pred[8,6] := ((aA_mat[6,1] * aX_pred[7,1]) + (aA_mat[6,2] * aX_pred[7,2]) + (aA_mat[6,3] * aX_pred[7,3]) + (aA_mat[6,4] * aX_pred[7,4]) + (aA_mat[6,5] * aX_pred[7,5]) + (aA_mat[6,6] * aX_pred[7,6]) + (aA_mat[6,7] * aX_pred[7,7]) + (aA_mat[6,8] * aX_pred[7,8])) + ((aB_mat[6,1] * aU_seq[8,1]) + (aB_mat[6,2] * aU_seq[8,2]) + (aB_mat[6,3] * aU_seq[8,3]) + (aB_mat[6,4] * aU_seq[8,4]) + (aB_mat[6,5] * aU_seq[8,5]) + (aB_mat[6,6] * aU_seq[8,6]));
aE_pred[8,6] := aX_pred[8,6] - arX_ref[6];
aX_pred[8,7] := ((aA_mat[7,1] * aX_pred[7,1]) + (aA_mat[7,2] * aX_pred[7,2]) + (aA_mat[7,3] * aX_pred[7,3]) + (aA_mat[7,4] * aX_pred[7,4]) + (aA_mat[7,5] * aX_pred[7,5]) + (aA_mat[7,6] * aX_pred[7,6]) + (aA_mat[7,7] * aX_pred[7,7]) + (aA_mat[7,8] * aX_pred[7,8])) + ((aB_mat[7,1] * aU_seq[8,1]) + (aB_mat[7,2] * aU_seq[8,2]) + (aB_mat[7,3] * aU_seq[8,3]) + (aB_mat[7,4] * aU_seq[8,4]) + (aB_mat[7,5] * aU_seq[8,5]) + (aB_mat[7,6] * aU_seq[8,6]));
aE_pred[8,7] := aX_pred[8,7] - arX_ref[7];
aX_pred[8,8] := ((aA_mat[8,1] * aX_pred[7,1]) + (aA_mat[8,2] * aX_pred[7,2]) + (aA_mat[8,3] * aX_pred[7,3]) + (aA_mat[8,4] * aX_pred[7,4]) + (aA_mat[8,5] * aX_pred[7,5]) + (aA_mat[8,6] * aX_pred[7,6]) + (aA_mat[8,7] * aX_pred[7,7]) + (aA_mat[8,8] * aX_pred[7,8])) + ((aB_mat[8,1] * aU_seq[8,1]) + (aB_mat[8,2] * aU_seq[8,2]) + (aB_mat[8,3] * aU_seq[8,3]) + (aB_mat[8,4] * aU_seq[8,4]) + (aB_mat[8,5] * aU_seq[8,5]) + (aB_mat[8,6] * aU_seq[8,6]));
aE_pred[8,8] := aX_pred[8,8] - arX_ref[8];

(* --- Pass 1.B: Backward Adjoint Costate Propagation k = 8 down to 1 --- *)
(* Terminal Costate at k = 8: lambda[8] = 2 * P_term * e_pred[8] *)
aLambda_adj[8,1] := 2.0 * ((aP_term[1,1] * aE_pred[8,1]) + (aP_term[1,2] * aE_pred[8,2]) + (aP_term[1,3] * aE_pred[8,3]) + (aP_term[1,4] * aE_pred[8,4]) + (aP_term[1,5] * aE_pred[8,5]) + (aP_term[1,6] * aE_pred[8,6]) + (aP_term[1,7] * aE_pred[8,7]) + (aP_term[1,8] * aE_pred[8,8]));
aLambda_adj[8,2] := 2.0 * ((aP_term[2,1] * aE_pred[8,1]) + (aP_term[2,2] * aE_pred[8,2]) + (aP_term[2,3] * aE_pred[8,3]) + (aP_term[2,4] * aE_pred[8,4]) + (aP_term[2,5] * aE_pred[8,5]) + (aP_term[2,6] * aE_pred[8,6]) + (aP_term[2,7] * aE_pred[8,7]) + (aP_term[2,8] * aE_pred[8,8]));
aLambda_adj[8,3] := 2.0 * ((aP_term[3,1] * aE_pred[8,1]) + (aP_term[3,2] * aE_pred[8,2]) + (aP_term[3,3] * aE_pred[8,3]) + (aP_term[3,4] * aE_pred[8,4]) + (aP_term[3,5] * aE_pred[8,5]) + (aP_term[3,6] * aE_pred[8,6]) + (aP_term[3,7] * aE_pred[8,7]) + (aP_term[3,8] * aE_pred[8,8]));
aLambda_adj[8,4] := 2.0 * ((aP_term[4,1] * aE_pred[8,1]) + (aP_term[4,2] * aE_pred[8,2]) + (aP_term[4,3] * aE_pred[8,3]) + (aP_term[4,4] * aE_pred[8,4]) + (aP_term[4,5] * aE_pred[8,5]) + (aP_term[4,6] * aE_pred[8,6]) + (aP_term[4,7] * aE_pred[8,7]) + (aP_term[4,8] * aE_pred[8,8]));
aLambda_adj[8,5] := 2.0 * ((aP_term[5,1] * aE_pred[8,1]) + (aP_term[5,2] * aE_pred[8,2]) + (aP_term[5,3] * aE_pred[8,3]) + (aP_term[5,4] * aE_pred[8,4]) + (aP_term[5,5] * aE_pred[8,5]) + (aP_term[5,6] * aE_pred[8,6]) + (aP_term[5,7] * aE_pred[8,7]) + (aP_term[5,8] * aE_pred[8,8]));
aLambda_adj[8,6] := 2.0 * ((aP_term[6,1] * aE_pred[8,1]) + (aP_term[6,2] * aE_pred[8,2]) + (aP_term[6,3] * aE_pred[8,3]) + (aP_term[6,4] * aE_pred[8,4]) + (aP_term[6,5] * aE_pred[8,5]) + (aP_term[6,6] * aE_pred[8,6]) + (aP_term[6,7] * aE_pred[8,7]) + (aP_term[6,8] * aE_pred[8,8]));
aLambda_adj[8,7] := 2.0 * ((aP_term[7,1] * aE_pred[8,1]) + (aP_term[7,2] * aE_pred[8,2]) + (aP_term[7,3] * aE_pred[8,3]) + (aP_term[7,4] * aE_pred[8,4]) + (aP_term[7,5] * aE_pred[8,5]) + (aP_term[7,6] * aE_pred[8,6]) + (aP_term[7,7] * aE_pred[8,7]) + (aP_term[7,8] * aE_pred[8,8]));
aLambda_adj[8,8] := 2.0 * ((aP_term[8,1] * aE_pred[8,1]) + (aP_term[8,2] * aE_pred[8,2]) + (aP_term[8,3] * aE_pred[8,3]) + (aP_term[8,4] * aE_pred[8,4]) + (aP_term[8,5] * aE_pred[8,5]) + (aP_term[8,6] * aE_pred[8,6]) + (aP_term[8,7] * aE_pred[8,7]) + (aP_term[8,8] * aE_pred[8,8]));

(* Stage Costate at k = 7: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[7,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[7,1]) + (aQ_mpc[1,2] * aE_pred[7,2]) + (aQ_mpc[1,3] * aE_pred[7,3]) + (aQ_mpc[1,4] * aE_pred[7,4]) + (aQ_mpc[1,5] * aE_pred[7,5]) + (aQ_mpc[1,6] * aE_pred[7,6]) + (aQ_mpc[1,7] * aE_pred[7,7]) + (aQ_mpc[1,8] * aE_pred[7,8]))) + ((aA_mat[1,1] * aLambda_adj[8,1]) + (aA_mat[2,1] * aLambda_adj[8,2]) + (aA_mat[3,1] * aLambda_adj[8,3]) + (aA_mat[4,1] * aLambda_adj[8,4]) + (aA_mat[5,1] * aLambda_adj[8,5]) + (aA_mat[6,1] * aLambda_adj[8,6]) + (aA_mat[7,1] * aLambda_adj[8,7]) + (aA_mat[8,1] * aLambda_adj[8,8]));
aLambda_adj[7,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[7,1]) + (aQ_mpc[2,2] * aE_pred[7,2]) + (aQ_mpc[2,3] * aE_pred[7,3]) + (aQ_mpc[2,4] * aE_pred[7,4]) + (aQ_mpc[2,5] * aE_pred[7,5]) + (aQ_mpc[2,6] * aE_pred[7,6]) + (aQ_mpc[2,7] * aE_pred[7,7]) + (aQ_mpc[2,8] * aE_pred[7,8]))) + ((aA_mat[1,2] * aLambda_adj[8,1]) + (aA_mat[2,2] * aLambda_adj[8,2]) + (aA_mat[3,2] * aLambda_adj[8,3]) + (aA_mat[4,2] * aLambda_adj[8,4]) + (aA_mat[5,2] * aLambda_adj[8,5]) + (aA_mat[6,2] * aLambda_adj[8,6]) + (aA_mat[7,2] * aLambda_adj[8,7]) + (aA_mat[8,2] * aLambda_adj[8,8]));
aLambda_adj[7,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[7,1]) + (aQ_mpc[3,2] * aE_pred[7,2]) + (aQ_mpc[3,3] * aE_pred[7,3]) + (aQ_mpc[3,4] * aE_pred[7,4]) + (aQ_mpc[3,5] * aE_pred[7,5]) + (aQ_mpc[3,6] * aE_pred[7,6]) + (aQ_mpc[3,7] * aE_pred[7,7]) + (aQ_mpc[3,8] * aE_pred[7,8]))) + ((aA_mat[1,3] * aLambda_adj[8,1]) + (aA_mat[2,3] * aLambda_adj[8,2]) + (aA_mat[3,3] * aLambda_adj[8,3]) + (aA_mat[4,3] * aLambda_adj[8,4]) + (aA_mat[5,3] * aLambda_adj[8,5]) + (aA_mat[6,3] * aLambda_adj[8,6]) + (aA_mat[7,3] * aLambda_adj[8,7]) + (aA_mat[8,3] * aLambda_adj[8,8]));
aLambda_adj[7,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[7,1]) + (aQ_mpc[4,2] * aE_pred[7,2]) + (aQ_mpc[4,3] * aE_pred[7,3]) + (aQ_mpc[4,4] * aE_pred[7,4]) + (aQ_mpc[4,5] * aE_pred[7,5]) + (aQ_mpc[4,6] * aE_pred[7,6]) + (aQ_mpc[4,7] * aE_pred[7,7]) + (aQ_mpc[4,8] * aE_pred[7,8]))) + ((aA_mat[1,4] * aLambda_adj[8,1]) + (aA_mat[2,4] * aLambda_adj[8,2]) + (aA_mat[3,4] * aLambda_adj[8,3]) + (aA_mat[4,4] * aLambda_adj[8,4]) + (aA_mat[5,4] * aLambda_adj[8,5]) + (aA_mat[6,4] * aLambda_adj[8,6]) + (aA_mat[7,4] * aLambda_adj[8,7]) + (aA_mat[8,4] * aLambda_adj[8,8]));
aLambda_adj[7,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[7,1]) + (aQ_mpc[5,2] * aE_pred[7,2]) + (aQ_mpc[5,3] * aE_pred[7,3]) + (aQ_mpc[5,4] * aE_pred[7,4]) + (aQ_mpc[5,5] * aE_pred[7,5]) + (aQ_mpc[5,6] * aE_pred[7,6]) + (aQ_mpc[5,7] * aE_pred[7,7]) + (aQ_mpc[5,8] * aE_pred[7,8]))) + ((aA_mat[1,5] * aLambda_adj[8,1]) + (aA_mat[2,5] * aLambda_adj[8,2]) + (aA_mat[3,5] * aLambda_adj[8,3]) + (aA_mat[4,5] * aLambda_adj[8,4]) + (aA_mat[5,5] * aLambda_adj[8,5]) + (aA_mat[6,5] * aLambda_adj[8,6]) + (aA_mat[7,5] * aLambda_adj[8,7]) + (aA_mat[8,5] * aLambda_adj[8,8]));
aLambda_adj[7,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[7,1]) + (aQ_mpc[6,2] * aE_pred[7,2]) + (aQ_mpc[6,3] * aE_pred[7,3]) + (aQ_mpc[6,4] * aE_pred[7,4]) + (aQ_mpc[6,5] * aE_pred[7,5]) + (aQ_mpc[6,6] * aE_pred[7,6]) + (aQ_mpc[6,7] * aE_pred[7,7]) + (aQ_mpc[6,8] * aE_pred[7,8]))) + ((aA_mat[1,6] * aLambda_adj[8,1]) + (aA_mat[2,6] * aLambda_adj[8,2]) + (aA_mat[3,6] * aLambda_adj[8,3]) + (aA_mat[4,6] * aLambda_adj[8,4]) + (aA_mat[5,6] * aLambda_adj[8,5]) + (aA_mat[6,6] * aLambda_adj[8,6]) + (aA_mat[7,6] * aLambda_adj[8,7]) + (aA_mat[8,6] * aLambda_adj[8,8]));
aLambda_adj[7,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[7,1]) + (aQ_mpc[7,2] * aE_pred[7,2]) + (aQ_mpc[7,3] * aE_pred[7,3]) + (aQ_mpc[7,4] * aE_pred[7,4]) + (aQ_mpc[7,5] * aE_pred[7,5]) + (aQ_mpc[7,6] * aE_pred[7,6]) + (aQ_mpc[7,7] * aE_pred[7,7]) + (aQ_mpc[7,8] * aE_pred[7,8]))) + ((aA_mat[1,7] * aLambda_adj[8,1]) + (aA_mat[2,7] * aLambda_adj[8,2]) + (aA_mat[3,7] * aLambda_adj[8,3]) + (aA_mat[4,7] * aLambda_adj[8,4]) + (aA_mat[5,7] * aLambda_adj[8,5]) + (aA_mat[6,7] * aLambda_adj[8,6]) + (aA_mat[7,7] * aLambda_adj[8,7]) + (aA_mat[8,7] * aLambda_adj[8,8]));
aLambda_adj[7,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[7,1]) + (aQ_mpc[8,2] * aE_pred[7,2]) + (aQ_mpc[8,3] * aE_pred[7,3]) + (aQ_mpc[8,4] * aE_pred[7,4]) + (aQ_mpc[8,5] * aE_pred[7,5]) + (aQ_mpc[8,6] * aE_pred[7,6]) + (aQ_mpc[8,7] * aE_pred[7,7]) + (aQ_mpc[8,8] * aE_pred[7,8]))) + ((aA_mat[1,8] * aLambda_adj[8,1]) + (aA_mat[2,8] * aLambda_adj[8,2]) + (aA_mat[3,8] * aLambda_adj[8,3]) + (aA_mat[4,8] * aLambda_adj[8,4]) + (aA_mat[5,8] * aLambda_adj[8,5]) + (aA_mat[6,8] * aLambda_adj[8,6]) + (aA_mat[7,8] * aLambda_adj[8,7]) + (aA_mat[8,8] * aLambda_adj[8,8]));

(* Stage Costate at k = 6: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[6,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[6,1]) + (aQ_mpc[1,2] * aE_pred[6,2]) + (aQ_mpc[1,3] * aE_pred[6,3]) + (aQ_mpc[1,4] * aE_pred[6,4]) + (aQ_mpc[1,5] * aE_pred[6,5]) + (aQ_mpc[1,6] * aE_pred[6,6]) + (aQ_mpc[1,7] * aE_pred[6,7]) + (aQ_mpc[1,8] * aE_pred[6,8]))) + ((aA_mat[1,1] * aLambda_adj[7,1]) + (aA_mat[2,1] * aLambda_adj[7,2]) + (aA_mat[3,1] * aLambda_adj[7,3]) + (aA_mat[4,1] * aLambda_adj[7,4]) + (aA_mat[5,1] * aLambda_adj[7,5]) + (aA_mat[6,1] * aLambda_adj[7,6]) + (aA_mat[7,1] * aLambda_adj[7,7]) + (aA_mat[8,1] * aLambda_adj[7,8]));
aLambda_adj[6,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[6,1]) + (aQ_mpc[2,2] * aE_pred[6,2]) + (aQ_mpc[2,3] * aE_pred[6,3]) + (aQ_mpc[2,4] * aE_pred[6,4]) + (aQ_mpc[2,5] * aE_pred[6,5]) + (aQ_mpc[2,6] * aE_pred[6,6]) + (aQ_mpc[2,7] * aE_pred[6,7]) + (aQ_mpc[2,8] * aE_pred[6,8]))) + ((aA_mat[1,2] * aLambda_adj[7,1]) + (aA_mat[2,2] * aLambda_adj[7,2]) + (aA_mat[3,2] * aLambda_adj[7,3]) + (aA_mat[4,2] * aLambda_adj[7,4]) + (aA_mat[5,2] * aLambda_adj[7,5]) + (aA_mat[6,2] * aLambda_adj[7,6]) + (aA_mat[7,2] * aLambda_adj[7,7]) + (aA_mat[8,2] * aLambda_adj[7,8]));
aLambda_adj[6,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[6,1]) + (aQ_mpc[3,2] * aE_pred[6,2]) + (aQ_mpc[3,3] * aE_pred[6,3]) + (aQ_mpc[3,4] * aE_pred[6,4]) + (aQ_mpc[3,5] * aE_pred[6,5]) + (aQ_mpc[3,6] * aE_pred[6,6]) + (aQ_mpc[3,7] * aE_pred[6,7]) + (aQ_mpc[3,8] * aE_pred[6,8]))) + ((aA_mat[1,3] * aLambda_adj[7,1]) + (aA_mat[2,3] * aLambda_adj[7,2]) + (aA_mat[3,3] * aLambda_adj[7,3]) + (aA_mat[4,3] * aLambda_adj[7,4]) + (aA_mat[5,3] * aLambda_adj[7,5]) + (aA_mat[6,3] * aLambda_adj[7,6]) + (aA_mat[7,3] * aLambda_adj[7,7]) + (aA_mat[8,3] * aLambda_adj[7,8]));
aLambda_adj[6,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[6,1]) + (aQ_mpc[4,2] * aE_pred[6,2]) + (aQ_mpc[4,3] * aE_pred[6,3]) + (aQ_mpc[4,4] * aE_pred[6,4]) + (aQ_mpc[4,5] * aE_pred[6,5]) + (aQ_mpc[4,6] * aE_pred[6,6]) + (aQ_mpc[4,7] * aE_pred[6,7]) + (aQ_mpc[4,8] * aE_pred[6,8]))) + ((aA_mat[1,4] * aLambda_adj[7,1]) + (aA_mat[2,4] * aLambda_adj[7,2]) + (aA_mat[3,4] * aLambda_adj[7,3]) + (aA_mat[4,4] * aLambda_adj[7,4]) + (aA_mat[5,4] * aLambda_adj[7,5]) + (aA_mat[6,4] * aLambda_adj[7,6]) + (aA_mat[7,4] * aLambda_adj[7,7]) + (aA_mat[8,4] * aLambda_adj[7,8]));
aLambda_adj[6,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[6,1]) + (aQ_mpc[5,2] * aE_pred[6,2]) + (aQ_mpc[5,3] * aE_pred[6,3]) + (aQ_mpc[5,4] * aE_pred[6,4]) + (aQ_mpc[5,5] * aE_pred[6,5]) + (aQ_mpc[5,6] * aE_pred[6,6]) + (aQ_mpc[5,7] * aE_pred[6,7]) + (aQ_mpc[5,8] * aE_pred[6,8]))) + ((aA_mat[1,5] * aLambda_adj[7,1]) + (aA_mat[2,5] * aLambda_adj[7,2]) + (aA_mat[3,5] * aLambda_adj[7,3]) + (aA_mat[4,5] * aLambda_adj[7,4]) + (aA_mat[5,5] * aLambda_adj[7,5]) + (aA_mat[6,5] * aLambda_adj[7,6]) + (aA_mat[7,5] * aLambda_adj[7,7]) + (aA_mat[8,5] * aLambda_adj[7,8]));
aLambda_adj[6,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[6,1]) + (aQ_mpc[6,2] * aE_pred[6,2]) + (aQ_mpc[6,3] * aE_pred[6,3]) + (aQ_mpc[6,4] * aE_pred[6,4]) + (aQ_mpc[6,5] * aE_pred[6,5]) + (aQ_mpc[6,6] * aE_pred[6,6]) + (aQ_mpc[6,7] * aE_pred[6,7]) + (aQ_mpc[6,8] * aE_pred[6,8]))) + ((aA_mat[1,6] * aLambda_adj[7,1]) + (aA_mat[2,6] * aLambda_adj[7,2]) + (aA_mat[3,6] * aLambda_adj[7,3]) + (aA_mat[4,6] * aLambda_adj[7,4]) + (aA_mat[5,6] * aLambda_adj[7,5]) + (aA_mat[6,6] * aLambda_adj[7,6]) + (aA_mat[7,6] * aLambda_adj[7,7]) + (aA_mat[8,6] * aLambda_adj[7,8]));
aLambda_adj[6,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[6,1]) + (aQ_mpc[7,2] * aE_pred[6,2]) + (aQ_mpc[7,3] * aE_pred[6,3]) + (aQ_mpc[7,4] * aE_pred[6,4]) + (aQ_mpc[7,5] * aE_pred[6,5]) + (aQ_mpc[7,6] * aE_pred[6,6]) + (aQ_mpc[7,7] * aE_pred[6,7]) + (aQ_mpc[7,8] * aE_pred[6,8]))) + ((aA_mat[1,7] * aLambda_adj[7,1]) + (aA_mat[2,7] * aLambda_adj[7,2]) + (aA_mat[3,7] * aLambda_adj[7,3]) + (aA_mat[4,7] * aLambda_adj[7,4]) + (aA_mat[5,7] * aLambda_adj[7,5]) + (aA_mat[6,7] * aLambda_adj[7,6]) + (aA_mat[7,7] * aLambda_adj[7,7]) + (aA_mat[8,7] * aLambda_adj[7,8]));
aLambda_adj[6,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[6,1]) + (aQ_mpc[8,2] * aE_pred[6,2]) + (aQ_mpc[8,3] * aE_pred[6,3]) + (aQ_mpc[8,4] * aE_pred[6,4]) + (aQ_mpc[8,5] * aE_pred[6,5]) + (aQ_mpc[8,6] * aE_pred[6,6]) + (aQ_mpc[8,7] * aE_pred[6,7]) + (aQ_mpc[8,8] * aE_pred[6,8]))) + ((aA_mat[1,8] * aLambda_adj[7,1]) + (aA_mat[2,8] * aLambda_adj[7,2]) + (aA_mat[3,8] * aLambda_adj[7,3]) + (aA_mat[4,8] * aLambda_adj[7,4]) + (aA_mat[5,8] * aLambda_adj[7,5]) + (aA_mat[6,8] * aLambda_adj[7,6]) + (aA_mat[7,8] * aLambda_adj[7,7]) + (aA_mat[8,8] * aLambda_adj[7,8]));

(* Stage Costate at k = 5: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[5,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[5,1]) + (aQ_mpc[1,2] * aE_pred[5,2]) + (aQ_mpc[1,3] * aE_pred[5,3]) + (aQ_mpc[1,4] * aE_pred[5,4]) + (aQ_mpc[1,5] * aE_pred[5,5]) + (aQ_mpc[1,6] * aE_pred[5,6]) + (aQ_mpc[1,7] * aE_pred[5,7]) + (aQ_mpc[1,8] * aE_pred[5,8]))) + ((aA_mat[1,1] * aLambda_adj[6,1]) + (aA_mat[2,1] * aLambda_adj[6,2]) + (aA_mat[3,1] * aLambda_adj[6,3]) + (aA_mat[4,1] * aLambda_adj[6,4]) + (aA_mat[5,1] * aLambda_adj[6,5]) + (aA_mat[6,1] * aLambda_adj[6,6]) + (aA_mat[7,1] * aLambda_adj[6,7]) + (aA_mat[8,1] * aLambda_adj[6,8]));
aLambda_adj[5,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[5,1]) + (aQ_mpc[2,2] * aE_pred[5,2]) + (aQ_mpc[2,3] * aE_pred[5,3]) + (aQ_mpc[2,4] * aE_pred[5,4]) + (aQ_mpc[2,5] * aE_pred[5,5]) + (aQ_mpc[2,6] * aE_pred[5,6]) + (aQ_mpc[2,7] * aE_pred[5,7]) + (aQ_mpc[2,8] * aE_pred[5,8]))) + ((aA_mat[1,2] * aLambda_adj[6,1]) + (aA_mat[2,2] * aLambda_adj[6,2]) + (aA_mat[3,2] * aLambda_adj[6,3]) + (aA_mat[4,2] * aLambda_adj[6,4]) + (aA_mat[5,2] * aLambda_adj[6,5]) + (aA_mat[6,2] * aLambda_adj[6,6]) + (aA_mat[7,2] * aLambda_adj[6,7]) + (aA_mat[8,2] * aLambda_adj[6,8]));
aLambda_adj[5,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[5,1]) + (aQ_mpc[3,2] * aE_pred[5,2]) + (aQ_mpc[3,3] * aE_pred[5,3]) + (aQ_mpc[3,4] * aE_pred[5,4]) + (aQ_mpc[3,5] * aE_pred[5,5]) + (aQ_mpc[3,6] * aE_pred[5,6]) + (aQ_mpc[3,7] * aE_pred[5,7]) + (aQ_mpc[3,8] * aE_pred[5,8]))) + ((aA_mat[1,3] * aLambda_adj[6,1]) + (aA_mat[2,3] * aLambda_adj[6,2]) + (aA_mat[3,3] * aLambda_adj[6,3]) + (aA_mat[4,3] * aLambda_adj[6,4]) + (aA_mat[5,3] * aLambda_adj[6,5]) + (aA_mat[6,3] * aLambda_adj[6,6]) + (aA_mat[7,3] * aLambda_adj[6,7]) + (aA_mat[8,3] * aLambda_adj[6,8]));
aLambda_adj[5,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[5,1]) + (aQ_mpc[4,2] * aE_pred[5,2]) + (aQ_mpc[4,3] * aE_pred[5,3]) + (aQ_mpc[4,4] * aE_pred[5,4]) + (aQ_mpc[4,5] * aE_pred[5,5]) + (aQ_mpc[4,6] * aE_pred[5,6]) + (aQ_mpc[4,7] * aE_pred[5,7]) + (aQ_mpc[4,8] * aE_pred[5,8]))) + ((aA_mat[1,4] * aLambda_adj[6,1]) + (aA_mat[2,4] * aLambda_adj[6,2]) + (aA_mat[3,4] * aLambda_adj[6,3]) + (aA_mat[4,4] * aLambda_adj[6,4]) + (aA_mat[5,4] * aLambda_adj[6,5]) + (aA_mat[6,4] * aLambda_adj[6,6]) + (aA_mat[7,4] * aLambda_adj[6,7]) + (aA_mat[8,4] * aLambda_adj[6,8]));
aLambda_adj[5,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[5,1]) + (aQ_mpc[5,2] * aE_pred[5,2]) + (aQ_mpc[5,3] * aE_pred[5,3]) + (aQ_mpc[5,4] * aE_pred[5,4]) + (aQ_mpc[5,5] * aE_pred[5,5]) + (aQ_mpc[5,6] * aE_pred[5,6]) + (aQ_mpc[5,7] * aE_pred[5,7]) + (aQ_mpc[5,8] * aE_pred[5,8]))) + ((aA_mat[1,5] * aLambda_adj[6,1]) + (aA_mat[2,5] * aLambda_adj[6,2]) + (aA_mat[3,5] * aLambda_adj[6,3]) + (aA_mat[4,5] * aLambda_adj[6,4]) + (aA_mat[5,5] * aLambda_adj[6,5]) + (aA_mat[6,5] * aLambda_adj[6,6]) + (aA_mat[7,5] * aLambda_adj[6,7]) + (aA_mat[8,5] * aLambda_adj[6,8]));
aLambda_adj[5,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[5,1]) + (aQ_mpc[6,2] * aE_pred[5,2]) + (aQ_mpc[6,3] * aE_pred[5,3]) + (aQ_mpc[6,4] * aE_pred[5,4]) + (aQ_mpc[6,5] * aE_pred[5,5]) + (aQ_mpc[6,6] * aE_pred[5,6]) + (aQ_mpc[6,7] * aE_pred[5,7]) + (aQ_mpc[6,8] * aE_pred[5,8]))) + ((aA_mat[1,6] * aLambda_adj[6,1]) + (aA_mat[2,6] * aLambda_adj[6,2]) + (aA_mat[3,6] * aLambda_adj[6,3]) + (aA_mat[4,6] * aLambda_adj[6,4]) + (aA_mat[5,6] * aLambda_adj[6,5]) + (aA_mat[6,6] * aLambda_adj[6,6]) + (aA_mat[7,6] * aLambda_adj[6,7]) + (aA_mat[8,6] * aLambda_adj[6,8]));
aLambda_adj[5,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[5,1]) + (aQ_mpc[7,2] * aE_pred[5,2]) + (aQ_mpc[7,3] * aE_pred[5,3]) + (aQ_mpc[7,4] * aE_pred[5,4]) + (aQ_mpc[7,5] * aE_pred[5,5]) + (aQ_mpc[7,6] * aE_pred[5,6]) + (aQ_mpc[7,7] * aE_pred[5,7]) + (aQ_mpc[7,8] * aE_pred[5,8]))) + ((aA_mat[1,7] * aLambda_adj[6,1]) + (aA_mat[2,7] * aLambda_adj[6,2]) + (aA_mat[3,7] * aLambda_adj[6,3]) + (aA_mat[4,7] * aLambda_adj[6,4]) + (aA_mat[5,7] * aLambda_adj[6,5]) + (aA_mat[6,7] * aLambda_adj[6,6]) + (aA_mat[7,7] * aLambda_adj[6,7]) + (aA_mat[8,7] * aLambda_adj[6,8]));
aLambda_adj[5,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[5,1]) + (aQ_mpc[8,2] * aE_pred[5,2]) + (aQ_mpc[8,3] * aE_pred[5,3]) + (aQ_mpc[8,4] * aE_pred[5,4]) + (aQ_mpc[8,5] * aE_pred[5,5]) + (aQ_mpc[8,6] * aE_pred[5,6]) + (aQ_mpc[8,7] * aE_pred[5,7]) + (aQ_mpc[8,8] * aE_pred[5,8]))) + ((aA_mat[1,8] * aLambda_adj[6,1]) + (aA_mat[2,8] * aLambda_adj[6,2]) + (aA_mat[3,8] * aLambda_adj[6,3]) + (aA_mat[4,8] * aLambda_adj[6,4]) + (aA_mat[5,8] * aLambda_adj[6,5]) + (aA_mat[6,8] * aLambda_adj[6,6]) + (aA_mat[7,8] * aLambda_adj[6,7]) + (aA_mat[8,8] * aLambda_adj[6,8]));

(* Stage Costate at k = 4: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[4,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[4,1]) + (aQ_mpc[1,2] * aE_pred[4,2]) + (aQ_mpc[1,3] * aE_pred[4,3]) + (aQ_mpc[1,4] * aE_pred[4,4]) + (aQ_mpc[1,5] * aE_pred[4,5]) + (aQ_mpc[1,6] * aE_pred[4,6]) + (aQ_mpc[1,7] * aE_pred[4,7]) + (aQ_mpc[1,8] * aE_pred[4,8]))) + ((aA_mat[1,1] * aLambda_adj[5,1]) + (aA_mat[2,1] * aLambda_adj[5,2]) + (aA_mat[3,1] * aLambda_adj[5,3]) + (aA_mat[4,1] * aLambda_adj[5,4]) + (aA_mat[5,1] * aLambda_adj[5,5]) + (aA_mat[6,1] * aLambda_adj[5,6]) + (aA_mat[7,1] * aLambda_adj[5,7]) + (aA_mat[8,1] * aLambda_adj[5,8]));
aLambda_adj[4,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[4,1]) + (aQ_mpc[2,2] * aE_pred[4,2]) + (aQ_mpc[2,3] * aE_pred[4,3]) + (aQ_mpc[2,4] * aE_pred[4,4]) + (aQ_mpc[2,5] * aE_pred[4,5]) + (aQ_mpc[2,6] * aE_pred[4,6]) + (aQ_mpc[2,7] * aE_pred[4,7]) + (aQ_mpc[2,8] * aE_pred[4,8]))) + ((aA_mat[1,2] * aLambda_adj[5,1]) + (aA_mat[2,2] * aLambda_adj[5,2]) + (aA_mat[3,2] * aLambda_adj[5,3]) + (aA_mat[4,2] * aLambda_adj[5,4]) + (aA_mat[5,2] * aLambda_adj[5,5]) + (aA_mat[6,2] * aLambda_adj[5,6]) + (aA_mat[7,2] * aLambda_adj[5,7]) + (aA_mat[8,2] * aLambda_adj[5,8]));
aLambda_adj[4,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[4,1]) + (aQ_mpc[3,2] * aE_pred[4,2]) + (aQ_mpc[3,3] * aE_pred[4,3]) + (aQ_mpc[3,4] * aE_pred[4,4]) + (aQ_mpc[3,5] * aE_pred[4,5]) + (aQ_mpc[3,6] * aE_pred[4,6]) + (aQ_mpc[3,7] * aE_pred[4,7]) + (aQ_mpc[3,8] * aE_pred[4,8]))) + ((aA_mat[1,3] * aLambda_adj[5,1]) + (aA_mat[2,3] * aLambda_adj[5,2]) + (aA_mat[3,3] * aLambda_adj[5,3]) + (aA_mat[4,3] * aLambda_adj[5,4]) + (aA_mat[5,3] * aLambda_adj[5,5]) + (aA_mat[6,3] * aLambda_adj[5,6]) + (aA_mat[7,3] * aLambda_adj[5,7]) + (aA_mat[8,3] * aLambda_adj[5,8]));
aLambda_adj[4,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[4,1]) + (aQ_mpc[4,2] * aE_pred[4,2]) + (aQ_mpc[4,3] * aE_pred[4,3]) + (aQ_mpc[4,4] * aE_pred[4,4]) + (aQ_mpc[4,5] * aE_pred[4,5]) + (aQ_mpc[4,6] * aE_pred[4,6]) + (aQ_mpc[4,7] * aE_pred[4,7]) + (aQ_mpc[4,8] * aE_pred[4,8]))) + ((aA_mat[1,4] * aLambda_adj[5,1]) + (aA_mat[2,4] * aLambda_adj[5,2]) + (aA_mat[3,4] * aLambda_adj[5,3]) + (aA_mat[4,4] * aLambda_adj[5,4]) + (aA_mat[5,4] * aLambda_adj[5,5]) + (aA_mat[6,4] * aLambda_adj[5,6]) + (aA_mat[7,4] * aLambda_adj[5,7]) + (aA_mat[8,4] * aLambda_adj[5,8]));
aLambda_adj[4,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[4,1]) + (aQ_mpc[5,2] * aE_pred[4,2]) + (aQ_mpc[5,3] * aE_pred[4,3]) + (aQ_mpc[5,4] * aE_pred[4,4]) + (aQ_mpc[5,5] * aE_pred[4,5]) + (aQ_mpc[5,6] * aE_pred[4,6]) + (aQ_mpc[5,7] * aE_pred[4,7]) + (aQ_mpc[5,8] * aE_pred[4,8]))) + ((aA_mat[1,5] * aLambda_adj[5,1]) + (aA_mat[2,5] * aLambda_adj[5,2]) + (aA_mat[3,5] * aLambda_adj[5,3]) + (aA_mat[4,5] * aLambda_adj[5,4]) + (aA_mat[5,5] * aLambda_adj[5,5]) + (aA_mat[6,5] * aLambda_adj[5,6]) + (aA_mat[7,5] * aLambda_adj[5,7]) + (aA_mat[8,5] * aLambda_adj[5,8]));
aLambda_adj[4,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[4,1]) + (aQ_mpc[6,2] * aE_pred[4,2]) + (aQ_mpc[6,3] * aE_pred[4,3]) + (aQ_mpc[6,4] * aE_pred[4,4]) + (aQ_mpc[6,5] * aE_pred[4,5]) + (aQ_mpc[6,6] * aE_pred[4,6]) + (aQ_mpc[6,7] * aE_pred[4,7]) + (aQ_mpc[6,8] * aE_pred[4,8]))) + ((aA_mat[1,6] * aLambda_adj[5,1]) + (aA_mat[2,6] * aLambda_adj[5,2]) + (aA_mat[3,6] * aLambda_adj[5,3]) + (aA_mat[4,6] * aLambda_adj[5,4]) + (aA_mat[5,6] * aLambda_adj[5,5]) + (aA_mat[6,6] * aLambda_adj[5,6]) + (aA_mat[7,6] * aLambda_adj[5,7]) + (aA_mat[8,6] * aLambda_adj[5,8]));
aLambda_adj[4,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[4,1]) + (aQ_mpc[7,2] * aE_pred[4,2]) + (aQ_mpc[7,3] * aE_pred[4,3]) + (aQ_mpc[7,4] * aE_pred[4,4]) + (aQ_mpc[7,5] * aE_pred[4,5]) + (aQ_mpc[7,6] * aE_pred[4,6]) + (aQ_mpc[7,7] * aE_pred[4,7]) + (aQ_mpc[7,8] * aE_pred[4,8]))) + ((aA_mat[1,7] * aLambda_adj[5,1]) + (aA_mat[2,7] * aLambda_adj[5,2]) + (aA_mat[3,7] * aLambda_adj[5,3]) + (aA_mat[4,7] * aLambda_adj[5,4]) + (aA_mat[5,7] * aLambda_adj[5,5]) + (aA_mat[6,7] * aLambda_adj[5,6]) + (aA_mat[7,7] * aLambda_adj[5,7]) + (aA_mat[8,7] * aLambda_adj[5,8]));
aLambda_adj[4,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[4,1]) + (aQ_mpc[8,2] * aE_pred[4,2]) + (aQ_mpc[8,3] * aE_pred[4,3]) + (aQ_mpc[8,4] * aE_pred[4,4]) + (aQ_mpc[8,5] * aE_pred[4,5]) + (aQ_mpc[8,6] * aE_pred[4,6]) + (aQ_mpc[8,7] * aE_pred[4,7]) + (aQ_mpc[8,8] * aE_pred[4,8]))) + ((aA_mat[1,8] * aLambda_adj[5,1]) + (aA_mat[2,8] * aLambda_adj[5,2]) + (aA_mat[3,8] * aLambda_adj[5,3]) + (aA_mat[4,8] * aLambda_adj[5,4]) + (aA_mat[5,8] * aLambda_adj[5,5]) + (aA_mat[6,8] * aLambda_adj[5,6]) + (aA_mat[7,8] * aLambda_adj[5,7]) + (aA_mat[8,8] * aLambda_adj[5,8]));

(* Stage Costate at k = 3: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[3,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[3,1]) + (aQ_mpc[1,2] * aE_pred[3,2]) + (aQ_mpc[1,3] * aE_pred[3,3]) + (aQ_mpc[1,4] * aE_pred[3,4]) + (aQ_mpc[1,5] * aE_pred[3,5]) + (aQ_mpc[1,6] * aE_pred[3,6]) + (aQ_mpc[1,7] * aE_pred[3,7]) + (aQ_mpc[1,8] * aE_pred[3,8]))) + ((aA_mat[1,1] * aLambda_adj[4,1]) + (aA_mat[2,1] * aLambda_adj[4,2]) + (aA_mat[3,1] * aLambda_adj[4,3]) + (aA_mat[4,1] * aLambda_adj[4,4]) + (aA_mat[5,1] * aLambda_adj[4,5]) + (aA_mat[6,1] * aLambda_adj[4,6]) + (aA_mat[7,1] * aLambda_adj[4,7]) + (aA_mat[8,1] * aLambda_adj[4,8]));
aLambda_adj[3,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[3,1]) + (aQ_mpc[2,2] * aE_pred[3,2]) + (aQ_mpc[2,3] * aE_pred[3,3]) + (aQ_mpc[2,4] * aE_pred[3,4]) + (aQ_mpc[2,5] * aE_pred[3,5]) + (aQ_mpc[2,6] * aE_pred[3,6]) + (aQ_mpc[2,7] * aE_pred[3,7]) + (aQ_mpc[2,8] * aE_pred[3,8]))) + ((aA_mat[1,2] * aLambda_adj[4,1]) + (aA_mat[2,2] * aLambda_adj[4,2]) + (aA_mat[3,2] * aLambda_adj[4,3]) + (aA_mat[4,2] * aLambda_adj[4,4]) + (aA_mat[5,2] * aLambda_adj[4,5]) + (aA_mat[6,2] * aLambda_adj[4,6]) + (aA_mat[7,2] * aLambda_adj[4,7]) + (aA_mat[8,2] * aLambda_adj[4,8]));
aLambda_adj[3,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[3,1]) + (aQ_mpc[3,2] * aE_pred[3,2]) + (aQ_mpc[3,3] * aE_pred[3,3]) + (aQ_mpc[3,4] * aE_pred[3,4]) + (aQ_mpc[3,5] * aE_pred[3,5]) + (aQ_mpc[3,6] * aE_pred[3,6]) + (aQ_mpc[3,7] * aE_pred[3,7]) + (aQ_mpc[3,8] * aE_pred[3,8]))) + ((aA_mat[1,3] * aLambda_adj[4,1]) + (aA_mat[2,3] * aLambda_adj[4,2]) + (aA_mat[3,3] * aLambda_adj[4,3]) + (aA_mat[4,3] * aLambda_adj[4,4]) + (aA_mat[5,3] * aLambda_adj[4,5]) + (aA_mat[6,3] * aLambda_adj[4,6]) + (aA_mat[7,3] * aLambda_adj[4,7]) + (aA_mat[8,3] * aLambda_adj[4,8]));
aLambda_adj[3,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[3,1]) + (aQ_mpc[4,2] * aE_pred[3,2]) + (aQ_mpc[4,3] * aE_pred[3,3]) + (aQ_mpc[4,4] * aE_pred[3,4]) + (aQ_mpc[4,5] * aE_pred[3,5]) + (aQ_mpc[4,6] * aE_pred[3,6]) + (aQ_mpc[4,7] * aE_pred[3,7]) + (aQ_mpc[4,8] * aE_pred[3,8]))) + ((aA_mat[1,4] * aLambda_adj[4,1]) + (aA_mat[2,4] * aLambda_adj[4,2]) + (aA_mat[3,4] * aLambda_adj[4,3]) + (aA_mat[4,4] * aLambda_adj[4,4]) + (aA_mat[5,4] * aLambda_adj[4,5]) + (aA_mat[6,4] * aLambda_adj[4,6]) + (aA_mat[7,4] * aLambda_adj[4,7]) + (aA_mat[8,4] * aLambda_adj[4,8]));
aLambda_adj[3,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[3,1]) + (aQ_mpc[5,2] * aE_pred[3,2]) + (aQ_mpc[5,3] * aE_pred[3,3]) + (aQ_mpc[5,4] * aE_pred[3,4]) + (aQ_mpc[5,5] * aE_pred[3,5]) + (aQ_mpc[5,6] * aE_pred[3,6]) + (aQ_mpc[5,7] * aE_pred[3,7]) + (aQ_mpc[5,8] * aE_pred[3,8]))) + ((aA_mat[1,5] * aLambda_adj[4,1]) + (aA_mat[2,5] * aLambda_adj[4,2]) + (aA_mat[3,5] * aLambda_adj[4,3]) + (aA_mat[4,5] * aLambda_adj[4,4]) + (aA_mat[5,5] * aLambda_adj[4,5]) + (aA_mat[6,5] * aLambda_adj[4,6]) + (aA_mat[7,5] * aLambda_adj[4,7]) + (aA_mat[8,5] * aLambda_adj[4,8]));
aLambda_adj[3,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[3,1]) + (aQ_mpc[6,2] * aE_pred[3,2]) + (aQ_mpc[6,3] * aE_pred[3,3]) + (aQ_mpc[6,4] * aE_pred[3,4]) + (aQ_mpc[6,5] * aE_pred[3,5]) + (aQ_mpc[6,6] * aE_pred[3,6]) + (aQ_mpc[6,7] * aE_pred[3,7]) + (aQ_mpc[6,8] * aE_pred[3,8]))) + ((aA_mat[1,6] * aLambda_adj[4,1]) + (aA_mat[2,6] * aLambda_adj[4,2]) + (aA_mat[3,6] * aLambda_adj[4,3]) + (aA_mat[4,6] * aLambda_adj[4,4]) + (aA_mat[5,6] * aLambda_adj[4,5]) + (aA_mat[6,6] * aLambda_adj[4,6]) + (aA_mat[7,6] * aLambda_adj[4,7]) + (aA_mat[8,6] * aLambda_adj[4,8]));
aLambda_adj[3,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[3,1]) + (aQ_mpc[7,2] * aE_pred[3,2]) + (aQ_mpc[7,3] * aE_pred[3,3]) + (aQ_mpc[7,4] * aE_pred[3,4]) + (aQ_mpc[7,5] * aE_pred[3,5]) + (aQ_mpc[7,6] * aE_pred[3,6]) + (aQ_mpc[7,7] * aE_pred[3,7]) + (aQ_mpc[7,8] * aE_pred[3,8]))) + ((aA_mat[1,7] * aLambda_adj[4,1]) + (aA_mat[2,7] * aLambda_adj[4,2]) + (aA_mat[3,7] * aLambda_adj[4,3]) + (aA_mat[4,7] * aLambda_adj[4,4]) + (aA_mat[5,7] * aLambda_adj[4,5]) + (aA_mat[6,7] * aLambda_adj[4,6]) + (aA_mat[7,7] * aLambda_adj[4,7]) + (aA_mat[8,7] * aLambda_adj[4,8]));
aLambda_adj[3,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[3,1]) + (aQ_mpc[8,2] * aE_pred[3,2]) + (aQ_mpc[8,3] * aE_pred[3,3]) + (aQ_mpc[8,4] * aE_pred[3,4]) + (aQ_mpc[8,5] * aE_pred[3,5]) + (aQ_mpc[8,6] * aE_pred[3,6]) + (aQ_mpc[8,7] * aE_pred[3,7]) + (aQ_mpc[8,8] * aE_pred[3,8]))) + ((aA_mat[1,8] * aLambda_adj[4,1]) + (aA_mat[2,8] * aLambda_adj[4,2]) + (aA_mat[3,8] * aLambda_adj[4,3]) + (aA_mat[4,8] * aLambda_adj[4,4]) + (aA_mat[5,8] * aLambda_adj[4,5]) + (aA_mat[6,8] * aLambda_adj[4,6]) + (aA_mat[7,8] * aLambda_adj[4,7]) + (aA_mat[8,8] * aLambda_adj[4,8]));

(* Stage Costate at k = 2: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[2,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[2,1]) + (aQ_mpc[1,2] * aE_pred[2,2]) + (aQ_mpc[1,3] * aE_pred[2,3]) + (aQ_mpc[1,4] * aE_pred[2,4]) + (aQ_mpc[1,5] * aE_pred[2,5]) + (aQ_mpc[1,6] * aE_pred[2,6]) + (aQ_mpc[1,7] * aE_pred[2,7]) + (aQ_mpc[1,8] * aE_pred[2,8]))) + ((aA_mat[1,1] * aLambda_adj[3,1]) + (aA_mat[2,1] * aLambda_adj[3,2]) + (aA_mat[3,1] * aLambda_adj[3,3]) + (aA_mat[4,1] * aLambda_adj[3,4]) + (aA_mat[5,1] * aLambda_adj[3,5]) + (aA_mat[6,1] * aLambda_adj[3,6]) + (aA_mat[7,1] * aLambda_adj[3,7]) + (aA_mat[8,1] * aLambda_adj[3,8]));
aLambda_adj[2,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[2,1]) + (aQ_mpc[2,2] * aE_pred[2,2]) + (aQ_mpc[2,3] * aE_pred[2,3]) + (aQ_mpc[2,4] * aE_pred[2,4]) + (aQ_mpc[2,5] * aE_pred[2,5]) + (aQ_mpc[2,6] * aE_pred[2,6]) + (aQ_mpc[2,7] * aE_pred[2,7]) + (aQ_mpc[2,8] * aE_pred[2,8]))) + ((aA_mat[1,2] * aLambda_adj[3,1]) + (aA_mat[2,2] * aLambda_adj[3,2]) + (aA_mat[3,2] * aLambda_adj[3,3]) + (aA_mat[4,2] * aLambda_adj[3,4]) + (aA_mat[5,2] * aLambda_adj[3,5]) + (aA_mat[6,2] * aLambda_adj[3,6]) + (aA_mat[7,2] * aLambda_adj[3,7]) + (aA_mat[8,2] * aLambda_adj[3,8]));
aLambda_adj[2,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[2,1]) + (aQ_mpc[3,2] * aE_pred[2,2]) + (aQ_mpc[3,3] * aE_pred[2,3]) + (aQ_mpc[3,4] * aE_pred[2,4]) + (aQ_mpc[3,5] * aE_pred[2,5]) + (aQ_mpc[3,6] * aE_pred[2,6]) + (aQ_mpc[3,7] * aE_pred[2,7]) + (aQ_mpc[3,8] * aE_pred[2,8]))) + ((aA_mat[1,3] * aLambda_adj[3,1]) + (aA_mat[2,3] * aLambda_adj[3,2]) + (aA_mat[3,3] * aLambda_adj[3,3]) + (aA_mat[4,3] * aLambda_adj[3,4]) + (aA_mat[5,3] * aLambda_adj[3,5]) + (aA_mat[6,3] * aLambda_adj[3,6]) + (aA_mat[7,3] * aLambda_adj[3,7]) + (aA_mat[8,3] * aLambda_adj[3,8]));
aLambda_adj[2,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[2,1]) + (aQ_mpc[4,2] * aE_pred[2,2]) + (aQ_mpc[4,3] * aE_pred[2,3]) + (aQ_mpc[4,4] * aE_pred[2,4]) + (aQ_mpc[4,5] * aE_pred[2,5]) + (aQ_mpc[4,6] * aE_pred[2,6]) + (aQ_mpc[4,7] * aE_pred[2,7]) + (aQ_mpc[4,8] * aE_pred[2,8]))) + ((aA_mat[1,4] * aLambda_adj[3,1]) + (aA_mat[2,4] * aLambda_adj[3,2]) + (aA_mat[3,4] * aLambda_adj[3,3]) + (aA_mat[4,4] * aLambda_adj[3,4]) + (aA_mat[5,4] * aLambda_adj[3,5]) + (aA_mat[6,4] * aLambda_adj[3,6]) + (aA_mat[7,4] * aLambda_adj[3,7]) + (aA_mat[8,4] * aLambda_adj[3,8]));
aLambda_adj[2,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[2,1]) + (aQ_mpc[5,2] * aE_pred[2,2]) + (aQ_mpc[5,3] * aE_pred[2,3]) + (aQ_mpc[5,4] * aE_pred[2,4]) + (aQ_mpc[5,5] * aE_pred[2,5]) + (aQ_mpc[5,6] * aE_pred[2,6]) + (aQ_mpc[5,7] * aE_pred[2,7]) + (aQ_mpc[5,8] * aE_pred[2,8]))) + ((aA_mat[1,5] * aLambda_adj[3,1]) + (aA_mat[2,5] * aLambda_adj[3,2]) + (aA_mat[3,5] * aLambda_adj[3,3]) + (aA_mat[4,5] * aLambda_adj[3,4]) + (aA_mat[5,5] * aLambda_adj[3,5]) + (aA_mat[6,5] * aLambda_adj[3,6]) + (aA_mat[7,5] * aLambda_adj[3,7]) + (aA_mat[8,5] * aLambda_adj[3,8]));
aLambda_adj[2,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[2,1]) + (aQ_mpc[6,2] * aE_pred[2,2]) + (aQ_mpc[6,3] * aE_pred[2,3]) + (aQ_mpc[6,4] * aE_pred[2,4]) + (aQ_mpc[6,5] * aE_pred[2,5]) + (aQ_mpc[6,6] * aE_pred[2,6]) + (aQ_mpc[6,7] * aE_pred[2,7]) + (aQ_mpc[6,8] * aE_pred[2,8]))) + ((aA_mat[1,6] * aLambda_adj[3,1]) + (aA_mat[2,6] * aLambda_adj[3,2]) + (aA_mat[3,6] * aLambda_adj[3,3]) + (aA_mat[4,6] * aLambda_adj[3,4]) + (aA_mat[5,6] * aLambda_adj[3,5]) + (aA_mat[6,6] * aLambda_adj[3,6]) + (aA_mat[7,6] * aLambda_adj[3,7]) + (aA_mat[8,6] * aLambda_adj[3,8]));
aLambda_adj[2,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[2,1]) + (aQ_mpc[7,2] * aE_pred[2,2]) + (aQ_mpc[7,3] * aE_pred[2,3]) + (aQ_mpc[7,4] * aE_pred[2,4]) + (aQ_mpc[7,5] * aE_pred[2,5]) + (aQ_mpc[7,6] * aE_pred[2,6]) + (aQ_mpc[7,7] * aE_pred[2,7]) + (aQ_mpc[7,8] * aE_pred[2,8]))) + ((aA_mat[1,7] * aLambda_adj[3,1]) + (aA_mat[2,7] * aLambda_adj[3,2]) + (aA_mat[3,7] * aLambda_adj[3,3]) + (aA_mat[4,7] * aLambda_adj[3,4]) + (aA_mat[5,7] * aLambda_adj[3,5]) + (aA_mat[6,7] * aLambda_adj[3,6]) + (aA_mat[7,7] * aLambda_adj[3,7]) + (aA_mat[8,7] * aLambda_adj[3,8]));
aLambda_adj[2,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[2,1]) + (aQ_mpc[8,2] * aE_pred[2,2]) + (aQ_mpc[8,3] * aE_pred[2,3]) + (aQ_mpc[8,4] * aE_pred[2,4]) + (aQ_mpc[8,5] * aE_pred[2,5]) + (aQ_mpc[8,6] * aE_pred[2,6]) + (aQ_mpc[8,7] * aE_pred[2,7]) + (aQ_mpc[8,8] * aE_pred[2,8]))) + ((aA_mat[1,8] * aLambda_adj[3,1]) + (aA_mat[2,8] * aLambda_adj[3,2]) + (aA_mat[3,8] * aLambda_adj[3,3]) + (aA_mat[4,8] * aLambda_adj[3,4]) + (aA_mat[5,8] * aLambda_adj[3,5]) + (aA_mat[6,8] * aLambda_adj[3,6]) + (aA_mat[7,8] * aLambda_adj[3,7]) + (aA_mat[8,8] * aLambda_adj[3,8]));

(* Stage Costate at k = 1: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)
aLambda_adj[1,1] := (2.0 * ((aQ_mpc[1,1] * aE_pred[1,1]) + (aQ_mpc[1,2] * aE_pred[1,2]) + (aQ_mpc[1,3] * aE_pred[1,3]) + (aQ_mpc[1,4] * aE_pred[1,4]) + (aQ_mpc[1,5] * aE_pred[1,5]) + (aQ_mpc[1,6] * aE_pred[1,6]) + (aQ_mpc[1,7] * aE_pred[1,7]) + (aQ_mpc[1,8] * aE_pred[1,8]))) + ((aA_mat[1,1] * aLambda_adj[2,1]) + (aA_mat[2,1] * aLambda_adj[2,2]) + (aA_mat[3,1] * aLambda_adj[2,3]) + (aA_mat[4,1] * aLambda_adj[2,4]) + (aA_mat[5,1] * aLambda_adj[2,5]) + (aA_mat[6,1] * aLambda_adj[2,6]) + (aA_mat[7,1] * aLambda_adj[2,7]) + (aA_mat[8,1] * aLambda_adj[2,8]));
aLambda_adj[1,2] := (2.0 * ((aQ_mpc[2,1] * aE_pred[1,1]) + (aQ_mpc[2,2] * aE_pred[1,2]) + (aQ_mpc[2,3] * aE_pred[1,3]) + (aQ_mpc[2,4] * aE_pred[1,4]) + (aQ_mpc[2,5] * aE_pred[1,5]) + (aQ_mpc[2,6] * aE_pred[1,6]) + (aQ_mpc[2,7] * aE_pred[1,7]) + (aQ_mpc[2,8] * aE_pred[1,8]))) + ((aA_mat[1,2] * aLambda_adj[2,1]) + (aA_mat[2,2] * aLambda_adj[2,2]) + (aA_mat[3,2] * aLambda_adj[2,3]) + (aA_mat[4,2] * aLambda_adj[2,4]) + (aA_mat[5,2] * aLambda_adj[2,5]) + (aA_mat[6,2] * aLambda_adj[2,6]) + (aA_mat[7,2] * aLambda_adj[2,7]) + (aA_mat[8,2] * aLambda_adj[2,8]));
aLambda_adj[1,3] := (2.0 * ((aQ_mpc[3,1] * aE_pred[1,1]) + (aQ_mpc[3,2] * aE_pred[1,2]) + (aQ_mpc[3,3] * aE_pred[1,3]) + (aQ_mpc[3,4] * aE_pred[1,4]) + (aQ_mpc[3,5] * aE_pred[1,5]) + (aQ_mpc[3,6] * aE_pred[1,6]) + (aQ_mpc[3,7] * aE_pred[1,7]) + (aQ_mpc[3,8] * aE_pred[1,8]))) + ((aA_mat[1,3] * aLambda_adj[2,1]) + (aA_mat[2,3] * aLambda_adj[2,2]) + (aA_mat[3,3] * aLambda_adj[2,3]) + (aA_mat[4,3] * aLambda_adj[2,4]) + (aA_mat[5,3] * aLambda_adj[2,5]) + (aA_mat[6,3] * aLambda_adj[2,6]) + (aA_mat[7,3] * aLambda_adj[2,7]) + (aA_mat[8,3] * aLambda_adj[2,8]));
aLambda_adj[1,4] := (2.0 * ((aQ_mpc[4,1] * aE_pred[1,1]) + (aQ_mpc[4,2] * aE_pred[1,2]) + (aQ_mpc[4,3] * aE_pred[1,3]) + (aQ_mpc[4,4] * aE_pred[1,4]) + (aQ_mpc[4,5] * aE_pred[1,5]) + (aQ_mpc[4,6] * aE_pred[1,6]) + (aQ_mpc[4,7] * aE_pred[1,7]) + (aQ_mpc[4,8] * aE_pred[1,8]))) + ((aA_mat[1,4] * aLambda_adj[2,1]) + (aA_mat[2,4] * aLambda_adj[2,2]) + (aA_mat[3,4] * aLambda_adj[2,3]) + (aA_mat[4,4] * aLambda_adj[2,4]) + (aA_mat[5,4] * aLambda_adj[2,5]) + (aA_mat[6,4] * aLambda_adj[2,6]) + (aA_mat[7,4] * aLambda_adj[2,7]) + (aA_mat[8,4] * aLambda_adj[2,8]));
aLambda_adj[1,5] := (2.0 * ((aQ_mpc[5,1] * aE_pred[1,1]) + (aQ_mpc[5,2] * aE_pred[1,2]) + (aQ_mpc[5,3] * aE_pred[1,3]) + (aQ_mpc[5,4] * aE_pred[1,4]) + (aQ_mpc[5,5] * aE_pred[1,5]) + (aQ_mpc[5,6] * aE_pred[1,6]) + (aQ_mpc[5,7] * aE_pred[1,7]) + (aQ_mpc[5,8] * aE_pred[1,8]))) + ((aA_mat[1,5] * aLambda_adj[2,1]) + (aA_mat[2,5] * aLambda_adj[2,2]) + (aA_mat[3,5] * aLambda_adj[2,3]) + (aA_mat[4,5] * aLambda_adj[2,4]) + (aA_mat[5,5] * aLambda_adj[2,5]) + (aA_mat[6,5] * aLambda_adj[2,6]) + (aA_mat[7,5] * aLambda_adj[2,7]) + (aA_mat[8,5] * aLambda_adj[2,8]));
aLambda_adj[1,6] := (2.0 * ((aQ_mpc[6,1] * aE_pred[1,1]) + (aQ_mpc[6,2] * aE_pred[1,2]) + (aQ_mpc[6,3] * aE_pred[1,3]) + (aQ_mpc[6,4] * aE_pred[1,4]) + (aQ_mpc[6,5] * aE_pred[1,5]) + (aQ_mpc[6,6] * aE_pred[1,6]) + (aQ_mpc[6,7] * aE_pred[1,7]) + (aQ_mpc[6,8] * aE_pred[1,8]))) + ((aA_mat[1,6] * aLambda_adj[2,1]) + (aA_mat[2,6] * aLambda_adj[2,2]) + (aA_mat[3,6] * aLambda_adj[2,3]) + (aA_mat[4,6] * aLambda_adj[2,4]) + (aA_mat[5,6] * aLambda_adj[2,5]) + (aA_mat[6,6] * aLambda_adj[2,6]) + (aA_mat[7,6] * aLambda_adj[2,7]) + (aA_mat[8,6] * aLambda_adj[2,8]));
aLambda_adj[1,7] := (2.0 * ((aQ_mpc[7,1] * aE_pred[1,1]) + (aQ_mpc[7,2] * aE_pred[1,2]) + (aQ_mpc[7,3] * aE_pred[1,3]) + (aQ_mpc[7,4] * aE_pred[1,4]) + (aQ_mpc[7,5] * aE_pred[1,5]) + (aQ_mpc[7,6] * aE_pred[1,6]) + (aQ_mpc[7,7] * aE_pred[1,7]) + (aQ_mpc[7,8] * aE_pred[1,8]))) + ((aA_mat[1,7] * aLambda_adj[2,1]) + (aA_mat[2,7] * aLambda_adj[2,2]) + (aA_mat[3,7] * aLambda_adj[2,3]) + (aA_mat[4,7] * aLambda_adj[2,4]) + (aA_mat[5,7] * aLambda_adj[2,5]) + (aA_mat[6,7] * aLambda_adj[2,6]) + (aA_mat[7,7] * aLambda_adj[2,7]) + (aA_mat[8,7] * aLambda_adj[2,8]));
aLambda_adj[1,8] := (2.0 * ((aQ_mpc[8,1] * aE_pred[1,1]) + (aQ_mpc[8,2] * aE_pred[1,2]) + (aQ_mpc[8,3] * aE_pred[1,3]) + (aQ_mpc[8,4] * aE_pred[1,4]) + (aQ_mpc[8,5] * aE_pred[1,5]) + (aQ_mpc[8,6] * aE_pred[1,6]) + (aQ_mpc[8,7] * aE_pred[1,7]) + (aQ_mpc[8,8] * aE_pred[1,8]))) + ((aA_mat[1,8] * aLambda_adj[2,1]) + (aA_mat[2,8] * aLambda_adj[2,2]) + (aA_mat[3,8] * aLambda_adj[2,3]) + (aA_mat[4,8] * aLambda_adj[2,4]) + (aA_mat[5,8] * aLambda_adj[2,5]) + (aA_mat[6,8] * aLambda_adj[2,6]) + (aA_mat[7,8] * aLambda_adj[2,7]) + (aA_mat[8,8] * aLambda_adj[2,8]));

(* --- Pass 1.C: Explicit Gradient Descent, Box & Slew Projection --- *)
(* Control Gradient & Projection at Horizon k = 1 *)
aGrad_u[1,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[1,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[1,1] - arU_curr[1]) - (aU_seq[2,1] - aU_seq[1,1]))) + ((aB_mat[1,1] * aLambda_adj[1,1]) + (aB_mat[2,1] * aLambda_adj[1,2]) + (aB_mat[3,1] * aLambda_adj[1,3]) + (aB_mat[4,1] * aLambda_adj[1,4]) + (aB_mat[5,1] * aLambda_adj[1,5]) + (aB_mat[6,1] * aLambda_adj[1,6]) + (aB_mat[7,1] * aLambda_adj[1,7]) + (aB_mat[8,1] * aLambda_adj[1,8]));
aU_seq[1,1] := aU_seq[1,1] - (rMPC_PGD_StepSize * aGrad_u[1,1]);
IF aU_seq[1,1] < arU_min[1] THEN
    aU_seq[1,1] := arU_min[1];
ELSIF aU_seq[1,1] > arU_max[1] THEN
    aU_seq[1,1] := arU_max[1];
END_IF;
IF (aU_seq[1,1] - arU_curr[1]) > arDU_max[1] THEN
    aU_seq[1,1] := arU_curr[1] + arDU_max[1];
ELSIF (arU_curr[1] - aU_seq[1,1]) > arDU_max[1] THEN
    aU_seq[1,1] := arU_curr[1] - arDU_max[1];
END_IF;
aGrad_u[1,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[1,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[1,2] - arU_curr[2]) - (aU_seq[2,2] - aU_seq[1,2]))) + ((aB_mat[1,2] * aLambda_adj[1,1]) + (aB_mat[2,2] * aLambda_adj[1,2]) + (aB_mat[3,2] * aLambda_adj[1,3]) + (aB_mat[4,2] * aLambda_adj[1,4]) + (aB_mat[5,2] * aLambda_adj[1,5]) + (aB_mat[6,2] * aLambda_adj[1,6]) + (aB_mat[7,2] * aLambda_adj[1,7]) + (aB_mat[8,2] * aLambda_adj[1,8]));
aU_seq[1,2] := aU_seq[1,2] - (rMPC_PGD_StepSize * aGrad_u[1,2]);
IF aU_seq[1,2] < arU_min[2] THEN
    aU_seq[1,2] := arU_min[2];
ELSIF aU_seq[1,2] > arU_max[2] THEN
    aU_seq[1,2] := arU_max[2];
END_IF;
IF (aU_seq[1,2] - arU_curr[2]) > arDU_max[2] THEN
    aU_seq[1,2] := arU_curr[2] + arDU_max[2];
ELSIF (arU_curr[2] - aU_seq[1,2]) > arDU_max[2] THEN
    aU_seq[1,2] := arU_curr[2] - arDU_max[2];
END_IF;
aGrad_u[1,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[1,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[1,3] - arU_curr[3]) - (aU_seq[2,3] - aU_seq[1,3]))) + ((aB_mat[1,3] * aLambda_adj[1,1]) + (aB_mat[2,3] * aLambda_adj[1,2]) + (aB_mat[3,3] * aLambda_adj[1,3]) + (aB_mat[4,3] * aLambda_adj[1,4]) + (aB_mat[5,3] * aLambda_adj[1,5]) + (aB_mat[6,3] * aLambda_adj[1,6]) + (aB_mat[7,3] * aLambda_adj[1,7]) + (aB_mat[8,3] * aLambda_adj[1,8]));
aU_seq[1,3] := aU_seq[1,3] - (rMPC_PGD_StepSize * aGrad_u[1,3]);
IF aU_seq[1,3] < arU_min[3] THEN
    aU_seq[1,3] := arU_min[3];
ELSIF aU_seq[1,3] > arU_max[3] THEN
    aU_seq[1,3] := arU_max[3];
END_IF;
IF (aU_seq[1,3] - arU_curr[3]) > arDU_max[3] THEN
    aU_seq[1,3] := arU_curr[3] + arDU_max[3];
ELSIF (arU_curr[3] - aU_seq[1,3]) > arDU_max[3] THEN
    aU_seq[1,3] := arU_curr[3] - arDU_max[3];
END_IF;
aGrad_u[1,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[1,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[1,4] - arU_curr[4]) - (aU_seq[2,4] - aU_seq[1,4]))) + ((aB_mat[1,4] * aLambda_adj[1,1]) + (aB_mat[2,4] * aLambda_adj[1,2]) + (aB_mat[3,4] * aLambda_adj[1,3]) + (aB_mat[4,4] * aLambda_adj[1,4]) + (aB_mat[5,4] * aLambda_adj[1,5]) + (aB_mat[6,4] * aLambda_adj[1,6]) + (aB_mat[7,4] * aLambda_adj[1,7]) + (aB_mat[8,4] * aLambda_adj[1,8]));
aU_seq[1,4] := aU_seq[1,4] - (rMPC_PGD_StepSize * aGrad_u[1,4]);
IF aU_seq[1,4] < arU_min[4] THEN
    aU_seq[1,4] := arU_min[4];
ELSIF aU_seq[1,4] > arU_max[4] THEN
    aU_seq[1,4] := arU_max[4];
END_IF;
IF (aU_seq[1,4] - arU_curr[4]) > arDU_max[4] THEN
    aU_seq[1,4] := arU_curr[4] + arDU_max[4];
ELSIF (arU_curr[4] - aU_seq[1,4]) > arDU_max[4] THEN
    aU_seq[1,4] := arU_curr[4] - arDU_max[4];
END_IF;
aGrad_u[1,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[1,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[1,5] - arU_curr[5]) - (aU_seq[2,5] - aU_seq[1,5]))) + ((aB_mat[1,5] * aLambda_adj[1,1]) + (aB_mat[2,5] * aLambda_adj[1,2]) + (aB_mat[3,5] * aLambda_adj[1,3]) + (aB_mat[4,5] * aLambda_adj[1,4]) + (aB_mat[5,5] * aLambda_adj[1,5]) + (aB_mat[6,5] * aLambda_adj[1,6]) + (aB_mat[7,5] * aLambda_adj[1,7]) + (aB_mat[8,5] * aLambda_adj[1,8]));
aU_seq[1,5] := aU_seq[1,5] - (rMPC_PGD_StepSize * aGrad_u[1,5]);
IF aU_seq[1,5] < arU_min[5] THEN
    aU_seq[1,5] := arU_min[5];
ELSIF aU_seq[1,5] > arU_max[5] THEN
    aU_seq[1,5] := arU_max[5];
END_IF;
IF (aU_seq[1,5] - arU_curr[5]) > arDU_max[5] THEN
    aU_seq[1,5] := arU_curr[5] + arDU_max[5];
ELSIF (arU_curr[5] - aU_seq[1,5]) > arDU_max[5] THEN
    aU_seq[1,5] := arU_curr[5] - arDU_max[5];
END_IF;
aGrad_u[1,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[1,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[1,6] - arU_curr[6]) - (aU_seq[2,6] - aU_seq[1,6]))) + ((aB_mat[1,6] * aLambda_adj[1,1]) + (aB_mat[2,6] * aLambda_adj[1,2]) + (aB_mat[3,6] * aLambda_adj[1,3]) + (aB_mat[4,6] * aLambda_adj[1,4]) + (aB_mat[5,6] * aLambda_adj[1,5]) + (aB_mat[6,6] * aLambda_adj[1,6]) + (aB_mat[7,6] * aLambda_adj[1,7]) + (aB_mat[8,6] * aLambda_adj[1,8]));
aU_seq[1,6] := aU_seq[1,6] - (rMPC_PGD_StepSize * aGrad_u[1,6]);
IF aU_seq[1,6] < arU_min[6] THEN
    aU_seq[1,6] := arU_min[6];
ELSIF aU_seq[1,6] > arU_max[6] THEN
    aU_seq[1,6] := arU_max[6];
END_IF;
IF (aU_seq[1,6] - arU_curr[6]) > arDU_max[6] THEN
    aU_seq[1,6] := arU_curr[6] + arDU_max[6];
ELSIF (arU_curr[6] - aU_seq[1,6]) > arDU_max[6] THEN
    aU_seq[1,6] := arU_curr[6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 2 *)
aGrad_u[2,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[2,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[2,1] - aU_seq[1,1]) - (aU_seq[3,1] - aU_seq[2,1]))) + ((aB_mat[1,1] * aLambda_adj[2,1]) + (aB_mat[2,1] * aLambda_adj[2,2]) + (aB_mat[3,1] * aLambda_adj[2,3]) + (aB_mat[4,1] * aLambda_adj[2,4]) + (aB_mat[5,1] * aLambda_adj[2,5]) + (aB_mat[6,1] * aLambda_adj[2,6]) + (aB_mat[7,1] * aLambda_adj[2,7]) + (aB_mat[8,1] * aLambda_adj[2,8]));
aU_seq[2,1] := aU_seq[2,1] - (rMPC_PGD_StepSize * aGrad_u[2,1]);
IF aU_seq[2,1] < arU_min[1] THEN
    aU_seq[2,1] := arU_min[1];
ELSIF aU_seq[2,1] > arU_max[1] THEN
    aU_seq[2,1] := arU_max[1];
END_IF;
IF (aU_seq[2,1] - aU_seq[1,1]) > arDU_max[1] THEN
    aU_seq[2,1] := aU_seq[1,1] + arDU_max[1];
ELSIF (aU_seq[1,1] - aU_seq[2,1]) > arDU_max[1] THEN
    aU_seq[2,1] := aU_seq[1,1] - arDU_max[1];
END_IF;
aGrad_u[2,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[2,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[2,2] - aU_seq[1,2]) - (aU_seq[3,2] - aU_seq[2,2]))) + ((aB_mat[1,2] * aLambda_adj[2,1]) + (aB_mat[2,2] * aLambda_adj[2,2]) + (aB_mat[3,2] * aLambda_adj[2,3]) + (aB_mat[4,2] * aLambda_adj[2,4]) + (aB_mat[5,2] * aLambda_adj[2,5]) + (aB_mat[6,2] * aLambda_adj[2,6]) + (aB_mat[7,2] * aLambda_adj[2,7]) + (aB_mat[8,2] * aLambda_adj[2,8]));
aU_seq[2,2] := aU_seq[2,2] - (rMPC_PGD_StepSize * aGrad_u[2,2]);
IF aU_seq[2,2] < arU_min[2] THEN
    aU_seq[2,2] := arU_min[2];
ELSIF aU_seq[2,2] > arU_max[2] THEN
    aU_seq[2,2] := arU_max[2];
END_IF;
IF (aU_seq[2,2] - aU_seq[1,2]) > arDU_max[2] THEN
    aU_seq[2,2] := aU_seq[1,2] + arDU_max[2];
ELSIF (aU_seq[1,2] - aU_seq[2,2]) > arDU_max[2] THEN
    aU_seq[2,2] := aU_seq[1,2] - arDU_max[2];
END_IF;
aGrad_u[2,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[2,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[2,3] - aU_seq[1,3]) - (aU_seq[3,3] - aU_seq[2,3]))) + ((aB_mat[1,3] * aLambda_adj[2,1]) + (aB_mat[2,3] * aLambda_adj[2,2]) + (aB_mat[3,3] * aLambda_adj[2,3]) + (aB_mat[4,3] * aLambda_adj[2,4]) + (aB_mat[5,3] * aLambda_adj[2,5]) + (aB_mat[6,3] * aLambda_adj[2,6]) + (aB_mat[7,3] * aLambda_adj[2,7]) + (aB_mat[8,3] * aLambda_adj[2,8]));
aU_seq[2,3] := aU_seq[2,3] - (rMPC_PGD_StepSize * aGrad_u[2,3]);
IF aU_seq[2,3] < arU_min[3] THEN
    aU_seq[2,3] := arU_min[3];
ELSIF aU_seq[2,3] > arU_max[3] THEN
    aU_seq[2,3] := arU_max[3];
END_IF;
IF (aU_seq[2,3] - aU_seq[1,3]) > arDU_max[3] THEN
    aU_seq[2,3] := aU_seq[1,3] + arDU_max[3];
ELSIF (aU_seq[1,3] - aU_seq[2,3]) > arDU_max[3] THEN
    aU_seq[2,3] := aU_seq[1,3] - arDU_max[3];
END_IF;
aGrad_u[2,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[2,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[2,4] - aU_seq[1,4]) - (aU_seq[3,4] - aU_seq[2,4]))) + ((aB_mat[1,4] * aLambda_adj[2,1]) + (aB_mat[2,4] * aLambda_adj[2,2]) + (aB_mat[3,4] * aLambda_adj[2,3]) + (aB_mat[4,4] * aLambda_adj[2,4]) + (aB_mat[5,4] * aLambda_adj[2,5]) + (aB_mat[6,4] * aLambda_adj[2,6]) + (aB_mat[7,4] * aLambda_adj[2,7]) + (aB_mat[8,4] * aLambda_adj[2,8]));
aU_seq[2,4] := aU_seq[2,4] - (rMPC_PGD_StepSize * aGrad_u[2,4]);
IF aU_seq[2,4] < arU_min[4] THEN
    aU_seq[2,4] := arU_min[4];
ELSIF aU_seq[2,4] > arU_max[4] THEN
    aU_seq[2,4] := arU_max[4];
END_IF;
IF (aU_seq[2,4] - aU_seq[1,4]) > arDU_max[4] THEN
    aU_seq[2,4] := aU_seq[1,4] + arDU_max[4];
ELSIF (aU_seq[1,4] - aU_seq[2,4]) > arDU_max[4] THEN
    aU_seq[2,4] := aU_seq[1,4] - arDU_max[4];
END_IF;
aGrad_u[2,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[2,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[2,5] - aU_seq[1,5]) - (aU_seq[3,5] - aU_seq[2,5]))) + ((aB_mat[1,5] * aLambda_adj[2,1]) + (aB_mat[2,5] * aLambda_adj[2,2]) + (aB_mat[3,5] * aLambda_adj[2,3]) + (aB_mat[4,5] * aLambda_adj[2,4]) + (aB_mat[5,5] * aLambda_adj[2,5]) + (aB_mat[6,5] * aLambda_adj[2,6]) + (aB_mat[7,5] * aLambda_adj[2,7]) + (aB_mat[8,5] * aLambda_adj[2,8]));
aU_seq[2,5] := aU_seq[2,5] - (rMPC_PGD_StepSize * aGrad_u[2,5]);
IF aU_seq[2,5] < arU_min[5] THEN
    aU_seq[2,5] := arU_min[5];
ELSIF aU_seq[2,5] > arU_max[5] THEN
    aU_seq[2,5] := arU_max[5];
END_IF;
IF (aU_seq[2,5] - aU_seq[1,5]) > arDU_max[5] THEN
    aU_seq[2,5] := aU_seq[1,5] + arDU_max[5];
ELSIF (aU_seq[1,5] - aU_seq[2,5]) > arDU_max[5] THEN
    aU_seq[2,5] := aU_seq[1,5] - arDU_max[5];
END_IF;
aGrad_u[2,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[2,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[2,6] - aU_seq[1,6]) - (aU_seq[3,6] - aU_seq[2,6]))) + ((aB_mat[1,6] * aLambda_adj[2,1]) + (aB_mat[2,6] * aLambda_adj[2,2]) + (aB_mat[3,6] * aLambda_adj[2,3]) + (aB_mat[4,6] * aLambda_adj[2,4]) + (aB_mat[5,6] * aLambda_adj[2,5]) + (aB_mat[6,6] * aLambda_adj[2,6]) + (aB_mat[7,6] * aLambda_adj[2,7]) + (aB_mat[8,6] * aLambda_adj[2,8]));
aU_seq[2,6] := aU_seq[2,6] - (rMPC_PGD_StepSize * aGrad_u[2,6]);
IF aU_seq[2,6] < arU_min[6] THEN
    aU_seq[2,6] := arU_min[6];
ELSIF aU_seq[2,6] > arU_max[6] THEN
    aU_seq[2,6] := arU_max[6];
END_IF;
IF (aU_seq[2,6] - aU_seq[1,6]) > arDU_max[6] THEN
    aU_seq[2,6] := aU_seq[1,6] + arDU_max[6];
ELSIF (aU_seq[1,6] - aU_seq[2,6]) > arDU_max[6] THEN
    aU_seq[2,6] := aU_seq[1,6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 3 *)
aGrad_u[3,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[3,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[3,1] - aU_seq[2,1]) - (aU_seq[4,1] - aU_seq[3,1]))) + ((aB_mat[1,1] * aLambda_adj[3,1]) + (aB_mat[2,1] * aLambda_adj[3,2]) + (aB_mat[3,1] * aLambda_adj[3,3]) + (aB_mat[4,1] * aLambda_adj[3,4]) + (aB_mat[5,1] * aLambda_adj[3,5]) + (aB_mat[6,1] * aLambda_adj[3,6]) + (aB_mat[7,1] * aLambda_adj[3,7]) + (aB_mat[8,1] * aLambda_adj[3,8]));
aU_seq[3,1] := aU_seq[3,1] - (rMPC_PGD_StepSize * aGrad_u[3,1]);
IF aU_seq[3,1] < arU_min[1] THEN
    aU_seq[3,1] := arU_min[1];
ELSIF aU_seq[3,1] > arU_max[1] THEN
    aU_seq[3,1] := arU_max[1];
END_IF;
IF (aU_seq[3,1] - aU_seq[2,1]) > arDU_max[1] THEN
    aU_seq[3,1] := aU_seq[2,1] + arDU_max[1];
ELSIF (aU_seq[2,1] - aU_seq[3,1]) > arDU_max[1] THEN
    aU_seq[3,1] := aU_seq[2,1] - arDU_max[1];
END_IF;
aGrad_u[3,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[3,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[3,2] - aU_seq[2,2]) - (aU_seq[4,2] - aU_seq[3,2]))) + ((aB_mat[1,2] * aLambda_adj[3,1]) + (aB_mat[2,2] * aLambda_adj[3,2]) + (aB_mat[3,2] * aLambda_adj[3,3]) + (aB_mat[4,2] * aLambda_adj[3,4]) + (aB_mat[5,2] * aLambda_adj[3,5]) + (aB_mat[6,2] * aLambda_adj[3,6]) + (aB_mat[7,2] * aLambda_adj[3,7]) + (aB_mat[8,2] * aLambda_adj[3,8]));
aU_seq[3,2] := aU_seq[3,2] - (rMPC_PGD_StepSize * aGrad_u[3,2]);
IF aU_seq[3,2] < arU_min[2] THEN
    aU_seq[3,2] := arU_min[2];
ELSIF aU_seq[3,2] > arU_max[2] THEN
    aU_seq[3,2] := arU_max[2];
END_IF;
IF (aU_seq[3,2] - aU_seq[2,2]) > arDU_max[2] THEN
    aU_seq[3,2] := aU_seq[2,2] + arDU_max[2];
ELSIF (aU_seq[2,2] - aU_seq[3,2]) > arDU_max[2] THEN
    aU_seq[3,2] := aU_seq[2,2] - arDU_max[2];
END_IF;
aGrad_u[3,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[3,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[3,3] - aU_seq[2,3]) - (aU_seq[4,3] - aU_seq[3,3]))) + ((aB_mat[1,3] * aLambda_adj[3,1]) + (aB_mat[2,3] * aLambda_adj[3,2]) + (aB_mat[3,3] * aLambda_adj[3,3]) + (aB_mat[4,3] * aLambda_adj[3,4]) + (aB_mat[5,3] * aLambda_adj[3,5]) + (aB_mat[6,3] * aLambda_adj[3,6]) + (aB_mat[7,3] * aLambda_adj[3,7]) + (aB_mat[8,3] * aLambda_adj[3,8]));
aU_seq[3,3] := aU_seq[3,3] - (rMPC_PGD_StepSize * aGrad_u[3,3]);
IF aU_seq[3,3] < arU_min[3] THEN
    aU_seq[3,3] := arU_min[3];
ELSIF aU_seq[3,3] > arU_max[3] THEN
    aU_seq[3,3] := arU_max[3];
END_IF;
IF (aU_seq[3,3] - aU_seq[2,3]) > arDU_max[3] THEN
    aU_seq[3,3] := aU_seq[2,3] + arDU_max[3];
ELSIF (aU_seq[2,3] - aU_seq[3,3]) > arDU_max[3] THEN
    aU_seq[3,3] := aU_seq[2,3] - arDU_max[3];
END_IF;
aGrad_u[3,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[3,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[3,4] - aU_seq[2,4]) - (aU_seq[4,4] - aU_seq[3,4]))) + ((aB_mat[1,4] * aLambda_adj[3,1]) + (aB_mat[2,4] * aLambda_adj[3,2]) + (aB_mat[3,4] * aLambda_adj[3,3]) + (aB_mat[4,4] * aLambda_adj[3,4]) + (aB_mat[5,4] * aLambda_adj[3,5]) + (aB_mat[6,4] * aLambda_adj[3,6]) + (aB_mat[7,4] * aLambda_adj[3,7]) + (aB_mat[8,4] * aLambda_adj[3,8]));
aU_seq[3,4] := aU_seq[3,4] - (rMPC_PGD_StepSize * aGrad_u[3,4]);
IF aU_seq[3,4] < arU_min[4] THEN
    aU_seq[3,4] := arU_min[4];
ELSIF aU_seq[3,4] > arU_max[4] THEN
    aU_seq[3,4] := arU_max[4];
END_IF;
IF (aU_seq[3,4] - aU_seq[2,4]) > arDU_max[4] THEN
    aU_seq[3,4] := aU_seq[2,4] + arDU_max[4];
ELSIF (aU_seq[2,4] - aU_seq[3,4]) > arDU_max[4] THEN
    aU_seq[3,4] := aU_seq[2,4] - arDU_max[4];
END_IF;
aGrad_u[3,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[3,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[3,5] - aU_seq[2,5]) - (aU_seq[4,5] - aU_seq[3,5]))) + ((aB_mat[1,5] * aLambda_adj[3,1]) + (aB_mat[2,5] * aLambda_adj[3,2]) + (aB_mat[3,5] * aLambda_adj[3,3]) + (aB_mat[4,5] * aLambda_adj[3,4]) + (aB_mat[5,5] * aLambda_adj[3,5]) + (aB_mat[6,5] * aLambda_adj[3,6]) + (aB_mat[7,5] * aLambda_adj[3,7]) + (aB_mat[8,5] * aLambda_adj[3,8]));
aU_seq[3,5] := aU_seq[3,5] - (rMPC_PGD_StepSize * aGrad_u[3,5]);
IF aU_seq[3,5] < arU_min[5] THEN
    aU_seq[3,5] := arU_min[5];
ELSIF aU_seq[3,5] > arU_max[5] THEN
    aU_seq[3,5] := arU_max[5];
END_IF;
IF (aU_seq[3,5] - aU_seq[2,5]) > arDU_max[5] THEN
    aU_seq[3,5] := aU_seq[2,5] + arDU_max[5];
ELSIF (aU_seq[2,5] - aU_seq[3,5]) > arDU_max[5] THEN
    aU_seq[3,5] := aU_seq[2,5] - arDU_max[5];
END_IF;
aGrad_u[3,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[3,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[3,6] - aU_seq[2,6]) - (aU_seq[4,6] - aU_seq[3,6]))) + ((aB_mat[1,6] * aLambda_adj[3,1]) + (aB_mat[2,6] * aLambda_adj[3,2]) + (aB_mat[3,6] * aLambda_adj[3,3]) + (aB_mat[4,6] * aLambda_adj[3,4]) + (aB_mat[5,6] * aLambda_adj[3,5]) + (aB_mat[6,6] * aLambda_adj[3,6]) + (aB_mat[7,6] * aLambda_adj[3,7]) + (aB_mat[8,6] * aLambda_adj[3,8]));
aU_seq[3,6] := aU_seq[3,6] - (rMPC_PGD_StepSize * aGrad_u[3,6]);
IF aU_seq[3,6] < arU_min[6] THEN
    aU_seq[3,6] := arU_min[6];
ELSIF aU_seq[3,6] > arU_max[6] THEN
    aU_seq[3,6] := arU_max[6];
END_IF;
IF (aU_seq[3,6] - aU_seq[2,6]) > arDU_max[6] THEN
    aU_seq[3,6] := aU_seq[2,6] + arDU_max[6];
ELSIF (aU_seq[2,6] - aU_seq[3,6]) > arDU_max[6] THEN
    aU_seq[3,6] := aU_seq[2,6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 4 *)
aGrad_u[4,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[4,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[4,1] - aU_seq[3,1]) - (aU_seq[5,1] - aU_seq[4,1]))) + ((aB_mat[1,1] * aLambda_adj[4,1]) + (aB_mat[2,1] * aLambda_adj[4,2]) + (aB_mat[3,1] * aLambda_adj[4,3]) + (aB_mat[4,1] * aLambda_adj[4,4]) + (aB_mat[5,1] * aLambda_adj[4,5]) + (aB_mat[6,1] * aLambda_adj[4,6]) + (aB_mat[7,1] * aLambda_adj[4,7]) + (aB_mat[8,1] * aLambda_adj[4,8]));
aU_seq[4,1] := aU_seq[4,1] - (rMPC_PGD_StepSize * aGrad_u[4,1]);
IF aU_seq[4,1] < arU_min[1] THEN
    aU_seq[4,1] := arU_min[1];
ELSIF aU_seq[4,1] > arU_max[1] THEN
    aU_seq[4,1] := arU_max[1];
END_IF;
IF (aU_seq[4,1] - aU_seq[3,1]) > arDU_max[1] THEN
    aU_seq[4,1] := aU_seq[3,1] + arDU_max[1];
ELSIF (aU_seq[3,1] - aU_seq[4,1]) > arDU_max[1] THEN
    aU_seq[4,1] := aU_seq[3,1] - arDU_max[1];
END_IF;
aGrad_u[4,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[4,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[4,2] - aU_seq[3,2]) - (aU_seq[5,2] - aU_seq[4,2]))) + ((aB_mat[1,2] * aLambda_adj[4,1]) + (aB_mat[2,2] * aLambda_adj[4,2]) + (aB_mat[3,2] * aLambda_adj[4,3]) + (aB_mat[4,2] * aLambda_adj[4,4]) + (aB_mat[5,2] * aLambda_adj[4,5]) + (aB_mat[6,2] * aLambda_adj[4,6]) + (aB_mat[7,2] * aLambda_adj[4,7]) + (aB_mat[8,2] * aLambda_adj[4,8]));
aU_seq[4,2] := aU_seq[4,2] - (rMPC_PGD_StepSize * aGrad_u[4,2]);
IF aU_seq[4,2] < arU_min[2] THEN
    aU_seq[4,2] := arU_min[2];
ELSIF aU_seq[4,2] > arU_max[2] THEN
    aU_seq[4,2] := arU_max[2];
END_IF;
IF (aU_seq[4,2] - aU_seq[3,2]) > arDU_max[2] THEN
    aU_seq[4,2] := aU_seq[3,2] + arDU_max[2];
ELSIF (aU_seq[3,2] - aU_seq[4,2]) > arDU_max[2] THEN
    aU_seq[4,2] := aU_seq[3,2] - arDU_max[2];
END_IF;
aGrad_u[4,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[4,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[4,3] - aU_seq[3,3]) - (aU_seq[5,3] - aU_seq[4,3]))) + ((aB_mat[1,3] * aLambda_adj[4,1]) + (aB_mat[2,3] * aLambda_adj[4,2]) + (aB_mat[3,3] * aLambda_adj[4,3]) + (aB_mat[4,3] * aLambda_adj[4,4]) + (aB_mat[5,3] * aLambda_adj[4,5]) + (aB_mat[6,3] * aLambda_adj[4,6]) + (aB_mat[7,3] * aLambda_adj[4,7]) + (aB_mat[8,3] * aLambda_adj[4,8]));
aU_seq[4,3] := aU_seq[4,3] - (rMPC_PGD_StepSize * aGrad_u[4,3]);
IF aU_seq[4,3] < arU_min[3] THEN
    aU_seq[4,3] := arU_min[3];
ELSIF aU_seq[4,3] > arU_max[3] THEN
    aU_seq[4,3] := arU_max[3];
END_IF;
IF (aU_seq[4,3] - aU_seq[3,3]) > arDU_max[3] THEN
    aU_seq[4,3] := aU_seq[3,3] + arDU_max[3];
ELSIF (aU_seq[3,3] - aU_seq[4,3]) > arDU_max[3] THEN
    aU_seq[4,3] := aU_seq[3,3] - arDU_max[3];
END_IF;
aGrad_u[4,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[4,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[4,4] - aU_seq[3,4]) - (aU_seq[5,4] - aU_seq[4,4]))) + ((aB_mat[1,4] * aLambda_adj[4,1]) + (aB_mat[2,4] * aLambda_adj[4,2]) + (aB_mat[3,4] * aLambda_adj[4,3]) + (aB_mat[4,4] * aLambda_adj[4,4]) + (aB_mat[5,4] * aLambda_adj[4,5]) + (aB_mat[6,4] * aLambda_adj[4,6]) + (aB_mat[7,4] * aLambda_adj[4,7]) + (aB_mat[8,4] * aLambda_adj[4,8]));
aU_seq[4,4] := aU_seq[4,4] - (rMPC_PGD_StepSize * aGrad_u[4,4]);
IF aU_seq[4,4] < arU_min[4] THEN
    aU_seq[4,4] := arU_min[4];
ELSIF aU_seq[4,4] > arU_max[4] THEN
    aU_seq[4,4] := arU_max[4];
END_IF;
IF (aU_seq[4,4] - aU_seq[3,4]) > arDU_max[4] THEN
    aU_seq[4,4] := aU_seq[3,4] + arDU_max[4];
ELSIF (aU_seq[3,4] - aU_seq[4,4]) > arDU_max[4] THEN
    aU_seq[4,4] := aU_seq[3,4] - arDU_max[4];
END_IF;
aGrad_u[4,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[4,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[4,5] - aU_seq[3,5]) - (aU_seq[5,5] - aU_seq[4,5]))) + ((aB_mat[1,5] * aLambda_adj[4,1]) + (aB_mat[2,5] * aLambda_adj[4,2]) + (aB_mat[3,5] * aLambda_adj[4,3]) + (aB_mat[4,5] * aLambda_adj[4,4]) + (aB_mat[5,5] * aLambda_adj[4,5]) + (aB_mat[6,5] * aLambda_adj[4,6]) + (aB_mat[7,5] * aLambda_adj[4,7]) + (aB_mat[8,5] * aLambda_adj[4,8]));
aU_seq[4,5] := aU_seq[4,5] - (rMPC_PGD_StepSize * aGrad_u[4,5]);
IF aU_seq[4,5] < arU_min[5] THEN
    aU_seq[4,5] := arU_min[5];
ELSIF aU_seq[4,5] > arU_max[5] THEN
    aU_seq[4,5] := arU_max[5];
END_IF;
IF (aU_seq[4,5] - aU_seq[3,5]) > arDU_max[5] THEN
    aU_seq[4,5] := aU_seq[3,5] + arDU_max[5];
ELSIF (aU_seq[3,5] - aU_seq[4,5]) > arDU_max[5] THEN
    aU_seq[4,5] := aU_seq[3,5] - arDU_max[5];
END_IF;
aGrad_u[4,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[4,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[4,6] - aU_seq[3,6]) - (aU_seq[5,6] - aU_seq[4,6]))) + ((aB_mat[1,6] * aLambda_adj[4,1]) + (aB_mat[2,6] * aLambda_adj[4,2]) + (aB_mat[3,6] * aLambda_adj[4,3]) + (aB_mat[4,6] * aLambda_adj[4,4]) + (aB_mat[5,6] * aLambda_adj[4,5]) + (aB_mat[6,6] * aLambda_adj[4,6]) + (aB_mat[7,6] * aLambda_adj[4,7]) + (aB_mat[8,6] * aLambda_adj[4,8]));
aU_seq[4,6] := aU_seq[4,6] - (rMPC_PGD_StepSize * aGrad_u[4,6]);
IF aU_seq[4,6] < arU_min[6] THEN
    aU_seq[4,6] := arU_min[6];
ELSIF aU_seq[4,6] > arU_max[6] THEN
    aU_seq[4,6] := arU_max[6];
END_IF;
IF (aU_seq[4,6] - aU_seq[3,6]) > arDU_max[6] THEN
    aU_seq[4,6] := aU_seq[3,6] + arDU_max[6];
ELSIF (aU_seq[3,6] - aU_seq[4,6]) > arDU_max[6] THEN
    aU_seq[4,6] := aU_seq[3,6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 5 *)
aGrad_u[5,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[5,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[5,1] - aU_seq[4,1]) - (aU_seq[6,1] - aU_seq[5,1]))) + ((aB_mat[1,1] * aLambda_adj[5,1]) + (aB_mat[2,1] * aLambda_adj[5,2]) + (aB_mat[3,1] * aLambda_adj[5,3]) + (aB_mat[4,1] * aLambda_adj[5,4]) + (aB_mat[5,1] * aLambda_adj[5,5]) + (aB_mat[6,1] * aLambda_adj[5,6]) + (aB_mat[7,1] * aLambda_adj[5,7]) + (aB_mat[8,1] * aLambda_adj[5,8]));
aU_seq[5,1] := aU_seq[5,1] - (rMPC_PGD_StepSize * aGrad_u[5,1]);
IF aU_seq[5,1] < arU_min[1] THEN
    aU_seq[5,1] := arU_min[1];
ELSIF aU_seq[5,1] > arU_max[1] THEN
    aU_seq[5,1] := arU_max[1];
END_IF;
IF (aU_seq[5,1] - aU_seq[4,1]) > arDU_max[1] THEN
    aU_seq[5,1] := aU_seq[4,1] + arDU_max[1];
ELSIF (aU_seq[4,1] - aU_seq[5,1]) > arDU_max[1] THEN
    aU_seq[5,1] := aU_seq[4,1] - arDU_max[1];
END_IF;
aGrad_u[5,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[5,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[5,2] - aU_seq[4,2]) - (aU_seq[6,2] - aU_seq[5,2]))) + ((aB_mat[1,2] * aLambda_adj[5,1]) + (aB_mat[2,2] * aLambda_adj[5,2]) + (aB_mat[3,2] * aLambda_adj[5,3]) + (aB_mat[4,2] * aLambda_adj[5,4]) + (aB_mat[5,2] * aLambda_adj[5,5]) + (aB_mat[6,2] * aLambda_adj[5,6]) + (aB_mat[7,2] * aLambda_adj[5,7]) + (aB_mat[8,2] * aLambda_adj[5,8]));
aU_seq[5,2] := aU_seq[5,2] - (rMPC_PGD_StepSize * aGrad_u[5,2]);
IF aU_seq[5,2] < arU_min[2] THEN
    aU_seq[5,2] := arU_min[2];
ELSIF aU_seq[5,2] > arU_max[2] THEN
    aU_seq[5,2] := arU_max[2];
END_IF;
IF (aU_seq[5,2] - aU_seq[4,2]) > arDU_max[2] THEN
    aU_seq[5,2] := aU_seq[4,2] + arDU_max[2];
ELSIF (aU_seq[4,2] - aU_seq[5,2]) > arDU_max[2] THEN
    aU_seq[5,2] := aU_seq[4,2] - arDU_max[2];
END_IF;
aGrad_u[5,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[5,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[5,3] - aU_seq[4,3]) - (aU_seq[6,3] - aU_seq[5,3]))) + ((aB_mat[1,3] * aLambda_adj[5,1]) + (aB_mat[2,3] * aLambda_adj[5,2]) + (aB_mat[3,3] * aLambda_adj[5,3]) + (aB_mat[4,3] * aLambda_adj[5,4]) + (aB_mat[5,3] * aLambda_adj[5,5]) + (aB_mat[6,3] * aLambda_adj[5,6]) + (aB_mat[7,3] * aLambda_adj[5,7]) + (aB_mat[8,3] * aLambda_adj[5,8]));
aU_seq[5,3] := aU_seq[5,3] - (rMPC_PGD_StepSize * aGrad_u[5,3]);
IF aU_seq[5,3] < arU_min[3] THEN
    aU_seq[5,3] := arU_min[3];
ELSIF aU_seq[5,3] > arU_max[3] THEN
    aU_seq[5,3] := arU_max[3];
END_IF;
IF (aU_seq[5,3] - aU_seq[4,3]) > arDU_max[3] THEN
    aU_seq[5,3] := aU_seq[4,3] + arDU_max[3];
ELSIF (aU_seq[4,3] - aU_seq[5,3]) > arDU_max[3] THEN
    aU_seq[5,3] := aU_seq[4,3] - arDU_max[3];
END_IF;
aGrad_u[5,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[5,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[5,4] - aU_seq[4,4]) - (aU_seq[6,4] - aU_seq[5,4]))) + ((aB_mat[1,4] * aLambda_adj[5,1]) + (aB_mat[2,4] * aLambda_adj[5,2]) + (aB_mat[3,4] * aLambda_adj[5,3]) + (aB_mat[4,4] * aLambda_adj[5,4]) + (aB_mat[5,4] * aLambda_adj[5,5]) + (aB_mat[6,4] * aLambda_adj[5,6]) + (aB_mat[7,4] * aLambda_adj[5,7]) + (aB_mat[8,4] * aLambda_adj[5,8]));
aU_seq[5,4] := aU_seq[5,4] - (rMPC_PGD_StepSize * aGrad_u[5,4]);
IF aU_seq[5,4] < arU_min[4] THEN
    aU_seq[5,4] := arU_min[4];
ELSIF aU_seq[5,4] > arU_max[4] THEN
    aU_seq[5,4] := arU_max[4];
END_IF;
IF (aU_seq[5,4] - aU_seq[4,4]) > arDU_max[4] THEN
    aU_seq[5,4] := aU_seq[4,4] + arDU_max[4];
ELSIF (aU_seq[4,4] - aU_seq[5,4]) > arDU_max[4] THEN
    aU_seq[5,4] := aU_seq[4,4] - arDU_max[4];
END_IF;
aGrad_u[5,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[5,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[5,5] - aU_seq[4,5]) - (aU_seq[6,5] - aU_seq[5,5]))) + ((aB_mat[1,5] * aLambda_adj[5,1]) + (aB_mat[2,5] * aLambda_adj[5,2]) + (aB_mat[3,5] * aLambda_adj[5,3]) + (aB_mat[4,5] * aLambda_adj[5,4]) + (aB_mat[5,5] * aLambda_adj[5,5]) + (aB_mat[6,5] * aLambda_adj[5,6]) + (aB_mat[7,5] * aLambda_adj[5,7]) + (aB_mat[8,5] * aLambda_adj[5,8]));
aU_seq[5,5] := aU_seq[5,5] - (rMPC_PGD_StepSize * aGrad_u[5,5]);
IF aU_seq[5,5] < arU_min[5] THEN
    aU_seq[5,5] := arU_min[5];
ELSIF aU_seq[5,5] > arU_max[5] THEN
    aU_seq[5,5] := arU_max[5];
END_IF;
IF (aU_seq[5,5] - aU_seq[4,5]) > arDU_max[5] THEN
    aU_seq[5,5] := aU_seq[4,5] + arDU_max[5];
ELSIF (aU_seq[4,5] - aU_seq[5,5]) > arDU_max[5] THEN
    aU_seq[5,5] := aU_seq[4,5] - arDU_max[5];
END_IF;
aGrad_u[5,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[5,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[5,6] - aU_seq[4,6]) - (aU_seq[6,6] - aU_seq[5,6]))) + ((aB_mat[1,6] * aLambda_adj[5,1]) + (aB_mat[2,6] * aLambda_adj[5,2]) + (aB_mat[3,6] * aLambda_adj[5,3]) + (aB_mat[4,6] * aLambda_adj[5,4]) + (aB_mat[5,6] * aLambda_adj[5,5]) + (aB_mat[6,6] * aLambda_adj[5,6]) + (aB_mat[7,6] * aLambda_adj[5,7]) + (aB_mat[8,6] * aLambda_adj[5,8]));
aU_seq[5,6] := aU_seq[5,6] - (rMPC_PGD_StepSize * aGrad_u[5,6]);
IF aU_seq[5,6] < arU_min[6] THEN
    aU_seq[5,6] := arU_min[6];
ELSIF aU_seq[5,6] > arU_max[6] THEN
    aU_seq[5,6] := arU_max[6];
END_IF;
IF (aU_seq[5,6] - aU_seq[4,6]) > arDU_max[6] THEN
    aU_seq[5,6] := aU_seq[4,6] + arDU_max[6];
ELSIF (aU_seq[4,6] - aU_seq[5,6]) > arDU_max[6] THEN
    aU_seq[5,6] := aU_seq[4,6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 6 *)
aGrad_u[6,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[6,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[6,1] - aU_seq[5,1]) - (aU_seq[7,1] - aU_seq[6,1]))) + ((aB_mat[1,1] * aLambda_adj[6,1]) + (aB_mat[2,1] * aLambda_adj[6,2]) + (aB_mat[3,1] * aLambda_adj[6,3]) + (aB_mat[4,1] * aLambda_adj[6,4]) + (aB_mat[5,1] * aLambda_adj[6,5]) + (aB_mat[6,1] * aLambda_adj[6,6]) + (aB_mat[7,1] * aLambda_adj[6,7]) + (aB_mat[8,1] * aLambda_adj[6,8]));
aU_seq[6,1] := aU_seq[6,1] - (rMPC_PGD_StepSize * aGrad_u[6,1]);
IF aU_seq[6,1] < arU_min[1] THEN
    aU_seq[6,1] := arU_min[1];
ELSIF aU_seq[6,1] > arU_max[1] THEN
    aU_seq[6,1] := arU_max[1];
END_IF;
IF (aU_seq[6,1] - aU_seq[5,1]) > arDU_max[1] THEN
    aU_seq[6,1] := aU_seq[5,1] + arDU_max[1];
ELSIF (aU_seq[5,1] - aU_seq[6,1]) > arDU_max[1] THEN
    aU_seq[6,1] := aU_seq[5,1] - arDU_max[1];
END_IF;
aGrad_u[6,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[6,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[6,2] - aU_seq[5,2]) - (aU_seq[7,2] - aU_seq[6,2]))) + ((aB_mat[1,2] * aLambda_adj[6,1]) + (aB_mat[2,2] * aLambda_adj[6,2]) + (aB_mat[3,2] * aLambda_adj[6,3]) + (aB_mat[4,2] * aLambda_adj[6,4]) + (aB_mat[5,2] * aLambda_adj[6,5]) + (aB_mat[6,2] * aLambda_adj[6,6]) + (aB_mat[7,2] * aLambda_adj[6,7]) + (aB_mat[8,2] * aLambda_adj[6,8]));
aU_seq[6,2] := aU_seq[6,2] - (rMPC_PGD_StepSize * aGrad_u[6,2]);
IF aU_seq[6,2] < arU_min[2] THEN
    aU_seq[6,2] := arU_min[2];
ELSIF aU_seq[6,2] > arU_max[2] THEN
    aU_seq[6,2] := arU_max[2];
END_IF;
IF (aU_seq[6,2] - aU_seq[5,2]) > arDU_max[2] THEN
    aU_seq[6,2] := aU_seq[5,2] + arDU_max[2];
ELSIF (aU_seq[5,2] - aU_seq[6,2]) > arDU_max[2] THEN
    aU_seq[6,2] := aU_seq[5,2] - arDU_max[2];
END_IF;
aGrad_u[6,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[6,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[6,3] - aU_seq[5,3]) - (aU_seq[7,3] - aU_seq[6,3]))) + ((aB_mat[1,3] * aLambda_adj[6,1]) + (aB_mat[2,3] * aLambda_adj[6,2]) + (aB_mat[3,3] * aLambda_adj[6,3]) + (aB_mat[4,3] * aLambda_adj[6,4]) + (aB_mat[5,3] * aLambda_adj[6,5]) + (aB_mat[6,3] * aLambda_adj[6,6]) + (aB_mat[7,3] * aLambda_adj[6,7]) + (aB_mat[8,3] * aLambda_adj[6,8]));
aU_seq[6,3] := aU_seq[6,3] - (rMPC_PGD_StepSize * aGrad_u[6,3]);
IF aU_seq[6,3] < arU_min[3] THEN
    aU_seq[6,3] := arU_min[3];
ELSIF aU_seq[6,3] > arU_max[3] THEN
    aU_seq[6,3] := arU_max[3];
END_IF;
IF (aU_seq[6,3] - aU_seq[5,3]) > arDU_max[3] THEN
    aU_seq[6,3] := aU_seq[5,3] + arDU_max[3];
ELSIF (aU_seq[5,3] - aU_seq[6,3]) > arDU_max[3] THEN
    aU_seq[6,3] := aU_seq[5,3] - arDU_max[3];
END_IF;
aGrad_u[6,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[6,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[6,4] - aU_seq[5,4]) - (aU_seq[7,4] - aU_seq[6,4]))) + ((aB_mat[1,4] * aLambda_adj[6,1]) + (aB_mat[2,4] * aLambda_adj[6,2]) + (aB_mat[3,4] * aLambda_adj[6,3]) + (aB_mat[4,4] * aLambda_adj[6,4]) + (aB_mat[5,4] * aLambda_adj[6,5]) + (aB_mat[6,4] * aLambda_adj[6,6]) + (aB_mat[7,4] * aLambda_adj[6,7]) + (aB_mat[8,4] * aLambda_adj[6,8]));
aU_seq[6,4] := aU_seq[6,4] - (rMPC_PGD_StepSize * aGrad_u[6,4]);
IF aU_seq[6,4] < arU_min[4] THEN
    aU_seq[6,4] := arU_min[4];
ELSIF aU_seq[6,4] > arU_max[4] THEN
    aU_seq[6,4] := arU_max[4];
END_IF;
IF (aU_seq[6,4] - aU_seq[5,4]) > arDU_max[4] THEN
    aU_seq[6,4] := aU_seq[5,4] + arDU_max[4];
ELSIF (aU_seq[5,4] - aU_seq[6,4]) > arDU_max[4] THEN
    aU_seq[6,4] := aU_seq[5,4] - arDU_max[4];
END_IF;
aGrad_u[6,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[6,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[6,5] - aU_seq[5,5]) - (aU_seq[7,5] - aU_seq[6,5]))) + ((aB_mat[1,5] * aLambda_adj[6,1]) + (aB_mat[2,5] * aLambda_adj[6,2]) + (aB_mat[3,5] * aLambda_adj[6,3]) + (aB_mat[4,5] * aLambda_adj[6,4]) + (aB_mat[5,5] * aLambda_adj[6,5]) + (aB_mat[6,5] * aLambda_adj[6,6]) + (aB_mat[7,5] * aLambda_adj[6,7]) + (aB_mat[8,5] * aLambda_adj[6,8]));
aU_seq[6,5] := aU_seq[6,5] - (rMPC_PGD_StepSize * aGrad_u[6,5]);
IF aU_seq[6,5] < arU_min[5] THEN
    aU_seq[6,5] := arU_min[5];
ELSIF aU_seq[6,5] > arU_max[5] THEN
    aU_seq[6,5] := arU_max[5];
END_IF;
IF (aU_seq[6,5] - aU_seq[5,5]) > arDU_max[5] THEN
    aU_seq[6,5] := aU_seq[5,5] + arDU_max[5];
ELSIF (aU_seq[5,5] - aU_seq[6,5]) > arDU_max[5] THEN
    aU_seq[6,5] := aU_seq[5,5] - arDU_max[5];
END_IF;
aGrad_u[6,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[6,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[6,6] - aU_seq[5,6]) - (aU_seq[7,6] - aU_seq[6,6]))) + ((aB_mat[1,6] * aLambda_adj[6,1]) + (aB_mat[2,6] * aLambda_adj[6,2]) + (aB_mat[3,6] * aLambda_adj[6,3]) + (aB_mat[4,6] * aLambda_adj[6,4]) + (aB_mat[5,6] * aLambda_adj[6,5]) + (aB_mat[6,6] * aLambda_adj[6,6]) + (aB_mat[7,6] * aLambda_adj[6,7]) + (aB_mat[8,6] * aLambda_adj[6,8]));
aU_seq[6,6] := aU_seq[6,6] - (rMPC_PGD_StepSize * aGrad_u[6,6]);
IF aU_seq[6,6] < arU_min[6] THEN
    aU_seq[6,6] := arU_min[6];
ELSIF aU_seq[6,6] > arU_max[6] THEN
    aU_seq[6,6] := arU_max[6];
END_IF;
IF (aU_seq[6,6] - aU_seq[5,6]) > arDU_max[6] THEN
    aU_seq[6,6] := aU_seq[5,6] + arDU_max[6];
ELSIF (aU_seq[5,6] - aU_seq[6,6]) > arDU_max[6] THEN
    aU_seq[6,6] := aU_seq[5,6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 7 *)
aGrad_u[7,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[7,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * ((aU_seq[7,1] - aU_seq[6,1]) - (aU_seq[8,1] - aU_seq[7,1]))) + ((aB_mat[1,1] * aLambda_adj[7,1]) + (aB_mat[2,1] * aLambda_adj[7,2]) + (aB_mat[3,1] * aLambda_adj[7,3]) + (aB_mat[4,1] * aLambda_adj[7,4]) + (aB_mat[5,1] * aLambda_adj[7,5]) + (aB_mat[6,1] * aLambda_adj[7,6]) + (aB_mat[7,1] * aLambda_adj[7,7]) + (aB_mat[8,1] * aLambda_adj[7,8]));
aU_seq[7,1] := aU_seq[7,1] - (rMPC_PGD_StepSize * aGrad_u[7,1]);
IF aU_seq[7,1] < arU_min[1] THEN
    aU_seq[7,1] := arU_min[1];
ELSIF aU_seq[7,1] > arU_max[1] THEN
    aU_seq[7,1] := arU_max[1];
END_IF;
IF (aU_seq[7,1] - aU_seq[6,1]) > arDU_max[1] THEN
    aU_seq[7,1] := aU_seq[6,1] + arDU_max[1];
ELSIF (aU_seq[6,1] - aU_seq[7,1]) > arDU_max[1] THEN
    aU_seq[7,1] := aU_seq[6,1] - arDU_max[1];
END_IF;
aGrad_u[7,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[7,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * ((aU_seq[7,2] - aU_seq[6,2]) - (aU_seq[8,2] - aU_seq[7,2]))) + ((aB_mat[1,2] * aLambda_adj[7,1]) + (aB_mat[2,2] * aLambda_adj[7,2]) + (aB_mat[3,2] * aLambda_adj[7,3]) + (aB_mat[4,2] * aLambda_adj[7,4]) + (aB_mat[5,2] * aLambda_adj[7,5]) + (aB_mat[6,2] * aLambda_adj[7,6]) + (aB_mat[7,2] * aLambda_adj[7,7]) + (aB_mat[8,2] * aLambda_adj[7,8]));
aU_seq[7,2] := aU_seq[7,2] - (rMPC_PGD_StepSize * aGrad_u[7,2]);
IF aU_seq[7,2] < arU_min[2] THEN
    aU_seq[7,2] := arU_min[2];
ELSIF aU_seq[7,2] > arU_max[2] THEN
    aU_seq[7,2] := arU_max[2];
END_IF;
IF (aU_seq[7,2] - aU_seq[6,2]) > arDU_max[2] THEN
    aU_seq[7,2] := aU_seq[6,2] + arDU_max[2];
ELSIF (aU_seq[6,2] - aU_seq[7,2]) > arDU_max[2] THEN
    aU_seq[7,2] := aU_seq[6,2] - arDU_max[2];
END_IF;
aGrad_u[7,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[7,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * ((aU_seq[7,3] - aU_seq[6,3]) - (aU_seq[8,3] - aU_seq[7,3]))) + ((aB_mat[1,3] * aLambda_adj[7,1]) + (aB_mat[2,3] * aLambda_adj[7,2]) + (aB_mat[3,3] * aLambda_adj[7,3]) + (aB_mat[4,3] * aLambda_adj[7,4]) + (aB_mat[5,3] * aLambda_adj[7,5]) + (aB_mat[6,3] * aLambda_adj[7,6]) + (aB_mat[7,3] * aLambda_adj[7,7]) + (aB_mat[8,3] * aLambda_adj[7,8]));
aU_seq[7,3] := aU_seq[7,3] - (rMPC_PGD_StepSize * aGrad_u[7,3]);
IF aU_seq[7,3] < arU_min[3] THEN
    aU_seq[7,3] := arU_min[3];
ELSIF aU_seq[7,3] > arU_max[3] THEN
    aU_seq[7,3] := arU_max[3];
END_IF;
IF (aU_seq[7,3] - aU_seq[6,3]) > arDU_max[3] THEN
    aU_seq[7,3] := aU_seq[6,3] + arDU_max[3];
ELSIF (aU_seq[6,3] - aU_seq[7,3]) > arDU_max[3] THEN
    aU_seq[7,3] := aU_seq[6,3] - arDU_max[3];
END_IF;
aGrad_u[7,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[7,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * ((aU_seq[7,4] - aU_seq[6,4]) - (aU_seq[8,4] - aU_seq[7,4]))) + ((aB_mat[1,4] * aLambda_adj[7,1]) + (aB_mat[2,4] * aLambda_adj[7,2]) + (aB_mat[3,4] * aLambda_adj[7,3]) + (aB_mat[4,4] * aLambda_adj[7,4]) + (aB_mat[5,4] * aLambda_adj[7,5]) + (aB_mat[6,4] * aLambda_adj[7,6]) + (aB_mat[7,4] * aLambda_adj[7,7]) + (aB_mat[8,4] * aLambda_adj[7,8]));
aU_seq[7,4] := aU_seq[7,4] - (rMPC_PGD_StepSize * aGrad_u[7,4]);
IF aU_seq[7,4] < arU_min[4] THEN
    aU_seq[7,4] := arU_min[4];
ELSIF aU_seq[7,4] > arU_max[4] THEN
    aU_seq[7,4] := arU_max[4];
END_IF;
IF (aU_seq[7,4] - aU_seq[6,4]) > arDU_max[4] THEN
    aU_seq[7,4] := aU_seq[6,4] + arDU_max[4];
ELSIF (aU_seq[6,4] - aU_seq[7,4]) > arDU_max[4] THEN
    aU_seq[7,4] := aU_seq[6,4] - arDU_max[4];
END_IF;
aGrad_u[7,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[7,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * ((aU_seq[7,5] - aU_seq[6,5]) - (aU_seq[8,5] - aU_seq[7,5]))) + ((aB_mat[1,5] * aLambda_adj[7,1]) + (aB_mat[2,5] * aLambda_adj[7,2]) + (aB_mat[3,5] * aLambda_adj[7,3]) + (aB_mat[4,5] * aLambda_adj[7,4]) + (aB_mat[5,5] * aLambda_adj[7,5]) + (aB_mat[6,5] * aLambda_adj[7,6]) + (aB_mat[7,5] * aLambda_adj[7,7]) + (aB_mat[8,5] * aLambda_adj[7,8]));
aU_seq[7,5] := aU_seq[7,5] - (rMPC_PGD_StepSize * aGrad_u[7,5]);
IF aU_seq[7,5] < arU_min[5] THEN
    aU_seq[7,5] := arU_min[5];
ELSIF aU_seq[7,5] > arU_max[5] THEN
    aU_seq[7,5] := arU_max[5];
END_IF;
IF (aU_seq[7,5] - aU_seq[6,5]) > arDU_max[5] THEN
    aU_seq[7,5] := aU_seq[6,5] + arDU_max[5];
ELSIF (aU_seq[6,5] - aU_seq[7,5]) > arDU_max[5] THEN
    aU_seq[7,5] := aU_seq[6,5] - arDU_max[5];
END_IF;
aGrad_u[7,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[7,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * ((aU_seq[7,6] - aU_seq[6,6]) - (aU_seq[8,6] - aU_seq[7,6]))) + ((aB_mat[1,6] * aLambda_adj[7,1]) + (aB_mat[2,6] * aLambda_adj[7,2]) + (aB_mat[3,6] * aLambda_adj[7,3]) + (aB_mat[4,6] * aLambda_adj[7,4]) + (aB_mat[5,6] * aLambda_adj[7,5]) + (aB_mat[6,6] * aLambda_adj[7,6]) + (aB_mat[7,6] * aLambda_adj[7,7]) + (aB_mat[8,6] * aLambda_adj[7,8]));
aU_seq[7,6] := aU_seq[7,6] - (rMPC_PGD_StepSize * aGrad_u[7,6]);
IF aU_seq[7,6] < arU_min[6] THEN
    aU_seq[7,6] := arU_min[6];
ELSIF aU_seq[7,6] > arU_max[6] THEN
    aU_seq[7,6] := arU_max[6];
END_IF;
IF (aU_seq[7,6] - aU_seq[6,6]) > arDU_max[6] THEN
    aU_seq[7,6] := aU_seq[6,6] + arDU_max[6];
ELSIF (aU_seq[6,6] - aU_seq[7,6]) > arDU_max[6] THEN
    aU_seq[7,6] := aU_seq[6,6] - arDU_max[6];
END_IF;

(* Control Gradient & Projection at Horizon k = 8 *)
aGrad_u[8,1] := (2.0 * ((aR_mpc[1,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[8,6] - arU_ref[6])))) + (2.0 * aS_slew[1] * (aU_seq[8,1] - aU_seq[7,1])) + ((aB_mat[1,1] * aLambda_adj[8,1]) + (aB_mat[2,1] * aLambda_adj[8,2]) + (aB_mat[3,1] * aLambda_adj[8,3]) + (aB_mat[4,1] * aLambda_adj[8,4]) + (aB_mat[5,1] * aLambda_adj[8,5]) + (aB_mat[6,1] * aLambda_adj[8,6]) + (aB_mat[7,1] * aLambda_adj[8,7]) + (aB_mat[8,1] * aLambda_adj[8,8]));
aU_seq[8,1] := aU_seq[8,1] - (rMPC_PGD_StepSize * aGrad_u[8,1]);
IF aU_seq[8,1] < arU_min[1] THEN
    aU_seq[8,1] := arU_min[1];
ELSIF aU_seq[8,1] > arU_max[1] THEN
    aU_seq[8,1] := arU_max[1];
END_IF;
IF (aU_seq[8,1] - aU_seq[7,1]) > arDU_max[1] THEN
    aU_seq[8,1] := aU_seq[7,1] + arDU_max[1];
ELSIF (aU_seq[7,1] - aU_seq[8,1]) > arDU_max[1] THEN
    aU_seq[8,1] := aU_seq[7,1] - arDU_max[1];
END_IF;
aGrad_u[8,2] := (2.0 * ((aR_mpc[2,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[8,6] - arU_ref[6])))) + (2.0 * aS_slew[2] * (aU_seq[8,2] - aU_seq[7,2])) + ((aB_mat[1,2] * aLambda_adj[8,1]) + (aB_mat[2,2] * aLambda_adj[8,2]) + (aB_mat[3,2] * aLambda_adj[8,3]) + (aB_mat[4,2] * aLambda_adj[8,4]) + (aB_mat[5,2] * aLambda_adj[8,5]) + (aB_mat[6,2] * aLambda_adj[8,6]) + (aB_mat[7,2] * aLambda_adj[8,7]) + (aB_mat[8,2] * aLambda_adj[8,8]));
aU_seq[8,2] := aU_seq[8,2] - (rMPC_PGD_StepSize * aGrad_u[8,2]);
IF aU_seq[8,2] < arU_min[2] THEN
    aU_seq[8,2] := arU_min[2];
ELSIF aU_seq[8,2] > arU_max[2] THEN
    aU_seq[8,2] := arU_max[2];
END_IF;
IF (aU_seq[8,2] - aU_seq[7,2]) > arDU_max[2] THEN
    aU_seq[8,2] := aU_seq[7,2] + arDU_max[2];
ELSIF (aU_seq[7,2] - aU_seq[8,2]) > arDU_max[2] THEN
    aU_seq[8,2] := aU_seq[7,2] - arDU_max[2];
END_IF;
aGrad_u[8,3] := (2.0 * ((aR_mpc[3,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[8,6] - arU_ref[6])))) + (2.0 * aS_slew[3] * (aU_seq[8,3] - aU_seq[7,3])) + ((aB_mat[1,3] * aLambda_adj[8,1]) + (aB_mat[2,3] * aLambda_adj[8,2]) + (aB_mat[3,3] * aLambda_adj[8,3]) + (aB_mat[4,3] * aLambda_adj[8,4]) + (aB_mat[5,3] * aLambda_adj[8,5]) + (aB_mat[6,3] * aLambda_adj[8,6]) + (aB_mat[7,3] * aLambda_adj[8,7]) + (aB_mat[8,3] * aLambda_adj[8,8]));
aU_seq[8,3] := aU_seq[8,3] - (rMPC_PGD_StepSize * aGrad_u[8,3]);
IF aU_seq[8,3] < arU_min[3] THEN
    aU_seq[8,3] := arU_min[3];
ELSIF aU_seq[8,3] > arU_max[3] THEN
    aU_seq[8,3] := arU_max[3];
END_IF;
IF (aU_seq[8,3] - aU_seq[7,3]) > arDU_max[3] THEN
    aU_seq[8,3] := aU_seq[7,3] + arDU_max[3];
ELSIF (aU_seq[7,3] - aU_seq[8,3]) > arDU_max[3] THEN
    aU_seq[8,3] := aU_seq[7,3] - arDU_max[3];
END_IF;
aGrad_u[8,4] := (2.0 * ((aR_mpc[4,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[8,6] - arU_ref[6])))) + (2.0 * aS_slew[4] * (aU_seq[8,4] - aU_seq[7,4])) + ((aB_mat[1,4] * aLambda_adj[8,1]) + (aB_mat[2,4] * aLambda_adj[8,2]) + (aB_mat[3,4] * aLambda_adj[8,3]) + (aB_mat[4,4] * aLambda_adj[8,4]) + (aB_mat[5,4] * aLambda_adj[8,5]) + (aB_mat[6,4] * aLambda_adj[8,6]) + (aB_mat[7,4] * aLambda_adj[8,7]) + (aB_mat[8,4] * aLambda_adj[8,8]));
aU_seq[8,4] := aU_seq[8,4] - (rMPC_PGD_StepSize * aGrad_u[8,4]);
IF aU_seq[8,4] < arU_min[4] THEN
    aU_seq[8,4] := arU_min[4];
ELSIF aU_seq[8,4] > arU_max[4] THEN
    aU_seq[8,4] := arU_max[4];
END_IF;
IF (aU_seq[8,4] - aU_seq[7,4]) > arDU_max[4] THEN
    aU_seq[8,4] := aU_seq[7,4] + arDU_max[4];
ELSIF (aU_seq[7,4] - aU_seq[8,4]) > arDU_max[4] THEN
    aU_seq[8,4] := aU_seq[7,4] - arDU_max[4];
END_IF;
aGrad_u[8,5] := (2.0 * ((aR_mpc[5,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[8,6] - arU_ref[6])))) + (2.0 * aS_slew[5] * (aU_seq[8,5] - aU_seq[7,5])) + ((aB_mat[1,5] * aLambda_adj[8,1]) + (aB_mat[2,5] * aLambda_adj[8,2]) + (aB_mat[3,5] * aLambda_adj[8,3]) + (aB_mat[4,5] * aLambda_adj[8,4]) + (aB_mat[5,5] * aLambda_adj[8,5]) + (aB_mat[6,5] * aLambda_adj[8,6]) + (aB_mat[7,5] * aLambda_adj[8,7]) + (aB_mat[8,5] * aLambda_adj[8,8]));
aU_seq[8,5] := aU_seq[8,5] - (rMPC_PGD_StepSize * aGrad_u[8,5]);
IF aU_seq[8,5] < arU_min[5] THEN
    aU_seq[8,5] := arU_min[5];
ELSIF aU_seq[8,5] > arU_max[5] THEN
    aU_seq[8,5] := arU_max[5];
END_IF;
IF (aU_seq[8,5] - aU_seq[7,5]) > arDU_max[5] THEN
    aU_seq[8,5] := aU_seq[7,5] + arDU_max[5];
ELSIF (aU_seq[7,5] - aU_seq[8,5]) > arDU_max[5] THEN
    aU_seq[8,5] := aU_seq[7,5] - arDU_max[5];
END_IF;
aGrad_u[8,6] := (2.0 * ((aR_mpc[6,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[8,6] - arU_ref[6])))) + (2.0 * aS_slew[6] * (aU_seq[8,6] - aU_seq[7,6])) + ((aB_mat[1,6] * aLambda_adj[8,1]) + (aB_mat[2,6] * aLambda_adj[8,2]) + (aB_mat[3,6] * aLambda_adj[8,3]) + (aB_mat[4,6] * aLambda_adj[8,4]) + (aB_mat[5,6] * aLambda_adj[8,5]) + (aB_mat[6,6] * aLambda_adj[8,6]) + (aB_mat[7,6] * aLambda_adj[8,7]) + (aB_mat[8,6] * aLambda_adj[8,8]));
aU_seq[8,6] := aU_seq[8,6] - (rMPC_PGD_StepSize * aGrad_u[8,6]);
IF aU_seq[8,6] < arU_min[6] THEN
    aU_seq[8,6] := arU_min[6];
ELSIF aU_seq[8,6] > arU_max[6] THEN
    aU_seq[8,6] := arU_max[6];
END_IF;
IF (aU_seq[8,6] - aU_seq[7,6]) > arDU_max[6] THEN
    aU_seq[8,6] := aU_seq[7,6] + arDU_max[6];
ELSIF (aU_seq[7,6] - aU_seq[8,6]) > arDU_max[6] THEN
    aU_seq[8,6] := aU_seq[7,6] - arDU_max[6];
END_IF;

(* --- 3.3 Final Unrolled Horizon Evaluation & Quadratic Cost Decomposition --- *)
rMPC_Cost_State := 0.0;
rMPC_Cost_Control := 0.0;
rMPC_Cost_Slew := 0.0;
rMPC_Cost_Terminal := 0.0;

(* Horizon Step k = 1 Final State & Cost Accumulation *)
aX_pred[1,1] := ((aA_mat[1,1] * arX_hat[1]) + (aA_mat[1,2] * arX_hat[2]) + (aA_mat[1,3] * arX_hat[3]) + (aA_mat[1,4] * arX_hat[4]) + (aA_mat[1,5] * arX_hat[5]) + (aA_mat[1,6] * arX_hat[6]) + (aA_mat[1,7] * arX_hat[7]) + (aA_mat[1,8] * arX_hat[8])) + ((aB_mat[1,1] * aU_seq[1,1]) + (aB_mat[1,2] * aU_seq[1,2]) + (aB_mat[1,3] * aU_seq[1,3]) + (aB_mat[1,4] * aU_seq[1,4]) + (aB_mat[1,5] * aU_seq[1,5]) + (aB_mat[1,6] * aU_seq[1,6]));
aE_pred[1,1] := aX_pred[1,1] - arX_ref[1];
aX_pred[1,2] := ((aA_mat[2,1] * arX_hat[1]) + (aA_mat[2,2] * arX_hat[2]) + (aA_mat[2,3] * arX_hat[3]) + (aA_mat[2,4] * arX_hat[4]) + (aA_mat[2,5] * arX_hat[5]) + (aA_mat[2,6] * arX_hat[6]) + (aA_mat[2,7] * arX_hat[7]) + (aA_mat[2,8] * arX_hat[8])) + ((aB_mat[2,1] * aU_seq[1,1]) + (aB_mat[2,2] * aU_seq[1,2]) + (aB_mat[2,3] * aU_seq[1,3]) + (aB_mat[2,4] * aU_seq[1,4]) + (aB_mat[2,5] * aU_seq[1,5]) + (aB_mat[2,6] * aU_seq[1,6]));
aE_pred[1,2] := aX_pred[1,2] - arX_ref[2];
aX_pred[1,3] := ((aA_mat[3,1] * arX_hat[1]) + (aA_mat[3,2] * arX_hat[2]) + (aA_mat[3,3] * arX_hat[3]) + (aA_mat[3,4] * arX_hat[4]) + (aA_mat[3,5] * arX_hat[5]) + (aA_mat[3,6] * arX_hat[6]) + (aA_mat[3,7] * arX_hat[7]) + (aA_mat[3,8] * arX_hat[8])) + ((aB_mat[3,1] * aU_seq[1,1]) + (aB_mat[3,2] * aU_seq[1,2]) + (aB_mat[3,3] * aU_seq[1,3]) + (aB_mat[3,4] * aU_seq[1,4]) + (aB_mat[3,5] * aU_seq[1,5]) + (aB_mat[3,6] * aU_seq[1,6]));
aE_pred[1,3] := aX_pred[1,3] - arX_ref[3];
aX_pred[1,4] := ((aA_mat[4,1] * arX_hat[1]) + (aA_mat[4,2] * arX_hat[2]) + (aA_mat[4,3] * arX_hat[3]) + (aA_mat[4,4] * arX_hat[4]) + (aA_mat[4,5] * arX_hat[5]) + (aA_mat[4,6] * arX_hat[6]) + (aA_mat[4,7] * arX_hat[7]) + (aA_mat[4,8] * arX_hat[8])) + ((aB_mat[4,1] * aU_seq[1,1]) + (aB_mat[4,2] * aU_seq[1,2]) + (aB_mat[4,3] * aU_seq[1,3]) + (aB_mat[4,4] * aU_seq[1,4]) + (aB_mat[4,5] * aU_seq[1,5]) + (aB_mat[4,6] * aU_seq[1,6]));
aE_pred[1,4] := aX_pred[1,4] - arX_ref[4];
aX_pred[1,5] := ((aA_mat[5,1] * arX_hat[1]) + (aA_mat[5,2] * arX_hat[2]) + (aA_mat[5,3] * arX_hat[3]) + (aA_mat[5,4] * arX_hat[4]) + (aA_mat[5,5] * arX_hat[5]) + (aA_mat[5,6] * arX_hat[6]) + (aA_mat[5,7] * arX_hat[7]) + (aA_mat[5,8] * arX_hat[8])) + ((aB_mat[5,1] * aU_seq[1,1]) + (aB_mat[5,2] * aU_seq[1,2]) + (aB_mat[5,3] * aU_seq[1,3]) + (aB_mat[5,4] * aU_seq[1,4]) + (aB_mat[5,5] * aU_seq[1,5]) + (aB_mat[5,6] * aU_seq[1,6]));
aE_pred[1,5] := aX_pred[1,5] - arX_ref[5];
aX_pred[1,6] := ((aA_mat[6,1] * arX_hat[1]) + (aA_mat[6,2] * arX_hat[2]) + (aA_mat[6,3] * arX_hat[3]) + (aA_mat[6,4] * arX_hat[4]) + (aA_mat[6,5] * arX_hat[5]) + (aA_mat[6,6] * arX_hat[6]) + (aA_mat[6,7] * arX_hat[7]) + (aA_mat[6,8] * arX_hat[8])) + ((aB_mat[6,1] * aU_seq[1,1]) + (aB_mat[6,2] * aU_seq[1,2]) + (aB_mat[6,3] * aU_seq[1,3]) + (aB_mat[6,4] * aU_seq[1,4]) + (aB_mat[6,5] * aU_seq[1,5]) + (aB_mat[6,6] * aU_seq[1,6]));
aE_pred[1,6] := aX_pred[1,6] - arX_ref[6];
aX_pred[1,7] := ((aA_mat[7,1] * arX_hat[1]) + (aA_mat[7,2] * arX_hat[2]) + (aA_mat[7,3] * arX_hat[3]) + (aA_mat[7,4] * arX_hat[4]) + (aA_mat[7,5] * arX_hat[5]) + (aA_mat[7,6] * arX_hat[6]) + (aA_mat[7,7] * arX_hat[7]) + (aA_mat[7,8] * arX_hat[8])) + ((aB_mat[7,1] * aU_seq[1,1]) + (aB_mat[7,2] * aU_seq[1,2]) + (aB_mat[7,3] * aU_seq[1,3]) + (aB_mat[7,4] * aU_seq[1,4]) + (aB_mat[7,5] * aU_seq[1,5]) + (aB_mat[7,6] * aU_seq[1,6]));
aE_pred[1,7] := aX_pred[1,7] - arX_ref[7];
aX_pred[1,8] := ((aA_mat[8,1] * arX_hat[1]) + (aA_mat[8,2] * arX_hat[2]) + (aA_mat[8,3] * arX_hat[3]) + (aA_mat[8,4] * arX_hat[4]) + (aA_mat[8,5] * arX_hat[5]) + (aA_mat[8,6] * arX_hat[6]) + (aA_mat[8,7] * arX_hat[7]) + (aA_mat[8,8] * arX_hat[8])) + ((aB_mat[8,1] * aU_seq[1,1]) + (aB_mat[8,2] * aU_seq[1,2]) + (aB_mat[8,3] * aU_seq[1,3]) + (aB_mat[8,4] * aU_seq[1,4]) + (aB_mat[8,5] * aU_seq[1,5]) + (aB_mat[8,6] * aU_seq[1,6]));
aE_pred[1,8] := aX_pred[1,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,1] * ((aQ_mpc[1,1] * aE_pred[1,1]) + (aQ_mpc[1,2] * aE_pred[1,2]) + (aQ_mpc[1,3] * aE_pred[1,3]) + (aQ_mpc[1,4] * aE_pred[1,4]) + (aQ_mpc[1,5] * aE_pred[1,5]) + (aQ_mpc[1,6] * aE_pred[1,6]) + (aQ_mpc[1,7] * aE_pred[1,7]) + (aQ_mpc[1,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,2] * ((aQ_mpc[2,1] * aE_pred[1,1]) + (aQ_mpc[2,2] * aE_pred[1,2]) + (aQ_mpc[2,3] * aE_pred[1,3]) + (aQ_mpc[2,4] * aE_pred[1,4]) + (aQ_mpc[2,5] * aE_pred[1,5]) + (aQ_mpc[2,6] * aE_pred[1,6]) + (aQ_mpc[2,7] * aE_pred[1,7]) + (aQ_mpc[2,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,3] * ((aQ_mpc[3,1] * aE_pred[1,1]) + (aQ_mpc[3,2] * aE_pred[1,2]) + (aQ_mpc[3,3] * aE_pred[1,3]) + (aQ_mpc[3,4] * aE_pred[1,4]) + (aQ_mpc[3,5] * aE_pred[1,5]) + (aQ_mpc[3,6] * aE_pred[1,6]) + (aQ_mpc[3,7] * aE_pred[1,7]) + (aQ_mpc[3,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,4] * ((aQ_mpc[4,1] * aE_pred[1,1]) + (aQ_mpc[4,2] * aE_pred[1,2]) + (aQ_mpc[4,3] * aE_pred[1,3]) + (aQ_mpc[4,4] * aE_pred[1,4]) + (aQ_mpc[4,5] * aE_pred[1,5]) + (aQ_mpc[4,6] * aE_pred[1,6]) + (aQ_mpc[4,7] * aE_pred[1,7]) + (aQ_mpc[4,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,5] * ((aQ_mpc[5,1] * aE_pred[1,1]) + (aQ_mpc[5,2] * aE_pred[1,2]) + (aQ_mpc[5,3] * aE_pred[1,3]) + (aQ_mpc[5,4] * aE_pred[1,4]) + (aQ_mpc[5,5] * aE_pred[1,5]) + (aQ_mpc[5,6] * aE_pred[1,6]) + (aQ_mpc[5,7] * aE_pred[1,7]) + (aQ_mpc[5,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,6] * ((aQ_mpc[6,1] * aE_pred[1,1]) + (aQ_mpc[6,2] * aE_pred[1,2]) + (aQ_mpc[6,3] * aE_pred[1,3]) + (aQ_mpc[6,4] * aE_pred[1,4]) + (aQ_mpc[6,5] * aE_pred[1,5]) + (aQ_mpc[6,6] * aE_pred[1,6]) + (aQ_mpc[6,7] * aE_pred[1,7]) + (aQ_mpc[6,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,7] * ((aQ_mpc[7,1] * aE_pred[1,1]) + (aQ_mpc[7,2] * aE_pred[1,2]) + (aQ_mpc[7,3] * aE_pred[1,3]) + (aQ_mpc[7,4] * aE_pred[1,4]) + (aQ_mpc[7,5] * aE_pred[1,5]) + (aQ_mpc[7,6] * aE_pred[1,6]) + (aQ_mpc[7,7] * aE_pred[1,7]) + (aQ_mpc[7,8] * aE_pred[1,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[1,8] * ((aQ_mpc[8,1] * aE_pred[1,1]) + (aQ_mpc[8,2] * aE_pred[1,2]) + (aQ_mpc[8,3] * aE_pred[1,3]) + (aQ_mpc[8,4] * aE_pred[1,4]) + (aQ_mpc[8,5] * aE_pred[1,5]) + (aQ_mpc[8,6] * aE_pred[1,6]) + (aQ_mpc[8,7] * aE_pred[1,7]) + (aQ_mpc[8,8] * aE_pred[1,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[1,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[1,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[1,1] - arU_curr[1]) * (aU_seq[1,1] - arU_curr[1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[1,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[1,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[1,2] - arU_curr[2]) * (aU_seq[1,2] - arU_curr[2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[1,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[1,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[1,3] - arU_curr[3]) * (aU_seq[1,3] - arU_curr[3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[1,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[1,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[1,4] - arU_curr[4]) * (aU_seq[1,4] - arU_curr[4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[1,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[1,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[1,5] - arU_curr[5]) * (aU_seq[1,5] - arU_curr[5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[1,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[1,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[1,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[1,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[1,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[1,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[1,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[1,6] - arU_curr[6]) * (aU_seq[1,6] - arU_curr[6]));

(* Horizon Step k = 2 Final State & Cost Accumulation *)
aX_pred[2,1] := ((aA_mat[1,1] * aX_pred[1,1]) + (aA_mat[1,2] * aX_pred[1,2]) + (aA_mat[1,3] * aX_pred[1,3]) + (aA_mat[1,4] * aX_pred[1,4]) + (aA_mat[1,5] * aX_pred[1,5]) + (aA_mat[1,6] * aX_pred[1,6]) + (aA_mat[1,7] * aX_pred[1,7]) + (aA_mat[1,8] * aX_pred[1,8])) + ((aB_mat[1,1] * aU_seq[2,1]) + (aB_mat[1,2] * aU_seq[2,2]) + (aB_mat[1,3] * aU_seq[2,3]) + (aB_mat[1,4] * aU_seq[2,4]) + (aB_mat[1,5] * aU_seq[2,5]) + (aB_mat[1,6] * aU_seq[2,6]));
aE_pred[2,1] := aX_pred[2,1] - arX_ref[1];
aX_pred[2,2] := ((aA_mat[2,1] * aX_pred[1,1]) + (aA_mat[2,2] * aX_pred[1,2]) + (aA_mat[2,3] * aX_pred[1,3]) + (aA_mat[2,4] * aX_pred[1,4]) + (aA_mat[2,5] * aX_pred[1,5]) + (aA_mat[2,6] * aX_pred[1,6]) + (aA_mat[2,7] * aX_pred[1,7]) + (aA_mat[2,8] * aX_pred[1,8])) + ((aB_mat[2,1] * aU_seq[2,1]) + (aB_mat[2,2] * aU_seq[2,2]) + (aB_mat[2,3] * aU_seq[2,3]) + (aB_mat[2,4] * aU_seq[2,4]) + (aB_mat[2,5] * aU_seq[2,5]) + (aB_mat[2,6] * aU_seq[2,6]));
aE_pred[2,2] := aX_pred[2,2] - arX_ref[2];
aX_pred[2,3] := ((aA_mat[3,1] * aX_pred[1,1]) + (aA_mat[3,2] * aX_pred[1,2]) + (aA_mat[3,3] * aX_pred[1,3]) + (aA_mat[3,4] * aX_pred[1,4]) + (aA_mat[3,5] * aX_pred[1,5]) + (aA_mat[3,6] * aX_pred[1,6]) + (aA_mat[3,7] * aX_pred[1,7]) + (aA_mat[3,8] * aX_pred[1,8])) + ((aB_mat[3,1] * aU_seq[2,1]) + (aB_mat[3,2] * aU_seq[2,2]) + (aB_mat[3,3] * aU_seq[2,3]) + (aB_mat[3,4] * aU_seq[2,4]) + (aB_mat[3,5] * aU_seq[2,5]) + (aB_mat[3,6] * aU_seq[2,6]));
aE_pred[2,3] := aX_pred[2,3] - arX_ref[3];
aX_pred[2,4] := ((aA_mat[4,1] * aX_pred[1,1]) + (aA_mat[4,2] * aX_pred[1,2]) + (aA_mat[4,3] * aX_pred[1,3]) + (aA_mat[4,4] * aX_pred[1,4]) + (aA_mat[4,5] * aX_pred[1,5]) + (aA_mat[4,6] * aX_pred[1,6]) + (aA_mat[4,7] * aX_pred[1,7]) + (aA_mat[4,8] * aX_pred[1,8])) + ((aB_mat[4,1] * aU_seq[2,1]) + (aB_mat[4,2] * aU_seq[2,2]) + (aB_mat[4,3] * aU_seq[2,3]) + (aB_mat[4,4] * aU_seq[2,4]) + (aB_mat[4,5] * aU_seq[2,5]) + (aB_mat[4,6] * aU_seq[2,6]));
aE_pred[2,4] := aX_pred[2,4] - arX_ref[4];
aX_pred[2,5] := ((aA_mat[5,1] * aX_pred[1,1]) + (aA_mat[5,2] * aX_pred[1,2]) + (aA_mat[5,3] * aX_pred[1,3]) + (aA_mat[5,4] * aX_pred[1,4]) + (aA_mat[5,5] * aX_pred[1,5]) + (aA_mat[5,6] * aX_pred[1,6]) + (aA_mat[5,7] * aX_pred[1,7]) + (aA_mat[5,8] * aX_pred[1,8])) + ((aB_mat[5,1] * aU_seq[2,1]) + (aB_mat[5,2] * aU_seq[2,2]) + (aB_mat[5,3] * aU_seq[2,3]) + (aB_mat[5,4] * aU_seq[2,4]) + (aB_mat[5,5] * aU_seq[2,5]) + (aB_mat[5,6] * aU_seq[2,6]));
aE_pred[2,5] := aX_pred[2,5] - arX_ref[5];
aX_pred[2,6] := ((aA_mat[6,1] * aX_pred[1,1]) + (aA_mat[6,2] * aX_pred[1,2]) + (aA_mat[6,3] * aX_pred[1,3]) + (aA_mat[6,4] * aX_pred[1,4]) + (aA_mat[6,5] * aX_pred[1,5]) + (aA_mat[6,6] * aX_pred[1,6]) + (aA_mat[6,7] * aX_pred[1,7]) + (aA_mat[6,8] * aX_pred[1,8])) + ((aB_mat[6,1] * aU_seq[2,1]) + (aB_mat[6,2] * aU_seq[2,2]) + (aB_mat[6,3] * aU_seq[2,3]) + (aB_mat[6,4] * aU_seq[2,4]) + (aB_mat[6,5] * aU_seq[2,5]) + (aB_mat[6,6] * aU_seq[2,6]));
aE_pred[2,6] := aX_pred[2,6] - arX_ref[6];
aX_pred[2,7] := ((aA_mat[7,1] * aX_pred[1,1]) + (aA_mat[7,2] * aX_pred[1,2]) + (aA_mat[7,3] * aX_pred[1,3]) + (aA_mat[7,4] * aX_pred[1,4]) + (aA_mat[7,5] * aX_pred[1,5]) + (aA_mat[7,6] * aX_pred[1,6]) + (aA_mat[7,7] * aX_pred[1,7]) + (aA_mat[7,8] * aX_pred[1,8])) + ((aB_mat[7,1] * aU_seq[2,1]) + (aB_mat[7,2] * aU_seq[2,2]) + (aB_mat[7,3] * aU_seq[2,3]) + (aB_mat[7,4] * aU_seq[2,4]) + (aB_mat[7,5] * aU_seq[2,5]) + (aB_mat[7,6] * aU_seq[2,6]));
aE_pred[2,7] := aX_pred[2,7] - arX_ref[7];
aX_pred[2,8] := ((aA_mat[8,1] * aX_pred[1,1]) + (aA_mat[8,2] * aX_pred[1,2]) + (aA_mat[8,3] * aX_pred[1,3]) + (aA_mat[8,4] * aX_pred[1,4]) + (aA_mat[8,5] * aX_pred[1,5]) + (aA_mat[8,6] * aX_pred[1,6]) + (aA_mat[8,7] * aX_pred[1,7]) + (aA_mat[8,8] * aX_pred[1,8])) + ((aB_mat[8,1] * aU_seq[2,1]) + (aB_mat[8,2] * aU_seq[2,2]) + (aB_mat[8,3] * aU_seq[2,3]) + (aB_mat[8,4] * aU_seq[2,4]) + (aB_mat[8,5] * aU_seq[2,5]) + (aB_mat[8,6] * aU_seq[2,6]));
aE_pred[2,8] := aX_pred[2,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,1] * ((aQ_mpc[1,1] * aE_pred[2,1]) + (aQ_mpc[1,2] * aE_pred[2,2]) + (aQ_mpc[1,3] * aE_pred[2,3]) + (aQ_mpc[1,4] * aE_pred[2,4]) + (aQ_mpc[1,5] * aE_pred[2,5]) + (aQ_mpc[1,6] * aE_pred[2,6]) + (aQ_mpc[1,7] * aE_pred[2,7]) + (aQ_mpc[1,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,2] * ((aQ_mpc[2,1] * aE_pred[2,1]) + (aQ_mpc[2,2] * aE_pred[2,2]) + (aQ_mpc[2,3] * aE_pred[2,3]) + (aQ_mpc[2,4] * aE_pred[2,4]) + (aQ_mpc[2,5] * aE_pred[2,5]) + (aQ_mpc[2,6] * aE_pred[2,6]) + (aQ_mpc[2,7] * aE_pred[2,7]) + (aQ_mpc[2,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,3] * ((aQ_mpc[3,1] * aE_pred[2,1]) + (aQ_mpc[3,2] * aE_pred[2,2]) + (aQ_mpc[3,3] * aE_pred[2,3]) + (aQ_mpc[3,4] * aE_pred[2,4]) + (aQ_mpc[3,5] * aE_pred[2,5]) + (aQ_mpc[3,6] * aE_pred[2,6]) + (aQ_mpc[3,7] * aE_pred[2,7]) + (aQ_mpc[3,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,4] * ((aQ_mpc[4,1] * aE_pred[2,1]) + (aQ_mpc[4,2] * aE_pred[2,2]) + (aQ_mpc[4,3] * aE_pred[2,3]) + (aQ_mpc[4,4] * aE_pred[2,4]) + (aQ_mpc[4,5] * aE_pred[2,5]) + (aQ_mpc[4,6] * aE_pred[2,6]) + (aQ_mpc[4,7] * aE_pred[2,7]) + (aQ_mpc[4,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,5] * ((aQ_mpc[5,1] * aE_pred[2,1]) + (aQ_mpc[5,2] * aE_pred[2,2]) + (aQ_mpc[5,3] * aE_pred[2,3]) + (aQ_mpc[5,4] * aE_pred[2,4]) + (aQ_mpc[5,5] * aE_pred[2,5]) + (aQ_mpc[5,6] * aE_pred[2,6]) + (aQ_mpc[5,7] * aE_pred[2,7]) + (aQ_mpc[5,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,6] * ((aQ_mpc[6,1] * aE_pred[2,1]) + (aQ_mpc[6,2] * aE_pred[2,2]) + (aQ_mpc[6,3] * aE_pred[2,3]) + (aQ_mpc[6,4] * aE_pred[2,4]) + (aQ_mpc[6,5] * aE_pred[2,5]) + (aQ_mpc[6,6] * aE_pred[2,6]) + (aQ_mpc[6,7] * aE_pred[2,7]) + (aQ_mpc[6,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,7] * ((aQ_mpc[7,1] * aE_pred[2,1]) + (aQ_mpc[7,2] * aE_pred[2,2]) + (aQ_mpc[7,3] * aE_pred[2,3]) + (aQ_mpc[7,4] * aE_pred[2,4]) + (aQ_mpc[7,5] * aE_pred[2,5]) + (aQ_mpc[7,6] * aE_pred[2,6]) + (aQ_mpc[7,7] * aE_pred[2,7]) + (aQ_mpc[7,8] * aE_pred[2,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[2,8] * ((aQ_mpc[8,1] * aE_pred[2,1]) + (aQ_mpc[8,2] * aE_pred[2,2]) + (aQ_mpc[8,3] * aE_pred[2,3]) + (aQ_mpc[8,4] * aE_pred[2,4]) + (aQ_mpc[8,5] * aE_pred[2,5]) + (aQ_mpc[8,6] * aE_pred[2,6]) + (aQ_mpc[8,7] * aE_pred[2,7]) + (aQ_mpc[8,8] * aE_pred[2,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[2,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[2,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[2,1] - aU_seq[1,1]) * (aU_seq[2,1] - aU_seq[1,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[2,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[2,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[2,2] - aU_seq[1,2]) * (aU_seq[2,2] - aU_seq[1,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[2,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[2,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[2,3] - aU_seq[1,3]) * (aU_seq[2,3] - aU_seq[1,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[2,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[2,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[2,4] - aU_seq[1,4]) * (aU_seq[2,4] - aU_seq[1,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[2,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[2,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[2,5] - aU_seq[1,5]) * (aU_seq[2,5] - aU_seq[1,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[2,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[2,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[2,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[2,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[2,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[2,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[2,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[2,6] - aU_seq[1,6]) * (aU_seq[2,6] - aU_seq[1,6]));

(* Horizon Step k = 3 Final State & Cost Accumulation *)
aX_pred[3,1] := ((aA_mat[1,1] * aX_pred[2,1]) + (aA_mat[1,2] * aX_pred[2,2]) + (aA_mat[1,3] * aX_pred[2,3]) + (aA_mat[1,4] * aX_pred[2,4]) + (aA_mat[1,5] * aX_pred[2,5]) + (aA_mat[1,6] * aX_pred[2,6]) + (aA_mat[1,7] * aX_pred[2,7]) + (aA_mat[1,8] * aX_pred[2,8])) + ((aB_mat[1,1] * aU_seq[3,1]) + (aB_mat[1,2] * aU_seq[3,2]) + (aB_mat[1,3] * aU_seq[3,3]) + (aB_mat[1,4] * aU_seq[3,4]) + (aB_mat[1,5] * aU_seq[3,5]) + (aB_mat[1,6] * aU_seq[3,6]));
aE_pred[3,1] := aX_pred[3,1] - arX_ref[1];
aX_pred[3,2] := ((aA_mat[2,1] * aX_pred[2,1]) + (aA_mat[2,2] * aX_pred[2,2]) + (aA_mat[2,3] * aX_pred[2,3]) + (aA_mat[2,4] * aX_pred[2,4]) + (aA_mat[2,5] * aX_pred[2,5]) + (aA_mat[2,6] * aX_pred[2,6]) + (aA_mat[2,7] * aX_pred[2,7]) + (aA_mat[2,8] * aX_pred[2,8])) + ((aB_mat[2,1] * aU_seq[3,1]) + (aB_mat[2,2] * aU_seq[3,2]) + (aB_mat[2,3] * aU_seq[3,3]) + (aB_mat[2,4] * aU_seq[3,4]) + (aB_mat[2,5] * aU_seq[3,5]) + (aB_mat[2,6] * aU_seq[3,6]));
aE_pred[3,2] := aX_pred[3,2] - arX_ref[2];
aX_pred[3,3] := ((aA_mat[3,1] * aX_pred[2,1]) + (aA_mat[3,2] * aX_pred[2,2]) + (aA_mat[3,3] * aX_pred[2,3]) + (aA_mat[3,4] * aX_pred[2,4]) + (aA_mat[3,5] * aX_pred[2,5]) + (aA_mat[3,6] * aX_pred[2,6]) + (aA_mat[3,7] * aX_pred[2,7]) + (aA_mat[3,8] * aX_pred[2,8])) + ((aB_mat[3,1] * aU_seq[3,1]) + (aB_mat[3,2] * aU_seq[3,2]) + (aB_mat[3,3] * aU_seq[3,3]) + (aB_mat[3,4] * aU_seq[3,4]) + (aB_mat[3,5] * aU_seq[3,5]) + (aB_mat[3,6] * aU_seq[3,6]));
aE_pred[3,3] := aX_pred[3,3] - arX_ref[3];
aX_pred[3,4] := ((aA_mat[4,1] * aX_pred[2,1]) + (aA_mat[4,2] * aX_pred[2,2]) + (aA_mat[4,3] * aX_pred[2,3]) + (aA_mat[4,4] * aX_pred[2,4]) + (aA_mat[4,5] * aX_pred[2,5]) + (aA_mat[4,6] * aX_pred[2,6]) + (aA_mat[4,7] * aX_pred[2,7]) + (aA_mat[4,8] * aX_pred[2,8])) + ((aB_mat[4,1] * aU_seq[3,1]) + (aB_mat[4,2] * aU_seq[3,2]) + (aB_mat[4,3] * aU_seq[3,3]) + (aB_mat[4,4] * aU_seq[3,4]) + (aB_mat[4,5] * aU_seq[3,5]) + (aB_mat[4,6] * aU_seq[3,6]));
aE_pred[3,4] := aX_pred[3,4] - arX_ref[4];
aX_pred[3,5] := ((aA_mat[5,1] * aX_pred[2,1]) + (aA_mat[5,2] * aX_pred[2,2]) + (aA_mat[5,3] * aX_pred[2,3]) + (aA_mat[5,4] * aX_pred[2,4]) + (aA_mat[5,5] * aX_pred[2,5]) + (aA_mat[5,6] * aX_pred[2,6]) + (aA_mat[5,7] * aX_pred[2,7]) + (aA_mat[5,8] * aX_pred[2,8])) + ((aB_mat[5,1] * aU_seq[3,1]) + (aB_mat[5,2] * aU_seq[3,2]) + (aB_mat[5,3] * aU_seq[3,3]) + (aB_mat[5,4] * aU_seq[3,4]) + (aB_mat[5,5] * aU_seq[3,5]) + (aB_mat[5,6] * aU_seq[3,6]));
aE_pred[3,5] := aX_pred[3,5] - arX_ref[5];
aX_pred[3,6] := ((aA_mat[6,1] * aX_pred[2,1]) + (aA_mat[6,2] * aX_pred[2,2]) + (aA_mat[6,3] * aX_pred[2,3]) + (aA_mat[6,4] * aX_pred[2,4]) + (aA_mat[6,5] * aX_pred[2,5]) + (aA_mat[6,6] * aX_pred[2,6]) + (aA_mat[6,7] * aX_pred[2,7]) + (aA_mat[6,8] * aX_pred[2,8])) + ((aB_mat[6,1] * aU_seq[3,1]) + (aB_mat[6,2] * aU_seq[3,2]) + (aB_mat[6,3] * aU_seq[3,3]) + (aB_mat[6,4] * aU_seq[3,4]) + (aB_mat[6,5] * aU_seq[3,5]) + (aB_mat[6,6] * aU_seq[3,6]));
aE_pred[3,6] := aX_pred[3,6] - arX_ref[6];
aX_pred[3,7] := ((aA_mat[7,1] * aX_pred[2,1]) + (aA_mat[7,2] * aX_pred[2,2]) + (aA_mat[7,3] * aX_pred[2,3]) + (aA_mat[7,4] * aX_pred[2,4]) + (aA_mat[7,5] * aX_pred[2,5]) + (aA_mat[7,6] * aX_pred[2,6]) + (aA_mat[7,7] * aX_pred[2,7]) + (aA_mat[7,8] * aX_pred[2,8])) + ((aB_mat[7,1] * aU_seq[3,1]) + (aB_mat[7,2] * aU_seq[3,2]) + (aB_mat[7,3] * aU_seq[3,3]) + (aB_mat[7,4] * aU_seq[3,4]) + (aB_mat[7,5] * aU_seq[3,5]) + (aB_mat[7,6] * aU_seq[3,6]));
aE_pred[3,7] := aX_pred[3,7] - arX_ref[7];
aX_pred[3,8] := ((aA_mat[8,1] * aX_pred[2,1]) + (aA_mat[8,2] * aX_pred[2,2]) + (aA_mat[8,3] * aX_pred[2,3]) + (aA_mat[8,4] * aX_pred[2,4]) + (aA_mat[8,5] * aX_pred[2,5]) + (aA_mat[8,6] * aX_pred[2,6]) + (aA_mat[8,7] * aX_pred[2,7]) + (aA_mat[8,8] * aX_pred[2,8])) + ((aB_mat[8,1] * aU_seq[3,1]) + (aB_mat[8,2] * aU_seq[3,2]) + (aB_mat[8,3] * aU_seq[3,3]) + (aB_mat[8,4] * aU_seq[3,4]) + (aB_mat[8,5] * aU_seq[3,5]) + (aB_mat[8,6] * aU_seq[3,6]));
aE_pred[3,8] := aX_pred[3,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,1] * ((aQ_mpc[1,1] * aE_pred[3,1]) + (aQ_mpc[1,2] * aE_pred[3,2]) + (aQ_mpc[1,3] * aE_pred[3,3]) + (aQ_mpc[1,4] * aE_pred[3,4]) + (aQ_mpc[1,5] * aE_pred[3,5]) + (aQ_mpc[1,6] * aE_pred[3,6]) + (aQ_mpc[1,7] * aE_pred[3,7]) + (aQ_mpc[1,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,2] * ((aQ_mpc[2,1] * aE_pred[3,1]) + (aQ_mpc[2,2] * aE_pred[3,2]) + (aQ_mpc[2,3] * aE_pred[3,3]) + (aQ_mpc[2,4] * aE_pred[3,4]) + (aQ_mpc[2,5] * aE_pred[3,5]) + (aQ_mpc[2,6] * aE_pred[3,6]) + (aQ_mpc[2,7] * aE_pred[3,7]) + (aQ_mpc[2,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,3] * ((aQ_mpc[3,1] * aE_pred[3,1]) + (aQ_mpc[3,2] * aE_pred[3,2]) + (aQ_mpc[3,3] * aE_pred[3,3]) + (aQ_mpc[3,4] * aE_pred[3,4]) + (aQ_mpc[3,5] * aE_pred[3,5]) + (aQ_mpc[3,6] * aE_pred[3,6]) + (aQ_mpc[3,7] * aE_pred[3,7]) + (aQ_mpc[3,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,4] * ((aQ_mpc[4,1] * aE_pred[3,1]) + (aQ_mpc[4,2] * aE_pred[3,2]) + (aQ_mpc[4,3] * aE_pred[3,3]) + (aQ_mpc[4,4] * aE_pred[3,4]) + (aQ_mpc[4,5] * aE_pred[3,5]) + (aQ_mpc[4,6] * aE_pred[3,6]) + (aQ_mpc[4,7] * aE_pred[3,7]) + (aQ_mpc[4,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,5] * ((aQ_mpc[5,1] * aE_pred[3,1]) + (aQ_mpc[5,2] * aE_pred[3,2]) + (aQ_mpc[5,3] * aE_pred[3,3]) + (aQ_mpc[5,4] * aE_pred[3,4]) + (aQ_mpc[5,5] * aE_pred[3,5]) + (aQ_mpc[5,6] * aE_pred[3,6]) + (aQ_mpc[5,7] * aE_pred[3,7]) + (aQ_mpc[5,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,6] * ((aQ_mpc[6,1] * aE_pred[3,1]) + (aQ_mpc[6,2] * aE_pred[3,2]) + (aQ_mpc[6,3] * aE_pred[3,3]) + (aQ_mpc[6,4] * aE_pred[3,4]) + (aQ_mpc[6,5] * aE_pred[3,5]) + (aQ_mpc[6,6] * aE_pred[3,6]) + (aQ_mpc[6,7] * aE_pred[3,7]) + (aQ_mpc[6,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,7] * ((aQ_mpc[7,1] * aE_pred[3,1]) + (aQ_mpc[7,2] * aE_pred[3,2]) + (aQ_mpc[7,3] * aE_pred[3,3]) + (aQ_mpc[7,4] * aE_pred[3,4]) + (aQ_mpc[7,5] * aE_pred[3,5]) + (aQ_mpc[7,6] * aE_pred[3,6]) + (aQ_mpc[7,7] * aE_pred[3,7]) + (aQ_mpc[7,8] * aE_pred[3,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[3,8] * ((aQ_mpc[8,1] * aE_pred[3,1]) + (aQ_mpc[8,2] * aE_pred[3,2]) + (aQ_mpc[8,3] * aE_pred[3,3]) + (aQ_mpc[8,4] * aE_pred[3,4]) + (aQ_mpc[8,5] * aE_pred[3,5]) + (aQ_mpc[8,6] * aE_pred[3,6]) + (aQ_mpc[8,7] * aE_pred[3,7]) + (aQ_mpc[8,8] * aE_pred[3,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[3,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[3,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[3,1] - aU_seq[2,1]) * (aU_seq[3,1] - aU_seq[2,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[3,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[3,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[3,2] - aU_seq[2,2]) * (aU_seq[3,2] - aU_seq[2,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[3,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[3,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[3,3] - aU_seq[2,3]) * (aU_seq[3,3] - aU_seq[2,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[3,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[3,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[3,4] - aU_seq[2,4]) * (aU_seq[3,4] - aU_seq[2,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[3,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[3,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[3,5] - aU_seq[2,5]) * (aU_seq[3,5] - aU_seq[2,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[3,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[3,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[3,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[3,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[3,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[3,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[3,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[3,6] - aU_seq[2,6]) * (aU_seq[3,6] - aU_seq[2,6]));

(* Horizon Step k = 4 Final State & Cost Accumulation *)
aX_pred[4,1] := ((aA_mat[1,1] * aX_pred[3,1]) + (aA_mat[1,2] * aX_pred[3,2]) + (aA_mat[1,3] * aX_pred[3,3]) + (aA_mat[1,4] * aX_pred[3,4]) + (aA_mat[1,5] * aX_pred[3,5]) + (aA_mat[1,6] * aX_pred[3,6]) + (aA_mat[1,7] * aX_pred[3,7]) + (aA_mat[1,8] * aX_pred[3,8])) + ((aB_mat[1,1] * aU_seq[4,1]) + (aB_mat[1,2] * aU_seq[4,2]) + (aB_mat[1,3] * aU_seq[4,3]) + (aB_mat[1,4] * aU_seq[4,4]) + (aB_mat[1,5] * aU_seq[4,5]) + (aB_mat[1,6] * aU_seq[4,6]));
aE_pred[4,1] := aX_pred[4,1] - arX_ref[1];
aX_pred[4,2] := ((aA_mat[2,1] * aX_pred[3,1]) + (aA_mat[2,2] * aX_pred[3,2]) + (aA_mat[2,3] * aX_pred[3,3]) + (aA_mat[2,4] * aX_pred[3,4]) + (aA_mat[2,5] * aX_pred[3,5]) + (aA_mat[2,6] * aX_pred[3,6]) + (aA_mat[2,7] * aX_pred[3,7]) + (aA_mat[2,8] * aX_pred[3,8])) + ((aB_mat[2,1] * aU_seq[4,1]) + (aB_mat[2,2] * aU_seq[4,2]) + (aB_mat[2,3] * aU_seq[4,3]) + (aB_mat[2,4] * aU_seq[4,4]) + (aB_mat[2,5] * aU_seq[4,5]) + (aB_mat[2,6] * aU_seq[4,6]));
aE_pred[4,2] := aX_pred[4,2] - arX_ref[2];
aX_pred[4,3] := ((aA_mat[3,1] * aX_pred[3,1]) + (aA_mat[3,2] * aX_pred[3,2]) + (aA_mat[3,3] * aX_pred[3,3]) + (aA_mat[3,4] * aX_pred[3,4]) + (aA_mat[3,5] * aX_pred[3,5]) + (aA_mat[3,6] * aX_pred[3,6]) + (aA_mat[3,7] * aX_pred[3,7]) + (aA_mat[3,8] * aX_pred[3,8])) + ((aB_mat[3,1] * aU_seq[4,1]) + (aB_mat[3,2] * aU_seq[4,2]) + (aB_mat[3,3] * aU_seq[4,3]) + (aB_mat[3,4] * aU_seq[4,4]) + (aB_mat[3,5] * aU_seq[4,5]) + (aB_mat[3,6] * aU_seq[4,6]));
aE_pred[4,3] := aX_pred[4,3] - arX_ref[3];
aX_pred[4,4] := ((aA_mat[4,1] * aX_pred[3,1]) + (aA_mat[4,2] * aX_pred[3,2]) + (aA_mat[4,3] * aX_pred[3,3]) + (aA_mat[4,4] * aX_pred[3,4]) + (aA_mat[4,5] * aX_pred[3,5]) + (aA_mat[4,6] * aX_pred[3,6]) + (aA_mat[4,7] * aX_pred[3,7]) + (aA_mat[4,8] * aX_pred[3,8])) + ((aB_mat[4,1] * aU_seq[4,1]) + (aB_mat[4,2] * aU_seq[4,2]) + (aB_mat[4,3] * aU_seq[4,3]) + (aB_mat[4,4] * aU_seq[4,4]) + (aB_mat[4,5] * aU_seq[4,5]) + (aB_mat[4,6] * aU_seq[4,6]));
aE_pred[4,4] := aX_pred[4,4] - arX_ref[4];
aX_pred[4,5] := ((aA_mat[5,1] * aX_pred[3,1]) + (aA_mat[5,2] * aX_pred[3,2]) + (aA_mat[5,3] * aX_pred[3,3]) + (aA_mat[5,4] * aX_pred[3,4]) + (aA_mat[5,5] * aX_pred[3,5]) + (aA_mat[5,6] * aX_pred[3,6]) + (aA_mat[5,7] * aX_pred[3,7]) + (aA_mat[5,8] * aX_pred[3,8])) + ((aB_mat[5,1] * aU_seq[4,1]) + (aB_mat[5,2] * aU_seq[4,2]) + (aB_mat[5,3] * aU_seq[4,3]) + (aB_mat[5,4] * aU_seq[4,4]) + (aB_mat[5,5] * aU_seq[4,5]) + (aB_mat[5,6] * aU_seq[4,6]));
aE_pred[4,5] := aX_pred[4,5] - arX_ref[5];
aX_pred[4,6] := ((aA_mat[6,1] * aX_pred[3,1]) + (aA_mat[6,2] * aX_pred[3,2]) + (aA_mat[6,3] * aX_pred[3,3]) + (aA_mat[6,4] * aX_pred[3,4]) + (aA_mat[6,5] * aX_pred[3,5]) + (aA_mat[6,6] * aX_pred[3,6]) + (aA_mat[6,7] * aX_pred[3,7]) + (aA_mat[6,8] * aX_pred[3,8])) + ((aB_mat[6,1] * aU_seq[4,1]) + (aB_mat[6,2] * aU_seq[4,2]) + (aB_mat[6,3] * aU_seq[4,3]) + (aB_mat[6,4] * aU_seq[4,4]) + (aB_mat[6,5] * aU_seq[4,5]) + (aB_mat[6,6] * aU_seq[4,6]));
aE_pred[4,6] := aX_pred[4,6] - arX_ref[6];
aX_pred[4,7] := ((aA_mat[7,1] * aX_pred[3,1]) + (aA_mat[7,2] * aX_pred[3,2]) + (aA_mat[7,3] * aX_pred[3,3]) + (aA_mat[7,4] * aX_pred[3,4]) + (aA_mat[7,5] * aX_pred[3,5]) + (aA_mat[7,6] * aX_pred[3,6]) + (aA_mat[7,7] * aX_pred[3,7]) + (aA_mat[7,8] * aX_pred[3,8])) + ((aB_mat[7,1] * aU_seq[4,1]) + (aB_mat[7,2] * aU_seq[4,2]) + (aB_mat[7,3] * aU_seq[4,3]) + (aB_mat[7,4] * aU_seq[4,4]) + (aB_mat[7,5] * aU_seq[4,5]) + (aB_mat[7,6] * aU_seq[4,6]));
aE_pred[4,7] := aX_pred[4,7] - arX_ref[7];
aX_pred[4,8] := ((aA_mat[8,1] * aX_pred[3,1]) + (aA_mat[8,2] * aX_pred[3,2]) + (aA_mat[8,3] * aX_pred[3,3]) + (aA_mat[8,4] * aX_pred[3,4]) + (aA_mat[8,5] * aX_pred[3,5]) + (aA_mat[8,6] * aX_pred[3,6]) + (aA_mat[8,7] * aX_pred[3,7]) + (aA_mat[8,8] * aX_pred[3,8])) + ((aB_mat[8,1] * aU_seq[4,1]) + (aB_mat[8,2] * aU_seq[4,2]) + (aB_mat[8,3] * aU_seq[4,3]) + (aB_mat[8,4] * aU_seq[4,4]) + (aB_mat[8,5] * aU_seq[4,5]) + (aB_mat[8,6] * aU_seq[4,6]));
aE_pred[4,8] := aX_pred[4,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,1] * ((aQ_mpc[1,1] * aE_pred[4,1]) + (aQ_mpc[1,2] * aE_pred[4,2]) + (aQ_mpc[1,3] * aE_pred[4,3]) + (aQ_mpc[1,4] * aE_pred[4,4]) + (aQ_mpc[1,5] * aE_pred[4,5]) + (aQ_mpc[1,6] * aE_pred[4,6]) + (aQ_mpc[1,7] * aE_pred[4,7]) + (aQ_mpc[1,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,2] * ((aQ_mpc[2,1] * aE_pred[4,1]) + (aQ_mpc[2,2] * aE_pred[4,2]) + (aQ_mpc[2,3] * aE_pred[4,3]) + (aQ_mpc[2,4] * aE_pred[4,4]) + (aQ_mpc[2,5] * aE_pred[4,5]) + (aQ_mpc[2,6] * aE_pred[4,6]) + (aQ_mpc[2,7] * aE_pred[4,7]) + (aQ_mpc[2,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,3] * ((aQ_mpc[3,1] * aE_pred[4,1]) + (aQ_mpc[3,2] * aE_pred[4,2]) + (aQ_mpc[3,3] * aE_pred[4,3]) + (aQ_mpc[3,4] * aE_pred[4,4]) + (aQ_mpc[3,5] * aE_pred[4,5]) + (aQ_mpc[3,6] * aE_pred[4,6]) + (aQ_mpc[3,7] * aE_pred[4,7]) + (aQ_mpc[3,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,4] * ((aQ_mpc[4,1] * aE_pred[4,1]) + (aQ_mpc[4,2] * aE_pred[4,2]) + (aQ_mpc[4,3] * aE_pred[4,3]) + (aQ_mpc[4,4] * aE_pred[4,4]) + (aQ_mpc[4,5] * aE_pred[4,5]) + (aQ_mpc[4,6] * aE_pred[4,6]) + (aQ_mpc[4,7] * aE_pred[4,7]) + (aQ_mpc[4,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,5] * ((aQ_mpc[5,1] * aE_pred[4,1]) + (aQ_mpc[5,2] * aE_pred[4,2]) + (aQ_mpc[5,3] * aE_pred[4,3]) + (aQ_mpc[5,4] * aE_pred[4,4]) + (aQ_mpc[5,5] * aE_pred[4,5]) + (aQ_mpc[5,6] * aE_pred[4,6]) + (aQ_mpc[5,7] * aE_pred[4,7]) + (aQ_mpc[5,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,6] * ((aQ_mpc[6,1] * aE_pred[4,1]) + (aQ_mpc[6,2] * aE_pred[4,2]) + (aQ_mpc[6,3] * aE_pred[4,3]) + (aQ_mpc[6,4] * aE_pred[4,4]) + (aQ_mpc[6,5] * aE_pred[4,5]) + (aQ_mpc[6,6] * aE_pred[4,6]) + (aQ_mpc[6,7] * aE_pred[4,7]) + (aQ_mpc[6,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,7] * ((aQ_mpc[7,1] * aE_pred[4,1]) + (aQ_mpc[7,2] * aE_pred[4,2]) + (aQ_mpc[7,3] * aE_pred[4,3]) + (aQ_mpc[7,4] * aE_pred[4,4]) + (aQ_mpc[7,5] * aE_pred[4,5]) + (aQ_mpc[7,6] * aE_pred[4,6]) + (aQ_mpc[7,7] * aE_pred[4,7]) + (aQ_mpc[7,8] * aE_pred[4,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[4,8] * ((aQ_mpc[8,1] * aE_pred[4,1]) + (aQ_mpc[8,2] * aE_pred[4,2]) + (aQ_mpc[8,3] * aE_pred[4,3]) + (aQ_mpc[8,4] * aE_pred[4,4]) + (aQ_mpc[8,5] * aE_pred[4,5]) + (aQ_mpc[8,6] * aE_pred[4,6]) + (aQ_mpc[8,7] * aE_pred[4,7]) + (aQ_mpc[8,8] * aE_pred[4,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[4,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[4,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[4,1] - aU_seq[3,1]) * (aU_seq[4,1] - aU_seq[3,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[4,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[4,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[4,2] - aU_seq[3,2]) * (aU_seq[4,2] - aU_seq[3,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[4,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[4,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[4,3] - aU_seq[3,3]) * (aU_seq[4,3] - aU_seq[3,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[4,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[4,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[4,4] - aU_seq[3,4]) * (aU_seq[4,4] - aU_seq[3,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[4,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[4,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[4,5] - aU_seq[3,5]) * (aU_seq[4,5] - aU_seq[3,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[4,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[4,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[4,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[4,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[4,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[4,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[4,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[4,6] - aU_seq[3,6]) * (aU_seq[4,6] - aU_seq[3,6]));

(* Horizon Step k = 5 Final State & Cost Accumulation *)
aX_pred[5,1] := ((aA_mat[1,1] * aX_pred[4,1]) + (aA_mat[1,2] * aX_pred[4,2]) + (aA_mat[1,3] * aX_pred[4,3]) + (aA_mat[1,4] * aX_pred[4,4]) + (aA_mat[1,5] * aX_pred[4,5]) + (aA_mat[1,6] * aX_pred[4,6]) + (aA_mat[1,7] * aX_pred[4,7]) + (aA_mat[1,8] * aX_pred[4,8])) + ((aB_mat[1,1] * aU_seq[5,1]) + (aB_mat[1,2] * aU_seq[5,2]) + (aB_mat[1,3] * aU_seq[5,3]) + (aB_mat[1,4] * aU_seq[5,4]) + (aB_mat[1,5] * aU_seq[5,5]) + (aB_mat[1,6] * aU_seq[5,6]));
aE_pred[5,1] := aX_pred[5,1] - arX_ref[1];
aX_pred[5,2] := ((aA_mat[2,1] * aX_pred[4,1]) + (aA_mat[2,2] * aX_pred[4,2]) + (aA_mat[2,3] * aX_pred[4,3]) + (aA_mat[2,4] * aX_pred[4,4]) + (aA_mat[2,5] * aX_pred[4,5]) + (aA_mat[2,6] * aX_pred[4,6]) + (aA_mat[2,7] * aX_pred[4,7]) + (aA_mat[2,8] * aX_pred[4,8])) + ((aB_mat[2,1] * aU_seq[5,1]) + (aB_mat[2,2] * aU_seq[5,2]) + (aB_mat[2,3] * aU_seq[5,3]) + (aB_mat[2,4] * aU_seq[5,4]) + (aB_mat[2,5] * aU_seq[5,5]) + (aB_mat[2,6] * aU_seq[5,6]));
aE_pred[5,2] := aX_pred[5,2] - arX_ref[2];
aX_pred[5,3] := ((aA_mat[3,1] * aX_pred[4,1]) + (aA_mat[3,2] * aX_pred[4,2]) + (aA_mat[3,3] * aX_pred[4,3]) + (aA_mat[3,4] * aX_pred[4,4]) + (aA_mat[3,5] * aX_pred[4,5]) + (aA_mat[3,6] * aX_pred[4,6]) + (aA_mat[3,7] * aX_pred[4,7]) + (aA_mat[3,8] * aX_pred[4,8])) + ((aB_mat[3,1] * aU_seq[5,1]) + (aB_mat[3,2] * aU_seq[5,2]) + (aB_mat[3,3] * aU_seq[5,3]) + (aB_mat[3,4] * aU_seq[5,4]) + (aB_mat[3,5] * aU_seq[5,5]) + (aB_mat[3,6] * aU_seq[5,6]));
aE_pred[5,3] := aX_pred[5,3] - arX_ref[3];
aX_pred[5,4] := ((aA_mat[4,1] * aX_pred[4,1]) + (aA_mat[4,2] * aX_pred[4,2]) + (aA_mat[4,3] * aX_pred[4,3]) + (aA_mat[4,4] * aX_pred[4,4]) + (aA_mat[4,5] * aX_pred[4,5]) + (aA_mat[4,6] * aX_pred[4,6]) + (aA_mat[4,7] * aX_pred[4,7]) + (aA_mat[4,8] * aX_pred[4,8])) + ((aB_mat[4,1] * aU_seq[5,1]) + (aB_mat[4,2] * aU_seq[5,2]) + (aB_mat[4,3] * aU_seq[5,3]) + (aB_mat[4,4] * aU_seq[5,4]) + (aB_mat[4,5] * aU_seq[5,5]) + (aB_mat[4,6] * aU_seq[5,6]));
aE_pred[5,4] := aX_pred[5,4] - arX_ref[4];
aX_pred[5,5] := ((aA_mat[5,1] * aX_pred[4,1]) + (aA_mat[5,2] * aX_pred[4,2]) + (aA_mat[5,3] * aX_pred[4,3]) + (aA_mat[5,4] * aX_pred[4,4]) + (aA_mat[5,5] * aX_pred[4,5]) + (aA_mat[5,6] * aX_pred[4,6]) + (aA_mat[5,7] * aX_pred[4,7]) + (aA_mat[5,8] * aX_pred[4,8])) + ((aB_mat[5,1] * aU_seq[5,1]) + (aB_mat[5,2] * aU_seq[5,2]) + (aB_mat[5,3] * aU_seq[5,3]) + (aB_mat[5,4] * aU_seq[5,4]) + (aB_mat[5,5] * aU_seq[5,5]) + (aB_mat[5,6] * aU_seq[5,6]));
aE_pred[5,5] := aX_pred[5,5] - arX_ref[5];
aX_pred[5,6] := ((aA_mat[6,1] * aX_pred[4,1]) + (aA_mat[6,2] * aX_pred[4,2]) + (aA_mat[6,3] * aX_pred[4,3]) + (aA_mat[6,4] * aX_pred[4,4]) + (aA_mat[6,5] * aX_pred[4,5]) + (aA_mat[6,6] * aX_pred[4,6]) + (aA_mat[6,7] * aX_pred[4,7]) + (aA_mat[6,8] * aX_pred[4,8])) + ((aB_mat[6,1] * aU_seq[5,1]) + (aB_mat[6,2] * aU_seq[5,2]) + (aB_mat[6,3] * aU_seq[5,3]) + (aB_mat[6,4] * aU_seq[5,4]) + (aB_mat[6,5] * aU_seq[5,5]) + (aB_mat[6,6] * aU_seq[5,6]));
aE_pred[5,6] := aX_pred[5,6] - arX_ref[6];
aX_pred[5,7] := ((aA_mat[7,1] * aX_pred[4,1]) + (aA_mat[7,2] * aX_pred[4,2]) + (aA_mat[7,3] * aX_pred[4,3]) + (aA_mat[7,4] * aX_pred[4,4]) + (aA_mat[7,5] * aX_pred[4,5]) + (aA_mat[7,6] * aX_pred[4,6]) + (aA_mat[7,7] * aX_pred[4,7]) + (aA_mat[7,8] * aX_pred[4,8])) + ((aB_mat[7,1] * aU_seq[5,1]) + (aB_mat[7,2] * aU_seq[5,2]) + (aB_mat[7,3] * aU_seq[5,3]) + (aB_mat[7,4] * aU_seq[5,4]) + (aB_mat[7,5] * aU_seq[5,5]) + (aB_mat[7,6] * aU_seq[5,6]));
aE_pred[5,7] := aX_pred[5,7] - arX_ref[7];
aX_pred[5,8] := ((aA_mat[8,1] * aX_pred[4,1]) + (aA_mat[8,2] * aX_pred[4,2]) + (aA_mat[8,3] * aX_pred[4,3]) + (aA_mat[8,4] * aX_pred[4,4]) + (aA_mat[8,5] * aX_pred[4,5]) + (aA_mat[8,6] * aX_pred[4,6]) + (aA_mat[8,7] * aX_pred[4,7]) + (aA_mat[8,8] * aX_pred[4,8])) + ((aB_mat[8,1] * aU_seq[5,1]) + (aB_mat[8,2] * aU_seq[5,2]) + (aB_mat[8,3] * aU_seq[5,3]) + (aB_mat[8,4] * aU_seq[5,4]) + (aB_mat[8,5] * aU_seq[5,5]) + (aB_mat[8,6] * aU_seq[5,6]));
aE_pred[5,8] := aX_pred[5,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,1] * ((aQ_mpc[1,1] * aE_pred[5,1]) + (aQ_mpc[1,2] * aE_pred[5,2]) + (aQ_mpc[1,3] * aE_pred[5,3]) + (aQ_mpc[1,4] * aE_pred[5,4]) + (aQ_mpc[1,5] * aE_pred[5,5]) + (aQ_mpc[1,6] * aE_pred[5,6]) + (aQ_mpc[1,7] * aE_pred[5,7]) + (aQ_mpc[1,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,2] * ((aQ_mpc[2,1] * aE_pred[5,1]) + (aQ_mpc[2,2] * aE_pred[5,2]) + (aQ_mpc[2,3] * aE_pred[5,3]) + (aQ_mpc[2,4] * aE_pred[5,4]) + (aQ_mpc[2,5] * aE_pred[5,5]) + (aQ_mpc[2,6] * aE_pred[5,6]) + (aQ_mpc[2,7] * aE_pred[5,7]) + (aQ_mpc[2,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,3] * ((aQ_mpc[3,1] * aE_pred[5,1]) + (aQ_mpc[3,2] * aE_pred[5,2]) + (aQ_mpc[3,3] * aE_pred[5,3]) + (aQ_mpc[3,4] * aE_pred[5,4]) + (aQ_mpc[3,5] * aE_pred[5,5]) + (aQ_mpc[3,6] * aE_pred[5,6]) + (aQ_mpc[3,7] * aE_pred[5,7]) + (aQ_mpc[3,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,4] * ((aQ_mpc[4,1] * aE_pred[5,1]) + (aQ_mpc[4,2] * aE_pred[5,2]) + (aQ_mpc[4,3] * aE_pred[5,3]) + (aQ_mpc[4,4] * aE_pred[5,4]) + (aQ_mpc[4,5] * aE_pred[5,5]) + (aQ_mpc[4,6] * aE_pred[5,6]) + (aQ_mpc[4,7] * aE_pred[5,7]) + (aQ_mpc[4,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,5] * ((aQ_mpc[5,1] * aE_pred[5,1]) + (aQ_mpc[5,2] * aE_pred[5,2]) + (aQ_mpc[5,3] * aE_pred[5,3]) + (aQ_mpc[5,4] * aE_pred[5,4]) + (aQ_mpc[5,5] * aE_pred[5,5]) + (aQ_mpc[5,6] * aE_pred[5,6]) + (aQ_mpc[5,7] * aE_pred[5,7]) + (aQ_mpc[5,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,6] * ((aQ_mpc[6,1] * aE_pred[5,1]) + (aQ_mpc[6,2] * aE_pred[5,2]) + (aQ_mpc[6,3] * aE_pred[5,3]) + (aQ_mpc[6,4] * aE_pred[5,4]) + (aQ_mpc[6,5] * aE_pred[5,5]) + (aQ_mpc[6,6] * aE_pred[5,6]) + (aQ_mpc[6,7] * aE_pred[5,7]) + (aQ_mpc[6,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,7] * ((aQ_mpc[7,1] * aE_pred[5,1]) + (aQ_mpc[7,2] * aE_pred[5,2]) + (aQ_mpc[7,3] * aE_pred[5,3]) + (aQ_mpc[7,4] * aE_pred[5,4]) + (aQ_mpc[7,5] * aE_pred[5,5]) + (aQ_mpc[7,6] * aE_pred[5,6]) + (aQ_mpc[7,7] * aE_pred[5,7]) + (aQ_mpc[7,8] * aE_pred[5,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[5,8] * ((aQ_mpc[8,1] * aE_pred[5,1]) + (aQ_mpc[8,2] * aE_pred[5,2]) + (aQ_mpc[8,3] * aE_pred[5,3]) + (aQ_mpc[8,4] * aE_pred[5,4]) + (aQ_mpc[8,5] * aE_pred[5,5]) + (aQ_mpc[8,6] * aE_pred[5,6]) + (aQ_mpc[8,7] * aE_pred[5,7]) + (aQ_mpc[8,8] * aE_pred[5,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[5,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[5,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[5,1] - aU_seq[4,1]) * (aU_seq[5,1] - aU_seq[4,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[5,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[5,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[5,2] - aU_seq[4,2]) * (aU_seq[5,2] - aU_seq[4,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[5,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[5,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[5,3] - aU_seq[4,3]) * (aU_seq[5,3] - aU_seq[4,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[5,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[5,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[5,4] - aU_seq[4,4]) * (aU_seq[5,4] - aU_seq[4,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[5,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[5,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[5,5] - aU_seq[4,5]) * (aU_seq[5,5] - aU_seq[4,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[5,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[5,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[5,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[5,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[5,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[5,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[5,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[5,6] - aU_seq[4,6]) * (aU_seq[5,6] - aU_seq[4,6]));

(* Horizon Step k = 6 Final State & Cost Accumulation *)
aX_pred[6,1] := ((aA_mat[1,1] * aX_pred[5,1]) + (aA_mat[1,2] * aX_pred[5,2]) + (aA_mat[1,3] * aX_pred[5,3]) + (aA_mat[1,4] * aX_pred[5,4]) + (aA_mat[1,5] * aX_pred[5,5]) + (aA_mat[1,6] * aX_pred[5,6]) + (aA_mat[1,7] * aX_pred[5,7]) + (aA_mat[1,8] * aX_pred[5,8])) + ((aB_mat[1,1] * aU_seq[6,1]) + (aB_mat[1,2] * aU_seq[6,2]) + (aB_mat[1,3] * aU_seq[6,3]) + (aB_mat[1,4] * aU_seq[6,4]) + (aB_mat[1,5] * aU_seq[6,5]) + (aB_mat[1,6] * aU_seq[6,6]));
aE_pred[6,1] := aX_pred[6,1] - arX_ref[1];
aX_pred[6,2] := ((aA_mat[2,1] * aX_pred[5,1]) + (aA_mat[2,2] * aX_pred[5,2]) + (aA_mat[2,3] * aX_pred[5,3]) + (aA_mat[2,4] * aX_pred[5,4]) + (aA_mat[2,5] * aX_pred[5,5]) + (aA_mat[2,6] * aX_pred[5,6]) + (aA_mat[2,7] * aX_pred[5,7]) + (aA_mat[2,8] * aX_pred[5,8])) + ((aB_mat[2,1] * aU_seq[6,1]) + (aB_mat[2,2] * aU_seq[6,2]) + (aB_mat[2,3] * aU_seq[6,3]) + (aB_mat[2,4] * aU_seq[6,4]) + (aB_mat[2,5] * aU_seq[6,5]) + (aB_mat[2,6] * aU_seq[6,6]));
aE_pred[6,2] := aX_pred[6,2] - arX_ref[2];
aX_pred[6,3] := ((aA_mat[3,1] * aX_pred[5,1]) + (aA_mat[3,2] * aX_pred[5,2]) + (aA_mat[3,3] * aX_pred[5,3]) + (aA_mat[3,4] * aX_pred[5,4]) + (aA_mat[3,5] * aX_pred[5,5]) + (aA_mat[3,6] * aX_pred[5,6]) + (aA_mat[3,7] * aX_pred[5,7]) + (aA_mat[3,8] * aX_pred[5,8])) + ((aB_mat[3,1] * aU_seq[6,1]) + (aB_mat[3,2] * aU_seq[6,2]) + (aB_mat[3,3] * aU_seq[6,3]) + (aB_mat[3,4] * aU_seq[6,4]) + (aB_mat[3,5] * aU_seq[6,5]) + (aB_mat[3,6] * aU_seq[6,6]));
aE_pred[6,3] := aX_pred[6,3] - arX_ref[3];
aX_pred[6,4] := ((aA_mat[4,1] * aX_pred[5,1]) + (aA_mat[4,2] * aX_pred[5,2]) + (aA_mat[4,3] * aX_pred[5,3]) + (aA_mat[4,4] * aX_pred[5,4]) + (aA_mat[4,5] * aX_pred[5,5]) + (aA_mat[4,6] * aX_pred[5,6]) + (aA_mat[4,7] * aX_pred[5,7]) + (aA_mat[4,8] * aX_pred[5,8])) + ((aB_mat[4,1] * aU_seq[6,1]) + (aB_mat[4,2] * aU_seq[6,2]) + (aB_mat[4,3] * aU_seq[6,3]) + (aB_mat[4,4] * aU_seq[6,4]) + (aB_mat[4,5] * aU_seq[6,5]) + (aB_mat[4,6] * aU_seq[6,6]));
aE_pred[6,4] := aX_pred[6,4] - arX_ref[4];
aX_pred[6,5] := ((aA_mat[5,1] * aX_pred[5,1]) + (aA_mat[5,2] * aX_pred[5,2]) + (aA_mat[5,3] * aX_pred[5,3]) + (aA_mat[5,4] * aX_pred[5,4]) + (aA_mat[5,5] * aX_pred[5,5]) + (aA_mat[5,6] * aX_pred[5,6]) + (aA_mat[5,7] * aX_pred[5,7]) + (aA_mat[5,8] * aX_pred[5,8])) + ((aB_mat[5,1] * aU_seq[6,1]) + (aB_mat[5,2] * aU_seq[6,2]) + (aB_mat[5,3] * aU_seq[6,3]) + (aB_mat[5,4] * aU_seq[6,4]) + (aB_mat[5,5] * aU_seq[6,5]) + (aB_mat[5,6] * aU_seq[6,6]));
aE_pred[6,5] := aX_pred[6,5] - arX_ref[5];
aX_pred[6,6] := ((aA_mat[6,1] * aX_pred[5,1]) + (aA_mat[6,2] * aX_pred[5,2]) + (aA_mat[6,3] * aX_pred[5,3]) + (aA_mat[6,4] * aX_pred[5,4]) + (aA_mat[6,5] * aX_pred[5,5]) + (aA_mat[6,6] * aX_pred[5,6]) + (aA_mat[6,7] * aX_pred[5,7]) + (aA_mat[6,8] * aX_pred[5,8])) + ((aB_mat[6,1] * aU_seq[6,1]) + (aB_mat[6,2] * aU_seq[6,2]) + (aB_mat[6,3] * aU_seq[6,3]) + (aB_mat[6,4] * aU_seq[6,4]) + (aB_mat[6,5] * aU_seq[6,5]) + (aB_mat[6,6] * aU_seq[6,6]));
aE_pred[6,6] := aX_pred[6,6] - arX_ref[6];
aX_pred[6,7] := ((aA_mat[7,1] * aX_pred[5,1]) + (aA_mat[7,2] * aX_pred[5,2]) + (aA_mat[7,3] * aX_pred[5,3]) + (aA_mat[7,4] * aX_pred[5,4]) + (aA_mat[7,5] * aX_pred[5,5]) + (aA_mat[7,6] * aX_pred[5,6]) + (aA_mat[7,7] * aX_pred[5,7]) + (aA_mat[7,8] * aX_pred[5,8])) + ((aB_mat[7,1] * aU_seq[6,1]) + (aB_mat[7,2] * aU_seq[6,2]) + (aB_mat[7,3] * aU_seq[6,3]) + (aB_mat[7,4] * aU_seq[6,4]) + (aB_mat[7,5] * aU_seq[6,5]) + (aB_mat[7,6] * aU_seq[6,6]));
aE_pred[6,7] := aX_pred[6,7] - arX_ref[7];
aX_pred[6,8] := ((aA_mat[8,1] * aX_pred[5,1]) + (aA_mat[8,2] * aX_pred[5,2]) + (aA_mat[8,3] * aX_pred[5,3]) + (aA_mat[8,4] * aX_pred[5,4]) + (aA_mat[8,5] * aX_pred[5,5]) + (aA_mat[8,6] * aX_pred[5,6]) + (aA_mat[8,7] * aX_pred[5,7]) + (aA_mat[8,8] * aX_pred[5,8])) + ((aB_mat[8,1] * aU_seq[6,1]) + (aB_mat[8,2] * aU_seq[6,2]) + (aB_mat[8,3] * aU_seq[6,3]) + (aB_mat[8,4] * aU_seq[6,4]) + (aB_mat[8,5] * aU_seq[6,5]) + (aB_mat[8,6] * aU_seq[6,6]));
aE_pred[6,8] := aX_pred[6,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,1] * ((aQ_mpc[1,1] * aE_pred[6,1]) + (aQ_mpc[1,2] * aE_pred[6,2]) + (aQ_mpc[1,3] * aE_pred[6,3]) + (aQ_mpc[1,4] * aE_pred[6,4]) + (aQ_mpc[1,5] * aE_pred[6,5]) + (aQ_mpc[1,6] * aE_pred[6,6]) + (aQ_mpc[1,7] * aE_pred[6,7]) + (aQ_mpc[1,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,2] * ((aQ_mpc[2,1] * aE_pred[6,1]) + (aQ_mpc[2,2] * aE_pred[6,2]) + (aQ_mpc[2,3] * aE_pred[6,3]) + (aQ_mpc[2,4] * aE_pred[6,4]) + (aQ_mpc[2,5] * aE_pred[6,5]) + (aQ_mpc[2,6] * aE_pred[6,6]) + (aQ_mpc[2,7] * aE_pred[6,7]) + (aQ_mpc[2,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,3] * ((aQ_mpc[3,1] * aE_pred[6,1]) + (aQ_mpc[3,2] * aE_pred[6,2]) + (aQ_mpc[3,3] * aE_pred[6,3]) + (aQ_mpc[3,4] * aE_pred[6,4]) + (aQ_mpc[3,5] * aE_pred[6,5]) + (aQ_mpc[3,6] * aE_pred[6,6]) + (aQ_mpc[3,7] * aE_pred[6,7]) + (aQ_mpc[3,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,4] * ((aQ_mpc[4,1] * aE_pred[6,1]) + (aQ_mpc[4,2] * aE_pred[6,2]) + (aQ_mpc[4,3] * aE_pred[6,3]) + (aQ_mpc[4,4] * aE_pred[6,4]) + (aQ_mpc[4,5] * aE_pred[6,5]) + (aQ_mpc[4,6] * aE_pred[6,6]) + (aQ_mpc[4,7] * aE_pred[6,7]) + (aQ_mpc[4,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,5] * ((aQ_mpc[5,1] * aE_pred[6,1]) + (aQ_mpc[5,2] * aE_pred[6,2]) + (aQ_mpc[5,3] * aE_pred[6,3]) + (aQ_mpc[5,4] * aE_pred[6,4]) + (aQ_mpc[5,5] * aE_pred[6,5]) + (aQ_mpc[5,6] * aE_pred[6,6]) + (aQ_mpc[5,7] * aE_pred[6,7]) + (aQ_mpc[5,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,6] * ((aQ_mpc[6,1] * aE_pred[6,1]) + (aQ_mpc[6,2] * aE_pred[6,2]) + (aQ_mpc[6,3] * aE_pred[6,3]) + (aQ_mpc[6,4] * aE_pred[6,4]) + (aQ_mpc[6,5] * aE_pred[6,5]) + (aQ_mpc[6,6] * aE_pred[6,6]) + (aQ_mpc[6,7] * aE_pred[6,7]) + (aQ_mpc[6,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,7] * ((aQ_mpc[7,1] * aE_pred[6,1]) + (aQ_mpc[7,2] * aE_pred[6,2]) + (aQ_mpc[7,3] * aE_pred[6,3]) + (aQ_mpc[7,4] * aE_pred[6,4]) + (aQ_mpc[7,5] * aE_pred[6,5]) + (aQ_mpc[7,6] * aE_pred[6,6]) + (aQ_mpc[7,7] * aE_pred[6,7]) + (aQ_mpc[7,8] * aE_pred[6,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[6,8] * ((aQ_mpc[8,1] * aE_pred[6,1]) + (aQ_mpc[8,2] * aE_pred[6,2]) + (aQ_mpc[8,3] * aE_pred[6,3]) + (aQ_mpc[8,4] * aE_pred[6,4]) + (aQ_mpc[8,5] * aE_pred[6,5]) + (aQ_mpc[8,6] * aE_pred[6,6]) + (aQ_mpc[8,7] * aE_pred[6,7]) + (aQ_mpc[8,8] * aE_pred[6,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[6,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[6,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[6,1] - aU_seq[5,1]) * (aU_seq[6,1] - aU_seq[5,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[6,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[6,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[6,2] - aU_seq[5,2]) * (aU_seq[6,2] - aU_seq[5,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[6,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[6,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[6,3] - aU_seq[5,3]) * (aU_seq[6,3] - aU_seq[5,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[6,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[6,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[6,4] - aU_seq[5,4]) * (aU_seq[6,4] - aU_seq[5,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[6,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[6,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[6,5] - aU_seq[5,5]) * (aU_seq[6,5] - aU_seq[5,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[6,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[6,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[6,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[6,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[6,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[6,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[6,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[6,6] - aU_seq[5,6]) * (aU_seq[6,6] - aU_seq[5,6]));

(* Horizon Step k = 7 Final State & Cost Accumulation *)
aX_pred[7,1] := ((aA_mat[1,1] * aX_pred[6,1]) + (aA_mat[1,2] * aX_pred[6,2]) + (aA_mat[1,3] * aX_pred[6,3]) + (aA_mat[1,4] * aX_pred[6,4]) + (aA_mat[1,5] * aX_pred[6,5]) + (aA_mat[1,6] * aX_pred[6,6]) + (aA_mat[1,7] * aX_pred[6,7]) + (aA_mat[1,8] * aX_pred[6,8])) + ((aB_mat[1,1] * aU_seq[7,1]) + (aB_mat[1,2] * aU_seq[7,2]) + (aB_mat[1,3] * aU_seq[7,3]) + (aB_mat[1,4] * aU_seq[7,4]) + (aB_mat[1,5] * aU_seq[7,5]) + (aB_mat[1,6] * aU_seq[7,6]));
aE_pred[7,1] := aX_pred[7,1] - arX_ref[1];
aX_pred[7,2] := ((aA_mat[2,1] * aX_pred[6,1]) + (aA_mat[2,2] * aX_pred[6,2]) + (aA_mat[2,3] * aX_pred[6,3]) + (aA_mat[2,4] * aX_pred[6,4]) + (aA_mat[2,5] * aX_pred[6,5]) + (aA_mat[2,6] * aX_pred[6,6]) + (aA_mat[2,7] * aX_pred[6,7]) + (aA_mat[2,8] * aX_pred[6,8])) + ((aB_mat[2,1] * aU_seq[7,1]) + (aB_mat[2,2] * aU_seq[7,2]) + (aB_mat[2,3] * aU_seq[7,3]) + (aB_mat[2,4] * aU_seq[7,4]) + (aB_mat[2,5] * aU_seq[7,5]) + (aB_mat[2,6] * aU_seq[7,6]));
aE_pred[7,2] := aX_pred[7,2] - arX_ref[2];
aX_pred[7,3] := ((aA_mat[3,1] * aX_pred[6,1]) + (aA_mat[3,2] * aX_pred[6,2]) + (aA_mat[3,3] * aX_pred[6,3]) + (aA_mat[3,4] * aX_pred[6,4]) + (aA_mat[3,5] * aX_pred[6,5]) + (aA_mat[3,6] * aX_pred[6,6]) + (aA_mat[3,7] * aX_pred[6,7]) + (aA_mat[3,8] * aX_pred[6,8])) + ((aB_mat[3,1] * aU_seq[7,1]) + (aB_mat[3,2] * aU_seq[7,2]) + (aB_mat[3,3] * aU_seq[7,3]) + (aB_mat[3,4] * aU_seq[7,4]) + (aB_mat[3,5] * aU_seq[7,5]) + (aB_mat[3,6] * aU_seq[7,6]));
aE_pred[7,3] := aX_pred[7,3] - arX_ref[3];
aX_pred[7,4] := ((aA_mat[4,1] * aX_pred[6,1]) + (aA_mat[4,2] * aX_pred[6,2]) + (aA_mat[4,3] * aX_pred[6,3]) + (aA_mat[4,4] * aX_pred[6,4]) + (aA_mat[4,5] * aX_pred[6,5]) + (aA_mat[4,6] * aX_pred[6,6]) + (aA_mat[4,7] * aX_pred[6,7]) + (aA_mat[4,8] * aX_pred[6,8])) + ((aB_mat[4,1] * aU_seq[7,1]) + (aB_mat[4,2] * aU_seq[7,2]) + (aB_mat[4,3] * aU_seq[7,3]) + (aB_mat[4,4] * aU_seq[7,4]) + (aB_mat[4,5] * aU_seq[7,5]) + (aB_mat[4,6] * aU_seq[7,6]));
aE_pred[7,4] := aX_pred[7,4] - arX_ref[4];
aX_pred[7,5] := ((aA_mat[5,1] * aX_pred[6,1]) + (aA_mat[5,2] * aX_pred[6,2]) + (aA_mat[5,3] * aX_pred[6,3]) + (aA_mat[5,4] * aX_pred[6,4]) + (aA_mat[5,5] * aX_pred[6,5]) + (aA_mat[5,6] * aX_pred[6,6]) + (aA_mat[5,7] * aX_pred[6,7]) + (aA_mat[5,8] * aX_pred[6,8])) + ((aB_mat[5,1] * aU_seq[7,1]) + (aB_mat[5,2] * aU_seq[7,2]) + (aB_mat[5,3] * aU_seq[7,3]) + (aB_mat[5,4] * aU_seq[7,4]) + (aB_mat[5,5] * aU_seq[7,5]) + (aB_mat[5,6] * aU_seq[7,6]));
aE_pred[7,5] := aX_pred[7,5] - arX_ref[5];
aX_pred[7,6] := ((aA_mat[6,1] * aX_pred[6,1]) + (aA_mat[6,2] * aX_pred[6,2]) + (aA_mat[6,3] * aX_pred[6,3]) + (aA_mat[6,4] * aX_pred[6,4]) + (aA_mat[6,5] * aX_pred[6,5]) + (aA_mat[6,6] * aX_pred[6,6]) + (aA_mat[6,7] * aX_pred[6,7]) + (aA_mat[6,8] * aX_pred[6,8])) + ((aB_mat[6,1] * aU_seq[7,1]) + (aB_mat[6,2] * aU_seq[7,2]) + (aB_mat[6,3] * aU_seq[7,3]) + (aB_mat[6,4] * aU_seq[7,4]) + (aB_mat[6,5] * aU_seq[7,5]) + (aB_mat[6,6] * aU_seq[7,6]));
aE_pred[7,6] := aX_pred[7,6] - arX_ref[6];
aX_pred[7,7] := ((aA_mat[7,1] * aX_pred[6,1]) + (aA_mat[7,2] * aX_pred[6,2]) + (aA_mat[7,3] * aX_pred[6,3]) + (aA_mat[7,4] * aX_pred[6,4]) + (aA_mat[7,5] * aX_pred[6,5]) + (aA_mat[7,6] * aX_pred[6,6]) + (aA_mat[7,7] * aX_pred[6,7]) + (aA_mat[7,8] * aX_pred[6,8])) + ((aB_mat[7,1] * aU_seq[7,1]) + (aB_mat[7,2] * aU_seq[7,2]) + (aB_mat[7,3] * aU_seq[7,3]) + (aB_mat[7,4] * aU_seq[7,4]) + (aB_mat[7,5] * aU_seq[7,5]) + (aB_mat[7,6] * aU_seq[7,6]));
aE_pred[7,7] := aX_pred[7,7] - arX_ref[7];
aX_pred[7,8] := ((aA_mat[8,1] * aX_pred[6,1]) + (aA_mat[8,2] * aX_pred[6,2]) + (aA_mat[8,3] * aX_pred[6,3]) + (aA_mat[8,4] * aX_pred[6,4]) + (aA_mat[8,5] * aX_pred[6,5]) + (aA_mat[8,6] * aX_pred[6,6]) + (aA_mat[8,7] * aX_pred[6,7]) + (aA_mat[8,8] * aX_pred[6,8])) + ((aB_mat[8,1] * aU_seq[7,1]) + (aB_mat[8,2] * aU_seq[7,2]) + (aB_mat[8,3] * aU_seq[7,3]) + (aB_mat[8,4] * aU_seq[7,4]) + (aB_mat[8,5] * aU_seq[7,5]) + (aB_mat[8,6] * aU_seq[7,6]));
aE_pred[7,8] := aX_pred[7,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,1] * ((aQ_mpc[1,1] * aE_pred[7,1]) + (aQ_mpc[1,2] * aE_pred[7,2]) + (aQ_mpc[1,3] * aE_pred[7,3]) + (aQ_mpc[1,4] * aE_pred[7,4]) + (aQ_mpc[1,5] * aE_pred[7,5]) + (aQ_mpc[1,6] * aE_pred[7,6]) + (aQ_mpc[1,7] * aE_pred[7,7]) + (aQ_mpc[1,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,2] * ((aQ_mpc[2,1] * aE_pred[7,1]) + (aQ_mpc[2,2] * aE_pred[7,2]) + (aQ_mpc[2,3] * aE_pred[7,3]) + (aQ_mpc[2,4] * aE_pred[7,4]) + (aQ_mpc[2,5] * aE_pred[7,5]) + (aQ_mpc[2,6] * aE_pred[7,6]) + (aQ_mpc[2,7] * aE_pred[7,7]) + (aQ_mpc[2,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,3] * ((aQ_mpc[3,1] * aE_pred[7,1]) + (aQ_mpc[3,2] * aE_pred[7,2]) + (aQ_mpc[3,3] * aE_pred[7,3]) + (aQ_mpc[3,4] * aE_pred[7,4]) + (aQ_mpc[3,5] * aE_pred[7,5]) + (aQ_mpc[3,6] * aE_pred[7,6]) + (aQ_mpc[3,7] * aE_pred[7,7]) + (aQ_mpc[3,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,4] * ((aQ_mpc[4,1] * aE_pred[7,1]) + (aQ_mpc[4,2] * aE_pred[7,2]) + (aQ_mpc[4,3] * aE_pred[7,3]) + (aQ_mpc[4,4] * aE_pred[7,4]) + (aQ_mpc[4,5] * aE_pred[7,5]) + (aQ_mpc[4,6] * aE_pred[7,6]) + (aQ_mpc[4,7] * aE_pred[7,7]) + (aQ_mpc[4,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,5] * ((aQ_mpc[5,1] * aE_pred[7,1]) + (aQ_mpc[5,2] * aE_pred[7,2]) + (aQ_mpc[5,3] * aE_pred[7,3]) + (aQ_mpc[5,4] * aE_pred[7,4]) + (aQ_mpc[5,5] * aE_pred[7,5]) + (aQ_mpc[5,6] * aE_pred[7,6]) + (aQ_mpc[5,7] * aE_pred[7,7]) + (aQ_mpc[5,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,6] * ((aQ_mpc[6,1] * aE_pred[7,1]) + (aQ_mpc[6,2] * aE_pred[7,2]) + (aQ_mpc[6,3] * aE_pred[7,3]) + (aQ_mpc[6,4] * aE_pred[7,4]) + (aQ_mpc[6,5] * aE_pred[7,5]) + (aQ_mpc[6,6] * aE_pred[7,6]) + (aQ_mpc[6,7] * aE_pred[7,7]) + (aQ_mpc[6,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,7] * ((aQ_mpc[7,1] * aE_pred[7,1]) + (aQ_mpc[7,2] * aE_pred[7,2]) + (aQ_mpc[7,3] * aE_pred[7,3]) + (aQ_mpc[7,4] * aE_pred[7,4]) + (aQ_mpc[7,5] * aE_pred[7,5]) + (aQ_mpc[7,6] * aE_pred[7,6]) + (aQ_mpc[7,7] * aE_pred[7,7]) + (aQ_mpc[7,8] * aE_pred[7,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[7,8] * ((aQ_mpc[8,1] * aE_pred[7,1]) + (aQ_mpc[8,2] * aE_pred[7,2]) + (aQ_mpc[8,3] * aE_pred[7,3]) + (aQ_mpc[8,4] * aE_pred[7,4]) + (aQ_mpc[8,5] * aE_pred[7,5]) + (aQ_mpc[8,6] * aE_pred[7,6]) + (aQ_mpc[8,7] * aE_pred[7,7]) + (aQ_mpc[8,8] * aE_pred[7,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[7,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[7,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[7,1] - aU_seq[6,1]) * (aU_seq[7,1] - aU_seq[6,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[7,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[7,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[7,2] - aU_seq[6,2]) * (aU_seq[7,2] - aU_seq[6,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[7,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[7,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[7,3] - aU_seq[6,3]) * (aU_seq[7,3] - aU_seq[6,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[7,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[7,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[7,4] - aU_seq[6,4]) * (aU_seq[7,4] - aU_seq[6,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[7,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[7,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[7,5] - aU_seq[6,5]) * (aU_seq[7,5] - aU_seq[6,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[7,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[7,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[7,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[7,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[7,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[7,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[7,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[7,6] - aU_seq[6,6]) * (aU_seq[7,6] - aU_seq[6,6]));

(* Horizon Step k = 8 Final State & Cost Accumulation *)
aX_pred[8,1] := ((aA_mat[1,1] * aX_pred[7,1]) + (aA_mat[1,2] * aX_pred[7,2]) + (aA_mat[1,3] * aX_pred[7,3]) + (aA_mat[1,4] * aX_pred[7,4]) + (aA_mat[1,5] * aX_pred[7,5]) + (aA_mat[1,6] * aX_pred[7,6]) + (aA_mat[1,7] * aX_pred[7,7]) + (aA_mat[1,8] * aX_pred[7,8])) + ((aB_mat[1,1] * aU_seq[8,1]) + (aB_mat[1,2] * aU_seq[8,2]) + (aB_mat[1,3] * aU_seq[8,3]) + (aB_mat[1,4] * aU_seq[8,4]) + (aB_mat[1,5] * aU_seq[8,5]) + (aB_mat[1,6] * aU_seq[8,6]));
aE_pred[8,1] := aX_pred[8,1] - arX_ref[1];
aX_pred[8,2] := ((aA_mat[2,1] * aX_pred[7,1]) + (aA_mat[2,2] * aX_pred[7,2]) + (aA_mat[2,3] * aX_pred[7,3]) + (aA_mat[2,4] * aX_pred[7,4]) + (aA_mat[2,5] * aX_pred[7,5]) + (aA_mat[2,6] * aX_pred[7,6]) + (aA_mat[2,7] * aX_pred[7,7]) + (aA_mat[2,8] * aX_pred[7,8])) + ((aB_mat[2,1] * aU_seq[8,1]) + (aB_mat[2,2] * aU_seq[8,2]) + (aB_mat[2,3] * aU_seq[8,3]) + (aB_mat[2,4] * aU_seq[8,4]) + (aB_mat[2,5] * aU_seq[8,5]) + (aB_mat[2,6] * aU_seq[8,6]));
aE_pred[8,2] := aX_pred[8,2] - arX_ref[2];
aX_pred[8,3] := ((aA_mat[3,1] * aX_pred[7,1]) + (aA_mat[3,2] * aX_pred[7,2]) + (aA_mat[3,3] * aX_pred[7,3]) + (aA_mat[3,4] * aX_pred[7,4]) + (aA_mat[3,5] * aX_pred[7,5]) + (aA_mat[3,6] * aX_pred[7,6]) + (aA_mat[3,7] * aX_pred[7,7]) + (aA_mat[3,8] * aX_pred[7,8])) + ((aB_mat[3,1] * aU_seq[8,1]) + (aB_mat[3,2] * aU_seq[8,2]) + (aB_mat[3,3] * aU_seq[8,3]) + (aB_mat[3,4] * aU_seq[8,4]) + (aB_mat[3,5] * aU_seq[8,5]) + (aB_mat[3,6] * aU_seq[8,6]));
aE_pred[8,3] := aX_pred[8,3] - arX_ref[3];
aX_pred[8,4] := ((aA_mat[4,1] * aX_pred[7,1]) + (aA_mat[4,2] * aX_pred[7,2]) + (aA_mat[4,3] * aX_pred[7,3]) + (aA_mat[4,4] * aX_pred[7,4]) + (aA_mat[4,5] * aX_pred[7,5]) + (aA_mat[4,6] * aX_pred[7,6]) + (aA_mat[4,7] * aX_pred[7,7]) + (aA_mat[4,8] * aX_pred[7,8])) + ((aB_mat[4,1] * aU_seq[8,1]) + (aB_mat[4,2] * aU_seq[8,2]) + (aB_mat[4,3] * aU_seq[8,3]) + (aB_mat[4,4] * aU_seq[8,4]) + (aB_mat[4,5] * aU_seq[8,5]) + (aB_mat[4,6] * aU_seq[8,6]));
aE_pred[8,4] := aX_pred[8,4] - arX_ref[4];
aX_pred[8,5] := ((aA_mat[5,1] * aX_pred[7,1]) + (aA_mat[5,2] * aX_pred[7,2]) + (aA_mat[5,3] * aX_pred[7,3]) + (aA_mat[5,4] * aX_pred[7,4]) + (aA_mat[5,5] * aX_pred[7,5]) + (aA_mat[5,6] * aX_pred[7,6]) + (aA_mat[5,7] * aX_pred[7,7]) + (aA_mat[5,8] * aX_pred[7,8])) + ((aB_mat[5,1] * aU_seq[8,1]) + (aB_mat[5,2] * aU_seq[8,2]) + (aB_mat[5,3] * aU_seq[8,3]) + (aB_mat[5,4] * aU_seq[8,4]) + (aB_mat[5,5] * aU_seq[8,5]) + (aB_mat[5,6] * aU_seq[8,6]));
aE_pred[8,5] := aX_pred[8,5] - arX_ref[5];
aX_pred[8,6] := ((aA_mat[6,1] * aX_pred[7,1]) + (aA_mat[6,2] * aX_pred[7,2]) + (aA_mat[6,3] * aX_pred[7,3]) + (aA_mat[6,4] * aX_pred[7,4]) + (aA_mat[6,5] * aX_pred[7,5]) + (aA_mat[6,6] * aX_pred[7,6]) + (aA_mat[6,7] * aX_pred[7,7]) + (aA_mat[6,8] * aX_pred[7,8])) + ((aB_mat[6,1] * aU_seq[8,1]) + (aB_mat[6,2] * aU_seq[8,2]) + (aB_mat[6,3] * aU_seq[8,3]) + (aB_mat[6,4] * aU_seq[8,4]) + (aB_mat[6,5] * aU_seq[8,5]) + (aB_mat[6,6] * aU_seq[8,6]));
aE_pred[8,6] := aX_pred[8,6] - arX_ref[6];
aX_pred[8,7] := ((aA_mat[7,1] * aX_pred[7,1]) + (aA_mat[7,2] * aX_pred[7,2]) + (aA_mat[7,3] * aX_pred[7,3]) + (aA_mat[7,4] * aX_pred[7,4]) + (aA_mat[7,5] * aX_pred[7,5]) + (aA_mat[7,6] * aX_pred[7,6]) + (aA_mat[7,7] * aX_pred[7,7]) + (aA_mat[7,8] * aX_pred[7,8])) + ((aB_mat[7,1] * aU_seq[8,1]) + (aB_mat[7,2] * aU_seq[8,2]) + (aB_mat[7,3] * aU_seq[8,3]) + (aB_mat[7,4] * aU_seq[8,4]) + (aB_mat[7,5] * aU_seq[8,5]) + (aB_mat[7,6] * aU_seq[8,6]));
aE_pred[8,7] := aX_pred[8,7] - arX_ref[7];
aX_pred[8,8] := ((aA_mat[8,1] * aX_pred[7,1]) + (aA_mat[8,2] * aX_pred[7,2]) + (aA_mat[8,3] * aX_pred[7,3]) + (aA_mat[8,4] * aX_pred[7,4]) + (aA_mat[8,5] * aX_pred[7,5]) + (aA_mat[8,6] * aX_pred[7,6]) + (aA_mat[8,7] * aX_pred[7,7]) + (aA_mat[8,8] * aX_pred[7,8])) + ((aB_mat[8,1] * aU_seq[8,1]) + (aB_mat[8,2] * aU_seq[8,2]) + (aB_mat[8,3] * aU_seq[8,3]) + (aB_mat[8,4] * aU_seq[8,4]) + (aB_mat[8,5] * aU_seq[8,5]) + (aB_mat[8,6] * aU_seq[8,6]));
aE_pred[8,8] := aX_pred[8,8] - arX_ref[8];
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,1] * ((aQ_mpc[1,1] * aE_pred[8,1]) + (aQ_mpc[1,2] * aE_pred[8,2]) + (aQ_mpc[1,3] * aE_pred[8,3]) + (aQ_mpc[1,4] * aE_pred[8,4]) + (aQ_mpc[1,5] * aE_pred[8,5]) + (aQ_mpc[1,6] * aE_pred[8,6]) + (aQ_mpc[1,7] * aE_pred[8,7]) + (aQ_mpc[1,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,2] * ((aQ_mpc[2,1] * aE_pred[8,1]) + (aQ_mpc[2,2] * aE_pred[8,2]) + (aQ_mpc[2,3] * aE_pred[8,3]) + (aQ_mpc[2,4] * aE_pred[8,4]) + (aQ_mpc[2,5] * aE_pred[8,5]) + (aQ_mpc[2,6] * aE_pred[8,6]) + (aQ_mpc[2,7] * aE_pred[8,7]) + (aQ_mpc[2,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,3] * ((aQ_mpc[3,1] * aE_pred[8,1]) + (aQ_mpc[3,2] * aE_pred[8,2]) + (aQ_mpc[3,3] * aE_pred[8,3]) + (aQ_mpc[3,4] * aE_pred[8,4]) + (aQ_mpc[3,5] * aE_pred[8,5]) + (aQ_mpc[3,6] * aE_pred[8,6]) + (aQ_mpc[3,7] * aE_pred[8,7]) + (aQ_mpc[3,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,4] * ((aQ_mpc[4,1] * aE_pred[8,1]) + (aQ_mpc[4,2] * aE_pred[8,2]) + (aQ_mpc[4,3] * aE_pred[8,3]) + (aQ_mpc[4,4] * aE_pred[8,4]) + (aQ_mpc[4,5] * aE_pred[8,5]) + (aQ_mpc[4,6] * aE_pred[8,6]) + (aQ_mpc[4,7] * aE_pred[8,7]) + (aQ_mpc[4,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,5] * ((aQ_mpc[5,1] * aE_pred[8,1]) + (aQ_mpc[5,2] * aE_pred[8,2]) + (aQ_mpc[5,3] * aE_pred[8,3]) + (aQ_mpc[5,4] * aE_pred[8,4]) + (aQ_mpc[5,5] * aE_pred[8,5]) + (aQ_mpc[5,6] * aE_pred[8,6]) + (aQ_mpc[5,7] * aE_pred[8,7]) + (aQ_mpc[5,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,6] * ((aQ_mpc[6,1] * aE_pred[8,1]) + (aQ_mpc[6,2] * aE_pred[8,2]) + (aQ_mpc[6,3] * aE_pred[8,3]) + (aQ_mpc[6,4] * aE_pred[8,4]) + (aQ_mpc[6,5] * aE_pred[8,5]) + (aQ_mpc[6,6] * aE_pred[8,6]) + (aQ_mpc[6,7] * aE_pred[8,7]) + (aQ_mpc[6,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,7] * ((aQ_mpc[7,1] * aE_pred[8,1]) + (aQ_mpc[7,2] * aE_pred[8,2]) + (aQ_mpc[7,3] * aE_pred[8,3]) + (aQ_mpc[7,4] * aE_pred[8,4]) + (aQ_mpc[7,5] * aE_pred[8,5]) + (aQ_mpc[7,6] * aE_pred[8,6]) + (aQ_mpc[7,7] * aE_pred[8,7]) + (aQ_mpc[7,8] * aE_pred[8,8])));
rMPC_Cost_State := rMPC_Cost_State + (aE_pred[8,8] * ((aQ_mpc[8,1] * aE_pred[8,1]) + (aQ_mpc[8,2] * aE_pred[8,2]) + (aQ_mpc[8,3] * aE_pred[8,3]) + (aQ_mpc[8,4] * aE_pred[8,4]) + (aQ_mpc[8,5] * aE_pred[8,5]) + (aQ_mpc[8,6] * aE_pred[8,6]) + (aQ_mpc[8,7] * aE_pred[8,7]) + (aQ_mpc[8,8] * aE_pred[8,8])));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[8,1] - arU_ref[1]) * ((aR_mpc[1,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[1,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[1,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[1,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[1,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[1,6] * (aU_seq[8,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[1] * (aU_seq[8,1] - aU_seq[7,1]) * (aU_seq[8,1] - aU_seq[7,1]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[8,2] - arU_ref[2]) * ((aR_mpc[2,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[2,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[2,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[2,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[2,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[2,6] * (aU_seq[8,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[2] * (aU_seq[8,2] - aU_seq[7,2]) * (aU_seq[8,2] - aU_seq[7,2]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[8,3] - arU_ref[3]) * ((aR_mpc[3,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[3,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[3,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[3,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[3,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[3,6] * (aU_seq[8,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[3] * (aU_seq[8,3] - aU_seq[7,3]) * (aU_seq[8,3] - aU_seq[7,3]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[8,4] - arU_ref[4]) * ((aR_mpc[4,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[4,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[4,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[4,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[4,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[4,6] * (aU_seq[8,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[4] * (aU_seq[8,4] - aU_seq[7,4]) * (aU_seq[8,4] - aU_seq[7,4]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[8,5] - arU_ref[5]) * ((aR_mpc[5,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[5,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[5,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[5,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[5,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[5,6] * (aU_seq[8,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[5] * (aU_seq[8,5] - aU_seq[7,5]) * (aU_seq[8,5] - aU_seq[7,5]));
rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[8,6] - arU_ref[6]) * ((aR_mpc[6,1] * (aU_seq[8,1] - arU_ref[1])) + (aR_mpc[6,2] * (aU_seq[8,2] - arU_ref[2])) + (aR_mpc[6,3] * (aU_seq[8,3] - arU_ref[3])) + (aR_mpc[6,4] * (aU_seq[8,4] - arU_ref[4])) + (aR_mpc[6,5] * (aU_seq[8,5] - arU_ref[5])) + (aR_mpc[6,6] * (aU_seq[8,6] - arU_ref[6]))));
rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[6] * (aU_seq[8,6] - aU_seq[7,6]) * (aU_seq[8,6] - aU_seq[7,6]));

(* Terminal Riccati Cost e[8]^T * P_term * e[8] *)
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,1] * ((aP_term[1,1] * aE_pred[8,1]) + (aP_term[1,2] * aE_pred[8,2]) + (aP_term[1,3] * aE_pred[8,3]) + (aP_term[1,4] * aE_pred[8,4]) + (aP_term[1,5] * aE_pred[8,5]) + (aP_term[1,6] * aE_pred[8,6]) + (aP_term[1,7] * aE_pred[8,7]) + (aP_term[1,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,2] * ((aP_term[2,1] * aE_pred[8,1]) + (aP_term[2,2] * aE_pred[8,2]) + (aP_term[2,3] * aE_pred[8,3]) + (aP_term[2,4] * aE_pred[8,4]) + (aP_term[2,5] * aE_pred[8,5]) + (aP_term[2,6] * aE_pred[8,6]) + (aP_term[2,7] * aE_pred[8,7]) + (aP_term[2,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,3] * ((aP_term[3,1] * aE_pred[8,1]) + (aP_term[3,2] * aE_pred[8,2]) + (aP_term[3,3] * aE_pred[8,3]) + (aP_term[3,4] * aE_pred[8,4]) + (aP_term[3,5] * aE_pred[8,5]) + (aP_term[3,6] * aE_pred[8,6]) + (aP_term[3,7] * aE_pred[8,7]) + (aP_term[3,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,4] * ((aP_term[4,1] * aE_pred[8,1]) + (aP_term[4,2] * aE_pred[8,2]) + (aP_term[4,3] * aE_pred[8,3]) + (aP_term[4,4] * aE_pred[8,4]) + (aP_term[4,5] * aE_pred[8,5]) + (aP_term[4,6] * aE_pred[8,6]) + (aP_term[4,7] * aE_pred[8,7]) + (aP_term[4,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,5] * ((aP_term[5,1] * aE_pred[8,1]) + (aP_term[5,2] * aE_pred[8,2]) + (aP_term[5,3] * aE_pred[8,3]) + (aP_term[5,4] * aE_pred[8,4]) + (aP_term[5,5] * aE_pred[8,5]) + (aP_term[5,6] * aE_pred[8,6]) + (aP_term[5,7] * aE_pred[8,7]) + (aP_term[5,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,6] * ((aP_term[6,1] * aE_pred[8,1]) + (aP_term[6,2] * aE_pred[8,2]) + (aP_term[6,3] * aE_pred[8,3]) + (aP_term[6,4] * aE_pred[8,4]) + (aP_term[6,5] * aE_pred[8,5]) + (aP_term[6,6] * aE_pred[8,6]) + (aP_term[6,7] * aE_pred[8,7]) + (aP_term[6,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,7] * ((aP_term[7,1] * aE_pred[8,1]) + (aP_term[7,2] * aE_pred[8,2]) + (aP_term[7,3] * aE_pred[8,3]) + (aP_term[7,4] * aE_pred[8,4]) + (aP_term[7,5] * aE_pred[8,5]) + (aP_term[7,6] * aE_pred[8,6]) + (aP_term[7,7] * aE_pred[8,7]) + (aP_term[7,8] * aE_pred[8,8])));
rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,8] * ((aP_term[8,1] * aE_pred[8,1]) + (aP_term[8,2] * aE_pred[8,2]) + (aP_term[8,3] * aE_pred[8,3]) + (aP_term[8,4] * aE_pred[8,4]) + (aP_term[8,5] * aE_pred[8,5]) + (aP_term[8,6] * aE_pred[8,6]) + (aP_term[8,7] * aE_pred[8,7]) + (aP_term[8,8] * aE_pred[8,8])));
rMPC_Cost_Total := rMPC_Cost_State + rMPC_Cost_Control + rMPC_Cost_Slew + rMPC_Cost_Terminal;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PACKML FSM & VHP BIO-DECONTAMINATION CYCLE  *)
(* ============================================================================ *)
IF iState_PackML <> iPrevState_PackML THEN
    rPackML_DwellTimer_s := 0.0;
    iPrevState_PackML := iState_PackML;
ELSE
    rPackML_DwellTimer_s := rPackML_DwellTimer_s + rDt_s;
END_IF;

(* --- 4.1 Global Safety Abort Priority Override --- *)
IF bSIF_SafeLatch OR bIn_Cmd_Abort THEN
    IF (iState_PackML <> cPACKML_ABORTING) AND (iState_PackML <> cPACKML_ABORTED) THEN
        iState_PackML := cPACKML_ABORTING;
        rPackML_DwellTimer_s := 0.0;
    END_IF;
END_IF;

(* --- 4.2 17-State ISA-88 / PackML State Machine --- *)
CASE iState_PackML OF
    cPACKML_UNDEFINED:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_Emit1_HV_SP_keV := 0.0;
        rOut_Emit1_BeamCurr_SP_mA := 0.0;
        rOut_Emit2_HV_SP_keV := 0.0;
        rOut_Emit2_BeamCurr_SP_mA := 0.0;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_RinseWaterValve_Pct := 0.0;
        rOut_SterileN2BlowValve_Pct := 0.0;
        rOut_VHP_InjectionRate_gmin := 0.0;
        IF bIn_SystemEnable AND NOT bSIF_SafeLatch THEN
            iState_PackML := cPACKML_STOPPED;
        END_IF;

    cPACKML_CLEARING:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_VHP_InjectionRate_gmin := 0.0;
        bOut_VHP_CatalyticLoopActive := TRUE;
        rOut_HEPA_SupplyBlower_Pct := 45.0;
        rOut_IsoZ1_ExhaustDamper_Pct := 50.0;
        rOut_IsoZ2_ExhaustDamper_Pct := 50.0;
        rOut_IsoZ3_ExhaustDamper_Pct := 50.0;
        IF (NOT bSIF_SafeLatch) AND (rIn_VHP_ExhaustCatalyst_ppm < 1.0) AND (rPackML_DwellTimer_s >= 2.0) THEN
            iState_PackML := cPACKML_STOPPED;
        ELSIF bSIF_SafeLatch THEN
            iState_PackML := cPACKML_ABORTING;
        END_IF;

    cPACKML_STOPPED:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_Emit1_HV_SP_keV := 0.0;
        rOut_Emit1_BeamCurr_SP_mA := 0.0;
        rOut_Emit2_HV_SP_keV := 0.0;
        rOut_Emit2_BeamCurr_SP_mA := 0.0;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_RinseWaterValve_Pct := 0.0;
        rOut_SterileN2BlowValve_Pct := 0.0;
        rOut_FoilCoolingN2Valve_Pct := 15.0;
        rOut_HEPA_SupplyBlower_Pct := 35.0;
        rOut_IsoZ1_ExhaustDamper_Pct := 35.0;
        rOut_IsoZ2_ExhaustDamper_Pct := 35.0;
        rOut_IsoZ3_ExhaustDamper_Pct := 35.0;
        rOut_VHP_InjectionRate_gmin := 0.0;
        bOut_VHP_CatalyticLoopActive := FALSE;
        IF bIn_Cmd_Reset AND bIn_SystemEnable AND (NOT bSIF_SafeLatch) THEN
            iState_PackML := cPACKML_RESETTING;
        END_IF;

    cPACKML_RESETTING:
        (* Establish baseline ISO 5 isolator overpressure cascade > 40 [Pa] & pre-cool Ti foils *)
        rOut_HEPA_SupplyBlower_Pct := 62.0;
        rOut_IsoZ1_ExhaustDamper_Pct := 38.0;
        rOut_IsoZ2_ExhaustDamper_Pct := 42.0;
        rOut_IsoZ3_ExhaustDamper_Pct := 46.0;
        rOut_FoilCoolingN2Valve_Pct := 45.0;
        rOut_MagneticScanAmp_mA := 450.0;
        IF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF (rOut_Est_IsolatorCascade_Pa >= 40.0) AND (rIn_Emit1_VacuumPress_Pa < 0.05) AND (rIn_Emit2_VacuumPress_Pa < 0.05) AND (rPackML_DwellTimer_s >= 3.0) THEN
            iState_PackML := cPACKML_IDLE;
        END_IF;

    cPACKML_IDLE:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_HEPA_SupplyBlower_Pct := 65.0;
        rOut_FoilCoolingN2Valve_Pct := 40.0;
        (* Automated 5-Stage VHP Isolator Bio-Decontamination Sub-FSM when requested *)
        IF bIn_VHP_CycleRequest THEN
            IF iVHP_Phase = 0 THEN
                iVHP_Phase := 1;
                rVHP_PhaseTimer_s := 0.0;
                rVHP_IntegralDose_ppm_s := 0.0;
                bVHP_SterileValid := FALSE;
            END_IF;
            rVHP_PhaseTimer_s := rVHP_PhaseTimer_s + rDt_s;
            CASE iVHP_Phase OF
                1:
                    (* VHP Phase 1: Conditioning - Dehumidify isolator < 35% RH & heat flash vaporizer to 125 [deg C] *)
                    rOut_VHP_VaporizerTemp_SP_degC := 125.0;
                    rOut_VHP_InjectionRate_gmin := 0.0;
                    bOut_VHP_CatalyticLoopActive := FALSE;
                    rOut_HEPA_SupplyBlower_Pct := 50.0;
                    IF (rIn_VHP_VaporizerTemp_degC >= 120.0) AND (rIn_IsolatorRH_Pct <= 40.0) AND (rVHP_PhaseTimer_s >= 10.0) THEN
                        iVHP_Phase := 2;
                        rVHP_PhaseTimer_s := 0.0;
                    END_IF;
                2:
                    (* VHP Phase 2: Gassing - Ramp 35% H2O2 injection to achieve >= 450 [ppm] vapor plateau *)
                    rOut_VHP_VaporizerTemp_SP_degC := 128.0;
                    rOut_VHP_InjectionRate_gmin := 28.0;
                    rOut_HEPA_SupplyBlower_Pct := 30.0;
                    IF arTMR_Voted[6] >= 450.0 THEN
                        iVHP_Phase := 3;
                        rVHP_PhaseTimer_s := 0.0;
                    END_IF;
                3:
                    (* VHP Phase 3: Dwell/Contact - Maintain 450-650 [ppm] for 6-log Geobacillus stearothermophilus kill *)
                    rOut_VHP_VaporizerTemp_SP_degC := 125.0;
                    IF arTMR_Voted[6] < 500.0 THEN
                        rOut_VHP_InjectionRate_gmin := 14.0;
                    ELSIF arTMR_Voted[6] > 600.0 THEN
                        rOut_VHP_InjectionRate_gmin := 4.0;
                    ELSE
                        rOut_VHP_InjectionRate_gmin := 8.5;
                    END_IF;
                    rVHP_IntegralDose_ppm_s := rVHP_IntegralDose_ppm_s + (arTMR_Voted[6] * rDt_s);
                    IF (rVHP_PhaseTimer_s >= 180.0) AND (rVHP_IntegralDose_ppm_s >= 81000.0) THEN
                        iVHP_Phase := 4;
                        rVHP_PhaseTimer_s := 0.0;
                    END_IF;
                4:
                    (* VHP Phase 4: Aeration - High-rate sterile air sweep & catalytic decomposition *)
                    rOut_VHP_InjectionRate_gmin := 0.0;
                    rOut_VHP_VaporizerTemp_SP_degC := 45.0;
                    bOut_VHP_CatalyticLoopActive := TRUE;
                    rOut_HEPA_SupplyBlower_Pct := 95.0;
                    rOut_IsoZ1_ExhaustDamper_Pct := 85.0;
                    rOut_IsoZ2_ExhaustDamper_Pct := 85.0;
                    rOut_IsoZ3_ExhaustDamper_Pct := 85.0;
                    IF (arTMR_Voted[6] < 1.0) AND (rIn_VHP_ExhaustCatalyst_ppm < 0.5) AND (rVHP_PhaseTimer_s >= 30.0) THEN
                        iVHP_Phase := 5;
                        rVHP_PhaseTimer_s := 0.0;
                    END_IF;
                5:
                    (* VHP Phase 5: Catalytic Clearance Verification *)
                    rOut_VHP_InjectionRate_gmin := 0.0;
                    bOut_VHP_CatalyticLoopActive := FALSE;
                    rOut_HEPA_SupplyBlower_Pct := 65.0;
                    IF (arTMR_Voted[6] < 0.8) AND (rVHP_PhaseTimer_s >= 5.0) THEN
                        bVHP_SterileValid := TRUE;
                        iVHP_Phase := 0;
                    END_IF;
            ELSE
                iVHP_Phase := 0;
            END_CASE;
        ELSE
            iVHP_Phase := 0;
            rOut_VHP_InjectionRate_gmin := 0.0;
            bOut_VHP_CatalyticLoopActive := FALSE;
        END_IF;

        IF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF bIn_Cmd_Start AND (iVHP_Phase = 0) AND bIn_RinseSIP_Completed AND (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN
            iState_PackML := cPACKML_STARTING;
        END_IF;

    cPACKML_STARTING:
        (* Ramp carousel, establish rinsing water pressure, ramp dual 200 [keV] E-Beam cathodes *)
        rOut_HEPA_SupplyBlower_Pct := 70.0;
        rOut_FoilCoolingN2Valve_Pct := 65.0;
        rOut_MagneticScanAmp_mA := 850.0;
        rOut_CarouselSpeed_SP_bph := MIN(rIn_TargetThroughput_bph, rOut_CarouselSpeed_SP_bph + (12000.0 * rDt_s));
        rOut_RinseWaterValve_Pct := 45.0;
        rOut_SterileN2BlowValve_Pct := 50.0;
        IF (rIn_Emit1_CoolingN2Press_bar >= 3.5) AND (rIn_Emit2_CoolingN2Press_bar >= 3.5) THEN
            bOut_Emit1_HV_Enable := TRUE;
            bOut_Emit2_HV_Enable := TRUE;
            rOut_Emit1_HV_SP_keV := MIN(200.0, rOut_Emit1_HV_SP_keV + (50.0 * rDt_s));
            rOut_Emit2_HV_SP_keV := MIN(200.0, rOut_Emit2_HV_SP_keV + (50.0 * rDt_s));
            rOut_Emit1_BeamCurr_SP_mA := MIN(18.0, rOut_Emit1_BeamCurr_SP_mA + (6.0 * rDt_s));
            rOut_Emit2_BeamCurr_SP_mA := MIN(15.0, rOut_Emit2_BeamCurr_SP_mA + (5.0 * rDt_s));
        END_IF;
        IF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF (arTMR_Voted[1] >= 185.0) AND (arTMR_Voted[3] >= 185.0) AND (rIn_CarouselVelocity_bph >= 0.85 * rIn_TargetThroughput_bph) THEN
            iState_PackML := cPACKML_EXECUTE;
        END_IF;

    cPACKML_EXECUTE:
        (* Bumpless Optimal Control Handoff from Unrolled N=8 MPC Solver aU_seq[1,1..6] *)
        bOut_Emit1_HV_Enable := TRUE;
        bOut_Emit2_HV_Enable := TRUE;
        rOut_Emit1_HV_SP_keV := 200.0;
        rOut_Emit2_HV_SP_keV := 200.0;
        rOut_Emit1_BeamCurr_SP_mA := aU_seq[1,1];
        rOut_Emit2_BeamCurr_SP_mA := aU_seq[1,2];
        rOut_FoilCoolingN2Valve_Pct := aU_seq[1,3];
        rOut_HEPA_SupplyBlower_Pct := aU_seq[1,4];
        rOut_IsoZ1_ExhaustDamper_Pct := aU_seq[1,5];
        rOut_IsoZ2_ExhaustDamper_Pct := MAX(15.0, MIN(90.0, aU_seq[1,5] + 4.0));
        rOut_IsoZ3_ExhaustDamper_Pct := MAX(15.0, MIN(90.0, aU_seq[1,5] + 8.0));
        rOut_CarouselSpeed_SP_bph := aU_seq[1,6] * 1000.0;
        rOut_RinseWaterValve_Pct := MAX(20.0, MIN(95.0, (rIn_CarouselVelocity_bph / 48000.0) * 68.0));
        rOut_SterileN2BlowValve_Pct := 72.0;
        rOut_MagneticScanAmp_mA := 920.0;
        IF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF bIn_Cmd_Hold OR bIn_StarwheelJamSwitch THEN
            iState_PackML := cPACKML_HOLDING;
        ELSIF bIn_Cmd_Suspend OR (NOT bIn_OutfeedBottleTransferOK) THEN
            iState_PackML := cPACKML_SUSPENDING;
        ELSIF (NOT bIn_InfeedBottlePresent) AND (rPackML_DwellTimer_s >= 15.0) THEN
            iState_PackML := cPACKML_COMPLETING;
        END_IF;

    cPACKML_HOLDING:
        rOut_Emit1_BeamCurr_SP_mA := MAX(0.0, rOut_Emit1_BeamCurr_SP_mA - (15.0 * rDt_s));
        rOut_Emit2_BeamCurr_SP_mA := MAX(0.0, rOut_Emit2_BeamCurr_SP_mA - (15.0 * rDt_s));
        rOut_CarouselSpeed_SP_bph := MAX(0.0, rOut_CarouselSpeed_SP_bph - (24000.0 * rDt_s));
        rOut_RinseWaterValve_Pct := 0.0;
        IF (rOut_Emit1_BeamCurr_SP_mA <= 0.1) AND (rOut_Emit2_BeamCurr_SP_mA <= 0.1) AND (rIn_CarouselVelocity_bph <= 200.0) THEN
            bOut_Emit1_HV_Enable := FALSE;
            bOut_Emit2_HV_Enable := FALSE;
            iState_PackML := cPACKML_HELD;
        END_IF;

    cPACKML_HELD:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_HEPA_SupplyBlower_Pct := 65.0;
        rOut_FoilCoolingN2Valve_Pct := 40.0;
        IF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF bIn_Cmd_Unhold AND (NOT bIn_StarwheelJamSwitch) AND (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN
            iState_PackML := cPACKML_UNHOLDING;
        END_IF;

    cPACKML_UNHOLDING:
        rOut_CarouselSpeed_SP_bph := MIN(rIn_TargetThroughput_bph, rOut_CarouselSpeed_SP_bph + (15000.0 * rDt_s));
        bOut_Emit1_HV_Enable := TRUE;
        bOut_Emit2_HV_Enable := TRUE;
        rOut_Emit1_HV_SP_keV := 200.0;
        rOut_Emit2_HV_SP_keV := 200.0;
        rOut_Emit1_BeamCurr_SP_mA := MIN(arU_ref[1], rOut_Emit1_BeamCurr_SP_mA + (10.0 * rDt_s));
        rOut_Emit2_BeamCurr_SP_mA := MIN(arU_ref[2], rOut_Emit2_BeamCurr_SP_mA + (10.0 * rDt_s));
        IF (arTMR_Voted[1] >= 185.0) AND (arTMR_Voted[3] >= 185.0) AND (rIn_CarouselVelocity_bph >= 0.85 * rIn_TargetThroughput_bph) THEN
            iState_PackML := cPACKML_EXECUTE;
        END_IF;

    cPACKML_SUSPENDING:
        (* Downstream filler buffer full: step down beam current to standby idle & slow carousel *)
        rOut_Emit1_BeamCurr_SP_mA := MAX(2.0, rOut_Emit1_BeamCurr_SP_mA - (10.0 * rDt_s));
        rOut_Emit2_BeamCurr_SP_mA := MAX(2.0, rOut_Emit2_BeamCurr_SP_mA - (10.0 * rDt_s));
        rOut_CarouselSpeed_SP_bph := MAX(6000.0, rOut_CarouselSpeed_SP_bph - (18000.0 * rDt_s));
        rOut_RinseWaterValve_Pct := 15.0;
        IF rIn_CarouselVelocity_bph <= 6500.0 THEN
            iState_PackML := cPACKML_SUSPENDED;
        END_IF;

    cPACKML_SUSPENDED:
        rOut_Emit1_BeamCurr_SP_mA := 2.0;
        rOut_Emit2_BeamCurr_SP_mA := 2.0;
        rOut_CarouselSpeed_SP_bph := 6000.0;
        IF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF (bIn_Cmd_Unsuspend OR bIn_OutfeedBottleTransferOK) AND (rPackML_DwellTimer_s >= 1.5) THEN
            iState_PackML := cPACKML_UNSUSPENDING;
        END_IF;

    cPACKML_UNSUSPENDING:
        rOut_CarouselSpeed_SP_bph := MIN(rIn_TargetThroughput_bph, rOut_CarouselSpeed_SP_bph + (18000.0 * rDt_s));
        rOut_Emit1_BeamCurr_SP_mA := MIN(arU_ref[1], rOut_Emit1_BeamCurr_SP_mA + (12.0 * rDt_s));
        rOut_Emit2_BeamCurr_SP_mA := MIN(arU_ref[2], rOut_Emit2_BeamCurr_SP_mA + (12.0 * rDt_s));
        IF rIn_CarouselVelocity_bph >= 0.90 * rIn_TargetThroughput_bph THEN
            iState_PackML := cPACKML_EXECUTE;
        END_IF;

    cPACKML_COMPLETING:
        (* Tail-out purge: finish irradiating & rinsing remaining carousel pockets 1..60 *)
        rOut_RinseWaterValve_Pct := 25.0;
        rOut_SterileN2BlowValve_Pct := 60.0;
        IF rPackML_DwellTimer_s >= 4.5 THEN
            bOut_Emit1_HV_Enable := FALSE;
            bOut_Emit2_HV_Enable := FALSE;
            rOut_CarouselSpeed_SP_bph := 0.0;
            iState_PackML := cPACKML_COMPLETE;
        END_IF;

    cPACKML_COMPLETE:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_RinseWaterValve_Pct := 0.0;
        rOut_SterileN2BlowValve_Pct := 0.0;
        IF bIn_Cmd_Reset THEN
            iState_PackML := cPACKML_RESETTING;
        ELSIF bIn_Cmd_Stop THEN
            iState_PackML := cPACKML_STOPPING;
        END_IF;

    cPACKML_STOPPING:
        rOut_Emit1_BeamCurr_SP_mA := 0.0;
        rOut_Emit2_BeamCurr_SP_mA := 0.0;
        rOut_Emit1_HV_SP_keV := 0.0;
        rOut_Emit2_HV_SP_keV := 0.0;
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_CarouselSpeed_SP_bph := MAX(0.0, rOut_CarouselSpeed_SP_bph - (30000.0 * rDt_s));
        rOut_RinseWaterValve_Pct := 0.0;
        rOut_SterileN2BlowValve_Pct := 0.0;
        rOut_VHP_InjectionRate_gmin := 0.0;
        IF rIn_CarouselVelocity_bph <= 100.0 THEN
            iState_PackML := cPACKML_STOPPED;
        END_IF;

    cPACKML_ABORTING:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_Emit1_HV_SP_keV := 0.0;
        rOut_Emit2_HV_SP_keV := 0.0;
        rOut_Emit1_BeamCurr_SP_mA := 0.0;
        rOut_Emit2_BeamCurr_SP_mA := 0.0;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_RinseWaterValve_Pct := 0.0;
        rOut_SterileN2BlowValve_Pct := 0.0;
        rOut_VHP_InjectionRate_gmin := 0.0;
        rOut_FoilCoolingN2Valve_Pct := 80.0;
        IF (rIn_CarouselVelocity_bph <= 50.0) AND (arTMR_Voted[1] <= 5.0) AND (arTMR_Voted[3] <= 5.0) THEN
            iState_PackML := cPACKML_ABORTED;
        END_IF;

    cPACKML_ABORTED:
        bOut_Emit1_HV_Enable := FALSE;
        bOut_Emit2_HV_Enable := FALSE;
        rOut_CarouselSpeed_SP_bph := 0.0;
        rOut_VHP_InjectionRate_gmin := 0.0;
        IF bIn_Cmd_Clear AND NOT bSIF_SafeLatch THEN
            iState_PackML := cPACKML_CLEARING;
        END_IF;
ELSE
    iState_PackML := cPACKML_UNDEFINED;
END_CASE;
iOut_PackML_State := iState_PackML;
iOut_VHP_Phase := iVHP_Phase;

(* ============================================================================ *)
(* PHASE 4B: 60-STATION ROTARY CAROUSEL BOTTLE TRACKING & NOZZLE FIRING MATRIX  *)
(* ============================================================================ *)
iActiveIndexPocket := REAL_TO_INT(LIMIT(1.0, (rIn_CarouselAngle_deg / 6.0) + 1.0, 60.0));
IF iActiveIndexPocket <> iPrevIndexPocket THEN
    (* Advance bottle pocket evaluation upon 6-deg rotary pitch index *)
    iPrevIndexPocket := iActiveIndexPocket;
    abPocket_Present[iActiveIndexPocket] := bIn_InfeedBottlePresent;
    IF abPocket_Present[iActiveIndexPocket] THEN
        arPocket_Dose_kGy[iActiveIndexPocket] := 0.0;
        abPocket_RinseOK[iActiveIndexPocket] := FALSE;
        abPocket_SterilePass[iActiveIndexPocket] := FALSE;
    END_IF;
END_IF;

dwOut_NozzleSectorMask_Low := 0;
dwOut_NozzleSectorMask_High := 0;

(* Rotary Carousel Station 01 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[1] THEN
    abPocket_SterilePass[1] := FALSE;
END_IF;
(* Rotary Carousel Station 02 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[2] THEN
    abPocket_SterilePass[2] := FALSE;
END_IF;
(* Rotary Carousel Station 03 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[3] THEN
    abPocket_SterilePass[3] := FALSE;
END_IF;
(* Rotary Carousel Station 04 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[4] THEN
    abPocket_SterilePass[4] := FALSE;
END_IF;
(* Rotary Carousel Station 05 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[5] THEN
    abPocket_SterilePass[5] := FALSE;
END_IF;
(* Rotary Carousel Station 06 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[6] THEN
    abPocket_SterilePass[6] := FALSE;
END_IF;
(* Rotary Carousel Station 07 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[7] THEN
    abPocket_SterilePass[7] := FALSE;
END_IF;
(* Rotary Carousel Station 08 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[8] THEN
    abPocket_SterilePass[8] := FALSE;
END_IF;
(* Rotary Carousel Station 09 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[9] THEN
    abPocket_SterilePass[9] := FALSE;
END_IF;
(* Rotary Carousel Station 10 [INFEED_PRE_IONIZATION] *)
IF abPocket_Present[10] THEN
    abPocket_SterilePass[10] := FALSE;
END_IF;
(* Rotary Carousel Station 11 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[11] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[11] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00000400;
    ELSE
        abPocket_RinseOK[11] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 12 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[12] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[12] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00000800;
    ELSE
        abPocket_RinseOK[12] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 13 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[13] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[13] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00001000;
    ELSE
        abPocket_RinseOK[13] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 14 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[14] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[14] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00002000;
    ELSE
        abPocket_RinseOK[14] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 15 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[15] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[15] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00004000;
    ELSE
        abPocket_RinseOK[15] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 16 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[16] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[16] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00008000;
    ELSE
        abPocket_RinseOK[16] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 17 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[17] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[17] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00010000;
    ELSE
        abPocket_RinseOK[17] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 18 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[18] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[18] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00020000;
    ELSE
        abPocket_RinseOK[18] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 19 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[19] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[19] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00040000;
    ELSE
        abPocket_RinseOK[19] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 20 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[20] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[20] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00080000;
    ELSE
        abPocket_RinseOK[20] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 21 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[21] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[21] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00100000;
    ELSE
        abPocket_RinseOK[21] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 22 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[22] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[22] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00200000;
    ELSE
        abPocket_RinseOK[22] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 23 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[23] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[23] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00400000;
    ELSE
        abPocket_RinseOK[23] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 24 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[24] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[24] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#00800000;
    ELSE
        abPocket_RinseOK[24] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 25 [ASEPTIC_WATER_RINSING] *)
IF abPocket_Present[25] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_RinseWaterPress_bar >= 2.2) AND (rIn_RinseWaterCond_uScm <= 2.5) THEN
        abPocket_RinseOK[25] := TRUE;
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#01000000;
    ELSE
        abPocket_RinseOK[25] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 26 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[26] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#02000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 27 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[27] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#04000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 28 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[28] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#08000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 29 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[29] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#10000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 30 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[30] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#20000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 31 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[31] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#40000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 32 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[32] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_Low := dwOut_NozzleSectorMask_Low OR 16#80000000;
    END_IF;
END_IF;
(* Rotary Carousel Station 33 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[33] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_High := dwOut_NozzleSectorMask_High OR 16#00000001;
    END_IF;
END_IF;
(* Rotary Carousel Station 34 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[34] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_High := dwOut_NozzleSectorMask_High OR 16#00000002;
    END_IF;
END_IF;
(* Rotary Carousel Station 35 [STERILE_N2_BLOW_DRY] *)
IF abPocket_Present[35] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND (rIn_SterileN2BlowPress_bar >= 2.5) THEN
        dwOut_NozzleSectorMask_High := dwOut_NozzleSectorMask_High OR 16#00000004;
    END_IF;
END_IF;
(* Rotary Carousel Station 36 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[36] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[36] := arPocket_Dose_kGy[36] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 37 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[37] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[37] := arPocket_Dose_kGy[37] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 38 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[38] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[38] := arPocket_Dose_kGy[38] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 39 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[39] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[39] := arPocket_Dose_kGy[39] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 40 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[40] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[40] := arPocket_Dose_kGy[40] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 41 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[41] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[41] := arPocket_Dose_kGy[41] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 42 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[42] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[42] := arPocket_Dose_kGy[42] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 43 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[43] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[43] := arPocket_Dose_kGy[43] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 44 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[44] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[44] := arPocket_Dose_kGy[44] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 45 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[45] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[45] := arPocket_Dose_kGy[45] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 46 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[46] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[46] := arPocket_Dose_kGy[46] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 47 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[47] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[47] := arPocket_Dose_kGy[47] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 48 [DUAL_EBEAM_IRRADIATION] *)
IF abPocket_Present[48] THEN
    IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Emit1_HV_Enable AND bOut_Emit2_HV_Enable THEN
        arPocket_Dose_kGy[48] := arPocket_Dose_kGy[48] + (0.077 * (rOut_Est_SurfaceDose_kGy + rOut_Est_InnerWallDose_kGy) * 0.5);
    END_IF;
END_IF;
(* Rotary Carousel Station 49 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[49] THEN
    IF (arPocket_Dose_kGy[49] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[49] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[49] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[49] := TRUE;
    ELSE
        abPocket_SterilePass[49] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 50 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[50] THEN
    IF (arPocket_Dose_kGy[50] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[50] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[50] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[50] := TRUE;
    ELSE
        abPocket_SterilePass[50] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 51 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[51] THEN
    IF (arPocket_Dose_kGy[51] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[51] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[51] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[51] := TRUE;
    ELSE
        abPocket_SterilePass[51] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 52 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[52] THEN
    IF (arPocket_Dose_kGy[52] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[52] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[52] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[52] := TRUE;
    ELSE
        abPocket_SterilePass[52] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 53 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[53] THEN
    IF (arPocket_Dose_kGy[53] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[53] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[53] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[53] := TRUE;
    ELSE
        abPocket_SterilePass[53] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 54 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[54] THEN
    IF (arPocket_Dose_kGy[54] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[54] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[54] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[54] := TRUE;
    ELSE
        abPocket_SterilePass[54] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 55 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[55] THEN
    IF (arPocket_Dose_kGy[55] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[55] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[55] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[55] := TRUE;
    ELSE
        abPocket_SterilePass[55] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 56 [DOSIMETRY_VERIFICATION] *)
IF abPocket_Present[56] THEN
    IF (arPocket_Dose_kGy[56] >= rSPC_LSL_Dose_kGy) AND (arPocket_Dose_kGy[56] <= rSPC_USL_Dose_kGy) AND abPocket_RinseOK[56] AND (rOut_Est_LogReduction_SLR >= 6.0) THEN
        abPocket_SterilePass[56] := TRUE;
    ELSE
        abPocket_SterilePass[56] := FALSE;
    END_IF;
END_IF;
(* Rotary Carousel Station 57 [OUTFEED_FILLER_HANDOFF] *)
IF abPocket_Present[57] THEN
    IF abPocket_SterilePass[57] AND (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN
        rBottleAcceptCount := rBottleAcceptCount + 1;
    ELSE
        rBottleRejectCount := rBottleRejectCount + 1;
    END_IF;
END_IF;
(* Rotary Carousel Station 58 [OUTFEED_FILLER_HANDOFF] *)
IF abPocket_Present[58] THEN
    IF abPocket_SterilePass[58] AND (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN
        rBottleAcceptCount := rBottleAcceptCount + 1;
    ELSE
        rBottleRejectCount := rBottleRejectCount + 1;
    END_IF;
END_IF;
(* Rotary Carousel Station 59 [OUTFEED_FILLER_HANDOFF] *)
IF abPocket_Present[59] THEN
    IF abPocket_SterilePass[59] AND (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN
        rBottleAcceptCount := rBottleAcceptCount + 1;
    ELSE
        rBottleRejectCount := rBottleRejectCount + 1;
    END_IF;
END_IF;
(* Rotary Carousel Station 60 [OUTFEED_FILLER_HANDOFF] *)
IF abPocket_Present[60] THEN
    IF abPocket_SterilePass[60] AND (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN
        rBottleAcceptCount := rBottleAcceptCount + 1;
    ELSE
        rBottleRejectCount := rBottleRejectCount + 1;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH HYSTERESIS & DEBOUNCE  *)
(* ============================================================================ *)
(* --- 5.1 Map Live Process Variables to 24-Point ISA-18.2 Alarm Array --- *)
arAlm_PV[1] := arTMR_Voted[1]; (* Emitter 1 HV Potential [keV] *)
arAlm_PV[2] := arTMR_Voted[2]; (* Emitter 1 Beam Current [mA] *)
arAlm_PV[3] := arTMR_Voted[3]; (* Emitter 2 HV Potential [keV] *)
arAlm_PV[4] := arTMR_Voted[4]; (* Emitter 2 Beam Current [mA] *)
arAlm_PV[5] := rIn_Emit1_FoilTemp_degC; (* Emitter 1 Ti Window Temp [deg C] *)
arAlm_PV[6] := rIn_Emit2_FoilTemp_degC; (* Emitter 2 Ti Window Temp [deg C] *)
arAlm_PV[7] := rIn_Emit1_VacuumPress_Pa; (* Emitter 1 Vacuum Chamber [Pa] *)
arAlm_PV[8] := rIn_Emit2_VacuumPress_Pa; (* Emitter 2 Vacuum Chamber [Pa] *)
arAlm_PV[9] := rIn_Emit1_SF6_InsulPress_bar; (* Emitter 1 SF6 Dielectric [bar] *)
arAlm_PV[10] := rIn_Emit2_SF6_InsulPress_bar; (* Emitter 2 SF6 Dielectric [bar] *)
arAlm_PV[11] := arTMR_Voted[7]; (* Voted Faraday Surface Dose [kGy] *)
arAlm_PV[12] := rIn_PET_WallThickness_um; (* PET Bottle Wall Thickness [um] *)
arAlm_PV[13] := rIn_OzoneExhaust_ppm; (* Radiolytic Ozone Off-Gas [ppm] *)
arAlm_PV[14] := arTMR_Voted[5]; (* Isolator Zone 1 E-Beam dP [Pa] *)
arAlm_PV[15] := rIn_IsoZ2_RinseDP_Pa; (* Isolator Zone 2 Rinse dP [Pa] *)
arAlm_PV[16] := rIn_IsoZ3_TransferDP_Pa; (* Isolator Zone 3 Transfer dP [Pa] *)
arAlm_PV[17] := rIn_IsoZ4_FillerIntfDP_Pa; (* Isolator Zone 4 Filler Intf dP [Pa] *)
arAlm_PV[18] := rIn_HEPA_FilterDP_Pa; (* HEPA H14 Filter dP [Pa] *)
arAlm_PV[19] := rIn_IsolatorTemp_degC; (* Isolator Sterile Air Temp [deg C] *)
arAlm_PV[20] := rIn_RinseWaterPress_bar; (* Aseptic Rinse Water Pressure [bar] *)
arAlm_PV[21] := rIn_RinseWaterCond_uScm; (* Rinse Water Conductivity [uS/cm] *)
arAlm_PV[22] := arTMR_Voted[6]; (* VHP Isolator H2O2 Conc [ppm] *)
arAlm_PV[23] := rIn_VHP_ExhaustCatalyst_ppm; (* VHP Exhaust Post-Catalyst [ppm] *)
arAlm_PV[24] := MAX(rIn_SIF_AreaRad_ChA_uSvh, rIn_SIF_AreaRad_ChB_uSvh); (* Perimeter Area Radiation [uSv/h] *)

(* --- 5.2 Unrolled 24-Point Threshold, Hysteresis, Debounce & ISA-18.2 State Machine --- *)
iOut_ActiveAlarmCount := 0;
dwOut_AlarmWord_Crit_HH := 0;
dwOut_AlarmWord_Warn_HL := 0;

(* ISA-18.2 Point 01: Emitter 1 HV Potential [keV] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[1] >= arAlm_HH_SP[1] THEN
    arAlm_Timer_HH_s[1] := arAlm_Timer_HH_s[1] + rDt_s;
    IF arAlm_Timer_HH_s[1] >= arAlm_OnDelay_s[1] THEN
        IF NOT abAlm_Raw_HH[1] THEN
            aiAlm_ChatterCount[1] := aiAlm_ChatterCount[1] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 1;
            END_IF;
        END_IF;
        abAlm_Raw_HH[1] := TRUE;
    END_IF;
ELSIF arAlm_PV[1] <= (arAlm_HH_SP[1] - arAlm_Deadband[1]) THEN
    arAlm_Timer_HH_s[1] := 0.0;
    abAlm_Raw_HH[1] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[1] >= arAlm_H_SP[1] THEN
    arAlm_Timer_H_s[1] := arAlm_Timer_H_s[1] + rDt_s;
    IF arAlm_Timer_H_s[1] >= arAlm_OnDelay_s[1] THEN
        abAlm_Raw_H[1] := TRUE;
    END_IF;
ELSIF arAlm_PV[1] <= (arAlm_H_SP[1] - arAlm_Deadband[1]) THEN
    arAlm_Timer_H_s[1] := 0.0;
    abAlm_Raw_H[1] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[1] <= arAlm_L_SP[1] THEN
    arAlm_Timer_L_s[1] := arAlm_Timer_L_s[1] + rDt_s;
    IF arAlm_Timer_L_s[1] >= arAlm_OnDelay_s[1] THEN
        abAlm_Raw_L[1] := TRUE;
    END_IF;
ELSIF arAlm_PV[1] >= (arAlm_L_SP[1] + arAlm_Deadband[1]) THEN
    arAlm_Timer_L_s[1] := 0.0;
    abAlm_Raw_L[1] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[1] <= arAlm_LL_SP[1] THEN
    arAlm_Timer_LL_s[1] := arAlm_Timer_LL_s[1] + rDt_s;
    IF arAlm_Timer_LL_s[1] >= arAlm_OnDelay_s[1] THEN
        IF NOT abAlm_Raw_LL[1] THEN
            aiAlm_ChatterCount[1] := aiAlm_ChatterCount[1] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 1;
            END_IF;
        END_IF;
        abAlm_Raw_LL[1] := TRUE;
    END_IF;
ELSIF arAlm_PV[1] >= (arAlm_LL_SP[1] + arAlm_Deadband[1]) THEN
    arAlm_Timer_LL_s[1] := 0.0;
    abAlm_Raw_LL[1] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[1] >= 4 THEN
    abAlm_Escalated[1] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[1]) AND (NOT abAlm_Raw_LL[1]) THEN
    aiAlm_ISA_State[1] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (1 <= 4 OR 1 = 11) THEN
    aiAlm_ISA_State[1] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[1] OR abAlm_Raw_H[1] OR abAlm_Raw_L[1] OR abAlm_Raw_LL[1] THEN
        IF (aiAlm_ISA_State[1] = 0) OR (aiAlm_ISA_State[1] = 3) OR (aiAlm_ISA_State[1] = 5) THEN
            aiAlm_ISA_State[1] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[1] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[1] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[1] = 1 THEN
            aiAlm_ISA_State[1] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[1] = 2) OR (aiAlm_ISA_State[1] = 3) OR (aiAlm_ISA_State[1] = 4) OR (aiAlm_ISA_State[1] = 5)) THEN
            IF (aiAlm_ISA_State[1] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[1] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[1] OR abAlm_Raw_LL[1]) AND (aiAlm_ISA_State[1] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000001;
END_IF;
IF (abAlm_Raw_H[1] OR abAlm_Raw_L[1]) AND (aiAlm_ISA_State[1] <> 4) AND (aiAlm_ISA_State[1] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000001;
END_IF;

(* ISA-18.2 Point 02: Emitter 1 Beam Current [mA] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[2] >= arAlm_HH_SP[2] THEN
    arAlm_Timer_HH_s[2] := arAlm_Timer_HH_s[2] + rDt_s;
    IF arAlm_Timer_HH_s[2] >= arAlm_OnDelay_s[2] THEN
        IF NOT abAlm_Raw_HH[2] THEN
            aiAlm_ChatterCount[2] := aiAlm_ChatterCount[2] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 2;
            END_IF;
        END_IF;
        abAlm_Raw_HH[2] := TRUE;
    END_IF;
ELSIF arAlm_PV[2] <= (arAlm_HH_SP[2] - arAlm_Deadband[2]) THEN
    arAlm_Timer_HH_s[2] := 0.0;
    abAlm_Raw_HH[2] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[2] >= arAlm_H_SP[2] THEN
    arAlm_Timer_H_s[2] := arAlm_Timer_H_s[2] + rDt_s;
    IF arAlm_Timer_H_s[2] >= arAlm_OnDelay_s[2] THEN
        abAlm_Raw_H[2] := TRUE;
    END_IF;
ELSIF arAlm_PV[2] <= (arAlm_H_SP[2] - arAlm_Deadband[2]) THEN
    arAlm_Timer_H_s[2] := 0.0;
    abAlm_Raw_H[2] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[2] <= arAlm_L_SP[2] THEN
    arAlm_Timer_L_s[2] := arAlm_Timer_L_s[2] + rDt_s;
    IF arAlm_Timer_L_s[2] >= arAlm_OnDelay_s[2] THEN
        abAlm_Raw_L[2] := TRUE;
    END_IF;
ELSIF arAlm_PV[2] >= (arAlm_L_SP[2] + arAlm_Deadband[2]) THEN
    arAlm_Timer_L_s[2] := 0.0;
    abAlm_Raw_L[2] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[2] <= arAlm_LL_SP[2] THEN
    arAlm_Timer_LL_s[2] := arAlm_Timer_LL_s[2] + rDt_s;
    IF arAlm_Timer_LL_s[2] >= arAlm_OnDelay_s[2] THEN
        IF NOT abAlm_Raw_LL[2] THEN
            aiAlm_ChatterCount[2] := aiAlm_ChatterCount[2] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 2;
            END_IF;
        END_IF;
        abAlm_Raw_LL[2] := TRUE;
    END_IF;
ELSIF arAlm_PV[2] >= (arAlm_LL_SP[2] + arAlm_Deadband[2]) THEN
    arAlm_Timer_LL_s[2] := 0.0;
    abAlm_Raw_LL[2] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[2] >= 4 THEN
    abAlm_Escalated[2] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[2]) AND (NOT abAlm_Raw_LL[2]) THEN
    aiAlm_ISA_State[2] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (2 <= 4 OR 2 = 11) THEN
    aiAlm_ISA_State[2] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[2] OR abAlm_Raw_H[2] OR abAlm_Raw_L[2] OR abAlm_Raw_LL[2] THEN
        IF (aiAlm_ISA_State[2] = 0) OR (aiAlm_ISA_State[2] = 3) OR (aiAlm_ISA_State[2] = 5) THEN
            aiAlm_ISA_State[2] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[2] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[2] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[2] = 1 THEN
            aiAlm_ISA_State[2] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[2] = 2) OR (aiAlm_ISA_State[2] = 3) OR (aiAlm_ISA_State[2] = 4) OR (aiAlm_ISA_State[2] = 5)) THEN
            IF (aiAlm_ISA_State[2] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[2] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[2] OR abAlm_Raw_LL[2]) AND (aiAlm_ISA_State[2] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000002;
END_IF;
IF (abAlm_Raw_H[2] OR abAlm_Raw_L[2]) AND (aiAlm_ISA_State[2] <> 4) AND (aiAlm_ISA_State[2] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000002;
END_IF;

(* ISA-18.2 Point 03: Emitter 2 HV Potential [keV] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[3] >= arAlm_HH_SP[3] THEN
    arAlm_Timer_HH_s[3] := arAlm_Timer_HH_s[3] + rDt_s;
    IF arAlm_Timer_HH_s[3] >= arAlm_OnDelay_s[3] THEN
        IF NOT abAlm_Raw_HH[3] THEN
            aiAlm_ChatterCount[3] := aiAlm_ChatterCount[3] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 3;
            END_IF;
        END_IF;
        abAlm_Raw_HH[3] := TRUE;
    END_IF;
ELSIF arAlm_PV[3] <= (arAlm_HH_SP[3] - arAlm_Deadband[3]) THEN
    arAlm_Timer_HH_s[3] := 0.0;
    abAlm_Raw_HH[3] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[3] >= arAlm_H_SP[3] THEN
    arAlm_Timer_H_s[3] := arAlm_Timer_H_s[3] + rDt_s;
    IF arAlm_Timer_H_s[3] >= arAlm_OnDelay_s[3] THEN
        abAlm_Raw_H[3] := TRUE;
    END_IF;
ELSIF arAlm_PV[3] <= (arAlm_H_SP[3] - arAlm_Deadband[3]) THEN
    arAlm_Timer_H_s[3] := 0.0;
    abAlm_Raw_H[3] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[3] <= arAlm_L_SP[3] THEN
    arAlm_Timer_L_s[3] := arAlm_Timer_L_s[3] + rDt_s;
    IF arAlm_Timer_L_s[3] >= arAlm_OnDelay_s[3] THEN
        abAlm_Raw_L[3] := TRUE;
    END_IF;
ELSIF arAlm_PV[3] >= (arAlm_L_SP[3] + arAlm_Deadband[3]) THEN
    arAlm_Timer_L_s[3] := 0.0;
    abAlm_Raw_L[3] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[3] <= arAlm_LL_SP[3] THEN
    arAlm_Timer_LL_s[3] := arAlm_Timer_LL_s[3] + rDt_s;
    IF arAlm_Timer_LL_s[3] >= arAlm_OnDelay_s[3] THEN
        IF NOT abAlm_Raw_LL[3] THEN
            aiAlm_ChatterCount[3] := aiAlm_ChatterCount[3] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 3;
            END_IF;
        END_IF;
        abAlm_Raw_LL[3] := TRUE;
    END_IF;
ELSIF arAlm_PV[3] >= (arAlm_LL_SP[3] + arAlm_Deadband[3]) THEN
    arAlm_Timer_LL_s[3] := 0.0;
    abAlm_Raw_LL[3] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[3] >= 4 THEN
    abAlm_Escalated[3] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[3]) AND (NOT abAlm_Raw_LL[3]) THEN
    aiAlm_ISA_State[3] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (3 <= 4 OR 3 = 11) THEN
    aiAlm_ISA_State[3] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[3] OR abAlm_Raw_H[3] OR abAlm_Raw_L[3] OR abAlm_Raw_LL[3] THEN
        IF (aiAlm_ISA_State[3] = 0) OR (aiAlm_ISA_State[3] = 3) OR (aiAlm_ISA_State[3] = 5) THEN
            aiAlm_ISA_State[3] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[3] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[3] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[3] = 1 THEN
            aiAlm_ISA_State[3] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[3] = 2) OR (aiAlm_ISA_State[3] = 3) OR (aiAlm_ISA_State[3] = 4) OR (aiAlm_ISA_State[3] = 5)) THEN
            IF (aiAlm_ISA_State[3] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[3] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[3] OR abAlm_Raw_LL[3]) AND (aiAlm_ISA_State[3] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000004;
END_IF;
IF (abAlm_Raw_H[3] OR abAlm_Raw_L[3]) AND (aiAlm_ISA_State[3] <> 4) AND (aiAlm_ISA_State[3] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000004;
END_IF;

(* ISA-18.2 Point 04: Emitter 2 Beam Current [mA] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[4] >= arAlm_HH_SP[4] THEN
    arAlm_Timer_HH_s[4] := arAlm_Timer_HH_s[4] + rDt_s;
    IF arAlm_Timer_HH_s[4] >= arAlm_OnDelay_s[4] THEN
        IF NOT abAlm_Raw_HH[4] THEN
            aiAlm_ChatterCount[4] := aiAlm_ChatterCount[4] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 4;
            END_IF;
        END_IF;
        abAlm_Raw_HH[4] := TRUE;
    END_IF;
ELSIF arAlm_PV[4] <= (arAlm_HH_SP[4] - arAlm_Deadband[4]) THEN
    arAlm_Timer_HH_s[4] := 0.0;
    abAlm_Raw_HH[4] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[4] >= arAlm_H_SP[4] THEN
    arAlm_Timer_H_s[4] := arAlm_Timer_H_s[4] + rDt_s;
    IF arAlm_Timer_H_s[4] >= arAlm_OnDelay_s[4] THEN
        abAlm_Raw_H[4] := TRUE;
    END_IF;
ELSIF arAlm_PV[4] <= (arAlm_H_SP[4] - arAlm_Deadband[4]) THEN
    arAlm_Timer_H_s[4] := 0.0;
    abAlm_Raw_H[4] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[4] <= arAlm_L_SP[4] THEN
    arAlm_Timer_L_s[4] := arAlm_Timer_L_s[4] + rDt_s;
    IF arAlm_Timer_L_s[4] >= arAlm_OnDelay_s[4] THEN
        abAlm_Raw_L[4] := TRUE;
    END_IF;
ELSIF arAlm_PV[4] >= (arAlm_L_SP[4] + arAlm_Deadband[4]) THEN
    arAlm_Timer_L_s[4] := 0.0;
    abAlm_Raw_L[4] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[4] <= arAlm_LL_SP[4] THEN
    arAlm_Timer_LL_s[4] := arAlm_Timer_LL_s[4] + rDt_s;
    IF arAlm_Timer_LL_s[4] >= arAlm_OnDelay_s[4] THEN
        IF NOT abAlm_Raw_LL[4] THEN
            aiAlm_ChatterCount[4] := aiAlm_ChatterCount[4] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 4;
            END_IF;
        END_IF;
        abAlm_Raw_LL[4] := TRUE;
    END_IF;
ELSIF arAlm_PV[4] >= (arAlm_LL_SP[4] + arAlm_Deadband[4]) THEN
    arAlm_Timer_LL_s[4] := 0.0;
    abAlm_Raw_LL[4] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[4] >= 4 THEN
    abAlm_Escalated[4] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[4]) AND (NOT abAlm_Raw_LL[4]) THEN
    aiAlm_ISA_State[4] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (4 <= 4 OR 4 = 11) THEN
    aiAlm_ISA_State[4] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[4] OR abAlm_Raw_H[4] OR abAlm_Raw_L[4] OR abAlm_Raw_LL[4] THEN
        IF (aiAlm_ISA_State[4] = 0) OR (aiAlm_ISA_State[4] = 3) OR (aiAlm_ISA_State[4] = 5) THEN
            aiAlm_ISA_State[4] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[4] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[4] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[4] = 1 THEN
            aiAlm_ISA_State[4] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[4] = 2) OR (aiAlm_ISA_State[4] = 3) OR (aiAlm_ISA_State[4] = 4) OR (aiAlm_ISA_State[4] = 5)) THEN
            IF (aiAlm_ISA_State[4] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[4] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[4] OR abAlm_Raw_LL[4]) AND (aiAlm_ISA_State[4] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000008;
END_IF;
IF (abAlm_Raw_H[4] OR abAlm_Raw_L[4]) AND (aiAlm_ISA_State[4] <> 4) AND (aiAlm_ISA_State[4] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000008;
END_IF;

(* ISA-18.2 Point 05: Emitter 1 Ti Window Temp [deg C] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[5] >= arAlm_HH_SP[5] THEN
    arAlm_Timer_HH_s[5] := arAlm_Timer_HH_s[5] + rDt_s;
    IF arAlm_Timer_HH_s[5] >= arAlm_OnDelay_s[5] THEN
        IF NOT abAlm_Raw_HH[5] THEN
            aiAlm_ChatterCount[5] := aiAlm_ChatterCount[5] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 5;
            END_IF;
        END_IF;
        abAlm_Raw_HH[5] := TRUE;
    END_IF;
ELSIF arAlm_PV[5] <= (arAlm_HH_SP[5] - arAlm_Deadband[5]) THEN
    arAlm_Timer_HH_s[5] := 0.0;
    abAlm_Raw_HH[5] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[5] >= arAlm_H_SP[5] THEN
    arAlm_Timer_H_s[5] := arAlm_Timer_H_s[5] + rDt_s;
    IF arAlm_Timer_H_s[5] >= arAlm_OnDelay_s[5] THEN
        abAlm_Raw_H[5] := TRUE;
    END_IF;
ELSIF arAlm_PV[5] <= (arAlm_H_SP[5] - arAlm_Deadband[5]) THEN
    arAlm_Timer_H_s[5] := 0.0;
    abAlm_Raw_H[5] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[5] <= arAlm_L_SP[5] THEN
    arAlm_Timer_L_s[5] := arAlm_Timer_L_s[5] + rDt_s;
    IF arAlm_Timer_L_s[5] >= arAlm_OnDelay_s[5] THEN
        abAlm_Raw_L[5] := TRUE;
    END_IF;
ELSIF arAlm_PV[5] >= (arAlm_L_SP[5] + arAlm_Deadband[5]) THEN
    arAlm_Timer_L_s[5] := 0.0;
    abAlm_Raw_L[5] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[5] <= arAlm_LL_SP[5] THEN
    arAlm_Timer_LL_s[5] := arAlm_Timer_LL_s[5] + rDt_s;
    IF arAlm_Timer_LL_s[5] >= arAlm_OnDelay_s[5] THEN
        IF NOT abAlm_Raw_LL[5] THEN
            aiAlm_ChatterCount[5] := aiAlm_ChatterCount[5] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 5;
            END_IF;
        END_IF;
        abAlm_Raw_LL[5] := TRUE;
    END_IF;
ELSIF arAlm_PV[5] >= (arAlm_LL_SP[5] + arAlm_Deadband[5]) THEN
    arAlm_Timer_LL_s[5] := 0.0;
    abAlm_Raw_LL[5] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[5] >= 4 THEN
    abAlm_Escalated[5] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[5]) AND (NOT abAlm_Raw_LL[5]) THEN
    aiAlm_ISA_State[5] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (5 <= 4 OR 5 = 11) THEN
    aiAlm_ISA_State[5] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[5] OR abAlm_Raw_H[5] OR abAlm_Raw_L[5] OR abAlm_Raw_LL[5] THEN
        IF (aiAlm_ISA_State[5] = 0) OR (aiAlm_ISA_State[5] = 3) OR (aiAlm_ISA_State[5] = 5) THEN
            aiAlm_ISA_State[5] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[5] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[5] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[5] = 1 THEN
            aiAlm_ISA_State[5] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[5] = 2) OR (aiAlm_ISA_State[5] = 3) OR (aiAlm_ISA_State[5] = 4) OR (aiAlm_ISA_State[5] = 5)) THEN
            IF (aiAlm_ISA_State[5] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[5] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[5] OR abAlm_Raw_LL[5]) AND (aiAlm_ISA_State[5] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000010;
END_IF;
IF (abAlm_Raw_H[5] OR abAlm_Raw_L[5]) AND (aiAlm_ISA_State[5] <> 4) AND (aiAlm_ISA_State[5] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000010;
END_IF;

(* ISA-18.2 Point 06: Emitter 2 Ti Window Temp [deg C] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[6] >= arAlm_HH_SP[6] THEN
    arAlm_Timer_HH_s[6] := arAlm_Timer_HH_s[6] + rDt_s;
    IF arAlm_Timer_HH_s[6] >= arAlm_OnDelay_s[6] THEN
        IF NOT abAlm_Raw_HH[6] THEN
            aiAlm_ChatterCount[6] := aiAlm_ChatterCount[6] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 6;
            END_IF;
        END_IF;
        abAlm_Raw_HH[6] := TRUE;
    END_IF;
ELSIF arAlm_PV[6] <= (arAlm_HH_SP[6] - arAlm_Deadband[6]) THEN
    arAlm_Timer_HH_s[6] := 0.0;
    abAlm_Raw_HH[6] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[6] >= arAlm_H_SP[6] THEN
    arAlm_Timer_H_s[6] := arAlm_Timer_H_s[6] + rDt_s;
    IF arAlm_Timer_H_s[6] >= arAlm_OnDelay_s[6] THEN
        abAlm_Raw_H[6] := TRUE;
    END_IF;
ELSIF arAlm_PV[6] <= (arAlm_H_SP[6] - arAlm_Deadband[6]) THEN
    arAlm_Timer_H_s[6] := 0.0;
    abAlm_Raw_H[6] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[6] <= arAlm_L_SP[6] THEN
    arAlm_Timer_L_s[6] := arAlm_Timer_L_s[6] + rDt_s;
    IF arAlm_Timer_L_s[6] >= arAlm_OnDelay_s[6] THEN
        abAlm_Raw_L[6] := TRUE;
    END_IF;
ELSIF arAlm_PV[6] >= (arAlm_L_SP[6] + arAlm_Deadband[6]) THEN
    arAlm_Timer_L_s[6] := 0.0;
    abAlm_Raw_L[6] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[6] <= arAlm_LL_SP[6] THEN
    arAlm_Timer_LL_s[6] := arAlm_Timer_LL_s[6] + rDt_s;
    IF arAlm_Timer_LL_s[6] >= arAlm_OnDelay_s[6] THEN
        IF NOT abAlm_Raw_LL[6] THEN
            aiAlm_ChatterCount[6] := aiAlm_ChatterCount[6] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 6;
            END_IF;
        END_IF;
        abAlm_Raw_LL[6] := TRUE;
    END_IF;
ELSIF arAlm_PV[6] >= (arAlm_LL_SP[6] + arAlm_Deadband[6]) THEN
    arAlm_Timer_LL_s[6] := 0.0;
    abAlm_Raw_LL[6] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[6] >= 4 THEN
    abAlm_Escalated[6] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[6]) AND (NOT abAlm_Raw_LL[6]) THEN
    aiAlm_ISA_State[6] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (6 <= 4 OR 6 = 11) THEN
    aiAlm_ISA_State[6] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[6] OR abAlm_Raw_H[6] OR abAlm_Raw_L[6] OR abAlm_Raw_LL[6] THEN
        IF (aiAlm_ISA_State[6] = 0) OR (aiAlm_ISA_State[6] = 3) OR (aiAlm_ISA_State[6] = 5) THEN
            aiAlm_ISA_State[6] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[6] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[6] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[6] = 1 THEN
            aiAlm_ISA_State[6] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[6] = 2) OR (aiAlm_ISA_State[6] = 3) OR (aiAlm_ISA_State[6] = 4) OR (aiAlm_ISA_State[6] = 5)) THEN
            IF (aiAlm_ISA_State[6] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[6] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[6] OR abAlm_Raw_LL[6]) AND (aiAlm_ISA_State[6] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000020;
END_IF;
IF (abAlm_Raw_H[6] OR abAlm_Raw_L[6]) AND (aiAlm_ISA_State[6] <> 4) AND (aiAlm_ISA_State[6] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000020;
END_IF;

(* ISA-18.2 Point 07: Emitter 1 Vacuum Chamber [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[7] >= arAlm_HH_SP[7] THEN
    arAlm_Timer_HH_s[7] := arAlm_Timer_HH_s[7] + rDt_s;
    IF arAlm_Timer_HH_s[7] >= arAlm_OnDelay_s[7] THEN
        IF NOT abAlm_Raw_HH[7] THEN
            aiAlm_ChatterCount[7] := aiAlm_ChatterCount[7] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 7;
            END_IF;
        END_IF;
        abAlm_Raw_HH[7] := TRUE;
    END_IF;
ELSIF arAlm_PV[7] <= (arAlm_HH_SP[7] - arAlm_Deadband[7]) THEN
    arAlm_Timer_HH_s[7] := 0.0;
    abAlm_Raw_HH[7] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[7] >= arAlm_H_SP[7] THEN
    arAlm_Timer_H_s[7] := arAlm_Timer_H_s[7] + rDt_s;
    IF arAlm_Timer_H_s[7] >= arAlm_OnDelay_s[7] THEN
        abAlm_Raw_H[7] := TRUE;
    END_IF;
ELSIF arAlm_PV[7] <= (arAlm_H_SP[7] - arAlm_Deadband[7]) THEN
    arAlm_Timer_H_s[7] := 0.0;
    abAlm_Raw_H[7] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[7] <= arAlm_L_SP[7] THEN
    arAlm_Timer_L_s[7] := arAlm_Timer_L_s[7] + rDt_s;
    IF arAlm_Timer_L_s[7] >= arAlm_OnDelay_s[7] THEN
        abAlm_Raw_L[7] := TRUE;
    END_IF;
ELSIF arAlm_PV[7] >= (arAlm_L_SP[7] + arAlm_Deadband[7]) THEN
    arAlm_Timer_L_s[7] := 0.0;
    abAlm_Raw_L[7] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[7] <= arAlm_LL_SP[7] THEN
    arAlm_Timer_LL_s[7] := arAlm_Timer_LL_s[7] + rDt_s;
    IF arAlm_Timer_LL_s[7] >= arAlm_OnDelay_s[7] THEN
        IF NOT abAlm_Raw_LL[7] THEN
            aiAlm_ChatterCount[7] := aiAlm_ChatterCount[7] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 7;
            END_IF;
        END_IF;
        abAlm_Raw_LL[7] := TRUE;
    END_IF;
ELSIF arAlm_PV[7] >= (arAlm_LL_SP[7] + arAlm_Deadband[7]) THEN
    arAlm_Timer_LL_s[7] := 0.0;
    abAlm_Raw_LL[7] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[7] >= 4 THEN
    abAlm_Escalated[7] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[7]) AND (NOT abAlm_Raw_LL[7]) THEN
    aiAlm_ISA_State[7] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (7 <= 4 OR 7 = 11) THEN
    aiAlm_ISA_State[7] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[7] OR abAlm_Raw_H[7] OR abAlm_Raw_L[7] OR abAlm_Raw_LL[7] THEN
        IF (aiAlm_ISA_State[7] = 0) OR (aiAlm_ISA_State[7] = 3) OR (aiAlm_ISA_State[7] = 5) THEN
            aiAlm_ISA_State[7] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[7] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[7] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[7] = 1 THEN
            aiAlm_ISA_State[7] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[7] = 2) OR (aiAlm_ISA_State[7] = 3) OR (aiAlm_ISA_State[7] = 4) OR (aiAlm_ISA_State[7] = 5)) THEN
            IF (aiAlm_ISA_State[7] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[7] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[7] OR abAlm_Raw_LL[7]) AND (aiAlm_ISA_State[7] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000040;
END_IF;
IF (abAlm_Raw_H[7] OR abAlm_Raw_L[7]) AND (aiAlm_ISA_State[7] <> 4) AND (aiAlm_ISA_State[7] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000040;
END_IF;

(* ISA-18.2 Point 08: Emitter 2 Vacuum Chamber [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[8] >= arAlm_HH_SP[8] THEN
    arAlm_Timer_HH_s[8] := arAlm_Timer_HH_s[8] + rDt_s;
    IF arAlm_Timer_HH_s[8] >= arAlm_OnDelay_s[8] THEN
        IF NOT abAlm_Raw_HH[8] THEN
            aiAlm_ChatterCount[8] := aiAlm_ChatterCount[8] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 8;
            END_IF;
        END_IF;
        abAlm_Raw_HH[8] := TRUE;
    END_IF;
ELSIF arAlm_PV[8] <= (arAlm_HH_SP[8] - arAlm_Deadband[8]) THEN
    arAlm_Timer_HH_s[8] := 0.0;
    abAlm_Raw_HH[8] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[8] >= arAlm_H_SP[8] THEN
    arAlm_Timer_H_s[8] := arAlm_Timer_H_s[8] + rDt_s;
    IF arAlm_Timer_H_s[8] >= arAlm_OnDelay_s[8] THEN
        abAlm_Raw_H[8] := TRUE;
    END_IF;
ELSIF arAlm_PV[8] <= (arAlm_H_SP[8] - arAlm_Deadband[8]) THEN
    arAlm_Timer_H_s[8] := 0.0;
    abAlm_Raw_H[8] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[8] <= arAlm_L_SP[8] THEN
    arAlm_Timer_L_s[8] := arAlm_Timer_L_s[8] + rDt_s;
    IF arAlm_Timer_L_s[8] >= arAlm_OnDelay_s[8] THEN
        abAlm_Raw_L[8] := TRUE;
    END_IF;
ELSIF arAlm_PV[8] >= (arAlm_L_SP[8] + arAlm_Deadband[8]) THEN
    arAlm_Timer_L_s[8] := 0.0;
    abAlm_Raw_L[8] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[8] <= arAlm_LL_SP[8] THEN
    arAlm_Timer_LL_s[8] := arAlm_Timer_LL_s[8] + rDt_s;
    IF arAlm_Timer_LL_s[8] >= arAlm_OnDelay_s[8] THEN
        IF NOT abAlm_Raw_LL[8] THEN
            aiAlm_ChatterCount[8] := aiAlm_ChatterCount[8] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 8;
            END_IF;
        END_IF;
        abAlm_Raw_LL[8] := TRUE;
    END_IF;
ELSIF arAlm_PV[8] >= (arAlm_LL_SP[8] + arAlm_Deadband[8]) THEN
    arAlm_Timer_LL_s[8] := 0.0;
    abAlm_Raw_LL[8] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[8] >= 4 THEN
    abAlm_Escalated[8] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[8]) AND (NOT abAlm_Raw_LL[8]) THEN
    aiAlm_ISA_State[8] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (8 <= 4 OR 8 = 11) THEN
    aiAlm_ISA_State[8] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[8] OR abAlm_Raw_H[8] OR abAlm_Raw_L[8] OR abAlm_Raw_LL[8] THEN
        IF (aiAlm_ISA_State[8] = 0) OR (aiAlm_ISA_State[8] = 3) OR (aiAlm_ISA_State[8] = 5) THEN
            aiAlm_ISA_State[8] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[8] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[8] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[8] = 1 THEN
            aiAlm_ISA_State[8] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[8] = 2) OR (aiAlm_ISA_State[8] = 3) OR (aiAlm_ISA_State[8] = 4) OR (aiAlm_ISA_State[8] = 5)) THEN
            IF (aiAlm_ISA_State[8] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[8] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[8] OR abAlm_Raw_LL[8]) AND (aiAlm_ISA_State[8] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000080;
END_IF;
IF (abAlm_Raw_H[8] OR abAlm_Raw_L[8]) AND (aiAlm_ISA_State[8] <> 4) AND (aiAlm_ISA_State[8] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000080;
END_IF;

(* ISA-18.2 Point 09: Emitter 1 SF6 Dielectric [bar] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[9] >= arAlm_HH_SP[9] THEN
    arAlm_Timer_HH_s[9] := arAlm_Timer_HH_s[9] + rDt_s;
    IF arAlm_Timer_HH_s[9] >= arAlm_OnDelay_s[9] THEN
        IF NOT abAlm_Raw_HH[9] THEN
            aiAlm_ChatterCount[9] := aiAlm_ChatterCount[9] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 9;
            END_IF;
        END_IF;
        abAlm_Raw_HH[9] := TRUE;
    END_IF;
ELSIF arAlm_PV[9] <= (arAlm_HH_SP[9] - arAlm_Deadband[9]) THEN
    arAlm_Timer_HH_s[9] := 0.0;
    abAlm_Raw_HH[9] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[9] >= arAlm_H_SP[9] THEN
    arAlm_Timer_H_s[9] := arAlm_Timer_H_s[9] + rDt_s;
    IF arAlm_Timer_H_s[9] >= arAlm_OnDelay_s[9] THEN
        abAlm_Raw_H[9] := TRUE;
    END_IF;
ELSIF arAlm_PV[9] <= (arAlm_H_SP[9] - arAlm_Deadband[9]) THEN
    arAlm_Timer_H_s[9] := 0.0;
    abAlm_Raw_H[9] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[9] <= arAlm_L_SP[9] THEN
    arAlm_Timer_L_s[9] := arAlm_Timer_L_s[9] + rDt_s;
    IF arAlm_Timer_L_s[9] >= arAlm_OnDelay_s[9] THEN
        abAlm_Raw_L[9] := TRUE;
    END_IF;
ELSIF arAlm_PV[9] >= (arAlm_L_SP[9] + arAlm_Deadband[9]) THEN
    arAlm_Timer_L_s[9] := 0.0;
    abAlm_Raw_L[9] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[9] <= arAlm_LL_SP[9] THEN
    arAlm_Timer_LL_s[9] := arAlm_Timer_LL_s[9] + rDt_s;
    IF arAlm_Timer_LL_s[9] >= arAlm_OnDelay_s[9] THEN
        IF NOT abAlm_Raw_LL[9] THEN
            aiAlm_ChatterCount[9] := aiAlm_ChatterCount[9] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 9;
            END_IF;
        END_IF;
        abAlm_Raw_LL[9] := TRUE;
    END_IF;
ELSIF arAlm_PV[9] >= (arAlm_LL_SP[9] + arAlm_Deadband[9]) THEN
    arAlm_Timer_LL_s[9] := 0.0;
    abAlm_Raw_LL[9] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[9] >= 4 THEN
    abAlm_Escalated[9] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[9]) AND (NOT abAlm_Raw_LL[9]) THEN
    aiAlm_ISA_State[9] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (9 <= 4 OR 9 = 11) THEN
    aiAlm_ISA_State[9] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[9] OR abAlm_Raw_H[9] OR abAlm_Raw_L[9] OR abAlm_Raw_LL[9] THEN
        IF (aiAlm_ISA_State[9] = 0) OR (aiAlm_ISA_State[9] = 3) OR (aiAlm_ISA_State[9] = 5) THEN
            aiAlm_ISA_State[9] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[9] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[9] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[9] = 1 THEN
            aiAlm_ISA_State[9] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[9] = 2) OR (aiAlm_ISA_State[9] = 3) OR (aiAlm_ISA_State[9] = 4) OR (aiAlm_ISA_State[9] = 5)) THEN
            IF (aiAlm_ISA_State[9] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[9] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[9] OR abAlm_Raw_LL[9]) AND (aiAlm_ISA_State[9] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000100;
END_IF;
IF (abAlm_Raw_H[9] OR abAlm_Raw_L[9]) AND (aiAlm_ISA_State[9] <> 4) AND (aiAlm_ISA_State[9] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000100;
END_IF;

(* ISA-18.2 Point 10: Emitter 2 SF6 Dielectric [bar] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[10] >= arAlm_HH_SP[10] THEN
    arAlm_Timer_HH_s[10] := arAlm_Timer_HH_s[10] + rDt_s;
    IF arAlm_Timer_HH_s[10] >= arAlm_OnDelay_s[10] THEN
        IF NOT abAlm_Raw_HH[10] THEN
            aiAlm_ChatterCount[10] := aiAlm_ChatterCount[10] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 10;
            END_IF;
        END_IF;
        abAlm_Raw_HH[10] := TRUE;
    END_IF;
ELSIF arAlm_PV[10] <= (arAlm_HH_SP[10] - arAlm_Deadband[10]) THEN
    arAlm_Timer_HH_s[10] := 0.0;
    abAlm_Raw_HH[10] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[10] >= arAlm_H_SP[10] THEN
    arAlm_Timer_H_s[10] := arAlm_Timer_H_s[10] + rDt_s;
    IF arAlm_Timer_H_s[10] >= arAlm_OnDelay_s[10] THEN
        abAlm_Raw_H[10] := TRUE;
    END_IF;
ELSIF arAlm_PV[10] <= (arAlm_H_SP[10] - arAlm_Deadband[10]) THEN
    arAlm_Timer_H_s[10] := 0.0;
    abAlm_Raw_H[10] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[10] <= arAlm_L_SP[10] THEN
    arAlm_Timer_L_s[10] := arAlm_Timer_L_s[10] + rDt_s;
    IF arAlm_Timer_L_s[10] >= arAlm_OnDelay_s[10] THEN
        abAlm_Raw_L[10] := TRUE;
    END_IF;
ELSIF arAlm_PV[10] >= (arAlm_L_SP[10] + arAlm_Deadband[10]) THEN
    arAlm_Timer_L_s[10] := 0.0;
    abAlm_Raw_L[10] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[10] <= arAlm_LL_SP[10] THEN
    arAlm_Timer_LL_s[10] := arAlm_Timer_LL_s[10] + rDt_s;
    IF arAlm_Timer_LL_s[10] >= arAlm_OnDelay_s[10] THEN
        IF NOT abAlm_Raw_LL[10] THEN
            aiAlm_ChatterCount[10] := aiAlm_ChatterCount[10] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 10;
            END_IF;
        END_IF;
        abAlm_Raw_LL[10] := TRUE;
    END_IF;
ELSIF arAlm_PV[10] >= (arAlm_LL_SP[10] + arAlm_Deadband[10]) THEN
    arAlm_Timer_LL_s[10] := 0.0;
    abAlm_Raw_LL[10] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[10] >= 4 THEN
    abAlm_Escalated[10] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[10]) AND (NOT abAlm_Raw_LL[10]) THEN
    aiAlm_ISA_State[10] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (10 <= 4 OR 10 = 11) THEN
    aiAlm_ISA_State[10] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[10] OR abAlm_Raw_H[10] OR abAlm_Raw_L[10] OR abAlm_Raw_LL[10] THEN
        IF (aiAlm_ISA_State[10] = 0) OR (aiAlm_ISA_State[10] = 3) OR (aiAlm_ISA_State[10] = 5) THEN
            aiAlm_ISA_State[10] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[10] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[10] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[10] = 1 THEN
            aiAlm_ISA_State[10] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[10] = 2) OR (aiAlm_ISA_State[10] = 3) OR (aiAlm_ISA_State[10] = 4) OR (aiAlm_ISA_State[10] = 5)) THEN
            IF (aiAlm_ISA_State[10] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[10] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[10] OR abAlm_Raw_LL[10]) AND (aiAlm_ISA_State[10] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000200;
END_IF;
IF (abAlm_Raw_H[10] OR abAlm_Raw_L[10]) AND (aiAlm_ISA_State[10] <> 4) AND (aiAlm_ISA_State[10] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000200;
END_IF;

(* ISA-18.2 Point 11: Voted Faraday Surface Dose [kGy] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[11] >= arAlm_HH_SP[11] THEN
    arAlm_Timer_HH_s[11] := arAlm_Timer_HH_s[11] + rDt_s;
    IF arAlm_Timer_HH_s[11] >= arAlm_OnDelay_s[11] THEN
        IF NOT abAlm_Raw_HH[11] THEN
            aiAlm_ChatterCount[11] := aiAlm_ChatterCount[11] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 11;
            END_IF;
        END_IF;
        abAlm_Raw_HH[11] := TRUE;
    END_IF;
ELSIF arAlm_PV[11] <= (arAlm_HH_SP[11] - arAlm_Deadband[11]) THEN
    arAlm_Timer_HH_s[11] := 0.0;
    abAlm_Raw_HH[11] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[11] >= arAlm_H_SP[11] THEN
    arAlm_Timer_H_s[11] := arAlm_Timer_H_s[11] + rDt_s;
    IF arAlm_Timer_H_s[11] >= arAlm_OnDelay_s[11] THEN
        abAlm_Raw_H[11] := TRUE;
    END_IF;
ELSIF arAlm_PV[11] <= (arAlm_H_SP[11] - arAlm_Deadband[11]) THEN
    arAlm_Timer_H_s[11] := 0.0;
    abAlm_Raw_H[11] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[11] <= arAlm_L_SP[11] THEN
    arAlm_Timer_L_s[11] := arAlm_Timer_L_s[11] + rDt_s;
    IF arAlm_Timer_L_s[11] >= arAlm_OnDelay_s[11] THEN
        abAlm_Raw_L[11] := TRUE;
    END_IF;
ELSIF arAlm_PV[11] >= (arAlm_L_SP[11] + arAlm_Deadband[11]) THEN
    arAlm_Timer_L_s[11] := 0.0;
    abAlm_Raw_L[11] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[11] <= arAlm_LL_SP[11] THEN
    arAlm_Timer_LL_s[11] := arAlm_Timer_LL_s[11] + rDt_s;
    IF arAlm_Timer_LL_s[11] >= arAlm_OnDelay_s[11] THEN
        IF NOT abAlm_Raw_LL[11] THEN
            aiAlm_ChatterCount[11] := aiAlm_ChatterCount[11] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 11;
            END_IF;
        END_IF;
        abAlm_Raw_LL[11] := TRUE;
    END_IF;
ELSIF arAlm_PV[11] >= (arAlm_LL_SP[11] + arAlm_Deadband[11]) THEN
    arAlm_Timer_LL_s[11] := 0.0;
    abAlm_Raw_LL[11] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[11] >= 4 THEN
    abAlm_Escalated[11] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[11]) AND (NOT abAlm_Raw_LL[11]) THEN
    aiAlm_ISA_State[11] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (11 <= 4 OR 11 = 11) THEN
    aiAlm_ISA_State[11] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[11] OR abAlm_Raw_H[11] OR abAlm_Raw_L[11] OR abAlm_Raw_LL[11] THEN
        IF (aiAlm_ISA_State[11] = 0) OR (aiAlm_ISA_State[11] = 3) OR (aiAlm_ISA_State[11] = 5) THEN
            aiAlm_ISA_State[11] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[11] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[11] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[11] = 1 THEN
            aiAlm_ISA_State[11] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[11] = 2) OR (aiAlm_ISA_State[11] = 3) OR (aiAlm_ISA_State[11] = 4) OR (aiAlm_ISA_State[11] = 5)) THEN
            IF (aiAlm_ISA_State[11] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[11] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[11] OR abAlm_Raw_LL[11]) AND (aiAlm_ISA_State[11] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000400;
END_IF;
IF (abAlm_Raw_H[11] OR abAlm_Raw_L[11]) AND (aiAlm_ISA_State[11] <> 4) AND (aiAlm_ISA_State[11] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000400;
END_IF;

(* ISA-18.2 Point 12: PET Bottle Wall Thickness [um] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[12] >= arAlm_HH_SP[12] THEN
    arAlm_Timer_HH_s[12] := arAlm_Timer_HH_s[12] + rDt_s;
    IF arAlm_Timer_HH_s[12] >= arAlm_OnDelay_s[12] THEN
        IF NOT abAlm_Raw_HH[12] THEN
            aiAlm_ChatterCount[12] := aiAlm_ChatterCount[12] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 12;
            END_IF;
        END_IF;
        abAlm_Raw_HH[12] := TRUE;
    END_IF;
ELSIF arAlm_PV[12] <= (arAlm_HH_SP[12] - arAlm_Deadband[12]) THEN
    arAlm_Timer_HH_s[12] := 0.0;
    abAlm_Raw_HH[12] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[12] >= arAlm_H_SP[12] THEN
    arAlm_Timer_H_s[12] := arAlm_Timer_H_s[12] + rDt_s;
    IF arAlm_Timer_H_s[12] >= arAlm_OnDelay_s[12] THEN
        abAlm_Raw_H[12] := TRUE;
    END_IF;
ELSIF arAlm_PV[12] <= (arAlm_H_SP[12] - arAlm_Deadband[12]) THEN
    arAlm_Timer_H_s[12] := 0.0;
    abAlm_Raw_H[12] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[12] <= arAlm_L_SP[12] THEN
    arAlm_Timer_L_s[12] := arAlm_Timer_L_s[12] + rDt_s;
    IF arAlm_Timer_L_s[12] >= arAlm_OnDelay_s[12] THEN
        abAlm_Raw_L[12] := TRUE;
    END_IF;
ELSIF arAlm_PV[12] >= (arAlm_L_SP[12] + arAlm_Deadband[12]) THEN
    arAlm_Timer_L_s[12] := 0.0;
    abAlm_Raw_L[12] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[12] <= arAlm_LL_SP[12] THEN
    arAlm_Timer_LL_s[12] := arAlm_Timer_LL_s[12] + rDt_s;
    IF arAlm_Timer_LL_s[12] >= arAlm_OnDelay_s[12] THEN
        IF NOT abAlm_Raw_LL[12] THEN
            aiAlm_ChatterCount[12] := aiAlm_ChatterCount[12] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 12;
            END_IF;
        END_IF;
        abAlm_Raw_LL[12] := TRUE;
    END_IF;
ELSIF arAlm_PV[12] >= (arAlm_LL_SP[12] + arAlm_Deadband[12]) THEN
    arAlm_Timer_LL_s[12] := 0.0;
    abAlm_Raw_LL[12] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[12] >= 4 THEN
    abAlm_Escalated[12] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[12]) AND (NOT abAlm_Raw_LL[12]) THEN
    aiAlm_ISA_State[12] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (12 <= 4 OR 12 = 11) THEN
    aiAlm_ISA_State[12] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[12] OR abAlm_Raw_H[12] OR abAlm_Raw_L[12] OR abAlm_Raw_LL[12] THEN
        IF (aiAlm_ISA_State[12] = 0) OR (aiAlm_ISA_State[12] = 3) OR (aiAlm_ISA_State[12] = 5) THEN
            aiAlm_ISA_State[12] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[12] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[12] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[12] = 1 THEN
            aiAlm_ISA_State[12] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[12] = 2) OR (aiAlm_ISA_State[12] = 3) OR (aiAlm_ISA_State[12] = 4) OR (aiAlm_ISA_State[12] = 5)) THEN
            IF (aiAlm_ISA_State[12] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[12] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[12] OR abAlm_Raw_LL[12]) AND (aiAlm_ISA_State[12] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00000800;
END_IF;
IF (abAlm_Raw_H[12] OR abAlm_Raw_L[12]) AND (aiAlm_ISA_State[12] <> 4) AND (aiAlm_ISA_State[12] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00000800;
END_IF;

(* ISA-18.2 Point 13: Radiolytic Ozone Off-Gas [ppm] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[13] >= arAlm_HH_SP[13] THEN
    arAlm_Timer_HH_s[13] := arAlm_Timer_HH_s[13] + rDt_s;
    IF arAlm_Timer_HH_s[13] >= arAlm_OnDelay_s[13] THEN
        IF NOT abAlm_Raw_HH[13] THEN
            aiAlm_ChatterCount[13] := aiAlm_ChatterCount[13] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 13;
            END_IF;
        END_IF;
        abAlm_Raw_HH[13] := TRUE;
    END_IF;
ELSIF arAlm_PV[13] <= (arAlm_HH_SP[13] - arAlm_Deadband[13]) THEN
    arAlm_Timer_HH_s[13] := 0.0;
    abAlm_Raw_HH[13] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[13] >= arAlm_H_SP[13] THEN
    arAlm_Timer_H_s[13] := arAlm_Timer_H_s[13] + rDt_s;
    IF arAlm_Timer_H_s[13] >= arAlm_OnDelay_s[13] THEN
        abAlm_Raw_H[13] := TRUE;
    END_IF;
ELSIF arAlm_PV[13] <= (arAlm_H_SP[13] - arAlm_Deadband[13]) THEN
    arAlm_Timer_H_s[13] := 0.0;
    abAlm_Raw_H[13] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[13] <= arAlm_L_SP[13] THEN
    arAlm_Timer_L_s[13] := arAlm_Timer_L_s[13] + rDt_s;
    IF arAlm_Timer_L_s[13] >= arAlm_OnDelay_s[13] THEN
        abAlm_Raw_L[13] := TRUE;
    END_IF;
ELSIF arAlm_PV[13] >= (arAlm_L_SP[13] + arAlm_Deadband[13]) THEN
    arAlm_Timer_L_s[13] := 0.0;
    abAlm_Raw_L[13] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[13] <= arAlm_LL_SP[13] THEN
    arAlm_Timer_LL_s[13] := arAlm_Timer_LL_s[13] + rDt_s;
    IF arAlm_Timer_LL_s[13] >= arAlm_OnDelay_s[13] THEN
        IF NOT abAlm_Raw_LL[13] THEN
            aiAlm_ChatterCount[13] := aiAlm_ChatterCount[13] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 13;
            END_IF;
        END_IF;
        abAlm_Raw_LL[13] := TRUE;
    END_IF;
ELSIF arAlm_PV[13] >= (arAlm_LL_SP[13] + arAlm_Deadband[13]) THEN
    arAlm_Timer_LL_s[13] := 0.0;
    abAlm_Raw_LL[13] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[13] >= 4 THEN
    abAlm_Escalated[13] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[13]) AND (NOT abAlm_Raw_LL[13]) THEN
    aiAlm_ISA_State[13] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (13 <= 4 OR 13 = 11) THEN
    aiAlm_ISA_State[13] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[13] OR abAlm_Raw_H[13] OR abAlm_Raw_L[13] OR abAlm_Raw_LL[13] THEN
        IF (aiAlm_ISA_State[13] = 0) OR (aiAlm_ISA_State[13] = 3) OR (aiAlm_ISA_State[13] = 5) THEN
            aiAlm_ISA_State[13] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[13] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[13] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[13] = 1 THEN
            aiAlm_ISA_State[13] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[13] = 2) OR (aiAlm_ISA_State[13] = 3) OR (aiAlm_ISA_State[13] = 4) OR (aiAlm_ISA_State[13] = 5)) THEN
            IF (aiAlm_ISA_State[13] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[13] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[13] OR abAlm_Raw_LL[13]) AND (aiAlm_ISA_State[13] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00001000;
END_IF;
IF (abAlm_Raw_H[13] OR abAlm_Raw_L[13]) AND (aiAlm_ISA_State[13] <> 4) AND (aiAlm_ISA_State[13] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00001000;
END_IF;

(* ISA-18.2 Point 14: Isolator Zone 1 E-Beam dP [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[14] >= arAlm_HH_SP[14] THEN
    arAlm_Timer_HH_s[14] := arAlm_Timer_HH_s[14] + rDt_s;
    IF arAlm_Timer_HH_s[14] >= arAlm_OnDelay_s[14] THEN
        IF NOT abAlm_Raw_HH[14] THEN
            aiAlm_ChatterCount[14] := aiAlm_ChatterCount[14] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 14;
            END_IF;
        END_IF;
        abAlm_Raw_HH[14] := TRUE;
    END_IF;
ELSIF arAlm_PV[14] <= (arAlm_HH_SP[14] - arAlm_Deadband[14]) THEN
    arAlm_Timer_HH_s[14] := 0.0;
    abAlm_Raw_HH[14] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[14] >= arAlm_H_SP[14] THEN
    arAlm_Timer_H_s[14] := arAlm_Timer_H_s[14] + rDt_s;
    IF arAlm_Timer_H_s[14] >= arAlm_OnDelay_s[14] THEN
        abAlm_Raw_H[14] := TRUE;
    END_IF;
ELSIF arAlm_PV[14] <= (arAlm_H_SP[14] - arAlm_Deadband[14]) THEN
    arAlm_Timer_H_s[14] := 0.0;
    abAlm_Raw_H[14] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[14] <= arAlm_L_SP[14] THEN
    arAlm_Timer_L_s[14] := arAlm_Timer_L_s[14] + rDt_s;
    IF arAlm_Timer_L_s[14] >= arAlm_OnDelay_s[14] THEN
        abAlm_Raw_L[14] := TRUE;
    END_IF;
ELSIF arAlm_PV[14] >= (arAlm_L_SP[14] + arAlm_Deadband[14]) THEN
    arAlm_Timer_L_s[14] := 0.0;
    abAlm_Raw_L[14] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[14] <= arAlm_LL_SP[14] THEN
    arAlm_Timer_LL_s[14] := arAlm_Timer_LL_s[14] + rDt_s;
    IF arAlm_Timer_LL_s[14] >= arAlm_OnDelay_s[14] THEN
        IF NOT abAlm_Raw_LL[14] THEN
            aiAlm_ChatterCount[14] := aiAlm_ChatterCount[14] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 14;
            END_IF;
        END_IF;
        abAlm_Raw_LL[14] := TRUE;
    END_IF;
ELSIF arAlm_PV[14] >= (arAlm_LL_SP[14] + arAlm_Deadband[14]) THEN
    arAlm_Timer_LL_s[14] := 0.0;
    abAlm_Raw_LL[14] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[14] >= 4 THEN
    abAlm_Escalated[14] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[14]) AND (NOT abAlm_Raw_LL[14]) THEN
    aiAlm_ISA_State[14] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (14 <= 4 OR 14 = 11) THEN
    aiAlm_ISA_State[14] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[14] OR abAlm_Raw_H[14] OR abAlm_Raw_L[14] OR abAlm_Raw_LL[14] THEN
        IF (aiAlm_ISA_State[14] = 0) OR (aiAlm_ISA_State[14] = 3) OR (aiAlm_ISA_State[14] = 5) THEN
            aiAlm_ISA_State[14] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[14] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[14] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[14] = 1 THEN
            aiAlm_ISA_State[14] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[14] = 2) OR (aiAlm_ISA_State[14] = 3) OR (aiAlm_ISA_State[14] = 4) OR (aiAlm_ISA_State[14] = 5)) THEN
            IF (aiAlm_ISA_State[14] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[14] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[14] OR abAlm_Raw_LL[14]) AND (aiAlm_ISA_State[14] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00002000;
END_IF;
IF (abAlm_Raw_H[14] OR abAlm_Raw_L[14]) AND (aiAlm_ISA_State[14] <> 4) AND (aiAlm_ISA_State[14] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00002000;
END_IF;

(* ISA-18.2 Point 15: Isolator Zone 2 Rinse dP [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[15] >= arAlm_HH_SP[15] THEN
    arAlm_Timer_HH_s[15] := arAlm_Timer_HH_s[15] + rDt_s;
    IF arAlm_Timer_HH_s[15] >= arAlm_OnDelay_s[15] THEN
        IF NOT abAlm_Raw_HH[15] THEN
            aiAlm_ChatterCount[15] := aiAlm_ChatterCount[15] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 15;
            END_IF;
        END_IF;
        abAlm_Raw_HH[15] := TRUE;
    END_IF;
ELSIF arAlm_PV[15] <= (arAlm_HH_SP[15] - arAlm_Deadband[15]) THEN
    arAlm_Timer_HH_s[15] := 0.0;
    abAlm_Raw_HH[15] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[15] >= arAlm_H_SP[15] THEN
    arAlm_Timer_H_s[15] := arAlm_Timer_H_s[15] + rDt_s;
    IF arAlm_Timer_H_s[15] >= arAlm_OnDelay_s[15] THEN
        abAlm_Raw_H[15] := TRUE;
    END_IF;
ELSIF arAlm_PV[15] <= (arAlm_H_SP[15] - arAlm_Deadband[15]) THEN
    arAlm_Timer_H_s[15] := 0.0;
    abAlm_Raw_H[15] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[15] <= arAlm_L_SP[15] THEN
    arAlm_Timer_L_s[15] := arAlm_Timer_L_s[15] + rDt_s;
    IF arAlm_Timer_L_s[15] >= arAlm_OnDelay_s[15] THEN
        abAlm_Raw_L[15] := TRUE;
    END_IF;
ELSIF arAlm_PV[15] >= (arAlm_L_SP[15] + arAlm_Deadband[15]) THEN
    arAlm_Timer_L_s[15] := 0.0;
    abAlm_Raw_L[15] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[15] <= arAlm_LL_SP[15] THEN
    arAlm_Timer_LL_s[15] := arAlm_Timer_LL_s[15] + rDt_s;
    IF arAlm_Timer_LL_s[15] >= arAlm_OnDelay_s[15] THEN
        IF NOT abAlm_Raw_LL[15] THEN
            aiAlm_ChatterCount[15] := aiAlm_ChatterCount[15] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 15;
            END_IF;
        END_IF;
        abAlm_Raw_LL[15] := TRUE;
    END_IF;
ELSIF arAlm_PV[15] >= (arAlm_LL_SP[15] + arAlm_Deadband[15]) THEN
    arAlm_Timer_LL_s[15] := 0.0;
    abAlm_Raw_LL[15] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[15] >= 4 THEN
    abAlm_Escalated[15] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[15]) AND (NOT abAlm_Raw_LL[15]) THEN
    aiAlm_ISA_State[15] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (15 <= 4 OR 15 = 11) THEN
    aiAlm_ISA_State[15] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[15] OR abAlm_Raw_H[15] OR abAlm_Raw_L[15] OR abAlm_Raw_LL[15] THEN
        IF (aiAlm_ISA_State[15] = 0) OR (aiAlm_ISA_State[15] = 3) OR (aiAlm_ISA_State[15] = 5) THEN
            aiAlm_ISA_State[15] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[15] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[15] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[15] = 1 THEN
            aiAlm_ISA_State[15] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[15] = 2) OR (aiAlm_ISA_State[15] = 3) OR (aiAlm_ISA_State[15] = 4) OR (aiAlm_ISA_State[15] = 5)) THEN
            IF (aiAlm_ISA_State[15] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[15] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[15] OR abAlm_Raw_LL[15]) AND (aiAlm_ISA_State[15] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00004000;
END_IF;
IF (abAlm_Raw_H[15] OR abAlm_Raw_L[15]) AND (aiAlm_ISA_State[15] <> 4) AND (aiAlm_ISA_State[15] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00004000;
END_IF;

(* ISA-18.2 Point 16: Isolator Zone 3 Transfer dP [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[16] >= arAlm_HH_SP[16] THEN
    arAlm_Timer_HH_s[16] := arAlm_Timer_HH_s[16] + rDt_s;
    IF arAlm_Timer_HH_s[16] >= arAlm_OnDelay_s[16] THEN
        IF NOT abAlm_Raw_HH[16] THEN
            aiAlm_ChatterCount[16] := aiAlm_ChatterCount[16] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 16;
            END_IF;
        END_IF;
        abAlm_Raw_HH[16] := TRUE;
    END_IF;
ELSIF arAlm_PV[16] <= (arAlm_HH_SP[16] - arAlm_Deadband[16]) THEN
    arAlm_Timer_HH_s[16] := 0.0;
    abAlm_Raw_HH[16] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[16] >= arAlm_H_SP[16] THEN
    arAlm_Timer_H_s[16] := arAlm_Timer_H_s[16] + rDt_s;
    IF arAlm_Timer_H_s[16] >= arAlm_OnDelay_s[16] THEN
        abAlm_Raw_H[16] := TRUE;
    END_IF;
ELSIF arAlm_PV[16] <= (arAlm_H_SP[16] - arAlm_Deadband[16]) THEN
    arAlm_Timer_H_s[16] := 0.0;
    abAlm_Raw_H[16] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[16] <= arAlm_L_SP[16] THEN
    arAlm_Timer_L_s[16] := arAlm_Timer_L_s[16] + rDt_s;
    IF arAlm_Timer_L_s[16] >= arAlm_OnDelay_s[16] THEN
        abAlm_Raw_L[16] := TRUE;
    END_IF;
ELSIF arAlm_PV[16] >= (arAlm_L_SP[16] + arAlm_Deadband[16]) THEN
    arAlm_Timer_L_s[16] := 0.0;
    abAlm_Raw_L[16] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[16] <= arAlm_LL_SP[16] THEN
    arAlm_Timer_LL_s[16] := arAlm_Timer_LL_s[16] + rDt_s;
    IF arAlm_Timer_LL_s[16] >= arAlm_OnDelay_s[16] THEN
        IF NOT abAlm_Raw_LL[16] THEN
            aiAlm_ChatterCount[16] := aiAlm_ChatterCount[16] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 16;
            END_IF;
        END_IF;
        abAlm_Raw_LL[16] := TRUE;
    END_IF;
ELSIF arAlm_PV[16] >= (arAlm_LL_SP[16] + arAlm_Deadband[16]) THEN
    arAlm_Timer_LL_s[16] := 0.0;
    abAlm_Raw_LL[16] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[16] >= 4 THEN
    abAlm_Escalated[16] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[16]) AND (NOT abAlm_Raw_LL[16]) THEN
    aiAlm_ISA_State[16] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (16 <= 4 OR 16 = 11) THEN
    aiAlm_ISA_State[16] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[16] OR abAlm_Raw_H[16] OR abAlm_Raw_L[16] OR abAlm_Raw_LL[16] THEN
        IF (aiAlm_ISA_State[16] = 0) OR (aiAlm_ISA_State[16] = 3) OR (aiAlm_ISA_State[16] = 5) THEN
            aiAlm_ISA_State[16] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[16] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[16] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[16] = 1 THEN
            aiAlm_ISA_State[16] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[16] = 2) OR (aiAlm_ISA_State[16] = 3) OR (aiAlm_ISA_State[16] = 4) OR (aiAlm_ISA_State[16] = 5)) THEN
            IF (aiAlm_ISA_State[16] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[16] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[16] OR abAlm_Raw_LL[16]) AND (aiAlm_ISA_State[16] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00008000;
END_IF;
IF (abAlm_Raw_H[16] OR abAlm_Raw_L[16]) AND (aiAlm_ISA_State[16] <> 4) AND (aiAlm_ISA_State[16] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00008000;
END_IF;

(* ISA-18.2 Point 17: Isolator Zone 4 Filler Intf dP [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[17] >= arAlm_HH_SP[17] THEN
    arAlm_Timer_HH_s[17] := arAlm_Timer_HH_s[17] + rDt_s;
    IF arAlm_Timer_HH_s[17] >= arAlm_OnDelay_s[17] THEN
        IF NOT abAlm_Raw_HH[17] THEN
            aiAlm_ChatterCount[17] := aiAlm_ChatterCount[17] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 17;
            END_IF;
        END_IF;
        abAlm_Raw_HH[17] := TRUE;
    END_IF;
ELSIF arAlm_PV[17] <= (arAlm_HH_SP[17] - arAlm_Deadband[17]) THEN
    arAlm_Timer_HH_s[17] := 0.0;
    abAlm_Raw_HH[17] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[17] >= arAlm_H_SP[17] THEN
    arAlm_Timer_H_s[17] := arAlm_Timer_H_s[17] + rDt_s;
    IF arAlm_Timer_H_s[17] >= arAlm_OnDelay_s[17] THEN
        abAlm_Raw_H[17] := TRUE;
    END_IF;
ELSIF arAlm_PV[17] <= (arAlm_H_SP[17] - arAlm_Deadband[17]) THEN
    arAlm_Timer_H_s[17] := 0.0;
    abAlm_Raw_H[17] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[17] <= arAlm_L_SP[17] THEN
    arAlm_Timer_L_s[17] := arAlm_Timer_L_s[17] + rDt_s;
    IF arAlm_Timer_L_s[17] >= arAlm_OnDelay_s[17] THEN
        abAlm_Raw_L[17] := TRUE;
    END_IF;
ELSIF arAlm_PV[17] >= (arAlm_L_SP[17] + arAlm_Deadband[17]) THEN
    arAlm_Timer_L_s[17] := 0.0;
    abAlm_Raw_L[17] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[17] <= arAlm_LL_SP[17] THEN
    arAlm_Timer_LL_s[17] := arAlm_Timer_LL_s[17] + rDt_s;
    IF arAlm_Timer_LL_s[17] >= arAlm_OnDelay_s[17] THEN
        IF NOT abAlm_Raw_LL[17] THEN
            aiAlm_ChatterCount[17] := aiAlm_ChatterCount[17] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 17;
            END_IF;
        END_IF;
        abAlm_Raw_LL[17] := TRUE;
    END_IF;
ELSIF arAlm_PV[17] >= (arAlm_LL_SP[17] + arAlm_Deadband[17]) THEN
    arAlm_Timer_LL_s[17] := 0.0;
    abAlm_Raw_LL[17] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[17] >= 4 THEN
    abAlm_Escalated[17] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[17]) AND (NOT abAlm_Raw_LL[17]) THEN
    aiAlm_ISA_State[17] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (17 <= 4 OR 17 = 11) THEN
    aiAlm_ISA_State[17] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[17] OR abAlm_Raw_H[17] OR abAlm_Raw_L[17] OR abAlm_Raw_LL[17] THEN
        IF (aiAlm_ISA_State[17] = 0) OR (aiAlm_ISA_State[17] = 3) OR (aiAlm_ISA_State[17] = 5) THEN
            aiAlm_ISA_State[17] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[17] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[17] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[17] = 1 THEN
            aiAlm_ISA_State[17] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[17] = 2) OR (aiAlm_ISA_State[17] = 3) OR (aiAlm_ISA_State[17] = 4) OR (aiAlm_ISA_State[17] = 5)) THEN
            IF (aiAlm_ISA_State[17] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[17] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[17] OR abAlm_Raw_LL[17]) AND (aiAlm_ISA_State[17] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00010000;
END_IF;
IF (abAlm_Raw_H[17] OR abAlm_Raw_L[17]) AND (aiAlm_ISA_State[17] <> 4) AND (aiAlm_ISA_State[17] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00010000;
END_IF;

(* ISA-18.2 Point 18: HEPA H14 Filter dP [Pa] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[18] >= arAlm_HH_SP[18] THEN
    arAlm_Timer_HH_s[18] := arAlm_Timer_HH_s[18] + rDt_s;
    IF arAlm_Timer_HH_s[18] >= arAlm_OnDelay_s[18] THEN
        IF NOT abAlm_Raw_HH[18] THEN
            aiAlm_ChatterCount[18] := aiAlm_ChatterCount[18] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 18;
            END_IF;
        END_IF;
        abAlm_Raw_HH[18] := TRUE;
    END_IF;
ELSIF arAlm_PV[18] <= (arAlm_HH_SP[18] - arAlm_Deadband[18]) THEN
    arAlm_Timer_HH_s[18] := 0.0;
    abAlm_Raw_HH[18] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[18] >= arAlm_H_SP[18] THEN
    arAlm_Timer_H_s[18] := arAlm_Timer_H_s[18] + rDt_s;
    IF arAlm_Timer_H_s[18] >= arAlm_OnDelay_s[18] THEN
        abAlm_Raw_H[18] := TRUE;
    END_IF;
ELSIF arAlm_PV[18] <= (arAlm_H_SP[18] - arAlm_Deadband[18]) THEN
    arAlm_Timer_H_s[18] := 0.0;
    abAlm_Raw_H[18] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[18] <= arAlm_L_SP[18] THEN
    arAlm_Timer_L_s[18] := arAlm_Timer_L_s[18] + rDt_s;
    IF arAlm_Timer_L_s[18] >= arAlm_OnDelay_s[18] THEN
        abAlm_Raw_L[18] := TRUE;
    END_IF;
ELSIF arAlm_PV[18] >= (arAlm_L_SP[18] + arAlm_Deadband[18]) THEN
    arAlm_Timer_L_s[18] := 0.0;
    abAlm_Raw_L[18] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[18] <= arAlm_LL_SP[18] THEN
    arAlm_Timer_LL_s[18] := arAlm_Timer_LL_s[18] + rDt_s;
    IF arAlm_Timer_LL_s[18] >= arAlm_OnDelay_s[18] THEN
        IF NOT abAlm_Raw_LL[18] THEN
            aiAlm_ChatterCount[18] := aiAlm_ChatterCount[18] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 18;
            END_IF;
        END_IF;
        abAlm_Raw_LL[18] := TRUE;
    END_IF;
ELSIF arAlm_PV[18] >= (arAlm_LL_SP[18] + arAlm_Deadband[18]) THEN
    arAlm_Timer_LL_s[18] := 0.0;
    abAlm_Raw_LL[18] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[18] >= 4 THEN
    abAlm_Escalated[18] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[18]) AND (NOT abAlm_Raw_LL[18]) THEN
    aiAlm_ISA_State[18] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (18 <= 4 OR 18 = 11) THEN
    aiAlm_ISA_State[18] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[18] OR abAlm_Raw_H[18] OR abAlm_Raw_L[18] OR abAlm_Raw_LL[18] THEN
        IF (aiAlm_ISA_State[18] = 0) OR (aiAlm_ISA_State[18] = 3) OR (aiAlm_ISA_State[18] = 5) THEN
            aiAlm_ISA_State[18] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[18] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[18] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[18] = 1 THEN
            aiAlm_ISA_State[18] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[18] = 2) OR (aiAlm_ISA_State[18] = 3) OR (aiAlm_ISA_State[18] = 4) OR (aiAlm_ISA_State[18] = 5)) THEN
            IF (aiAlm_ISA_State[18] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[18] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[18] OR abAlm_Raw_LL[18]) AND (aiAlm_ISA_State[18] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00020000;
END_IF;
IF (abAlm_Raw_H[18] OR abAlm_Raw_L[18]) AND (aiAlm_ISA_State[18] <> 4) AND (aiAlm_ISA_State[18] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00020000;
END_IF;

(* ISA-18.2 Point 19: Isolator Sterile Air Temp [deg C] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[19] >= arAlm_HH_SP[19] THEN
    arAlm_Timer_HH_s[19] := arAlm_Timer_HH_s[19] + rDt_s;
    IF arAlm_Timer_HH_s[19] >= arAlm_OnDelay_s[19] THEN
        IF NOT abAlm_Raw_HH[19] THEN
            aiAlm_ChatterCount[19] := aiAlm_ChatterCount[19] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 19;
            END_IF;
        END_IF;
        abAlm_Raw_HH[19] := TRUE;
    END_IF;
ELSIF arAlm_PV[19] <= (arAlm_HH_SP[19] - arAlm_Deadband[19]) THEN
    arAlm_Timer_HH_s[19] := 0.0;
    abAlm_Raw_HH[19] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[19] >= arAlm_H_SP[19] THEN
    arAlm_Timer_H_s[19] := arAlm_Timer_H_s[19] + rDt_s;
    IF arAlm_Timer_H_s[19] >= arAlm_OnDelay_s[19] THEN
        abAlm_Raw_H[19] := TRUE;
    END_IF;
ELSIF arAlm_PV[19] <= (arAlm_H_SP[19] - arAlm_Deadband[19]) THEN
    arAlm_Timer_H_s[19] := 0.0;
    abAlm_Raw_H[19] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[19] <= arAlm_L_SP[19] THEN
    arAlm_Timer_L_s[19] := arAlm_Timer_L_s[19] + rDt_s;
    IF arAlm_Timer_L_s[19] >= arAlm_OnDelay_s[19] THEN
        abAlm_Raw_L[19] := TRUE;
    END_IF;
ELSIF arAlm_PV[19] >= (arAlm_L_SP[19] + arAlm_Deadband[19]) THEN
    arAlm_Timer_L_s[19] := 0.0;
    abAlm_Raw_L[19] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[19] <= arAlm_LL_SP[19] THEN
    arAlm_Timer_LL_s[19] := arAlm_Timer_LL_s[19] + rDt_s;
    IF arAlm_Timer_LL_s[19] >= arAlm_OnDelay_s[19] THEN
        IF NOT abAlm_Raw_LL[19] THEN
            aiAlm_ChatterCount[19] := aiAlm_ChatterCount[19] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 19;
            END_IF;
        END_IF;
        abAlm_Raw_LL[19] := TRUE;
    END_IF;
ELSIF arAlm_PV[19] >= (arAlm_LL_SP[19] + arAlm_Deadband[19]) THEN
    arAlm_Timer_LL_s[19] := 0.0;
    abAlm_Raw_LL[19] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[19] >= 4 THEN
    abAlm_Escalated[19] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[19]) AND (NOT abAlm_Raw_LL[19]) THEN
    aiAlm_ISA_State[19] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (19 <= 4 OR 19 = 11) THEN
    aiAlm_ISA_State[19] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[19] OR abAlm_Raw_H[19] OR abAlm_Raw_L[19] OR abAlm_Raw_LL[19] THEN
        IF (aiAlm_ISA_State[19] = 0) OR (aiAlm_ISA_State[19] = 3) OR (aiAlm_ISA_State[19] = 5) THEN
            aiAlm_ISA_State[19] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[19] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[19] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[19] = 1 THEN
            aiAlm_ISA_State[19] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[19] = 2) OR (aiAlm_ISA_State[19] = 3) OR (aiAlm_ISA_State[19] = 4) OR (aiAlm_ISA_State[19] = 5)) THEN
            IF (aiAlm_ISA_State[19] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[19] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[19] OR abAlm_Raw_LL[19]) AND (aiAlm_ISA_State[19] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00040000;
END_IF;
IF (abAlm_Raw_H[19] OR abAlm_Raw_L[19]) AND (aiAlm_ISA_State[19] <> 4) AND (aiAlm_ISA_State[19] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00040000;
END_IF;

(* ISA-18.2 Point 20: Aseptic Rinse Water Pressure [bar] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[20] >= arAlm_HH_SP[20] THEN
    arAlm_Timer_HH_s[20] := arAlm_Timer_HH_s[20] + rDt_s;
    IF arAlm_Timer_HH_s[20] >= arAlm_OnDelay_s[20] THEN
        IF NOT abAlm_Raw_HH[20] THEN
            aiAlm_ChatterCount[20] := aiAlm_ChatterCount[20] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 20;
            END_IF;
        END_IF;
        abAlm_Raw_HH[20] := TRUE;
    END_IF;
ELSIF arAlm_PV[20] <= (arAlm_HH_SP[20] - arAlm_Deadband[20]) THEN
    arAlm_Timer_HH_s[20] := 0.0;
    abAlm_Raw_HH[20] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[20] >= arAlm_H_SP[20] THEN
    arAlm_Timer_H_s[20] := arAlm_Timer_H_s[20] + rDt_s;
    IF arAlm_Timer_H_s[20] >= arAlm_OnDelay_s[20] THEN
        abAlm_Raw_H[20] := TRUE;
    END_IF;
ELSIF arAlm_PV[20] <= (arAlm_H_SP[20] - arAlm_Deadband[20]) THEN
    arAlm_Timer_H_s[20] := 0.0;
    abAlm_Raw_H[20] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[20] <= arAlm_L_SP[20] THEN
    arAlm_Timer_L_s[20] := arAlm_Timer_L_s[20] + rDt_s;
    IF arAlm_Timer_L_s[20] >= arAlm_OnDelay_s[20] THEN
        abAlm_Raw_L[20] := TRUE;
    END_IF;
ELSIF arAlm_PV[20] >= (arAlm_L_SP[20] + arAlm_Deadband[20]) THEN
    arAlm_Timer_L_s[20] := 0.0;
    abAlm_Raw_L[20] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[20] <= arAlm_LL_SP[20] THEN
    arAlm_Timer_LL_s[20] := arAlm_Timer_LL_s[20] + rDt_s;
    IF arAlm_Timer_LL_s[20] >= arAlm_OnDelay_s[20] THEN
        IF NOT abAlm_Raw_LL[20] THEN
            aiAlm_ChatterCount[20] := aiAlm_ChatterCount[20] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 20;
            END_IF;
        END_IF;
        abAlm_Raw_LL[20] := TRUE;
    END_IF;
ELSIF arAlm_PV[20] >= (arAlm_LL_SP[20] + arAlm_Deadband[20]) THEN
    arAlm_Timer_LL_s[20] := 0.0;
    abAlm_Raw_LL[20] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[20] >= 4 THEN
    abAlm_Escalated[20] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[20]) AND (NOT abAlm_Raw_LL[20]) THEN
    aiAlm_ISA_State[20] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (20 <= 4 OR 20 = 11) THEN
    aiAlm_ISA_State[20] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[20] OR abAlm_Raw_H[20] OR abAlm_Raw_L[20] OR abAlm_Raw_LL[20] THEN
        IF (aiAlm_ISA_State[20] = 0) OR (aiAlm_ISA_State[20] = 3) OR (aiAlm_ISA_State[20] = 5) THEN
            aiAlm_ISA_State[20] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[20] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[20] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[20] = 1 THEN
            aiAlm_ISA_State[20] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[20] = 2) OR (aiAlm_ISA_State[20] = 3) OR (aiAlm_ISA_State[20] = 4) OR (aiAlm_ISA_State[20] = 5)) THEN
            IF (aiAlm_ISA_State[20] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[20] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[20] OR abAlm_Raw_LL[20]) AND (aiAlm_ISA_State[20] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00080000;
END_IF;
IF (abAlm_Raw_H[20] OR abAlm_Raw_L[20]) AND (aiAlm_ISA_State[20] <> 4) AND (aiAlm_ISA_State[20] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00080000;
END_IF;

(* ISA-18.2 Point 21: Rinse Water Conductivity [uS/cm] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[21] >= arAlm_HH_SP[21] THEN
    arAlm_Timer_HH_s[21] := arAlm_Timer_HH_s[21] + rDt_s;
    IF arAlm_Timer_HH_s[21] >= arAlm_OnDelay_s[21] THEN
        IF NOT abAlm_Raw_HH[21] THEN
            aiAlm_ChatterCount[21] := aiAlm_ChatterCount[21] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 21;
            END_IF;
        END_IF;
        abAlm_Raw_HH[21] := TRUE;
    END_IF;
ELSIF arAlm_PV[21] <= (arAlm_HH_SP[21] - arAlm_Deadband[21]) THEN
    arAlm_Timer_HH_s[21] := 0.0;
    abAlm_Raw_HH[21] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[21] >= arAlm_H_SP[21] THEN
    arAlm_Timer_H_s[21] := arAlm_Timer_H_s[21] + rDt_s;
    IF arAlm_Timer_H_s[21] >= arAlm_OnDelay_s[21] THEN
        abAlm_Raw_H[21] := TRUE;
    END_IF;
ELSIF arAlm_PV[21] <= (arAlm_H_SP[21] - arAlm_Deadband[21]) THEN
    arAlm_Timer_H_s[21] := 0.0;
    abAlm_Raw_H[21] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[21] <= arAlm_L_SP[21] THEN
    arAlm_Timer_L_s[21] := arAlm_Timer_L_s[21] + rDt_s;
    IF arAlm_Timer_L_s[21] >= arAlm_OnDelay_s[21] THEN
        abAlm_Raw_L[21] := TRUE;
    END_IF;
ELSIF arAlm_PV[21] >= (arAlm_L_SP[21] + arAlm_Deadband[21]) THEN
    arAlm_Timer_L_s[21] := 0.0;
    abAlm_Raw_L[21] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[21] <= arAlm_LL_SP[21] THEN
    arAlm_Timer_LL_s[21] := arAlm_Timer_LL_s[21] + rDt_s;
    IF arAlm_Timer_LL_s[21] >= arAlm_OnDelay_s[21] THEN
        IF NOT abAlm_Raw_LL[21] THEN
            aiAlm_ChatterCount[21] := aiAlm_ChatterCount[21] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 21;
            END_IF;
        END_IF;
        abAlm_Raw_LL[21] := TRUE;
    END_IF;
ELSIF arAlm_PV[21] >= (arAlm_LL_SP[21] + arAlm_Deadband[21]) THEN
    arAlm_Timer_LL_s[21] := 0.0;
    abAlm_Raw_LL[21] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[21] >= 4 THEN
    abAlm_Escalated[21] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[21]) AND (NOT abAlm_Raw_LL[21]) THEN
    aiAlm_ISA_State[21] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (21 <= 4 OR 21 = 11) THEN
    aiAlm_ISA_State[21] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[21] OR abAlm_Raw_H[21] OR abAlm_Raw_L[21] OR abAlm_Raw_LL[21] THEN
        IF (aiAlm_ISA_State[21] = 0) OR (aiAlm_ISA_State[21] = 3) OR (aiAlm_ISA_State[21] = 5) THEN
            aiAlm_ISA_State[21] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[21] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[21] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[21] = 1 THEN
            aiAlm_ISA_State[21] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[21] = 2) OR (aiAlm_ISA_State[21] = 3) OR (aiAlm_ISA_State[21] = 4) OR (aiAlm_ISA_State[21] = 5)) THEN
            IF (aiAlm_ISA_State[21] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[21] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[21] OR abAlm_Raw_LL[21]) AND (aiAlm_ISA_State[21] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00100000;
END_IF;
IF (abAlm_Raw_H[21] OR abAlm_Raw_L[21]) AND (aiAlm_ISA_State[21] <> 4) AND (aiAlm_ISA_State[21] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00100000;
END_IF;

(* ISA-18.2 Point 22: VHP Isolator H2O2 Conc [ppm] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[22] >= arAlm_HH_SP[22] THEN
    arAlm_Timer_HH_s[22] := arAlm_Timer_HH_s[22] + rDt_s;
    IF arAlm_Timer_HH_s[22] >= arAlm_OnDelay_s[22] THEN
        IF NOT abAlm_Raw_HH[22] THEN
            aiAlm_ChatterCount[22] := aiAlm_ChatterCount[22] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 22;
            END_IF;
        END_IF;
        abAlm_Raw_HH[22] := TRUE;
    END_IF;
ELSIF arAlm_PV[22] <= (arAlm_HH_SP[22] - arAlm_Deadband[22]) THEN
    arAlm_Timer_HH_s[22] := 0.0;
    abAlm_Raw_HH[22] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[22] >= arAlm_H_SP[22] THEN
    arAlm_Timer_H_s[22] := arAlm_Timer_H_s[22] + rDt_s;
    IF arAlm_Timer_H_s[22] >= arAlm_OnDelay_s[22] THEN
        abAlm_Raw_H[22] := TRUE;
    END_IF;
ELSIF arAlm_PV[22] <= (arAlm_H_SP[22] - arAlm_Deadband[22]) THEN
    arAlm_Timer_H_s[22] := 0.0;
    abAlm_Raw_H[22] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[22] <= arAlm_L_SP[22] THEN
    arAlm_Timer_L_s[22] := arAlm_Timer_L_s[22] + rDt_s;
    IF arAlm_Timer_L_s[22] >= arAlm_OnDelay_s[22] THEN
        abAlm_Raw_L[22] := TRUE;
    END_IF;
ELSIF arAlm_PV[22] >= (arAlm_L_SP[22] + arAlm_Deadband[22]) THEN
    arAlm_Timer_L_s[22] := 0.0;
    abAlm_Raw_L[22] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[22] <= arAlm_LL_SP[22] THEN
    arAlm_Timer_LL_s[22] := arAlm_Timer_LL_s[22] + rDt_s;
    IF arAlm_Timer_LL_s[22] >= arAlm_OnDelay_s[22] THEN
        IF NOT abAlm_Raw_LL[22] THEN
            aiAlm_ChatterCount[22] := aiAlm_ChatterCount[22] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 22;
            END_IF;
        END_IF;
        abAlm_Raw_LL[22] := TRUE;
    END_IF;
ELSIF arAlm_PV[22] >= (arAlm_LL_SP[22] + arAlm_Deadband[22]) THEN
    arAlm_Timer_LL_s[22] := 0.0;
    abAlm_Raw_LL[22] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[22] >= 4 THEN
    abAlm_Escalated[22] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[22]) AND (NOT abAlm_Raw_LL[22]) THEN
    aiAlm_ISA_State[22] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (22 <= 4 OR 22 = 11) THEN
    aiAlm_ISA_State[22] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[22] OR abAlm_Raw_H[22] OR abAlm_Raw_L[22] OR abAlm_Raw_LL[22] THEN
        IF (aiAlm_ISA_State[22] = 0) OR (aiAlm_ISA_State[22] = 3) OR (aiAlm_ISA_State[22] = 5) THEN
            aiAlm_ISA_State[22] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[22] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[22] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[22] = 1 THEN
            aiAlm_ISA_State[22] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[22] = 2) OR (aiAlm_ISA_State[22] = 3) OR (aiAlm_ISA_State[22] = 4) OR (aiAlm_ISA_State[22] = 5)) THEN
            IF (aiAlm_ISA_State[22] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[22] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[22] OR abAlm_Raw_LL[22]) AND (aiAlm_ISA_State[22] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00200000;
END_IF;
IF (abAlm_Raw_H[22] OR abAlm_Raw_L[22]) AND (aiAlm_ISA_State[22] <> 4) AND (aiAlm_ISA_State[22] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00200000;
END_IF;

(* ISA-18.2 Point 23: VHP Exhaust Post-Catalyst [ppm] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[23] >= arAlm_HH_SP[23] THEN
    arAlm_Timer_HH_s[23] := arAlm_Timer_HH_s[23] + rDt_s;
    IF arAlm_Timer_HH_s[23] >= arAlm_OnDelay_s[23] THEN
        IF NOT abAlm_Raw_HH[23] THEN
            aiAlm_ChatterCount[23] := aiAlm_ChatterCount[23] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 23;
            END_IF;
        END_IF;
        abAlm_Raw_HH[23] := TRUE;
    END_IF;
ELSIF arAlm_PV[23] <= (arAlm_HH_SP[23] - arAlm_Deadband[23]) THEN
    arAlm_Timer_HH_s[23] := 0.0;
    abAlm_Raw_HH[23] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[23] >= arAlm_H_SP[23] THEN
    arAlm_Timer_H_s[23] := arAlm_Timer_H_s[23] + rDt_s;
    IF arAlm_Timer_H_s[23] >= arAlm_OnDelay_s[23] THEN
        abAlm_Raw_H[23] := TRUE;
    END_IF;
ELSIF arAlm_PV[23] <= (arAlm_H_SP[23] - arAlm_Deadband[23]) THEN
    arAlm_Timer_H_s[23] := 0.0;
    abAlm_Raw_H[23] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[23] <= arAlm_L_SP[23] THEN
    arAlm_Timer_L_s[23] := arAlm_Timer_L_s[23] + rDt_s;
    IF arAlm_Timer_L_s[23] >= arAlm_OnDelay_s[23] THEN
        abAlm_Raw_L[23] := TRUE;
    END_IF;
ELSIF arAlm_PV[23] >= (arAlm_L_SP[23] + arAlm_Deadband[23]) THEN
    arAlm_Timer_L_s[23] := 0.0;
    abAlm_Raw_L[23] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[23] <= arAlm_LL_SP[23] THEN
    arAlm_Timer_LL_s[23] := arAlm_Timer_LL_s[23] + rDt_s;
    IF arAlm_Timer_LL_s[23] >= arAlm_OnDelay_s[23] THEN
        IF NOT abAlm_Raw_LL[23] THEN
            aiAlm_ChatterCount[23] := aiAlm_ChatterCount[23] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 23;
            END_IF;
        END_IF;
        abAlm_Raw_LL[23] := TRUE;
    END_IF;
ELSIF arAlm_PV[23] >= (arAlm_LL_SP[23] + arAlm_Deadband[23]) THEN
    arAlm_Timer_LL_s[23] := 0.0;
    abAlm_Raw_LL[23] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[23] >= 4 THEN
    abAlm_Escalated[23] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[23]) AND (NOT abAlm_Raw_LL[23]) THEN
    aiAlm_ISA_State[23] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (23 <= 4 OR 23 = 11) THEN
    aiAlm_ISA_State[23] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[23] OR abAlm_Raw_H[23] OR abAlm_Raw_L[23] OR abAlm_Raw_LL[23] THEN
        IF (aiAlm_ISA_State[23] = 0) OR (aiAlm_ISA_State[23] = 3) OR (aiAlm_ISA_State[23] = 5) THEN
            aiAlm_ISA_State[23] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[23] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[23] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[23] = 1 THEN
            aiAlm_ISA_State[23] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[23] = 2) OR (aiAlm_ISA_State[23] = 3) OR (aiAlm_ISA_State[23] = 4) OR (aiAlm_ISA_State[23] = 5)) THEN
            IF (aiAlm_ISA_State[23] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[23] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[23] OR abAlm_Raw_LL[23]) AND (aiAlm_ISA_State[23] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00400000;
END_IF;
IF (abAlm_Raw_H[23] OR abAlm_Raw_L[23]) AND (aiAlm_ISA_State[23] <> 4) AND (aiAlm_ISA_State[23] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00400000;
END_IF;

(* ISA-18.2 Point 24: Perimeter Area Radiation [uSv/h] *)
(* HH Trip with Deadband Hysteresis *)
IF arAlm_PV[24] >= arAlm_HH_SP[24] THEN
    arAlm_Timer_HH_s[24] := arAlm_Timer_HH_s[24] + rDt_s;
    IF arAlm_Timer_HH_s[24] >= arAlm_OnDelay_s[24] THEN
        IF NOT abAlm_Raw_HH[24] THEN
            aiAlm_ChatterCount[24] := aiAlm_ChatterCount[24] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 24;
            END_IF;
        END_IF;
        abAlm_Raw_HH[24] := TRUE;
    END_IF;
ELSIF arAlm_PV[24] <= (arAlm_HH_SP[24] - arAlm_Deadband[24]) THEN
    arAlm_Timer_HH_s[24] := 0.0;
    abAlm_Raw_HH[24] := FALSE;
END_IF;

(* H Trip with Deadband Hysteresis *)
IF arAlm_PV[24] >= arAlm_H_SP[24] THEN
    arAlm_Timer_H_s[24] := arAlm_Timer_H_s[24] + rDt_s;
    IF arAlm_Timer_H_s[24] >= arAlm_OnDelay_s[24] THEN
        abAlm_Raw_H[24] := TRUE;
    END_IF;
ELSIF arAlm_PV[24] <= (arAlm_H_SP[24] - arAlm_Deadband[24]) THEN
    arAlm_Timer_H_s[24] := 0.0;
    abAlm_Raw_H[24] := FALSE;
END_IF;

(* L Trip with Deadband Hysteresis *)
IF arAlm_PV[24] <= arAlm_L_SP[24] THEN
    arAlm_Timer_L_s[24] := arAlm_Timer_L_s[24] + rDt_s;
    IF arAlm_Timer_L_s[24] >= arAlm_OnDelay_s[24] THEN
        abAlm_Raw_L[24] := TRUE;
    END_IF;
ELSIF arAlm_PV[24] >= (arAlm_L_SP[24] + arAlm_Deadband[24]) THEN
    arAlm_Timer_L_s[24] := 0.0;
    abAlm_Raw_L[24] := FALSE;
END_IF;

(* LL Trip with Deadband Hysteresis *)
IF arAlm_PV[24] <= arAlm_LL_SP[24] THEN
    arAlm_Timer_LL_s[24] := arAlm_Timer_LL_s[24] + rDt_s;
    IF arAlm_Timer_LL_s[24] >= arAlm_OnDelay_s[24] THEN
        IF NOT abAlm_Raw_LL[24] THEN
            aiAlm_ChatterCount[24] := aiAlm_ChatterCount[24] + 1;
            IF iFirstOutAlarmID = 0 THEN
                iFirstOutAlarmID := 24;
            END_IF;
        END_IF;
        abAlm_Raw_LL[24] := TRUE;
    END_IF;
ELSIF arAlm_PV[24] >= (arAlm_LL_SP[24] + arAlm_Deadband[24]) THEN
    arAlm_Timer_LL_s[24] := 0.0;
    abAlm_Raw_LL[24] := FALSE;
END_IF;

(* ISA-18.2 Lifecycle State Transition & Priority Escalation *)
IF aiAlm_ChatterCount[24] >= 4 THEN
    abAlm_Escalated[24] := TRUE;
END_IF;
IF bIn_Alarm_ShelveReq AND (NOT abAlm_Raw_HH[24]) AND (NOT abAlm_Raw_LL[24]) THEN
    aiAlm_ISA_State[24] := 4;
ELSIF (iState_PackML = cPACKML_STOPPED) AND (24 <= 4 OR 24 = 11) THEN
    aiAlm_ISA_State[24] := 5; (* Designed suppression of beam-off alarms while STOPPED *)
ELSE
    IF abAlm_Raw_HH[24] OR abAlm_Raw_H[24] OR abAlm_Raw_L[24] OR abAlm_Raw_LL[24] THEN
        IF (aiAlm_ISA_State[24] = 0) OR (aiAlm_ISA_State[24] = 3) OR (aiAlm_ISA_State[24] = 5) THEN
            aiAlm_ISA_State[24] := 1; (* UNACK_ALM *)
        ELSIF (aiAlm_ISA_State[24] = 1) AND bIn_Alarm_AckAll THEN
            aiAlm_ISA_State[24] := 2; (* ACK_ALM *)
        END_IF;
        iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    ELSE
        IF aiAlm_ISA_State[24] = 1 THEN
            aiAlm_ISA_State[24] := 3; (* RTN_UNACK *)
        ELSIF ((aiAlm_ISA_State[24] = 2) OR (aiAlm_ISA_State[24] = 3) OR (aiAlm_ISA_State[24] = 4) OR (aiAlm_ISA_State[24] = 5)) THEN
            IF (aiAlm_ISA_State[24] <> 3) OR bIn_Alarm_AckAll THEN
                aiAlm_ISA_State[24] := 0; (* NORM *)
            END_IF;
        END_IF;
    END_IF;
END_IF;

IF (abAlm_Raw_HH[24] OR abAlm_Raw_LL[24]) AND (aiAlm_ISA_State[24] <> 5) THEN
    dwOut_AlarmWord_Crit_HH := dwOut_AlarmWord_Crit_HH OR 16#00800000;
END_IF;
IF (abAlm_Raw_H[24] OR abAlm_Raw_L[24]) AND (aiAlm_ISA_State[24] <> 4) AND (aiAlm_ISA_State[24] <> 5) THEN
    dwOut_AlarmWord_Warn_HL := dwOut_AlarmWord_Warn_HL OR 16#00800000;
END_IF;

IF bIn_Alarm_AckAll AND (iOut_ActiveAlarmCount = 0) THEN
    iFirstOutAlarmID := 0;
END_IF;
iOut_FirstOutAlarmID := iFirstOutAlarmID;

(* ============================================================================ *)
(* PHASE 6: ISO 13849-1 CAT 4 PL e DUAL-CHANNEL SAFETY INSTRUMENTED SYSTEM (SIS) *)
(* ============================================================================ *)
rSIF_ProofTestTimer_h := rSIF_ProofTestTimer_h + (rDt_s / 3600.0);

(* --- 6.1 Dual-Channel Radiation Shield Door Interlock (Discrepancy <= 50 [ms]) --- *)
IF bIn_SIF_ShieldDoorClosed_ChA <> bIn_SIF_ShieldDoorClosed_ChB THEN
    rSIF_DiscrepTimer_Door_s := rSIF_DiscrepTimer_Door_s + rDt_s;
    IF rSIF_DiscrepTimer_Door_s >= 0.050 THEN
        bSIF_DoorFault := TRUE;
    END_IF;
ELSE
    rSIF_DiscrepTimer_Door_s := 0.0;
    IF NOT bIn_SIF_ShieldDoorClosed_ChA THEN
        bSIF_DoorFault := TRUE;
    END_IF;
END_IF;

(* --- 6.2 Dual-Channel Emergency Stop Loop (Discrepancy <= 30 [ms]) --- *)
IF bIn_SIF_EStopHealthy_ChA <> bIn_SIF_EStopHealthy_ChB THEN
    rSIF_DiscrepTimer_EStop_s := rSIF_DiscrepTimer_EStop_s + rDt_s;
    IF rSIF_DiscrepTimer_EStop_s >= 0.030 THEN
        bSIF_EStopFault := TRUE;
    END_IF;
ELSE
    rSIF_DiscrepTimer_EStop_s := 0.0;
    IF NOT bIn_SIF_EStopHealthy_ChA THEN
        bSIF_EStopFault := TRUE;
    END_IF;
END_IF;

(* --- 6.3 Dual-Channel Perimeter Area Radiation Monitors (Trip >= 1.50 [uSv/h]) --- *)
IF ABS(rIn_SIF_AreaRad_ChA_uSvh - rIn_SIF_AreaRad_ChB_uSvh) >= 0.35 THEN
    rSIF_DiscrepTimer_Rad_s := rSIF_DiscrepTimer_Rad_s + rDt_s;
    IF rSIF_DiscrepTimer_Rad_s >= 0.100 THEN
        bSIF_RadFault := TRUE;
    END_IF;
ELSE
    rSIF_DiscrepTimer_Rad_s := 0.0;
END_IF;
IF (rIn_SIF_AreaRad_ChA_uSvh >= 1.50) OR (rIn_SIF_AreaRad_ChB_uSvh >= 1.50) THEN
    bSIF_RadFault := TRUE;
END_IF;

(* --- 6.4 HV Crowbar External Device Monitoring (EDM) & Titanium Foil Integrity --- *)
IF (bOut_SIF_HV_STO_ChA OR bOut_SIF_HV_STO_ChB) AND (NOT bIn_SIF_HVCrowbar_EDM) THEN
    bSIF_EDMFault := TRUE;
END_IF;

IF (rIn_Emit1_FoilTemp_degC >= 115.0) OR (rIn_Emit2_FoilTemp_degC >= 115.0) OR (rIn_Emit1_VacuumPress_Pa >= 0.10) OR (rIn_Emit2_VacuumPress_Pa >= 0.10) THEN
    bSIF_SafeLatch := TRUE;
END_IF;

IF bSIF_DoorFault OR bSIF_EStopFault OR bSIF_RadFault OR bSIF_EDMFault THEN
    bSIF_SafeLatch := TRUE;
END_IF;

(* --- 6.5 Rising-Edge Authenticated Safety Reset (Cat 4 PL e) --- *)
IF bIn_SIF_SafetyReset AND (NOT bSIF_PrevReset) THEN
    IF bIn_SIF_ShieldDoorClosed_ChA AND bIn_SIF_ShieldDoorClosed_ChB
       AND bIn_SIF_EStopHealthy_ChA AND bIn_SIF_EStopHealthy_ChB
       AND (rIn_SIF_AreaRad_ChA_uSvh < 0.80) AND (rIn_SIF_AreaRad_ChB_uSvh < 0.80)
       AND bIn_SIF_HVCrowbar_EDM
       AND (rIn_Emit1_FoilTemp_degC < 90.0) AND (rIn_Emit2_FoilTemp_degC < 90.0) THEN
        bSIF_DoorFault := FALSE;
        bSIF_EStopFault := FALSE;
        bSIF_RadFault := FALSE;
        bSIF_EDMFault := FALSE;
        bSIF_SafeLatch := FALSE;
    END_IF;
END_IF;
bSIF_PrevReset := bIn_SIF_SafetyReset;

(* --- 6.6 Fail-Safe Dual-Channel Final Element Actuation --- *)
IF bSIF_SafeLatch THEN
    bOut_SIF_HV_STO_ChA := FALSE;
    bOut_SIF_HV_STO_ChB := FALSE;
    bOut_SIF_BeamShutter_Close := TRUE;
    bOut_SIF_Carousel_STO := FALSE;
    bOut_SIF_VHP_Lockout := TRUE;
    bOut_Emit1_HV_Enable := FALSE;
    bOut_Emit2_HV_Enable := FALSE;
ELSE
    bOut_SIF_HV_STO_ChA := (iState_PackML = cPACKML_STARTING) OR (iState_PackML = cPACKML_EXECUTE) OR (iState_PackML = cPACKML_UNHOLDING) OR (iState_PackML = cPACKML_SUSPENDED) OR (iState_PackML = cPACKML_UNSUSPENDING);
    bOut_SIF_HV_STO_ChB := bOut_SIF_HV_STO_ChA;
    bOut_SIF_BeamShutter_Close := NOT bOut_SIF_HV_STO_ChA;
    bOut_SIF_Carousel_STO := (iState_PackML <> cPACKML_STOPPED) AND (iState_PackML <> cPACKML_ABORTED) AND (iState_PackML <> cPACKML_HELD);
    bOut_SIF_VHP_Lockout := (iState_PackML <> cPACKML_IDLE);
END_IF;
bOut_SIF_SafeStateLatched := bSIF_SafeLatch;

(* ============================================================================ *)
(* PHASE 7: 50-BATCH ROLLING SPC Cpk ENGINE & 32-BIT BIT-PACKED TELEMETRY      *)
(* ============================================================================ *)
(* --- 7.1 Rolling 50-Sample Absorbed Dose SPC Ring Buffer --- *)
IF (iState_PackML = cPACKML_EXECUTE) AND (iActiveIndexPocket = 50) AND (NOT bSPC_PrevRecordTrigger) THEN
    bSPC_PrevRecordTrigger := TRUE;
    arSPC_DoseBuf_kGy[iSPC_HeadIdx] := arPocket_Dose_kGy[50];
    arSPC_LogRedBuf[iSPC_HeadIdx] := rOut_Est_LogReduction_SLR;
    iSPC_HeadIdx := iSPC_HeadIdx + 1;
    IF iSPC_HeadIdx > 50 THEN
        iSPC_HeadIdx := 1;
    END_IF;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
ELSIF iActiveIndexPocket <> 50 THEN
    bSPC_PrevRecordTrigger := FALSE;
END_IF;

(* Exact Unrolled 50-Sample Mean & Bessel-Corrected Standard Deviation *)
rTmp_Sum := 0.0;
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[1];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[2];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[3];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[4];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[5];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[6];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[7];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[8];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[9];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[10];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[11];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[12];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[13];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[14];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[15];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[16];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[17];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[18];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[19];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[20];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[21];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[22];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[23];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[24];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[25];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[26];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[27];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[28];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[29];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[30];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[31];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[32];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[33];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[34];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[35];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[36];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[37];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[38];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[39];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[40];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[41];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[42];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[43];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[44];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[45];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[46];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[47];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[48];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[49];
rTmp_Sum := rTmp_Sum + arSPC_DoseBuf_kGy[50];
rTmp_Mean := rTmp_Sum / 50.0;

rTmp_Var := 0.0;
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[1] - rTmp_Mean) * (arSPC_DoseBuf_kGy[1] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[2] - rTmp_Mean) * (arSPC_DoseBuf_kGy[2] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[3] - rTmp_Mean) * (arSPC_DoseBuf_kGy[3] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[4] - rTmp_Mean) * (arSPC_DoseBuf_kGy[4] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[5] - rTmp_Mean) * (arSPC_DoseBuf_kGy[5] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[6] - rTmp_Mean) * (arSPC_DoseBuf_kGy[6] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[7] - rTmp_Mean) * (arSPC_DoseBuf_kGy[7] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[8] - rTmp_Mean) * (arSPC_DoseBuf_kGy[8] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[9] - rTmp_Mean) * (arSPC_DoseBuf_kGy[9] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[10] - rTmp_Mean) * (arSPC_DoseBuf_kGy[10] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[11] - rTmp_Mean) * (arSPC_DoseBuf_kGy[11] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[12] - rTmp_Mean) * (arSPC_DoseBuf_kGy[12] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[13] - rTmp_Mean) * (arSPC_DoseBuf_kGy[13] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[14] - rTmp_Mean) * (arSPC_DoseBuf_kGy[14] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[15] - rTmp_Mean) * (arSPC_DoseBuf_kGy[15] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[16] - rTmp_Mean) * (arSPC_DoseBuf_kGy[16] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[17] - rTmp_Mean) * (arSPC_DoseBuf_kGy[17] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[18] - rTmp_Mean) * (arSPC_DoseBuf_kGy[18] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[19] - rTmp_Mean) * (arSPC_DoseBuf_kGy[19] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[20] - rTmp_Mean) * (arSPC_DoseBuf_kGy[20] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[21] - rTmp_Mean) * (arSPC_DoseBuf_kGy[21] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[22] - rTmp_Mean) * (arSPC_DoseBuf_kGy[22] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[23] - rTmp_Mean) * (arSPC_DoseBuf_kGy[23] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[24] - rTmp_Mean) * (arSPC_DoseBuf_kGy[24] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[25] - rTmp_Mean) * (arSPC_DoseBuf_kGy[25] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[26] - rTmp_Mean) * (arSPC_DoseBuf_kGy[26] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[27] - rTmp_Mean) * (arSPC_DoseBuf_kGy[27] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[28] - rTmp_Mean) * (arSPC_DoseBuf_kGy[28] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[29] - rTmp_Mean) * (arSPC_DoseBuf_kGy[29] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[30] - rTmp_Mean) * (arSPC_DoseBuf_kGy[30] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[31] - rTmp_Mean) * (arSPC_DoseBuf_kGy[31] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[32] - rTmp_Mean) * (arSPC_DoseBuf_kGy[32] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[33] - rTmp_Mean) * (arSPC_DoseBuf_kGy[33] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[34] - rTmp_Mean) * (arSPC_DoseBuf_kGy[34] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[35] - rTmp_Mean) * (arSPC_DoseBuf_kGy[35] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[36] - rTmp_Mean) * (arSPC_DoseBuf_kGy[36] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[37] - rTmp_Mean) * (arSPC_DoseBuf_kGy[37] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[38] - rTmp_Mean) * (arSPC_DoseBuf_kGy[38] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[39] - rTmp_Mean) * (arSPC_DoseBuf_kGy[39] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[40] - rTmp_Mean) * (arSPC_DoseBuf_kGy[40] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[41] - rTmp_Mean) * (arSPC_DoseBuf_kGy[41] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[42] - rTmp_Mean) * (arSPC_DoseBuf_kGy[42] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[43] - rTmp_Mean) * (arSPC_DoseBuf_kGy[43] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[44] - rTmp_Mean) * (arSPC_DoseBuf_kGy[44] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[45] - rTmp_Mean) * (arSPC_DoseBuf_kGy[45] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[46] - rTmp_Mean) * (arSPC_DoseBuf_kGy[46] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[47] - rTmp_Mean) * (arSPC_DoseBuf_kGy[47] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[48] - rTmp_Mean) * (arSPC_DoseBuf_kGy[48] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[49] - rTmp_Mean) * (arSPC_DoseBuf_kGy[49] - rTmp_Mean));
rTmp_Var := rTmp_Var + ((arSPC_DoseBuf_kGy[50] - rTmp_Mean) * (arSPC_DoseBuf_kGy[50] - rTmp_Mean));
rTmp_Std := SQRT(MAX(0.0001, rTmp_Var / 49.0));
rOut_SPC_Dose_Mean_kGy := rTmp_Mean;
rOut_SPC_Dose_StdDev_kGy := rTmp_Std;

rTmp_Cpu := (rSPC_USL_Dose_kGy - rTmp_Mean) / (3.0 * rTmp_Std);
rTmp_Cpl := (rTmp_Mean - rSPC_LSL_Dose_kGy) / (3.0 * rTmp_Std);
rOut_SPC_Dose_Cpk := MIN(rTmp_Cpu, rTmp_Cpl);

(* Western Electric / Nelson Run Rule 1: Any Sample Beyond +/- 3 Sigma *)
bSPC_NelsonRule1 := FALSE;
FOR iIdx := 1 TO 50 DO
    IF ABS(arSPC_DoseBuf_kGy[iIdx] - rTmp_Mean) > (3.0 * rTmp_Std) THEN
        bSPC_NelsonRule1 := TRUE;
    END_IF;
END_FOR;

(* Nelson Run Rule 2: 9 Consecutive Samples on Same Side of Mean *)
bSPC_NelsonRule2 := FALSE;
iJdx := 0;
FOR iIdx := 1 TO 50 DO
    IF arSPC_DoseBuf_kGy[iIdx] > rTmp_Mean THEN
        IF iJdx >= 0 THEN
            iJdx := iJdx + 1;
        ELSE
            iJdx := 1;
        END_IF;
    ELSIF arSPC_DoseBuf_kGy[iIdx] < rTmp_Mean THEN
        IF iJdx <= 0 THEN
            iJdx := iJdx - 1;
        ELSE
            iJdx := -1;
        END_IF;
    END_IF;
    IF ABS(iJdx) >= 9 THEN
        bSPC_NelsonRule2 := TRUE;
    END_IF;
END_FOR;

bOut_BatchSterilityValid := (rOut_Est_LogReduction_SLR >= 6.0) AND (rOut_SPC_Dose_Cpk >= 1.33)
                           AND (rOut_Est_IsolatorCascade_Pa >= 40.0) AND (NOT bSIF_SafeLatch) AND bIn_RinseSIP_Completed;

(* --- 7.2 32-Bit Bit-Packed Telemetry, TMR Health & SIF Diagnostic Registers --- *)
dwOut_Telemetry_StatusWord0 := INT_TO_DWORD(iState_PackML AND 16#001F);
IF bOut_Emit1_HV_Enable THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000020; END_IF;
IF bOut_Emit2_HV_Enable THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000040; END_IF;
IF bOut_BatchSterilityValid THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000080; END_IF;
IF (rOut_Est_IsolatorCascade_Pa >= 40.0) THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000100; END_IF;
IF bIn_RinseSIP_Completed THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000200; END_IF;
IF bVHP_SterileValid THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000400; END_IF;
IF bIn_InfeedBottlePresent THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00000800; END_IF;
IF bIn_OutfeedBottleTransferOK THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00001000; END_IF;
IF (iOut_ActiveAlarmCount > 0) THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00002000; END_IF;
IF bSIF_SafeLatch THEN dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR 16#00004000; END_IF;
dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR SHL(INT_TO_DWORD(iActiveIndexPocket AND 16#003F), 16);
dwOut_Telemetry_StatusWord0 := dwOut_Telemetry_StatusWord0 OR SHL(INT_TO_DWORD(iIn_RecipeID AND 16#00FF), 24);

dwOut_Telemetry_StatusWord1 := INT_TO_DWORD(iVHP_Phase AND 16#000F);
IF bSPC_NelsonRule1 THEN dwOut_Telemetry_StatusWord1 := dwOut_Telemetry_StatusWord1 OR 16#00000010; END_IF;
IF bSPC_NelsonRule2 THEN dwOut_Telemetry_StatusWord1 := dwOut_Telemetry_StatusWord1 OR 16#00000020; END_IF;
IF (rOut_SPC_Dose_Cpk >= 1.33) THEN dwOut_Telemetry_StatusWord1 := dwOut_Telemetry_StatusWord1 OR 16#00000040; END_IF;
IF bOut_VHP_CatalyticLoopActive THEN dwOut_Telemetry_StatusWord1 := dwOut_Telemetry_StatusWord1 OR 16#00000080; END_IF;
dwOut_Telemetry_StatusWord1 := dwOut_Telemetry_StatusWord1 OR SHL(INT_TO_DWORD(iOut_ActiveAlarmCount AND 16#00FF), 8);
dwOut_Telemetry_StatusWord1 := dwOut_Telemetry_StatusWord1 OR SHL(INT_TO_DWORD(iOut_FirstOutAlarmID AND 16#00FF), 16);

(* Pack 2oo3 TMR Health Word: 4 bits per triad [mode(2b), ch_valid(3b)] *)
dwOut_TMR_HealthWord := 0;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[1] AND 16#0003), 0);
IF abTMR_ChA_Valid[1] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 0); END_IF;
IF abTMR_ChB_Valid[1] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 0); END_IF;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[2] AND 16#0003), 4);
IF abTMR_ChA_Valid[2] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 4); END_IF;
IF abTMR_ChB_Valid[2] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 4); END_IF;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[3] AND 16#0003), 8);
IF abTMR_ChA_Valid[3] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 8); END_IF;
IF abTMR_ChB_Valid[3] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 8); END_IF;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[4] AND 16#0003), 12);
IF abTMR_ChA_Valid[4] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 12); END_IF;
IF abTMR_ChB_Valid[4] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 12); END_IF;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[5] AND 16#0003), 16);
IF abTMR_ChA_Valid[5] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 16); END_IF;
IF abTMR_ChB_Valid[5] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 16); END_IF;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[6] AND 16#0003), 20);
IF abTMR_ChA_Valid[6] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 20); END_IF;
IF abTMR_ChB_Valid[6] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 20); END_IF;
dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(INT_TO_DWORD(aiTMR_Mode[7] AND 16#0003), 24);
IF abTMR_ChA_Valid[7] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0004, 24); END_IF;
IF abTMR_ChB_Valid[7] THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(16#0008, 24); END_IF;

(* Pack Cat 4 PL e SIF Diagnostic Register *)
dwOut_SIF_DiagWord := 0;
IF bOut_SIF_HV_STO_ChA THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000001; END_IF;
IF bOut_SIF_HV_STO_ChB THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000002; END_IF;
IF bOut_SIF_BeamShutter_Close THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000004; END_IF;
IF bOut_SIF_Carousel_STO THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000008; END_IF;
IF bOut_SIF_VHP_Lockout THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000010; END_IF;
IF bSIF_DoorFault THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000100; END_IF;
IF bSIF_EStopFault THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000200; END_IF;
IF bSIF_RadFault THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000400; END_IF;
IF bSIF_EDMFault THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00000800; END_IF;
IF bSIF_SafeLatch THEN dwOut_SIF_DiagWord := dwOut_SIF_DiagWord OR 16#00008000; END_IF;

END_FUNCTION_BLOCK
