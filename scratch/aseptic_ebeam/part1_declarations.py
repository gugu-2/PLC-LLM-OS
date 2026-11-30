"""
part1_declarations.py
Generates the FUNCTION_BLOCK header, VAR_INPUT, VAR_OUTPUT, and VAR declarations
for FB_FoodBev_Aseptic_EBeamSterilizer_RotaryMonoblock.
"""

def generate_part1() -> str:
    lines = []
    a = lines.append

    a("FUNCTION_BLOCK FB_FoodBev_Aseptic_EBeamSterilizer_RotaryMonoblock")
    a("(* ============================================================================ *)")
    a("(* LUMINA V7 CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE                        *)")
    a("(* ASSET: High-Speed Rotary Bottle E-Beam Sterilizer & Aseptic Monoblock        *)")
    a("(* NOMINAL CAPACITY: 48,000 Bottles/hour [bph] | 60-Station Rotary Carousel     *)")
    a("(* RADIATION SOURCE: Dual Low-Energy Electron Emitters (200 [keV], 30 [mA])     *)")
    a("(* ISOLATOR: Class ISO 5 Sterile Air Overpressure Cascade (> 40 [Pa]) + VHP     *)")
    a("(* SAFETY STANDARD: ISO 13849-1 Category 4 / PL e | IEC 61511 SIL 3 SIF         *)")
    a("(* ALARM STANDARD: ANSI/ISA-18.2 Lifecycle Management with Deadband Hysteresis  *)")
    a("(* STATE CONTROL: ISA-88 / PackML 17-State Deterministic FSM                    *)")
    a("(* ============================================================================ *)")
    a("")
    a("VAR_INPUT")
    a("    (* --- 1. SYSTEM TIMING & MASTER CAROUSEL SYNCHRONIZATION --- *)")
    a("    rIn_ScanTime_ms                  : REAL := 10.0;      (* PLC deterministic cyclic OB scan period [ms] *)")
    a("    bIn_SystemEnable                 : BOOL := FALSE;     (* Master automation enable from line supervisory PLC *)")
    a("    rIn_TargetThroughput_bph         : REAL := 48000.0;   (* Production setpoint bottle throughput [bph] *)")
    a("    rIn_CarouselVelocity_bph         : REAL := 0.0;       (* Measured rotary carousel encoder speed [bph] *)")
    a("    rIn_CarouselAngle_deg            : REAL := 0.0;       (* Absolute multi-turn carousel resolver angle [deg] *)")
    a("    rIn_CarouselDriveTorque_Pct      : REAL := 0.0;       (* Servo main drive torque utilization [%] *)")
    a("    bIn_InfeedBottlePresent          : BOOL := FALSE;     (* Optical neck-ring bottle detection at infeed starwheel *)")
    a("    bIn_OutfeedBottleTransferOK      : BOOL := TRUE;      (* Discharge starwheel to aseptic filler handoff sensor *)")
    a("    bIn_StarwheelJamSwitch           : BOOL := FALSE;     (* Mechanical torque-limiter jam switch on transfer starwheel *)")
    a("    rIn_InfeedAirConveyor_Pa         : REAL := 120.0;     (* Neck-guiding air conveyor plenum pressure [Pa] *)")
    a("")
    a("    (* --- 2. EMITTER #1 (EXTERIOR BOTTLE WALL) 2oo3 TMR SENSORS --- *)")
    a("    rIn_Emit1_HV_ChA_keV             : REAL := 0.0;       (* Emitter 1 HV cathode potential Ch A [keV] *)")
    a("    rIn_Emit1_HV_ChB_keV             : REAL := 0.0;       (* Emitter 1 HV cathode potential Ch B [keV] *)")
    a("    rIn_Emit1_HV_ChC_keV             : REAL := 0.0;       (* Emitter 1 HV cathode potential Ch C [keV] *)")
    a("    rIn_Emit1_BeamCurr_ChA_mA        : REAL := 0.0;       (* Emitter 1 electron beam current Ch A [mA] *)")
    a("    rIn_Emit1_BeamCurr_ChB_mA        : REAL := 0.0;       (* Emitter 1 electron beam current Ch B [mA] *)")
    a("    rIn_Emit1_BeamCurr_ChC_mA        : REAL := 0.0;       (* Emitter 1 electron beam current Ch C [mA] *)")
    a("    rIn_Emit1_FilamentCurr_mA        : REAL := 0.0;       (* Emitter 1 tungsten cathode heating current [mA] *)")
    a("    rIn_Emit1_VacuumPress_Pa         : REAL := 0.001;     (* Emitter 1 acceleration chamber high vacuum [Pa] *)")
    a("    rIn_Emit1_FoilTemp_degC          : REAL := 35.0;      (* Emitter 1 10-um titanium exit window temperature [deg C] *)")
    a("    rIn_Emit1_CoolingN2Press_bar     : REAL := 4.5;       (* Emitter 1 exit-window sterile N2 cooling jet pressure [bar] *)")
    a("    rIn_Emit1_SF6_InsulPress_bar     : REAL := 5.2;       (* Emitter 1 HV tank SF6 dielectric gas pressure [bar] *)")
    a("")
    a("    (* --- 3. EMITTER #2 (INTERIOR NECK/NOZZLE) 2oo3 TMR SENSORS --- *)")
    a("    rIn_Emit2_HV_ChA_keV             : REAL := 0.0;       (* Emitter 2 HV cathode potential Ch A [keV] *)")
    a("    rIn_Emit2_HV_ChB_keV             : REAL := 0.0;       (* Emitter 2 HV cathode potential Ch B [keV] *)")
    a("    rIn_Emit2_HV_ChC_keV             : REAL := 0.0;       (* Emitter 2 HV cathode potential Ch C [keV] *)")
    a("    rIn_Emit2_BeamCurr_ChA_mA        : REAL := 0.0;       (* Emitter 2 electron beam current Ch A [mA] *)")
    a("    rIn_Emit2_BeamCurr_ChB_mA        : REAL := 0.0;       (* Emitter 2 electron beam current Ch B [mA] *)")
    a("    rIn_Emit2_BeamCurr_ChC_mA        : REAL := 0.0;       (* Emitter 2 electron beam current Ch C [mA] *)")
    a("    rIn_Emit2_FilamentCurr_mA        : REAL := 0.0;       (* Emitter 2 internal lance cathode current [mA] *)")
    a("    rIn_Emit2_VacuumPress_Pa         : REAL := 0.001;     (* Emitter 2 lance tube turbo vacuum [Pa] *)")
    a("    rIn_Emit2_FoilTemp_degC          : REAL := 36.0;      (* Emitter 2 cylindrical titanium nozzle window temp [deg C] *)")
    a("    rIn_Emit2_CoolingN2Press_bar     : REAL := 4.5;       (* Emitter 2 sterile N2 window cooling pressure [bar] *)")
    a("    rIn_Emit2_SF6_InsulPress_bar     : REAL := 5.2;       (* Emitter 2 HV feedthrough SF6 pressure [bar] *)")
    a("")
    a("    (* --- 4. REAL-TIME DOSIMETRY & PENETRATION DEPTH SENSORS --- *)")
    a("    rIn_DoseTarget_kGy               : REAL := 25.0;      (* Validated target surface sterilization dose [kGy] *)")
    a("    rIn_FaradayDose_ChA_kGy          : REAL := 0.0;       (* Inline Faraday cup calorimeter equivalent dose Ch A [kGy] *)")
    a("    rIn_FaradayDose_ChB_kGy          : REAL := 0.0;       (* Inline Faraday cup calorimeter equivalent dose Ch B [kGy] *)")
    a("    rIn_FaradayDose_ChC_kGy          : REAL := 0.0;       (* Inline Faraday cup calorimeter equivalent dose Ch C [kGy] *)")
    a("    rIn_PET_WallThickness_um         : REAL := 320.0;     (* Optical interferometer PET preform/bottle wall thickness [um] *)")
    a("    rIn_OzoneExhaust_ppm             : REAL := 12.0;      (* E-beam radiolytic ozone off-gas concentration [ppm] *)")
    a("")
    a("    (* --- 5. STERILE AIR OVERPRESSURE ISOLATOR CASCADE --- *)")
    a("    rIn_IsoZ1_EBeamDP_ChA_Pa         : REAL := 55.0;      (* Zone 1 E-Beam tunnel differential pressure Ch A [Pa] *)")
    a("    rIn_IsoZ1_EBeamDP_ChB_Pa         : REAL := 55.0;      (* Zone 1 E-Beam tunnel differential pressure Ch B [Pa] *)")
    a("    rIn_IsoZ1_EBeamDP_ChC_Pa         : REAL := 55.0;      (* Zone 1 E-Beam tunnel differential pressure Ch C [Pa] *)")
    a("    rIn_IsoZ2_RinseDP_Pa             : REAL := 50.0;      (* Zone 2 Rotary Rinsing Carousel differential pressure [Pa] *)")
    a("    rIn_IsoZ3_TransferDP_Pa          : REAL := 46.0;      (* Zone 3 Discharge Starwheel differential pressure [Pa] *)")
    a("    rIn_IsoZ4_FillerIntfDP_Pa        : REAL := 42.0;      (* Zone 4 Filler Interface plenum differential pressure [Pa] *)")
    a("    rIn_HEPA_FilterDP_Pa             : REAL := 180.0;     (* H14 ULPA/HEPA supply bank pressure drop [Pa] *)")
    a("    rIn_IsolatorTemp_degC            : REAL := 22.0;      (* Isolator sterile air temperature [deg C] *)")
    a("    rIn_IsolatorRH_Pct               : REAL := 35.0;      (* Isolator sterile air relative humidity [%] *)")
    a("    rIn_LaminarVelocity_mps          : REAL := 0.45;      (* Vertical ISO 5 unidirectional airflow velocity [m/s] *)")
    a("")
    a("    (* --- 6. ROTARY RINSING NOZZLE CAROUSEL & ASEPTIC WATER --- *)")
    a("    rIn_RinseWaterPress_bar          : REAL := 3.2;       (* Sterile 0.2-um filtered rinsing water header pressure [bar] *)")
    a("    rIn_RinseWaterTemp_degC          : REAL := 24.0;      (* Aseptic rinsing water temperature [deg C] *)")
    a("    rIn_RinseWaterFlow_Lpm           : REAL := 160.0;     (* Total rotary rinsing manifold flowrate [L/min] *)")
    a("    rIn_RinseWaterCond_uScm          : REAL := 1.1;       (* Sterile water conductivity quality monitor [uS/cm] *)")
    a("    rIn_SterileN2BlowPress_bar       : REAL := 3.8;       (* Post-rinse sterile nitrogen bottle drying pressure [bar] *)")
    a("    bIn_RinseSIP_Completed           : BOOL := TRUE;      (* Steam-in-Place manifold sterilization validated flag *)")
    a("")
    a("    (* --- 7. AUTOMATED VHP ISOLATOR BIO-DECONTAMINATION CYCLE --- *)")
    a("    bIn_VHP_CycleRequest             : BOOL := FALSE;     (* Trigger automated VHP bio-decontamination cycle *)")
    a("    rIn_VHP_Conc_ChA_ppm             : REAL := 0.0;       (* Isolator H2O2 vapor sensor Ch A [ppm] *)")
    a("    rIn_VHP_Conc_ChB_ppm             : REAL := 0.0;       (* Isolator H2O2 vapor sensor Ch B [ppm] *)")
    a("    rIn_VHP_Conc_ChC_ppm             : REAL := 0.0;       (* Isolator H2O2 vapor sensor Ch C [ppm] *)")
    a("    rIn_VHP_VaporizerTemp_degC       : REAL := 125.0;     (* Flash evaporator plate temperature [deg C] *)")
    a("    rIn_VHP_LiquidMassFlow_gmin      : REAL := 0.0;       (* 35% w/w H2O2 peristaltic dosing rate [g/min] *)")
    a("    rIn_VHP_ExhaustCatalyst_ppm      : REAL := 0.1;       (* Post-scrubber residual H2O2 exhaust concentration [ppm] *)")
    a("")
    a("    (* --- 8. ISO 13849-1 CAT 4 PL e DUAL-CHANNEL SAFETY INPUTS --- *)")
    a("    bIn_SIF_ShieldDoorClosed_ChA     : BOOL := TRUE;      (* Lead/Tungsten radiation shield door interlock Ch A *)")
    a("    bIn_SIF_ShieldDoorClosed_ChB     : BOOL := TRUE;      (* Lead/Tungsten radiation shield door interlock Ch B *)")
    a("    bIn_SIF_EStopHealthy_ChA         : BOOL := TRUE;      (* Dual-channel emergency stop loop Ch A (NC) *)")
    a("    bIn_SIF_EStopHealthy_ChB         : BOOL := TRUE;      (* Dual-channel emergency stop loop Ch B (NC) *)")
    a("    rIn_SIF_AreaRad_ChA_uSvh         : REAL := 0.12;      (* Perimeter Geiger-Mueller radiation monitor Ch A [uSv/h] *)")
    a("    rIn_SIF_AreaRad_ChB_uSvh         : REAL := 0.12;      (* Perimeter Geiger-Mueller radiation monitor Ch B [uSv/h] *)")
    a("    bIn_SIF_HVCrowbar_EDM            : BOOL := TRUE;      (* HV crowbar & safety contactor External Device Monitoring *)")
    a("    bIn_SIF_SafetyReset              : BOOL := FALSE;     (* Rising-edge safety latch reset pushbutton *)")
    a("")
    a("    (* --- 9. PACKML COMMANDS & ISA-18.2 OPERATOR INTERFACE --- *)")
    a("    bIn_Cmd_Start                    : BOOL := FALSE;     (* PackML Start command *)")
    a("    bIn_Cmd_Stop                     : BOOL := FALSE;     (* PackML Stop command *)")
    a("    bIn_Cmd_Hold                     : BOOL := FALSE;     (* PackML Hold command *)")
    a("    bIn_Cmd_Unhold                   : BOOL := FALSE;     (* PackML Unhold command *)")
    a("    bIn_Cmd_Suspend                  : BOOL := FALSE;     (* PackML Suspend command *)")
    a("    bIn_Cmd_Unsuspend                : BOOL := FALSE;     (* PackML Unsuspend command *)")
    a("    bIn_Cmd_Abort                    : BOOL := FALSE;     (* PackML Abort command *)")
    a("    bIn_Cmd_Clear                    : BOOL := FALSE;     (* PackML Clear command *)")
    a("    bIn_Cmd_Reset                    : BOOL := FALSE;     (* PackML Reset command *)")
    a("    bIn_Alarm_AckAll                 : BOOL := FALSE;     (* ISA-18.2 global alarm acknowledge *)")
    a("    bIn_Alarm_ShelveReq              : BOOL := FALSE;     (* ISA-18.2 temporary maintenance alarm shelve request *)")
    a("    iIn_RecipeID                     : INT  := 1;         (* Active PET bottle SKU recipe identifier *)")
    a("    dwIn_BatchID                     : DWORD := 16#0001;  (* Current aseptic production batch serial *)")
    a("END_VAR")
    a("")
    a("VAR_OUTPUT")
    a("    (* --- 1. E-BEAM DUAL EMITTER ACTUATOR COMMANDS --- *)")
    a("    rOut_Emit1_HV_SP_keV             : REAL := 0.0;       (* Emitter 1 HV cathode setpoint [keV] *)")
    a("    rOut_Emit1_BeamCurr_SP_mA        : REAL := 0.0;       (* Emitter 1 beam current setpoint [mA] *)")
    a("    bOut_Emit1_HV_Enable             : BOOL := FALSE;     (* Emitter 1 HV PSU enable command *)")
    a("    rOut_Emit2_HV_SP_keV             : REAL := 0.0;       (* Emitter 2 HV cathode setpoint [keV] *)")
    a("    rOut_Emit2_BeamCurr_SP_mA        : REAL := 0.0;       (* Emitter 2 beam current setpoint [mA] *)")
    a("    bOut_Emit2_HV_Enable             : BOOL := FALSE;     (* Emitter 2 HV PSU enable command *)")
    a("    rOut_FoilCoolingN2Valve_Pct      : REAL := 0.0;       (* Titanium foil sterile N2 cooling proportional valve [%] *)")
    a("    rOut_MagneticScanAmp_mA          : REAL := 0.0;       (* Beam raster magnetic coil current amplitude [mA] *)")
    a("")
    a("    (* --- 2. CAROUSEL, RINSING & ISOLATOR OVERPRESSURE ACTUATORS --- *)")
    a("    rOut_CarouselSpeed_SP_bph        : REAL := 0.0;       (* Rotary carousel servo drive velocity setpoint [bph] *)")
    a("    rOut_RinseWaterValve_Pct         : REAL := 0.0;       (* Aseptic rinsing water manifold control valve [%] *)")
    a("    rOut_SterileN2BlowValve_Pct      : REAL := 0.0;       (* Post-rinse sterile N2 drying valve [%] *)")
    a("    rOut_HEPA_SupplyBlower_Pct       : REAL := 0.0;       (* Main ISO 5 sterile air supply VFD command [%] *)")
    a("    rOut_IsoZ1_ExhaustDamper_Pct     : REAL := 0.0;       (* Zone 1 isolator exhaust modulating damper [%] *)")
    a("    rOut_IsoZ2_ExhaustDamper_Pct     : REAL := 0.0;       (* Zone 2 isolator exhaust modulating damper [%] *)")
    a("    rOut_IsoZ3_ExhaustDamper_Pct     : REAL := 0.0;       (* Zone 3 isolator exhaust modulating damper [%] *)")
    a("    dwOut_NozzleSectorMask_Low       : DWORD := 0;        (* Active rinsing nozzles 1..32 firing bitmask *)")
    a("    dwOut_NozzleSectorMask_High      : DWORD := 0;        (* Active rinsing nozzles 33..60 firing bitmask *)")
    a("")
    a("    (* --- 3. VHP BIO-DECONTAMINATION ACTUATORS --- *)")
    a("    rOut_VHP_InjectionRate_gmin      : REAL := 0.0;       (* 35% H2O2 dosing pump command [g/min] *)")
    a("    rOut_VHP_VaporizerTemp_SP_degC   : REAL := 25.0;      (* Flash vaporizer PID setpoint [deg C] *)")
    a("    bOut_VHP_CatalyticLoopActive     : BOOL := FALSE;     (* Engage catalytic H2O2 scrubber recirculation *)")
    a("")
    a("    (* --- 4. CAT 4 PL e SAFETY INSTRUMENTED OUTPUTS --- *)")
    a("    bOut_SIF_HV_STO_ChA              : BOOL := FALSE;     (* Safe Torque / HV Off channel A (TRUE=Energize Permit) *)")
    a("    bOut_SIF_HV_STO_ChB              : BOOL := FALSE;     (* Safe Torque / HV Off channel B (TRUE=Energize Permit) *)")
    a("    bOut_SIF_BeamShutter_Close       : BOOL := TRUE;      (* Mechanical tungsten beam shutter fail-safe close *)")
    a("    bOut_SIF_Carousel_STO            : BOOL := FALSE;     (* Carousel servo Safe Torque Off permit *)")
    a("    bOut_SIF_VHP_Lockout             : BOOL := TRUE;      (* Hardware VHP injection lockout valve (TRUE=Locked) *)")
    a("    bOut_SIF_SafeStateLatched        : BOOL := FALSE;     (* Cat 4 PL e safety trip latched *)")
    a("")
    a("    (* --- 5. CYBER-PHYSICAL ESTIMATES, SPC, PACKML & TELEMETRY --- *)")
    a("    rOut_Est_SurfaceDose_kGy         : REAL := 0.0;       (* Kalman-observed outer/inner bottle surface dose [kGy] *)")
    a("    rOut_Est_InnerWallDose_kGy       : REAL := 0.0;       (* Observed interior neck & shoulder dose [kGy] *)")
    a("    rOut_Est_PenetrationDepth_um     : REAL := 0.0;       (* Bethe-Bloch CSDA electron penetration depth in PET [um] *)")
    a("    rOut_Est_LogReduction_SLR        : REAL := 0.0;       (* Sterility Log Reduction factor (Bacillus pumilus) [log10] *)")
    a("    rOut_Est_IsolatorCascade_Pa      : REAL := 0.0;       (* Minimum isolator cascade overpressure margin [Pa] *)")
    a("    rOut_SPC_Dose_Cpk                : REAL := 0.0;       (* 50-batch rolling capability index Cpk *)")
    a("    rOut_SPC_Dose_Mean_kGy           : REAL := 0.0;       (* 50-batch rolling mean absorbed dose [kGy] *)")
    a("    rOut_SPC_Dose_StdDev_kGy         : REAL := 0.0;       (* 50-batch rolling standard deviation [kGy] *)")
    a("    bOut_BatchSterilityValid         : BOOL := FALSE;     (* FDA 21 CFR 113/179 compliant batch sterility release *)")
    a("    iOut_PackML_State                : INT  := 2;         (* Active PackML state (0..17) *)")
    a("    iOut_VHP_Phase                   : INT  := 0;         (* Active VHP cycle phase (0=Off, 1..5=Cycle) *)")
    a("    iOut_ActiveAlarmCount            : INT  := 0;         (* Number of active ISA-18.2 alarms *)")
    a("    iOut_FirstOutAlarmID             : INT  := 0;         (* First-out root cause alarm ID *)")
    a("    dwOut_Telemetry_StatusWord0      : DWORD := 0;        (* 32-bit packed operational status register 0 *)")
    a("    dwOut_Telemetry_StatusWord1      : DWORD := 0;        (* 32-bit packed VHP & SPC diagnostic register 1 *)")
    a("    dwOut_AlarmWord_Crit_HH          : DWORD := 0;        (* 32-bit packed Critical HH/LL alarm bitfield *)")
    a("    dwOut_AlarmWord_Warn_HL          : DWORD := 0;        (* 32-bit packed Warning H/L alarm bitfield *)")
    a("    dwOut_TMR_HealthWord             : DWORD := 0;        (* 32-bit packed 2oo3 TMR voting channel health *)")
    a("    dwOut_SIF_DiagWord               : DWORD := 0;        (* 32-bit packed Cat 4 PL e SIF diagnostic register *)")
    a("END_VAR")
    a("")
    a("VAR")
    a("    (* ======================================================================== *)")
    a("    (* INTERNAL CYBER-PHYSICAL CONSTANTS, STATE MATRICES & CONTROL BUFFERS      *)")
    a("    (* ======================================================================== *)")
    a("    bInitDone                        : BOOL := FALSE;     (* One-scan matrix & parameter initialization latch *)")
    a("    rDt_s                            : REAL := 0.01;      (* Scan period converted to seconds [s] *)")
    a("    iScanCounter                     : DINT := 0;         (* Monotonic PLC cycle counter *)")
    a("")
    a("    (* --- PACKML 17-STATE ENUMERATION CONSTANTS --- *)")
    a("    cPACKML_UNDEFINED                : INT := 0;")
    a("    cPACKML_CLEARING                 : INT := 1;")
    a("    cPACKML_STOPPED                  : INT := 2;")
    a("    cPACKML_STARTING                 : INT := 3;")
    a("    cPACKML_IDLE                     : INT := 4;")
    a("    cPACKML_SUSPENDED                : INT := 5;")
    a("    cPACKML_EXECUTE                  : INT := 6;")
    a("    cPACKML_STOPPING                 : INT := 7;")
    a("    cPACKML_ABORTING                 : INT := 8;")
    a("    cPACKML_ABORTED                  : INT := 9;")
    a("    cPACKML_HOLDING                  : INT := 10;")
    a("    cPACKML_HELD                     : INT := 11;")
    a("    cPACKML_UNHOLDING                : INT := 12;")
    a("    cPACKML_SUSPENDING               : INT := 13;")
    a("    cPACKML_UNSUSPENDING             : INT := 14;")
    a("    cPACKML_RESETTING                : INT := 15;")
    a("    cPACKML_COMPLETING               : INT := 16;")
    a("    cPACKML_COMPLETE                 : INT := 17;")
    a("")
    a("    (* --- PACKML & VHP STATE REGISTERS --- *)")
    a("    iState_PackML                    : INT := 2;          (* Current PackML state *)")
    a("    iPrevState_PackML                : INT := 2;          (* Previous scan PackML state *)")
    a("    rPackML_DwellTimer_s             : REAL := 0.0;       (* Active state dwell timer [s] *)")
    a("    iVHP_Phase                       : INT := 0;          (* 0=Idle,1=Cond,2=Gas,3=Dwell,4=Aeration,5=Verify *)")
    a("    rVHP_PhaseTimer_s                : REAL := 0.0;       (* VHP phase elapsed timer [s] *)")
    a("    rVHP_IntegralDose_ppm_s          : REAL := 0.0;       (* Integrated H2O2 CT exposure [ppm*s] *)")
    a("    bVHP_SterileValid                : BOOL := FALSE;     (* Isolator 6-log sporicidal bio-decon certified *)")
    a("")
    a("    (* --- 2oo3 TMR VOTING STRUCTURES FOR 6 CRITICAL TRIADS --- *)")
    a("    (* Triad 1: Emitter 1 HV [keV] | Triad 2: Emitter 1 Current [mA] *)")
    a("    (* Triad 3: Emitter 2 HV [keV] | Triad 4: Emitter 2 Current [mA] *)")
    a("    (* Triad 5: Zone 1 Isolator dP [Pa] | Triad 6: VHP H2O2 [ppm]    *)")
    a("    (* Triad 7: Faraday Dose [kGy]                                   *)")
    a("    arTMR_Voted                      : ARRAY[1..7] OF REAL;")
    a("    abTMR_ChA_Valid                  : ARRAY[1..7] OF BOOL;")
    a("    abTMR_ChB_Valid                  : ARRAY[1..7] OF BOOL;")
    a("    abTMR_ChC_Valid                  : ARRAY[1..7] OF BOOL;")
    a("    arTMR_DiscrepTimer_AB_s          : ARRAY[1..7] OF REAL;")
    a("    arTMR_DiscrepTimer_BC_s          : ARRAY[1..7] OF REAL;")
    a("    arTMR_DiscrepTimer_AC_s          : ARRAY[1..7] OF REAL;")
    a("    aiTMR_Mode                       : ARRAY[1..7] OF INT;  (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=Fault *)")
    a("    arTMR_PrevVoted                  : ARRAY[1..7] OF REAL;")
    a("    arTMR_BumplessBias               : ARRAY[1..7] OF REAL;")
    a("    arTMR_DiscrepLimit               : ARRAY[1..7] OF REAL;")
    a("    arTMR_MinScale                   : ARRAY[1..7] OF REAL;")
    a("    arTMR_MaxScale                   : ARRAY[1..7] OF REAL;")
    a("")
    a("    (* --- 8x8 DISCRETE STATE-SPACE & LUENBERGER OBSERVER MATRICES --- *)")
    a("    (* States x[1..8]: *)")
    a("    (*   x1: Emitter 1 Surface Dose Rate [kGy/s] *)")
    a("    (*   x2: Emitter 2 Inner-Wall Dose Rate [kGy/s] *)")
    a("    (*   x3: Emitter 1 Titanium Window Temp [deg C] *)")
    a("    (*   x4: Emitter 2 Titanium Window Temp [deg C] *)")
    a("    (*   x5: Isolator Zone 1 Overpressure [Pa] *)")
    a("    (*   x6: Isolator Zone 2 Rinse Overpressure [Pa] *)")
    a("    (*   x7: Radiolytic Ozone Concentration [ppm] *)")
    a("    (*   x8: Cumulative Bottle Sterility Log Reduction [log10] *)")
    a("    (* Inputs u[1..6]: *)")
    a("    (*   u1: Emitter 1 Beam Current SP [mA] *)")
    a("    (*   u2: Emitter 2 Beam Current SP [mA] *)")
    a("    (*   u3: Foil N2 Cooling Valve [%] *)")
    a("    (*   u4: HEPA Supply Blower VFD [%] *)")
    a("    (*   u5: Zone 1 Exhaust Damper [%] *)")
    a("    (*   u6: Carousel Velocity [bph/1000] *)")
    a("    (* Outputs y[1..6]: *)")
    a("    (*   y1: Faraday Integrated Dose [kGy] *)")
    a("    (*   y2: Emitter 1 Foil Temp [deg C] *)")
    a("    (*   y3: Emitter 2 Foil Temp [deg C] *)")
    a("    (*   y4: Zone 1 Isolator dP [Pa] *)")
    a("    (*   y5: Zone 2 Isolator dP [Pa] *)")
    a("    (*   y6: Exhaust Ozone [ppm] *)")
    a("    aA_mat                           : ARRAY[1..8, 1..8] OF REAL;")
    a("    aB_mat                           : ARRAY[1..8, 1..6] OF REAL;")
    a("    aC_mat                           : ARRAY[1..6, 1..8] OF REAL;")
    a("    aD_mat                           : ARRAY[1..6, 1..6] OF REAL;")
    a("    aL_obs                           : ARRAY[1..8, 1..6] OF REAL;")
    a("    arX_hat                          : ARRAY[1..8] OF REAL;")
    a("    arX_next                         : ARRAY[1..8] OF REAL;")
    a("    arU_curr                         : ARRAY[1..6] OF REAL;")
    a("    arU_prev                         : ARRAY[1..6] OF REAL;")
    a("    arY_meas                         : ARRAY[1..6] OF REAL;")
    a("    arY_hat                          : ARRAY[1..6] OF REAL;")
    a("    arY_innov                        : ARRAY[1..6] OF REAL;")
    a("    arX_ref                          : ARRAY[1..8] OF REAL;")
    a("    arU_ref                          : ARRAY[1..6] OF REAL;")
    a("    rPhys_PenetrationDepth_um        : REAL := 265.0;     (* Bethe-Bloch CSDA range in PET [um] *)")
    a("    rPhys_DwellTimeBottle_ms         : REAL := 75.0;      (* Single-bottle beam residence time [ms] *)")
    a("")
    a("    (* --- RECEDING-HORIZON MPC (N=8) MATRICES & UNROLLED BUFFERS --- *)")
    a("    aQ_mpc                           : ARRAY[1..8, 1..8] OF REAL;")
    a("    aR_mpc                           : ARRAY[1..6, 1..6] OF REAL;")
    a("    aS_slew                          : ARRAY[1..6] OF REAL;")
    a("    aP_term                          : ARRAY[1..8, 1..8] OF REAL;")
    a("    arU_min                          : ARRAY[1..6] OF REAL;")
    a("    arU_max                          : ARRAY[1..6] OF REAL;")
    a("    arDU_max                         : ARRAY[1..6] OF REAL;")
    a("    aX_pred                          : ARRAY[1..8, 1..8] OF REAL;   (* [horizon k=1..8, state i=1..8] *)")
    a("    aE_pred                          : ARRAY[1..8, 1..8] OF REAL;   (* [horizon k=1..8, state i=1..8] *)")
    a("    aU_seq                           : ARRAY[1..8, 1..6] OF REAL;   (* [horizon k=1..8, input j=1..6] *)")
    a("    aLambda_adj                      : ARRAY[1..8, 1..8] OF REAL;   (* Adjoint costate vectors *)")
    a("    aGrad_u                          : ARRAY[1..8, 1..6] OF REAL;   (* Control gradient *)")
    a("    rMPC_PGD_StepSize                : REAL := 0.0025;    (* Projected gradient descent alpha *)")
    a("    rMPC_Cost_State                  : REAL := 0.0;       (* Stage state tracking cost J_x *)")
    a("    rMPC_Cost_Control                : REAL := 0.0;       (* Stage control effort cost J_u *)")
    a("    rMPC_Cost_Slew                   : REAL := 0.0;       (* Actuator slew penalty cost J_du *)")
    a("    rMPC_Cost_Terminal               : REAL := 0.0;       (* Terminal Riccati cost J_term *)")
    a("    rMPC_Cost_Total                  : REAL := 0.0;       (* Total receding-horizon cost J_N *)")
    a("")
    a("    (* --- 60-STATION ROTARY BOTTLE POCKET SHIFT REGISTER --- *)")
    a("    arPocket_Dose_kGy                : ARRAY[1..60] OF REAL;")
    a("    abPocket_Present                 : ARRAY[1..60] OF BOOL;")
    a("    abPocket_RinseOK                 : ARRAY[1..60] OF BOOL;")
    a("    abPocket_SterilePass             : ARRAY[1..60] OF BOOL;")
    a("    iActiveIndexPocket               : INT := 1;")
    a("    iPrevIndexPocket                 : INT := 1;")
    a("    rBottleRejectCount               : DINT := 0;")
    a("    rBottleAcceptCount               : DINT := 0;")
    a("")
    a("    (* --- ANSI/ISA-18.2 24-POINT MULTI-TIER ALARM ARRAYS --- *)")
    a("    arAlm_PV                         : ARRAY[1..24] OF REAL;")
    a("    arAlm_HH_SP                      : ARRAY[1..24] OF REAL;")
    a("    arAlm_H_SP                       : ARRAY[1..24] OF REAL;")
    a("    arAlm_L_SP                       : ARRAY[1..24] OF REAL;")
    a("    arAlm_LL_SP                      : ARRAY[1..24] OF REAL;")
    a("    arAlm_Deadband                   : ARRAY[1..24] OF REAL;")
    a("    arAlm_OnDelay_s                  : ARRAY[1..24] OF REAL;")
    a("    arAlm_Timer_HH_s                 : ARRAY[1..24] OF REAL;")
    a("    arAlm_Timer_H_s                  : ARRAY[1..24] OF REAL;")
    a("    arAlm_Timer_L_s                  : ARRAY[1..24] OF REAL;")
    a("    arAlm_Timer_LL_s                 : ARRAY[1..24] OF REAL;")
    a("    abAlm_Raw_HH                     : ARRAY[1..24] OF BOOL;")
    a("    abAlm_Raw_H                      : ARRAY[1..24] OF BOOL;")
    a("    abAlm_Raw_L                      : ARRAY[1..24] OF BOOL;")
    a("    abAlm_Raw_LL                     : ARRAY[1..24] OF BOOL;")
    a("    aiAlm_ISA_State                  : ARRAY[1..24] OF INT;  (* 0=NORM,1=UNACK,2=ACK,3=RTN_UNACK,4=SHELVED,5=SUPPR *)")
    a("    aiAlm_ChatterCount               : ARRAY[1..24] OF INT;")
    a("    abAlm_Escalated                  : ARRAY[1..24] OF BOOL;")
    a("    iFirstOutAlarmID                 : INT := 0;")
    a("")
    a("    (* --- CAT 4 PL e DUAL-CHANNEL SAFETY DIAGNOSTIC VARIABLES --- *)")
    a("    rSIF_DiscrepTimer_Door_s         : REAL := 0.0;")
    a("    rSIF_DiscrepTimer_EStop_s        : REAL := 0.0;")
    a("    rSIF_DiscrepTimer_Rad_s          : REAL := 0.0;")
    a("    bSIF_DoorFault                   : BOOL := FALSE;")
    a("    bSIF_EStopFault                  : BOOL := FALSE;")
    a("    bSIF_RadFault                    : BOOL := FALSE;")
    a("    bSIF_EDMFault                    : BOOL := FALSE;")
    a("    bSIF_SafeLatch                   : BOOL := FALSE;")
    a("    bSIF_PrevReset                   : BOOL := FALSE;")
    a("    rSIF_ProofTestTimer_h            : REAL := 0.0;")
    a("")
    a("    (* --- 50-BATCH ROLLING SPC Cpk RING BUFFER --- *)")
    a("    arSPC_DoseBuf_kGy                : ARRAY[1..50] OF REAL;")
    a("    arSPC_LogRedBuf                  : ARRAY[1..50] OF REAL;")
    a("    iSPC_HeadIdx                     : INT := 1;")
    a("    iSPC_SampleCount                 : INT := 0;")
    a("    rSPC_LSL_Dose_kGy                : REAL := 22.0;      (* FDA validated minimum sterilization dose [kGy] *)")
    a("    rSPC_USL_Dose_kGy                : REAL := 32.0;      (* Polymer embrittlement upper dose limit [kGy] *)")
    a("    bSPC_NelsonRule1                 : BOOL := FALSE;     (* Point beyond 3-sigma control limit *)")
    a("    bSPC_NelsonRule2                 : BOOL := FALSE;     (* 9 consecutive points on same side of mean *)")
    a("    bSPC_PrevRecordTrigger           : BOOL := FALSE;")
    a("    iIdx                             : INT := 0;")
    a("    iJdx                             : INT := 0;")
    a("    rTmp_Sum                         : REAL := 0.0;")
    a("    rTmp_Var                         : REAL := 0.0;")
    a("    rTmp_Cpu                         : REAL := 0.0;")
    a("    rTmp_Cpl                         : REAL := 0.0;")
    a("    rTmp_Mean                        : REAL := 0.0;")
    a("    rTmp_Std                         : REAL := 0.0;")
    a("    rTmp_Diff                        : REAL := 0.0;")
    a("END_VAR")
    a("")
    a("(* ============================================================================ *)")
    a("(* PHASE 0: ONE-SCAN DETERMINISTIC INITIALIZATION OF MATRICES & SETPOINTS       *)")
    a("(* ============================================================================ *)")
    a("iScanCounter := iScanCounter + 1;")
    a("IF rIn_ScanTime_ms < 1.0 THEN")
    a("    rDt_s := 0.001; (* Clamp minimum cycle time 1.0 [ms] *)")
    a("ELSIF rIn_ScanTime_ms > 200.0 THEN")
    a("    rDt_s := 0.200; (* Clamp maximum cycle time 200.0 [ms] *)")
    a("ELSE")
    a("    rDt_s := rIn_ScanTime_ms * 0.001;")
    a("END_IF;")
    a("")
    a("IF NOT bInitDone THEN")
    a("    (* --- Initialize 2oo3 TMR Discrepancy & Range Parameters --- *)")
    tmr_params = [
        (1, 5.0, 0.0, 250.0, "Emitter 1 HV [keV]"),
        (2, 1.5, 0.0, 45.0, "Emitter 1 Beam Current [mA]"),
        (3, 5.0, 0.0, 250.0, "Emitter 2 HV [keV]"),
        (4, 1.2, 0.0, 35.0, "Emitter 2 Beam Current [mA]"),
        (5, 4.0, -50.0, 250.0, "Isolator Zone 1 dP [Pa]"),
        (6, 25.0, 0.0, 2000.0, "VHP H2O2 Concentration [ppm]"),
        (7, 1.5, 0.0, 60.0, "Faraday Cup Dose [kGy]"),
    ]
    for tid, dlim, smin, smax, desc in tmr_params:
        a(f"    (* Triad {tid}: {desc} *)")
        a(f"    arTMR_DiscrepLimit[{tid}] := {dlim:.2f};")
        a(f"    arTMR_MinScale[{tid}] := {smin:.2f};")
        a(f"    arTMR_MaxScale[{tid}] := {smax:.2f};")
        a(f"    aiTMR_Mode[{tid}] := 3;")
        a(f"    abTMR_ChA_Valid[{tid}] := TRUE;")
        a(f"    abTMR_ChB_Valid[{tid}] := TRUE;")
        a(f"    abTMR_ChC_Valid[{tid}] := TRUE;")
        a(f"    arTMR_DiscrepTimer_AB_s[{tid}] := 0.0;")
        a(f"    arTMR_DiscrepTimer_BC_s[{tid}] := 0.0;")
        a(f"    arTMR_DiscrepTimer_AC_s[{tid}] := 0.0;")
        a(f"    arTMR_PrevVoted[{tid}] := 0.0;")
        a(f"    arTMR_BumplessBias[{tid}] := 0.0;")
    a("")

    a("    (* --- Initialize Discrete 8x8 State-Space Matrix A (Ts = 10 [ms]) --- *)")
    A_mat = [
        [0.9200, 0.0150, -0.0020, 0.0000, 0.0000, 0.0000, -0.0005, 0.0000],
        [0.0120, 0.9150, 0.0000, -0.0022, 0.0000, 0.0000, -0.0004, 0.0000],
        [0.0850, 0.0000, 0.9650, 0.0040, -0.0010, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0920, 0.0040, 0.9620, -0.0012, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0015, 0.0010, 0.9400, 0.0280, -0.0002, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0320, 0.9350, 0.0000, 0.0000],
        [0.1400, 0.1100, 0.0050, 0.0040, -0.0180, -0.0120, 0.9100, 0.0000],
        [0.0680, 0.0590, -0.0004, -0.0004, 0.0008, 0.0004, 0.0000, 0.8850],
    ]
    for i in range(8):
        for j in range(8):
            a(f"    aA_mat[{i+1},{j+1}] := {A_mat[i][j]:.5f};")
    a("")

    a("    (* --- Initialize Discrete 8x6 Input Matrix B --- *)")
    B_mat = [
        [0.1450, 0.0080, -0.0010, 0.0000, 0.0000, -0.0420],
        [0.0060, 0.1520, -0.0012, 0.0000, 0.0000, -0.0380],
        [0.0420, 0.0000, -0.0680, -0.0050, 0.0000, 0.0020],
        [0.0000, 0.0480, -0.0710, -0.0040, 0.0000, 0.0020],
        [0.0000, 0.0000, 0.0180, 0.0950, -0.0820, -0.0050],
        [0.0000, 0.0000, 0.0050, 0.0840, -0.0450, -0.0040],
        [0.0620, 0.0550, 0.0000, -0.0340, -0.0280, 0.0010],
        [0.0190, 0.0175, 0.0000, 0.0005, 0.0000, -0.0145],
    ]
    for i in range(8):
        for j in range(6):
            a(f"    aB_mat[{i+1},{j+1}] := {B_mat[i][j]:.5f};")
    a("")

    a("    (* --- Initialize 6x8 Output Observation Matrix C & 6x6 Feedthrough D --- *)")
    C_mat = [
        [0.0750, 0.0650, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.3100],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
    ]
    for i in range(6):
        for j in range(8):
            a(f"    aC_mat[{i+1},{j+1}] := {C_mat[i][j]:.5f};")
    for i in range(6):
        for j in range(6):
            val = 0.012 if (i == 0 and j in (0, 1)) else 0.0
            a(f"    aD_mat[{i+1},{j+1}] := {val:.5f};")
    a("")

    a("    (* --- Initialize 8x6 Luenberger Observer Gain Matrix L_obs --- *)")
    L_mat = [
        [0.2400, -0.0050, 0.0000, 0.0000, 0.0000, -0.0100],
        [0.2100, 0.0000, -0.0050, 0.0000, 0.0000, -0.0090],
        [0.0100, 0.3500, 0.0000, -0.0020, 0.0000, 0.0000],
        [0.0100, 0.0000, 0.3500, -0.0020, 0.0000, 0.0000],
        [0.0000, 0.0020, 0.0020, 0.4200, 0.0350, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0450, 0.4100, 0.0000],
        [0.0850, 0.0000, 0.0000, -0.0150, -0.0100, 0.3800],
        [0.1850, 0.0000, 0.0000, 0.0020, 0.0010, 0.0000],
    ]
    for i in range(8):
        for j in range(6):
            a(f"    aL_obs[{i+1},{j+1}] := {L_mat[i][j]:.5f};")
    a("")

    a("    (* --- Initialize MPC Cost Weights Q (8x8), R (6x6), S_slew (6), P_term (8x8) --- *)")
    Q_diag = [18.0, 18.0, 2.5, 2.5, 8.5, 6.0, 1.5, 45.0]
    for i in range(8):
        for j in range(8):
            if i == j:
                val = Q_diag[i]
            elif (i, j) in [(0, 1), (1, 0)]:
                val = 1.8
            elif (i, j) in [(4, 5), (5, 4)]:
                val = 1.2
            elif (i, j) in [(0, 7), (7, 0), (1, 7), (7, 1)]:
                val = 2.4
            else:
                val = 0.0
            a(f"    aQ_mpc[{i+1},{j+1}] := {val:.4f};")
            a(f"    aP_term[{i+1},{j+1}] := {val * 2.35:.4f};")
    R_diag = [0.45, 0.45, 0.25, 0.30, 0.35, 1.20]
    S_slew = [1.80, 1.80, 0.85, 1.10, 0.95, 3.50]
    u_min = [0.0, 0.0, 10.0, 20.0, 10.0, 0.0]
    u_max = [30.0, 25.0, 100.0, 100.0, 95.0, 52.0]
    du_max = [1.5, 1.2, 5.0, 4.0, 4.5, 2.0]
    for i in range(6):
        for j in range(6):
            val = R_diag[i] if i == j else (0.04 if ((i, j) in [(0, 1), (1, 0), (3, 4), (4, 3)]) else 0.0)
            a(f"    aR_mpc[{i+1},{j+1}] := {val:.4f};")
        a(f"    aS_slew[{i+1}] := {S_slew[i]:.4f};")
        a(f"    arU_min[{i+1}] := {u_min[i]:.4f};")
        a(f"    arU_max[{i+1}] := {u_max[i]:.4f};")
        a(f"    arDU_max[{i+1}] := {du_max[i]:.4f};")
        a(f"    arU_curr[{i+1}] := 0.0;")
        a(f"    arU_prev[{i+1}] := 0.0;")
        a(f"    arU_ref[{i+1}] := 0.0;")
    a("")

    a("    (* --- Initialize State Estimates & MPC Prediction Buffers --- *)")
    x_init = [0.0, 0.0, 35.0, 36.0, 55.0, 50.0, 0.5, 0.0]
    x_ref_init = [25.0, 22.0, 58.0, 60.0, 58.0, 52.0, 15.0, 6.5]
    for i in range(8):
        a(f"    arX_hat[{i+1}] := {x_init[i]:.3f};")
        a(f"    arX_next[{i+1}] := {x_init[i]:.3f};")
        a(f"    arX_ref[{i+1}] := {x_ref_init[i]:.3f};")
        for k in range(8):
            a(f"    aX_pred[{k+1},{i+1}] := {x_init[i]:.3f};")
            a(f"    aE_pred[{k+1},{i+1}] := 0.0;")
            a(f"    aLambda_adj[{k+1},{i+1}] := 0.0;")
    for k in range(8):
        for j in range(6):
            a(f"    aU_seq[{k+1},{j+1}] := 0.0;")
            a(f"    aGrad_u[{k+1},{j+1}] := 0.0;")
    a("")

    a("    (* --- Initialize 24-Point ANSI/ISA-18.2 Alarm Threshold Matrix --- *)")
    alarm_cfg = [
        (1,  240.0, 220.0, 180.0, 165.0, 2.0, 0.20, "Emitter 1 HV [keV]"),
        (2,  34.0,  31.0,  8.0,   5.0,   0.5, 0.20, "Emitter 1 Beam Current [mA]"),
        (3,  240.0, 220.0, 180.0, 165.0, 2.0, 0.20, "Emitter 2 HV [keV]"),
        (4,  28.0,  25.5,  6.0,   4.0,   0.4, 0.20, "Emitter 2 Beam Current [mA]"),
        (5,  115.0, 95.0,  15.0,  10.0,  2.0, 0.50, "Emitter 1 Titanium Foil Temp [deg C]"),
        (6,  115.0, 95.0,  15.0,  10.0,  2.0, 0.50, "Emitter 2 Titanium Foil Temp [deg C]"),
        (7,  0.10,  0.05,  0.0001,0.00001,0.005,0.30,"Emitter 1 Vacuum Chamber [Pa]"),
        (8,  0.10,  0.05,  0.0001,0.00001,0.005,0.30,"Emitter 2 Vacuum Chamber [Pa]"),
        (9,  6.5,   6.0,   3.5,   3.0,   0.1, 0.50, "Emitter 1 SF6 Dielectric [bar]"),
        (10, 6.5,   6.0,   3.5,   3.0,   0.1, 0.50, "Emitter 2 SF6 Dielectric [bar]"),
        (11, 35.0,  31.0,  22.0,  19.0,  0.5, 0.20, "Voted Faraday Surface Dose [kGy]"),
        (12, 420.0, 380.0, 260.0, 230.0, 5.0, 0.30, "PET Bottle Wall Thickness [um]"),
        (13, 85.0,  60.0,  5.0,   0.5,   2.0, 0.50, "Radiolytic Ozone Off-Gas [ppm]"),
        (14, 110.0, 85.0,  42.0,  38.0,  1.5, 0.30, "Isolator Zone 1 E-Beam dP [Pa]"),
        (15, 95.0,  75.0,  38.0,  34.0,  1.5, 0.30, "Isolator Zone 2 Rinse dP [Pa]"),
        (16, 85.0,  70.0,  35.0,  30.0,  1.5, 0.30, "Isolator Zone 3 Transfer dP [Pa]"),
        (17, 75.0,  65.0,  32.0,  28.0,  1.5, 0.30, "Isolator Zone 4 Filler Intf dP [Pa]"),
        (18, 450.0, 380.0, 50.0,  25.0,  10.0,1.00, "HEPA H14 Filter dP [Pa]"),
        (19, 30.0,  27.0,  17.0,  15.0,  0.5, 1.00, "Isolator Sterile Air Temp [deg C]"),
        (20, 4.8,   4.2,   2.2,   1.8,   0.1, 0.40, "Aseptic Rinse Water Pressure [bar]"),
        (21, 5.0,   2.5,   0.1,   0.02,  0.1, 1.00, "Rinse Water Conductivity [uS/cm]"),
        (22, 1200.0,950.0, 50.0,  10.0,  15.0,0.50, "VHP Isolator H2O2 Conc [ppm]"),
        (23, 5.0,   1.0,   0.0,   0.0,   0.1, 0.20, "VHP Exhaust Post-Catalyst [ppm]"),
        (24, 1.50,  0.80,  0.0,   0.0,   0.05,0.10, "Perimeter Area Radiation [uSv/h]"),
    ]
    for aid, hh, h, l, ll, db, od, desc in alarm_cfg:
        a(f"    (* Alarm {aid}: {desc} *)")
        a(f"    arAlm_HH_SP[{aid}] := {hh:.5f};")
        a(f"    arAlm_H_SP[{aid}] := {h:.5f};")
        a(f"    arAlm_L_SP[{aid}] := {l:.5f};")
        a(f"    arAlm_LL_SP[{aid}] := {ll:.5f};")
        a(f"    arAlm_Deadband[{aid}] := {db:.5f};")
        a(f"    arAlm_OnDelay_s[{aid}] := {od:.3f};")
        a(f"    arAlm_Timer_HH_s[{aid}] := 0.0;")
        a(f"    arAlm_Timer_H_s[{aid}] := 0.0;")
        a(f"    arAlm_Timer_L_s[{aid}] := 0.0;")
        a(f"    arAlm_Timer_LL_s[{aid}] := 0.0;")
        a(f"    abAlm_Raw_HH[{aid}] := FALSE;")
        a(f"    abAlm_Raw_H[{aid}] := FALSE;")
        a(f"    abAlm_Raw_L[{aid}] := FALSE;")
        a(f"    abAlm_Raw_LL[{aid}] := FALSE;")
        a(f"    aiAlm_ISA_State[{aid}] := 0;")
        a(f"    aiAlm_ChatterCount[{aid}] := 0;")
        a(f"    abAlm_Escalated[{aid}] := FALSE;")
    a("")

    a("    (* --- Initialize 60-Pocket Rotary Carousel & 50-Batch SPC Buffers --- *)")
    a("    FOR iIdx := 1 TO 60 DO")
    a("        arPocket_Dose_kGy[iIdx] := 0.0;")
    a("        abPocket_Present[iIdx] := FALSE;")
    a("        abPocket_RinseOK[iIdx] := FALSE;")
    a("        abPocket_SterilePass[iIdx] := FALSE;")
    a("    END_FOR;")
    a("    FOR iIdx := 1 TO 50 DO")
    a("        arSPC_DoseBuf_kGy[iIdx] := 25.0;")
    a("        arSPC_LogRedBuf[iIdx] := 6.5;")
    a("    END_FOR;")
    a("    bInitDone := TRUE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part1()
    print(f"Part 1 length: {len(s):,} chars")
