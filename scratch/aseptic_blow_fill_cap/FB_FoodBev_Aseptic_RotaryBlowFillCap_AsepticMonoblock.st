FUNCTION_BLOCK FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock
(*
========================================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE - SYNTHETIC IEC 61131-3 DATASET ENGINE
  SYSTEM DESIGNATION: CPS-FOODBEV-ASEPTIC-BLOW-FILL-CAP-MONOBLOCK-54KBPH-V7
  DOMAIN ASSIGNMENT: Food & Beverage Processing (Rotary Stretch Blow-Fill-Cap Monoblock)
  TARGET ASSET: 54,000 Bottles/hour High-Speed Aseptic Rotary Stretch Blow-Fill-Cap Monoblock
                (Infrared Preform Heating Oven with Thermal Radiation Profiling, 24-Cavity Rotary High-Pressure 40 bar
                Stretch Blow Molding with Dynamic Air Recovery System ARS, Sterile Isolator Positive Pressure Barrier
                Cascade > 45 Pa, Non-Contact Electromagnetic Flowmeter Filling Carousel, 18-Head Rotary Capper with
                Magnetic Hysteresis Clutch Torque/Angle Supervision, and ISO 13849-1 Cat 4 PL e Safety Enclosure)
========================================================================================================================
  FIRST-PRINCIPLES CYBER-PHYSICAL SYSTEM ARCHITECTURE & RIGOROUS THERMO-FLUIDIC FORMULATIONS:
  1. CONTINUOUS ROTARY MONOBLOCK KINEMATICS & ELECTRONIC LINE SHAFTING (ELS):
     - Master production throughput: Omega_line = 54,000 bottles/hour = 900 bottles/minute = 15.0 bottles/second.
     - Master Virtual Electronic Cam Line Shaft Theta_master in [0.0, 360.0) deg synchronized via IEC 61131-3 motion kernel.
     - Pitch circle diameters (PCD) and gear ratio relationships:
       * Infeed Preform Singulation Starwheel: Z_infeed = 18 pockets, pitch P_infeed = 75.40 mm.
       * Infrared Preform Heating Oven: Continuous chain conveyor, N_mandrels = 192, spindle spin rotation 350 rpm.
       * Stretch Blow Molding Wheel: N_blow = 24 cavities, PCD_blow = 1,920.0 mm, angular velocity omega_blow = 3.9270 rad/s.
       * Sterile Transfer Starwheel 1 (Blow-to-Fill): Z_tr1 = 20 active neck-handling grippers with positive air seal.
       * Non-Contact Rotary Filling Carousel: N_fill = 48 aseptic valves, PCD_fill = 2,880.0 mm, omega_fill = 1.9635 rad/s.
       * Sterile Transfer Starwheel 2 (Fill-to-Cap): Z_tr2 = 16 active neck-handling grippers with nitrogen blanket.
       * Rotary Capping Carousel: N_cap = 18 magnetic hysteresis heads, PCD_cap = 1,080.0 mm, omega_cap = 5.2360 rad/s.
       * Discharge Conveyor Outfeed Starwheel: Z_outfeed = 16 pockets transferring to high-speed slat chain conveyor.
     - Deterministic multi-axis interpolation with electronic gearing and camming profiles (5th-order polynomial S-curves).
  
  2. INFRARED PREFORM HEATING OVEN WITH THERMAL RADIATION PROFILING:
     - 8 independent vertical heating zones equipped with short-wave infrared quartz halogen lamps (lambda_peak = 1.1 um).
     - Preform neck finish protected by actively cooled aluminum reflective shielding plates (T_neck < 45.0 deg C).
     - Stefan-Boltzmann non-linear thermal radiation flux model:
         q_rad_z = epsilon_preform * sigma_SB * (T_emitter_z^4 - T_surface_z^4) * F_view_z
       where sigma_SB = 5.670374e-8 W/(m^2*K^4), epsilon_preform = 0.92 (PET at infrared absorption bands),
       and F_view_z is the geometric view factor between quartz lamp parabolic reflectors and the rotating preform.
     - Preform body temperature distribution actively measured by high-speed non-contact multi-wavelength pyrometers:
       Target setpoint: T_preform_target = 115.0 deg C [108.0 .. 122.0 deg C] across longitudinal stretch orientation zones.
  
  3. 24-CAVITY ROTARY STRETCH BLOW MOLDING WITH DYNAMIC AIR RECOVERY SYSTEM (ARS):
     - Independent high-speed brushless servo stretch rod actuator per cavity with quartic trajectory:
         s_rod(t) = S_max * (10*(t/t_blow)^3 - 15*(t/t_blow)^4 + 6*(t/t_blow)^5), peak stretch velocity v_max = 2,200 mm/s.
     - Three-stage thermo-pneumatic blow molding pressure cycle:
       * Pre-Blow Phase (P1): 8.0 to 16.0 bar compressed air initiates axial stretching and radial bubble expansion.
       * Final Blow Phase (P2): 36.0 to 40.0 bar sterile dry compressed air forces PET into aluminum mold contours.
       * Air Recovery System (ARS Phase): 4-way dynamic valve network re-routes 40 bar exhaust gas:
         Stage 1: P2 -> Intermediate Air Recovery Header (recaptures 40 -> 16 bar for subsequent P1 pre-blow cycles).
         Stage 2: P2 -> Secondary Air Recovery Header (recaptures 16 -> 8 bar for general factory pneumatic utility).
         Stage 3: Residual exhaust depressurization to atmosphere via high-flow silencer exhausts.
       * Energy conservation efficiency: Recaptures up to 48.5% of total high-pressure compressed air mass.
  
  4. STERILE ISOLATOR POSITIVE PRESSURE BARRIER CASCADE (> 45 Pa CORE):
     - ISO 14644-1 Class 5 / EU GMP Grade A aseptic processing cleanroom isolator enclosure.
     - Cascaded differential pressure barrier control ensuring outward sterile air outflow:
       * Zone 1 (Aseptic Filling & Dosing Core): Delta_P_core > +45.0 Pa relative to external ambient.
       * Zone 2 (Transfer Starwheels & Capping Core): Delta_P_transfer > +30.0 Pa relative to external ambient.
       * Zone 3 (Preform Infeed & Bottle Discharge Tunnels): Delta_P_tunnel > +15.0 Pa relative to external ambient.
     - Recirculating laminar HEPA H14 filtration system providing unidirectional downflow velocity v_air = 0.45 m/s +/- 20%.
     - Automated Vaporized Hydrogen Peroxide (VHP) bio-decontamination cycle with Fo spore lethality tracking:
       * Gaseous H2O2 concentration maintained at 850 to 1,200 ppm during sterilizing hold phase.
       * Microbicidal reduction target: 6-log reduction of Geobacillus stearothermophilus endospores.
       * Aeration phase catalytic destruction purging residual H2O2 below occupational safety threshold (< 0.5 ppm).
  
  5. NON-CONTACT ELECTROMAGNETIC INDUCTIVE FLOWMETER FILLING CAROUSEL:
     - 48 high-precision aseptic dosing valves with sanitary magnetic-inductive flowmeters (Faraday's Law of Induction).
     - Non-contact filling: Zero mechanical contact between liquid dosing nozzle and bottle neck finish prevents cross-contamination.
     - Dynamic two-stage filling profile mitigating liquid splashing and foaming:
       * Phase A: High-velocity bulk fill (85.0% of total target volume at high flow rate 450 mL/s).
       * Phase B: Low-velocity trickle fill (remaining 15.0% volume at 85 mL/s) with anticipatory closing cutoff.
     - Dynamic fluid viscosity and temperature density compensation: rho_liq(T) = rho_0 * (1 - beta_T * (T - T_0)).
     - 'No Bottle - No Fill' optical sensor interlock prevents filling valve firing on vacant carousel positions.
  
  6. 18-HEAD ROTARY CAPPER WITH MAGNETIC HYSTERESIS CLUTCH TORQUE/ANGLE SUPERVISION:
     - Continuous non-contact permanent magnetic hysteresis clutches providing smooth, cogging-free torque limiting.
     - Target application torque: Capping torque setpoint T_cap = 2.30 Nm [1.80 .. 2.80 Nm].
     - Synchronous brushless rotary resolvers tracking capping chuck rotation angle Theta_cap and thread engagement pitch:
       * Minimum application rotation: Theta_min = 540.0 deg (1.5 turns to guarantee hermetic gasket compression).
       * Thread cross-threading detection: Monitors instantaneous torque ramp-up gradient dT_cap / dTheta.
       * High-speed optical sensor inspects cap seating height, tilt angle (< 1.2 deg), and tamper-evident band integrity.
  
  7. MATHEMATICAL RIGOR & FAULT TOLERANCE:
     - Discrete State-Space Model & Observer: 8 states, 6 control inputs, 6 measured outputs (Ts = 1.0 ms).
     - Receding-Horizon Model Predictive Control (MPC): Horizon N=8, quadratic cost, unrolled Projected Gradient Descent (PGD).
     - 2oo3 Triple Modular Redundancy (TMR): 4 sensor triads with median voting and bumpless degradation.
     - ANSI/ISA-TR88.00.02 (PackML) 17-state deterministic state machine.
     - ANSI/ISA-18.2 Process Alarm Management Engine across 24 prioritized alarms.
     - ISO 13849-1 Category 4 PL e dual-channel safety interlocks.
     - Rolling 50-batch Statistical Process Control (SPC) engine evaluating fill volume, capping torque, and P2 pressure.
*)

VAR_INPUT
    (* ==================== SYSTEM TIMING, CLOCKS & PLC INTERNALS ==================== *)
    rScanTime_ms                        : REAL := 1.0;               (* PLC deterministic cyclic execution task period [ms] *)
    bSysFirstScan                       : BOOL := FALSE;             (* Master PLC cold-start / first execution scan pulse *)
    bSystemClock1Hz                     : BOOL := FALSE;             (* 1.0 Hz diagnostic and slow-loop task clock pulse *)
    bSystemClock10Hz                    : BOOL := FALSE;             (* 10.0 Hz intermediate telemetry clock pulse *)
    bSystemClock100Hz                   : BOOL := FALSE;             (* 100.0 Hz high-speed motion synchronization pulse *)
    
    (* ==================== OMAC PackML SUPERVISORY & HMI COMMANDS ==================== *)
    iCmdUnitMode                        : INT := 1;                  (* PackML Unit Mode: 1=Production, 2=Maintenance, 3=Manual, 4=CIP_SIP, 5=VHP_Sterilize *)
    bCmdStart                           : BOOL := FALSE;             (* Operator supervisory Start command *)
    bCmdStop                            : BOOL := FALSE;             (* Operator supervisory Stop command *)
    bCmdHold                            : BOOL := FALSE;             (* Operator supervisory Hold command *)
    bCmdUnhold                          : BOOL := FALSE;             (* Operator supervisory Unhold command *)
    bCmdSuspend                         : BOOL := FALSE;             (* Line integration Suspend command (infeed/outfeed starvation) *)
    bCmdUnsuspend                       : BOOL := FALSE;             (* Line integration Unsuspend command (bottles restored) *)
    bCmdAbort                           : BOOL := FALSE;             (* Operator supervisory Abort command *)
    bCmdClear                           : BOOL := FALSE;             (* Operator supervisory Clear faults command *)
    bCmdReset                           : BOOL := FALSE;             (* Operator supervisory Reset command *)
    bCmdComplete                        : BOOL := FALSE;             (* Production batch run complete command *)
    bCmdAlarmAckAll                     : BOOL := FALSE;             (* ANSI/ISA-18.2 Global alarm acknowledge command *)
    bCmdAlarmShelveEn                   : BOOL := FALSE;             (* Operator alarm shelving authorization flag *)
    bCmdMPCEnable                       : BOOL := TRUE;              (* Receding-Horizon MPC closed-loop controller enable *)
    bCmdAirRecoveryEnable               : BOOL := TRUE;              (* Dynamic Air Recovery System (ARS) energy recycling enable *)
    bCmdVHPBioDeconStart                : BOOL := FALSE;             (* Initiate automated VHP isolator bio-decontamination *)
    bCmdVHPBioDeconAbort                : BOOL := FALSE;             (* Abort active VHP isolator bio-decontamination *)
    bCmdResetSPCBuffers                 : BOOL := FALSE;             (* Flush and re-initialize rolling 50-batch SPC buffers *)
    bCmdManualJog                       : BOOL := FALSE;             (* Monoblock Safe Limited Speed (SLS) jog request *)
    bCmdSterileBarrierOverride          : BOOL := FALSE;             (* Maintenance cleanroom isolator barrier override key *)
    
    (* ==================== PRODUCTION RECIPE & PROCESS SETPOINTS ==================== *)
    rSpLineSpeed_bph                    : REAL := 54000.0;           (* Master nominal monoblock line speed [bph] *)
    rSpBottlePitch_mm                   : REAL := 188.496;           (* Carousel center-to-center pocket pitch distance [mm] *)
    rSpBottleHeight_mm                  : REAL := 225.0;             (* Nominal finished container height [mm] *)
    rSpPreformNeckFinish_mm             : REAL := 28.0;              (* Preform neck diameter thread specification [mm] *)
    rSpPreformTemp_degC                 : REAL := 115.0;             (* Target preform body heating temperature setpoint [deg C] *)
    rSpPreformTempTol_degC              : REAL := 3.5;               (* Allowable preform temperature tolerance (+/-) [deg C] *)
    rSpP1PreBlowPress_bar               : REAL := 12.0;              (* Pre-blow pneumatic pressure setpoint P1 [bar] *)
    rSpP2FinalBlowPress_bar             : REAL := 38.5;              (* Final high-pressure blow molding setpoint P2 [bar] *)
    rSpP2BlowDwell_ms                   : REAL := 140.0;             (* Final high-pressure mold cooling dwell time [ms] *)
    rSpStretchSpeed_mms                 : REAL := 1800.0;            (* Servo stretch rod peak linear velocity [mm/s] *)
    rSpStretchStroke_mm                 : REAL := 215.0;             (* Servo stretch rod full extension stroke length [mm] *)
    rSpAirRecoveryPress_bar             : REAL := 15.5;              (* Air Recovery System intermediate receiver target [bar] *)
    rSpIsolatorDiffPress_Pa             : REAL := 48.0;              (* Class A sterile core positive differential pressure [Pa] *)
    rSpIsolatorAirVelocity_mps          : REAL := 0.45;              (* HEPA H14 unidirectional downflow laminar velocity [m/s] *)
    rSpFillVolume_mL                    : REAL := 500.0;             (* Target bottle liquid dosing net volume [mL] *)
    rSpFillTolerance_mL                 : REAL := 2.5;               (* Acceptance volumetric dosing tolerance (+/-) [mL] *)
    rSpCoarseFillRate_pct               : REAL := 85.0;              (* High-speed bulk filling phase volume target [%] *)
    rSpFineFillRate_pct                 : REAL := 15.0;              (* Low-speed laminar trickle filling phase volume target [%] *)
    rSpProductTankPress_bar             : REAL := 2.40;              (* Aseptic liquid product dosing manifold pressure [bar] *)
    rSpProductTankTemp_degC             : REAL := 4.5;               (* Cold-fill product beverage temperature [deg C] *)
    rSpCapperTorqueTarget_Nm            : REAL := 2.30;              (* Magnetic hysteresis chuck target application torque [Nm] *)
    rSpCapperTorqueMin_Nm               : REAL := 1.80;              (* Minimum allowable hermetic seal torque threshold [Nm] *)
    rSpCapperTorqueMax_Nm               : REAL := 2.80;              (* Maximum allowable cap thread stripping torque threshold [Nm] *)
    rSpCapperAngleTarget_deg            : REAL := 620.0;             (* Nominal chuck tightening rotation angle [deg] *)
    rSpCapperAngleTol_deg               : REAL := 45.0;              (* Allowable rotation angle tolerance (+/-) [deg] *)
    rSpCapperPitchTarget_mm             : REAL := 3.20;              (* Nominal cap vertical thread engagement pitch descent [mm] *)
    rSpCapperPitchTol_mm                : REAL := 0.40;              (* Allowable thread pitch engagement tolerance (+/-) [mm] *)
    rSpVHPConcentration_ppm             : REAL := 950.0;             (* Gaseous hydrogen peroxide bio-decontamination setpoint [ppm] *)
    rSpVHPHoldTime_s                    : REAL := 1200.0;            (* VHP sterilizing phase minimum dwell hold time [s] *)
    rSpVHPAerationLimit_ppm             : REAL := 0.50;              (* Safe personnel entry residual H2O2 concentration limit [ppm] *)
    
    (* ==================== TMR TRIAD 1: P2 FINAL BLOW PRESSURE (40 bar) [bar] ==================== *)
    rP2BlowPress_ChA_bar                : REAL := 38.5;              (* P2 blow pressure piezoelectric transmitter Ch A [bar] *)
    rP2BlowPress_ChB_bar                : REAL := 38.5;              (* P2 blow pressure piezoelectric transmitter Ch B [bar] *)
    rP2BlowPress_ChC_bar                : REAL := 38.5;              (* P2 blow pressure piezoelectric transmitter Ch C [bar] *)
    bP2BlowPress_OkA                    : BOOL := TRUE;              (* Health status transmitter Ch A [BOOL] *)
    bP2BlowPress_OkB                    : BOOL := TRUE;              (* Health status transmitter Ch B [BOOL] *)
    bP2BlowPress_OkC                    : BOOL := TRUE;              (* Health status transmitter Ch C [BOOL] *)
    
    (* ==================== TMR TRIAD 2: STERILE ISOLATOR DIFFERENTIAL PRESSURE (>45 Pa) [Pa] ==================== *)
    rIsolatorPress_ChA_Pa               : REAL := 48.0;              (* Isolator differential pressure transmitter Ch A [Pa] *)
    rIsolatorPress_ChB_Pa               : REAL := 48.0;              (* Isolator differential pressure transmitter Ch B [Pa] *)
    rIsolatorPress_ChC_Pa               : REAL := 48.0;              (* Isolator differential pressure transmitter Ch C [Pa] *)
    bIsolatorPress_OkA                  : BOOL := TRUE;              (* Health status transmitter Ch A [BOOL] *)
    bIsolatorPress_OkB                  : BOOL := TRUE;              (* Health status transmitter Ch B [BOOL] *)
    bIsolatorPress_OkC                  : BOOL := TRUE;              (* Health status transmitter Ch C [BOOL] *)
    
    (* ==================== TMR TRIAD 3: PREFORM HEATING PYROMETER TEMPERATURE [deg C] ==================== *)
    rPreformTemp_ChA_degC               : REAL := 115.0;             (* Non-contact infrared pyrometer Ch A [deg C] *)
    rPreformTemp_ChB_degC               : REAL := 115.0;             (* Non-contact infrared pyrometer Ch B [deg C] *)
    rPreformTemp_ChC_degC               : REAL := 115.0;             (* Non-contact infrared pyrometer Ch C [deg C] *)
    bPreformTemp_OkA                    : BOOL := TRUE;              (* Health status pyrometer Ch A [BOOL] *)
    bPreformTemp_OkB                    : BOOL := TRUE;              (* Health status pyrometer Ch B [BOOL] *)
    bPreformTemp_OkC                    : BOOL := TRUE;              (* Health status pyrometer Ch C [BOOL] *)
    
    (* ==================== TMR TRIAD 4: PRODUCT DOSING MANIFOLD PRESSURE [bar] ==================== *)
    rProductPress_ChA_bar               : REAL := 2.40;              (* Sanitary aseptic pressure sensor Ch A [bar] *)
    rProductPress_ChB_bar               : REAL := 2.40;              (* Sanitary aseptic pressure sensor Ch B [bar] *)
    rProductPress_ChC_bar               : REAL := 2.40;              (* Sanitary aseptic pressure sensor Ch C [bar] *)
    bProductPress_OkA                   : BOOL := TRUE;              (* Health status pressure transmitter Ch A [BOOL] *)
    bProductPress_OkB                   : BOOL := TRUE;              (* Health status pressure transmitter Ch B [BOOL] *)
    bProductPress_OkC                   : BOOL := TRUE;              (* Health status pressure transmitter Ch C [BOOL] *)
    
    (* ==================== SUBSYSTEM ENCODERS & PHYSICAL FEEDBACK ==================== *)
    rMasterVirtualAngle_deg             : REAL := 0.0;               (* Master virtual electronic line shaft position [deg] *)
    rMasterVirtualSpeed_rpm             : REAL := 15.0;              (* Master virtual electronic line shaft speed [rpm] *)
    rOvenChainPosition_mm               : REAL := 0.0;               (* Infrared oven transport chain linear position [mm] *)
    rBlowCarouselAngle_deg              : REAL := 0.0;               (* Blow molder carousel absolute rotary encoder [deg] *)
    rFillCarouselAngle_deg              : REAL := 0.0;               (* Filling carousel absolute rotary encoder [deg] *)
    rCapperCarouselAngle_deg            : REAL := 0.0;               (* Capper carousel absolute rotary encoder [deg] *)
    rInfeedBottlePresence_Pct           : REAL := 100.0;             (* Preform infeed track optical fullness sensor [%] *)
    rOutfeedBottleBacklog_Pct           : REAL := 0.0;               (* Finished bottle discharge conveyor backlog sensor [%] *)
    rAirRecoveryTankPress_bar           : REAL := 15.5;              (* Air Recovery System intermediate accumulator pressure [bar] *)
    rHighPressSupply_bar                : REAL := 41.5;              (* Plant main 40-bar high-pressure supply line [bar] *)
    rPneumaticServiceAir_bar            : REAL := 6.5;               (* Plant main 6-bar pneumatic pilot service supply [bar] *)
    rHEPAFilterDP_Pa                    : REAL := 115.0;             (* Cleanroom isolator HEPA H14 differential loading [Pa] *)
    rVHPCapResidual_ppm                 : REAL := 0.05;              (* Residual gaseous H2O2 concentration detector [ppm] *)
    
    (* ==================== ISO 13849-1 CATEGORY 4 / PL e SAFETY DUAL-CHANNEL INPUTS ==================== *)
    bSafetyEStop_ChA                    : BOOL := TRUE;              (* Master Emergency Stop pushbuttons channel A [BOOL] *)
    bSafetyEStop_ChB                    : BOOL := TRUE;              (* Master Emergency Stop pushbuttons channel B [BOOL] *)
    bSafetyGate_ChA                     : BOOL := TRUE;              (* Isolator safety enclosure interlock switches channel A [BOOL] *)
    bSafetyGate_ChB                     : BOOL := TRUE;              (* Isolator safety enclosure interlock switches channel B [BOOL] *)
    bSafetyCurtainInfeed_OSSD1          : BOOL := TRUE;              (* Infeed preform tunnel safety light curtain OSSD 1 [BOOL] *)
    bSafetyCurtainInfeed_OSSD2          : BOOL := TRUE;              (* Infeed preform tunnel safety light curtain OSSD 2 [BOOL] *)
    bSafetyCurtainOutfeed_OSSD1         : BOOL := TRUE;              (* Discharge bottle tunnel safety light curtain OSSD 1 [BOOL] *)
    bSafetyCurtainOutfeed_OSSD2         : BOOL := TRUE;              (* Discharge bottle tunnel safety light curtain OSSD 2 [BOOL] *)
    bSafetyDumpValveFb_ChA              : BOOL := TRUE;              (* 40-bar pneumatic safety dump valve spool feedback Ch A [BOOL] *)
    bSafetyDumpValveFb_ChB              : BOOL := TRUE;              (* 40-bar pneumatic safety dump valve spool feedback Ch B [BOOL] *)
    bSafetyResetButton                  : BOOL := FALSE;             (* Master dual-channel safety circuit manual reset button [BOOL] *)
END_VAR

VAR_OUTPUT
    (* ==================== SYSTEM MASTER STATUS & OMAC PackML STATE ==================== *)
    nPackMLStateCurrent                 : DINT := 1;                 (* Current active PackML state numeric code (1..17) *)
    sPackMLStateNameCurrent             : STRING(32) := 'STOPPED';   (* Current active PackML state descriptive name *)
    bUnitExecuting                      : BOOL := FALSE;             (* Monoblock fully in continuous automatic production [BOOL] *)
    bUnitSuspended                      : BOOL := FALSE;             (* Monoblock paused due to infeed starvation / outfeed backlog [BOOL] *)
    bUnitFaulted                        : BOOL := FALSE;             (* Monoblock locked in safe aborted or stopped state [BOOL] *)
    bSafetyCircuitHealthy               : BOOL := FALSE;             (* ISO 13849-1 Cat 4 safety dual-channel loop healthy [BOOL] *)
    bSterileBarrierIntact               : BOOL := FALSE;             (* Cleanroom isolator positive pressure barrier verified [BOOL] *)
    rActualLineSpeed_bph                : REAL := 0.0;               (* Measured instantaneous production line speed [bph] *)
    
    (* ==================== ACTUATOR CONTROL & MOTION COMMAND OUTPUTS ==================== *)
    rInfraredLampPower_pct              : REAL := 0.0;               (* Infrared oven thyristor bank master heating power [%] *)
    rServoStretchSpeed_mms              : REAL := 0.0;               (* Servo stretch rod commanded linear speed [mm/s] *)
    bCmdP1PreBlowValve                  : BOOL := FALSE;             (* Master pre-blow valve trigger pilot signal [BOOL] *)
    bCmdP2FinalBlowValve                : BOOL := FALSE;             (* Master high-pressure 40-bar final blow valve pilot [BOOL] *)
    bCmdAirRecoveryValve                : BOOL := FALSE;             (* Master Air Recovery System recycling valve pilot [BOOL] *)
    bCmdExhaustVentValve                : BOOL := FALSE;             (* Master mold depressurization exhaust valve pilot [BOOL] *)
    rAirRecoveryRecycled_L              : REAL := 0.0;               (* Dynamic Air Recovery instantaneous recycled air [L/min] *)
    rIsolatorFanVFD_pct                 : REAL := 0.0;               (* Cleanroom isolator HEPA air supply blower VFD speed [%] *)
    rProductDosingValveLift_pct         : REAL := 0.0;               (* Electromagnetic filling master valve lift position [%] *)
    rCapperHeadTorqueCmd_Nm             : REAL := 2.30;              (* Commanded magnetic hysteresis clutch slip torque [Nm] *)
    bMainTurretDriveEnable              : BOOL := FALSE;             (* Master synchronous servo turret motion drive enable [BOOL] *)
    rMainTurretSpeed_rpm                : REAL := 0.0;               (* Commanded master turret rotary velocity [rpm] *)
    bRejectBlowBottle                   : BOOL := FALSE;             (* In-line blow molding defect pneumatic reject gate [BOOL] *)
    bRejectFillBottle                   : BOOL := FALSE;             (* In-line volumetric filling defect reject gate [BOOL] *)
    bRejectCappedBottle                 : BOOL := FALSE;             (* In-line capping torque/tilt defect reject gate [BOOL] *)
    
    (* ==================== PROCESS TELEMETRY & VOTED MEASUREMENTS ==================== *)
    rVotedP2BlowPress_bar               : REAL := 38.5;              (* 2oo3 voted final blow molding pressure [bar] *)
    rVotedIsolatorPress_Pa              : REAL := 48.0;              (* 2oo3 voted cleanroom isolator differential pressure [Pa] *)
    rVotedPreformTemp_degC              : REAL := 115.0;             (* 2oo3 voted preform heating body temperature [deg C] *)
    rVotedProductPress_bar              : REAL := 2.40;              (* 2oo3 voted liquid product dosing manifold pressure [bar] *)
    
    (* ==================== STATISTICAL PROCESS CONTROL (SPC) METRICS ==================== *)
    rMeanFillVolume_mL                  : REAL := 500.0;             (* Rolling 50-bottle arithmetic sample mean fill volume [mL] *)
    rStdDevFillVolume_mL                : REAL := 0.65;              (* Rolling 50-bottle sample standard deviation fill volume [mL] *)
    rCpkFillVolume                      : REAL := 1.67;              (* Rolling 50-bottle process capability index Cpk fill volume [-] *)
    rMeanCappingTorque_Nm               : REAL := 2.30;              (* Rolling 50-bottle arithmetic sample mean capping torque [Nm] *)
    rStdDevCappingTorque_Nm             : REAL := 0.08;              (* Rolling 50-bottle sample standard deviation capping torque [Nm] *)
    rCpkCappingTorque                   : REAL := 1.72;              (* Rolling 50-bottle process capability index Cpk capping torque [-] *)
    rMeanP2BlowPress_bar                : REAL := 38.5;              (* Rolling 50-bottle arithmetic sample mean P2 pressure [bar] *)
    rStdDevP2BlowPress_bar              : REAL := 0.18;              (* Rolling 50-bottle sample standard deviation P2 pressure [bar] *)
    rCpkP2BlowPress                     : REAL := 1.85;              (* Rolling 50-bottle process capability index Cpk P2 pressure [-] *)
    
    (* ==================== ALARM SUMMARY, PRODUCTION TOTALS & OEE ==================== *)
    bCriticalAlarmActive                : BOOL := FALSE;             (* Priority 1 / Emergency critical alarm trip active [BOOL] *)
    bWarningAlarmActive                 : BOOL := FALSE;             (* Priority 2 / Warning process alarm trip active [BOOL] *)
    dwActiveAlarms_01                   : DWORD := 16#00000000;      (* ANSI/ISA-18.2 Bit-packed alarm register 1 (Alarms 01..16) *)
    dwActiveAlarms_02                   : DWORD := 16#00000000;      (* ANSI/ISA-18.2 Bit-packed alarm register 2 (Alarms 17..24) *)
    dwMonoblockStatus_01                : DWORD := 16#00000000;      (* Monoblock subsystem operational status register 1 *)
    dwMonoblockStatus_02                : DWORD := 16#00000000;      (* Monoblock subsystem operational status register 2 *)
    dwSafetyStatusWord                  : DWORD := 16#00000000;      (* ISO 13849-1 Dual-channel safety diagnostics status register *)
    nTotalBottlesProduced               : DINT := 0;                 (* Grand cumulative count of good bottles produced [cnt] *)
    nTotalBottlesRejected               : DINT := 0;                 (* Grand cumulative count of defective bottles rejected [cnt] *)
    rMonoblockOEE_pct                   : REAL := 92.5;              (* Calculated Overall Equipment Effectiveness [%] *)
END_VAR

VAR
    (* ==================== 8x8 DISCRETE STATE-SPACE MATRICES & OBSERVER ==================== *)
    (* x1: Preform Temp [deg C], x2: Cavity Pressure [bar], x3: Stretch Rod Speed [mm/s], x4: Air Recovery Tank [bar], *)
    (* x5: Isolator Pressure [Pa], x6: Dosing Manifold Pressure [bar], x7: Dosing Velocity [m/s], x8: Capping Torque [Nm] *)
    A_mat                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8, Ts=1.0ms) *)
    B_mat                               : ARRAY[1..8, 1..6] OF REAL; (* Discrete control input coupling matrix B (8x6) *)
    C_mat                               : ARRAY[1..6, 1..8] OF REAL; (* Discrete measurement output mapping matrix C (6x8) *)
    D_mat                               : ARRAY[1..6, 1..6] OF REAL; (* Discrete direct feedthrough matrix D (6x6) *)
    L_obs                               : ARRAY[1..8, 1..6] OF REAL; (* Luenberger state estimator gain matrix L (8x6) *)
    x_state                             : ARRAY[1..8] OF REAL;       (* True estimated physical state vector x_hat[k] *)
    x_pred                              : ARRAY[1..8] OF REAL;       (* One-step priori predicted state vector x_hat[k+1|k] *)
    y_est                               : ARRAY[1..6] OF REAL;       (* Estimated measurement vector y_hat[k] = C*x + D*u *)
    y_meas                              : ARRAY[1..6] OF REAL;       (* Voted physical sensor measurement vector y[k] *)
    obs_err                             : ARRAY[1..6] OF REAL;       (* Innovation estimation error vector e[k] = y - y_hat *)
    u_ctrl                              : ARRAY[1..6] OF REAL;       (* Closed-loop control input vector u[k] *)
    bObsInitialized                     : BOOL := FALSE;             (* State-space matrix initialization flag *)
    
    (* ==================== UNROLLED RECEDING-HORIZON MPC REGISTERS (N=8) ==================== *)
    Q_cost                              : ARRAY[1..8] OF REAL;       (* State tracking error quadratic penalty diagonal weights *)
    R_cost                              : ARRAY[1..6] OF REAL;       (* Control actuator effort quadratic penalty diagonal weights *)
    P_term                              : ARRAY[1..8] OF REAL;       (* Terminal state penalty diagonal weights *)
    x_traj                              : ARRAY[0..8, 1..8] OF REAL; (* Unrolled state trajectory across horizon N=8 *)
    u_traj                              : ARRAY[0..7, 1..6] OF REAL; (* Unrolled control input trajectory across horizon N=8 *)
    lambda_costate                      : ARRAY[0..8, 1..8] OF REAL; (* Unrolled backward adjoint costate vectors *)
    grad_u                              : ARRAY[0..7, 1..6] OF REAL; (* Evaluated gradient of quadratic cost function J *)
    x_ref                               : ARRAY[1..8] OF REAL;       (* Target setpoint reference vector for states *)
    u_min                               : ARRAY[1..6] OF REAL;       (* Hard physical lower saturation limits on actuators *)
    u_max                               : ARRAY[1..6] OF REAL;       (* Hard physical upper saturation limits on actuators *)
    du_max                              : ARRAY[1..6] OF REAL;       (* Actuator maximum allowable slew rate per scan [units/ms] *)
    rMPCGradStep                        : REAL := 0.0450;            (* Projected gradient descent step size alpha *)
    
    (* ==================== 2oo3 TMR REDUNDANCY SENSOR VOTING STRUCTURES ==================== *)
    (* Triad 1: P2BlowPress [bar] *)
    rTMR_P2BlowPress_Tol                  : REAL := 0.60;              (* Discrepancy threshold [bar] *)
    rTMR_P2BlowPress_TimerAB_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch B [ms] *)
    rTMR_P2BlowPress_TimerBC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch B vs Ch C [ms] *)
    rTMR_P2BlowPress_TimerAC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch C [ms] *)
    bTMR_P2BlowPress_FltA                 : BOOL := FALSE;             (* Channel A persistent discrepancy / range fault *)
    bTMR_P2BlowPress_FltB                 : BOOL := FALSE;             (* Channel B persistent discrepancy / range fault *)
    bTMR_P2BlowPress_FltC                 : BOOL := FALSE;             (* Channel C persistent discrepancy / range fault *)
    bTMR_P2BlowPress_Degraded             : BOOL := FALSE;             (* Operating in degraded 1oo2 mode *)
    bTMR_P2BlowPress_Tripped              : BOOL := FALSE;             (* Safe fallback tripped (2 or more channels failed) *)
    rTMR_P2BlowPress_Voted                : REAL := 0.0;               (* Instantaneous voted median value [bar] *)
    rTMR_P2BlowPress_Filtered             : REAL := 0.0;               (* First-order low-pass filtered voted value [bar] *)

    (* Triad 2: IsolatorPress [Pa] *)
    rTMR_IsolatorPress_Tol                  : REAL := 3.00;              (* Discrepancy threshold [Pa] *)
    rTMR_IsolatorPress_TimerAB_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch B [ms] *)
    rTMR_IsolatorPress_TimerBC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch B vs Ch C [ms] *)
    rTMR_IsolatorPress_TimerAC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch C [ms] *)
    bTMR_IsolatorPress_FltA                 : BOOL := FALSE;             (* Channel A persistent discrepancy / range fault *)
    bTMR_IsolatorPress_FltB                 : BOOL := FALSE;             (* Channel B persistent discrepancy / range fault *)
    bTMR_IsolatorPress_FltC                 : BOOL := FALSE;             (* Channel C persistent discrepancy / range fault *)
    bTMR_IsolatorPress_Degraded             : BOOL := FALSE;             (* Operating in degraded 1oo2 mode *)
    bTMR_IsolatorPress_Tripped              : BOOL := FALSE;             (* Safe fallback tripped (2 or more channels failed) *)
    rTMR_IsolatorPress_Voted                : REAL := 0.0;               (* Instantaneous voted median value [Pa] *)
    rTMR_IsolatorPress_Filtered             : REAL := 0.0;               (* First-order low-pass filtered voted value [Pa] *)

    (* Triad 3: PreformTemp [degC] *)
    rTMR_PreformTemp_Tol                  : REAL := 3.00;              (* Discrepancy threshold [degC] *)
    rTMR_PreformTemp_TimerAB_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch B [ms] *)
    rTMR_PreformTemp_TimerBC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch B vs Ch C [ms] *)
    rTMR_PreformTemp_TimerAC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch C [ms] *)
    bTMR_PreformTemp_FltA                 : BOOL := FALSE;             (* Channel A persistent discrepancy / range fault *)
    bTMR_PreformTemp_FltB                 : BOOL := FALSE;             (* Channel B persistent discrepancy / range fault *)
    bTMR_PreformTemp_FltC                 : BOOL := FALSE;             (* Channel C persistent discrepancy / range fault *)
    bTMR_PreformTemp_Degraded             : BOOL := FALSE;             (* Operating in degraded 1oo2 mode *)
    bTMR_PreformTemp_Tripped              : BOOL := FALSE;             (* Safe fallback tripped (2 or more channels failed) *)
    rTMR_PreformTemp_Voted                : REAL := 0.0;               (* Instantaneous voted median value [degC] *)
    rTMR_PreformTemp_Filtered             : REAL := 0.0;               (* First-order low-pass filtered voted value [degC] *)

    (* Triad 4: ProductPress [bar] *)
    rTMR_ProductPress_Tol                  : REAL := 0.15;              (* Discrepancy threshold [bar] *)
    rTMR_ProductPress_TimerAB_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch B [ms] *)
    rTMR_ProductPress_TimerBC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch B vs Ch C [ms] *)
    rTMR_ProductPress_TimerAC_ms           : REAL := 0.0;               (* Persistent discrepancy timer Ch A vs Ch C [ms] *)
    bTMR_ProductPress_FltA                 : BOOL := FALSE;             (* Channel A persistent discrepancy / range fault *)
    bTMR_ProductPress_FltB                 : BOOL := FALSE;             (* Channel B persistent discrepancy / range fault *)
    bTMR_ProductPress_FltC                 : BOOL := FALSE;             (* Channel C persistent discrepancy / range fault *)
    bTMR_ProductPress_Degraded             : BOOL := FALSE;             (* Operating in degraded 1oo2 mode *)
    bTMR_ProductPress_Tripped              : BOOL := FALSE;             (* Safe fallback tripped (2 or more channels failed) *)
    rTMR_ProductPress_Voted                : REAL := 0.0;               (* Instantaneous voted median value [bar] *)
    rTMR_ProductPress_Filtered             : REAL := 0.0;               (* First-order low-pass filtered voted value [bar] *)

    (* ==================== 24-CAVITY ROTARY STRETCH BLOW MOLDER TRACKING ==================== *)
    aCavity_State                       : ARRAY[1..24] OF DINT;      (* Cavity sequence state: 0=Idle, 1=Stretch, 2=P1, 3=P2, 4=ARS, 5=Exhaust *)
    aCavity_AngleOffset_deg             : ARRAY[1..24] OF REAL;      (* Mechanical angular offset on blow wheel [deg] *)
    aCavity_StretchPos_mm               : ARRAY[1..24] OF REAL;      (* Servo stretch rod instantaneous position [mm] *)
    aCavity_P1Press_bar                 : ARRAY[1..24] OF REAL;      (* Cavity measured P1 pre-blow pressure [bar] *)
    aCavity_P2Press_bar                 : ARRAY[1..24] OF REAL;      (* Cavity measured P2 final blow pressure [bar] *)
    aCavity_DwellTimer_ms               : ARRAY[1..24] OF REAL;      (* Active phase dwell elapsed timer [ms] *)
    aCavity_BottleFormedOK              : ARRAY[1..24] OF BOOL;      (* Cavity successful container formation flag [BOOL] *)
    aCavity_AirRecycled_L               : ARRAY[1..24] OF REAL;      (* Cavity volume of high-pressure air recycled [L] *)
    aCavity_P1ValveCmd                  : ARRAY[1..24] OF BOOL;      (* Cavity pre-blow pilot valve solenoid command [BOOL] *)
    aCavity_P2ValveCmd                  : ARRAY[1..24] OF BOOL;      (* Cavity final blow pilot valve solenoid command [BOOL] *)
    aCavity_ARSValveCmd                 : ARRAY[1..24] OF BOOL;      (* Cavity air recovery recycling valve command [BOOL] *)
    aCavity_ExhaustValveCmd             : ARRAY[1..24] OF BOOL;      (* Cavity exhaust vent valve command [BOOL] *)
    
    (* ==================== 48-VALVE ELECTROMAGNETIC FILLING CAROUSEL TRACKING ==================== *)
    aValve_State                        : ARRAY[1..48] OF DINT;      (* Valve state: 0=Idle, 1=Tare, 2=CoarseFill, 3=FineFill, 4=Cutoff, 5=Done *)
    aValve_AngleOffset_deg              : ARRAY[1..48] OF REAL;      (* Valve mechanical angular offset on carousel [deg] *)
    aValve_DosedVolume_mL               : ARRAY[1..48] OF REAL;      (* Instantaneous volume delivered by flowmeter [mL] *)
    aValve_FlowRate_mLs                 : ARRAY[1..48] OF REAL;      (* Instantaneous measured fluid flow rate [mL/s] *)
    aValve_FillTimer_ms                 : ARRAY[1..48] OF REAL;      (* Total active liquid dosing duration timer [ms] *)
    aValve_BottlePresent                : ARRAY[1..48] OF BOOL;      (* Pocket optical 'No Bottle - No Fill' interlock [BOOL] *)
    aValve_FillComplete                 : ARRAY[1..48] OF BOOL;      (* Volumetric dosing complete handshaking flag [BOOL] *)
    aValve_RejectFlag                   : ARRAY[1..48] OF BOOL;      (* Filling tolerance breach rejection flag [BOOL] *)
    aValve_CmdSolHigh                   : ARRAY[1..48] OF BOOL;      (* Coarse high-flow pilot diaphragm solenoid command [BOOL] *)
    aValve_CmdSolLow                    : ARRAY[1..48] OF BOOL;      (* Fine low-flow pilot diaphragm solenoid command [BOOL] *)
    
    (* ==================== 18-HEAD ROTARY CAPPER CAROUSEL TRACKING ==================== *)
    aCapper_State                       : ARRAY[1..18] OF DINT;      (* Head state: 0=Idle, 1=PickCap, 2=EngageThread, 3=TorqueRamp, 4=Inspect *)
    aCapper_AngleOffset_deg             : ARRAY[1..18] OF REAL;      (* Mechanical angular offset on capper wheel [deg] *)
    aCapper_ActualTorque_Nm             : ARRAY[1..18] OF REAL;      (* Measured peak application tightening torque [Nm] *)
    aCapper_RotationAngle_deg           : ARRAY[1..18] OF REAL;      (* Chuck spindle applied rotational displacement [deg] *)
    aCapper_PitchDescent_mm             : ARRAY[1..18] OF REAL;      (* Linear downward thread engagement descent [mm] *)
    aCapper_CapAppliedOK                : ARRAY[1..18] OF BOOL;      (* Hermetic closure successfully verified [BOOL] *)
    aCapper_HighTorqueFault             : ARRAY[1..18] OF BOOL;      (* Stripped thread or cross-threading fault [BOOL] *)
    aCapper_LooseCapFault               : ARRAY[1..18] OF BOOL;      (* Under-torqued or missing cap fault [BOOL] *)
    aCapper_ChuckEngageCmd              : ARRAY[1..18] OF BOOL;      (* Chuck pneumatic descent / collet grip command [BOOL] *)
    
    (* ==================== 17-STAGE OMAC PackML FINITE STATE MACHINE REGISTERS ==================== *)
    nPackMLStatePrevious                : DINT := 1;                 (* Previous PackML state before transition *)
    bStateEntryOneShot                  : BOOL := FALSE;             (* Edge flag executed once upon state entry *)
    tStateDwellTimer_s                  : REAL := 0.0;               (* Dwell timer inside current PackML state [s] *)
    tVHPPhaseTimer_s                    : REAL := 0.0;               (* Active VHP decontamination phase timer [s] *)
    nVHPPhaseCurrent                    : DINT := 0;                 (* VHP Phase: 0=Idle, 1=Condition, 2=Gassing, 3=Sterilize, 4=Aeration *)
    rCumulativeFo_min                   : REAL := 0.0;               (* Cumulative equivalent microbial thermal/chemical lethality [min] *)
    
    (* ==================== ANSI/ISA-18.2 MULTI-TIER ALARM REGISTERS (24 ALARMS) ==================== *)
    bAlarm_01_TripLatched                : BOOL := FALSE;             (* Alarm 01 persistent trip latch [BOOL] *)
    bAlarm_01_Unack                      : BOOL := FALSE;             (* Alarm 01 unacknowledged operator flag [BOOL] *)
    rAlarm_01_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 01 on-delay debounce timer [ms] *)
    nAlarm_01_TripCounter                : DINT := 0;                 (* Alarm 01 historical activation counter [-] *)
    bAlarm_02_TripLatched                : BOOL := FALSE;             (* Alarm 02 persistent trip latch [BOOL] *)
    bAlarm_02_Unack                      : BOOL := FALSE;             (* Alarm 02 unacknowledged operator flag [BOOL] *)
    rAlarm_02_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 02 on-delay debounce timer [ms] *)
    nAlarm_02_TripCounter                : DINT := 0;                 (* Alarm 02 historical activation counter [-] *)
    bAlarm_03_TripLatched                : BOOL := FALSE;             (* Alarm 03 persistent trip latch [BOOL] *)
    bAlarm_03_Unack                      : BOOL := FALSE;             (* Alarm 03 unacknowledged operator flag [BOOL] *)
    rAlarm_03_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 03 on-delay debounce timer [ms] *)
    nAlarm_03_TripCounter                : DINT := 0;                 (* Alarm 03 historical activation counter [-] *)
    bAlarm_04_TripLatched                : BOOL := FALSE;             (* Alarm 04 persistent trip latch [BOOL] *)
    bAlarm_04_Unack                      : BOOL := FALSE;             (* Alarm 04 unacknowledged operator flag [BOOL] *)
    rAlarm_04_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 04 on-delay debounce timer [ms] *)
    nAlarm_04_TripCounter                : DINT := 0;                 (* Alarm 04 historical activation counter [-] *)
    bAlarm_05_TripLatched                : BOOL := FALSE;             (* Alarm 05 persistent trip latch [BOOL] *)
    bAlarm_05_Unack                      : BOOL := FALSE;             (* Alarm 05 unacknowledged operator flag [BOOL] *)
    rAlarm_05_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 05 on-delay debounce timer [ms] *)
    nAlarm_05_TripCounter                : DINT := 0;                 (* Alarm 05 historical activation counter [-] *)
    bAlarm_06_TripLatched                : BOOL := FALSE;             (* Alarm 06 persistent trip latch [BOOL] *)
    bAlarm_06_Unack                      : BOOL := FALSE;             (* Alarm 06 unacknowledged operator flag [BOOL] *)
    rAlarm_06_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 06 on-delay debounce timer [ms] *)
    nAlarm_06_TripCounter                : DINT := 0;                 (* Alarm 06 historical activation counter [-] *)
    bAlarm_07_TripLatched                : BOOL := FALSE;             (* Alarm 07 persistent trip latch [BOOL] *)
    bAlarm_07_Unack                      : BOOL := FALSE;             (* Alarm 07 unacknowledged operator flag [BOOL] *)
    rAlarm_07_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 07 on-delay debounce timer [ms] *)
    nAlarm_07_TripCounter                : DINT := 0;                 (* Alarm 07 historical activation counter [-] *)
    bAlarm_08_TripLatched                : BOOL := FALSE;             (* Alarm 08 persistent trip latch [BOOL] *)
    bAlarm_08_Unack                      : BOOL := FALSE;             (* Alarm 08 unacknowledged operator flag [BOOL] *)
    rAlarm_08_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 08 on-delay debounce timer [ms] *)
    nAlarm_08_TripCounter                : DINT := 0;                 (* Alarm 08 historical activation counter [-] *)
    bAlarm_09_TripLatched                : BOOL := FALSE;             (* Alarm 09 persistent trip latch [BOOL] *)
    bAlarm_09_Unack                      : BOOL := FALSE;             (* Alarm 09 unacknowledged operator flag [BOOL] *)
    rAlarm_09_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 09 on-delay debounce timer [ms] *)
    nAlarm_09_TripCounter                : DINT := 0;                 (* Alarm 09 historical activation counter [-] *)
    bAlarm_10_TripLatched                : BOOL := FALSE;             (* Alarm 10 persistent trip latch [BOOL] *)
    bAlarm_10_Unack                      : BOOL := FALSE;             (* Alarm 10 unacknowledged operator flag [BOOL] *)
    rAlarm_10_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 10 on-delay debounce timer [ms] *)
    nAlarm_10_TripCounter                : DINT := 0;                 (* Alarm 10 historical activation counter [-] *)
    bAlarm_11_TripLatched                : BOOL := FALSE;             (* Alarm 11 persistent trip latch [BOOL] *)
    bAlarm_11_Unack                      : BOOL := FALSE;             (* Alarm 11 unacknowledged operator flag [BOOL] *)
    rAlarm_11_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 11 on-delay debounce timer [ms] *)
    nAlarm_11_TripCounter                : DINT := 0;                 (* Alarm 11 historical activation counter [-] *)
    bAlarm_12_TripLatched                : BOOL := FALSE;             (* Alarm 12 persistent trip latch [BOOL] *)
    bAlarm_12_Unack                      : BOOL := FALSE;             (* Alarm 12 unacknowledged operator flag [BOOL] *)
    rAlarm_12_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 12 on-delay debounce timer [ms] *)
    nAlarm_12_TripCounter                : DINT := 0;                 (* Alarm 12 historical activation counter [-] *)
    bAlarm_13_TripLatched                : BOOL := FALSE;             (* Alarm 13 persistent trip latch [BOOL] *)
    bAlarm_13_Unack                      : BOOL := FALSE;             (* Alarm 13 unacknowledged operator flag [BOOL] *)
    rAlarm_13_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 13 on-delay debounce timer [ms] *)
    nAlarm_13_TripCounter                : DINT := 0;                 (* Alarm 13 historical activation counter [-] *)
    bAlarm_14_TripLatched                : BOOL := FALSE;             (* Alarm 14 persistent trip latch [BOOL] *)
    bAlarm_14_Unack                      : BOOL := FALSE;             (* Alarm 14 unacknowledged operator flag [BOOL] *)
    rAlarm_14_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 14 on-delay debounce timer [ms] *)
    nAlarm_14_TripCounter                : DINT := 0;                 (* Alarm 14 historical activation counter [-] *)
    bAlarm_15_TripLatched                : BOOL := FALSE;             (* Alarm 15 persistent trip latch [BOOL] *)
    bAlarm_15_Unack                      : BOOL := FALSE;             (* Alarm 15 unacknowledged operator flag [BOOL] *)
    rAlarm_15_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 15 on-delay debounce timer [ms] *)
    nAlarm_15_TripCounter                : DINT := 0;                 (* Alarm 15 historical activation counter [-] *)
    bAlarm_16_TripLatched                : BOOL := FALSE;             (* Alarm 16 persistent trip latch [BOOL] *)
    bAlarm_16_Unack                      : BOOL := FALSE;             (* Alarm 16 unacknowledged operator flag [BOOL] *)
    rAlarm_16_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 16 on-delay debounce timer [ms] *)
    nAlarm_16_TripCounter                : DINT := 0;                 (* Alarm 16 historical activation counter [-] *)
    bAlarm_17_TripLatched                : BOOL := FALSE;             (* Alarm 17 persistent trip latch [BOOL] *)
    bAlarm_17_Unack                      : BOOL := FALSE;             (* Alarm 17 unacknowledged operator flag [BOOL] *)
    rAlarm_17_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 17 on-delay debounce timer [ms] *)
    nAlarm_17_TripCounter                : DINT := 0;                 (* Alarm 17 historical activation counter [-] *)
    bAlarm_18_TripLatched                : BOOL := FALSE;             (* Alarm 18 persistent trip latch [BOOL] *)
    bAlarm_18_Unack                      : BOOL := FALSE;             (* Alarm 18 unacknowledged operator flag [BOOL] *)
    rAlarm_18_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 18 on-delay debounce timer [ms] *)
    nAlarm_18_TripCounter                : DINT := 0;                 (* Alarm 18 historical activation counter [-] *)
    bAlarm_19_TripLatched                : BOOL := FALSE;             (* Alarm 19 persistent trip latch [BOOL] *)
    bAlarm_19_Unack                      : BOOL := FALSE;             (* Alarm 19 unacknowledged operator flag [BOOL] *)
    rAlarm_19_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 19 on-delay debounce timer [ms] *)
    nAlarm_19_TripCounter                : DINT := 0;                 (* Alarm 19 historical activation counter [-] *)
    bAlarm_20_TripLatched                : BOOL := FALSE;             (* Alarm 20 persistent trip latch [BOOL] *)
    bAlarm_20_Unack                      : BOOL := FALSE;             (* Alarm 20 unacknowledged operator flag [BOOL] *)
    rAlarm_20_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 20 on-delay debounce timer [ms] *)
    nAlarm_20_TripCounter                : DINT := 0;                 (* Alarm 20 historical activation counter [-] *)
    bAlarm_21_TripLatched                : BOOL := FALSE;             (* Alarm 21 persistent trip latch [BOOL] *)
    bAlarm_21_Unack                      : BOOL := FALSE;             (* Alarm 21 unacknowledged operator flag [BOOL] *)
    rAlarm_21_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 21 on-delay debounce timer [ms] *)
    nAlarm_21_TripCounter                : DINT := 0;                 (* Alarm 21 historical activation counter [-] *)
    bAlarm_22_TripLatched                : BOOL := FALSE;             (* Alarm 22 persistent trip latch [BOOL] *)
    bAlarm_22_Unack                      : BOOL := FALSE;             (* Alarm 22 unacknowledged operator flag [BOOL] *)
    rAlarm_22_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 22 on-delay debounce timer [ms] *)
    nAlarm_22_TripCounter                : DINT := 0;                 (* Alarm 22 historical activation counter [-] *)
    bAlarm_23_TripLatched                : BOOL := FALSE;             (* Alarm 23 persistent trip latch [BOOL] *)
    bAlarm_23_Unack                      : BOOL := FALSE;             (* Alarm 23 unacknowledged operator flag [BOOL] *)
    rAlarm_23_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 23 on-delay debounce timer [ms] *)
    nAlarm_23_TripCounter                : DINT := 0;                 (* Alarm 23 historical activation counter [-] *)
    bAlarm_24_TripLatched                : BOOL := FALSE;             (* Alarm 24 persistent trip latch [BOOL] *)
    bAlarm_24_Unack                      : BOOL := FALSE;             (* Alarm 24 unacknowledged operator flag [BOOL] *)
    rAlarm_24_DebounceTimer_ms           : REAL := 0.0;               (* Alarm 24 on-delay debounce timer [ms] *)
    nAlarm_24_TripCounter                : DINT := 0;                 (* Alarm 24 historical activation counter [-] *)
    
    (* ==================== ISO 13849-1 CATEGORY 4 / PL e SAFETY REGISTERS ==================== *)
    rSafetyEStopDiscrepancy_ms          : REAL := 0.0;               (* Dual-channel E-Stop discrepancy timer [ms] *)
    rSafetyGateDiscrepancy_ms           : REAL := 0.0;               (* Dual-channel isolator door discrepancy timer [ms] *)
    rSafetyInfeedCurtainDisc_ms         : REAL := 0.0;               (* Infeed light curtain OSSD discrepancy timer [ms] *)
    rSafetyOutfeedCurtainDisc_ms        : REAL := 0.0;               (* Outfeed light curtain OSSD discrepancy timer [ms] *)
    rSafetyDumpValveDisc_ms             : REAL := 0.0;               (* 40-bar dump valve spool feedback timer [ms] *)
    bSafetyCircuitArmed                 : BOOL := FALSE;             (* Master dual-channel safety circuit armed [BOOL] *)
    bSafetyResetPrevScan                : BOOL := FALSE;             (* Previous scan reset button state for edge detect *)
    
    (* ==================== STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-BATCH BUFFERS ==================== *)
    aSPC_FillVolumeBuffer               : ARRAY[1..50] OF REAL;      (* Rolling circular FIFO buffer for liquid fill volume [mL] *)
    aSPC_CappingTorqueBuffer            : ARRAY[1..50] OF REAL;      (* Rolling circular FIFO buffer for capping torque [Nm] *)
    aSPC_P2BlowPressBuffer              : ARRAY[1..50] OF REAL;      (* Rolling circular FIFO buffer for P2 blow pressure [bar] *)
    nSPC_BufferPointer                  : DINT := 1;                 (* Active circular write pointer index (1..50) *)
    nSPC_PopulatedSamples               : DINT := 0;                 (* Count of recorded valid samples (0..50) *)
    bSPC_BufferFilled                   : BOOL := FALSE;             (* Buffer saturated flag (>= 50 samples) *)
    
    (* ==================== SCRATCHPAD & INTERMEDIATE MATH REGISTERS ==================== *)
    i_idx                               : DINT := 1;                 (* Primary loop counter *)
    j_idx                               : DINT := 1;                 (* Secondary loop counter *)
    k_idx                               : DINT := 1;                 (* Tertiary loop counter *)
    rTempSum                            : REAL := 0.0;               (* Temporary floating point accumulator *)
    rTempSumSquares                     : REAL := 0.0;               (* Sum of squared deviations accumulator *)
    rTempDiff                           : REAL := 0.0;               (* Temporary deviation difference *)
    rNewtonSqrt                         : REAL := 0.0;               (* Newton-Raphson square root estimate *)
    rDeltaAngle_deg                     : REAL := 0.0;               (* Kinematic delta angle evaluation [deg] *)
    rVirtualMasterPrev_deg              : REAL := 0.0;               (* Previous scan master virtual angle [deg] *)
    rInstantLineSpeed_bph               : REAL := 0.0;               (* Computed instantaneous line speed [bph] *)
    rOvenZone8Power_pct                 : REAL := 0.0;               (* Infrared oven vertical zone power [%] *)
    rAirDensity_kgm3                    : REAL := 1.204;             (* Cleanroom air density [kg/m3] *)
    rCleanroomDeltaP_Filter             : REAL := 0.0;               (* Filtered isolator barrier overpressure [Pa] *)
END_VAR

(* ======================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH BUMPLESS DEGRADATION & FILTERING        *)
(* ======================================================================================================================== *)
(* Evaluates 4 safety-critical process triads:                                                                               *)
(*   1. P2 Final Blow Pressure (40 bar) [bar]                                                                               *)
(*   2. Sterile Isolator Differential Barrier Overpressure (>45 Pa) [Pa]                                                    *)
(*   3. Preform Heating Body Pyrometer Temperature [deg C]                                                                   *)
(*   4. Product Dosing Manifold Liquid Pressure [bar]                                                                       *)
(* Architecture: Hardware range plausibility, pairwise discrepancy timing, drift isolation, analytical median-of-3,        *)
(* bumpless degradation to 1oo2 dual-channel averaging, fail-safe latching, and discrete low-pass digital filtering.       *)
(* ======================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 1: High-Pressure P2 Final Blow Pressure Triad [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR_P2BlowPress_Tol := 0.6000; (* Discrepancy allowable delta threshold [bar] *)

(* 1.1 Hardware Transmitter Health & Physical Plausibility Gating [0.00 .. 50.00 bar] *)
IF (NOT bP2BlowPress_OkA) OR (rP2BlowPress_ChA_bar < 0.0000) OR (rP2BlowPress_ChA_bar > 50.0000) THEN
    bTMR_P2BlowPress_FltA := TRUE;
ELSE
    bTMR_P2BlowPress_FltA := FALSE;
END_IF;

IF (NOT bP2BlowPress_OkB) OR (rP2BlowPress_ChB_bar < 0.0000) OR (rP2BlowPress_ChB_bar > 50.0000) THEN
    bTMR_P2BlowPress_FltB := TRUE;
ELSE
    bTMR_P2BlowPress_FltB := FALSE;
END_IF;

IF (NOT bP2BlowPress_OkC) OR (rP2BlowPress_ChC_bar < 0.0000) OR (rP2BlowPress_ChC_bar > 50.0000) THEN
    bTMR_P2BlowPress_FltC := TRUE;
ELSE
    bTMR_P2BlowPress_FltC := FALSE;
END_IF;

(* 1.2 Pairwise Discrepancy Integrators (AB, BC, AC) with 25.0 ms Persistence *)
IF (NOT bTMR_P2BlowPress_FltA) AND (NOT bTMR_P2BlowPress_FltB) THEN
    IF ABS(rP2BlowPress_ChA_bar - rP2BlowPress_ChB_bar) > rTMR_P2BlowPress_Tol THEN
        rTMR_P2BlowPress_TimerAB_ms := rTMR_P2BlowPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_P2BlowPress_TimerAB_ms > 0.0 THEN
            rTMR_P2BlowPress_TimerAB_ms := MAX(0.0, rTMR_P2BlowPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_P2BlowPress_TimerAB_ms := 25.0;
END_IF;

IF (NOT bTMR_P2BlowPress_FltB) AND (NOT bTMR_P2BlowPress_FltC) THEN
    IF ABS(rP2BlowPress_ChB_bar - rP2BlowPress_ChC_bar) > rTMR_P2BlowPress_Tol THEN
        rTMR_P2BlowPress_TimerBC_ms := rTMR_P2BlowPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_P2BlowPress_TimerBC_ms > 0.0 THEN
            rTMR_P2BlowPress_TimerBC_ms := MAX(0.0, rTMR_P2BlowPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_P2BlowPress_TimerBC_ms := 25.0;
END_IF;

IF (NOT bTMR_P2BlowPress_FltA) AND (NOT bTMR_P2BlowPress_FltC) THEN
    IF ABS(rP2BlowPress_ChA_bar - rP2BlowPress_ChC_bar) > rTMR_P2BlowPress_Tol THEN
        rTMR_P2BlowPress_TimerAC_ms := rTMR_P2BlowPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_P2BlowPress_TimerAC_ms > 0.0 THEN
            rTMR_P2BlowPress_TimerAC_ms := MAX(0.0, rTMR_P2BlowPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_P2BlowPress_TimerAC_ms := 25.0;
END_IF;

(* 1.3 Asymmetric Sensor Drift Fault Isolation *)
IF (rTMR_P2BlowPress_TimerAB_ms >= 25.0) AND (rTMR_P2BlowPress_TimerAC_ms >= 25.0) AND (rTMR_P2BlowPress_TimerBC_ms < 25.0) THEN
    bTMR_P2BlowPress_FltA := TRUE; (* Channel A deviated from consensus B & C *)
ELSIF (rTMR_P2BlowPress_TimerAB_ms >= 25.0) AND (rTMR_P2BlowPress_TimerBC_ms >= 25.0) AND (rTMR_P2BlowPress_TimerAC_ms < 25.0) THEN
    bTMR_P2BlowPress_FltB := TRUE; (* Channel B deviated from consensus A & C *)
ELSIF (rTMR_P2BlowPress_TimerAC_ms >= 25.0) AND (rTMR_P2BlowPress_TimerBC_ms >= 25.0) AND (rTMR_P2BlowPress_TimerAB_ms < 25.0) THEN
    bTMR_P2BlowPress_FltC := TRUE; (* Channel C deviated from consensus A & B *)
END_IF;

(* 1.4 Analytical Median-of-3 Selection & Bumpless Degradation *)
IF (NOT bTMR_P2BlowPress_FltA) AND (NOT bTMR_P2BlowPress_FltB) AND (NOT bTMR_P2BlowPress_FltC) THEN
    (* All 3 channels online and healthy: evaluate median *)
    bTMR_P2BlowPress_Degraded := FALSE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    IF ((rP2BlowPress_ChA_bar >= rP2BlowPress_ChB_bar) AND (rP2BlowPress_ChA_bar <= rP2BlowPress_ChC_bar)) OR ((rP2BlowPress_ChA_bar >= rP2BlowPress_ChC_bar) AND (rP2BlowPress_ChA_bar <= rP2BlowPress_ChB_bar)) THEN
        rTMR_P2BlowPress_Voted := rP2BlowPress_ChA_bar;
    ELSIF ((rP2BlowPress_ChB_bar >= rP2BlowPress_ChA_bar) AND (rP2BlowPress_ChB_bar <= rP2BlowPress_ChC_bar)) OR ((rP2BlowPress_ChB_bar >= rP2BlowPress_ChC_bar) AND (rP2BlowPress_ChB_bar <= rP2BlowPress_ChA_bar)) THEN
        rTMR_P2BlowPress_Voted := rP2BlowPress_ChB_bar;
    ELSE
        rTMR_P2BlowPress_Voted := rP2BlowPress_ChC_bar;
    END_IF;
ELSIF (NOT bTMR_P2BlowPress_FltA) AND (NOT bTMR_P2BlowPress_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 dual-channel mean of A and B *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    rTMR_P2BlowPress_Voted := 0.5 * (rP2BlowPress_ChA_bar + rP2BlowPress_ChB_bar);
ELSIF (NOT bTMR_P2BlowPress_FltB) AND (NOT bTMR_P2BlowPress_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 dual-channel mean of B and C *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    rTMR_P2BlowPress_Voted := 0.5 * (rP2BlowPress_ChB_bar + rP2BlowPress_ChC_bar);
ELSIF (NOT bTMR_P2BlowPress_FltA) AND (NOT bTMR_P2BlowPress_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 dual-channel mean of A and C *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    rTMR_P2BlowPress_Voted := 0.5 * (rP2BlowPress_ChA_bar + rP2BlowPress_ChC_bar);
ELSIF (NOT bTMR_P2BlowPress_FltA) THEN
    (* Only Channel A healthy: 1oo1 single-channel fallback with warning *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    rTMR_P2BlowPress_Voted := rP2BlowPress_ChA_bar;
ELSIF (NOT bTMR_P2BlowPress_FltB) THEN
    (* Only Channel B healthy: 1oo1 single-channel fallback with warning *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    rTMR_P2BlowPress_Voted := rP2BlowPress_ChB_bar;
ELSIF (NOT bTMR_P2BlowPress_FltC) THEN
    (* Only Channel C healthy: 1oo1 single-channel fallback with warning *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := FALSE;
    rTMR_P2BlowPress_Voted := rP2BlowPress_ChC_bar;
ELSE
    (* All 3 channels failed: Complete loss of sensor triad, trip to safe state *)
    bTMR_P2BlowPress_Degraded := TRUE;
    bTMR_P2BlowPress_Tripped  := TRUE;
    rTMR_P2BlowPress_Voted := 0.0000;
END_IF;

(* 1.5 Bumpless First-Order Digital Low-Pass Filtering & Output Assignment *)
IF bSysFirstScan THEN
    rTMR_P2BlowPress_Filtered := rTMR_P2BlowPress_Voted;
ELSE
    rTMR_P2BlowPress_Filtered := rTMR_P2BlowPress_Filtered + (0.1500 * (rTMR_P2BlowPress_Voted - rTMR_P2BlowPress_Filtered));
END_IF;
rVotedP2BlowPress_bar := rTMR_P2BlowPress_Filtered;

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 2: Sterile Isolator Positive Pressure Barrier Cascade Triad [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR_IsolatorPress_Tol := 3.0000; (* Discrepancy allowable delta threshold [Pa] *)

(* 1.1 Hardware Transmitter Health & Physical Plausibility Gating [-10.00 .. 100.00 Pa] *)
IF (NOT bIsolatorPress_OkA) OR (rIsolatorPress_ChA_Pa < -10.0000) OR (rIsolatorPress_ChA_Pa > 100.0000) THEN
    bTMR_IsolatorPress_FltA := TRUE;
ELSE
    bTMR_IsolatorPress_FltA := FALSE;
END_IF;

IF (NOT bIsolatorPress_OkB) OR (rIsolatorPress_ChB_Pa < -10.0000) OR (rIsolatorPress_ChB_Pa > 100.0000) THEN
    bTMR_IsolatorPress_FltB := TRUE;
ELSE
    bTMR_IsolatorPress_FltB := FALSE;
END_IF;

IF (NOT bIsolatorPress_OkC) OR (rIsolatorPress_ChC_Pa < -10.0000) OR (rIsolatorPress_ChC_Pa > 100.0000) THEN
    bTMR_IsolatorPress_FltC := TRUE;
ELSE
    bTMR_IsolatorPress_FltC := FALSE;
END_IF;

(* 1.2 Pairwise Discrepancy Integrators (AB, BC, AC) with 40.0 ms Persistence *)
IF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltB) THEN
    IF ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChB_Pa) > rTMR_IsolatorPress_Tol THEN
        rTMR_IsolatorPress_TimerAB_ms := rTMR_IsolatorPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_IsolatorPress_TimerAB_ms > 0.0 THEN
            rTMR_IsolatorPress_TimerAB_ms := MAX(0.0, rTMR_IsolatorPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_IsolatorPress_TimerAB_ms := 40.0;
END_IF;

IF (NOT bTMR_IsolatorPress_FltB) AND (NOT bTMR_IsolatorPress_FltC) THEN
    IF ABS(rIsolatorPress_ChB_Pa - rIsolatorPress_ChC_Pa) > rTMR_IsolatorPress_Tol THEN
        rTMR_IsolatorPress_TimerBC_ms := rTMR_IsolatorPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_IsolatorPress_TimerBC_ms > 0.0 THEN
            rTMR_IsolatorPress_TimerBC_ms := MAX(0.0, rTMR_IsolatorPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_IsolatorPress_TimerBC_ms := 40.0;
END_IF;

IF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltC) THEN
    IF ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChC_Pa) > rTMR_IsolatorPress_Tol THEN
        rTMR_IsolatorPress_TimerAC_ms := rTMR_IsolatorPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_IsolatorPress_TimerAC_ms > 0.0 THEN
            rTMR_IsolatorPress_TimerAC_ms := MAX(0.0, rTMR_IsolatorPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_IsolatorPress_TimerAC_ms := 40.0;
END_IF;

(* 1.3 Asymmetric Sensor Drift Fault Isolation *)
IF (rTMR_IsolatorPress_TimerAB_ms >= 40.0) AND (rTMR_IsolatorPress_TimerAC_ms >= 40.0) AND (rTMR_IsolatorPress_TimerBC_ms < 40.0) THEN
    bTMR_IsolatorPress_FltA := TRUE; (* Channel A deviated from consensus B & C *)
ELSIF (rTMR_IsolatorPress_TimerAB_ms >= 40.0) AND (rTMR_IsolatorPress_TimerBC_ms >= 40.0) AND (rTMR_IsolatorPress_TimerAC_ms < 40.0) THEN
    bTMR_IsolatorPress_FltB := TRUE; (* Channel B deviated from consensus A & C *)
ELSIF (rTMR_IsolatorPress_TimerAC_ms >= 40.0) AND (rTMR_IsolatorPress_TimerBC_ms >= 40.0) AND (rTMR_IsolatorPress_TimerAB_ms < 40.0) THEN
    bTMR_IsolatorPress_FltC := TRUE; (* Channel C deviated from consensus A & B *)
END_IF;

(* 1.4 Analytical Median-of-3 Selection & Bumpless Degradation *)
IF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltB) AND (NOT bTMR_IsolatorPress_FltC) THEN
    (* All 3 channels online and healthy: evaluate median *)
    bTMR_IsolatorPress_Degraded := FALSE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    IF ((rIsolatorPress_ChA_Pa >= rIsolatorPress_ChB_Pa) AND (rIsolatorPress_ChA_Pa <= rIsolatorPress_ChC_Pa)) OR ((rIsolatorPress_ChA_Pa >= rIsolatorPress_ChC_Pa) AND (rIsolatorPress_ChA_Pa <= rIsolatorPress_ChB_Pa)) THEN
        rTMR_IsolatorPress_Voted := rIsolatorPress_ChA_Pa;
    ELSIF ((rIsolatorPress_ChB_Pa >= rIsolatorPress_ChA_Pa) AND (rIsolatorPress_ChB_Pa <= rIsolatorPress_ChC_Pa)) OR ((rIsolatorPress_ChB_Pa >= rIsolatorPress_ChC_Pa) AND (rIsolatorPress_ChB_Pa <= rIsolatorPress_ChA_Pa)) THEN
        rTMR_IsolatorPress_Voted := rIsolatorPress_ChB_Pa;
    ELSE
        rTMR_IsolatorPress_Voted := rIsolatorPress_ChC_Pa;
    END_IF;
ELSIF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 dual-channel mean of A and B *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := 0.5 * (rIsolatorPress_ChA_Pa + rIsolatorPress_ChB_Pa);
ELSIF (NOT bTMR_IsolatorPress_FltB) AND (NOT bTMR_IsolatorPress_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 dual-channel mean of B and C *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := 0.5 * (rIsolatorPress_ChB_Pa + rIsolatorPress_ChC_Pa);
ELSIF (NOT bTMR_IsolatorPress_FltA) AND (NOT bTMR_IsolatorPress_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 dual-channel mean of A and C *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := 0.5 * (rIsolatorPress_ChA_Pa + rIsolatorPress_ChC_Pa);
ELSIF (NOT bTMR_IsolatorPress_FltA) THEN
    (* Only Channel A healthy: 1oo1 single-channel fallback with warning *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := rIsolatorPress_ChA_Pa;
ELSIF (NOT bTMR_IsolatorPress_FltB) THEN
    (* Only Channel B healthy: 1oo1 single-channel fallback with warning *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := rIsolatorPress_ChB_Pa;
ELSIF (NOT bTMR_IsolatorPress_FltC) THEN
    (* Only Channel C healthy: 1oo1 single-channel fallback with warning *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := FALSE;
    rTMR_IsolatorPress_Voted := rIsolatorPress_ChC_Pa;
ELSE
    (* All 3 channels failed: Complete loss of sensor triad, trip to safe state *)
    bTMR_IsolatorPress_Degraded := TRUE;
    bTMR_IsolatorPress_Tripped  := TRUE;
    rTMR_IsolatorPress_Voted := 0.0000;
END_IF;

(* 1.5 Bumpless First-Order Digital Low-Pass Filtering & Output Assignment *)
IF bSysFirstScan THEN
    rTMR_IsolatorPress_Filtered := rTMR_IsolatorPress_Voted;
ELSE
    rTMR_IsolatorPress_Filtered := rTMR_IsolatorPress_Filtered + (0.1500 * (rTMR_IsolatorPress_Voted - rTMR_IsolatorPress_Filtered));
END_IF;
rVotedIsolatorPress_Pa := rTMR_IsolatorPress_Filtered;

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 3: Infrared Preform Heating Body Temperature Pyrometer Triad [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR_PreformTemp_Tol := 3.0000; (* Discrepancy allowable delta threshold [deg C] *)

(* 1.1 Hardware Transmitter Health & Physical Plausibility Gating [20.00 .. 160.00 deg C] *)
IF (NOT bPreformTemp_OkA) OR (rPreformTemp_ChA_degC < 20.0000) OR (rPreformTemp_ChA_degC > 160.0000) THEN
    bTMR_PreformTemp_FltA := TRUE;
ELSE
    bTMR_PreformTemp_FltA := FALSE;
END_IF;

IF (NOT bPreformTemp_OkB) OR (rPreformTemp_ChB_degC < 20.0000) OR (rPreformTemp_ChB_degC > 160.0000) THEN
    bTMR_PreformTemp_FltB := TRUE;
ELSE
    bTMR_PreformTemp_FltB := FALSE;
END_IF;

IF (NOT bPreformTemp_OkC) OR (rPreformTemp_ChC_degC < 20.0000) OR (rPreformTemp_ChC_degC > 160.0000) THEN
    bTMR_PreformTemp_FltC := TRUE;
ELSE
    bTMR_PreformTemp_FltC := FALSE;
END_IF;

(* 1.2 Pairwise Discrepancy Integrators (AB, BC, AC) with 30.0 ms Persistence *)
IF (NOT bTMR_PreformTemp_FltA) AND (NOT bTMR_PreformTemp_FltB) THEN
    IF ABS(rPreformTemp_ChA_degC - rPreformTemp_ChB_degC) > rTMR_PreformTemp_Tol THEN
        rTMR_PreformTemp_TimerAB_ms := rTMR_PreformTemp_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_PreformTemp_TimerAB_ms > 0.0 THEN
            rTMR_PreformTemp_TimerAB_ms := MAX(0.0, rTMR_PreformTemp_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_PreformTemp_TimerAB_ms := 30.0;
END_IF;

IF (NOT bTMR_PreformTemp_FltB) AND (NOT bTMR_PreformTemp_FltC) THEN
    IF ABS(rPreformTemp_ChB_degC - rPreformTemp_ChC_degC) > rTMR_PreformTemp_Tol THEN
        rTMR_PreformTemp_TimerBC_ms := rTMR_PreformTemp_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_PreformTemp_TimerBC_ms > 0.0 THEN
            rTMR_PreformTemp_TimerBC_ms := MAX(0.0, rTMR_PreformTemp_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_PreformTemp_TimerBC_ms := 30.0;
END_IF;

IF (NOT bTMR_PreformTemp_FltA) AND (NOT bTMR_PreformTemp_FltC) THEN
    IF ABS(rPreformTemp_ChA_degC - rPreformTemp_ChC_degC) > rTMR_PreformTemp_Tol THEN
        rTMR_PreformTemp_TimerAC_ms := rTMR_PreformTemp_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_PreformTemp_TimerAC_ms > 0.0 THEN
            rTMR_PreformTemp_TimerAC_ms := MAX(0.0, rTMR_PreformTemp_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_PreformTemp_TimerAC_ms := 30.0;
END_IF;

(* 1.3 Asymmetric Sensor Drift Fault Isolation *)
IF (rTMR_PreformTemp_TimerAB_ms >= 30.0) AND (rTMR_PreformTemp_TimerAC_ms >= 30.0) AND (rTMR_PreformTemp_TimerBC_ms < 30.0) THEN
    bTMR_PreformTemp_FltA := TRUE; (* Channel A deviated from consensus B & C *)
ELSIF (rTMR_PreformTemp_TimerAB_ms >= 30.0) AND (rTMR_PreformTemp_TimerBC_ms >= 30.0) AND (rTMR_PreformTemp_TimerAC_ms < 30.0) THEN
    bTMR_PreformTemp_FltB := TRUE; (* Channel B deviated from consensus A & C *)
ELSIF (rTMR_PreformTemp_TimerAC_ms >= 30.0) AND (rTMR_PreformTemp_TimerBC_ms >= 30.0) AND (rTMR_PreformTemp_TimerAB_ms < 30.0) THEN
    bTMR_PreformTemp_FltC := TRUE; (* Channel C deviated from consensus A & B *)
END_IF;

(* 1.4 Analytical Median-of-3 Selection & Bumpless Degradation *)
IF (NOT bTMR_PreformTemp_FltA) AND (NOT bTMR_PreformTemp_FltB) AND (NOT bTMR_PreformTemp_FltC) THEN
    (* All 3 channels online and healthy: evaluate median *)
    bTMR_PreformTemp_Degraded := FALSE;
    bTMR_PreformTemp_Tripped  := FALSE;
    IF ((rPreformTemp_ChA_degC >= rPreformTemp_ChB_degC) AND (rPreformTemp_ChA_degC <= rPreformTemp_ChC_degC)) OR ((rPreformTemp_ChA_degC >= rPreformTemp_ChC_degC) AND (rPreformTemp_ChA_degC <= rPreformTemp_ChB_degC)) THEN
        rTMR_PreformTemp_Voted := rPreformTemp_ChA_degC;
    ELSIF ((rPreformTemp_ChB_degC >= rPreformTemp_ChA_degC) AND (rPreformTemp_ChB_degC <= rPreformTemp_ChC_degC)) OR ((rPreformTemp_ChB_degC >= rPreformTemp_ChC_degC) AND (rPreformTemp_ChB_degC <= rPreformTemp_ChA_degC)) THEN
        rTMR_PreformTemp_Voted := rPreformTemp_ChB_degC;
    ELSE
        rTMR_PreformTemp_Voted := rPreformTemp_ChC_degC;
    END_IF;
ELSIF (NOT bTMR_PreformTemp_FltA) AND (NOT bTMR_PreformTemp_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 dual-channel mean of A and B *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := FALSE;
    rTMR_PreformTemp_Voted := 0.5 * (rPreformTemp_ChA_degC + rPreformTemp_ChB_degC);
ELSIF (NOT bTMR_PreformTemp_FltB) AND (NOT bTMR_PreformTemp_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 dual-channel mean of B and C *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := FALSE;
    rTMR_PreformTemp_Voted := 0.5 * (rPreformTemp_ChB_degC + rPreformTemp_ChC_degC);
ELSIF (NOT bTMR_PreformTemp_FltA) AND (NOT bTMR_PreformTemp_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 dual-channel mean of A and C *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := FALSE;
    rTMR_PreformTemp_Voted := 0.5 * (rPreformTemp_ChA_degC + rPreformTemp_ChC_degC);
ELSIF (NOT bTMR_PreformTemp_FltA) THEN
    (* Only Channel A healthy: 1oo1 single-channel fallback with warning *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := FALSE;
    rTMR_PreformTemp_Voted := rPreformTemp_ChA_degC;
ELSIF (NOT bTMR_PreformTemp_FltB) THEN
    (* Only Channel B healthy: 1oo1 single-channel fallback with warning *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := FALSE;
    rTMR_PreformTemp_Voted := rPreformTemp_ChB_degC;
ELSIF (NOT bTMR_PreformTemp_FltC) THEN
    (* Only Channel C healthy: 1oo1 single-channel fallback with warning *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := FALSE;
    rTMR_PreformTemp_Voted := rPreformTemp_ChC_degC;
ELSE
    (* All 3 channels failed: Complete loss of sensor triad, trip to safe state *)
    bTMR_PreformTemp_Degraded := TRUE;
    bTMR_PreformTemp_Tripped  := TRUE;
    rTMR_PreformTemp_Voted := 20.0000;
END_IF;

(* 1.5 Bumpless First-Order Digital Low-Pass Filtering & Output Assignment *)
IF bSysFirstScan THEN
    rTMR_PreformTemp_Filtered := rTMR_PreformTemp_Voted;
ELSE
    rTMR_PreformTemp_Filtered := rTMR_PreformTemp_Filtered + (0.1500 * (rTMR_PreformTemp_Voted - rTMR_PreformTemp_Filtered));
END_IF;
rVotedPreformTemp_degC := rTMR_PreformTemp_Filtered;

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 4: Liquid Product Aseptic Dosing Manifold Pressure Triad [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
rTMR_ProductPress_Tol := 0.1500; (* Discrepancy allowable delta threshold [bar] *)

(* 1.1 Hardware Transmitter Health & Physical Plausibility Gating [0.00 .. 8.00 bar] *)
IF (NOT bProductPress_OkA) OR (rProductPress_ChA_bar < 0.0000) OR (rProductPress_ChA_bar > 8.0000) THEN
    bTMR_ProductPress_FltA := TRUE;
ELSE
    bTMR_ProductPress_FltA := FALSE;
END_IF;

IF (NOT bProductPress_OkB) OR (rProductPress_ChB_bar < 0.0000) OR (rProductPress_ChB_bar > 8.0000) THEN
    bTMR_ProductPress_FltB := TRUE;
ELSE
    bTMR_ProductPress_FltB := FALSE;
END_IF;

IF (NOT bProductPress_OkC) OR (rProductPress_ChC_bar < 0.0000) OR (rProductPress_ChC_bar > 8.0000) THEN
    bTMR_ProductPress_FltC := TRUE;
ELSE
    bTMR_ProductPress_FltC := FALSE;
END_IF;

(* 1.2 Pairwise Discrepancy Integrators (AB, BC, AC) with 20.0 ms Persistence *)
IF (NOT bTMR_ProductPress_FltA) AND (NOT bTMR_ProductPress_FltB) THEN
    IF ABS(rProductPress_ChA_bar - rProductPress_ChB_bar) > rTMR_ProductPress_Tol THEN
        rTMR_ProductPress_TimerAB_ms := rTMR_ProductPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_ProductPress_TimerAB_ms > 0.0 THEN
            rTMR_ProductPress_TimerAB_ms := MAX(0.0, rTMR_ProductPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_ProductPress_TimerAB_ms := 20.0;
END_IF;

IF (NOT bTMR_ProductPress_FltB) AND (NOT bTMR_ProductPress_FltC) THEN
    IF ABS(rProductPress_ChB_bar - rProductPress_ChC_bar) > rTMR_ProductPress_Tol THEN
        rTMR_ProductPress_TimerBC_ms := rTMR_ProductPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_ProductPress_TimerBC_ms > 0.0 THEN
            rTMR_ProductPress_TimerBC_ms := MAX(0.0, rTMR_ProductPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_ProductPress_TimerBC_ms := 20.0;
END_IF;

IF (NOT bTMR_ProductPress_FltA) AND (NOT bTMR_ProductPress_FltC) THEN
    IF ABS(rProductPress_ChA_bar - rProductPress_ChC_bar) > rTMR_ProductPress_Tol THEN
        rTMR_ProductPress_TimerAC_ms := rTMR_ProductPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_ProductPress_TimerAC_ms > 0.0 THEN
            rTMR_ProductPress_TimerAC_ms := MAX(0.0, rTMR_ProductPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_ProductPress_TimerAC_ms := 20.0;
END_IF;

(* 1.3 Asymmetric Sensor Drift Fault Isolation *)
IF (rTMR_ProductPress_TimerAB_ms >= 20.0) AND (rTMR_ProductPress_TimerAC_ms >= 20.0) AND (rTMR_ProductPress_TimerBC_ms < 20.0) THEN
    bTMR_ProductPress_FltA := TRUE; (* Channel A deviated from consensus B & C *)
ELSIF (rTMR_ProductPress_TimerAB_ms >= 20.0) AND (rTMR_ProductPress_TimerBC_ms >= 20.0) AND (rTMR_ProductPress_TimerAC_ms < 20.0) THEN
    bTMR_ProductPress_FltB := TRUE; (* Channel B deviated from consensus A & C *)
ELSIF (rTMR_ProductPress_TimerAC_ms >= 20.0) AND (rTMR_ProductPress_TimerBC_ms >= 20.0) AND (rTMR_ProductPress_TimerAB_ms < 20.0) THEN
    bTMR_ProductPress_FltC := TRUE; (* Channel C deviated from consensus A & B *)
END_IF;

(* 1.4 Analytical Median-of-3 Selection & Bumpless Degradation *)
IF (NOT bTMR_ProductPress_FltA) AND (NOT bTMR_ProductPress_FltB) AND (NOT bTMR_ProductPress_FltC) THEN
    (* All 3 channels online and healthy: evaluate median *)
    bTMR_ProductPress_Degraded := FALSE;
    bTMR_ProductPress_Tripped  := FALSE;
    IF ((rProductPress_ChA_bar >= rProductPress_ChB_bar) AND (rProductPress_ChA_bar <= rProductPress_ChC_bar)) OR ((rProductPress_ChA_bar >= rProductPress_ChC_bar) AND (rProductPress_ChA_bar <= rProductPress_ChB_bar)) THEN
        rTMR_ProductPress_Voted := rProductPress_ChA_bar;
    ELSIF ((rProductPress_ChB_bar >= rProductPress_ChA_bar) AND (rProductPress_ChB_bar <= rProductPress_ChC_bar)) OR ((rProductPress_ChB_bar >= rProductPress_ChC_bar) AND (rProductPress_ChB_bar <= rProductPress_ChA_bar)) THEN
        rTMR_ProductPress_Voted := rProductPress_ChB_bar;
    ELSE
        rTMR_ProductPress_Voted := rProductPress_ChC_bar;
    END_IF;
ELSIF (NOT bTMR_ProductPress_FltA) AND (NOT bTMR_ProductPress_FltB) THEN
    (* Channel C failed: Degrade to 1oo2 dual-channel mean of A and B *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := FALSE;
    rTMR_ProductPress_Voted := 0.5 * (rProductPress_ChA_bar + rProductPress_ChB_bar);
ELSIF (NOT bTMR_ProductPress_FltB) AND (NOT bTMR_ProductPress_FltC) THEN
    (* Channel A failed: Degrade to 1oo2 dual-channel mean of B and C *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := FALSE;
    rTMR_ProductPress_Voted := 0.5 * (rProductPress_ChB_bar + rProductPress_ChC_bar);
ELSIF (NOT bTMR_ProductPress_FltA) AND (NOT bTMR_ProductPress_FltC) THEN
    (* Channel B failed: Degrade to 1oo2 dual-channel mean of A and C *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := FALSE;
    rTMR_ProductPress_Voted := 0.5 * (rProductPress_ChA_bar + rProductPress_ChC_bar);
ELSIF (NOT bTMR_ProductPress_FltA) THEN
    (* Only Channel A healthy: 1oo1 single-channel fallback with warning *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := FALSE;
    rTMR_ProductPress_Voted := rProductPress_ChA_bar;
ELSIF (NOT bTMR_ProductPress_FltB) THEN
    (* Only Channel B healthy: 1oo1 single-channel fallback with warning *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := FALSE;
    rTMR_ProductPress_Voted := rProductPress_ChB_bar;
ELSIF (NOT bTMR_ProductPress_FltC) THEN
    (* Only Channel C healthy: 1oo1 single-channel fallback with warning *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := FALSE;
    rTMR_ProductPress_Voted := rProductPress_ChC_bar;
ELSE
    (* All 3 channels failed: Complete loss of sensor triad, trip to safe state *)
    bTMR_ProductPress_Degraded := TRUE;
    bTMR_ProductPress_Tripped  := TRUE;
    rTMR_ProductPress_Voted := 0.0000;
END_IF;

(* 1.5 Bumpless First-Order Digital Low-Pass Filtering & Output Assignment *)
IF bSysFirstScan THEN
    rTMR_ProductPress_Filtered := rTMR_ProductPress_Voted;
ELSE
    rTMR_ProductPress_Filtered := rTMR_ProductPress_Filtered + (0.1500 * (rTMR_ProductPress_Voted - rTMR_ProductPress_Filtered));
END_IF;
rVotedProductPress_bar := rTMR_ProductPress_Filtered;


(* ======================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE MODEL & LUENBERGER OBSERVER                            *)
(* ======================================================================================================================== *)
(* Discrete State Vector x[k] in R^8 (Sampling period Ts = 1.0 ms):                                                         *)
(*   x[1] : Infrared Preform Heating Body Temperature [deg C]                                                               *)
(*   x[2] : Blow Mold Cavity Internal Pneumatic Pressure [bar]                                                              *)
(*   x[3] : Servo Stretch Rod Axial Linear Velocity [mm/s]                                                                  *)
(*   x[4] : Dynamic Air Recovery System (ARS) Intermediate Receiver Pressure [bar]                                          *)
(*   x[5] : Cleanroom Sterile Isolator Core Positive Differential Pressure [Pa]                                             *)
(*   x[6] : Sanitary Liquid Product Dosing Manifold Pressure [bar]                                                          *)
(*   x[7] : Aseptic Dosing Nozzle Fluid Jet Velocity [m/s]                                                                  *)
(*   x[8] : Capper Spindle Magnetic Hysteresis Dynamic Tightening Torque [Nm]                                               *)
(*                                                                                                                          *)
(* Control Input Vector u[k] in R^6:                                                                                        *)
(*   u[1] : Infrared Oven Thyristor Firing Angle / Master Lamp Heating Duty [%]                                             *)
(*   u[2] : Brushless Servo Stretch Rod Motor Quadrature Torque Current Iq [A]                                              *)
(*   u[3] : High-Pressure Blow Valve Fast Proportional Pilot Pulse Duty [%]                                                  *)
(*   u[4] : Dynamic Air Recovery Proportional Directional Recycling Valve [%]                                              *)
(*   u[5] : Isolator HEPA H14 Laminar Supply Air Blower Inverter Speed [%]                                                  *)
(*   u[6] : Sanitary Dosing Diaphragm Valve Proportional Actuator Lift [%]                                                  *)
(*                                                                                                                          *)
(* Output Measurement Vector y[k] in R^6:                                                                                   *)
(*   y[1] : 2oo3 Voted Preform Temperature [deg C]                                                                          *)
(*   y[2] : 2oo3 Voted P2 High-Pressure Blow Molding Pressure [bar]                                                         *)
(*   y[3] : Measured Air Recovery Receiver Tank Pressure [bar]                                                              *)
(*   y[4] : 2oo3 Voted Isolator Differential Barrier Pressure [Pa]                                                          *)
(*   y[5] : 2oo3 Voted Product Manifold Dosing Pressure [bar]                                                               *)
(*   y[6] : High-Speed Electromagnetic Inductive Flowmeter Instantaneous Rate [mL/s]                                        *)
(* ======================================================================================================================== *)

(* 2.1 One-Time Discrete Matrix Initialization *)
IF bSysFirstScan OR (NOT bObsInitialized) THEN
    (* State Transition Matrix A [8x8] *)
    A_mat[1, 1] := 0.9955;
    A_mat[1, 2] := 0.0000;
    A_mat[1, 3] := 0.0000;
    A_mat[1, 4] := 0.0000;
    A_mat[1, 5] := 0.0000;
    A_mat[1, 6] := 0.0000;
    A_mat[1, 7] := 0.0000;
    A_mat[1, 8] := 0.0000;
    A_mat[2, 1] := 0.0018;
    A_mat[2, 2] := 0.9880;
    A_mat[2, 3] := 0.0042;
    A_mat[2, 4] := -0.0025;
    A_mat[2, 5] := 0.0000;
    A_mat[2, 6] := 0.0000;
    A_mat[2, 7] := 0.0000;
    A_mat[2, 8] := 0.0000;
    A_mat[3, 1] := 0.0000;
    A_mat[3, 2] := -0.0120;
    A_mat[3, 3] := 0.9620;
    A_mat[3, 4] := 0.0000;
    A_mat[3, 5] := 0.0000;
    A_mat[3, 6] := 0.0000;
    A_mat[3, 7] := 0.0000;
    A_mat[3, 8] := 0.0000;
    A_mat[4, 1] := 0.0000;
    A_mat[4, 2] := 0.0215;
    A_mat[4, 3] := 0.0000;
    A_mat[4, 4] := 0.9810;
    A_mat[4, 5] := 0.0000;
    A_mat[4, 6] := 0.0000;
    A_mat[4, 7] := 0.0000;
    A_mat[4, 8] := 0.0000;
    A_mat[5, 1] := 0.0000;
    A_mat[5, 2] := 0.0000;
    A_mat[5, 3] := 0.0000;
    A_mat[5, 4] := 0.0000;
    A_mat[5, 5] := 0.9912;
    A_mat[5, 6] := 0.0000;
    A_mat[5, 7] := 0.0000;
    A_mat[5, 8] := 0.0000;
    A_mat[6, 1] := 0.0000;
    A_mat[6, 2] := 0.0000;
    A_mat[6, 3] := 0.0000;
    A_mat[6, 4] := 0.0000;
    A_mat[6, 5] := 0.0000;
    A_mat[6, 6] := 0.9845;
    A_mat[6, 7] := -0.0085;
    A_mat[6, 8] := 0.0000;
    A_mat[7, 1] := 0.0000;
    A_mat[7, 2] := 0.0000;
    A_mat[7, 3] := 0.0000;
    A_mat[7, 4] := 0.0000;
    A_mat[7, 5] := 0.0000;
    A_mat[7, 6] := 0.0450;
    A_mat[7, 7] := 0.9520;
    A_mat[7, 8] := 0.0000;
    A_mat[8, 1] := 0.0000;
    A_mat[8, 2] := 0.0000;
    A_mat[8, 3] := 0.0000;
    A_mat[8, 4] := 0.0000;
    A_mat[8, 5] := 0.0000;
    A_mat[8, 6] := 0.0000;
    A_mat[8, 7] := 0.0000;
    A_mat[8, 8] := 0.9780;

    (* Input Coupling Matrix B [8x6] *)
    B_mat[1, 1] := 0.0185;
    B_mat[1, 2] := 0.0000;
    B_mat[1, 3] := 0.0000;
    B_mat[1, 4] := 0.0000;
    B_mat[1, 5] := 0.0000;
    B_mat[1, 6] := 0.0000;
    B_mat[2, 1] := 0.0000;
    B_mat[2, 2] := 0.0035;
    B_mat[2, 3] := 0.0450;
    B_mat[2, 4] := -0.0180;
    B_mat[2, 5] := 0.0000;
    B_mat[2, 6] := 0.0000;
    B_mat[3, 1] := 0.0000;
    B_mat[3, 2] := 0.0820;
    B_mat[3, 3] := 0.0000;
    B_mat[3, 4] := 0.0000;
    B_mat[3, 5] := 0.0000;
    B_mat[3, 6] := 0.0000;
    B_mat[4, 1] := 0.0000;
    B_mat[4, 2] := 0.0000;
    B_mat[4, 3] := 0.0000;
    B_mat[4, 4] := 0.0380;
    B_mat[4, 5] := 0.0000;
    B_mat[4, 6] := 0.0000;
    B_mat[5, 1] := 0.0000;
    B_mat[5, 2] := 0.0000;
    B_mat[5, 3] := 0.0000;
    B_mat[5, 4] := 0.0000;
    B_mat[5, 5] := 0.0240;
    B_mat[5, 6] := 0.0000;
    B_mat[6, 1] := 0.0000;
    B_mat[6, 2] := 0.0000;
    B_mat[6, 3] := 0.0000;
    B_mat[6, 4] := 0.0000;
    B_mat[6, 5] := 0.0000;
    B_mat[6, 6] := -0.0125;
    B_mat[7, 1] := 0.0000;
    B_mat[7, 2] := 0.0000;
    B_mat[7, 3] := 0.0000;
    B_mat[7, 4] := 0.0000;
    B_mat[7, 5] := 0.0000;
    B_mat[7, 6] := 0.0750;
    B_mat[8, 1] := 0.0000;
    B_mat[8, 2] := 0.0000;
    B_mat[8, 3] := 0.0000;
    B_mat[8, 4] := 0.0000;
    B_mat[8, 5] := 0.0000;
    B_mat[8, 6] := 0.0000;

    (* Measurement Output Matrix C [6x8] *)
    C_mat[1, 1] := 1.0000;
    C_mat[1, 2] := 0.0000;
    C_mat[1, 3] := 0.0000;
    C_mat[1, 4] := 0.0000;
    C_mat[1, 5] := 0.0000;
    C_mat[1, 6] := 0.0000;
    C_mat[1, 7] := 0.0000;
    C_mat[1, 8] := 0.0000;
    C_mat[2, 1] := 0.0000;
    C_mat[2, 2] := 1.0000;
    C_mat[2, 3] := 0.0000;
    C_mat[2, 4] := 0.0000;
    C_mat[2, 5] := 0.0000;
    C_mat[2, 6] := 0.0000;
    C_mat[2, 7] := 0.0000;
    C_mat[2, 8] := 0.0000;
    C_mat[3, 1] := 0.0000;
    C_mat[3, 2] := 0.0000;
    C_mat[3, 3] := 0.0000;
    C_mat[3, 4] := 1.0000;
    C_mat[3, 5] := 0.0000;
    C_mat[3, 6] := 0.0000;
    C_mat[3, 7] := 0.0000;
    C_mat[3, 8] := 0.0000;
    C_mat[4, 1] := 0.0000;
    C_mat[4, 2] := 0.0000;
    C_mat[4, 3] := 0.0000;
    C_mat[4, 4] := 0.0000;
    C_mat[4, 5] := 1.0000;
    C_mat[4, 6] := 0.0000;
    C_mat[4, 7] := 0.0000;
    C_mat[4, 8] := 0.0000;
    C_mat[5, 1] := 0.0000;
    C_mat[5, 2] := 0.0000;
    C_mat[5, 3] := 0.0000;
    C_mat[5, 4] := 0.0000;
    C_mat[5, 5] := 0.0000;
    C_mat[5, 6] := 1.0000;
    C_mat[5, 7] := 0.0000;
    C_mat[5, 8] := 0.0000;
    C_mat[6, 1] := 0.0000;
    C_mat[6, 2] := 0.0000;
    C_mat[6, 3] := 0.0000;
    C_mat[6, 4] := 0.0000;
    C_mat[6, 5] := 0.0000;
    C_mat[6, 6] := 0.0000;
    C_mat[6, 7] := 140.6250;
    C_mat[6, 8] := 0.0000;

    (* Direct Feedthrough Matrix D [6x6] *)
    D_mat[1, 1] := 0.0000;
    D_mat[1, 2] := 0.0000;
    D_mat[1, 3] := 0.0000;
    D_mat[1, 4] := 0.0000;
    D_mat[1, 5] := 0.0000;
    D_mat[1, 6] := 0.0000;
    D_mat[2, 1] := 0.0000;
    D_mat[2, 2] := 0.0000;
    D_mat[2, 3] := 0.0000;
    D_mat[2, 4] := 0.0000;
    D_mat[2, 5] := 0.0000;
    D_mat[2, 6] := 0.0000;
    D_mat[3, 1] := 0.0000;
    D_mat[3, 2] := 0.0000;
    D_mat[3, 3] := 0.0000;
    D_mat[3, 4] := 0.0000;
    D_mat[3, 5] := 0.0000;
    D_mat[3, 6] := 0.0000;
    D_mat[4, 1] := 0.0000;
    D_mat[4, 2] := 0.0000;
    D_mat[4, 3] := 0.0000;
    D_mat[4, 4] := 0.0000;
    D_mat[4, 5] := 0.0015;
    D_mat[4, 6] := 0.0000;
    D_mat[5, 1] := 0.0000;
    D_mat[5, 2] := 0.0000;
    D_mat[5, 3] := 0.0000;
    D_mat[5, 4] := 0.0000;
    D_mat[5, 5] := 0.0000;
    D_mat[5, 6] := 0.0000;
    D_mat[6, 1] := 0.0000;
    D_mat[6, 2] := 0.0000;
    D_mat[6, 3] := 0.0000;
    D_mat[6, 4] := 0.0000;
    D_mat[6, 5] := 0.0000;
    D_mat[6, 6] := 0.0000;

    (* Luenberger Observer Gain Matrix L [8x6] *)
    L_obs[1, 1] := 0.3200;
    L_obs[1, 2] := 0.0000;
    L_obs[1, 3] := 0.0000;
    L_obs[1, 4] := 0.0000;
    L_obs[1, 5] := 0.0000;
    L_obs[1, 6] := 0.0000;
    L_obs[2, 1] := 0.0000;
    L_obs[2, 2] := 0.3800;
    L_obs[2, 3] := 0.0000;
    L_obs[2, 4] := 0.0000;
    L_obs[2, 5] := 0.0000;
    L_obs[2, 6] := 0.0000;
    L_obs[3, 1] := 0.0000;
    L_obs[3, 2] := 0.0450;
    L_obs[3, 3] := 0.0000;
    L_obs[3, 4] := 0.0000;
    L_obs[3, 5] := 0.0000;
    L_obs[3, 6] := 0.0000;
    L_obs[4, 1] := 0.0000;
    L_obs[4, 2] := 0.0000;
    L_obs[4, 3] := 0.3400;
    L_obs[4, 4] := 0.0000;
    L_obs[4, 5] := 0.0000;
    L_obs[4, 6] := 0.0000;
    L_obs[5, 1] := 0.0000;
    L_obs[5, 2] := 0.0000;
    L_obs[5, 3] := 0.0000;
    L_obs[5, 4] := 0.3100;
    L_obs[5, 5] := 0.0000;
    L_obs[5, 6] := 0.0000;
    L_obs[6, 1] := 0.0000;
    L_obs[6, 2] := 0.0000;
    L_obs[6, 3] := 0.0000;
    L_obs[6, 4] := 0.0000;
    L_obs[6, 5] := 0.3600;
    L_obs[6, 6] := 0.0000;
    L_obs[7, 1] := 0.0000;
    L_obs[7, 2] := 0.0000;
    L_obs[7, 3] := 0.0000;
    L_obs[7, 4] := 0.0000;
    L_obs[7, 5] := 0.0150;
    L_obs[7, 6] := 0.0022;
    L_obs[8, 1] := 0.0000;
    L_obs[8, 2] := 0.0000;
    L_obs[8, 3] := 0.0000;
    L_obs[8, 4] := 0.0000;
    L_obs[8, 5] := 0.0000;
    L_obs[8, 6] := 0.0000;

    (* Initialize State Vectors to Nominal Operating Point *)
    x_state[1] := rSpPreformTemp_degC;          (* Preform body temp [deg C] *)
    x_state[2] := 0.0;                          (* Cavity gauge pressure [bar] *)
    x_state[3] := 0.0;                          (* Stretch rod speed [mm/s] *)
    x_state[4] := rSpAirRecoveryPress_bar;      (* Air recovery receiver [bar] *)
    x_state[5] := rSpIsolatorDiffPress_Pa;      (* Isolator differential overpressure [Pa] *)
    x_state[6] := rSpProductTankPress_bar;      (* Dosing manifold pressure [bar] *)
    x_state[7] := 0.0;                          (* Dosing fluid jet velocity [m/s] *)
    x_state[8] := 0.0;                          (* Capper dynamic torque [Nm] *)
    bObsInitialized := TRUE;
END_IF;

(* 2.2 Construct Measured Output Vector y_meas from Voted Telemetry *)
y_meas[1] := rVotedPreformTemp_degC;        (* y1: Voted preform pyrometer [deg C] *)
y_meas[2] := rVotedP2BlowPress_bar;          (* y2: Voted P2 blow molding pressure [bar] *)
y_meas[3] := rAirRecoveryTankPress_bar;      (* y3: Intermediate recovery receiver [bar] *)
y_meas[4] := rVotedIsolatorPress_Pa;         (* y4: Voted cleanroom isolator barrier [Pa] *)
y_meas[5] := rVotedProductPress_bar;         (* y5: Voted product manifold pressure [bar] *)
y_meas[6] := aValve_FlowRate_mLs[1];         (* y6: Sample active filling valve rate [mL/s] *)

(* 2.3 Construct Actuator Control Input Vector u_ctrl *)
u_ctrl[1] := rInfraredLampPower_pct;         (* u1: Infrared oven lamp heating power [%] *)
u_ctrl[2] := rServoStretchSpeed_mms / 250.0; (* u2: Stretch rod normalized torque current [A] *)
IF bCmdP2FinalBlowValve THEN
    u_ctrl[3] := 100.0;                      (* u3: P2 final blow solenoid energized [%] *)
ELSIF bCmdP1PreBlowValve THEN
    u_ctrl[3] := 35.0;                       (* u3: P1 pre-blow solenoid energized [%] *)
ELSE
    u_ctrl[3] := 0.0;                        (* u3: Blow valve closed [%] *)
END_IF;
IF bCmdAirRecoveryValve THEN
    u_ctrl[4] := 100.0;                      (* u4: ARS air recovery valve open [%] *)
ELSE
    u_ctrl[4] := 0.0;                        (* u4: ARS air recovery valve closed [%] *)
END_IF;
u_ctrl[5] := rIsolatorFanVFD_pct;            (* u5: Isolator HEPA blower inverter speed [%] *)
u_ctrl[6] := rProductDosingValveLift_pct;    (* u6: Product dosing valve lift [%] *)

(* 2.4 Unrolled Forward Output Prediction: y_est = C * x_state + D * u_ctrl *)
y_est[1] := (C_mat[1, 1] * x_state[1]);
y_est[2] := (C_mat[2, 2] * x_state[2]);
y_est[3] := (C_mat[3, 4] * x_state[4]);
y_est[4] := (C_mat[4, 5] * x_state[5]) + (D_mat[4, 5] * u_ctrl[5]);
y_est[5] := (C_mat[5, 6] * x_state[6]);
y_est[6] := (C_mat[6, 7] * x_state[7]);

(* 2.5 Innovation Error Vector: obs_err = y_meas - y_est *)
obs_err[1] := y_meas[1] - y_est[1];
obs_err[2] := y_meas[2] - y_est[2];
obs_err[3] := y_meas[3] - y_est[3];
obs_err[4] := y_meas[4] - y_est[4];
obs_err[5] := y_meas[5] - y_est[5];
obs_err[6] := y_meas[6] - y_est[6];

(* 2.6 Full State Propagation & Observer Correction: x_pred = A*x + B*u + L*obs_err *)
x_pred[1] := (A_mat[1, 1] * x_state[1]) + (B_mat[1, 1] * u_ctrl[1]) + (L_obs[1, 1] * obs_err[1]);
x_pred[2] := (A_mat[2, 1] * x_state[1]) + (A_mat[2, 2] * x_state[2]) + (A_mat[2, 3] * x_state[3]) + (A_mat[2, 4] * x_state[4]) + (B_mat[2, 2] * u_ctrl[2]) + (B_mat[2, 3] * u_ctrl[3]) + (B_mat[2, 4] * u_ctrl[4]) + (L_obs[2, 2] * obs_err[2]);
x_pred[3] := (A_mat[3, 2] * x_state[2]) + (A_mat[3, 3] * x_state[3]) + (B_mat[3, 2] * u_ctrl[2]) + (L_obs[3, 2] * obs_err[2]);
x_pred[4] := (A_mat[4, 2] * x_state[2]) + (A_mat[4, 4] * x_state[4]) + (B_mat[4, 4] * u_ctrl[4]) + (L_obs[4, 3] * obs_err[3]);
x_pred[5] := (A_mat[5, 5] * x_state[5]) + (B_mat[5, 5] * u_ctrl[5]) + (L_obs[5, 4] * obs_err[4]);
x_pred[6] := (A_mat[6, 6] * x_state[6]) + (A_mat[6, 7] * x_state[7]) + (B_mat[6, 6] * u_ctrl[6]) + (L_obs[6, 5] * obs_err[5]);
x_pred[7] := (A_mat[7, 6] * x_state[6]) + (A_mat[7, 7] * x_state[7]) + (B_mat[7, 6] * u_ctrl[6]) + (L_obs[7, 5] * obs_err[5]) + (L_obs[7, 6] * obs_err[6]);
x_pred[8] := (A_mat[8, 8] * x_state[8]);

(* 2.7 State Physical Sanity Limits & State Vector Update: x_state[k+1] = x_pred *)
(* x1: Preform Temperature [20.0 .. 150.0 deg C] *)
x_state[1] := LIMIT(20.0, x_pred[1], 150.0);
(* x2: Cavity Internal Pressure [0.0 .. 45.0 bar] *)
x_state[2] := LIMIT(0.0, x_pred[2], 45.0);
(* x3: Servo Stretch Rod Speed [-500.0 .. 2500.0 mm/s] *)
x_state[3] := LIMIT(-500.0, x_pred[3], 2500.0);
(* x4: Air Recovery Tank Pressure [0.0 .. 25.0 bar] *)
x_state[4] := LIMIT(0.0, x_pred[4], 25.0);
(* x5: Isolator Differential Pressure [-20.0 .. 120.0 Pa] *)
x_state[5] := LIMIT(-20.0, x_pred[5], 120.0);
(* x6: Product Manifold Pressure [0.0 .. 6.0 bar] *)
x_state[6] := LIMIT(0.0, x_pred[6], 6.0);
(* x7: Dosing Liquid Jet Velocity [0.0 .. 12.0 m/s] *)
x_state[7] := LIMIT(0.0, x_pred[7], 12.0);
(* x8: Capping Torque [0.0 .. 5.0 Nm] *)
x_state[8] := LIMIT(0.0, x_pred[8], 5.0);


(* ======================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED HORIZON N=8 & PGD OPTIMIZATION                     *)
(* ======================================================================================================================== *)
(* Minimizes Quadratic Cost Function:                                                                                       *)
(*   J = 0.5 * sum_{k=0}^{N-1} [ (x[k] - x_ref)^T * Q * (x[k] - x_ref) + u[k]^T * R * u[k] ]                              *)
(*       + 0.5 * (x[N] - x_ref)^T * P * (x[N] - x_ref)                                                                     *)
(* Subject to discrete cyber-physical plant state dynamics and convex actuator constraints:                                 *)
(*   x[k+1] = A * x[k] + B * u[k],    u_min <= u[k] <= u_max,    |u[k] - u[k-1]| <= du_max                                  *)
(* Optimization Algorithm: Unrolled Projected Gradient Descent (PGD) with adjoint backward costate propagation:             *)
(*   lambda[N] = P * (x[N] - x_ref)                                                                                         *)
(*   lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1]                                                                     *)
(*   grad_u[k] = R * u[k] + B^T * lambda[k+1]                                                                              *)
(*   u[k] <- clip(u[k] - alpha * grad_u[k], u_min, u_max)                                                                   *)
(* ======================================================================================================================== *)

(* 3.1 Initialize MPC Cost Weights & Actuator Saturation Constraints *)
Q_cost[1] := 2.50;   (* x1: Preform Temperature penalty *)
Q_cost[2] := 1.80;   (* x2: Cavity Pressure penalty *)
Q_cost[3] := 0.45;   (* x3: Stretch Rod Velocity penalty *)
Q_cost[4] := 0.85;   (* x4: Air Recovery Tank Pressure penalty *)
Q_cost[5] := 4.20;   (* x5: Isolator Cleanroom Overpressure penalty *)
Q_cost[6] := 3.10;   (* x6: Dosing Manifold Pressure penalty *)
Q_cost[7] := 1.25;   (* x7: Dosing Liquid Velocity penalty *)
Q_cost[8] := 2.10;   (* x8: Capping Tightening Torque penalty *)

R_cost[1] := 0.150;  (* u1: Infrared lamp power penalty *)
R_cost[2] := 0.080;  (* u2: Stretch rod motor torque current penalty *)
R_cost[3] := 0.220;  (* u3: Blow valve pilot duty penalty *)
R_cost[4] := 0.180;  (* u4: ARS air recovery recycling valve penalty *)
R_cost[5] := 0.350;  (* u5: Isolator HEPA blower fan inverter penalty *)
R_cost[6] := 0.280;  (* u6: Product dosing valve lift penalty *)

P_term[1] := 5.00;   (* Terminal state penalty x1 *)
P_term[2] := 3.60;   (* Terminal state penalty x2 *)
P_term[3] := 0.90;   (* Terminal state penalty x3 *)
P_term[4] := 1.70;   (* Terminal state penalty x4 *)
P_term[5] := 8.40;   (* Terminal state penalty x5 *)
P_term[6] := 6.20;   (* Terminal state penalty x6 *)
P_term[7] := 2.50;   (* Terminal state penalty x7 *)
P_term[8] := 4.20;   (* Terminal state penalty x8 *)

u_min[1] := 0.0;     u_max[1] := 100.0;   du_max[1] := 5.0;   (* u1: Lamp Power [%] *)
u_min[2] := -10.0;   u_max[2] := 25.0;    du_max[2] := 3.0;   (* u2: Stretch Current [A] *)
u_min[3] := 0.0;     u_max[3] := 100.0;   du_max[3] := 15.0;  (* u3: Blow Duty [%] *)
u_min[4] := 0.0;     u_max[4] := 100.0;   du_max[4] := 10.0;  (* u4: ARS Valve [%] *)
u_min[5] := 10.0;    u_max[5] := 100.0;   du_max[5] := 2.0;   (* u5: Isolator Blower [%] *)
u_min[6] := 0.0;     u_max[6] := 100.0;   du_max[6] := 20.0;  (* u6: Dosing Lift [%] *)

(* 3.2 Update Reference Target Setpoints x_ref *)
x_ref[1] := rSpPreformTemp_degC;          (* Target preform body temp [deg C] *)
IF bCmdP2FinalBlowValve THEN
    x_ref[2] := rSpP2FinalBlowPress_bar;   (* Target P2 final blow [bar] *)
ELSIF bCmdP1PreBlowValve THEN
    x_ref[2] := rSpP1PreBlowPress_bar;     (* Target P1 pre-blow [bar] *)
ELSE
    x_ref[2] := 0.0;                       (* Target atmospheric baseline [bar] *)
END_IF;
x_ref[3] := rSpStretchSpeed_mms;           (* Target stretch velocity [mm/s] *)
x_ref[4] := rSpAirRecoveryPress_bar;       (* Target air recovery accumulator [bar] *)
x_ref[5] := rSpIsolatorDiffPress_Pa;       (* Target isolator cleanroom overpressure [Pa] *)
x_ref[6] := rSpProductTankPress_bar;       (* Target product manifold pressure [bar] *)
x_ref[7] := 3.20;                          (* Target laminar fluid jet velocity [m/s] *)
x_ref[8] := rSpCapperTorqueTarget_Nm;      (* Target capping application torque [Nm] *)

IF bCmdMPCEnable AND (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* 3.3 Seed Prediction Trajectory from Current State-Space Observer *)
    x_traj[0, 1] := x_state[1];
    x_traj[0, 2] := x_state[2];
    x_traj[0, 3] := x_state[3];
    x_traj[0, 4] := x_state[4];
    x_traj[0, 5] := x_state[5];
    x_traj[0, 6] := x_state[6];
    x_traj[0, 7] := x_state[7];
    x_traj[0, 8] := x_state[8];

    (* Warm-start input trajectory from previous applied control u_ctrl *)
    u_traj[0, 1] := u_ctrl[1];
    u_traj[0, 2] := u_ctrl[2];
    u_traj[0, 3] := u_ctrl[3];
    u_traj[0, 4] := u_ctrl[4];
    u_traj[0, 5] := u_ctrl[5];
    u_traj[0, 6] := u_ctrl[6];
    u_traj[1, 1] := u_ctrl[1];
    u_traj[1, 2] := u_ctrl[2];
    u_traj[1, 3] := u_ctrl[3];
    u_traj[1, 4] := u_ctrl[4];
    u_traj[1, 5] := u_ctrl[5];
    u_traj[1, 6] := u_ctrl[6];
    u_traj[2, 1] := u_ctrl[1];
    u_traj[2, 2] := u_ctrl[2];
    u_traj[2, 3] := u_ctrl[3];
    u_traj[2, 4] := u_ctrl[4];
    u_traj[2, 5] := u_ctrl[5];
    u_traj[2, 6] := u_ctrl[6];
    u_traj[3, 1] := u_ctrl[1];
    u_traj[3, 2] := u_ctrl[2];
    u_traj[3, 3] := u_ctrl[3];
    u_traj[3, 4] := u_ctrl[4];
    u_traj[3, 5] := u_ctrl[5];
    u_traj[3, 6] := u_ctrl[6];
    u_traj[4, 1] := u_ctrl[1];
    u_traj[4, 2] := u_ctrl[2];
    u_traj[4, 3] := u_ctrl[3];
    u_traj[4, 4] := u_ctrl[4];
    u_traj[4, 5] := u_ctrl[5];
    u_traj[4, 6] := u_ctrl[6];
    u_traj[5, 1] := u_ctrl[1];
    u_traj[5, 2] := u_ctrl[2];
    u_traj[5, 3] := u_ctrl[3];
    u_traj[5, 4] := u_ctrl[4];
    u_traj[5, 5] := u_ctrl[5];
    u_traj[5, 6] := u_ctrl[6];
    u_traj[6, 1] := u_ctrl[1];
    u_traj[6, 2] := u_ctrl[2];
    u_traj[6, 3] := u_ctrl[3];
    u_traj[6, 4] := u_ctrl[4];
    u_traj[6, 5] := u_ctrl[5];
    u_traj[6, 6] := u_ctrl[6];
    u_traj[7, 1] := u_ctrl[1];
    u_traj[7, 2] := u_ctrl[2];
    u_traj[7, 3] := u_ctrl[3];
    u_traj[7, 4] := u_ctrl[4];
    u_traj[7, 5] := u_ctrl[5];
    u_traj[7, 6] := u_ctrl[6];

    (* 3.4 Unrolled Projected Gradient Descent (PGD) Optimization: 4 Complete Iterations *)
    (* -------------------- PGD OPTIMIZATION ITERATION 1 OF 4 -------------------- *)
    (* Step 1.1: Forward State Propagation x_traj[k+1] = A * x_traj[k] + B * u_traj[k] *)
    x_traj[1, 1] := (A_mat[1, 1] * x_traj[0, 1]) + (B_mat[1, 1] * u_traj[0, 1]);
    x_traj[1, 2] := (A_mat[2, 1] * x_traj[0, 1]) + (A_mat[2, 2] * x_traj[0, 2]) + (A_mat[2, 3] * x_traj[0, 3]) + (A_mat[2, 4] * x_traj[0, 4]) + (B_mat[2, 2] * u_traj[0, 2]) + (B_mat[2, 3] * u_traj[0, 3]) + (B_mat[2, 4] * u_traj[0, 4]);
    x_traj[1, 3] := (A_mat[3, 2] * x_traj[0, 2]) + (A_mat[3, 3] * x_traj[0, 3]) + (B_mat[3, 2] * u_traj[0, 2]);
    x_traj[1, 4] := (A_mat[4, 2] * x_traj[0, 2]) + (A_mat[4, 4] * x_traj[0, 4]) + (B_mat[4, 4] * u_traj[0, 4]);
    x_traj[1, 5] := (A_mat[5, 5] * x_traj[0, 5]) + (B_mat[5, 5] * u_traj[0, 5]);
    x_traj[1, 6] := (A_mat[6, 6] * x_traj[0, 6]) + (A_mat[6, 7] * x_traj[0, 7]) + (B_mat[6, 6] * u_traj[0, 6]);
    x_traj[1, 7] := (A_mat[7, 6] * x_traj[0, 6]) + (A_mat[7, 7] * x_traj[0, 7]) + (B_mat[7, 6] * u_traj[0, 6]);
    x_traj[1, 8] := (A_mat[8, 8] * x_traj[0, 8]);
    x_traj[2, 1] := (A_mat[1, 1] * x_traj[1, 1]) + (B_mat[1, 1] * u_traj[1, 1]);
    x_traj[2, 2] := (A_mat[2, 1] * x_traj[1, 1]) + (A_mat[2, 2] * x_traj[1, 2]) + (A_mat[2, 3] * x_traj[1, 3]) + (A_mat[2, 4] * x_traj[1, 4]) + (B_mat[2, 2] * u_traj[1, 2]) + (B_mat[2, 3] * u_traj[1, 3]) + (B_mat[2, 4] * u_traj[1, 4]);
    x_traj[2, 3] := (A_mat[3, 2] * x_traj[1, 2]) + (A_mat[3, 3] * x_traj[1, 3]) + (B_mat[3, 2] * u_traj[1, 2]);
    x_traj[2, 4] := (A_mat[4, 2] * x_traj[1, 2]) + (A_mat[4, 4] * x_traj[1, 4]) + (B_mat[4, 4] * u_traj[1, 4]);
    x_traj[2, 5] := (A_mat[5, 5] * x_traj[1, 5]) + (B_mat[5, 5] * u_traj[1, 5]);
    x_traj[2, 6] := (A_mat[6, 6] * x_traj[1, 6]) + (A_mat[6, 7] * x_traj[1, 7]) + (B_mat[6, 6] * u_traj[1, 6]);
    x_traj[2, 7] := (A_mat[7, 6] * x_traj[1, 6]) + (A_mat[7, 7] * x_traj[1, 7]) + (B_mat[7, 6] * u_traj[1, 6]);
    x_traj[2, 8] := (A_mat[8, 8] * x_traj[1, 8]);
    x_traj[3, 1] := (A_mat[1, 1] * x_traj[2, 1]) + (B_mat[1, 1] * u_traj[2, 1]);
    x_traj[3, 2] := (A_mat[2, 1] * x_traj[2, 1]) + (A_mat[2, 2] * x_traj[2, 2]) + (A_mat[2, 3] * x_traj[2, 3]) + (A_mat[2, 4] * x_traj[2, 4]) + (B_mat[2, 2] * u_traj[2, 2]) + (B_mat[2, 3] * u_traj[2, 3]) + (B_mat[2, 4] * u_traj[2, 4]);
    x_traj[3, 3] := (A_mat[3, 2] * x_traj[2, 2]) + (A_mat[3, 3] * x_traj[2, 3]) + (B_mat[3, 2] * u_traj[2, 2]);
    x_traj[3, 4] := (A_mat[4, 2] * x_traj[2, 2]) + (A_mat[4, 4] * x_traj[2, 4]) + (B_mat[4, 4] * u_traj[2, 4]);
    x_traj[3, 5] := (A_mat[5, 5] * x_traj[2, 5]) + (B_mat[5, 5] * u_traj[2, 5]);
    x_traj[3, 6] := (A_mat[6, 6] * x_traj[2, 6]) + (A_mat[6, 7] * x_traj[2, 7]) + (B_mat[6, 6] * u_traj[2, 6]);
    x_traj[3, 7] := (A_mat[7, 6] * x_traj[2, 6]) + (A_mat[7, 7] * x_traj[2, 7]) + (B_mat[7, 6] * u_traj[2, 6]);
    x_traj[3, 8] := (A_mat[8, 8] * x_traj[2, 8]);
    x_traj[4, 1] := (A_mat[1, 1] * x_traj[3, 1]) + (B_mat[1, 1] * u_traj[3, 1]);
    x_traj[4, 2] := (A_mat[2, 1] * x_traj[3, 1]) + (A_mat[2, 2] * x_traj[3, 2]) + (A_mat[2, 3] * x_traj[3, 3]) + (A_mat[2, 4] * x_traj[3, 4]) + (B_mat[2, 2] * u_traj[3, 2]) + (B_mat[2, 3] * u_traj[3, 3]) + (B_mat[2, 4] * u_traj[3, 4]);
    x_traj[4, 3] := (A_mat[3, 2] * x_traj[3, 2]) + (A_mat[3, 3] * x_traj[3, 3]) + (B_mat[3, 2] * u_traj[3, 2]);
    x_traj[4, 4] := (A_mat[4, 2] * x_traj[3, 2]) + (A_mat[4, 4] * x_traj[3, 4]) + (B_mat[4, 4] * u_traj[3, 4]);
    x_traj[4, 5] := (A_mat[5, 5] * x_traj[3, 5]) + (B_mat[5, 5] * u_traj[3, 5]);
    x_traj[4, 6] := (A_mat[6, 6] * x_traj[3, 6]) + (A_mat[6, 7] * x_traj[3, 7]) + (B_mat[6, 6] * u_traj[3, 6]);
    x_traj[4, 7] := (A_mat[7, 6] * x_traj[3, 6]) + (A_mat[7, 7] * x_traj[3, 7]) + (B_mat[7, 6] * u_traj[3, 6]);
    x_traj[4, 8] := (A_mat[8, 8] * x_traj[3, 8]);
    x_traj[5, 1] := (A_mat[1, 1] * x_traj[4, 1]) + (B_mat[1, 1] * u_traj[4, 1]);
    x_traj[5, 2] := (A_mat[2, 1] * x_traj[4, 1]) + (A_mat[2, 2] * x_traj[4, 2]) + (A_mat[2, 3] * x_traj[4, 3]) + (A_mat[2, 4] * x_traj[4, 4]) + (B_mat[2, 2] * u_traj[4, 2]) + (B_mat[2, 3] * u_traj[4, 3]) + (B_mat[2, 4] * u_traj[4, 4]);
    x_traj[5, 3] := (A_mat[3, 2] * x_traj[4, 2]) + (A_mat[3, 3] * x_traj[4, 3]) + (B_mat[3, 2] * u_traj[4, 2]);
    x_traj[5, 4] := (A_mat[4, 2] * x_traj[4, 2]) + (A_mat[4, 4] * x_traj[4, 4]) + (B_mat[4, 4] * u_traj[4, 4]);
    x_traj[5, 5] := (A_mat[5, 5] * x_traj[4, 5]) + (B_mat[5, 5] * u_traj[4, 5]);
    x_traj[5, 6] := (A_mat[6, 6] * x_traj[4, 6]) + (A_mat[6, 7] * x_traj[4, 7]) + (B_mat[6, 6] * u_traj[4, 6]);
    x_traj[5, 7] := (A_mat[7, 6] * x_traj[4, 6]) + (A_mat[7, 7] * x_traj[4, 7]) + (B_mat[7, 6] * u_traj[4, 6]);
    x_traj[5, 8] := (A_mat[8, 8] * x_traj[4, 8]);
    x_traj[6, 1] := (A_mat[1, 1] * x_traj[5, 1]) + (B_mat[1, 1] * u_traj[5, 1]);
    x_traj[6, 2] := (A_mat[2, 1] * x_traj[5, 1]) + (A_mat[2, 2] * x_traj[5, 2]) + (A_mat[2, 3] * x_traj[5, 3]) + (A_mat[2, 4] * x_traj[5, 4]) + (B_mat[2, 2] * u_traj[5, 2]) + (B_mat[2, 3] * u_traj[5, 3]) + (B_mat[2, 4] * u_traj[5, 4]);
    x_traj[6, 3] := (A_mat[3, 2] * x_traj[5, 2]) + (A_mat[3, 3] * x_traj[5, 3]) + (B_mat[3, 2] * u_traj[5, 2]);
    x_traj[6, 4] := (A_mat[4, 2] * x_traj[5, 2]) + (A_mat[4, 4] * x_traj[5, 4]) + (B_mat[4, 4] * u_traj[5, 4]);
    x_traj[6, 5] := (A_mat[5, 5] * x_traj[5, 5]) + (B_mat[5, 5] * u_traj[5, 5]);
    x_traj[6, 6] := (A_mat[6, 6] * x_traj[5, 6]) + (A_mat[6, 7] * x_traj[5, 7]) + (B_mat[6, 6] * u_traj[5, 6]);
    x_traj[6, 7] := (A_mat[7, 6] * x_traj[5, 6]) + (A_mat[7, 7] * x_traj[5, 7]) + (B_mat[7, 6] * u_traj[5, 6]);
    x_traj[6, 8] := (A_mat[8, 8] * x_traj[5, 8]);
    x_traj[7, 1] := (A_mat[1, 1] * x_traj[6, 1]) + (B_mat[1, 1] * u_traj[6, 1]);
    x_traj[7, 2] := (A_mat[2, 1] * x_traj[6, 1]) + (A_mat[2, 2] * x_traj[6, 2]) + (A_mat[2, 3] * x_traj[6, 3]) + (A_mat[2, 4] * x_traj[6, 4]) + (B_mat[2, 2] * u_traj[6, 2]) + (B_mat[2, 3] * u_traj[6, 3]) + (B_mat[2, 4] * u_traj[6, 4]);
    x_traj[7, 3] := (A_mat[3, 2] * x_traj[6, 2]) + (A_mat[3, 3] * x_traj[6, 3]) + (B_mat[3, 2] * u_traj[6, 2]);
    x_traj[7, 4] := (A_mat[4, 2] * x_traj[6, 2]) + (A_mat[4, 4] * x_traj[6, 4]) + (B_mat[4, 4] * u_traj[6, 4]);
    x_traj[7, 5] := (A_mat[5, 5] * x_traj[6, 5]) + (B_mat[5, 5] * u_traj[6, 5]);
    x_traj[7, 6] := (A_mat[6, 6] * x_traj[6, 6]) + (A_mat[6, 7] * x_traj[6, 7]) + (B_mat[6, 6] * u_traj[6, 6]);
    x_traj[7, 7] := (A_mat[7, 6] * x_traj[6, 6]) + (A_mat[7, 7] * x_traj[6, 7]) + (B_mat[7, 6] * u_traj[6, 6]);
    x_traj[7, 8] := (A_mat[8, 8] * x_traj[6, 8]);
    x_traj[8, 1] := (A_mat[1, 1] * x_traj[7, 1]) + (B_mat[1, 1] * u_traj[7, 1]);
    x_traj[8, 2] := (A_mat[2, 1] * x_traj[7, 1]) + (A_mat[2, 2] * x_traj[7, 2]) + (A_mat[2, 3] * x_traj[7, 3]) + (A_mat[2, 4] * x_traj[7, 4]) + (B_mat[2, 2] * u_traj[7, 2]) + (B_mat[2, 3] * u_traj[7, 3]) + (B_mat[2, 4] * u_traj[7, 4]);
    x_traj[8, 3] := (A_mat[3, 2] * x_traj[7, 2]) + (A_mat[3, 3] * x_traj[7, 3]) + (B_mat[3, 2] * u_traj[7, 2]);
    x_traj[8, 4] := (A_mat[4, 2] * x_traj[7, 2]) + (A_mat[4, 4] * x_traj[7, 4]) + (B_mat[4, 4] * u_traj[7, 4]);
    x_traj[8, 5] := (A_mat[5, 5] * x_traj[7, 5]) + (B_mat[5, 5] * u_traj[7, 5]);
    x_traj[8, 6] := (A_mat[6, 6] * x_traj[7, 6]) + (A_mat[6, 7] * x_traj[7, 7]) + (B_mat[6, 6] * u_traj[7, 6]);
    x_traj[8, 7] := (A_mat[7, 6] * x_traj[7, 6]) + (A_mat[7, 7] * x_traj[7, 7]) + (B_mat[7, 6] * u_traj[7, 6]);
    x_traj[8, 8] := (A_mat[8, 8] * x_traj[7, 8]);

    (* Step 1.2: Terminal Costate Evaluation at Horizon N=8: lambda[8] = P * (x[8] - x_ref) *)
    lambda_costate[8, 1] := P_term[1] * (x_traj[8, 1] - x_ref[1]);
    lambda_costate[8, 2] := P_term[2] * (x_traj[8, 2] - x_ref[2]);
    lambda_costate[8, 3] := P_term[3] * (x_traj[8, 3] - x_ref[3]);
    lambda_costate[8, 4] := P_term[4] * (x_traj[8, 4] - x_ref[4]);
    lambda_costate[8, 5] := P_term[5] * (x_traj[8, 5] - x_ref[5]);
    lambda_costate[8, 6] := P_term[6] * (x_traj[8, 6] - x_ref[6]);
    lambda_costate[8, 7] := P_term[7] * (x_traj[8, 7] - x_ref[7]);
    lambda_costate[8, 8] := P_term[8] * (x_traj[8, 8] - x_ref[8]);

    (* Step 1.3: Backward Adjoint Costate Propagation: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
    lambda_costate[7, 1] := (Q_cost[1] * (x_traj[7, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[8, 1]) + (A_mat[2, 1] * lambda_costate[8, 2]);
    lambda_costate[7, 2] := (Q_cost[2] * (x_traj[7, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[8, 2]) + (A_mat[3, 2] * lambda_costate[8, 3]) + (A_mat[4, 2] * lambda_costate[8, 4]);
    lambda_costate[7, 3] := (Q_cost[3] * (x_traj[7, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[8, 2]) + (A_mat[3, 3] * lambda_costate[8, 3]);
    lambda_costate[7, 4] := (Q_cost[4] * (x_traj[7, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[8, 2]) + (A_mat[4, 4] * lambda_costate[8, 4]);
    lambda_costate[7, 5] := (Q_cost[5] * (x_traj[7, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[8, 5]);
    lambda_costate[7, 6] := (Q_cost[6] * (x_traj[7, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[8, 6]) + (A_mat[7, 6] * lambda_costate[8, 7]);
    lambda_costate[7, 7] := (Q_cost[7] * (x_traj[7, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[8, 6]) + (A_mat[7, 7] * lambda_costate[8, 7]);
    lambda_costate[7, 8] := (Q_cost[8] * (x_traj[7, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[8, 8]);
    lambda_costate[6, 1] := (Q_cost[1] * (x_traj[6, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[7, 1]) + (A_mat[2, 1] * lambda_costate[7, 2]);
    lambda_costate[6, 2] := (Q_cost[2] * (x_traj[6, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[7, 2]) + (A_mat[3, 2] * lambda_costate[7, 3]) + (A_mat[4, 2] * lambda_costate[7, 4]);
    lambda_costate[6, 3] := (Q_cost[3] * (x_traj[6, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[7, 2]) + (A_mat[3, 3] * lambda_costate[7, 3]);
    lambda_costate[6, 4] := (Q_cost[4] * (x_traj[6, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[7, 2]) + (A_mat[4, 4] * lambda_costate[7, 4]);
    lambda_costate[6, 5] := (Q_cost[5] * (x_traj[6, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[7, 5]);
    lambda_costate[6, 6] := (Q_cost[6] * (x_traj[6, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[7, 6]) + (A_mat[7, 6] * lambda_costate[7, 7]);
    lambda_costate[6, 7] := (Q_cost[7] * (x_traj[6, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[7, 6]) + (A_mat[7, 7] * lambda_costate[7, 7]);
    lambda_costate[6, 8] := (Q_cost[8] * (x_traj[6, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[7, 8]);
    lambda_costate[5, 1] := (Q_cost[1] * (x_traj[5, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[6, 1]) + (A_mat[2, 1] * lambda_costate[6, 2]);
    lambda_costate[5, 2] := (Q_cost[2] * (x_traj[5, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[6, 2]) + (A_mat[3, 2] * lambda_costate[6, 3]) + (A_mat[4, 2] * lambda_costate[6, 4]);
    lambda_costate[5, 3] := (Q_cost[3] * (x_traj[5, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[6, 2]) + (A_mat[3, 3] * lambda_costate[6, 3]);
    lambda_costate[5, 4] := (Q_cost[4] * (x_traj[5, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[6, 2]) + (A_mat[4, 4] * lambda_costate[6, 4]);
    lambda_costate[5, 5] := (Q_cost[5] * (x_traj[5, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[6, 5]);
    lambda_costate[5, 6] := (Q_cost[6] * (x_traj[5, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[6, 6]) + (A_mat[7, 6] * lambda_costate[6, 7]);
    lambda_costate[5, 7] := (Q_cost[7] * (x_traj[5, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[6, 6]) + (A_mat[7, 7] * lambda_costate[6, 7]);
    lambda_costate[5, 8] := (Q_cost[8] * (x_traj[5, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[6, 8]);
    lambda_costate[4, 1] := (Q_cost[1] * (x_traj[4, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[5, 1]) + (A_mat[2, 1] * lambda_costate[5, 2]);
    lambda_costate[4, 2] := (Q_cost[2] * (x_traj[4, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[5, 2]) + (A_mat[3, 2] * lambda_costate[5, 3]) + (A_mat[4, 2] * lambda_costate[5, 4]);
    lambda_costate[4, 3] := (Q_cost[3] * (x_traj[4, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[5, 2]) + (A_mat[3, 3] * lambda_costate[5, 3]);
    lambda_costate[4, 4] := (Q_cost[4] * (x_traj[4, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[5, 2]) + (A_mat[4, 4] * lambda_costate[5, 4]);
    lambda_costate[4, 5] := (Q_cost[5] * (x_traj[4, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[5, 5]);
    lambda_costate[4, 6] := (Q_cost[6] * (x_traj[4, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[5, 6]) + (A_mat[7, 6] * lambda_costate[5, 7]);
    lambda_costate[4, 7] := (Q_cost[7] * (x_traj[4, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[5, 6]) + (A_mat[7, 7] * lambda_costate[5, 7]);
    lambda_costate[4, 8] := (Q_cost[8] * (x_traj[4, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[5, 8]);
    lambda_costate[3, 1] := (Q_cost[1] * (x_traj[3, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[4, 1]) + (A_mat[2, 1] * lambda_costate[4, 2]);
    lambda_costate[3, 2] := (Q_cost[2] * (x_traj[3, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[4, 2]) + (A_mat[3, 2] * lambda_costate[4, 3]) + (A_mat[4, 2] * lambda_costate[4, 4]);
    lambda_costate[3, 3] := (Q_cost[3] * (x_traj[3, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[4, 2]) + (A_mat[3, 3] * lambda_costate[4, 3]);
    lambda_costate[3, 4] := (Q_cost[4] * (x_traj[3, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[4, 2]) + (A_mat[4, 4] * lambda_costate[4, 4]);
    lambda_costate[3, 5] := (Q_cost[5] * (x_traj[3, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[4, 5]);
    lambda_costate[3, 6] := (Q_cost[6] * (x_traj[3, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[4, 6]) + (A_mat[7, 6] * lambda_costate[4, 7]);
    lambda_costate[3, 7] := (Q_cost[7] * (x_traj[3, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[4, 6]) + (A_mat[7, 7] * lambda_costate[4, 7]);
    lambda_costate[3, 8] := (Q_cost[8] * (x_traj[3, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[4, 8]);
    lambda_costate[2, 1] := (Q_cost[1] * (x_traj[2, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[3, 1]) + (A_mat[2, 1] * lambda_costate[3, 2]);
    lambda_costate[2, 2] := (Q_cost[2] * (x_traj[2, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[3, 2]) + (A_mat[3, 2] * lambda_costate[3, 3]) + (A_mat[4, 2] * lambda_costate[3, 4]);
    lambda_costate[2, 3] := (Q_cost[3] * (x_traj[2, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[3, 2]) + (A_mat[3, 3] * lambda_costate[3, 3]);
    lambda_costate[2, 4] := (Q_cost[4] * (x_traj[2, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[3, 2]) + (A_mat[4, 4] * lambda_costate[3, 4]);
    lambda_costate[2, 5] := (Q_cost[5] * (x_traj[2, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[3, 5]);
    lambda_costate[2, 6] := (Q_cost[6] * (x_traj[2, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[3, 6]) + (A_mat[7, 6] * lambda_costate[3, 7]);
    lambda_costate[2, 7] := (Q_cost[7] * (x_traj[2, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[3, 6]) + (A_mat[7, 7] * lambda_costate[3, 7]);
    lambda_costate[2, 8] := (Q_cost[8] * (x_traj[2, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[3, 8]);
    lambda_costate[1, 1] := (Q_cost[1] * (x_traj[1, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[2, 1]) + (A_mat[2, 1] * lambda_costate[2, 2]);
    lambda_costate[1, 2] := (Q_cost[2] * (x_traj[1, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[2, 2]) + (A_mat[3, 2] * lambda_costate[2, 3]) + (A_mat[4, 2] * lambda_costate[2, 4]);
    lambda_costate[1, 3] := (Q_cost[3] * (x_traj[1, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[2, 2]) + (A_mat[3, 3] * lambda_costate[2, 3]);
    lambda_costate[1, 4] := (Q_cost[4] * (x_traj[1, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[2, 2]) + (A_mat[4, 4] * lambda_costate[2, 4]);
    lambda_costate[1, 5] := (Q_cost[5] * (x_traj[1, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[2, 5]);
    lambda_costate[1, 6] := (Q_cost[6] * (x_traj[1, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[2, 6]) + (A_mat[7, 6] * lambda_costate[2, 7]);
    lambda_costate[1, 7] := (Q_cost[7] * (x_traj[1, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[2, 6]) + (A_mat[7, 7] * lambda_costate[2, 7]);
    lambda_costate[1, 8] := (Q_cost[8] * (x_traj[1, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[2, 8]);
    lambda_costate[0, 1] := (Q_cost[1] * (x_traj[0, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[1, 1]) + (A_mat[2, 1] * lambda_costate[1, 2]);
    lambda_costate[0, 2] := (Q_cost[2] * (x_traj[0, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[1, 2]) + (A_mat[3, 2] * lambda_costate[1, 3]) + (A_mat[4, 2] * lambda_costate[1, 4]);
    lambda_costate[0, 3] := (Q_cost[3] * (x_traj[0, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[1, 2]) + (A_mat[3, 3] * lambda_costate[1, 3]);
    lambda_costate[0, 4] := (Q_cost[4] * (x_traj[0, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[1, 2]) + (A_mat[4, 4] * lambda_costate[1, 4]);
    lambda_costate[0, 5] := (Q_cost[5] * (x_traj[0, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[1, 5]);
    lambda_costate[0, 6] := (Q_cost[6] * (x_traj[0, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[1, 6]) + (A_mat[7, 6] * lambda_costate[1, 7]);
    lambda_costate[0, 7] := (Q_cost[7] * (x_traj[0, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[1, 6]) + (A_mat[7, 7] * lambda_costate[1, 7]);
    lambda_costate[0, 8] := (Q_cost[8] * (x_traj[0, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[1, 8]);

    (* Step 1.4: Gradient Evaluation & Projected Actuator Update: grad_u = R*u + B^T*lambda *)
    grad_u[0, 1] := (R_cost[1] * u_traj[0, 1]) + (B_mat[1, 1] * lambda_costate[1, 1]);
    u_traj[0, 1] := LIMIT(u_min[1], u_traj[0, 1] - (rMPCGradStep * grad_u[0, 1]), u_max[1]);
    grad_u[0, 2] := (R_cost[2] * u_traj[0, 2]) + (B_mat[2, 2] * lambda_costate[1, 2]) + (B_mat[3, 2] * lambda_costate[1, 3]);
    u_traj[0, 2] := LIMIT(u_min[2], u_traj[0, 2] - (rMPCGradStep * grad_u[0, 2]), u_max[2]);
    grad_u[0, 3] := (R_cost[3] * u_traj[0, 3]) + (B_mat[2, 3] * lambda_costate[1, 2]);
    u_traj[0, 3] := LIMIT(u_min[3], u_traj[0, 3] - (rMPCGradStep * grad_u[0, 3]), u_max[3]);
    grad_u[0, 4] := (R_cost[4] * u_traj[0, 4]) + (B_mat[2, 4] * lambda_costate[1, 2]) + (B_mat[4, 4] * lambda_costate[1, 4]);
    u_traj[0, 4] := LIMIT(u_min[4], u_traj[0, 4] - (rMPCGradStep * grad_u[0, 4]), u_max[4]);
    grad_u[0, 5] := (R_cost[5] * u_traj[0, 5]) + (B_mat[5, 5] * lambda_costate[1, 5]);
    u_traj[0, 5] := LIMIT(u_min[5], u_traj[0, 5] - (rMPCGradStep * grad_u[0, 5]), u_max[5]);
    grad_u[0, 6] := (R_cost[6] * u_traj[0, 6]) + (B_mat[6, 6] * lambda_costate[1, 6]) + (B_mat[7, 6] * lambda_costate[1, 7]);
    u_traj[0, 6] := LIMIT(u_min[6], u_traj[0, 6] - (rMPCGradStep * grad_u[0, 6]), u_max[6]);
    grad_u[1, 1] := (R_cost[1] * u_traj[1, 1]) + (B_mat[1, 1] * lambda_costate[2, 1]);
    u_traj[1, 1] := LIMIT(u_min[1], u_traj[1, 1] - (rMPCGradStep * grad_u[1, 1]), u_max[1]);
    grad_u[1, 2] := (R_cost[2] * u_traj[1, 2]) + (B_mat[2, 2] * lambda_costate[2, 2]) + (B_mat[3, 2] * lambda_costate[2, 3]);
    u_traj[1, 2] := LIMIT(u_min[2], u_traj[1, 2] - (rMPCGradStep * grad_u[1, 2]), u_max[2]);
    grad_u[1, 3] := (R_cost[3] * u_traj[1, 3]) + (B_mat[2, 3] * lambda_costate[2, 2]);
    u_traj[1, 3] := LIMIT(u_min[3], u_traj[1, 3] - (rMPCGradStep * grad_u[1, 3]), u_max[3]);
    grad_u[1, 4] := (R_cost[4] * u_traj[1, 4]) + (B_mat[2, 4] * lambda_costate[2, 2]) + (B_mat[4, 4] * lambda_costate[2, 4]);
    u_traj[1, 4] := LIMIT(u_min[4], u_traj[1, 4] - (rMPCGradStep * grad_u[1, 4]), u_max[4]);
    grad_u[1, 5] := (R_cost[5] * u_traj[1, 5]) + (B_mat[5, 5] * lambda_costate[2, 5]);
    u_traj[1, 5] := LIMIT(u_min[5], u_traj[1, 5] - (rMPCGradStep * grad_u[1, 5]), u_max[5]);
    grad_u[1, 6] := (R_cost[6] * u_traj[1, 6]) + (B_mat[6, 6] * lambda_costate[2, 6]) + (B_mat[7, 6] * lambda_costate[2, 7]);
    u_traj[1, 6] := LIMIT(u_min[6], u_traj[1, 6] - (rMPCGradStep * grad_u[1, 6]), u_max[6]);
    grad_u[2, 1] := (R_cost[1] * u_traj[2, 1]) + (B_mat[1, 1] * lambda_costate[3, 1]);
    u_traj[2, 1] := LIMIT(u_min[1], u_traj[2, 1] - (rMPCGradStep * grad_u[2, 1]), u_max[1]);
    grad_u[2, 2] := (R_cost[2] * u_traj[2, 2]) + (B_mat[2, 2] * lambda_costate[3, 2]) + (B_mat[3, 2] * lambda_costate[3, 3]);
    u_traj[2, 2] := LIMIT(u_min[2], u_traj[2, 2] - (rMPCGradStep * grad_u[2, 2]), u_max[2]);
    grad_u[2, 3] := (R_cost[3] * u_traj[2, 3]) + (B_mat[2, 3] * lambda_costate[3, 2]);
    u_traj[2, 3] := LIMIT(u_min[3], u_traj[2, 3] - (rMPCGradStep * grad_u[2, 3]), u_max[3]);
    grad_u[2, 4] := (R_cost[4] * u_traj[2, 4]) + (B_mat[2, 4] * lambda_costate[3, 2]) + (B_mat[4, 4] * lambda_costate[3, 4]);
    u_traj[2, 4] := LIMIT(u_min[4], u_traj[2, 4] - (rMPCGradStep * grad_u[2, 4]), u_max[4]);
    grad_u[2, 5] := (R_cost[5] * u_traj[2, 5]) + (B_mat[5, 5] * lambda_costate[3, 5]);
    u_traj[2, 5] := LIMIT(u_min[5], u_traj[2, 5] - (rMPCGradStep * grad_u[2, 5]), u_max[5]);
    grad_u[2, 6] := (R_cost[6] * u_traj[2, 6]) + (B_mat[6, 6] * lambda_costate[3, 6]) + (B_mat[7, 6] * lambda_costate[3, 7]);
    u_traj[2, 6] := LIMIT(u_min[6], u_traj[2, 6] - (rMPCGradStep * grad_u[2, 6]), u_max[6]);
    grad_u[3, 1] := (R_cost[1] * u_traj[3, 1]) + (B_mat[1, 1] * lambda_costate[4, 1]);
    u_traj[3, 1] := LIMIT(u_min[1], u_traj[3, 1] - (rMPCGradStep * grad_u[3, 1]), u_max[1]);
    grad_u[3, 2] := (R_cost[2] * u_traj[3, 2]) + (B_mat[2, 2] * lambda_costate[4, 2]) + (B_mat[3, 2] * lambda_costate[4, 3]);
    u_traj[3, 2] := LIMIT(u_min[2], u_traj[3, 2] - (rMPCGradStep * grad_u[3, 2]), u_max[2]);
    grad_u[3, 3] := (R_cost[3] * u_traj[3, 3]) + (B_mat[2, 3] * lambda_costate[4, 2]);
    u_traj[3, 3] := LIMIT(u_min[3], u_traj[3, 3] - (rMPCGradStep * grad_u[3, 3]), u_max[3]);
    grad_u[3, 4] := (R_cost[4] * u_traj[3, 4]) + (B_mat[2, 4] * lambda_costate[4, 2]) + (B_mat[4, 4] * lambda_costate[4, 4]);
    u_traj[3, 4] := LIMIT(u_min[4], u_traj[3, 4] - (rMPCGradStep * grad_u[3, 4]), u_max[4]);
    grad_u[3, 5] := (R_cost[5] * u_traj[3, 5]) + (B_mat[5, 5] * lambda_costate[4, 5]);
    u_traj[3, 5] := LIMIT(u_min[5], u_traj[3, 5] - (rMPCGradStep * grad_u[3, 5]), u_max[5]);
    grad_u[3, 6] := (R_cost[6] * u_traj[3, 6]) + (B_mat[6, 6] * lambda_costate[4, 6]) + (B_mat[7, 6] * lambda_costate[4, 7]);
    u_traj[3, 6] := LIMIT(u_min[6], u_traj[3, 6] - (rMPCGradStep * grad_u[3, 6]), u_max[6]);
    grad_u[4, 1] := (R_cost[1] * u_traj[4, 1]) + (B_mat[1, 1] * lambda_costate[5, 1]);
    u_traj[4, 1] := LIMIT(u_min[1], u_traj[4, 1] - (rMPCGradStep * grad_u[4, 1]), u_max[1]);
    grad_u[4, 2] := (R_cost[2] * u_traj[4, 2]) + (B_mat[2, 2] * lambda_costate[5, 2]) + (B_mat[3, 2] * lambda_costate[5, 3]);
    u_traj[4, 2] := LIMIT(u_min[2], u_traj[4, 2] - (rMPCGradStep * grad_u[4, 2]), u_max[2]);
    grad_u[4, 3] := (R_cost[3] * u_traj[4, 3]) + (B_mat[2, 3] * lambda_costate[5, 2]);
    u_traj[4, 3] := LIMIT(u_min[3], u_traj[4, 3] - (rMPCGradStep * grad_u[4, 3]), u_max[3]);
    grad_u[4, 4] := (R_cost[4] * u_traj[4, 4]) + (B_mat[2, 4] * lambda_costate[5, 2]) + (B_mat[4, 4] * lambda_costate[5, 4]);
    u_traj[4, 4] := LIMIT(u_min[4], u_traj[4, 4] - (rMPCGradStep * grad_u[4, 4]), u_max[4]);
    grad_u[4, 5] := (R_cost[5] * u_traj[4, 5]) + (B_mat[5, 5] * lambda_costate[5, 5]);
    u_traj[4, 5] := LIMIT(u_min[5], u_traj[4, 5] - (rMPCGradStep * grad_u[4, 5]), u_max[5]);
    grad_u[4, 6] := (R_cost[6] * u_traj[4, 6]) + (B_mat[6, 6] * lambda_costate[5, 6]) + (B_mat[7, 6] * lambda_costate[5, 7]);
    u_traj[4, 6] := LIMIT(u_min[6], u_traj[4, 6] - (rMPCGradStep * grad_u[4, 6]), u_max[6]);
    grad_u[5, 1] := (R_cost[1] * u_traj[5, 1]) + (B_mat[1, 1] * lambda_costate[6, 1]);
    u_traj[5, 1] := LIMIT(u_min[1], u_traj[5, 1] - (rMPCGradStep * grad_u[5, 1]), u_max[1]);
    grad_u[5, 2] := (R_cost[2] * u_traj[5, 2]) + (B_mat[2, 2] * lambda_costate[6, 2]) + (B_mat[3, 2] * lambda_costate[6, 3]);
    u_traj[5, 2] := LIMIT(u_min[2], u_traj[5, 2] - (rMPCGradStep * grad_u[5, 2]), u_max[2]);
    grad_u[5, 3] := (R_cost[3] * u_traj[5, 3]) + (B_mat[2, 3] * lambda_costate[6, 2]);
    u_traj[5, 3] := LIMIT(u_min[3], u_traj[5, 3] - (rMPCGradStep * grad_u[5, 3]), u_max[3]);
    grad_u[5, 4] := (R_cost[4] * u_traj[5, 4]) + (B_mat[2, 4] * lambda_costate[6, 2]) + (B_mat[4, 4] * lambda_costate[6, 4]);
    u_traj[5, 4] := LIMIT(u_min[4], u_traj[5, 4] - (rMPCGradStep * grad_u[5, 4]), u_max[4]);
    grad_u[5, 5] := (R_cost[5] * u_traj[5, 5]) + (B_mat[5, 5] * lambda_costate[6, 5]);
    u_traj[5, 5] := LIMIT(u_min[5], u_traj[5, 5] - (rMPCGradStep * grad_u[5, 5]), u_max[5]);
    grad_u[5, 6] := (R_cost[6] * u_traj[5, 6]) + (B_mat[6, 6] * lambda_costate[6, 6]) + (B_mat[7, 6] * lambda_costate[6, 7]);
    u_traj[5, 6] := LIMIT(u_min[6], u_traj[5, 6] - (rMPCGradStep * grad_u[5, 6]), u_max[6]);
    grad_u[6, 1] := (R_cost[1] * u_traj[6, 1]) + (B_mat[1, 1] * lambda_costate[7, 1]);
    u_traj[6, 1] := LIMIT(u_min[1], u_traj[6, 1] - (rMPCGradStep * grad_u[6, 1]), u_max[1]);
    grad_u[6, 2] := (R_cost[2] * u_traj[6, 2]) + (B_mat[2, 2] * lambda_costate[7, 2]) + (B_mat[3, 2] * lambda_costate[7, 3]);
    u_traj[6, 2] := LIMIT(u_min[2], u_traj[6, 2] - (rMPCGradStep * grad_u[6, 2]), u_max[2]);
    grad_u[6, 3] := (R_cost[3] * u_traj[6, 3]) + (B_mat[2, 3] * lambda_costate[7, 2]);
    u_traj[6, 3] := LIMIT(u_min[3], u_traj[6, 3] - (rMPCGradStep * grad_u[6, 3]), u_max[3]);
    grad_u[6, 4] := (R_cost[4] * u_traj[6, 4]) + (B_mat[2, 4] * lambda_costate[7, 2]) + (B_mat[4, 4] * lambda_costate[7, 4]);
    u_traj[6, 4] := LIMIT(u_min[4], u_traj[6, 4] - (rMPCGradStep * grad_u[6, 4]), u_max[4]);
    grad_u[6, 5] := (R_cost[5] * u_traj[6, 5]) + (B_mat[5, 5] * lambda_costate[7, 5]);
    u_traj[6, 5] := LIMIT(u_min[5], u_traj[6, 5] - (rMPCGradStep * grad_u[6, 5]), u_max[5]);
    grad_u[6, 6] := (R_cost[6] * u_traj[6, 6]) + (B_mat[6, 6] * lambda_costate[7, 6]) + (B_mat[7, 6] * lambda_costate[7, 7]);
    u_traj[6, 6] := LIMIT(u_min[6], u_traj[6, 6] - (rMPCGradStep * grad_u[6, 6]), u_max[6]);
    grad_u[7, 1] := (R_cost[1] * u_traj[7, 1]) + (B_mat[1, 1] * lambda_costate[8, 1]);
    u_traj[7, 1] := LIMIT(u_min[1], u_traj[7, 1] - (rMPCGradStep * grad_u[7, 1]), u_max[1]);
    grad_u[7, 2] := (R_cost[2] * u_traj[7, 2]) + (B_mat[2, 2] * lambda_costate[8, 2]) + (B_mat[3, 2] * lambda_costate[8, 3]);
    u_traj[7, 2] := LIMIT(u_min[2], u_traj[7, 2] - (rMPCGradStep * grad_u[7, 2]), u_max[2]);
    grad_u[7, 3] := (R_cost[3] * u_traj[7, 3]) + (B_mat[2, 3] * lambda_costate[8, 2]);
    u_traj[7, 3] := LIMIT(u_min[3], u_traj[7, 3] - (rMPCGradStep * grad_u[7, 3]), u_max[3]);
    grad_u[7, 4] := (R_cost[4] * u_traj[7, 4]) + (B_mat[2, 4] * lambda_costate[8, 2]) + (B_mat[4, 4] * lambda_costate[8, 4]);
    u_traj[7, 4] := LIMIT(u_min[4], u_traj[7, 4] - (rMPCGradStep * grad_u[7, 4]), u_max[4]);
    grad_u[7, 5] := (R_cost[5] * u_traj[7, 5]) + (B_mat[5, 5] * lambda_costate[8, 5]);
    u_traj[7, 5] := LIMIT(u_min[5], u_traj[7, 5] - (rMPCGradStep * grad_u[7, 5]), u_max[5]);
    grad_u[7, 6] := (R_cost[6] * u_traj[7, 6]) + (B_mat[6, 6] * lambda_costate[8, 6]) + (B_mat[7, 6] * lambda_costate[8, 7]);
    u_traj[7, 6] := LIMIT(u_min[6], u_traj[7, 6] - (rMPCGradStep * grad_u[7, 6]), u_max[6]);

    (* -------------------- PGD OPTIMIZATION ITERATION 2 OF 4 -------------------- *)
    (* Step 2.1: Forward State Propagation x_traj[k+1] = A * x_traj[k] + B * u_traj[k] *)
    x_traj[1, 1] := (A_mat[1, 1] * x_traj[0, 1]) + (B_mat[1, 1] * u_traj[0, 1]);
    x_traj[1, 2] := (A_mat[2, 1] * x_traj[0, 1]) + (A_mat[2, 2] * x_traj[0, 2]) + (A_mat[2, 3] * x_traj[0, 3]) + (A_mat[2, 4] * x_traj[0, 4]) + (B_mat[2, 2] * u_traj[0, 2]) + (B_mat[2, 3] * u_traj[0, 3]) + (B_mat[2, 4] * u_traj[0, 4]);
    x_traj[1, 3] := (A_mat[3, 2] * x_traj[0, 2]) + (A_mat[3, 3] * x_traj[0, 3]) + (B_mat[3, 2] * u_traj[0, 2]);
    x_traj[1, 4] := (A_mat[4, 2] * x_traj[0, 2]) + (A_mat[4, 4] * x_traj[0, 4]) + (B_mat[4, 4] * u_traj[0, 4]);
    x_traj[1, 5] := (A_mat[5, 5] * x_traj[0, 5]) + (B_mat[5, 5] * u_traj[0, 5]);
    x_traj[1, 6] := (A_mat[6, 6] * x_traj[0, 6]) + (A_mat[6, 7] * x_traj[0, 7]) + (B_mat[6, 6] * u_traj[0, 6]);
    x_traj[1, 7] := (A_mat[7, 6] * x_traj[0, 6]) + (A_mat[7, 7] * x_traj[0, 7]) + (B_mat[7, 6] * u_traj[0, 6]);
    x_traj[1, 8] := (A_mat[8, 8] * x_traj[0, 8]);
    x_traj[2, 1] := (A_mat[1, 1] * x_traj[1, 1]) + (B_mat[1, 1] * u_traj[1, 1]);
    x_traj[2, 2] := (A_mat[2, 1] * x_traj[1, 1]) + (A_mat[2, 2] * x_traj[1, 2]) + (A_mat[2, 3] * x_traj[1, 3]) + (A_mat[2, 4] * x_traj[1, 4]) + (B_mat[2, 2] * u_traj[1, 2]) + (B_mat[2, 3] * u_traj[1, 3]) + (B_mat[2, 4] * u_traj[1, 4]);
    x_traj[2, 3] := (A_mat[3, 2] * x_traj[1, 2]) + (A_mat[3, 3] * x_traj[1, 3]) + (B_mat[3, 2] * u_traj[1, 2]);
    x_traj[2, 4] := (A_mat[4, 2] * x_traj[1, 2]) + (A_mat[4, 4] * x_traj[1, 4]) + (B_mat[4, 4] * u_traj[1, 4]);
    x_traj[2, 5] := (A_mat[5, 5] * x_traj[1, 5]) + (B_mat[5, 5] * u_traj[1, 5]);
    x_traj[2, 6] := (A_mat[6, 6] * x_traj[1, 6]) + (A_mat[6, 7] * x_traj[1, 7]) + (B_mat[6, 6] * u_traj[1, 6]);
    x_traj[2, 7] := (A_mat[7, 6] * x_traj[1, 6]) + (A_mat[7, 7] * x_traj[1, 7]) + (B_mat[7, 6] * u_traj[1, 6]);
    x_traj[2, 8] := (A_mat[8, 8] * x_traj[1, 8]);
    x_traj[3, 1] := (A_mat[1, 1] * x_traj[2, 1]) + (B_mat[1, 1] * u_traj[2, 1]);
    x_traj[3, 2] := (A_mat[2, 1] * x_traj[2, 1]) + (A_mat[2, 2] * x_traj[2, 2]) + (A_mat[2, 3] * x_traj[2, 3]) + (A_mat[2, 4] * x_traj[2, 4]) + (B_mat[2, 2] * u_traj[2, 2]) + (B_mat[2, 3] * u_traj[2, 3]) + (B_mat[2, 4] * u_traj[2, 4]);
    x_traj[3, 3] := (A_mat[3, 2] * x_traj[2, 2]) + (A_mat[3, 3] * x_traj[2, 3]) + (B_mat[3, 2] * u_traj[2, 2]);
    x_traj[3, 4] := (A_mat[4, 2] * x_traj[2, 2]) + (A_mat[4, 4] * x_traj[2, 4]) + (B_mat[4, 4] * u_traj[2, 4]);
    x_traj[3, 5] := (A_mat[5, 5] * x_traj[2, 5]) + (B_mat[5, 5] * u_traj[2, 5]);
    x_traj[3, 6] := (A_mat[6, 6] * x_traj[2, 6]) + (A_mat[6, 7] * x_traj[2, 7]) + (B_mat[6, 6] * u_traj[2, 6]);
    x_traj[3, 7] := (A_mat[7, 6] * x_traj[2, 6]) + (A_mat[7, 7] * x_traj[2, 7]) + (B_mat[7, 6] * u_traj[2, 6]);
    x_traj[3, 8] := (A_mat[8, 8] * x_traj[2, 8]);
    x_traj[4, 1] := (A_mat[1, 1] * x_traj[3, 1]) + (B_mat[1, 1] * u_traj[3, 1]);
    x_traj[4, 2] := (A_mat[2, 1] * x_traj[3, 1]) + (A_mat[2, 2] * x_traj[3, 2]) + (A_mat[2, 3] * x_traj[3, 3]) + (A_mat[2, 4] * x_traj[3, 4]) + (B_mat[2, 2] * u_traj[3, 2]) + (B_mat[2, 3] * u_traj[3, 3]) + (B_mat[2, 4] * u_traj[3, 4]);
    x_traj[4, 3] := (A_mat[3, 2] * x_traj[3, 2]) + (A_mat[3, 3] * x_traj[3, 3]) + (B_mat[3, 2] * u_traj[3, 2]);
    x_traj[4, 4] := (A_mat[4, 2] * x_traj[3, 2]) + (A_mat[4, 4] * x_traj[3, 4]) + (B_mat[4, 4] * u_traj[3, 4]);
    x_traj[4, 5] := (A_mat[5, 5] * x_traj[3, 5]) + (B_mat[5, 5] * u_traj[3, 5]);
    x_traj[4, 6] := (A_mat[6, 6] * x_traj[3, 6]) + (A_mat[6, 7] * x_traj[3, 7]) + (B_mat[6, 6] * u_traj[3, 6]);
    x_traj[4, 7] := (A_mat[7, 6] * x_traj[3, 6]) + (A_mat[7, 7] * x_traj[3, 7]) + (B_mat[7, 6] * u_traj[3, 6]);
    x_traj[4, 8] := (A_mat[8, 8] * x_traj[3, 8]);
    x_traj[5, 1] := (A_mat[1, 1] * x_traj[4, 1]) + (B_mat[1, 1] * u_traj[4, 1]);
    x_traj[5, 2] := (A_mat[2, 1] * x_traj[4, 1]) + (A_mat[2, 2] * x_traj[4, 2]) + (A_mat[2, 3] * x_traj[4, 3]) + (A_mat[2, 4] * x_traj[4, 4]) + (B_mat[2, 2] * u_traj[4, 2]) + (B_mat[2, 3] * u_traj[4, 3]) + (B_mat[2, 4] * u_traj[4, 4]);
    x_traj[5, 3] := (A_mat[3, 2] * x_traj[4, 2]) + (A_mat[3, 3] * x_traj[4, 3]) + (B_mat[3, 2] * u_traj[4, 2]);
    x_traj[5, 4] := (A_mat[4, 2] * x_traj[4, 2]) + (A_mat[4, 4] * x_traj[4, 4]) + (B_mat[4, 4] * u_traj[4, 4]);
    x_traj[5, 5] := (A_mat[5, 5] * x_traj[4, 5]) + (B_mat[5, 5] * u_traj[4, 5]);
    x_traj[5, 6] := (A_mat[6, 6] * x_traj[4, 6]) + (A_mat[6, 7] * x_traj[4, 7]) + (B_mat[6, 6] * u_traj[4, 6]);
    x_traj[5, 7] := (A_mat[7, 6] * x_traj[4, 6]) + (A_mat[7, 7] * x_traj[4, 7]) + (B_mat[7, 6] * u_traj[4, 6]);
    x_traj[5, 8] := (A_mat[8, 8] * x_traj[4, 8]);
    x_traj[6, 1] := (A_mat[1, 1] * x_traj[5, 1]) + (B_mat[1, 1] * u_traj[5, 1]);
    x_traj[6, 2] := (A_mat[2, 1] * x_traj[5, 1]) + (A_mat[2, 2] * x_traj[5, 2]) + (A_mat[2, 3] * x_traj[5, 3]) + (A_mat[2, 4] * x_traj[5, 4]) + (B_mat[2, 2] * u_traj[5, 2]) + (B_mat[2, 3] * u_traj[5, 3]) + (B_mat[2, 4] * u_traj[5, 4]);
    x_traj[6, 3] := (A_mat[3, 2] * x_traj[5, 2]) + (A_mat[3, 3] * x_traj[5, 3]) + (B_mat[3, 2] * u_traj[5, 2]);
    x_traj[6, 4] := (A_mat[4, 2] * x_traj[5, 2]) + (A_mat[4, 4] * x_traj[5, 4]) + (B_mat[4, 4] * u_traj[5, 4]);
    x_traj[6, 5] := (A_mat[5, 5] * x_traj[5, 5]) + (B_mat[5, 5] * u_traj[5, 5]);
    x_traj[6, 6] := (A_mat[6, 6] * x_traj[5, 6]) + (A_mat[6, 7] * x_traj[5, 7]) + (B_mat[6, 6] * u_traj[5, 6]);
    x_traj[6, 7] := (A_mat[7, 6] * x_traj[5, 6]) + (A_mat[7, 7] * x_traj[5, 7]) + (B_mat[7, 6] * u_traj[5, 6]);
    x_traj[6, 8] := (A_mat[8, 8] * x_traj[5, 8]);
    x_traj[7, 1] := (A_mat[1, 1] * x_traj[6, 1]) + (B_mat[1, 1] * u_traj[6, 1]);
    x_traj[7, 2] := (A_mat[2, 1] * x_traj[6, 1]) + (A_mat[2, 2] * x_traj[6, 2]) + (A_mat[2, 3] * x_traj[6, 3]) + (A_mat[2, 4] * x_traj[6, 4]) + (B_mat[2, 2] * u_traj[6, 2]) + (B_mat[2, 3] * u_traj[6, 3]) + (B_mat[2, 4] * u_traj[6, 4]);
    x_traj[7, 3] := (A_mat[3, 2] * x_traj[6, 2]) + (A_mat[3, 3] * x_traj[6, 3]) + (B_mat[3, 2] * u_traj[6, 2]);
    x_traj[7, 4] := (A_mat[4, 2] * x_traj[6, 2]) + (A_mat[4, 4] * x_traj[6, 4]) + (B_mat[4, 4] * u_traj[6, 4]);
    x_traj[7, 5] := (A_mat[5, 5] * x_traj[6, 5]) + (B_mat[5, 5] * u_traj[6, 5]);
    x_traj[7, 6] := (A_mat[6, 6] * x_traj[6, 6]) + (A_mat[6, 7] * x_traj[6, 7]) + (B_mat[6, 6] * u_traj[6, 6]);
    x_traj[7, 7] := (A_mat[7, 6] * x_traj[6, 6]) + (A_mat[7, 7] * x_traj[6, 7]) + (B_mat[7, 6] * u_traj[6, 6]);
    x_traj[7, 8] := (A_mat[8, 8] * x_traj[6, 8]);
    x_traj[8, 1] := (A_mat[1, 1] * x_traj[7, 1]) + (B_mat[1, 1] * u_traj[7, 1]);
    x_traj[8, 2] := (A_mat[2, 1] * x_traj[7, 1]) + (A_mat[2, 2] * x_traj[7, 2]) + (A_mat[2, 3] * x_traj[7, 3]) + (A_mat[2, 4] * x_traj[7, 4]) + (B_mat[2, 2] * u_traj[7, 2]) + (B_mat[2, 3] * u_traj[7, 3]) + (B_mat[2, 4] * u_traj[7, 4]);
    x_traj[8, 3] := (A_mat[3, 2] * x_traj[7, 2]) + (A_mat[3, 3] * x_traj[7, 3]) + (B_mat[3, 2] * u_traj[7, 2]);
    x_traj[8, 4] := (A_mat[4, 2] * x_traj[7, 2]) + (A_mat[4, 4] * x_traj[7, 4]) + (B_mat[4, 4] * u_traj[7, 4]);
    x_traj[8, 5] := (A_mat[5, 5] * x_traj[7, 5]) + (B_mat[5, 5] * u_traj[7, 5]);
    x_traj[8, 6] := (A_mat[6, 6] * x_traj[7, 6]) + (A_mat[6, 7] * x_traj[7, 7]) + (B_mat[6, 6] * u_traj[7, 6]);
    x_traj[8, 7] := (A_mat[7, 6] * x_traj[7, 6]) + (A_mat[7, 7] * x_traj[7, 7]) + (B_mat[7, 6] * u_traj[7, 6]);
    x_traj[8, 8] := (A_mat[8, 8] * x_traj[7, 8]);

    (* Step 2.2: Terminal Costate Evaluation at Horizon N=8: lambda[8] = P * (x[8] - x_ref) *)
    lambda_costate[8, 1] := P_term[1] * (x_traj[8, 1] - x_ref[1]);
    lambda_costate[8, 2] := P_term[2] * (x_traj[8, 2] - x_ref[2]);
    lambda_costate[8, 3] := P_term[3] * (x_traj[8, 3] - x_ref[3]);
    lambda_costate[8, 4] := P_term[4] * (x_traj[8, 4] - x_ref[4]);
    lambda_costate[8, 5] := P_term[5] * (x_traj[8, 5] - x_ref[5]);
    lambda_costate[8, 6] := P_term[6] * (x_traj[8, 6] - x_ref[6]);
    lambda_costate[8, 7] := P_term[7] * (x_traj[8, 7] - x_ref[7]);
    lambda_costate[8, 8] := P_term[8] * (x_traj[8, 8] - x_ref[8]);

    (* Step 2.3: Backward Adjoint Costate Propagation: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
    lambda_costate[7, 1] := (Q_cost[1] * (x_traj[7, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[8, 1]) + (A_mat[2, 1] * lambda_costate[8, 2]);
    lambda_costate[7, 2] := (Q_cost[2] * (x_traj[7, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[8, 2]) + (A_mat[3, 2] * lambda_costate[8, 3]) + (A_mat[4, 2] * lambda_costate[8, 4]);
    lambda_costate[7, 3] := (Q_cost[3] * (x_traj[7, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[8, 2]) + (A_mat[3, 3] * lambda_costate[8, 3]);
    lambda_costate[7, 4] := (Q_cost[4] * (x_traj[7, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[8, 2]) + (A_mat[4, 4] * lambda_costate[8, 4]);
    lambda_costate[7, 5] := (Q_cost[5] * (x_traj[7, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[8, 5]);
    lambda_costate[7, 6] := (Q_cost[6] * (x_traj[7, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[8, 6]) + (A_mat[7, 6] * lambda_costate[8, 7]);
    lambda_costate[7, 7] := (Q_cost[7] * (x_traj[7, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[8, 6]) + (A_mat[7, 7] * lambda_costate[8, 7]);
    lambda_costate[7, 8] := (Q_cost[8] * (x_traj[7, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[8, 8]);
    lambda_costate[6, 1] := (Q_cost[1] * (x_traj[6, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[7, 1]) + (A_mat[2, 1] * lambda_costate[7, 2]);
    lambda_costate[6, 2] := (Q_cost[2] * (x_traj[6, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[7, 2]) + (A_mat[3, 2] * lambda_costate[7, 3]) + (A_mat[4, 2] * lambda_costate[7, 4]);
    lambda_costate[6, 3] := (Q_cost[3] * (x_traj[6, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[7, 2]) + (A_mat[3, 3] * lambda_costate[7, 3]);
    lambda_costate[6, 4] := (Q_cost[4] * (x_traj[6, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[7, 2]) + (A_mat[4, 4] * lambda_costate[7, 4]);
    lambda_costate[6, 5] := (Q_cost[5] * (x_traj[6, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[7, 5]);
    lambda_costate[6, 6] := (Q_cost[6] * (x_traj[6, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[7, 6]) + (A_mat[7, 6] * lambda_costate[7, 7]);
    lambda_costate[6, 7] := (Q_cost[7] * (x_traj[6, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[7, 6]) + (A_mat[7, 7] * lambda_costate[7, 7]);
    lambda_costate[6, 8] := (Q_cost[8] * (x_traj[6, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[7, 8]);
    lambda_costate[5, 1] := (Q_cost[1] * (x_traj[5, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[6, 1]) + (A_mat[2, 1] * lambda_costate[6, 2]);
    lambda_costate[5, 2] := (Q_cost[2] * (x_traj[5, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[6, 2]) + (A_mat[3, 2] * lambda_costate[6, 3]) + (A_mat[4, 2] * lambda_costate[6, 4]);
    lambda_costate[5, 3] := (Q_cost[3] * (x_traj[5, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[6, 2]) + (A_mat[3, 3] * lambda_costate[6, 3]);
    lambda_costate[5, 4] := (Q_cost[4] * (x_traj[5, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[6, 2]) + (A_mat[4, 4] * lambda_costate[6, 4]);
    lambda_costate[5, 5] := (Q_cost[5] * (x_traj[5, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[6, 5]);
    lambda_costate[5, 6] := (Q_cost[6] * (x_traj[5, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[6, 6]) + (A_mat[7, 6] * lambda_costate[6, 7]);
    lambda_costate[5, 7] := (Q_cost[7] * (x_traj[5, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[6, 6]) + (A_mat[7, 7] * lambda_costate[6, 7]);
    lambda_costate[5, 8] := (Q_cost[8] * (x_traj[5, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[6, 8]);
    lambda_costate[4, 1] := (Q_cost[1] * (x_traj[4, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[5, 1]) + (A_mat[2, 1] * lambda_costate[5, 2]);
    lambda_costate[4, 2] := (Q_cost[2] * (x_traj[4, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[5, 2]) + (A_mat[3, 2] * lambda_costate[5, 3]) + (A_mat[4, 2] * lambda_costate[5, 4]);
    lambda_costate[4, 3] := (Q_cost[3] * (x_traj[4, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[5, 2]) + (A_mat[3, 3] * lambda_costate[5, 3]);
    lambda_costate[4, 4] := (Q_cost[4] * (x_traj[4, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[5, 2]) + (A_mat[4, 4] * lambda_costate[5, 4]);
    lambda_costate[4, 5] := (Q_cost[5] * (x_traj[4, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[5, 5]);
    lambda_costate[4, 6] := (Q_cost[6] * (x_traj[4, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[5, 6]) + (A_mat[7, 6] * lambda_costate[5, 7]);
    lambda_costate[4, 7] := (Q_cost[7] * (x_traj[4, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[5, 6]) + (A_mat[7, 7] * lambda_costate[5, 7]);
    lambda_costate[4, 8] := (Q_cost[8] * (x_traj[4, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[5, 8]);
    lambda_costate[3, 1] := (Q_cost[1] * (x_traj[3, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[4, 1]) + (A_mat[2, 1] * lambda_costate[4, 2]);
    lambda_costate[3, 2] := (Q_cost[2] * (x_traj[3, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[4, 2]) + (A_mat[3, 2] * lambda_costate[4, 3]) + (A_mat[4, 2] * lambda_costate[4, 4]);
    lambda_costate[3, 3] := (Q_cost[3] * (x_traj[3, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[4, 2]) + (A_mat[3, 3] * lambda_costate[4, 3]);
    lambda_costate[3, 4] := (Q_cost[4] * (x_traj[3, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[4, 2]) + (A_mat[4, 4] * lambda_costate[4, 4]);
    lambda_costate[3, 5] := (Q_cost[5] * (x_traj[3, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[4, 5]);
    lambda_costate[3, 6] := (Q_cost[6] * (x_traj[3, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[4, 6]) + (A_mat[7, 6] * lambda_costate[4, 7]);
    lambda_costate[3, 7] := (Q_cost[7] * (x_traj[3, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[4, 6]) + (A_mat[7, 7] * lambda_costate[4, 7]);
    lambda_costate[3, 8] := (Q_cost[8] * (x_traj[3, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[4, 8]);
    lambda_costate[2, 1] := (Q_cost[1] * (x_traj[2, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[3, 1]) + (A_mat[2, 1] * lambda_costate[3, 2]);
    lambda_costate[2, 2] := (Q_cost[2] * (x_traj[2, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[3, 2]) + (A_mat[3, 2] * lambda_costate[3, 3]) + (A_mat[4, 2] * lambda_costate[3, 4]);
    lambda_costate[2, 3] := (Q_cost[3] * (x_traj[2, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[3, 2]) + (A_mat[3, 3] * lambda_costate[3, 3]);
    lambda_costate[2, 4] := (Q_cost[4] * (x_traj[2, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[3, 2]) + (A_mat[4, 4] * lambda_costate[3, 4]);
    lambda_costate[2, 5] := (Q_cost[5] * (x_traj[2, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[3, 5]);
    lambda_costate[2, 6] := (Q_cost[6] * (x_traj[2, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[3, 6]) + (A_mat[7, 6] * lambda_costate[3, 7]);
    lambda_costate[2, 7] := (Q_cost[7] * (x_traj[2, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[3, 6]) + (A_mat[7, 7] * lambda_costate[3, 7]);
    lambda_costate[2, 8] := (Q_cost[8] * (x_traj[2, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[3, 8]);
    lambda_costate[1, 1] := (Q_cost[1] * (x_traj[1, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[2, 1]) + (A_mat[2, 1] * lambda_costate[2, 2]);
    lambda_costate[1, 2] := (Q_cost[2] * (x_traj[1, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[2, 2]) + (A_mat[3, 2] * lambda_costate[2, 3]) + (A_mat[4, 2] * lambda_costate[2, 4]);
    lambda_costate[1, 3] := (Q_cost[3] * (x_traj[1, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[2, 2]) + (A_mat[3, 3] * lambda_costate[2, 3]);
    lambda_costate[1, 4] := (Q_cost[4] * (x_traj[1, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[2, 2]) + (A_mat[4, 4] * lambda_costate[2, 4]);
    lambda_costate[1, 5] := (Q_cost[5] * (x_traj[1, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[2, 5]);
    lambda_costate[1, 6] := (Q_cost[6] * (x_traj[1, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[2, 6]) + (A_mat[7, 6] * lambda_costate[2, 7]);
    lambda_costate[1, 7] := (Q_cost[7] * (x_traj[1, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[2, 6]) + (A_mat[7, 7] * lambda_costate[2, 7]);
    lambda_costate[1, 8] := (Q_cost[8] * (x_traj[1, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[2, 8]);
    lambda_costate[0, 1] := (Q_cost[1] * (x_traj[0, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[1, 1]) + (A_mat[2, 1] * lambda_costate[1, 2]);
    lambda_costate[0, 2] := (Q_cost[2] * (x_traj[0, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[1, 2]) + (A_mat[3, 2] * lambda_costate[1, 3]) + (A_mat[4, 2] * lambda_costate[1, 4]);
    lambda_costate[0, 3] := (Q_cost[3] * (x_traj[0, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[1, 2]) + (A_mat[3, 3] * lambda_costate[1, 3]);
    lambda_costate[0, 4] := (Q_cost[4] * (x_traj[0, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[1, 2]) + (A_mat[4, 4] * lambda_costate[1, 4]);
    lambda_costate[0, 5] := (Q_cost[5] * (x_traj[0, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[1, 5]);
    lambda_costate[0, 6] := (Q_cost[6] * (x_traj[0, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[1, 6]) + (A_mat[7, 6] * lambda_costate[1, 7]);
    lambda_costate[0, 7] := (Q_cost[7] * (x_traj[0, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[1, 6]) + (A_mat[7, 7] * lambda_costate[1, 7]);
    lambda_costate[0, 8] := (Q_cost[8] * (x_traj[0, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[1, 8]);

    (* Step 2.4: Gradient Evaluation & Projected Actuator Update: grad_u = R*u + B^T*lambda *)
    grad_u[0, 1] := (R_cost[1] * u_traj[0, 1]) + (B_mat[1, 1] * lambda_costate[1, 1]);
    u_traj[0, 1] := LIMIT(u_min[1], u_traj[0, 1] - (rMPCGradStep * grad_u[0, 1]), u_max[1]);
    grad_u[0, 2] := (R_cost[2] * u_traj[0, 2]) + (B_mat[2, 2] * lambda_costate[1, 2]) + (B_mat[3, 2] * lambda_costate[1, 3]);
    u_traj[0, 2] := LIMIT(u_min[2], u_traj[0, 2] - (rMPCGradStep * grad_u[0, 2]), u_max[2]);
    grad_u[0, 3] := (R_cost[3] * u_traj[0, 3]) + (B_mat[2, 3] * lambda_costate[1, 2]);
    u_traj[0, 3] := LIMIT(u_min[3], u_traj[0, 3] - (rMPCGradStep * grad_u[0, 3]), u_max[3]);
    grad_u[0, 4] := (R_cost[4] * u_traj[0, 4]) + (B_mat[2, 4] * lambda_costate[1, 2]) + (B_mat[4, 4] * lambda_costate[1, 4]);
    u_traj[0, 4] := LIMIT(u_min[4], u_traj[0, 4] - (rMPCGradStep * grad_u[0, 4]), u_max[4]);
    grad_u[0, 5] := (R_cost[5] * u_traj[0, 5]) + (B_mat[5, 5] * lambda_costate[1, 5]);
    u_traj[0, 5] := LIMIT(u_min[5], u_traj[0, 5] - (rMPCGradStep * grad_u[0, 5]), u_max[5]);
    grad_u[0, 6] := (R_cost[6] * u_traj[0, 6]) + (B_mat[6, 6] * lambda_costate[1, 6]) + (B_mat[7, 6] * lambda_costate[1, 7]);
    u_traj[0, 6] := LIMIT(u_min[6], u_traj[0, 6] - (rMPCGradStep * grad_u[0, 6]), u_max[6]);
    grad_u[1, 1] := (R_cost[1] * u_traj[1, 1]) + (B_mat[1, 1] * lambda_costate[2, 1]);
    u_traj[1, 1] := LIMIT(u_min[1], u_traj[1, 1] - (rMPCGradStep * grad_u[1, 1]), u_max[1]);
    grad_u[1, 2] := (R_cost[2] * u_traj[1, 2]) + (B_mat[2, 2] * lambda_costate[2, 2]) + (B_mat[3, 2] * lambda_costate[2, 3]);
    u_traj[1, 2] := LIMIT(u_min[2], u_traj[1, 2] - (rMPCGradStep * grad_u[1, 2]), u_max[2]);
    grad_u[1, 3] := (R_cost[3] * u_traj[1, 3]) + (B_mat[2, 3] * lambda_costate[2, 2]);
    u_traj[1, 3] := LIMIT(u_min[3], u_traj[1, 3] - (rMPCGradStep * grad_u[1, 3]), u_max[3]);
    grad_u[1, 4] := (R_cost[4] * u_traj[1, 4]) + (B_mat[2, 4] * lambda_costate[2, 2]) + (B_mat[4, 4] * lambda_costate[2, 4]);
    u_traj[1, 4] := LIMIT(u_min[4], u_traj[1, 4] - (rMPCGradStep * grad_u[1, 4]), u_max[4]);
    grad_u[1, 5] := (R_cost[5] * u_traj[1, 5]) + (B_mat[5, 5] * lambda_costate[2, 5]);
    u_traj[1, 5] := LIMIT(u_min[5], u_traj[1, 5] - (rMPCGradStep * grad_u[1, 5]), u_max[5]);
    grad_u[1, 6] := (R_cost[6] * u_traj[1, 6]) + (B_mat[6, 6] * lambda_costate[2, 6]) + (B_mat[7, 6] * lambda_costate[2, 7]);
    u_traj[1, 6] := LIMIT(u_min[6], u_traj[1, 6] - (rMPCGradStep * grad_u[1, 6]), u_max[6]);
    grad_u[2, 1] := (R_cost[1] * u_traj[2, 1]) + (B_mat[1, 1] * lambda_costate[3, 1]);
    u_traj[2, 1] := LIMIT(u_min[1], u_traj[2, 1] - (rMPCGradStep * grad_u[2, 1]), u_max[1]);
    grad_u[2, 2] := (R_cost[2] * u_traj[2, 2]) + (B_mat[2, 2] * lambda_costate[3, 2]) + (B_mat[3, 2] * lambda_costate[3, 3]);
    u_traj[2, 2] := LIMIT(u_min[2], u_traj[2, 2] - (rMPCGradStep * grad_u[2, 2]), u_max[2]);
    grad_u[2, 3] := (R_cost[3] * u_traj[2, 3]) + (B_mat[2, 3] * lambda_costate[3, 2]);
    u_traj[2, 3] := LIMIT(u_min[3], u_traj[2, 3] - (rMPCGradStep * grad_u[2, 3]), u_max[3]);
    grad_u[2, 4] := (R_cost[4] * u_traj[2, 4]) + (B_mat[2, 4] * lambda_costate[3, 2]) + (B_mat[4, 4] * lambda_costate[3, 4]);
    u_traj[2, 4] := LIMIT(u_min[4], u_traj[2, 4] - (rMPCGradStep * grad_u[2, 4]), u_max[4]);
    grad_u[2, 5] := (R_cost[5] * u_traj[2, 5]) + (B_mat[5, 5] * lambda_costate[3, 5]);
    u_traj[2, 5] := LIMIT(u_min[5], u_traj[2, 5] - (rMPCGradStep * grad_u[2, 5]), u_max[5]);
    grad_u[2, 6] := (R_cost[6] * u_traj[2, 6]) + (B_mat[6, 6] * lambda_costate[3, 6]) + (B_mat[7, 6] * lambda_costate[3, 7]);
    u_traj[2, 6] := LIMIT(u_min[6], u_traj[2, 6] - (rMPCGradStep * grad_u[2, 6]), u_max[6]);
    grad_u[3, 1] := (R_cost[1] * u_traj[3, 1]) + (B_mat[1, 1] * lambda_costate[4, 1]);
    u_traj[3, 1] := LIMIT(u_min[1], u_traj[3, 1] - (rMPCGradStep * grad_u[3, 1]), u_max[1]);
    grad_u[3, 2] := (R_cost[2] * u_traj[3, 2]) + (B_mat[2, 2] * lambda_costate[4, 2]) + (B_mat[3, 2] * lambda_costate[4, 3]);
    u_traj[3, 2] := LIMIT(u_min[2], u_traj[3, 2] - (rMPCGradStep * grad_u[3, 2]), u_max[2]);
    grad_u[3, 3] := (R_cost[3] * u_traj[3, 3]) + (B_mat[2, 3] * lambda_costate[4, 2]);
    u_traj[3, 3] := LIMIT(u_min[3], u_traj[3, 3] - (rMPCGradStep * grad_u[3, 3]), u_max[3]);
    grad_u[3, 4] := (R_cost[4] * u_traj[3, 4]) + (B_mat[2, 4] * lambda_costate[4, 2]) + (B_mat[4, 4] * lambda_costate[4, 4]);
    u_traj[3, 4] := LIMIT(u_min[4], u_traj[3, 4] - (rMPCGradStep * grad_u[3, 4]), u_max[4]);
    grad_u[3, 5] := (R_cost[5] * u_traj[3, 5]) + (B_mat[5, 5] * lambda_costate[4, 5]);
    u_traj[3, 5] := LIMIT(u_min[5], u_traj[3, 5] - (rMPCGradStep * grad_u[3, 5]), u_max[5]);
    grad_u[3, 6] := (R_cost[6] * u_traj[3, 6]) + (B_mat[6, 6] * lambda_costate[4, 6]) + (B_mat[7, 6] * lambda_costate[4, 7]);
    u_traj[3, 6] := LIMIT(u_min[6], u_traj[3, 6] - (rMPCGradStep * grad_u[3, 6]), u_max[6]);
    grad_u[4, 1] := (R_cost[1] * u_traj[4, 1]) + (B_mat[1, 1] * lambda_costate[5, 1]);
    u_traj[4, 1] := LIMIT(u_min[1], u_traj[4, 1] - (rMPCGradStep * grad_u[4, 1]), u_max[1]);
    grad_u[4, 2] := (R_cost[2] * u_traj[4, 2]) + (B_mat[2, 2] * lambda_costate[5, 2]) + (B_mat[3, 2] * lambda_costate[5, 3]);
    u_traj[4, 2] := LIMIT(u_min[2], u_traj[4, 2] - (rMPCGradStep * grad_u[4, 2]), u_max[2]);
    grad_u[4, 3] := (R_cost[3] * u_traj[4, 3]) + (B_mat[2, 3] * lambda_costate[5, 2]);
    u_traj[4, 3] := LIMIT(u_min[3], u_traj[4, 3] - (rMPCGradStep * grad_u[4, 3]), u_max[3]);
    grad_u[4, 4] := (R_cost[4] * u_traj[4, 4]) + (B_mat[2, 4] * lambda_costate[5, 2]) + (B_mat[4, 4] * lambda_costate[5, 4]);
    u_traj[4, 4] := LIMIT(u_min[4], u_traj[4, 4] - (rMPCGradStep * grad_u[4, 4]), u_max[4]);
    grad_u[4, 5] := (R_cost[5] * u_traj[4, 5]) + (B_mat[5, 5] * lambda_costate[5, 5]);
    u_traj[4, 5] := LIMIT(u_min[5], u_traj[4, 5] - (rMPCGradStep * grad_u[4, 5]), u_max[5]);
    grad_u[4, 6] := (R_cost[6] * u_traj[4, 6]) + (B_mat[6, 6] * lambda_costate[5, 6]) + (B_mat[7, 6] * lambda_costate[5, 7]);
    u_traj[4, 6] := LIMIT(u_min[6], u_traj[4, 6] - (rMPCGradStep * grad_u[4, 6]), u_max[6]);
    grad_u[5, 1] := (R_cost[1] * u_traj[5, 1]) + (B_mat[1, 1] * lambda_costate[6, 1]);
    u_traj[5, 1] := LIMIT(u_min[1], u_traj[5, 1] - (rMPCGradStep * grad_u[5, 1]), u_max[1]);
    grad_u[5, 2] := (R_cost[2] * u_traj[5, 2]) + (B_mat[2, 2] * lambda_costate[6, 2]) + (B_mat[3, 2] * lambda_costate[6, 3]);
    u_traj[5, 2] := LIMIT(u_min[2], u_traj[5, 2] - (rMPCGradStep * grad_u[5, 2]), u_max[2]);
    grad_u[5, 3] := (R_cost[3] * u_traj[5, 3]) + (B_mat[2, 3] * lambda_costate[6, 2]);
    u_traj[5, 3] := LIMIT(u_min[3], u_traj[5, 3] - (rMPCGradStep * grad_u[5, 3]), u_max[3]);
    grad_u[5, 4] := (R_cost[4] * u_traj[5, 4]) + (B_mat[2, 4] * lambda_costate[6, 2]) + (B_mat[4, 4] * lambda_costate[6, 4]);
    u_traj[5, 4] := LIMIT(u_min[4], u_traj[5, 4] - (rMPCGradStep * grad_u[5, 4]), u_max[4]);
    grad_u[5, 5] := (R_cost[5] * u_traj[5, 5]) + (B_mat[5, 5] * lambda_costate[6, 5]);
    u_traj[5, 5] := LIMIT(u_min[5], u_traj[5, 5] - (rMPCGradStep * grad_u[5, 5]), u_max[5]);
    grad_u[5, 6] := (R_cost[6] * u_traj[5, 6]) + (B_mat[6, 6] * lambda_costate[6, 6]) + (B_mat[7, 6] * lambda_costate[6, 7]);
    u_traj[5, 6] := LIMIT(u_min[6], u_traj[5, 6] - (rMPCGradStep * grad_u[5, 6]), u_max[6]);
    grad_u[6, 1] := (R_cost[1] * u_traj[6, 1]) + (B_mat[1, 1] * lambda_costate[7, 1]);
    u_traj[6, 1] := LIMIT(u_min[1], u_traj[6, 1] - (rMPCGradStep * grad_u[6, 1]), u_max[1]);
    grad_u[6, 2] := (R_cost[2] * u_traj[6, 2]) + (B_mat[2, 2] * lambda_costate[7, 2]) + (B_mat[3, 2] * lambda_costate[7, 3]);
    u_traj[6, 2] := LIMIT(u_min[2], u_traj[6, 2] - (rMPCGradStep * grad_u[6, 2]), u_max[2]);
    grad_u[6, 3] := (R_cost[3] * u_traj[6, 3]) + (B_mat[2, 3] * lambda_costate[7, 2]);
    u_traj[6, 3] := LIMIT(u_min[3], u_traj[6, 3] - (rMPCGradStep * grad_u[6, 3]), u_max[3]);
    grad_u[6, 4] := (R_cost[4] * u_traj[6, 4]) + (B_mat[2, 4] * lambda_costate[7, 2]) + (B_mat[4, 4] * lambda_costate[7, 4]);
    u_traj[6, 4] := LIMIT(u_min[4], u_traj[6, 4] - (rMPCGradStep * grad_u[6, 4]), u_max[4]);
    grad_u[6, 5] := (R_cost[5] * u_traj[6, 5]) + (B_mat[5, 5] * lambda_costate[7, 5]);
    u_traj[6, 5] := LIMIT(u_min[5], u_traj[6, 5] - (rMPCGradStep * grad_u[6, 5]), u_max[5]);
    grad_u[6, 6] := (R_cost[6] * u_traj[6, 6]) + (B_mat[6, 6] * lambda_costate[7, 6]) + (B_mat[7, 6] * lambda_costate[7, 7]);
    u_traj[6, 6] := LIMIT(u_min[6], u_traj[6, 6] - (rMPCGradStep * grad_u[6, 6]), u_max[6]);
    grad_u[7, 1] := (R_cost[1] * u_traj[7, 1]) + (B_mat[1, 1] * lambda_costate[8, 1]);
    u_traj[7, 1] := LIMIT(u_min[1], u_traj[7, 1] - (rMPCGradStep * grad_u[7, 1]), u_max[1]);
    grad_u[7, 2] := (R_cost[2] * u_traj[7, 2]) + (B_mat[2, 2] * lambda_costate[8, 2]) + (B_mat[3, 2] * lambda_costate[8, 3]);
    u_traj[7, 2] := LIMIT(u_min[2], u_traj[7, 2] - (rMPCGradStep * grad_u[7, 2]), u_max[2]);
    grad_u[7, 3] := (R_cost[3] * u_traj[7, 3]) + (B_mat[2, 3] * lambda_costate[8, 2]);
    u_traj[7, 3] := LIMIT(u_min[3], u_traj[7, 3] - (rMPCGradStep * grad_u[7, 3]), u_max[3]);
    grad_u[7, 4] := (R_cost[4] * u_traj[7, 4]) + (B_mat[2, 4] * lambda_costate[8, 2]) + (B_mat[4, 4] * lambda_costate[8, 4]);
    u_traj[7, 4] := LIMIT(u_min[4], u_traj[7, 4] - (rMPCGradStep * grad_u[7, 4]), u_max[4]);
    grad_u[7, 5] := (R_cost[5] * u_traj[7, 5]) + (B_mat[5, 5] * lambda_costate[8, 5]);
    u_traj[7, 5] := LIMIT(u_min[5], u_traj[7, 5] - (rMPCGradStep * grad_u[7, 5]), u_max[5]);
    grad_u[7, 6] := (R_cost[6] * u_traj[7, 6]) + (B_mat[6, 6] * lambda_costate[8, 6]) + (B_mat[7, 6] * lambda_costate[8, 7]);
    u_traj[7, 6] := LIMIT(u_min[6], u_traj[7, 6] - (rMPCGradStep * grad_u[7, 6]), u_max[6]);

    (* -------------------- PGD OPTIMIZATION ITERATION 3 OF 4 -------------------- *)
    (* Step 3.1: Forward State Propagation x_traj[k+1] = A * x_traj[k] + B * u_traj[k] *)
    x_traj[1, 1] := (A_mat[1, 1] * x_traj[0, 1]) + (B_mat[1, 1] * u_traj[0, 1]);
    x_traj[1, 2] := (A_mat[2, 1] * x_traj[0, 1]) + (A_mat[2, 2] * x_traj[0, 2]) + (A_mat[2, 3] * x_traj[0, 3]) + (A_mat[2, 4] * x_traj[0, 4]) + (B_mat[2, 2] * u_traj[0, 2]) + (B_mat[2, 3] * u_traj[0, 3]) + (B_mat[2, 4] * u_traj[0, 4]);
    x_traj[1, 3] := (A_mat[3, 2] * x_traj[0, 2]) + (A_mat[3, 3] * x_traj[0, 3]) + (B_mat[3, 2] * u_traj[0, 2]);
    x_traj[1, 4] := (A_mat[4, 2] * x_traj[0, 2]) + (A_mat[4, 4] * x_traj[0, 4]) + (B_mat[4, 4] * u_traj[0, 4]);
    x_traj[1, 5] := (A_mat[5, 5] * x_traj[0, 5]) + (B_mat[5, 5] * u_traj[0, 5]);
    x_traj[1, 6] := (A_mat[6, 6] * x_traj[0, 6]) + (A_mat[6, 7] * x_traj[0, 7]) + (B_mat[6, 6] * u_traj[0, 6]);
    x_traj[1, 7] := (A_mat[7, 6] * x_traj[0, 6]) + (A_mat[7, 7] * x_traj[0, 7]) + (B_mat[7, 6] * u_traj[0, 6]);
    x_traj[1, 8] := (A_mat[8, 8] * x_traj[0, 8]);
    x_traj[2, 1] := (A_mat[1, 1] * x_traj[1, 1]) + (B_mat[1, 1] * u_traj[1, 1]);
    x_traj[2, 2] := (A_mat[2, 1] * x_traj[1, 1]) + (A_mat[2, 2] * x_traj[1, 2]) + (A_mat[2, 3] * x_traj[1, 3]) + (A_mat[2, 4] * x_traj[1, 4]) + (B_mat[2, 2] * u_traj[1, 2]) + (B_mat[2, 3] * u_traj[1, 3]) + (B_mat[2, 4] * u_traj[1, 4]);
    x_traj[2, 3] := (A_mat[3, 2] * x_traj[1, 2]) + (A_mat[3, 3] * x_traj[1, 3]) + (B_mat[3, 2] * u_traj[1, 2]);
    x_traj[2, 4] := (A_mat[4, 2] * x_traj[1, 2]) + (A_mat[4, 4] * x_traj[1, 4]) + (B_mat[4, 4] * u_traj[1, 4]);
    x_traj[2, 5] := (A_mat[5, 5] * x_traj[1, 5]) + (B_mat[5, 5] * u_traj[1, 5]);
    x_traj[2, 6] := (A_mat[6, 6] * x_traj[1, 6]) + (A_mat[6, 7] * x_traj[1, 7]) + (B_mat[6, 6] * u_traj[1, 6]);
    x_traj[2, 7] := (A_mat[7, 6] * x_traj[1, 6]) + (A_mat[7, 7] * x_traj[1, 7]) + (B_mat[7, 6] * u_traj[1, 6]);
    x_traj[2, 8] := (A_mat[8, 8] * x_traj[1, 8]);
    x_traj[3, 1] := (A_mat[1, 1] * x_traj[2, 1]) + (B_mat[1, 1] * u_traj[2, 1]);
    x_traj[3, 2] := (A_mat[2, 1] * x_traj[2, 1]) + (A_mat[2, 2] * x_traj[2, 2]) + (A_mat[2, 3] * x_traj[2, 3]) + (A_mat[2, 4] * x_traj[2, 4]) + (B_mat[2, 2] * u_traj[2, 2]) + (B_mat[2, 3] * u_traj[2, 3]) + (B_mat[2, 4] * u_traj[2, 4]);
    x_traj[3, 3] := (A_mat[3, 2] * x_traj[2, 2]) + (A_mat[3, 3] * x_traj[2, 3]) + (B_mat[3, 2] * u_traj[2, 2]);
    x_traj[3, 4] := (A_mat[4, 2] * x_traj[2, 2]) + (A_mat[4, 4] * x_traj[2, 4]) + (B_mat[4, 4] * u_traj[2, 4]);
    x_traj[3, 5] := (A_mat[5, 5] * x_traj[2, 5]) + (B_mat[5, 5] * u_traj[2, 5]);
    x_traj[3, 6] := (A_mat[6, 6] * x_traj[2, 6]) + (A_mat[6, 7] * x_traj[2, 7]) + (B_mat[6, 6] * u_traj[2, 6]);
    x_traj[3, 7] := (A_mat[7, 6] * x_traj[2, 6]) + (A_mat[7, 7] * x_traj[2, 7]) + (B_mat[7, 6] * u_traj[2, 6]);
    x_traj[3, 8] := (A_mat[8, 8] * x_traj[2, 8]);
    x_traj[4, 1] := (A_mat[1, 1] * x_traj[3, 1]) + (B_mat[1, 1] * u_traj[3, 1]);
    x_traj[4, 2] := (A_mat[2, 1] * x_traj[3, 1]) + (A_mat[2, 2] * x_traj[3, 2]) + (A_mat[2, 3] * x_traj[3, 3]) + (A_mat[2, 4] * x_traj[3, 4]) + (B_mat[2, 2] * u_traj[3, 2]) + (B_mat[2, 3] * u_traj[3, 3]) + (B_mat[2, 4] * u_traj[3, 4]);
    x_traj[4, 3] := (A_mat[3, 2] * x_traj[3, 2]) + (A_mat[3, 3] * x_traj[3, 3]) + (B_mat[3, 2] * u_traj[3, 2]);
    x_traj[4, 4] := (A_mat[4, 2] * x_traj[3, 2]) + (A_mat[4, 4] * x_traj[3, 4]) + (B_mat[4, 4] * u_traj[3, 4]);
    x_traj[4, 5] := (A_mat[5, 5] * x_traj[3, 5]) + (B_mat[5, 5] * u_traj[3, 5]);
    x_traj[4, 6] := (A_mat[6, 6] * x_traj[3, 6]) + (A_mat[6, 7] * x_traj[3, 7]) + (B_mat[6, 6] * u_traj[3, 6]);
    x_traj[4, 7] := (A_mat[7, 6] * x_traj[3, 6]) + (A_mat[7, 7] * x_traj[3, 7]) + (B_mat[7, 6] * u_traj[3, 6]);
    x_traj[4, 8] := (A_mat[8, 8] * x_traj[3, 8]);
    x_traj[5, 1] := (A_mat[1, 1] * x_traj[4, 1]) + (B_mat[1, 1] * u_traj[4, 1]);
    x_traj[5, 2] := (A_mat[2, 1] * x_traj[4, 1]) + (A_mat[2, 2] * x_traj[4, 2]) + (A_mat[2, 3] * x_traj[4, 3]) + (A_mat[2, 4] * x_traj[4, 4]) + (B_mat[2, 2] * u_traj[4, 2]) + (B_mat[2, 3] * u_traj[4, 3]) + (B_mat[2, 4] * u_traj[4, 4]);
    x_traj[5, 3] := (A_mat[3, 2] * x_traj[4, 2]) + (A_mat[3, 3] * x_traj[4, 3]) + (B_mat[3, 2] * u_traj[4, 2]);
    x_traj[5, 4] := (A_mat[4, 2] * x_traj[4, 2]) + (A_mat[4, 4] * x_traj[4, 4]) + (B_mat[4, 4] * u_traj[4, 4]);
    x_traj[5, 5] := (A_mat[5, 5] * x_traj[4, 5]) + (B_mat[5, 5] * u_traj[4, 5]);
    x_traj[5, 6] := (A_mat[6, 6] * x_traj[4, 6]) + (A_mat[6, 7] * x_traj[4, 7]) + (B_mat[6, 6] * u_traj[4, 6]);
    x_traj[5, 7] := (A_mat[7, 6] * x_traj[4, 6]) + (A_mat[7, 7] * x_traj[4, 7]) + (B_mat[7, 6] * u_traj[4, 6]);
    x_traj[5, 8] := (A_mat[8, 8] * x_traj[4, 8]);
    x_traj[6, 1] := (A_mat[1, 1] * x_traj[5, 1]) + (B_mat[1, 1] * u_traj[5, 1]);
    x_traj[6, 2] := (A_mat[2, 1] * x_traj[5, 1]) + (A_mat[2, 2] * x_traj[5, 2]) + (A_mat[2, 3] * x_traj[5, 3]) + (A_mat[2, 4] * x_traj[5, 4]) + (B_mat[2, 2] * u_traj[5, 2]) + (B_mat[2, 3] * u_traj[5, 3]) + (B_mat[2, 4] * u_traj[5, 4]);
    x_traj[6, 3] := (A_mat[3, 2] * x_traj[5, 2]) + (A_mat[3, 3] * x_traj[5, 3]) + (B_mat[3, 2] * u_traj[5, 2]);
    x_traj[6, 4] := (A_mat[4, 2] * x_traj[5, 2]) + (A_mat[4, 4] * x_traj[5, 4]) + (B_mat[4, 4] * u_traj[5, 4]);
    x_traj[6, 5] := (A_mat[5, 5] * x_traj[5, 5]) + (B_mat[5, 5] * u_traj[5, 5]);
    x_traj[6, 6] := (A_mat[6, 6] * x_traj[5, 6]) + (A_mat[6, 7] * x_traj[5, 7]) + (B_mat[6, 6] * u_traj[5, 6]);
    x_traj[6, 7] := (A_mat[7, 6] * x_traj[5, 6]) + (A_mat[7, 7] * x_traj[5, 7]) + (B_mat[7, 6] * u_traj[5, 6]);
    x_traj[6, 8] := (A_mat[8, 8] * x_traj[5, 8]);
    x_traj[7, 1] := (A_mat[1, 1] * x_traj[6, 1]) + (B_mat[1, 1] * u_traj[6, 1]);
    x_traj[7, 2] := (A_mat[2, 1] * x_traj[6, 1]) + (A_mat[2, 2] * x_traj[6, 2]) + (A_mat[2, 3] * x_traj[6, 3]) + (A_mat[2, 4] * x_traj[6, 4]) + (B_mat[2, 2] * u_traj[6, 2]) + (B_mat[2, 3] * u_traj[6, 3]) + (B_mat[2, 4] * u_traj[6, 4]);
    x_traj[7, 3] := (A_mat[3, 2] * x_traj[6, 2]) + (A_mat[3, 3] * x_traj[6, 3]) + (B_mat[3, 2] * u_traj[6, 2]);
    x_traj[7, 4] := (A_mat[4, 2] * x_traj[6, 2]) + (A_mat[4, 4] * x_traj[6, 4]) + (B_mat[4, 4] * u_traj[6, 4]);
    x_traj[7, 5] := (A_mat[5, 5] * x_traj[6, 5]) + (B_mat[5, 5] * u_traj[6, 5]);
    x_traj[7, 6] := (A_mat[6, 6] * x_traj[6, 6]) + (A_mat[6, 7] * x_traj[6, 7]) + (B_mat[6, 6] * u_traj[6, 6]);
    x_traj[7, 7] := (A_mat[7, 6] * x_traj[6, 6]) + (A_mat[7, 7] * x_traj[6, 7]) + (B_mat[7, 6] * u_traj[6, 6]);
    x_traj[7, 8] := (A_mat[8, 8] * x_traj[6, 8]);
    x_traj[8, 1] := (A_mat[1, 1] * x_traj[7, 1]) + (B_mat[1, 1] * u_traj[7, 1]);
    x_traj[8, 2] := (A_mat[2, 1] * x_traj[7, 1]) + (A_mat[2, 2] * x_traj[7, 2]) + (A_mat[2, 3] * x_traj[7, 3]) + (A_mat[2, 4] * x_traj[7, 4]) + (B_mat[2, 2] * u_traj[7, 2]) + (B_mat[2, 3] * u_traj[7, 3]) + (B_mat[2, 4] * u_traj[7, 4]);
    x_traj[8, 3] := (A_mat[3, 2] * x_traj[7, 2]) + (A_mat[3, 3] * x_traj[7, 3]) + (B_mat[3, 2] * u_traj[7, 2]);
    x_traj[8, 4] := (A_mat[4, 2] * x_traj[7, 2]) + (A_mat[4, 4] * x_traj[7, 4]) + (B_mat[4, 4] * u_traj[7, 4]);
    x_traj[8, 5] := (A_mat[5, 5] * x_traj[7, 5]) + (B_mat[5, 5] * u_traj[7, 5]);
    x_traj[8, 6] := (A_mat[6, 6] * x_traj[7, 6]) + (A_mat[6, 7] * x_traj[7, 7]) + (B_mat[6, 6] * u_traj[7, 6]);
    x_traj[8, 7] := (A_mat[7, 6] * x_traj[7, 6]) + (A_mat[7, 7] * x_traj[7, 7]) + (B_mat[7, 6] * u_traj[7, 6]);
    x_traj[8, 8] := (A_mat[8, 8] * x_traj[7, 8]);

    (* Step 3.2: Terminal Costate Evaluation at Horizon N=8: lambda[8] = P * (x[8] - x_ref) *)
    lambda_costate[8, 1] := P_term[1] * (x_traj[8, 1] - x_ref[1]);
    lambda_costate[8, 2] := P_term[2] * (x_traj[8, 2] - x_ref[2]);
    lambda_costate[8, 3] := P_term[3] * (x_traj[8, 3] - x_ref[3]);
    lambda_costate[8, 4] := P_term[4] * (x_traj[8, 4] - x_ref[4]);
    lambda_costate[8, 5] := P_term[5] * (x_traj[8, 5] - x_ref[5]);
    lambda_costate[8, 6] := P_term[6] * (x_traj[8, 6] - x_ref[6]);
    lambda_costate[8, 7] := P_term[7] * (x_traj[8, 7] - x_ref[7]);
    lambda_costate[8, 8] := P_term[8] * (x_traj[8, 8] - x_ref[8]);

    (* Step 3.3: Backward Adjoint Costate Propagation: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
    lambda_costate[7, 1] := (Q_cost[1] * (x_traj[7, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[8, 1]) + (A_mat[2, 1] * lambda_costate[8, 2]);
    lambda_costate[7, 2] := (Q_cost[2] * (x_traj[7, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[8, 2]) + (A_mat[3, 2] * lambda_costate[8, 3]) + (A_mat[4, 2] * lambda_costate[8, 4]);
    lambda_costate[7, 3] := (Q_cost[3] * (x_traj[7, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[8, 2]) + (A_mat[3, 3] * lambda_costate[8, 3]);
    lambda_costate[7, 4] := (Q_cost[4] * (x_traj[7, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[8, 2]) + (A_mat[4, 4] * lambda_costate[8, 4]);
    lambda_costate[7, 5] := (Q_cost[5] * (x_traj[7, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[8, 5]);
    lambda_costate[7, 6] := (Q_cost[6] * (x_traj[7, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[8, 6]) + (A_mat[7, 6] * lambda_costate[8, 7]);
    lambda_costate[7, 7] := (Q_cost[7] * (x_traj[7, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[8, 6]) + (A_mat[7, 7] * lambda_costate[8, 7]);
    lambda_costate[7, 8] := (Q_cost[8] * (x_traj[7, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[8, 8]);
    lambda_costate[6, 1] := (Q_cost[1] * (x_traj[6, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[7, 1]) + (A_mat[2, 1] * lambda_costate[7, 2]);
    lambda_costate[6, 2] := (Q_cost[2] * (x_traj[6, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[7, 2]) + (A_mat[3, 2] * lambda_costate[7, 3]) + (A_mat[4, 2] * lambda_costate[7, 4]);
    lambda_costate[6, 3] := (Q_cost[3] * (x_traj[6, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[7, 2]) + (A_mat[3, 3] * lambda_costate[7, 3]);
    lambda_costate[6, 4] := (Q_cost[4] * (x_traj[6, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[7, 2]) + (A_mat[4, 4] * lambda_costate[7, 4]);
    lambda_costate[6, 5] := (Q_cost[5] * (x_traj[6, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[7, 5]);
    lambda_costate[6, 6] := (Q_cost[6] * (x_traj[6, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[7, 6]) + (A_mat[7, 6] * lambda_costate[7, 7]);
    lambda_costate[6, 7] := (Q_cost[7] * (x_traj[6, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[7, 6]) + (A_mat[7, 7] * lambda_costate[7, 7]);
    lambda_costate[6, 8] := (Q_cost[8] * (x_traj[6, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[7, 8]);
    lambda_costate[5, 1] := (Q_cost[1] * (x_traj[5, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[6, 1]) + (A_mat[2, 1] * lambda_costate[6, 2]);
    lambda_costate[5, 2] := (Q_cost[2] * (x_traj[5, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[6, 2]) + (A_mat[3, 2] * lambda_costate[6, 3]) + (A_mat[4, 2] * lambda_costate[6, 4]);
    lambda_costate[5, 3] := (Q_cost[3] * (x_traj[5, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[6, 2]) + (A_mat[3, 3] * lambda_costate[6, 3]);
    lambda_costate[5, 4] := (Q_cost[4] * (x_traj[5, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[6, 2]) + (A_mat[4, 4] * lambda_costate[6, 4]);
    lambda_costate[5, 5] := (Q_cost[5] * (x_traj[5, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[6, 5]);
    lambda_costate[5, 6] := (Q_cost[6] * (x_traj[5, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[6, 6]) + (A_mat[7, 6] * lambda_costate[6, 7]);
    lambda_costate[5, 7] := (Q_cost[7] * (x_traj[5, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[6, 6]) + (A_mat[7, 7] * lambda_costate[6, 7]);
    lambda_costate[5, 8] := (Q_cost[8] * (x_traj[5, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[6, 8]);
    lambda_costate[4, 1] := (Q_cost[1] * (x_traj[4, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[5, 1]) + (A_mat[2, 1] * lambda_costate[5, 2]);
    lambda_costate[4, 2] := (Q_cost[2] * (x_traj[4, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[5, 2]) + (A_mat[3, 2] * lambda_costate[5, 3]) + (A_mat[4, 2] * lambda_costate[5, 4]);
    lambda_costate[4, 3] := (Q_cost[3] * (x_traj[4, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[5, 2]) + (A_mat[3, 3] * lambda_costate[5, 3]);
    lambda_costate[4, 4] := (Q_cost[4] * (x_traj[4, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[5, 2]) + (A_mat[4, 4] * lambda_costate[5, 4]);
    lambda_costate[4, 5] := (Q_cost[5] * (x_traj[4, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[5, 5]);
    lambda_costate[4, 6] := (Q_cost[6] * (x_traj[4, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[5, 6]) + (A_mat[7, 6] * lambda_costate[5, 7]);
    lambda_costate[4, 7] := (Q_cost[7] * (x_traj[4, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[5, 6]) + (A_mat[7, 7] * lambda_costate[5, 7]);
    lambda_costate[4, 8] := (Q_cost[8] * (x_traj[4, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[5, 8]);
    lambda_costate[3, 1] := (Q_cost[1] * (x_traj[3, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[4, 1]) + (A_mat[2, 1] * lambda_costate[4, 2]);
    lambda_costate[3, 2] := (Q_cost[2] * (x_traj[3, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[4, 2]) + (A_mat[3, 2] * lambda_costate[4, 3]) + (A_mat[4, 2] * lambda_costate[4, 4]);
    lambda_costate[3, 3] := (Q_cost[3] * (x_traj[3, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[4, 2]) + (A_mat[3, 3] * lambda_costate[4, 3]);
    lambda_costate[3, 4] := (Q_cost[4] * (x_traj[3, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[4, 2]) + (A_mat[4, 4] * lambda_costate[4, 4]);
    lambda_costate[3, 5] := (Q_cost[5] * (x_traj[3, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[4, 5]);
    lambda_costate[3, 6] := (Q_cost[6] * (x_traj[3, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[4, 6]) + (A_mat[7, 6] * lambda_costate[4, 7]);
    lambda_costate[3, 7] := (Q_cost[7] * (x_traj[3, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[4, 6]) + (A_mat[7, 7] * lambda_costate[4, 7]);
    lambda_costate[3, 8] := (Q_cost[8] * (x_traj[3, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[4, 8]);
    lambda_costate[2, 1] := (Q_cost[1] * (x_traj[2, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[3, 1]) + (A_mat[2, 1] * lambda_costate[3, 2]);
    lambda_costate[2, 2] := (Q_cost[2] * (x_traj[2, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[3, 2]) + (A_mat[3, 2] * lambda_costate[3, 3]) + (A_mat[4, 2] * lambda_costate[3, 4]);
    lambda_costate[2, 3] := (Q_cost[3] * (x_traj[2, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[3, 2]) + (A_mat[3, 3] * lambda_costate[3, 3]);
    lambda_costate[2, 4] := (Q_cost[4] * (x_traj[2, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[3, 2]) + (A_mat[4, 4] * lambda_costate[3, 4]);
    lambda_costate[2, 5] := (Q_cost[5] * (x_traj[2, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[3, 5]);
    lambda_costate[2, 6] := (Q_cost[6] * (x_traj[2, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[3, 6]) + (A_mat[7, 6] * lambda_costate[3, 7]);
    lambda_costate[2, 7] := (Q_cost[7] * (x_traj[2, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[3, 6]) + (A_mat[7, 7] * lambda_costate[3, 7]);
    lambda_costate[2, 8] := (Q_cost[8] * (x_traj[2, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[3, 8]);
    lambda_costate[1, 1] := (Q_cost[1] * (x_traj[1, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[2, 1]) + (A_mat[2, 1] * lambda_costate[2, 2]);
    lambda_costate[1, 2] := (Q_cost[2] * (x_traj[1, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[2, 2]) + (A_mat[3, 2] * lambda_costate[2, 3]) + (A_mat[4, 2] * lambda_costate[2, 4]);
    lambda_costate[1, 3] := (Q_cost[3] * (x_traj[1, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[2, 2]) + (A_mat[3, 3] * lambda_costate[2, 3]);
    lambda_costate[1, 4] := (Q_cost[4] * (x_traj[1, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[2, 2]) + (A_mat[4, 4] * lambda_costate[2, 4]);
    lambda_costate[1, 5] := (Q_cost[5] * (x_traj[1, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[2, 5]);
    lambda_costate[1, 6] := (Q_cost[6] * (x_traj[1, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[2, 6]) + (A_mat[7, 6] * lambda_costate[2, 7]);
    lambda_costate[1, 7] := (Q_cost[7] * (x_traj[1, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[2, 6]) + (A_mat[7, 7] * lambda_costate[2, 7]);
    lambda_costate[1, 8] := (Q_cost[8] * (x_traj[1, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[2, 8]);
    lambda_costate[0, 1] := (Q_cost[1] * (x_traj[0, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[1, 1]) + (A_mat[2, 1] * lambda_costate[1, 2]);
    lambda_costate[0, 2] := (Q_cost[2] * (x_traj[0, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[1, 2]) + (A_mat[3, 2] * lambda_costate[1, 3]) + (A_mat[4, 2] * lambda_costate[1, 4]);
    lambda_costate[0, 3] := (Q_cost[3] * (x_traj[0, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[1, 2]) + (A_mat[3, 3] * lambda_costate[1, 3]);
    lambda_costate[0, 4] := (Q_cost[4] * (x_traj[0, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[1, 2]) + (A_mat[4, 4] * lambda_costate[1, 4]);
    lambda_costate[0, 5] := (Q_cost[5] * (x_traj[0, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[1, 5]);
    lambda_costate[0, 6] := (Q_cost[6] * (x_traj[0, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[1, 6]) + (A_mat[7, 6] * lambda_costate[1, 7]);
    lambda_costate[0, 7] := (Q_cost[7] * (x_traj[0, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[1, 6]) + (A_mat[7, 7] * lambda_costate[1, 7]);
    lambda_costate[0, 8] := (Q_cost[8] * (x_traj[0, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[1, 8]);

    (* Step 3.4: Gradient Evaluation & Projected Actuator Update: grad_u = R*u + B^T*lambda *)
    grad_u[0, 1] := (R_cost[1] * u_traj[0, 1]) + (B_mat[1, 1] * lambda_costate[1, 1]);
    u_traj[0, 1] := LIMIT(u_min[1], u_traj[0, 1] - (rMPCGradStep * grad_u[0, 1]), u_max[1]);
    grad_u[0, 2] := (R_cost[2] * u_traj[0, 2]) + (B_mat[2, 2] * lambda_costate[1, 2]) + (B_mat[3, 2] * lambda_costate[1, 3]);
    u_traj[0, 2] := LIMIT(u_min[2], u_traj[0, 2] - (rMPCGradStep * grad_u[0, 2]), u_max[2]);
    grad_u[0, 3] := (R_cost[3] * u_traj[0, 3]) + (B_mat[2, 3] * lambda_costate[1, 2]);
    u_traj[0, 3] := LIMIT(u_min[3], u_traj[0, 3] - (rMPCGradStep * grad_u[0, 3]), u_max[3]);
    grad_u[0, 4] := (R_cost[4] * u_traj[0, 4]) + (B_mat[2, 4] * lambda_costate[1, 2]) + (B_mat[4, 4] * lambda_costate[1, 4]);
    u_traj[0, 4] := LIMIT(u_min[4], u_traj[0, 4] - (rMPCGradStep * grad_u[0, 4]), u_max[4]);
    grad_u[0, 5] := (R_cost[5] * u_traj[0, 5]) + (B_mat[5, 5] * lambda_costate[1, 5]);
    u_traj[0, 5] := LIMIT(u_min[5], u_traj[0, 5] - (rMPCGradStep * grad_u[0, 5]), u_max[5]);
    grad_u[0, 6] := (R_cost[6] * u_traj[0, 6]) + (B_mat[6, 6] * lambda_costate[1, 6]) + (B_mat[7, 6] * lambda_costate[1, 7]);
    u_traj[0, 6] := LIMIT(u_min[6], u_traj[0, 6] - (rMPCGradStep * grad_u[0, 6]), u_max[6]);
    grad_u[1, 1] := (R_cost[1] * u_traj[1, 1]) + (B_mat[1, 1] * lambda_costate[2, 1]);
    u_traj[1, 1] := LIMIT(u_min[1], u_traj[1, 1] - (rMPCGradStep * grad_u[1, 1]), u_max[1]);
    grad_u[1, 2] := (R_cost[2] * u_traj[1, 2]) + (B_mat[2, 2] * lambda_costate[2, 2]) + (B_mat[3, 2] * lambda_costate[2, 3]);
    u_traj[1, 2] := LIMIT(u_min[2], u_traj[1, 2] - (rMPCGradStep * grad_u[1, 2]), u_max[2]);
    grad_u[1, 3] := (R_cost[3] * u_traj[1, 3]) + (B_mat[2, 3] * lambda_costate[2, 2]);
    u_traj[1, 3] := LIMIT(u_min[3], u_traj[1, 3] - (rMPCGradStep * grad_u[1, 3]), u_max[3]);
    grad_u[1, 4] := (R_cost[4] * u_traj[1, 4]) + (B_mat[2, 4] * lambda_costate[2, 2]) + (B_mat[4, 4] * lambda_costate[2, 4]);
    u_traj[1, 4] := LIMIT(u_min[4], u_traj[1, 4] - (rMPCGradStep * grad_u[1, 4]), u_max[4]);
    grad_u[1, 5] := (R_cost[5] * u_traj[1, 5]) + (B_mat[5, 5] * lambda_costate[2, 5]);
    u_traj[1, 5] := LIMIT(u_min[5], u_traj[1, 5] - (rMPCGradStep * grad_u[1, 5]), u_max[5]);
    grad_u[1, 6] := (R_cost[6] * u_traj[1, 6]) + (B_mat[6, 6] * lambda_costate[2, 6]) + (B_mat[7, 6] * lambda_costate[2, 7]);
    u_traj[1, 6] := LIMIT(u_min[6], u_traj[1, 6] - (rMPCGradStep * grad_u[1, 6]), u_max[6]);
    grad_u[2, 1] := (R_cost[1] * u_traj[2, 1]) + (B_mat[1, 1] * lambda_costate[3, 1]);
    u_traj[2, 1] := LIMIT(u_min[1], u_traj[2, 1] - (rMPCGradStep * grad_u[2, 1]), u_max[1]);
    grad_u[2, 2] := (R_cost[2] * u_traj[2, 2]) + (B_mat[2, 2] * lambda_costate[3, 2]) + (B_mat[3, 2] * lambda_costate[3, 3]);
    u_traj[2, 2] := LIMIT(u_min[2], u_traj[2, 2] - (rMPCGradStep * grad_u[2, 2]), u_max[2]);
    grad_u[2, 3] := (R_cost[3] * u_traj[2, 3]) + (B_mat[2, 3] * lambda_costate[3, 2]);
    u_traj[2, 3] := LIMIT(u_min[3], u_traj[2, 3] - (rMPCGradStep * grad_u[2, 3]), u_max[3]);
    grad_u[2, 4] := (R_cost[4] * u_traj[2, 4]) + (B_mat[2, 4] * lambda_costate[3, 2]) + (B_mat[4, 4] * lambda_costate[3, 4]);
    u_traj[2, 4] := LIMIT(u_min[4], u_traj[2, 4] - (rMPCGradStep * grad_u[2, 4]), u_max[4]);
    grad_u[2, 5] := (R_cost[5] * u_traj[2, 5]) + (B_mat[5, 5] * lambda_costate[3, 5]);
    u_traj[2, 5] := LIMIT(u_min[5], u_traj[2, 5] - (rMPCGradStep * grad_u[2, 5]), u_max[5]);
    grad_u[2, 6] := (R_cost[6] * u_traj[2, 6]) + (B_mat[6, 6] * lambda_costate[3, 6]) + (B_mat[7, 6] * lambda_costate[3, 7]);
    u_traj[2, 6] := LIMIT(u_min[6], u_traj[2, 6] - (rMPCGradStep * grad_u[2, 6]), u_max[6]);
    grad_u[3, 1] := (R_cost[1] * u_traj[3, 1]) + (B_mat[1, 1] * lambda_costate[4, 1]);
    u_traj[3, 1] := LIMIT(u_min[1], u_traj[3, 1] - (rMPCGradStep * grad_u[3, 1]), u_max[1]);
    grad_u[3, 2] := (R_cost[2] * u_traj[3, 2]) + (B_mat[2, 2] * lambda_costate[4, 2]) + (B_mat[3, 2] * lambda_costate[4, 3]);
    u_traj[3, 2] := LIMIT(u_min[2], u_traj[3, 2] - (rMPCGradStep * grad_u[3, 2]), u_max[2]);
    grad_u[3, 3] := (R_cost[3] * u_traj[3, 3]) + (B_mat[2, 3] * lambda_costate[4, 2]);
    u_traj[3, 3] := LIMIT(u_min[3], u_traj[3, 3] - (rMPCGradStep * grad_u[3, 3]), u_max[3]);
    grad_u[3, 4] := (R_cost[4] * u_traj[3, 4]) + (B_mat[2, 4] * lambda_costate[4, 2]) + (B_mat[4, 4] * lambda_costate[4, 4]);
    u_traj[3, 4] := LIMIT(u_min[4], u_traj[3, 4] - (rMPCGradStep * grad_u[3, 4]), u_max[4]);
    grad_u[3, 5] := (R_cost[5] * u_traj[3, 5]) + (B_mat[5, 5] * lambda_costate[4, 5]);
    u_traj[3, 5] := LIMIT(u_min[5], u_traj[3, 5] - (rMPCGradStep * grad_u[3, 5]), u_max[5]);
    grad_u[3, 6] := (R_cost[6] * u_traj[3, 6]) + (B_mat[6, 6] * lambda_costate[4, 6]) + (B_mat[7, 6] * lambda_costate[4, 7]);
    u_traj[3, 6] := LIMIT(u_min[6], u_traj[3, 6] - (rMPCGradStep * grad_u[3, 6]), u_max[6]);
    grad_u[4, 1] := (R_cost[1] * u_traj[4, 1]) + (B_mat[1, 1] * lambda_costate[5, 1]);
    u_traj[4, 1] := LIMIT(u_min[1], u_traj[4, 1] - (rMPCGradStep * grad_u[4, 1]), u_max[1]);
    grad_u[4, 2] := (R_cost[2] * u_traj[4, 2]) + (B_mat[2, 2] * lambda_costate[5, 2]) + (B_mat[3, 2] * lambda_costate[5, 3]);
    u_traj[4, 2] := LIMIT(u_min[2], u_traj[4, 2] - (rMPCGradStep * grad_u[4, 2]), u_max[2]);
    grad_u[4, 3] := (R_cost[3] * u_traj[4, 3]) + (B_mat[2, 3] * lambda_costate[5, 2]);
    u_traj[4, 3] := LIMIT(u_min[3], u_traj[4, 3] - (rMPCGradStep * grad_u[4, 3]), u_max[3]);
    grad_u[4, 4] := (R_cost[4] * u_traj[4, 4]) + (B_mat[2, 4] * lambda_costate[5, 2]) + (B_mat[4, 4] * lambda_costate[5, 4]);
    u_traj[4, 4] := LIMIT(u_min[4], u_traj[4, 4] - (rMPCGradStep * grad_u[4, 4]), u_max[4]);
    grad_u[4, 5] := (R_cost[5] * u_traj[4, 5]) + (B_mat[5, 5] * lambda_costate[5, 5]);
    u_traj[4, 5] := LIMIT(u_min[5], u_traj[4, 5] - (rMPCGradStep * grad_u[4, 5]), u_max[5]);
    grad_u[4, 6] := (R_cost[6] * u_traj[4, 6]) + (B_mat[6, 6] * lambda_costate[5, 6]) + (B_mat[7, 6] * lambda_costate[5, 7]);
    u_traj[4, 6] := LIMIT(u_min[6], u_traj[4, 6] - (rMPCGradStep * grad_u[4, 6]), u_max[6]);
    grad_u[5, 1] := (R_cost[1] * u_traj[5, 1]) + (B_mat[1, 1] * lambda_costate[6, 1]);
    u_traj[5, 1] := LIMIT(u_min[1], u_traj[5, 1] - (rMPCGradStep * grad_u[5, 1]), u_max[1]);
    grad_u[5, 2] := (R_cost[2] * u_traj[5, 2]) + (B_mat[2, 2] * lambda_costate[6, 2]) + (B_mat[3, 2] * lambda_costate[6, 3]);
    u_traj[5, 2] := LIMIT(u_min[2], u_traj[5, 2] - (rMPCGradStep * grad_u[5, 2]), u_max[2]);
    grad_u[5, 3] := (R_cost[3] * u_traj[5, 3]) + (B_mat[2, 3] * lambda_costate[6, 2]);
    u_traj[5, 3] := LIMIT(u_min[3], u_traj[5, 3] - (rMPCGradStep * grad_u[5, 3]), u_max[3]);
    grad_u[5, 4] := (R_cost[4] * u_traj[5, 4]) + (B_mat[2, 4] * lambda_costate[6, 2]) + (B_mat[4, 4] * lambda_costate[6, 4]);
    u_traj[5, 4] := LIMIT(u_min[4], u_traj[5, 4] - (rMPCGradStep * grad_u[5, 4]), u_max[4]);
    grad_u[5, 5] := (R_cost[5] * u_traj[5, 5]) + (B_mat[5, 5] * lambda_costate[6, 5]);
    u_traj[5, 5] := LIMIT(u_min[5], u_traj[5, 5] - (rMPCGradStep * grad_u[5, 5]), u_max[5]);
    grad_u[5, 6] := (R_cost[6] * u_traj[5, 6]) + (B_mat[6, 6] * lambda_costate[6, 6]) + (B_mat[7, 6] * lambda_costate[6, 7]);
    u_traj[5, 6] := LIMIT(u_min[6], u_traj[5, 6] - (rMPCGradStep * grad_u[5, 6]), u_max[6]);
    grad_u[6, 1] := (R_cost[1] * u_traj[6, 1]) + (B_mat[1, 1] * lambda_costate[7, 1]);
    u_traj[6, 1] := LIMIT(u_min[1], u_traj[6, 1] - (rMPCGradStep * grad_u[6, 1]), u_max[1]);
    grad_u[6, 2] := (R_cost[2] * u_traj[6, 2]) + (B_mat[2, 2] * lambda_costate[7, 2]) + (B_mat[3, 2] * lambda_costate[7, 3]);
    u_traj[6, 2] := LIMIT(u_min[2], u_traj[6, 2] - (rMPCGradStep * grad_u[6, 2]), u_max[2]);
    grad_u[6, 3] := (R_cost[3] * u_traj[6, 3]) + (B_mat[2, 3] * lambda_costate[7, 2]);
    u_traj[6, 3] := LIMIT(u_min[3], u_traj[6, 3] - (rMPCGradStep * grad_u[6, 3]), u_max[3]);
    grad_u[6, 4] := (R_cost[4] * u_traj[6, 4]) + (B_mat[2, 4] * lambda_costate[7, 2]) + (B_mat[4, 4] * lambda_costate[7, 4]);
    u_traj[6, 4] := LIMIT(u_min[4], u_traj[6, 4] - (rMPCGradStep * grad_u[6, 4]), u_max[4]);
    grad_u[6, 5] := (R_cost[5] * u_traj[6, 5]) + (B_mat[5, 5] * lambda_costate[7, 5]);
    u_traj[6, 5] := LIMIT(u_min[5], u_traj[6, 5] - (rMPCGradStep * grad_u[6, 5]), u_max[5]);
    grad_u[6, 6] := (R_cost[6] * u_traj[6, 6]) + (B_mat[6, 6] * lambda_costate[7, 6]) + (B_mat[7, 6] * lambda_costate[7, 7]);
    u_traj[6, 6] := LIMIT(u_min[6], u_traj[6, 6] - (rMPCGradStep * grad_u[6, 6]), u_max[6]);
    grad_u[7, 1] := (R_cost[1] * u_traj[7, 1]) + (B_mat[1, 1] * lambda_costate[8, 1]);
    u_traj[7, 1] := LIMIT(u_min[1], u_traj[7, 1] - (rMPCGradStep * grad_u[7, 1]), u_max[1]);
    grad_u[7, 2] := (R_cost[2] * u_traj[7, 2]) + (B_mat[2, 2] * lambda_costate[8, 2]) + (B_mat[3, 2] * lambda_costate[8, 3]);
    u_traj[7, 2] := LIMIT(u_min[2], u_traj[7, 2] - (rMPCGradStep * grad_u[7, 2]), u_max[2]);
    grad_u[7, 3] := (R_cost[3] * u_traj[7, 3]) + (B_mat[2, 3] * lambda_costate[8, 2]);
    u_traj[7, 3] := LIMIT(u_min[3], u_traj[7, 3] - (rMPCGradStep * grad_u[7, 3]), u_max[3]);
    grad_u[7, 4] := (R_cost[4] * u_traj[7, 4]) + (B_mat[2, 4] * lambda_costate[8, 2]) + (B_mat[4, 4] * lambda_costate[8, 4]);
    u_traj[7, 4] := LIMIT(u_min[4], u_traj[7, 4] - (rMPCGradStep * grad_u[7, 4]), u_max[4]);
    grad_u[7, 5] := (R_cost[5] * u_traj[7, 5]) + (B_mat[5, 5] * lambda_costate[8, 5]);
    u_traj[7, 5] := LIMIT(u_min[5], u_traj[7, 5] - (rMPCGradStep * grad_u[7, 5]), u_max[5]);
    grad_u[7, 6] := (R_cost[6] * u_traj[7, 6]) + (B_mat[6, 6] * lambda_costate[8, 6]) + (B_mat[7, 6] * lambda_costate[8, 7]);
    u_traj[7, 6] := LIMIT(u_min[6], u_traj[7, 6] - (rMPCGradStep * grad_u[7, 6]), u_max[6]);

    (* -------------------- PGD OPTIMIZATION ITERATION 4 OF 4 -------------------- *)
    (* Step 4.1: Forward State Propagation x_traj[k+1] = A * x_traj[k] + B * u_traj[k] *)
    x_traj[1, 1] := (A_mat[1, 1] * x_traj[0, 1]) + (B_mat[1, 1] * u_traj[0, 1]);
    x_traj[1, 2] := (A_mat[2, 1] * x_traj[0, 1]) + (A_mat[2, 2] * x_traj[0, 2]) + (A_mat[2, 3] * x_traj[0, 3]) + (A_mat[2, 4] * x_traj[0, 4]) + (B_mat[2, 2] * u_traj[0, 2]) + (B_mat[2, 3] * u_traj[0, 3]) + (B_mat[2, 4] * u_traj[0, 4]);
    x_traj[1, 3] := (A_mat[3, 2] * x_traj[0, 2]) + (A_mat[3, 3] * x_traj[0, 3]) + (B_mat[3, 2] * u_traj[0, 2]);
    x_traj[1, 4] := (A_mat[4, 2] * x_traj[0, 2]) + (A_mat[4, 4] * x_traj[0, 4]) + (B_mat[4, 4] * u_traj[0, 4]);
    x_traj[1, 5] := (A_mat[5, 5] * x_traj[0, 5]) + (B_mat[5, 5] * u_traj[0, 5]);
    x_traj[1, 6] := (A_mat[6, 6] * x_traj[0, 6]) + (A_mat[6, 7] * x_traj[0, 7]) + (B_mat[6, 6] * u_traj[0, 6]);
    x_traj[1, 7] := (A_mat[7, 6] * x_traj[0, 6]) + (A_mat[7, 7] * x_traj[0, 7]) + (B_mat[7, 6] * u_traj[0, 6]);
    x_traj[1, 8] := (A_mat[8, 8] * x_traj[0, 8]);
    x_traj[2, 1] := (A_mat[1, 1] * x_traj[1, 1]) + (B_mat[1, 1] * u_traj[1, 1]);
    x_traj[2, 2] := (A_mat[2, 1] * x_traj[1, 1]) + (A_mat[2, 2] * x_traj[1, 2]) + (A_mat[2, 3] * x_traj[1, 3]) + (A_mat[2, 4] * x_traj[1, 4]) + (B_mat[2, 2] * u_traj[1, 2]) + (B_mat[2, 3] * u_traj[1, 3]) + (B_mat[2, 4] * u_traj[1, 4]);
    x_traj[2, 3] := (A_mat[3, 2] * x_traj[1, 2]) + (A_mat[3, 3] * x_traj[1, 3]) + (B_mat[3, 2] * u_traj[1, 2]);
    x_traj[2, 4] := (A_mat[4, 2] * x_traj[1, 2]) + (A_mat[4, 4] * x_traj[1, 4]) + (B_mat[4, 4] * u_traj[1, 4]);
    x_traj[2, 5] := (A_mat[5, 5] * x_traj[1, 5]) + (B_mat[5, 5] * u_traj[1, 5]);
    x_traj[2, 6] := (A_mat[6, 6] * x_traj[1, 6]) + (A_mat[6, 7] * x_traj[1, 7]) + (B_mat[6, 6] * u_traj[1, 6]);
    x_traj[2, 7] := (A_mat[7, 6] * x_traj[1, 6]) + (A_mat[7, 7] * x_traj[1, 7]) + (B_mat[7, 6] * u_traj[1, 6]);
    x_traj[2, 8] := (A_mat[8, 8] * x_traj[1, 8]);
    x_traj[3, 1] := (A_mat[1, 1] * x_traj[2, 1]) + (B_mat[1, 1] * u_traj[2, 1]);
    x_traj[3, 2] := (A_mat[2, 1] * x_traj[2, 1]) + (A_mat[2, 2] * x_traj[2, 2]) + (A_mat[2, 3] * x_traj[2, 3]) + (A_mat[2, 4] * x_traj[2, 4]) + (B_mat[2, 2] * u_traj[2, 2]) + (B_mat[2, 3] * u_traj[2, 3]) + (B_mat[2, 4] * u_traj[2, 4]);
    x_traj[3, 3] := (A_mat[3, 2] * x_traj[2, 2]) + (A_mat[3, 3] * x_traj[2, 3]) + (B_mat[3, 2] * u_traj[2, 2]);
    x_traj[3, 4] := (A_mat[4, 2] * x_traj[2, 2]) + (A_mat[4, 4] * x_traj[2, 4]) + (B_mat[4, 4] * u_traj[2, 4]);
    x_traj[3, 5] := (A_mat[5, 5] * x_traj[2, 5]) + (B_mat[5, 5] * u_traj[2, 5]);
    x_traj[3, 6] := (A_mat[6, 6] * x_traj[2, 6]) + (A_mat[6, 7] * x_traj[2, 7]) + (B_mat[6, 6] * u_traj[2, 6]);
    x_traj[3, 7] := (A_mat[7, 6] * x_traj[2, 6]) + (A_mat[7, 7] * x_traj[2, 7]) + (B_mat[7, 6] * u_traj[2, 6]);
    x_traj[3, 8] := (A_mat[8, 8] * x_traj[2, 8]);
    x_traj[4, 1] := (A_mat[1, 1] * x_traj[3, 1]) + (B_mat[1, 1] * u_traj[3, 1]);
    x_traj[4, 2] := (A_mat[2, 1] * x_traj[3, 1]) + (A_mat[2, 2] * x_traj[3, 2]) + (A_mat[2, 3] * x_traj[3, 3]) + (A_mat[2, 4] * x_traj[3, 4]) + (B_mat[2, 2] * u_traj[3, 2]) + (B_mat[2, 3] * u_traj[3, 3]) + (B_mat[2, 4] * u_traj[3, 4]);
    x_traj[4, 3] := (A_mat[3, 2] * x_traj[3, 2]) + (A_mat[3, 3] * x_traj[3, 3]) + (B_mat[3, 2] * u_traj[3, 2]);
    x_traj[4, 4] := (A_mat[4, 2] * x_traj[3, 2]) + (A_mat[4, 4] * x_traj[3, 4]) + (B_mat[4, 4] * u_traj[3, 4]);
    x_traj[4, 5] := (A_mat[5, 5] * x_traj[3, 5]) + (B_mat[5, 5] * u_traj[3, 5]);
    x_traj[4, 6] := (A_mat[6, 6] * x_traj[3, 6]) + (A_mat[6, 7] * x_traj[3, 7]) + (B_mat[6, 6] * u_traj[3, 6]);
    x_traj[4, 7] := (A_mat[7, 6] * x_traj[3, 6]) + (A_mat[7, 7] * x_traj[3, 7]) + (B_mat[7, 6] * u_traj[3, 6]);
    x_traj[4, 8] := (A_mat[8, 8] * x_traj[3, 8]);
    x_traj[5, 1] := (A_mat[1, 1] * x_traj[4, 1]) + (B_mat[1, 1] * u_traj[4, 1]);
    x_traj[5, 2] := (A_mat[2, 1] * x_traj[4, 1]) + (A_mat[2, 2] * x_traj[4, 2]) + (A_mat[2, 3] * x_traj[4, 3]) + (A_mat[2, 4] * x_traj[4, 4]) + (B_mat[2, 2] * u_traj[4, 2]) + (B_mat[2, 3] * u_traj[4, 3]) + (B_mat[2, 4] * u_traj[4, 4]);
    x_traj[5, 3] := (A_mat[3, 2] * x_traj[4, 2]) + (A_mat[3, 3] * x_traj[4, 3]) + (B_mat[3, 2] * u_traj[4, 2]);
    x_traj[5, 4] := (A_mat[4, 2] * x_traj[4, 2]) + (A_mat[4, 4] * x_traj[4, 4]) + (B_mat[4, 4] * u_traj[4, 4]);
    x_traj[5, 5] := (A_mat[5, 5] * x_traj[4, 5]) + (B_mat[5, 5] * u_traj[4, 5]);
    x_traj[5, 6] := (A_mat[6, 6] * x_traj[4, 6]) + (A_mat[6, 7] * x_traj[4, 7]) + (B_mat[6, 6] * u_traj[4, 6]);
    x_traj[5, 7] := (A_mat[7, 6] * x_traj[4, 6]) + (A_mat[7, 7] * x_traj[4, 7]) + (B_mat[7, 6] * u_traj[4, 6]);
    x_traj[5, 8] := (A_mat[8, 8] * x_traj[4, 8]);
    x_traj[6, 1] := (A_mat[1, 1] * x_traj[5, 1]) + (B_mat[1, 1] * u_traj[5, 1]);
    x_traj[6, 2] := (A_mat[2, 1] * x_traj[5, 1]) + (A_mat[2, 2] * x_traj[5, 2]) + (A_mat[2, 3] * x_traj[5, 3]) + (A_mat[2, 4] * x_traj[5, 4]) + (B_mat[2, 2] * u_traj[5, 2]) + (B_mat[2, 3] * u_traj[5, 3]) + (B_mat[2, 4] * u_traj[5, 4]);
    x_traj[6, 3] := (A_mat[3, 2] * x_traj[5, 2]) + (A_mat[3, 3] * x_traj[5, 3]) + (B_mat[3, 2] * u_traj[5, 2]);
    x_traj[6, 4] := (A_mat[4, 2] * x_traj[5, 2]) + (A_mat[4, 4] * x_traj[5, 4]) + (B_mat[4, 4] * u_traj[5, 4]);
    x_traj[6, 5] := (A_mat[5, 5] * x_traj[5, 5]) + (B_mat[5, 5] * u_traj[5, 5]);
    x_traj[6, 6] := (A_mat[6, 6] * x_traj[5, 6]) + (A_mat[6, 7] * x_traj[5, 7]) + (B_mat[6, 6] * u_traj[5, 6]);
    x_traj[6, 7] := (A_mat[7, 6] * x_traj[5, 6]) + (A_mat[7, 7] * x_traj[5, 7]) + (B_mat[7, 6] * u_traj[5, 6]);
    x_traj[6, 8] := (A_mat[8, 8] * x_traj[5, 8]);
    x_traj[7, 1] := (A_mat[1, 1] * x_traj[6, 1]) + (B_mat[1, 1] * u_traj[6, 1]);
    x_traj[7, 2] := (A_mat[2, 1] * x_traj[6, 1]) + (A_mat[2, 2] * x_traj[6, 2]) + (A_mat[2, 3] * x_traj[6, 3]) + (A_mat[2, 4] * x_traj[6, 4]) + (B_mat[2, 2] * u_traj[6, 2]) + (B_mat[2, 3] * u_traj[6, 3]) + (B_mat[2, 4] * u_traj[6, 4]);
    x_traj[7, 3] := (A_mat[3, 2] * x_traj[6, 2]) + (A_mat[3, 3] * x_traj[6, 3]) + (B_mat[3, 2] * u_traj[6, 2]);
    x_traj[7, 4] := (A_mat[4, 2] * x_traj[6, 2]) + (A_mat[4, 4] * x_traj[6, 4]) + (B_mat[4, 4] * u_traj[6, 4]);
    x_traj[7, 5] := (A_mat[5, 5] * x_traj[6, 5]) + (B_mat[5, 5] * u_traj[6, 5]);
    x_traj[7, 6] := (A_mat[6, 6] * x_traj[6, 6]) + (A_mat[6, 7] * x_traj[6, 7]) + (B_mat[6, 6] * u_traj[6, 6]);
    x_traj[7, 7] := (A_mat[7, 6] * x_traj[6, 6]) + (A_mat[7, 7] * x_traj[6, 7]) + (B_mat[7, 6] * u_traj[6, 6]);
    x_traj[7, 8] := (A_mat[8, 8] * x_traj[6, 8]);
    x_traj[8, 1] := (A_mat[1, 1] * x_traj[7, 1]) + (B_mat[1, 1] * u_traj[7, 1]);
    x_traj[8, 2] := (A_mat[2, 1] * x_traj[7, 1]) + (A_mat[2, 2] * x_traj[7, 2]) + (A_mat[2, 3] * x_traj[7, 3]) + (A_mat[2, 4] * x_traj[7, 4]) + (B_mat[2, 2] * u_traj[7, 2]) + (B_mat[2, 3] * u_traj[7, 3]) + (B_mat[2, 4] * u_traj[7, 4]);
    x_traj[8, 3] := (A_mat[3, 2] * x_traj[7, 2]) + (A_mat[3, 3] * x_traj[7, 3]) + (B_mat[3, 2] * u_traj[7, 2]);
    x_traj[8, 4] := (A_mat[4, 2] * x_traj[7, 2]) + (A_mat[4, 4] * x_traj[7, 4]) + (B_mat[4, 4] * u_traj[7, 4]);
    x_traj[8, 5] := (A_mat[5, 5] * x_traj[7, 5]) + (B_mat[5, 5] * u_traj[7, 5]);
    x_traj[8, 6] := (A_mat[6, 6] * x_traj[7, 6]) + (A_mat[6, 7] * x_traj[7, 7]) + (B_mat[6, 6] * u_traj[7, 6]);
    x_traj[8, 7] := (A_mat[7, 6] * x_traj[7, 6]) + (A_mat[7, 7] * x_traj[7, 7]) + (B_mat[7, 6] * u_traj[7, 6]);
    x_traj[8, 8] := (A_mat[8, 8] * x_traj[7, 8]);

    (* Step 4.2: Terminal Costate Evaluation at Horizon N=8: lambda[8] = P * (x[8] - x_ref) *)
    lambda_costate[8, 1] := P_term[1] * (x_traj[8, 1] - x_ref[1]);
    lambda_costate[8, 2] := P_term[2] * (x_traj[8, 2] - x_ref[2]);
    lambda_costate[8, 3] := P_term[3] * (x_traj[8, 3] - x_ref[3]);
    lambda_costate[8, 4] := P_term[4] * (x_traj[8, 4] - x_ref[4]);
    lambda_costate[8, 5] := P_term[5] * (x_traj[8, 5] - x_ref[5]);
    lambda_costate[8, 6] := P_term[6] * (x_traj[8, 6] - x_ref[6]);
    lambda_costate[8, 7] := P_term[7] * (x_traj[8, 7] - x_ref[7]);
    lambda_costate[8, 8] := P_term[8] * (x_traj[8, 8] - x_ref[8]);

    (* Step 4.3: Backward Adjoint Costate Propagation: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
    lambda_costate[7, 1] := (Q_cost[1] * (x_traj[7, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[8, 1]) + (A_mat[2, 1] * lambda_costate[8, 2]);
    lambda_costate[7, 2] := (Q_cost[2] * (x_traj[7, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[8, 2]) + (A_mat[3, 2] * lambda_costate[8, 3]) + (A_mat[4, 2] * lambda_costate[8, 4]);
    lambda_costate[7, 3] := (Q_cost[3] * (x_traj[7, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[8, 2]) + (A_mat[3, 3] * lambda_costate[8, 3]);
    lambda_costate[7, 4] := (Q_cost[4] * (x_traj[7, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[8, 2]) + (A_mat[4, 4] * lambda_costate[8, 4]);
    lambda_costate[7, 5] := (Q_cost[5] * (x_traj[7, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[8, 5]);
    lambda_costate[7, 6] := (Q_cost[6] * (x_traj[7, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[8, 6]) + (A_mat[7, 6] * lambda_costate[8, 7]);
    lambda_costate[7, 7] := (Q_cost[7] * (x_traj[7, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[8, 6]) + (A_mat[7, 7] * lambda_costate[8, 7]);
    lambda_costate[7, 8] := (Q_cost[8] * (x_traj[7, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[8, 8]);
    lambda_costate[6, 1] := (Q_cost[1] * (x_traj[6, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[7, 1]) + (A_mat[2, 1] * lambda_costate[7, 2]);
    lambda_costate[6, 2] := (Q_cost[2] * (x_traj[6, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[7, 2]) + (A_mat[3, 2] * lambda_costate[7, 3]) + (A_mat[4, 2] * lambda_costate[7, 4]);
    lambda_costate[6, 3] := (Q_cost[3] * (x_traj[6, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[7, 2]) + (A_mat[3, 3] * lambda_costate[7, 3]);
    lambda_costate[6, 4] := (Q_cost[4] * (x_traj[6, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[7, 2]) + (A_mat[4, 4] * lambda_costate[7, 4]);
    lambda_costate[6, 5] := (Q_cost[5] * (x_traj[6, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[7, 5]);
    lambda_costate[6, 6] := (Q_cost[6] * (x_traj[6, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[7, 6]) + (A_mat[7, 6] * lambda_costate[7, 7]);
    lambda_costate[6, 7] := (Q_cost[7] * (x_traj[6, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[7, 6]) + (A_mat[7, 7] * lambda_costate[7, 7]);
    lambda_costate[6, 8] := (Q_cost[8] * (x_traj[6, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[7, 8]);
    lambda_costate[5, 1] := (Q_cost[1] * (x_traj[5, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[6, 1]) + (A_mat[2, 1] * lambda_costate[6, 2]);
    lambda_costate[5, 2] := (Q_cost[2] * (x_traj[5, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[6, 2]) + (A_mat[3, 2] * lambda_costate[6, 3]) + (A_mat[4, 2] * lambda_costate[6, 4]);
    lambda_costate[5, 3] := (Q_cost[3] * (x_traj[5, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[6, 2]) + (A_mat[3, 3] * lambda_costate[6, 3]);
    lambda_costate[5, 4] := (Q_cost[4] * (x_traj[5, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[6, 2]) + (A_mat[4, 4] * lambda_costate[6, 4]);
    lambda_costate[5, 5] := (Q_cost[5] * (x_traj[5, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[6, 5]);
    lambda_costate[5, 6] := (Q_cost[6] * (x_traj[5, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[6, 6]) + (A_mat[7, 6] * lambda_costate[6, 7]);
    lambda_costate[5, 7] := (Q_cost[7] * (x_traj[5, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[6, 6]) + (A_mat[7, 7] * lambda_costate[6, 7]);
    lambda_costate[5, 8] := (Q_cost[8] * (x_traj[5, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[6, 8]);
    lambda_costate[4, 1] := (Q_cost[1] * (x_traj[4, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[5, 1]) + (A_mat[2, 1] * lambda_costate[5, 2]);
    lambda_costate[4, 2] := (Q_cost[2] * (x_traj[4, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[5, 2]) + (A_mat[3, 2] * lambda_costate[5, 3]) + (A_mat[4, 2] * lambda_costate[5, 4]);
    lambda_costate[4, 3] := (Q_cost[3] * (x_traj[4, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[5, 2]) + (A_mat[3, 3] * lambda_costate[5, 3]);
    lambda_costate[4, 4] := (Q_cost[4] * (x_traj[4, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[5, 2]) + (A_mat[4, 4] * lambda_costate[5, 4]);
    lambda_costate[4, 5] := (Q_cost[5] * (x_traj[4, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[5, 5]);
    lambda_costate[4, 6] := (Q_cost[6] * (x_traj[4, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[5, 6]) + (A_mat[7, 6] * lambda_costate[5, 7]);
    lambda_costate[4, 7] := (Q_cost[7] * (x_traj[4, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[5, 6]) + (A_mat[7, 7] * lambda_costate[5, 7]);
    lambda_costate[4, 8] := (Q_cost[8] * (x_traj[4, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[5, 8]);
    lambda_costate[3, 1] := (Q_cost[1] * (x_traj[3, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[4, 1]) + (A_mat[2, 1] * lambda_costate[4, 2]);
    lambda_costate[3, 2] := (Q_cost[2] * (x_traj[3, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[4, 2]) + (A_mat[3, 2] * lambda_costate[4, 3]) + (A_mat[4, 2] * lambda_costate[4, 4]);
    lambda_costate[3, 3] := (Q_cost[3] * (x_traj[3, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[4, 2]) + (A_mat[3, 3] * lambda_costate[4, 3]);
    lambda_costate[3, 4] := (Q_cost[4] * (x_traj[3, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[4, 2]) + (A_mat[4, 4] * lambda_costate[4, 4]);
    lambda_costate[3, 5] := (Q_cost[5] * (x_traj[3, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[4, 5]);
    lambda_costate[3, 6] := (Q_cost[6] * (x_traj[3, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[4, 6]) + (A_mat[7, 6] * lambda_costate[4, 7]);
    lambda_costate[3, 7] := (Q_cost[7] * (x_traj[3, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[4, 6]) + (A_mat[7, 7] * lambda_costate[4, 7]);
    lambda_costate[3, 8] := (Q_cost[8] * (x_traj[3, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[4, 8]);
    lambda_costate[2, 1] := (Q_cost[1] * (x_traj[2, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[3, 1]) + (A_mat[2, 1] * lambda_costate[3, 2]);
    lambda_costate[2, 2] := (Q_cost[2] * (x_traj[2, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[3, 2]) + (A_mat[3, 2] * lambda_costate[3, 3]) + (A_mat[4, 2] * lambda_costate[3, 4]);
    lambda_costate[2, 3] := (Q_cost[3] * (x_traj[2, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[3, 2]) + (A_mat[3, 3] * lambda_costate[3, 3]);
    lambda_costate[2, 4] := (Q_cost[4] * (x_traj[2, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[3, 2]) + (A_mat[4, 4] * lambda_costate[3, 4]);
    lambda_costate[2, 5] := (Q_cost[5] * (x_traj[2, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[3, 5]);
    lambda_costate[2, 6] := (Q_cost[6] * (x_traj[2, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[3, 6]) + (A_mat[7, 6] * lambda_costate[3, 7]);
    lambda_costate[2, 7] := (Q_cost[7] * (x_traj[2, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[3, 6]) + (A_mat[7, 7] * lambda_costate[3, 7]);
    lambda_costate[2, 8] := (Q_cost[8] * (x_traj[2, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[3, 8]);
    lambda_costate[1, 1] := (Q_cost[1] * (x_traj[1, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[2, 1]) + (A_mat[2, 1] * lambda_costate[2, 2]);
    lambda_costate[1, 2] := (Q_cost[2] * (x_traj[1, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[2, 2]) + (A_mat[3, 2] * lambda_costate[2, 3]) + (A_mat[4, 2] * lambda_costate[2, 4]);
    lambda_costate[1, 3] := (Q_cost[3] * (x_traj[1, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[2, 2]) + (A_mat[3, 3] * lambda_costate[2, 3]);
    lambda_costate[1, 4] := (Q_cost[4] * (x_traj[1, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[2, 2]) + (A_mat[4, 4] * lambda_costate[2, 4]);
    lambda_costate[1, 5] := (Q_cost[5] * (x_traj[1, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[2, 5]);
    lambda_costate[1, 6] := (Q_cost[6] * (x_traj[1, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[2, 6]) + (A_mat[7, 6] * lambda_costate[2, 7]);
    lambda_costate[1, 7] := (Q_cost[7] * (x_traj[1, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[2, 6]) + (A_mat[7, 7] * lambda_costate[2, 7]);
    lambda_costate[1, 8] := (Q_cost[8] * (x_traj[1, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[2, 8]);
    lambda_costate[0, 1] := (Q_cost[1] * (x_traj[0, 1] - x_ref[1])) + (A_mat[1, 1] * lambda_costate[1, 1]) + (A_mat[2, 1] * lambda_costate[1, 2]);
    lambda_costate[0, 2] := (Q_cost[2] * (x_traj[0, 2] - x_ref[2])) + (A_mat[2, 2] * lambda_costate[1, 2]) + (A_mat[3, 2] * lambda_costate[1, 3]) + (A_mat[4, 2] * lambda_costate[1, 4]);
    lambda_costate[0, 3] := (Q_cost[3] * (x_traj[0, 3] - x_ref[3])) + (A_mat[2, 3] * lambda_costate[1, 2]) + (A_mat[3, 3] * lambda_costate[1, 3]);
    lambda_costate[0, 4] := (Q_cost[4] * (x_traj[0, 4] - x_ref[4])) + (A_mat[2, 4] * lambda_costate[1, 2]) + (A_mat[4, 4] * lambda_costate[1, 4]);
    lambda_costate[0, 5] := (Q_cost[5] * (x_traj[0, 5] - x_ref[5])) + (A_mat[5, 5] * lambda_costate[1, 5]);
    lambda_costate[0, 6] := (Q_cost[6] * (x_traj[0, 6] - x_ref[6])) + (A_mat[6, 6] * lambda_costate[1, 6]) + (A_mat[7, 6] * lambda_costate[1, 7]);
    lambda_costate[0, 7] := (Q_cost[7] * (x_traj[0, 7] - x_ref[7])) + (A_mat[6, 7] * lambda_costate[1, 6]) + (A_mat[7, 7] * lambda_costate[1, 7]);
    lambda_costate[0, 8] := (Q_cost[8] * (x_traj[0, 8] - x_ref[8])) + (A_mat[8, 8] * lambda_costate[1, 8]);

    (* Step 4.4: Gradient Evaluation & Projected Actuator Update: grad_u = R*u + B^T*lambda *)
    grad_u[0, 1] := (R_cost[1] * u_traj[0, 1]) + (B_mat[1, 1] * lambda_costate[1, 1]);
    u_traj[0, 1] := LIMIT(u_min[1], u_traj[0, 1] - (rMPCGradStep * grad_u[0, 1]), u_max[1]);
    grad_u[0, 2] := (R_cost[2] * u_traj[0, 2]) + (B_mat[2, 2] * lambda_costate[1, 2]) + (B_mat[3, 2] * lambda_costate[1, 3]);
    u_traj[0, 2] := LIMIT(u_min[2], u_traj[0, 2] - (rMPCGradStep * grad_u[0, 2]), u_max[2]);
    grad_u[0, 3] := (R_cost[3] * u_traj[0, 3]) + (B_mat[2, 3] * lambda_costate[1, 2]);
    u_traj[0, 3] := LIMIT(u_min[3], u_traj[0, 3] - (rMPCGradStep * grad_u[0, 3]), u_max[3]);
    grad_u[0, 4] := (R_cost[4] * u_traj[0, 4]) + (B_mat[2, 4] * lambda_costate[1, 2]) + (B_mat[4, 4] * lambda_costate[1, 4]);
    u_traj[0, 4] := LIMIT(u_min[4], u_traj[0, 4] - (rMPCGradStep * grad_u[0, 4]), u_max[4]);
    grad_u[0, 5] := (R_cost[5] * u_traj[0, 5]) + (B_mat[5, 5] * lambda_costate[1, 5]);
    u_traj[0, 5] := LIMIT(u_min[5], u_traj[0, 5] - (rMPCGradStep * grad_u[0, 5]), u_max[5]);
    grad_u[0, 6] := (R_cost[6] * u_traj[0, 6]) + (B_mat[6, 6] * lambda_costate[1, 6]) + (B_mat[7, 6] * lambda_costate[1, 7]);
    u_traj[0, 6] := LIMIT(u_min[6], u_traj[0, 6] - (rMPCGradStep * grad_u[0, 6]), u_max[6]);
    grad_u[1, 1] := (R_cost[1] * u_traj[1, 1]) + (B_mat[1, 1] * lambda_costate[2, 1]);
    u_traj[1, 1] := LIMIT(u_min[1], u_traj[1, 1] - (rMPCGradStep * grad_u[1, 1]), u_max[1]);
    grad_u[1, 2] := (R_cost[2] * u_traj[1, 2]) + (B_mat[2, 2] * lambda_costate[2, 2]) + (B_mat[3, 2] * lambda_costate[2, 3]);
    u_traj[1, 2] := LIMIT(u_min[2], u_traj[1, 2] - (rMPCGradStep * grad_u[1, 2]), u_max[2]);
    grad_u[1, 3] := (R_cost[3] * u_traj[1, 3]) + (B_mat[2, 3] * lambda_costate[2, 2]);
    u_traj[1, 3] := LIMIT(u_min[3], u_traj[1, 3] - (rMPCGradStep * grad_u[1, 3]), u_max[3]);
    grad_u[1, 4] := (R_cost[4] * u_traj[1, 4]) + (B_mat[2, 4] * lambda_costate[2, 2]) + (B_mat[4, 4] * lambda_costate[2, 4]);
    u_traj[1, 4] := LIMIT(u_min[4], u_traj[1, 4] - (rMPCGradStep * grad_u[1, 4]), u_max[4]);
    grad_u[1, 5] := (R_cost[5] * u_traj[1, 5]) + (B_mat[5, 5] * lambda_costate[2, 5]);
    u_traj[1, 5] := LIMIT(u_min[5], u_traj[1, 5] - (rMPCGradStep * grad_u[1, 5]), u_max[5]);
    grad_u[1, 6] := (R_cost[6] * u_traj[1, 6]) + (B_mat[6, 6] * lambda_costate[2, 6]) + (B_mat[7, 6] * lambda_costate[2, 7]);
    u_traj[1, 6] := LIMIT(u_min[6], u_traj[1, 6] - (rMPCGradStep * grad_u[1, 6]), u_max[6]);
    grad_u[2, 1] := (R_cost[1] * u_traj[2, 1]) + (B_mat[1, 1] * lambda_costate[3, 1]);
    u_traj[2, 1] := LIMIT(u_min[1], u_traj[2, 1] - (rMPCGradStep * grad_u[2, 1]), u_max[1]);
    grad_u[2, 2] := (R_cost[2] * u_traj[2, 2]) + (B_mat[2, 2] * lambda_costate[3, 2]) + (B_mat[3, 2] * lambda_costate[3, 3]);
    u_traj[2, 2] := LIMIT(u_min[2], u_traj[2, 2] - (rMPCGradStep * grad_u[2, 2]), u_max[2]);
    grad_u[2, 3] := (R_cost[3] * u_traj[2, 3]) + (B_mat[2, 3] * lambda_costate[3, 2]);
    u_traj[2, 3] := LIMIT(u_min[3], u_traj[2, 3] - (rMPCGradStep * grad_u[2, 3]), u_max[3]);
    grad_u[2, 4] := (R_cost[4] * u_traj[2, 4]) + (B_mat[2, 4] * lambda_costate[3, 2]) + (B_mat[4, 4] * lambda_costate[3, 4]);
    u_traj[2, 4] := LIMIT(u_min[4], u_traj[2, 4] - (rMPCGradStep * grad_u[2, 4]), u_max[4]);
    grad_u[2, 5] := (R_cost[5] * u_traj[2, 5]) + (B_mat[5, 5] * lambda_costate[3, 5]);
    u_traj[2, 5] := LIMIT(u_min[5], u_traj[2, 5] - (rMPCGradStep * grad_u[2, 5]), u_max[5]);
    grad_u[2, 6] := (R_cost[6] * u_traj[2, 6]) + (B_mat[6, 6] * lambda_costate[3, 6]) + (B_mat[7, 6] * lambda_costate[3, 7]);
    u_traj[2, 6] := LIMIT(u_min[6], u_traj[2, 6] - (rMPCGradStep * grad_u[2, 6]), u_max[6]);
    grad_u[3, 1] := (R_cost[1] * u_traj[3, 1]) + (B_mat[1, 1] * lambda_costate[4, 1]);
    u_traj[3, 1] := LIMIT(u_min[1], u_traj[3, 1] - (rMPCGradStep * grad_u[3, 1]), u_max[1]);
    grad_u[3, 2] := (R_cost[2] * u_traj[3, 2]) + (B_mat[2, 2] * lambda_costate[4, 2]) + (B_mat[3, 2] * lambda_costate[4, 3]);
    u_traj[3, 2] := LIMIT(u_min[2], u_traj[3, 2] - (rMPCGradStep * grad_u[3, 2]), u_max[2]);
    grad_u[3, 3] := (R_cost[3] * u_traj[3, 3]) + (B_mat[2, 3] * lambda_costate[4, 2]);
    u_traj[3, 3] := LIMIT(u_min[3], u_traj[3, 3] - (rMPCGradStep * grad_u[3, 3]), u_max[3]);
    grad_u[3, 4] := (R_cost[4] * u_traj[3, 4]) + (B_mat[2, 4] * lambda_costate[4, 2]) + (B_mat[4, 4] * lambda_costate[4, 4]);
    u_traj[3, 4] := LIMIT(u_min[4], u_traj[3, 4] - (rMPCGradStep * grad_u[3, 4]), u_max[4]);
    grad_u[3, 5] := (R_cost[5] * u_traj[3, 5]) + (B_mat[5, 5] * lambda_costate[4, 5]);
    u_traj[3, 5] := LIMIT(u_min[5], u_traj[3, 5] - (rMPCGradStep * grad_u[3, 5]), u_max[5]);
    grad_u[3, 6] := (R_cost[6] * u_traj[3, 6]) + (B_mat[6, 6] * lambda_costate[4, 6]) + (B_mat[7, 6] * lambda_costate[4, 7]);
    u_traj[3, 6] := LIMIT(u_min[6], u_traj[3, 6] - (rMPCGradStep * grad_u[3, 6]), u_max[6]);
    grad_u[4, 1] := (R_cost[1] * u_traj[4, 1]) + (B_mat[1, 1] * lambda_costate[5, 1]);
    u_traj[4, 1] := LIMIT(u_min[1], u_traj[4, 1] - (rMPCGradStep * grad_u[4, 1]), u_max[1]);
    grad_u[4, 2] := (R_cost[2] * u_traj[4, 2]) + (B_mat[2, 2] * lambda_costate[5, 2]) + (B_mat[3, 2] * lambda_costate[5, 3]);
    u_traj[4, 2] := LIMIT(u_min[2], u_traj[4, 2] - (rMPCGradStep * grad_u[4, 2]), u_max[2]);
    grad_u[4, 3] := (R_cost[3] * u_traj[4, 3]) + (B_mat[2, 3] * lambda_costate[5, 2]);
    u_traj[4, 3] := LIMIT(u_min[3], u_traj[4, 3] - (rMPCGradStep * grad_u[4, 3]), u_max[3]);
    grad_u[4, 4] := (R_cost[4] * u_traj[4, 4]) + (B_mat[2, 4] * lambda_costate[5, 2]) + (B_mat[4, 4] * lambda_costate[5, 4]);
    u_traj[4, 4] := LIMIT(u_min[4], u_traj[4, 4] - (rMPCGradStep * grad_u[4, 4]), u_max[4]);
    grad_u[4, 5] := (R_cost[5] * u_traj[4, 5]) + (B_mat[5, 5] * lambda_costate[5, 5]);
    u_traj[4, 5] := LIMIT(u_min[5], u_traj[4, 5] - (rMPCGradStep * grad_u[4, 5]), u_max[5]);
    grad_u[4, 6] := (R_cost[6] * u_traj[4, 6]) + (B_mat[6, 6] * lambda_costate[5, 6]) + (B_mat[7, 6] * lambda_costate[5, 7]);
    u_traj[4, 6] := LIMIT(u_min[6], u_traj[4, 6] - (rMPCGradStep * grad_u[4, 6]), u_max[6]);
    grad_u[5, 1] := (R_cost[1] * u_traj[5, 1]) + (B_mat[1, 1] * lambda_costate[6, 1]);
    u_traj[5, 1] := LIMIT(u_min[1], u_traj[5, 1] - (rMPCGradStep * grad_u[5, 1]), u_max[1]);
    grad_u[5, 2] := (R_cost[2] * u_traj[5, 2]) + (B_mat[2, 2] * lambda_costate[6, 2]) + (B_mat[3, 2] * lambda_costate[6, 3]);
    u_traj[5, 2] := LIMIT(u_min[2], u_traj[5, 2] - (rMPCGradStep * grad_u[5, 2]), u_max[2]);
    grad_u[5, 3] := (R_cost[3] * u_traj[5, 3]) + (B_mat[2, 3] * lambda_costate[6, 2]);
    u_traj[5, 3] := LIMIT(u_min[3], u_traj[5, 3] - (rMPCGradStep * grad_u[5, 3]), u_max[3]);
    grad_u[5, 4] := (R_cost[4] * u_traj[5, 4]) + (B_mat[2, 4] * lambda_costate[6, 2]) + (B_mat[4, 4] * lambda_costate[6, 4]);
    u_traj[5, 4] := LIMIT(u_min[4], u_traj[5, 4] - (rMPCGradStep * grad_u[5, 4]), u_max[4]);
    grad_u[5, 5] := (R_cost[5] * u_traj[5, 5]) + (B_mat[5, 5] * lambda_costate[6, 5]);
    u_traj[5, 5] := LIMIT(u_min[5], u_traj[5, 5] - (rMPCGradStep * grad_u[5, 5]), u_max[5]);
    grad_u[5, 6] := (R_cost[6] * u_traj[5, 6]) + (B_mat[6, 6] * lambda_costate[6, 6]) + (B_mat[7, 6] * lambda_costate[6, 7]);
    u_traj[5, 6] := LIMIT(u_min[6], u_traj[5, 6] - (rMPCGradStep * grad_u[5, 6]), u_max[6]);
    grad_u[6, 1] := (R_cost[1] * u_traj[6, 1]) + (B_mat[1, 1] * lambda_costate[7, 1]);
    u_traj[6, 1] := LIMIT(u_min[1], u_traj[6, 1] - (rMPCGradStep * grad_u[6, 1]), u_max[1]);
    grad_u[6, 2] := (R_cost[2] * u_traj[6, 2]) + (B_mat[2, 2] * lambda_costate[7, 2]) + (B_mat[3, 2] * lambda_costate[7, 3]);
    u_traj[6, 2] := LIMIT(u_min[2], u_traj[6, 2] - (rMPCGradStep * grad_u[6, 2]), u_max[2]);
    grad_u[6, 3] := (R_cost[3] * u_traj[6, 3]) + (B_mat[2, 3] * lambda_costate[7, 2]);
    u_traj[6, 3] := LIMIT(u_min[3], u_traj[6, 3] - (rMPCGradStep * grad_u[6, 3]), u_max[3]);
    grad_u[6, 4] := (R_cost[4] * u_traj[6, 4]) + (B_mat[2, 4] * lambda_costate[7, 2]) + (B_mat[4, 4] * lambda_costate[7, 4]);
    u_traj[6, 4] := LIMIT(u_min[4], u_traj[6, 4] - (rMPCGradStep * grad_u[6, 4]), u_max[4]);
    grad_u[6, 5] := (R_cost[5] * u_traj[6, 5]) + (B_mat[5, 5] * lambda_costate[7, 5]);
    u_traj[6, 5] := LIMIT(u_min[5], u_traj[6, 5] - (rMPCGradStep * grad_u[6, 5]), u_max[5]);
    grad_u[6, 6] := (R_cost[6] * u_traj[6, 6]) + (B_mat[6, 6] * lambda_costate[7, 6]) + (B_mat[7, 6] * lambda_costate[7, 7]);
    u_traj[6, 6] := LIMIT(u_min[6], u_traj[6, 6] - (rMPCGradStep * grad_u[6, 6]), u_max[6]);
    grad_u[7, 1] := (R_cost[1] * u_traj[7, 1]) + (B_mat[1, 1] * lambda_costate[8, 1]);
    u_traj[7, 1] := LIMIT(u_min[1], u_traj[7, 1] - (rMPCGradStep * grad_u[7, 1]), u_max[1]);
    grad_u[7, 2] := (R_cost[2] * u_traj[7, 2]) + (B_mat[2, 2] * lambda_costate[8, 2]) + (B_mat[3, 2] * lambda_costate[8, 3]);
    u_traj[7, 2] := LIMIT(u_min[2], u_traj[7, 2] - (rMPCGradStep * grad_u[7, 2]), u_max[2]);
    grad_u[7, 3] := (R_cost[3] * u_traj[7, 3]) + (B_mat[2, 3] * lambda_costate[8, 2]);
    u_traj[7, 3] := LIMIT(u_min[3], u_traj[7, 3] - (rMPCGradStep * grad_u[7, 3]), u_max[3]);
    grad_u[7, 4] := (R_cost[4] * u_traj[7, 4]) + (B_mat[2, 4] * lambda_costate[8, 2]) + (B_mat[4, 4] * lambda_costate[8, 4]);
    u_traj[7, 4] := LIMIT(u_min[4], u_traj[7, 4] - (rMPCGradStep * grad_u[7, 4]), u_max[4]);
    grad_u[7, 5] := (R_cost[5] * u_traj[7, 5]) + (B_mat[5, 5] * lambda_costate[8, 5]);
    u_traj[7, 5] := LIMIT(u_min[5], u_traj[7, 5] - (rMPCGradStep * grad_u[7, 5]), u_max[5]);
    grad_u[7, 6] := (R_cost[6] * u_traj[7, 6]) + (B_mat[6, 6] * lambda_costate[8, 6]) + (B_mat[7, 6] * lambda_costate[8, 7]);
    u_traj[7, 6] := LIMIT(u_min[6], u_traj[7, 6] - (rMPCGradStep * grad_u[7, 6]), u_max[6]);

    (* 3.5 Extract Receding Horizon Optimal Actuator Commands (Stage k=0) with Slew Limiting *)
    (* Actuator 1: Infrared Heating Lamp Power [%] *)
    rInfraredLampPower_pct := LIMIT(rInfraredLampPower_pct - du_max[1], u_traj[0, 1], rInfraredLampPower_pct + du_max[1]);
    (* Actuator 2: Servo Stretch Rod Speed [mm/s] *)
    rServoStretchSpeed_mms := LIMIT(rServoStretchSpeed_mms - (du_max[2] * 250.0), u_traj[0, 2] * 250.0, rServoStretchSpeed_mms + (du_max[2] * 250.0));
    (* Actuator 5: Cleanroom Isolator HEPA Supply Blower Speed [%] *)
    rIsolatorFanVFD_pct := LIMIT(rIsolatorFanVFD_pct - du_max[5], u_traj[0, 5], rIsolatorFanVFD_pct + du_max[5]);
    (* Actuator 6: Sanitary Dosing Valve Proportional Lift [%] *)
    rProductDosingValveLift_pct := LIMIT(rProductDosingValveLift_pct - du_max[6], u_traj[0, 6], rProductDosingValveLift_pct + du_max[6]);
ELSE
    (* Feedforward Baseline Control when MPC is Disabled or Machine Not in Execute *)
    IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
        rInfraredLampPower_pct := 72.5;
        rServoStretchSpeed_mms := rSpStretchSpeed_mms;
        rIsolatorFanVFD_pct := 65.0;
        rProductDosingValveLift_pct := 100.0;
    ELSE
        rInfraredLampPower_pct := 15.0; (* Standby warm-up power *)
        rServoStretchSpeed_mms := 0.0;
        rIsolatorFanVFD_pct := 40.0;    (* Minimum barrier purge *)
        rProductDosingValveLift_pct := 0.0;
    END_IF;
END_IF;


(* ======================================================================================================================== *)
(* PHASE 4: PHYSICAL ROTARY CAROUSEL SYNCHRONIZATION, KINEMATICS & PROCESS SUBSYSTEM SUPERVISION                             *)
(* ======================================================================================================================== *)
(* Controls continuous mechanical integration across 5 synchronized rotary carousels:                                      *)
(*   1. Master Virtual Electronic Line Shaft (ELS) Angular Motion Generator & Kinematic Camming                              *)
(*   2. 8-Zone Infrared Preform Heating Oven with Thermal Radiation Profiling & Neck Shield Cooling                         *)
(*   3. 24-Cavity Rotary High-Pressure 40-bar Stretch Blow Molding with Dynamic Air Recovery System (ARS)                   *)
(*   4. 48-Valve Non-Contact Electromagnetic Inductive Flowmeter Aseptic Filling Carousel                                    *)
(*   5. 18-Head Rotary Capper with Magnetic Hysteresis Clutch Torque/Angle/Pitch Supervision                                 *)
(*   6. Multi-Station In-Line Rejection & Pneumatic High-Speed Sorting Pusher Gates                                          *)
(* ======================================================================================================================== *)

(* 4.1 Master Virtual Electronic Line Shaft (ELS) Motion Kernel *)
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    rMainTurretSpeed_rpm := (rSpLineSpeed_bph / 60.0) / 24.0; (* 54,000 bph / (60 min/h * 24 cavities) = 37.5 rpm *)
    bMainTurretDriveEnable := TRUE;
ELSIF (nPackMLStateCurrent = 2 (* STARTING *)) OR (nPackMLStateCurrent = 14 (* RESETTING *)) THEN
    rMainTurretSpeed_rpm := 5.0; (* Slow creep synchronization speed *)
    bMainTurretDriveEnable := TRUE;
ELSIF bCmdManualJog THEN
    rMainTurretSpeed_rpm := 2.5; (* Safe Limited Speed jog *)
    bMainTurretDriveEnable := TRUE;
ELSE
    rMainTurretSpeed_rpm := 0.0;
    bMainTurretDriveEnable := FALSE;
END_IF;

(* Integrate Angular Motion over Cyclic Scan Time Ts [ms] *)
rDeltaAngle_deg := (rMainTurretSpeed_rpm * 360.0 / 60.0) * (rScanTime_ms / 1000.0);
rMasterVirtualAngle_deg := rMasterVirtualAngle_deg + rDeltaAngle_deg;
IF rMasterVirtualAngle_deg >= 360.0 THEN
    rMasterVirtualAngle_deg := rMasterVirtualAngle_deg - 360.0;
END_IF;

(* Electronic Gearing to Subsystem Carousel Positions *)
rBlowCarouselAngle_deg := rMasterVirtualAngle_deg; (* 1:1 direct electronic cam with blow wheel *)
rFillCarouselAngle_deg := rMasterVirtualAngle_deg * (24.0 / 48.0); (* 48-valve filling carousel ratio 1:2 *)
IF rFillCarouselAngle_deg >= 360.0 THEN
    rFillCarouselAngle_deg := rFillCarouselAngle_deg - 360.0;
END_IF;
rCapperCarouselAngle_deg := rMasterVirtualAngle_deg * (24.0 / 18.0); (* 18-head capper carousel ratio 4:3 *)
IF rCapperCarouselAngle_deg >= 720.0 THEN
    rCapperCarouselAngle_deg := rCapperCarouselAngle_deg - 720.0;
END_IF;
IF rCapperCarouselAngle_deg >= 360.0 THEN
    rCapperCarouselAngle_deg := rCapperCarouselAngle_deg - 360.0;
END_IF;
rActualLineSpeed_bph := rMainTurretSpeed_rpm * 60.0 * 24.0;

(* 4.2 8-Zone Infrared Preform Heating Oven Radiation Profiling *)
(* Heating Zone 1: Vertical height offset 0 mm to 25 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 0.8500;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 2: Vertical height offset 25 mm to 50 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 0.9500;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 3: Vertical height offset 50 mm to 75 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 1.0500;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 4: Vertical height offset 75 mm to 100 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 1.1000;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 5: Vertical height offset 100 mm to 125 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 1.0800;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 6: Vertical height offset 125 mm to 150 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 0.9800;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 7: Vertical height offset 150 mm to 175 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 0.9000;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;
(* Heating Zone 8: Vertical height offset 175 mm to 200 mm *)
rOvenZone8Power_pct := rInfraredLampPower_pct * 0.8000;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    IF rVotedPreformTemp_degC < (rSpPreformTemp_degC - rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MIN(100.0, rOvenZone8Power_pct + 4.5);
    ELSIF rVotedPreformTemp_degC > (rSpPreformTemp_degC + rSpPreformTempTol_degC) THEN
        rOvenZone8Power_pct := MAX(15.0, rOvenZone8Power_pct - 4.5);
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* 4.3 24-CAVITY ROTARY HIGH-PRESSURE 40-BAR STRETCH BLOW MOLDING WHEEL (UNROLLED CAVITIES 01..24)                          *)
(* Pitch circle diameter 1,920 mm, 24 individual aluminum molds with servo stretch rods & Air Recovery System (ARS)       *)
(* ======================================================================================================================== *)
(* -------------------- BLOW CAVITY 01 (Angular Pitch Offset: 0.0 deg) -------------------- *)
aCavity_AngleOffset_deg[1] := 0.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[1];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[1] := 1; aCavity_StretchPos_mm[1] := 0.0; aCavity_P1Press_bar[1] := 0.0;
        aCavity_P2Press_bar[1] := 0.0; aCavity_DwellTimer_ms[1] := 0.0; aCavity_P1ValveCmd[1] := FALSE;
        aCavity_P2ValveCmd[1] := FALSE; aCavity_ARSValveCmd[1] := FALSE; aCavity_ExhaustValveCmd[1] := FALSE;
        aCavity_BottleFormedOK[1] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[1] := 2; aCavity_StretchPos_mm[1] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[1] := TRUE; aCavity_P2ValveCmd[1] := FALSE; aCavity_ARSValveCmd[1] := FALSE;
        aCavity_ExhaustValveCmd[1] := FALSE;
        aCavity_P1Press_bar[1] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[1] := 3; aCavity_StretchPos_mm[1] := rSpStretchStroke_mm; aCavity_P1ValveCmd[1] := FALSE;
        aCavity_P2ValveCmd[1] := TRUE; aCavity_ARSValveCmd[1] := FALSE; aCavity_ExhaustValveCmd[1] := FALSE;
        aCavity_P2Press_bar[1] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[1] := aCavity_DwellTimer_ms[1] + rScanTime_ms;
        IF aCavity_P2Press_bar[1] < 34.0 THEN aCavity_BottleFormedOK[1] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[1] := 4; aCavity_P1ValveCmd[1] := FALSE; aCavity_P2ValveCmd[1] := FALSE;
        aCavity_ARSValveCmd[1] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[1] := FALSE;
        aCavity_P2Press_bar[1] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[1] - 0.45);
        aCavity_AirRecycled_L[1] := aCavity_AirRecycled_L[1] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[1] := 5; aCavity_P1ValveCmd[1] := FALSE; aCavity_P2ValveCmd[1] := FALSE;
        aCavity_ARSValveCmd[1] := FALSE; aCavity_ExhaustValveCmd[1] := TRUE;
        aCavity_P2Press_bar[1] := MAX(0.0, aCavity_P2Press_bar[1] - 0.95);
        aCavity_StretchPos_mm[1] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[1] := 0; aCavity_P1ValveCmd[1] := FALSE; aCavity_P2ValveCmd[1] := FALSE;
        aCavity_ARSValveCmd[1] := FALSE; aCavity_ExhaustValveCmd[1] := FALSE; aCavity_StretchPos_mm[1] := 0.0;
        aCavity_P2Press_bar[1] := 0.0; IF NOT aCavity_BottleFormedOK[1] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[1] := 0; aCavity_P1ValveCmd[1] := FALSE; aCavity_P2ValveCmd[1] := FALSE;
    aCavity_ARSValveCmd[1] := FALSE; aCavity_ExhaustValveCmd[1] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 02 (Angular Pitch Offset: 15.0 deg) -------------------- *)
aCavity_AngleOffset_deg[2] := 15.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[2];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[2] := 1; aCavity_StretchPos_mm[2] := 0.0; aCavity_P1Press_bar[2] := 0.0;
        aCavity_P2Press_bar[2] := 0.0; aCavity_DwellTimer_ms[2] := 0.0; aCavity_P1ValveCmd[2] := FALSE;
        aCavity_P2ValveCmd[2] := FALSE; aCavity_ARSValveCmd[2] := FALSE; aCavity_ExhaustValveCmd[2] := FALSE;
        aCavity_BottleFormedOK[2] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[2] := 2; aCavity_StretchPos_mm[2] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[2] := TRUE; aCavity_P2ValveCmd[2] := FALSE; aCavity_ARSValveCmd[2] := FALSE;
        aCavity_ExhaustValveCmd[2] := FALSE;
        aCavity_P1Press_bar[2] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[2] := 3; aCavity_StretchPos_mm[2] := rSpStretchStroke_mm; aCavity_P1ValveCmd[2] := FALSE;
        aCavity_P2ValveCmd[2] := TRUE; aCavity_ARSValveCmd[2] := FALSE; aCavity_ExhaustValveCmd[2] := FALSE;
        aCavity_P2Press_bar[2] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[2] := aCavity_DwellTimer_ms[2] + rScanTime_ms;
        IF aCavity_P2Press_bar[2] < 34.0 THEN aCavity_BottleFormedOK[2] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[2] := 4; aCavity_P1ValveCmd[2] := FALSE; aCavity_P2ValveCmd[2] := FALSE;
        aCavity_ARSValveCmd[2] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[2] := FALSE;
        aCavity_P2Press_bar[2] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[2] - 0.45);
        aCavity_AirRecycled_L[2] := aCavity_AirRecycled_L[2] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[2] := 5; aCavity_P1ValveCmd[2] := FALSE; aCavity_P2ValveCmd[2] := FALSE;
        aCavity_ARSValveCmd[2] := FALSE; aCavity_ExhaustValveCmd[2] := TRUE;
        aCavity_P2Press_bar[2] := MAX(0.0, aCavity_P2Press_bar[2] - 0.95);
        aCavity_StretchPos_mm[2] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[2] := 0; aCavity_P1ValveCmd[2] := FALSE; aCavity_P2ValveCmd[2] := FALSE;
        aCavity_ARSValveCmd[2] := FALSE; aCavity_ExhaustValveCmd[2] := FALSE; aCavity_StretchPos_mm[2] := 0.0;
        aCavity_P2Press_bar[2] := 0.0; IF NOT aCavity_BottleFormedOK[2] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[2] := 0; aCavity_P1ValveCmd[2] := FALSE; aCavity_P2ValveCmd[2] := FALSE;
    aCavity_ARSValveCmd[2] := FALSE; aCavity_ExhaustValveCmd[2] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 03 (Angular Pitch Offset: 30.0 deg) -------------------- *)
aCavity_AngleOffset_deg[3] := 30.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[3];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[3] := 1; aCavity_StretchPos_mm[3] := 0.0; aCavity_P1Press_bar[3] := 0.0;
        aCavity_P2Press_bar[3] := 0.0; aCavity_DwellTimer_ms[3] := 0.0; aCavity_P1ValveCmd[3] := FALSE;
        aCavity_P2ValveCmd[3] := FALSE; aCavity_ARSValveCmd[3] := FALSE; aCavity_ExhaustValveCmd[3] := FALSE;
        aCavity_BottleFormedOK[3] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[3] := 2; aCavity_StretchPos_mm[3] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[3] := TRUE; aCavity_P2ValveCmd[3] := FALSE; aCavity_ARSValveCmd[3] := FALSE;
        aCavity_ExhaustValveCmd[3] := FALSE;
        aCavity_P1Press_bar[3] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[3] := 3; aCavity_StretchPos_mm[3] := rSpStretchStroke_mm; aCavity_P1ValveCmd[3] := FALSE;
        aCavity_P2ValveCmd[3] := TRUE; aCavity_ARSValveCmd[3] := FALSE; aCavity_ExhaustValveCmd[3] := FALSE;
        aCavity_P2Press_bar[3] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[3] := aCavity_DwellTimer_ms[3] + rScanTime_ms;
        IF aCavity_P2Press_bar[3] < 34.0 THEN aCavity_BottleFormedOK[3] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[3] := 4; aCavity_P1ValveCmd[3] := FALSE; aCavity_P2ValveCmd[3] := FALSE;
        aCavity_ARSValveCmd[3] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[3] := FALSE;
        aCavity_P2Press_bar[3] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[3] - 0.45);
        aCavity_AirRecycled_L[3] := aCavity_AirRecycled_L[3] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[3] := 5; aCavity_P1ValveCmd[3] := FALSE; aCavity_P2ValveCmd[3] := FALSE;
        aCavity_ARSValveCmd[3] := FALSE; aCavity_ExhaustValveCmd[3] := TRUE;
        aCavity_P2Press_bar[3] := MAX(0.0, aCavity_P2Press_bar[3] - 0.95);
        aCavity_StretchPos_mm[3] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[3] := 0; aCavity_P1ValveCmd[3] := FALSE; aCavity_P2ValveCmd[3] := FALSE;
        aCavity_ARSValveCmd[3] := FALSE; aCavity_ExhaustValveCmd[3] := FALSE; aCavity_StretchPos_mm[3] := 0.0;
        aCavity_P2Press_bar[3] := 0.0; IF NOT aCavity_BottleFormedOK[3] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[3] := 0; aCavity_P1ValveCmd[3] := FALSE; aCavity_P2ValveCmd[3] := FALSE;
    aCavity_ARSValveCmd[3] := FALSE; aCavity_ExhaustValveCmd[3] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 04 (Angular Pitch Offset: 45.0 deg) -------------------- *)
aCavity_AngleOffset_deg[4] := 45.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[4];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[4] := 1; aCavity_StretchPos_mm[4] := 0.0; aCavity_P1Press_bar[4] := 0.0;
        aCavity_P2Press_bar[4] := 0.0; aCavity_DwellTimer_ms[4] := 0.0; aCavity_P1ValveCmd[4] := FALSE;
        aCavity_P2ValveCmd[4] := FALSE; aCavity_ARSValveCmd[4] := FALSE; aCavity_ExhaustValveCmd[4] := FALSE;
        aCavity_BottleFormedOK[4] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[4] := 2; aCavity_StretchPos_mm[4] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[4] := TRUE; aCavity_P2ValveCmd[4] := FALSE; aCavity_ARSValveCmd[4] := FALSE;
        aCavity_ExhaustValveCmd[4] := FALSE;
        aCavity_P1Press_bar[4] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[4] := 3; aCavity_StretchPos_mm[4] := rSpStretchStroke_mm; aCavity_P1ValveCmd[4] := FALSE;
        aCavity_P2ValveCmd[4] := TRUE; aCavity_ARSValveCmd[4] := FALSE; aCavity_ExhaustValveCmd[4] := FALSE;
        aCavity_P2Press_bar[4] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[4] := aCavity_DwellTimer_ms[4] + rScanTime_ms;
        IF aCavity_P2Press_bar[4] < 34.0 THEN aCavity_BottleFormedOK[4] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[4] := 4; aCavity_P1ValveCmd[4] := FALSE; aCavity_P2ValveCmd[4] := FALSE;
        aCavity_ARSValveCmd[4] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[4] := FALSE;
        aCavity_P2Press_bar[4] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[4] - 0.45);
        aCavity_AirRecycled_L[4] := aCavity_AirRecycled_L[4] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[4] := 5; aCavity_P1ValveCmd[4] := FALSE; aCavity_P2ValveCmd[4] := FALSE;
        aCavity_ARSValveCmd[4] := FALSE; aCavity_ExhaustValveCmd[4] := TRUE;
        aCavity_P2Press_bar[4] := MAX(0.0, aCavity_P2Press_bar[4] - 0.95);
        aCavity_StretchPos_mm[4] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[4] := 0; aCavity_P1ValveCmd[4] := FALSE; aCavity_P2ValveCmd[4] := FALSE;
        aCavity_ARSValveCmd[4] := FALSE; aCavity_ExhaustValveCmd[4] := FALSE; aCavity_StretchPos_mm[4] := 0.0;
        aCavity_P2Press_bar[4] := 0.0; IF NOT aCavity_BottleFormedOK[4] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[4] := 0; aCavity_P1ValveCmd[4] := FALSE; aCavity_P2ValveCmd[4] := FALSE;
    aCavity_ARSValveCmd[4] := FALSE; aCavity_ExhaustValveCmd[4] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 05 (Angular Pitch Offset: 60.0 deg) -------------------- *)
aCavity_AngleOffset_deg[5] := 60.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[5];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[5] := 1; aCavity_StretchPos_mm[5] := 0.0; aCavity_P1Press_bar[5] := 0.0;
        aCavity_P2Press_bar[5] := 0.0; aCavity_DwellTimer_ms[5] := 0.0; aCavity_P1ValveCmd[5] := FALSE;
        aCavity_P2ValveCmd[5] := FALSE; aCavity_ARSValveCmd[5] := FALSE; aCavity_ExhaustValveCmd[5] := FALSE;
        aCavity_BottleFormedOK[5] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[5] := 2; aCavity_StretchPos_mm[5] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[5] := TRUE; aCavity_P2ValveCmd[5] := FALSE; aCavity_ARSValveCmd[5] := FALSE;
        aCavity_ExhaustValveCmd[5] := FALSE;
        aCavity_P1Press_bar[5] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[5] := 3; aCavity_StretchPos_mm[5] := rSpStretchStroke_mm; aCavity_P1ValveCmd[5] := FALSE;
        aCavity_P2ValveCmd[5] := TRUE; aCavity_ARSValveCmd[5] := FALSE; aCavity_ExhaustValveCmd[5] := FALSE;
        aCavity_P2Press_bar[5] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[5] := aCavity_DwellTimer_ms[5] + rScanTime_ms;
        IF aCavity_P2Press_bar[5] < 34.0 THEN aCavity_BottleFormedOK[5] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[5] := 4; aCavity_P1ValveCmd[5] := FALSE; aCavity_P2ValveCmd[5] := FALSE;
        aCavity_ARSValveCmd[5] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[5] := FALSE;
        aCavity_P2Press_bar[5] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[5] - 0.45);
        aCavity_AirRecycled_L[5] := aCavity_AirRecycled_L[5] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[5] := 5; aCavity_P1ValveCmd[5] := FALSE; aCavity_P2ValveCmd[5] := FALSE;
        aCavity_ARSValveCmd[5] := FALSE; aCavity_ExhaustValveCmd[5] := TRUE;
        aCavity_P2Press_bar[5] := MAX(0.0, aCavity_P2Press_bar[5] - 0.95);
        aCavity_StretchPos_mm[5] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[5] := 0; aCavity_P1ValveCmd[5] := FALSE; aCavity_P2ValveCmd[5] := FALSE;
        aCavity_ARSValveCmd[5] := FALSE; aCavity_ExhaustValveCmd[5] := FALSE; aCavity_StretchPos_mm[5] := 0.0;
        aCavity_P2Press_bar[5] := 0.0; IF NOT aCavity_BottleFormedOK[5] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[5] := 0; aCavity_P1ValveCmd[5] := FALSE; aCavity_P2ValveCmd[5] := FALSE;
    aCavity_ARSValveCmd[5] := FALSE; aCavity_ExhaustValveCmd[5] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 06 (Angular Pitch Offset: 75.0 deg) -------------------- *)
aCavity_AngleOffset_deg[6] := 75.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[6];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[6] := 1; aCavity_StretchPos_mm[6] := 0.0; aCavity_P1Press_bar[6] := 0.0;
        aCavity_P2Press_bar[6] := 0.0; aCavity_DwellTimer_ms[6] := 0.0; aCavity_P1ValveCmd[6] := FALSE;
        aCavity_P2ValveCmd[6] := FALSE; aCavity_ARSValveCmd[6] := FALSE; aCavity_ExhaustValveCmd[6] := FALSE;
        aCavity_BottleFormedOK[6] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[6] := 2; aCavity_StretchPos_mm[6] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[6] := TRUE; aCavity_P2ValveCmd[6] := FALSE; aCavity_ARSValveCmd[6] := FALSE;
        aCavity_ExhaustValveCmd[6] := FALSE;
        aCavity_P1Press_bar[6] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[6] := 3; aCavity_StretchPos_mm[6] := rSpStretchStroke_mm; aCavity_P1ValveCmd[6] := FALSE;
        aCavity_P2ValveCmd[6] := TRUE; aCavity_ARSValveCmd[6] := FALSE; aCavity_ExhaustValveCmd[6] := FALSE;
        aCavity_P2Press_bar[6] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[6] := aCavity_DwellTimer_ms[6] + rScanTime_ms;
        IF aCavity_P2Press_bar[6] < 34.0 THEN aCavity_BottleFormedOK[6] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[6] := 4; aCavity_P1ValveCmd[6] := FALSE; aCavity_P2ValveCmd[6] := FALSE;
        aCavity_ARSValveCmd[6] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[6] := FALSE;
        aCavity_P2Press_bar[6] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[6] - 0.45);
        aCavity_AirRecycled_L[6] := aCavity_AirRecycled_L[6] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[6] := 5; aCavity_P1ValveCmd[6] := FALSE; aCavity_P2ValveCmd[6] := FALSE;
        aCavity_ARSValveCmd[6] := FALSE; aCavity_ExhaustValveCmd[6] := TRUE;
        aCavity_P2Press_bar[6] := MAX(0.0, aCavity_P2Press_bar[6] - 0.95);
        aCavity_StretchPos_mm[6] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[6] := 0; aCavity_P1ValveCmd[6] := FALSE; aCavity_P2ValveCmd[6] := FALSE;
        aCavity_ARSValveCmd[6] := FALSE; aCavity_ExhaustValveCmd[6] := FALSE; aCavity_StretchPos_mm[6] := 0.0;
        aCavity_P2Press_bar[6] := 0.0; IF NOT aCavity_BottleFormedOK[6] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[6] := 0; aCavity_P1ValveCmd[6] := FALSE; aCavity_P2ValveCmd[6] := FALSE;
    aCavity_ARSValveCmd[6] := FALSE; aCavity_ExhaustValveCmd[6] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 07 (Angular Pitch Offset: 90.0 deg) -------------------- *)
aCavity_AngleOffset_deg[7] := 90.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[7];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[7] := 1; aCavity_StretchPos_mm[7] := 0.0; aCavity_P1Press_bar[7] := 0.0;
        aCavity_P2Press_bar[7] := 0.0; aCavity_DwellTimer_ms[7] := 0.0; aCavity_P1ValveCmd[7] := FALSE;
        aCavity_P2ValveCmd[7] := FALSE; aCavity_ARSValveCmd[7] := FALSE; aCavity_ExhaustValveCmd[7] := FALSE;
        aCavity_BottleFormedOK[7] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[7] := 2; aCavity_StretchPos_mm[7] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[7] := TRUE; aCavity_P2ValveCmd[7] := FALSE; aCavity_ARSValveCmd[7] := FALSE;
        aCavity_ExhaustValveCmd[7] := FALSE;
        aCavity_P1Press_bar[7] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[7] := 3; aCavity_StretchPos_mm[7] := rSpStretchStroke_mm; aCavity_P1ValveCmd[7] := FALSE;
        aCavity_P2ValveCmd[7] := TRUE; aCavity_ARSValveCmd[7] := FALSE; aCavity_ExhaustValveCmd[7] := FALSE;
        aCavity_P2Press_bar[7] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[7] := aCavity_DwellTimer_ms[7] + rScanTime_ms;
        IF aCavity_P2Press_bar[7] < 34.0 THEN aCavity_BottleFormedOK[7] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[7] := 4; aCavity_P1ValveCmd[7] := FALSE; aCavity_P2ValveCmd[7] := FALSE;
        aCavity_ARSValveCmd[7] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[7] := FALSE;
        aCavity_P2Press_bar[7] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[7] - 0.45);
        aCavity_AirRecycled_L[7] := aCavity_AirRecycled_L[7] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[7] := 5; aCavity_P1ValveCmd[7] := FALSE; aCavity_P2ValveCmd[7] := FALSE;
        aCavity_ARSValveCmd[7] := FALSE; aCavity_ExhaustValveCmd[7] := TRUE;
        aCavity_P2Press_bar[7] := MAX(0.0, aCavity_P2Press_bar[7] - 0.95);
        aCavity_StretchPos_mm[7] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[7] := 0; aCavity_P1ValveCmd[7] := FALSE; aCavity_P2ValveCmd[7] := FALSE;
        aCavity_ARSValveCmd[7] := FALSE; aCavity_ExhaustValveCmd[7] := FALSE; aCavity_StretchPos_mm[7] := 0.0;
        aCavity_P2Press_bar[7] := 0.0; IF NOT aCavity_BottleFormedOK[7] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[7] := 0; aCavity_P1ValveCmd[7] := FALSE; aCavity_P2ValveCmd[7] := FALSE;
    aCavity_ARSValveCmd[7] := FALSE; aCavity_ExhaustValveCmd[7] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 08 (Angular Pitch Offset: 105.0 deg) -------------------- *)
aCavity_AngleOffset_deg[8] := 105.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[8];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[8] := 1; aCavity_StretchPos_mm[8] := 0.0; aCavity_P1Press_bar[8] := 0.0;
        aCavity_P2Press_bar[8] := 0.0; aCavity_DwellTimer_ms[8] := 0.0; aCavity_P1ValveCmd[8] := FALSE;
        aCavity_P2ValveCmd[8] := FALSE; aCavity_ARSValveCmd[8] := FALSE; aCavity_ExhaustValveCmd[8] := FALSE;
        aCavity_BottleFormedOK[8] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[8] := 2; aCavity_StretchPos_mm[8] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[8] := TRUE; aCavity_P2ValveCmd[8] := FALSE; aCavity_ARSValveCmd[8] := FALSE;
        aCavity_ExhaustValveCmd[8] := FALSE;
        aCavity_P1Press_bar[8] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[8] := 3; aCavity_StretchPos_mm[8] := rSpStretchStroke_mm; aCavity_P1ValveCmd[8] := FALSE;
        aCavity_P2ValveCmd[8] := TRUE; aCavity_ARSValveCmd[8] := FALSE; aCavity_ExhaustValveCmd[8] := FALSE;
        aCavity_P2Press_bar[8] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[8] := aCavity_DwellTimer_ms[8] + rScanTime_ms;
        IF aCavity_P2Press_bar[8] < 34.0 THEN aCavity_BottleFormedOK[8] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[8] := 4; aCavity_P1ValveCmd[8] := FALSE; aCavity_P2ValveCmd[8] := FALSE;
        aCavity_ARSValveCmd[8] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[8] := FALSE;
        aCavity_P2Press_bar[8] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[8] - 0.45);
        aCavity_AirRecycled_L[8] := aCavity_AirRecycled_L[8] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[8] := 5; aCavity_P1ValveCmd[8] := FALSE; aCavity_P2ValveCmd[8] := FALSE;
        aCavity_ARSValveCmd[8] := FALSE; aCavity_ExhaustValveCmd[8] := TRUE;
        aCavity_P2Press_bar[8] := MAX(0.0, aCavity_P2Press_bar[8] - 0.95);
        aCavity_StretchPos_mm[8] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[8] := 0; aCavity_P1ValveCmd[8] := FALSE; aCavity_P2ValveCmd[8] := FALSE;
        aCavity_ARSValveCmd[8] := FALSE; aCavity_ExhaustValveCmd[8] := FALSE; aCavity_StretchPos_mm[8] := 0.0;
        aCavity_P2Press_bar[8] := 0.0; IF NOT aCavity_BottleFormedOK[8] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[8] := 0; aCavity_P1ValveCmd[8] := FALSE; aCavity_P2ValveCmd[8] := FALSE;
    aCavity_ARSValveCmd[8] := FALSE; aCavity_ExhaustValveCmd[8] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 09 (Angular Pitch Offset: 120.0 deg) -------------------- *)
aCavity_AngleOffset_deg[9] := 120.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[9];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[9] := 1; aCavity_StretchPos_mm[9] := 0.0; aCavity_P1Press_bar[9] := 0.0;
        aCavity_P2Press_bar[9] := 0.0; aCavity_DwellTimer_ms[9] := 0.0; aCavity_P1ValveCmd[9] := FALSE;
        aCavity_P2ValveCmd[9] := FALSE; aCavity_ARSValveCmd[9] := FALSE; aCavity_ExhaustValveCmd[9] := FALSE;
        aCavity_BottleFormedOK[9] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[9] := 2; aCavity_StretchPos_mm[9] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[9] := TRUE; aCavity_P2ValveCmd[9] := FALSE; aCavity_ARSValveCmd[9] := FALSE;
        aCavity_ExhaustValveCmd[9] := FALSE;
        aCavity_P1Press_bar[9] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[9] := 3; aCavity_StretchPos_mm[9] := rSpStretchStroke_mm; aCavity_P1ValveCmd[9] := FALSE;
        aCavity_P2ValveCmd[9] := TRUE; aCavity_ARSValveCmd[9] := FALSE; aCavity_ExhaustValveCmd[9] := FALSE;
        aCavity_P2Press_bar[9] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[9] := aCavity_DwellTimer_ms[9] + rScanTime_ms;
        IF aCavity_P2Press_bar[9] < 34.0 THEN aCavity_BottleFormedOK[9] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[9] := 4; aCavity_P1ValveCmd[9] := FALSE; aCavity_P2ValveCmd[9] := FALSE;
        aCavity_ARSValveCmd[9] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[9] := FALSE;
        aCavity_P2Press_bar[9] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[9] - 0.45);
        aCavity_AirRecycled_L[9] := aCavity_AirRecycled_L[9] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[9] := 5; aCavity_P1ValveCmd[9] := FALSE; aCavity_P2ValveCmd[9] := FALSE;
        aCavity_ARSValveCmd[9] := FALSE; aCavity_ExhaustValveCmd[9] := TRUE;
        aCavity_P2Press_bar[9] := MAX(0.0, aCavity_P2Press_bar[9] - 0.95);
        aCavity_StretchPos_mm[9] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[9] := 0; aCavity_P1ValveCmd[9] := FALSE; aCavity_P2ValveCmd[9] := FALSE;
        aCavity_ARSValveCmd[9] := FALSE; aCavity_ExhaustValveCmd[9] := FALSE; aCavity_StretchPos_mm[9] := 0.0;
        aCavity_P2Press_bar[9] := 0.0; IF NOT aCavity_BottleFormedOK[9] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[9] := 0; aCavity_P1ValveCmd[9] := FALSE; aCavity_P2ValveCmd[9] := FALSE;
    aCavity_ARSValveCmd[9] := FALSE; aCavity_ExhaustValveCmd[9] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 10 (Angular Pitch Offset: 135.0 deg) -------------------- *)
aCavity_AngleOffset_deg[10] := 135.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[10];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[10] := 1; aCavity_StretchPos_mm[10] := 0.0; aCavity_P1Press_bar[10] := 0.0;
        aCavity_P2Press_bar[10] := 0.0; aCavity_DwellTimer_ms[10] := 0.0; aCavity_P1ValveCmd[10] := FALSE;
        aCavity_P2ValveCmd[10] := FALSE; aCavity_ARSValveCmd[10] := FALSE; aCavity_ExhaustValveCmd[10] := FALSE;
        aCavity_BottleFormedOK[10] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[10] := 2; aCavity_StretchPos_mm[10] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[10] := TRUE; aCavity_P2ValveCmd[10] := FALSE; aCavity_ARSValveCmd[10] := FALSE;
        aCavity_ExhaustValveCmd[10] := FALSE;
        aCavity_P1Press_bar[10] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[10] := 3; aCavity_StretchPos_mm[10] := rSpStretchStroke_mm; aCavity_P1ValveCmd[10] := FALSE;
        aCavity_P2ValveCmd[10] := TRUE; aCavity_ARSValveCmd[10] := FALSE; aCavity_ExhaustValveCmd[10] := FALSE;
        aCavity_P2Press_bar[10] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[10] := aCavity_DwellTimer_ms[10] + rScanTime_ms;
        IF aCavity_P2Press_bar[10] < 34.0 THEN aCavity_BottleFormedOK[10] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[10] := 4; aCavity_P1ValveCmd[10] := FALSE; aCavity_P2ValveCmd[10] := FALSE;
        aCavity_ARSValveCmd[10] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[10] := FALSE;
        aCavity_P2Press_bar[10] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[10] - 0.45);
        aCavity_AirRecycled_L[10] := aCavity_AirRecycled_L[10] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[10] := 5; aCavity_P1ValveCmd[10] := FALSE; aCavity_P2ValveCmd[10] := FALSE;
        aCavity_ARSValveCmd[10] := FALSE; aCavity_ExhaustValveCmd[10] := TRUE;
        aCavity_P2Press_bar[10] := MAX(0.0, aCavity_P2Press_bar[10] - 0.95);
        aCavity_StretchPos_mm[10] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[10] := 0; aCavity_P1ValveCmd[10] := FALSE; aCavity_P2ValveCmd[10] := FALSE;
        aCavity_ARSValveCmd[10] := FALSE; aCavity_ExhaustValveCmd[10] := FALSE; aCavity_StretchPos_mm[10] := 0.0;
        aCavity_P2Press_bar[10] := 0.0; IF NOT aCavity_BottleFormedOK[10] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[10] := 0; aCavity_P1ValveCmd[10] := FALSE; aCavity_P2ValveCmd[10] := FALSE;
    aCavity_ARSValveCmd[10] := FALSE; aCavity_ExhaustValveCmd[10] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 11 (Angular Pitch Offset: 150.0 deg) -------------------- *)
aCavity_AngleOffset_deg[11] := 150.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[11];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[11] := 1; aCavity_StretchPos_mm[11] := 0.0; aCavity_P1Press_bar[11] := 0.0;
        aCavity_P2Press_bar[11] := 0.0; aCavity_DwellTimer_ms[11] := 0.0; aCavity_P1ValveCmd[11] := FALSE;
        aCavity_P2ValveCmd[11] := FALSE; aCavity_ARSValveCmd[11] := FALSE; aCavity_ExhaustValveCmd[11] := FALSE;
        aCavity_BottleFormedOK[11] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[11] := 2; aCavity_StretchPos_mm[11] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[11] := TRUE; aCavity_P2ValveCmd[11] := FALSE; aCavity_ARSValveCmd[11] := FALSE;
        aCavity_ExhaustValveCmd[11] := FALSE;
        aCavity_P1Press_bar[11] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[11] := 3; aCavity_StretchPos_mm[11] := rSpStretchStroke_mm; aCavity_P1ValveCmd[11] := FALSE;
        aCavity_P2ValveCmd[11] := TRUE; aCavity_ARSValveCmd[11] := FALSE; aCavity_ExhaustValveCmd[11] := FALSE;
        aCavity_P2Press_bar[11] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[11] := aCavity_DwellTimer_ms[11] + rScanTime_ms;
        IF aCavity_P2Press_bar[11] < 34.0 THEN aCavity_BottleFormedOK[11] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[11] := 4; aCavity_P1ValveCmd[11] := FALSE; aCavity_P2ValveCmd[11] := FALSE;
        aCavity_ARSValveCmd[11] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[11] := FALSE;
        aCavity_P2Press_bar[11] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[11] - 0.45);
        aCavity_AirRecycled_L[11] := aCavity_AirRecycled_L[11] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[11] := 5; aCavity_P1ValveCmd[11] := FALSE; aCavity_P2ValveCmd[11] := FALSE;
        aCavity_ARSValveCmd[11] := FALSE; aCavity_ExhaustValveCmd[11] := TRUE;
        aCavity_P2Press_bar[11] := MAX(0.0, aCavity_P2Press_bar[11] - 0.95);
        aCavity_StretchPos_mm[11] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[11] := 0; aCavity_P1ValveCmd[11] := FALSE; aCavity_P2ValveCmd[11] := FALSE;
        aCavity_ARSValveCmd[11] := FALSE; aCavity_ExhaustValveCmd[11] := FALSE; aCavity_StretchPos_mm[11] := 0.0;
        aCavity_P2Press_bar[11] := 0.0; IF NOT aCavity_BottleFormedOK[11] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[11] := 0; aCavity_P1ValveCmd[11] := FALSE; aCavity_P2ValveCmd[11] := FALSE;
    aCavity_ARSValveCmd[11] := FALSE; aCavity_ExhaustValveCmd[11] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 12 (Angular Pitch Offset: 165.0 deg) -------------------- *)
aCavity_AngleOffset_deg[12] := 165.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[12];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[12] := 1; aCavity_StretchPos_mm[12] := 0.0; aCavity_P1Press_bar[12] := 0.0;
        aCavity_P2Press_bar[12] := 0.0; aCavity_DwellTimer_ms[12] := 0.0; aCavity_P1ValveCmd[12] := FALSE;
        aCavity_P2ValveCmd[12] := FALSE; aCavity_ARSValveCmd[12] := FALSE; aCavity_ExhaustValveCmd[12] := FALSE;
        aCavity_BottleFormedOK[12] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[12] := 2; aCavity_StretchPos_mm[12] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[12] := TRUE; aCavity_P2ValveCmd[12] := FALSE; aCavity_ARSValveCmd[12] := FALSE;
        aCavity_ExhaustValveCmd[12] := FALSE;
        aCavity_P1Press_bar[12] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[12] := 3; aCavity_StretchPos_mm[12] := rSpStretchStroke_mm; aCavity_P1ValveCmd[12] := FALSE;
        aCavity_P2ValveCmd[12] := TRUE; aCavity_ARSValveCmd[12] := FALSE; aCavity_ExhaustValveCmd[12] := FALSE;
        aCavity_P2Press_bar[12] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[12] := aCavity_DwellTimer_ms[12] + rScanTime_ms;
        IF aCavity_P2Press_bar[12] < 34.0 THEN aCavity_BottleFormedOK[12] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[12] := 4; aCavity_P1ValveCmd[12] := FALSE; aCavity_P2ValveCmd[12] := FALSE;
        aCavity_ARSValveCmd[12] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[12] := FALSE;
        aCavity_P2Press_bar[12] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[12] - 0.45);
        aCavity_AirRecycled_L[12] := aCavity_AirRecycled_L[12] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[12] := 5; aCavity_P1ValveCmd[12] := FALSE; aCavity_P2ValveCmd[12] := FALSE;
        aCavity_ARSValveCmd[12] := FALSE; aCavity_ExhaustValveCmd[12] := TRUE;
        aCavity_P2Press_bar[12] := MAX(0.0, aCavity_P2Press_bar[12] - 0.95);
        aCavity_StretchPos_mm[12] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[12] := 0; aCavity_P1ValveCmd[12] := FALSE; aCavity_P2ValveCmd[12] := FALSE;
        aCavity_ARSValveCmd[12] := FALSE; aCavity_ExhaustValveCmd[12] := FALSE; aCavity_StretchPos_mm[12] := 0.0;
        aCavity_P2Press_bar[12] := 0.0; IF NOT aCavity_BottleFormedOK[12] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[12] := 0; aCavity_P1ValveCmd[12] := FALSE; aCavity_P2ValveCmd[12] := FALSE;
    aCavity_ARSValveCmd[12] := FALSE; aCavity_ExhaustValveCmd[12] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 13 (Angular Pitch Offset: 180.0 deg) -------------------- *)
aCavity_AngleOffset_deg[13] := 180.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[13];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[13] := 1; aCavity_StretchPos_mm[13] := 0.0; aCavity_P1Press_bar[13] := 0.0;
        aCavity_P2Press_bar[13] := 0.0; aCavity_DwellTimer_ms[13] := 0.0; aCavity_P1ValveCmd[13] := FALSE;
        aCavity_P2ValveCmd[13] := FALSE; aCavity_ARSValveCmd[13] := FALSE; aCavity_ExhaustValveCmd[13] := FALSE;
        aCavity_BottleFormedOK[13] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[13] := 2; aCavity_StretchPos_mm[13] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[13] := TRUE; aCavity_P2ValveCmd[13] := FALSE; aCavity_ARSValveCmd[13] := FALSE;
        aCavity_ExhaustValveCmd[13] := FALSE;
        aCavity_P1Press_bar[13] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[13] := 3; aCavity_StretchPos_mm[13] := rSpStretchStroke_mm; aCavity_P1ValveCmd[13] := FALSE;
        aCavity_P2ValveCmd[13] := TRUE; aCavity_ARSValveCmd[13] := FALSE; aCavity_ExhaustValveCmd[13] := FALSE;
        aCavity_P2Press_bar[13] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[13] := aCavity_DwellTimer_ms[13] + rScanTime_ms;
        IF aCavity_P2Press_bar[13] < 34.0 THEN aCavity_BottleFormedOK[13] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[13] := 4; aCavity_P1ValveCmd[13] := FALSE; aCavity_P2ValveCmd[13] := FALSE;
        aCavity_ARSValveCmd[13] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[13] := FALSE;
        aCavity_P2Press_bar[13] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[13] - 0.45);
        aCavity_AirRecycled_L[13] := aCavity_AirRecycled_L[13] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[13] := 5; aCavity_P1ValveCmd[13] := FALSE; aCavity_P2ValveCmd[13] := FALSE;
        aCavity_ARSValveCmd[13] := FALSE; aCavity_ExhaustValveCmd[13] := TRUE;
        aCavity_P2Press_bar[13] := MAX(0.0, aCavity_P2Press_bar[13] - 0.95);
        aCavity_StretchPos_mm[13] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[13] := 0; aCavity_P1ValveCmd[13] := FALSE; aCavity_P2ValveCmd[13] := FALSE;
        aCavity_ARSValveCmd[13] := FALSE; aCavity_ExhaustValveCmd[13] := FALSE; aCavity_StretchPos_mm[13] := 0.0;
        aCavity_P2Press_bar[13] := 0.0; IF NOT aCavity_BottleFormedOK[13] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[13] := 0; aCavity_P1ValveCmd[13] := FALSE; aCavity_P2ValveCmd[13] := FALSE;
    aCavity_ARSValveCmd[13] := FALSE; aCavity_ExhaustValveCmd[13] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 14 (Angular Pitch Offset: 195.0 deg) -------------------- *)
aCavity_AngleOffset_deg[14] := 195.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[14];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[14] := 1; aCavity_StretchPos_mm[14] := 0.0; aCavity_P1Press_bar[14] := 0.0;
        aCavity_P2Press_bar[14] := 0.0; aCavity_DwellTimer_ms[14] := 0.0; aCavity_P1ValveCmd[14] := FALSE;
        aCavity_P2ValveCmd[14] := FALSE; aCavity_ARSValveCmd[14] := FALSE; aCavity_ExhaustValveCmd[14] := FALSE;
        aCavity_BottleFormedOK[14] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[14] := 2; aCavity_StretchPos_mm[14] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[14] := TRUE; aCavity_P2ValveCmd[14] := FALSE; aCavity_ARSValveCmd[14] := FALSE;
        aCavity_ExhaustValveCmd[14] := FALSE;
        aCavity_P1Press_bar[14] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[14] := 3; aCavity_StretchPos_mm[14] := rSpStretchStroke_mm; aCavity_P1ValveCmd[14] := FALSE;
        aCavity_P2ValveCmd[14] := TRUE; aCavity_ARSValveCmd[14] := FALSE; aCavity_ExhaustValveCmd[14] := FALSE;
        aCavity_P2Press_bar[14] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[14] := aCavity_DwellTimer_ms[14] + rScanTime_ms;
        IF aCavity_P2Press_bar[14] < 34.0 THEN aCavity_BottleFormedOK[14] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[14] := 4; aCavity_P1ValveCmd[14] := FALSE; aCavity_P2ValveCmd[14] := FALSE;
        aCavity_ARSValveCmd[14] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[14] := FALSE;
        aCavity_P2Press_bar[14] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[14] - 0.45);
        aCavity_AirRecycled_L[14] := aCavity_AirRecycled_L[14] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[14] := 5; aCavity_P1ValveCmd[14] := FALSE; aCavity_P2ValveCmd[14] := FALSE;
        aCavity_ARSValveCmd[14] := FALSE; aCavity_ExhaustValveCmd[14] := TRUE;
        aCavity_P2Press_bar[14] := MAX(0.0, aCavity_P2Press_bar[14] - 0.95);
        aCavity_StretchPos_mm[14] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[14] := 0; aCavity_P1ValveCmd[14] := FALSE; aCavity_P2ValveCmd[14] := FALSE;
        aCavity_ARSValveCmd[14] := FALSE; aCavity_ExhaustValveCmd[14] := FALSE; aCavity_StretchPos_mm[14] := 0.0;
        aCavity_P2Press_bar[14] := 0.0; IF NOT aCavity_BottleFormedOK[14] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[14] := 0; aCavity_P1ValveCmd[14] := FALSE; aCavity_P2ValveCmd[14] := FALSE;
    aCavity_ARSValveCmd[14] := FALSE; aCavity_ExhaustValveCmd[14] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 15 (Angular Pitch Offset: 210.0 deg) -------------------- *)
aCavity_AngleOffset_deg[15] := 210.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[15];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[15] := 1; aCavity_StretchPos_mm[15] := 0.0; aCavity_P1Press_bar[15] := 0.0;
        aCavity_P2Press_bar[15] := 0.0; aCavity_DwellTimer_ms[15] := 0.0; aCavity_P1ValveCmd[15] := FALSE;
        aCavity_P2ValveCmd[15] := FALSE; aCavity_ARSValveCmd[15] := FALSE; aCavity_ExhaustValveCmd[15] := FALSE;
        aCavity_BottleFormedOK[15] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[15] := 2; aCavity_StretchPos_mm[15] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[15] := TRUE; aCavity_P2ValveCmd[15] := FALSE; aCavity_ARSValveCmd[15] := FALSE;
        aCavity_ExhaustValveCmd[15] := FALSE;
        aCavity_P1Press_bar[15] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[15] := 3; aCavity_StretchPos_mm[15] := rSpStretchStroke_mm; aCavity_P1ValveCmd[15] := FALSE;
        aCavity_P2ValveCmd[15] := TRUE; aCavity_ARSValveCmd[15] := FALSE; aCavity_ExhaustValveCmd[15] := FALSE;
        aCavity_P2Press_bar[15] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[15] := aCavity_DwellTimer_ms[15] + rScanTime_ms;
        IF aCavity_P2Press_bar[15] < 34.0 THEN aCavity_BottleFormedOK[15] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[15] := 4; aCavity_P1ValveCmd[15] := FALSE; aCavity_P2ValveCmd[15] := FALSE;
        aCavity_ARSValveCmd[15] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[15] := FALSE;
        aCavity_P2Press_bar[15] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[15] - 0.45);
        aCavity_AirRecycled_L[15] := aCavity_AirRecycled_L[15] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[15] := 5; aCavity_P1ValveCmd[15] := FALSE; aCavity_P2ValveCmd[15] := FALSE;
        aCavity_ARSValveCmd[15] := FALSE; aCavity_ExhaustValveCmd[15] := TRUE;
        aCavity_P2Press_bar[15] := MAX(0.0, aCavity_P2Press_bar[15] - 0.95);
        aCavity_StretchPos_mm[15] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[15] := 0; aCavity_P1ValveCmd[15] := FALSE; aCavity_P2ValveCmd[15] := FALSE;
        aCavity_ARSValveCmd[15] := FALSE; aCavity_ExhaustValveCmd[15] := FALSE; aCavity_StretchPos_mm[15] := 0.0;
        aCavity_P2Press_bar[15] := 0.0; IF NOT aCavity_BottleFormedOK[15] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[15] := 0; aCavity_P1ValveCmd[15] := FALSE; aCavity_P2ValveCmd[15] := FALSE;
    aCavity_ARSValveCmd[15] := FALSE; aCavity_ExhaustValveCmd[15] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 16 (Angular Pitch Offset: 225.0 deg) -------------------- *)
aCavity_AngleOffset_deg[16] := 225.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[16];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[16] := 1; aCavity_StretchPos_mm[16] := 0.0; aCavity_P1Press_bar[16] := 0.0;
        aCavity_P2Press_bar[16] := 0.0; aCavity_DwellTimer_ms[16] := 0.0; aCavity_P1ValveCmd[16] := FALSE;
        aCavity_P2ValveCmd[16] := FALSE; aCavity_ARSValveCmd[16] := FALSE; aCavity_ExhaustValveCmd[16] := FALSE;
        aCavity_BottleFormedOK[16] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[16] := 2; aCavity_StretchPos_mm[16] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[16] := TRUE; aCavity_P2ValveCmd[16] := FALSE; aCavity_ARSValveCmd[16] := FALSE;
        aCavity_ExhaustValveCmd[16] := FALSE;
        aCavity_P1Press_bar[16] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[16] := 3; aCavity_StretchPos_mm[16] := rSpStretchStroke_mm; aCavity_P1ValveCmd[16] := FALSE;
        aCavity_P2ValveCmd[16] := TRUE; aCavity_ARSValveCmd[16] := FALSE; aCavity_ExhaustValveCmd[16] := FALSE;
        aCavity_P2Press_bar[16] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[16] := aCavity_DwellTimer_ms[16] + rScanTime_ms;
        IF aCavity_P2Press_bar[16] < 34.0 THEN aCavity_BottleFormedOK[16] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[16] := 4; aCavity_P1ValveCmd[16] := FALSE; aCavity_P2ValveCmd[16] := FALSE;
        aCavity_ARSValveCmd[16] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[16] := FALSE;
        aCavity_P2Press_bar[16] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[16] - 0.45);
        aCavity_AirRecycled_L[16] := aCavity_AirRecycled_L[16] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[16] := 5; aCavity_P1ValveCmd[16] := FALSE; aCavity_P2ValveCmd[16] := FALSE;
        aCavity_ARSValveCmd[16] := FALSE; aCavity_ExhaustValveCmd[16] := TRUE;
        aCavity_P2Press_bar[16] := MAX(0.0, aCavity_P2Press_bar[16] - 0.95);
        aCavity_StretchPos_mm[16] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[16] := 0; aCavity_P1ValveCmd[16] := FALSE; aCavity_P2ValveCmd[16] := FALSE;
        aCavity_ARSValveCmd[16] := FALSE; aCavity_ExhaustValveCmd[16] := FALSE; aCavity_StretchPos_mm[16] := 0.0;
        aCavity_P2Press_bar[16] := 0.0; IF NOT aCavity_BottleFormedOK[16] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[16] := 0; aCavity_P1ValveCmd[16] := FALSE; aCavity_P2ValveCmd[16] := FALSE;
    aCavity_ARSValveCmd[16] := FALSE; aCavity_ExhaustValveCmd[16] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 17 (Angular Pitch Offset: 240.0 deg) -------------------- *)
aCavity_AngleOffset_deg[17] := 240.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[17];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[17] := 1; aCavity_StretchPos_mm[17] := 0.0; aCavity_P1Press_bar[17] := 0.0;
        aCavity_P2Press_bar[17] := 0.0; aCavity_DwellTimer_ms[17] := 0.0; aCavity_P1ValveCmd[17] := FALSE;
        aCavity_P2ValveCmd[17] := FALSE; aCavity_ARSValveCmd[17] := FALSE; aCavity_ExhaustValveCmd[17] := FALSE;
        aCavity_BottleFormedOK[17] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[17] := 2; aCavity_StretchPos_mm[17] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[17] := TRUE; aCavity_P2ValveCmd[17] := FALSE; aCavity_ARSValveCmd[17] := FALSE;
        aCavity_ExhaustValveCmd[17] := FALSE;
        aCavity_P1Press_bar[17] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[17] := 3; aCavity_StretchPos_mm[17] := rSpStretchStroke_mm; aCavity_P1ValveCmd[17] := FALSE;
        aCavity_P2ValveCmd[17] := TRUE; aCavity_ARSValveCmd[17] := FALSE; aCavity_ExhaustValveCmd[17] := FALSE;
        aCavity_P2Press_bar[17] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[17] := aCavity_DwellTimer_ms[17] + rScanTime_ms;
        IF aCavity_P2Press_bar[17] < 34.0 THEN aCavity_BottleFormedOK[17] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[17] := 4; aCavity_P1ValveCmd[17] := FALSE; aCavity_P2ValveCmd[17] := FALSE;
        aCavity_ARSValveCmd[17] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[17] := FALSE;
        aCavity_P2Press_bar[17] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[17] - 0.45);
        aCavity_AirRecycled_L[17] := aCavity_AirRecycled_L[17] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[17] := 5; aCavity_P1ValveCmd[17] := FALSE; aCavity_P2ValveCmd[17] := FALSE;
        aCavity_ARSValveCmd[17] := FALSE; aCavity_ExhaustValveCmd[17] := TRUE;
        aCavity_P2Press_bar[17] := MAX(0.0, aCavity_P2Press_bar[17] - 0.95);
        aCavity_StretchPos_mm[17] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[17] := 0; aCavity_P1ValveCmd[17] := FALSE; aCavity_P2ValveCmd[17] := FALSE;
        aCavity_ARSValveCmd[17] := FALSE; aCavity_ExhaustValveCmd[17] := FALSE; aCavity_StretchPos_mm[17] := 0.0;
        aCavity_P2Press_bar[17] := 0.0; IF NOT aCavity_BottleFormedOK[17] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[17] := 0; aCavity_P1ValveCmd[17] := FALSE; aCavity_P2ValveCmd[17] := FALSE;
    aCavity_ARSValveCmd[17] := FALSE; aCavity_ExhaustValveCmd[17] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 18 (Angular Pitch Offset: 255.0 deg) -------------------- *)
aCavity_AngleOffset_deg[18] := 255.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[18];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[18] := 1; aCavity_StretchPos_mm[18] := 0.0; aCavity_P1Press_bar[18] := 0.0;
        aCavity_P2Press_bar[18] := 0.0; aCavity_DwellTimer_ms[18] := 0.0; aCavity_P1ValveCmd[18] := FALSE;
        aCavity_P2ValveCmd[18] := FALSE; aCavity_ARSValveCmd[18] := FALSE; aCavity_ExhaustValveCmd[18] := FALSE;
        aCavity_BottleFormedOK[18] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[18] := 2; aCavity_StretchPos_mm[18] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[18] := TRUE; aCavity_P2ValveCmd[18] := FALSE; aCavity_ARSValveCmd[18] := FALSE;
        aCavity_ExhaustValveCmd[18] := FALSE;
        aCavity_P1Press_bar[18] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[18] := 3; aCavity_StretchPos_mm[18] := rSpStretchStroke_mm; aCavity_P1ValveCmd[18] := FALSE;
        aCavity_P2ValveCmd[18] := TRUE; aCavity_ARSValveCmd[18] := FALSE; aCavity_ExhaustValveCmd[18] := FALSE;
        aCavity_P2Press_bar[18] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[18] := aCavity_DwellTimer_ms[18] + rScanTime_ms;
        IF aCavity_P2Press_bar[18] < 34.0 THEN aCavity_BottleFormedOK[18] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[18] := 4; aCavity_P1ValveCmd[18] := FALSE; aCavity_P2ValveCmd[18] := FALSE;
        aCavity_ARSValveCmd[18] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[18] := FALSE;
        aCavity_P2Press_bar[18] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[18] - 0.45);
        aCavity_AirRecycled_L[18] := aCavity_AirRecycled_L[18] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[18] := 5; aCavity_P1ValveCmd[18] := FALSE; aCavity_P2ValveCmd[18] := FALSE;
        aCavity_ARSValveCmd[18] := FALSE; aCavity_ExhaustValveCmd[18] := TRUE;
        aCavity_P2Press_bar[18] := MAX(0.0, aCavity_P2Press_bar[18] - 0.95);
        aCavity_StretchPos_mm[18] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[18] := 0; aCavity_P1ValveCmd[18] := FALSE; aCavity_P2ValveCmd[18] := FALSE;
        aCavity_ARSValveCmd[18] := FALSE; aCavity_ExhaustValveCmd[18] := FALSE; aCavity_StretchPos_mm[18] := 0.0;
        aCavity_P2Press_bar[18] := 0.0; IF NOT aCavity_BottleFormedOK[18] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[18] := 0; aCavity_P1ValveCmd[18] := FALSE; aCavity_P2ValveCmd[18] := FALSE;
    aCavity_ARSValveCmd[18] := FALSE; aCavity_ExhaustValveCmd[18] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 19 (Angular Pitch Offset: 270.0 deg) -------------------- *)
aCavity_AngleOffset_deg[19] := 270.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[19];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[19] := 1; aCavity_StretchPos_mm[19] := 0.0; aCavity_P1Press_bar[19] := 0.0;
        aCavity_P2Press_bar[19] := 0.0; aCavity_DwellTimer_ms[19] := 0.0; aCavity_P1ValveCmd[19] := FALSE;
        aCavity_P2ValveCmd[19] := FALSE; aCavity_ARSValveCmd[19] := FALSE; aCavity_ExhaustValveCmd[19] := FALSE;
        aCavity_BottleFormedOK[19] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[19] := 2; aCavity_StretchPos_mm[19] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[19] := TRUE; aCavity_P2ValveCmd[19] := FALSE; aCavity_ARSValveCmd[19] := FALSE;
        aCavity_ExhaustValveCmd[19] := FALSE;
        aCavity_P1Press_bar[19] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[19] := 3; aCavity_StretchPos_mm[19] := rSpStretchStroke_mm; aCavity_P1ValveCmd[19] := FALSE;
        aCavity_P2ValveCmd[19] := TRUE; aCavity_ARSValveCmd[19] := FALSE; aCavity_ExhaustValveCmd[19] := FALSE;
        aCavity_P2Press_bar[19] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[19] := aCavity_DwellTimer_ms[19] + rScanTime_ms;
        IF aCavity_P2Press_bar[19] < 34.0 THEN aCavity_BottleFormedOK[19] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[19] := 4; aCavity_P1ValveCmd[19] := FALSE; aCavity_P2ValveCmd[19] := FALSE;
        aCavity_ARSValveCmd[19] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[19] := FALSE;
        aCavity_P2Press_bar[19] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[19] - 0.45);
        aCavity_AirRecycled_L[19] := aCavity_AirRecycled_L[19] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[19] := 5; aCavity_P1ValveCmd[19] := FALSE; aCavity_P2ValveCmd[19] := FALSE;
        aCavity_ARSValveCmd[19] := FALSE; aCavity_ExhaustValveCmd[19] := TRUE;
        aCavity_P2Press_bar[19] := MAX(0.0, aCavity_P2Press_bar[19] - 0.95);
        aCavity_StretchPos_mm[19] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[19] := 0; aCavity_P1ValveCmd[19] := FALSE; aCavity_P2ValveCmd[19] := FALSE;
        aCavity_ARSValveCmd[19] := FALSE; aCavity_ExhaustValveCmd[19] := FALSE; aCavity_StretchPos_mm[19] := 0.0;
        aCavity_P2Press_bar[19] := 0.0; IF NOT aCavity_BottleFormedOK[19] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[19] := 0; aCavity_P1ValveCmd[19] := FALSE; aCavity_P2ValveCmd[19] := FALSE;
    aCavity_ARSValveCmd[19] := FALSE; aCavity_ExhaustValveCmd[19] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 20 (Angular Pitch Offset: 285.0 deg) -------------------- *)
aCavity_AngleOffset_deg[20] := 285.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[20];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[20] := 1; aCavity_StretchPos_mm[20] := 0.0; aCavity_P1Press_bar[20] := 0.0;
        aCavity_P2Press_bar[20] := 0.0; aCavity_DwellTimer_ms[20] := 0.0; aCavity_P1ValveCmd[20] := FALSE;
        aCavity_P2ValveCmd[20] := FALSE; aCavity_ARSValveCmd[20] := FALSE; aCavity_ExhaustValveCmd[20] := FALSE;
        aCavity_BottleFormedOK[20] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[20] := 2; aCavity_StretchPos_mm[20] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[20] := TRUE; aCavity_P2ValveCmd[20] := FALSE; aCavity_ARSValveCmd[20] := FALSE;
        aCavity_ExhaustValveCmd[20] := FALSE;
        aCavity_P1Press_bar[20] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[20] := 3; aCavity_StretchPos_mm[20] := rSpStretchStroke_mm; aCavity_P1ValveCmd[20] := FALSE;
        aCavity_P2ValveCmd[20] := TRUE; aCavity_ARSValveCmd[20] := FALSE; aCavity_ExhaustValveCmd[20] := FALSE;
        aCavity_P2Press_bar[20] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[20] := aCavity_DwellTimer_ms[20] + rScanTime_ms;
        IF aCavity_P2Press_bar[20] < 34.0 THEN aCavity_BottleFormedOK[20] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[20] := 4; aCavity_P1ValveCmd[20] := FALSE; aCavity_P2ValveCmd[20] := FALSE;
        aCavity_ARSValveCmd[20] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[20] := FALSE;
        aCavity_P2Press_bar[20] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[20] - 0.45);
        aCavity_AirRecycled_L[20] := aCavity_AirRecycled_L[20] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[20] := 5; aCavity_P1ValveCmd[20] := FALSE; aCavity_P2ValveCmd[20] := FALSE;
        aCavity_ARSValveCmd[20] := FALSE; aCavity_ExhaustValveCmd[20] := TRUE;
        aCavity_P2Press_bar[20] := MAX(0.0, aCavity_P2Press_bar[20] - 0.95);
        aCavity_StretchPos_mm[20] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[20] := 0; aCavity_P1ValveCmd[20] := FALSE; aCavity_P2ValveCmd[20] := FALSE;
        aCavity_ARSValveCmd[20] := FALSE; aCavity_ExhaustValveCmd[20] := FALSE; aCavity_StretchPos_mm[20] := 0.0;
        aCavity_P2Press_bar[20] := 0.0; IF NOT aCavity_BottleFormedOK[20] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[20] := 0; aCavity_P1ValveCmd[20] := FALSE; aCavity_P2ValveCmd[20] := FALSE;
    aCavity_ARSValveCmd[20] := FALSE; aCavity_ExhaustValveCmd[20] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 21 (Angular Pitch Offset: 300.0 deg) -------------------- *)
aCavity_AngleOffset_deg[21] := 300.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[21];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[21] := 1; aCavity_StretchPos_mm[21] := 0.0; aCavity_P1Press_bar[21] := 0.0;
        aCavity_P2Press_bar[21] := 0.0; aCavity_DwellTimer_ms[21] := 0.0; aCavity_P1ValveCmd[21] := FALSE;
        aCavity_P2ValveCmd[21] := FALSE; aCavity_ARSValveCmd[21] := FALSE; aCavity_ExhaustValveCmd[21] := FALSE;
        aCavity_BottleFormedOK[21] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[21] := 2; aCavity_StretchPos_mm[21] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[21] := TRUE; aCavity_P2ValveCmd[21] := FALSE; aCavity_ARSValveCmd[21] := FALSE;
        aCavity_ExhaustValveCmd[21] := FALSE;
        aCavity_P1Press_bar[21] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[21] := 3; aCavity_StretchPos_mm[21] := rSpStretchStroke_mm; aCavity_P1ValveCmd[21] := FALSE;
        aCavity_P2ValveCmd[21] := TRUE; aCavity_ARSValveCmd[21] := FALSE; aCavity_ExhaustValveCmd[21] := FALSE;
        aCavity_P2Press_bar[21] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[21] := aCavity_DwellTimer_ms[21] + rScanTime_ms;
        IF aCavity_P2Press_bar[21] < 34.0 THEN aCavity_BottleFormedOK[21] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[21] := 4; aCavity_P1ValveCmd[21] := FALSE; aCavity_P2ValveCmd[21] := FALSE;
        aCavity_ARSValveCmd[21] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[21] := FALSE;
        aCavity_P2Press_bar[21] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[21] - 0.45);
        aCavity_AirRecycled_L[21] := aCavity_AirRecycled_L[21] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[21] := 5; aCavity_P1ValveCmd[21] := FALSE; aCavity_P2ValveCmd[21] := FALSE;
        aCavity_ARSValveCmd[21] := FALSE; aCavity_ExhaustValveCmd[21] := TRUE;
        aCavity_P2Press_bar[21] := MAX(0.0, aCavity_P2Press_bar[21] - 0.95);
        aCavity_StretchPos_mm[21] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[21] := 0; aCavity_P1ValveCmd[21] := FALSE; aCavity_P2ValveCmd[21] := FALSE;
        aCavity_ARSValveCmd[21] := FALSE; aCavity_ExhaustValveCmd[21] := FALSE; aCavity_StretchPos_mm[21] := 0.0;
        aCavity_P2Press_bar[21] := 0.0; IF NOT aCavity_BottleFormedOK[21] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[21] := 0; aCavity_P1ValveCmd[21] := FALSE; aCavity_P2ValveCmd[21] := FALSE;
    aCavity_ARSValveCmd[21] := FALSE; aCavity_ExhaustValveCmd[21] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 22 (Angular Pitch Offset: 315.0 deg) -------------------- *)
aCavity_AngleOffset_deg[22] := 315.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[22];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[22] := 1; aCavity_StretchPos_mm[22] := 0.0; aCavity_P1Press_bar[22] := 0.0;
        aCavity_P2Press_bar[22] := 0.0; aCavity_DwellTimer_ms[22] := 0.0; aCavity_P1ValveCmd[22] := FALSE;
        aCavity_P2ValveCmd[22] := FALSE; aCavity_ARSValveCmd[22] := FALSE; aCavity_ExhaustValveCmd[22] := FALSE;
        aCavity_BottleFormedOK[22] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[22] := 2; aCavity_StretchPos_mm[22] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[22] := TRUE; aCavity_P2ValveCmd[22] := FALSE; aCavity_ARSValveCmd[22] := FALSE;
        aCavity_ExhaustValveCmd[22] := FALSE;
        aCavity_P1Press_bar[22] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[22] := 3; aCavity_StretchPos_mm[22] := rSpStretchStroke_mm; aCavity_P1ValveCmd[22] := FALSE;
        aCavity_P2ValveCmd[22] := TRUE; aCavity_ARSValveCmd[22] := FALSE; aCavity_ExhaustValveCmd[22] := FALSE;
        aCavity_P2Press_bar[22] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[22] := aCavity_DwellTimer_ms[22] + rScanTime_ms;
        IF aCavity_P2Press_bar[22] < 34.0 THEN aCavity_BottleFormedOK[22] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[22] := 4; aCavity_P1ValveCmd[22] := FALSE; aCavity_P2ValveCmd[22] := FALSE;
        aCavity_ARSValveCmd[22] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[22] := FALSE;
        aCavity_P2Press_bar[22] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[22] - 0.45);
        aCavity_AirRecycled_L[22] := aCavity_AirRecycled_L[22] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[22] := 5; aCavity_P1ValveCmd[22] := FALSE; aCavity_P2ValveCmd[22] := FALSE;
        aCavity_ARSValveCmd[22] := FALSE; aCavity_ExhaustValveCmd[22] := TRUE;
        aCavity_P2Press_bar[22] := MAX(0.0, aCavity_P2Press_bar[22] - 0.95);
        aCavity_StretchPos_mm[22] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[22] := 0; aCavity_P1ValveCmd[22] := FALSE; aCavity_P2ValveCmd[22] := FALSE;
        aCavity_ARSValveCmd[22] := FALSE; aCavity_ExhaustValveCmd[22] := FALSE; aCavity_StretchPos_mm[22] := 0.0;
        aCavity_P2Press_bar[22] := 0.0; IF NOT aCavity_BottleFormedOK[22] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[22] := 0; aCavity_P1ValveCmd[22] := FALSE; aCavity_P2ValveCmd[22] := FALSE;
    aCavity_ARSValveCmd[22] := FALSE; aCavity_ExhaustValveCmd[22] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 23 (Angular Pitch Offset: 330.0 deg) -------------------- *)
aCavity_AngleOffset_deg[23] := 330.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[23];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[23] := 1; aCavity_StretchPos_mm[23] := 0.0; aCavity_P1Press_bar[23] := 0.0;
        aCavity_P2Press_bar[23] := 0.0; aCavity_DwellTimer_ms[23] := 0.0; aCavity_P1ValveCmd[23] := FALSE;
        aCavity_P2ValveCmd[23] := FALSE; aCavity_ARSValveCmd[23] := FALSE; aCavity_ExhaustValveCmd[23] := FALSE;
        aCavity_BottleFormedOK[23] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[23] := 2; aCavity_StretchPos_mm[23] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[23] := TRUE; aCavity_P2ValveCmd[23] := FALSE; aCavity_ARSValveCmd[23] := FALSE;
        aCavity_ExhaustValveCmd[23] := FALSE;
        aCavity_P1Press_bar[23] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[23] := 3; aCavity_StretchPos_mm[23] := rSpStretchStroke_mm; aCavity_P1ValveCmd[23] := FALSE;
        aCavity_P2ValveCmd[23] := TRUE; aCavity_ARSValveCmd[23] := FALSE; aCavity_ExhaustValveCmd[23] := FALSE;
        aCavity_P2Press_bar[23] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[23] := aCavity_DwellTimer_ms[23] + rScanTime_ms;
        IF aCavity_P2Press_bar[23] < 34.0 THEN aCavity_BottleFormedOK[23] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[23] := 4; aCavity_P1ValveCmd[23] := FALSE; aCavity_P2ValveCmd[23] := FALSE;
        aCavity_ARSValveCmd[23] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[23] := FALSE;
        aCavity_P2Press_bar[23] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[23] - 0.45);
        aCavity_AirRecycled_L[23] := aCavity_AirRecycled_L[23] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[23] := 5; aCavity_P1ValveCmd[23] := FALSE; aCavity_P2ValveCmd[23] := FALSE;
        aCavity_ARSValveCmd[23] := FALSE; aCavity_ExhaustValveCmd[23] := TRUE;
        aCavity_P2Press_bar[23] := MAX(0.0, aCavity_P2Press_bar[23] - 0.95);
        aCavity_StretchPos_mm[23] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[23] := 0; aCavity_P1ValveCmd[23] := FALSE; aCavity_P2ValveCmd[23] := FALSE;
        aCavity_ARSValveCmd[23] := FALSE; aCavity_ExhaustValveCmd[23] := FALSE; aCavity_StretchPos_mm[23] := 0.0;
        aCavity_P2Press_bar[23] := 0.0; IF NOT aCavity_BottleFormedOK[23] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[23] := 0; aCavity_P1ValveCmd[23] := FALSE; aCavity_P2ValveCmd[23] := FALSE;
    aCavity_ARSValveCmd[23] := FALSE; aCavity_ExhaustValveCmd[23] := TRUE;
END_IF;

(* -------------------- BLOW CAVITY 24 (Angular Pitch Offset: 345.0 deg) -------------------- *)
aCavity_AngleOffset_deg[24] := 345.0000;
rDeltaAngle_deg := rBlowCarouselAngle_deg + aCavity_AngleOffset_deg[24];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 30.0 deg] Preform Infeed & Mold Clamping *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 30.0) THEN
        aCavity_State[24] := 1; aCavity_StretchPos_mm[24] := 0.0; aCavity_P1Press_bar[24] := 0.0;
        aCavity_P2Press_bar[24] := 0.0; aCavity_DwellTimer_ms[24] := 0.0; aCavity_P1ValveCmd[24] := FALSE;
        aCavity_P2ValveCmd[24] := FALSE; aCavity_ARSValveCmd[24] := FALSE; aCavity_ExhaustValveCmd[24] := FALSE;
        aCavity_BottleFormedOK[24] := TRUE;
    (* Sector 2: [30.0 .. 90.0 deg] Servo Stretching & P1 Pre-Blow (12 bar) *)
    ELSIF (rDeltaAngle_deg >= 30.0) AND (rDeltaAngle_deg < 90.0) THEN
        aCavity_State[24] := 2; aCavity_StretchPos_mm[24] := rSpStretchStroke_mm * ((rDeltaAngle_deg - 30.0) / 60.0);
        aCavity_P1ValveCmd[24] := TRUE; aCavity_P2ValveCmd[24] := FALSE; aCavity_ARSValveCmd[24] := FALSE;
        aCavity_ExhaustValveCmd[24] := FALSE;
        aCavity_P1Press_bar[24] := rSpP1PreBlowPress_bar * (1.0 - EXP(-0.08 * (rDeltaAngle_deg - 30.0)));
    (* Sector 3: [90.0 .. 210.0 deg] P2 Final Blow (38.5 bar) & Mold Cooling Hold *)
    ELSIF (rDeltaAngle_deg >= 90.0) AND (rDeltaAngle_deg < 210.0) THEN
        aCavity_State[24] := 3; aCavity_StretchPos_mm[24] := rSpStretchStroke_mm; aCavity_P1ValveCmd[24] := FALSE;
        aCavity_P2ValveCmd[24] := TRUE; aCavity_ARSValveCmd[24] := FALSE; aCavity_ExhaustValveCmd[24] := FALSE;
        aCavity_P2Press_bar[24] := rVotedP2BlowPress_bar; aCavity_DwellTimer_ms[24] := aCavity_DwellTimer_ms[24] + rScanTime_ms;
        IF aCavity_P2Press_bar[24] < 34.0 THEN aCavity_BottleFormedOK[24] := FALSE; END_IF;
    (* Sector 4: [210.0 .. 270.0 deg] Dynamic Air Recovery System (ARS) Phase *)
    ELSIF (rDeltaAngle_deg >= 210.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCavity_State[24] := 4; aCavity_P1ValveCmd[24] := FALSE; aCavity_P2ValveCmd[24] := FALSE;
        aCavity_ARSValveCmd[24] := bCmdAirRecoveryEnable; aCavity_ExhaustValveCmd[24] := FALSE;
        aCavity_P2Press_bar[24] := MAX(rSpAirRecoveryPress_bar, aCavity_P2Press_bar[24] - 0.45);
        aCavity_AirRecycled_L[24] := aCavity_AirRecycled_L[24] + 0.085; rAirRecoveryRecycled_L := rAirRecoveryRecycled_L + 0.085;
    (* Sector 5: [270.0 .. 330.0 deg] Exhaust Venting & Stretch Rod Retraction *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 330.0) THEN
        aCavity_State[24] := 5; aCavity_P1ValveCmd[24] := FALSE; aCavity_P2ValveCmd[24] := FALSE;
        aCavity_ARSValveCmd[24] := FALSE; aCavity_ExhaustValveCmd[24] := TRUE;
        aCavity_P2Press_bar[24] := MAX(0.0, aCavity_P2Press_bar[24] - 0.95);
        aCavity_StretchPos_mm[24] := MAX(0.0, rSpStretchStroke_mm * (1.0 - ((rDeltaAngle_deg - 270.0) / 60.0)));
    (* Sector 6: [330.0 .. 360.0 deg] Mold Opening & Transfer Starwheel 1 Handoff *)
    ELSE
        aCavity_State[24] := 0; aCavity_P1ValveCmd[24] := FALSE; aCavity_P2ValveCmd[24] := FALSE;
        aCavity_ARSValveCmd[24] := FALSE; aCavity_ExhaustValveCmd[24] := FALSE; aCavity_StretchPos_mm[24] := 0.0;
        aCavity_P2Press_bar[24] := 0.0; IF NOT aCavity_BottleFormedOK[24] THEN bRejectBlowBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCavity_State[24] := 0; aCavity_P1ValveCmd[24] := FALSE; aCavity_P2ValveCmd[24] := FALSE;
    aCavity_ARSValveCmd[24] := FALSE; aCavity_ExhaustValveCmd[24] := TRUE;
END_IF;

(* ======================================================================================================================== *)
(* 4.4 48-VALVE NON-CONTACT ELECTROMAGNETIC FILLING CAROUSEL WITH CORIOLIS DUAL-STAGE DOSING                                 *)
(* Pitch circle diameter 2,880 mm, 48 sanitary inductive flowmeters, high-speed 2-stage dosing                             *)
(* ======================================================================================================================== *)
FOR j_idx := 1 TO 48 DO
    aValve_AngleOffset_deg[j_idx] := DINT_TO_REAL(j_idx - 1) * 7.5;
    rDeltaAngle_deg := rFillCarouselAngle_deg + aValve_AngleOffset_deg[j_idx];
    IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
    IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
    IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
        IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 25.0) THEN
            aValve_State[j_idx] := 1; aValve_DosedVolume_mL[j_idx] := 0.0; aValve_FlowRate_mLs[j_idx] := 0.0;
            aValve_FillTimer_ms[j_idx] := 0.0; aValve_BottlePresent[j_idx] := (rInfeedBottlePresence_Pct > 50.0);
            aValve_FillComplete[j_idx] := FALSE; aValve_RejectFlag[j_idx] := FALSE; aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := FALSE;
        ELSIF (rDeltaAngle_deg >= 25.0) AND (rDeltaAngle_deg < 190.0) THEN
            IF aValve_BottlePresent[j_idx] THEN
                aValve_State[j_idx] := 2; aValve_CmdSolHigh[j_idx] := TRUE; aValve_CmdSolLow[j_idx] := TRUE;
                aValve_FlowRate_mLs[j_idx] := 450.0 * (rVotedProductPress_bar / rSpProductTankPress_bar);
                aValve_DosedVolume_mL[j_idx] := aValve_DosedVolume_mL[j_idx] + (aValve_FlowRate_mLs[j_idx] * (rScanTime_ms / 1000.0));
                IF aValve_DosedVolume_mL[j_idx] >= (rSpFillVolume_mL * (rSpCoarseFillRate_pct / 100.0)) THEN aValve_CmdSolHigh[j_idx] := FALSE; END_IF;
            ELSE
                aValve_State[j_idx] := 0; aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := FALSE;
            END_IF;
        ELSIF (rDeltaAngle_deg >= 190.0) AND (rDeltaAngle_deg < 280.0) THEN
            IF aValve_BottlePresent[j_idx] AND (NOT aValve_FillComplete[j_idx]) THEN
                aValve_State[j_idx] := 3; aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := TRUE;
                aValve_FlowRate_mLs[j_idx] := 85.0 * (rVotedProductPress_bar / rSpProductTankPress_bar);
                aValve_DosedVolume_mL[j_idx] := aValve_DosedVolume_mL[j_idx] + (aValve_FlowRate_mLs[j_idx] * (rScanTime_ms / 1000.0));
                IF aValve_DosedVolume_mL[j_idx] >= rSpFillVolume_mL THEN aValve_CmdSolLow[j_idx] := FALSE; aValve_FillComplete[j_idx] := TRUE; END_IF;
            ELSE
                aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := FALSE;
            END_IF;
        ELSIF (rDeltaAngle_deg >= 280.0) AND (rDeltaAngle_deg < 320.0) THEN
            aValve_State[j_idx] := 4; aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := FALSE;
            IF aValve_BottlePresent[j_idx] THEN
                IF ABS(aValve_DosedVolume_mL[j_idx] - rSpFillVolume_mL) > rSpFillTolerance_mL THEN aValve_RejectFlag[j_idx] := TRUE; END_IF;
            END_IF;
        ELSE
            aValve_State[j_idx] := 5; aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := FALSE;
            IF aValve_RejectFlag[j_idx] THEN bRejectFillBottle := TRUE; END_IF;
        END_IF;
    ELSE
        aValve_State[j_idx] := 0; aValve_CmdSolHigh[j_idx] := FALSE; aValve_CmdSolLow[j_idx] := FALSE; aValve_FlowRate_mLs[j_idx] := 0.0;
    END_IF;
END_FOR;

(* ======================================================================================================================== *)
(* 4.5 18-HEAD ROTARY CAPPER CAROUSEL (UNROLLED HEADS 01..18)                                                                *)
(* Pitch circle diameter 1,080 mm, 18 magnetic hysteresis chuck spindles with torque/angle/pitch supervision                *)
(* ======================================================================================================================== *)
(* -------------------- CAPPER HEAD 01 (Angular Pitch Offset: 0.0 deg) -------------------- *)
aCapper_AngleOffset_deg[1] := 0.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[1];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[1] := 1; aCapper_ChuckEngageCmd[1] := FALSE; aCapper_ActualTorque_Nm[1] := 0.0;
        aCapper_RotationAngle_deg[1] := 0.0; aCapper_PitchDescent_mm[1] := 0.0; aCapper_CapAppliedOK[1] := TRUE;
        aCapper_HighTorqueFault[1] := FALSE; aCapper_LooseCapFault[1] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[1] := 2; aCapper_ChuckEngageCmd[1] := TRUE;
        aCapper_PitchDescent_mm[1] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[1] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[1] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[1] := 3; aCapper_ChuckEngageCmd[1] := TRUE;
        aCapper_PitchDescent_mm[1] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[1] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[1] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[1] := 4; aCapper_ChuckEngageCmd[1] := FALSE;
        IF aCapper_ActualTorque_Nm[1] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[1] := TRUE; aCapper_CapAppliedOK[1] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[1] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[1] := TRUE; aCapper_CapAppliedOK[1] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[1] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[1] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[1] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[1] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[1] := 0; aCapper_ChuckEngageCmd[1] := FALSE;
        IF NOT aCapper_CapAppliedOK[1] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[1] := 0; aCapper_ChuckEngageCmd[1] := FALSE; aCapper_ActualTorque_Nm[1] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 02 (Angular Pitch Offset: 20.0 deg) -------------------- *)
aCapper_AngleOffset_deg[2] := 20.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[2];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[2] := 1; aCapper_ChuckEngageCmd[2] := FALSE; aCapper_ActualTorque_Nm[2] := 0.0;
        aCapper_RotationAngle_deg[2] := 0.0; aCapper_PitchDescent_mm[2] := 0.0; aCapper_CapAppliedOK[2] := TRUE;
        aCapper_HighTorqueFault[2] := FALSE; aCapper_LooseCapFault[2] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[2] := 2; aCapper_ChuckEngageCmd[2] := TRUE;
        aCapper_PitchDescent_mm[2] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[2] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[2] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[2] := 3; aCapper_ChuckEngageCmd[2] := TRUE;
        aCapper_PitchDescent_mm[2] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[2] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[2] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[2] := 4; aCapper_ChuckEngageCmd[2] := FALSE;
        IF aCapper_ActualTorque_Nm[2] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[2] := TRUE; aCapper_CapAppliedOK[2] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[2] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[2] := TRUE; aCapper_CapAppliedOK[2] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[2] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[2] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[2] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[2] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[2] := 0; aCapper_ChuckEngageCmd[2] := FALSE;
        IF NOT aCapper_CapAppliedOK[2] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[2] := 0; aCapper_ChuckEngageCmd[2] := FALSE; aCapper_ActualTorque_Nm[2] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 03 (Angular Pitch Offset: 40.0 deg) -------------------- *)
aCapper_AngleOffset_deg[3] := 40.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[3];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[3] := 1; aCapper_ChuckEngageCmd[3] := FALSE; aCapper_ActualTorque_Nm[3] := 0.0;
        aCapper_RotationAngle_deg[3] := 0.0; aCapper_PitchDescent_mm[3] := 0.0; aCapper_CapAppliedOK[3] := TRUE;
        aCapper_HighTorqueFault[3] := FALSE; aCapper_LooseCapFault[3] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[3] := 2; aCapper_ChuckEngageCmd[3] := TRUE;
        aCapper_PitchDescent_mm[3] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[3] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[3] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[3] := 3; aCapper_ChuckEngageCmd[3] := TRUE;
        aCapper_PitchDescent_mm[3] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[3] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[3] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[3] := 4; aCapper_ChuckEngageCmd[3] := FALSE;
        IF aCapper_ActualTorque_Nm[3] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[3] := TRUE; aCapper_CapAppliedOK[3] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[3] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[3] := TRUE; aCapper_CapAppliedOK[3] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[3] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[3] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[3] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[3] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[3] := 0; aCapper_ChuckEngageCmd[3] := FALSE;
        IF NOT aCapper_CapAppliedOK[3] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[3] := 0; aCapper_ChuckEngageCmd[3] := FALSE; aCapper_ActualTorque_Nm[3] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 04 (Angular Pitch Offset: 60.0 deg) -------------------- *)
aCapper_AngleOffset_deg[4] := 60.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[4];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[4] := 1; aCapper_ChuckEngageCmd[4] := FALSE; aCapper_ActualTorque_Nm[4] := 0.0;
        aCapper_RotationAngle_deg[4] := 0.0; aCapper_PitchDescent_mm[4] := 0.0; aCapper_CapAppliedOK[4] := TRUE;
        aCapper_HighTorqueFault[4] := FALSE; aCapper_LooseCapFault[4] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[4] := 2; aCapper_ChuckEngageCmd[4] := TRUE;
        aCapper_PitchDescent_mm[4] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[4] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[4] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[4] := 3; aCapper_ChuckEngageCmd[4] := TRUE;
        aCapper_PitchDescent_mm[4] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[4] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[4] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[4] := 4; aCapper_ChuckEngageCmd[4] := FALSE;
        IF aCapper_ActualTorque_Nm[4] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[4] := TRUE; aCapper_CapAppliedOK[4] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[4] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[4] := TRUE; aCapper_CapAppliedOK[4] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[4] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[4] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[4] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[4] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[4] := 0; aCapper_ChuckEngageCmd[4] := FALSE;
        IF NOT aCapper_CapAppliedOK[4] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[4] := 0; aCapper_ChuckEngageCmd[4] := FALSE; aCapper_ActualTorque_Nm[4] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 05 (Angular Pitch Offset: 80.0 deg) -------------------- *)
aCapper_AngleOffset_deg[5] := 80.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[5];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[5] := 1; aCapper_ChuckEngageCmd[5] := FALSE; aCapper_ActualTorque_Nm[5] := 0.0;
        aCapper_RotationAngle_deg[5] := 0.0; aCapper_PitchDescent_mm[5] := 0.0; aCapper_CapAppliedOK[5] := TRUE;
        aCapper_HighTorqueFault[5] := FALSE; aCapper_LooseCapFault[5] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[5] := 2; aCapper_ChuckEngageCmd[5] := TRUE;
        aCapper_PitchDescent_mm[5] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[5] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[5] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[5] := 3; aCapper_ChuckEngageCmd[5] := TRUE;
        aCapper_PitchDescent_mm[5] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[5] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[5] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[5] := 4; aCapper_ChuckEngageCmd[5] := FALSE;
        IF aCapper_ActualTorque_Nm[5] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[5] := TRUE; aCapper_CapAppliedOK[5] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[5] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[5] := TRUE; aCapper_CapAppliedOK[5] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[5] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[5] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[5] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[5] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[5] := 0; aCapper_ChuckEngageCmd[5] := FALSE;
        IF NOT aCapper_CapAppliedOK[5] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[5] := 0; aCapper_ChuckEngageCmd[5] := FALSE; aCapper_ActualTorque_Nm[5] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 06 (Angular Pitch Offset: 100.0 deg) -------------------- *)
aCapper_AngleOffset_deg[6] := 100.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[6];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[6] := 1; aCapper_ChuckEngageCmd[6] := FALSE; aCapper_ActualTorque_Nm[6] := 0.0;
        aCapper_RotationAngle_deg[6] := 0.0; aCapper_PitchDescent_mm[6] := 0.0; aCapper_CapAppliedOK[6] := TRUE;
        aCapper_HighTorqueFault[6] := FALSE; aCapper_LooseCapFault[6] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[6] := 2; aCapper_ChuckEngageCmd[6] := TRUE;
        aCapper_PitchDescent_mm[6] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[6] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[6] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[6] := 3; aCapper_ChuckEngageCmd[6] := TRUE;
        aCapper_PitchDescent_mm[6] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[6] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[6] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[6] := 4; aCapper_ChuckEngageCmd[6] := FALSE;
        IF aCapper_ActualTorque_Nm[6] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[6] := TRUE; aCapper_CapAppliedOK[6] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[6] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[6] := TRUE; aCapper_CapAppliedOK[6] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[6] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[6] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[6] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[6] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[6] := 0; aCapper_ChuckEngageCmd[6] := FALSE;
        IF NOT aCapper_CapAppliedOK[6] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[6] := 0; aCapper_ChuckEngageCmd[6] := FALSE; aCapper_ActualTorque_Nm[6] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 07 (Angular Pitch Offset: 120.0 deg) -------------------- *)
aCapper_AngleOffset_deg[7] := 120.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[7];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[7] := 1; aCapper_ChuckEngageCmd[7] := FALSE; aCapper_ActualTorque_Nm[7] := 0.0;
        aCapper_RotationAngle_deg[7] := 0.0; aCapper_PitchDescent_mm[7] := 0.0; aCapper_CapAppliedOK[7] := TRUE;
        aCapper_HighTorqueFault[7] := FALSE; aCapper_LooseCapFault[7] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[7] := 2; aCapper_ChuckEngageCmd[7] := TRUE;
        aCapper_PitchDescent_mm[7] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[7] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[7] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[7] := 3; aCapper_ChuckEngageCmd[7] := TRUE;
        aCapper_PitchDescent_mm[7] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[7] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[7] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[7] := 4; aCapper_ChuckEngageCmd[7] := FALSE;
        IF aCapper_ActualTorque_Nm[7] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[7] := TRUE; aCapper_CapAppliedOK[7] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[7] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[7] := TRUE; aCapper_CapAppliedOK[7] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[7] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[7] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[7] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[7] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[7] := 0; aCapper_ChuckEngageCmd[7] := FALSE;
        IF NOT aCapper_CapAppliedOK[7] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[7] := 0; aCapper_ChuckEngageCmd[7] := FALSE; aCapper_ActualTorque_Nm[7] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 08 (Angular Pitch Offset: 140.0 deg) -------------------- *)
aCapper_AngleOffset_deg[8] := 140.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[8];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[8] := 1; aCapper_ChuckEngageCmd[8] := FALSE; aCapper_ActualTorque_Nm[8] := 0.0;
        aCapper_RotationAngle_deg[8] := 0.0; aCapper_PitchDescent_mm[8] := 0.0; aCapper_CapAppliedOK[8] := TRUE;
        aCapper_HighTorqueFault[8] := FALSE; aCapper_LooseCapFault[8] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[8] := 2; aCapper_ChuckEngageCmd[8] := TRUE;
        aCapper_PitchDescent_mm[8] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[8] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[8] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[8] := 3; aCapper_ChuckEngageCmd[8] := TRUE;
        aCapper_PitchDescent_mm[8] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[8] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[8] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[8] := 4; aCapper_ChuckEngageCmd[8] := FALSE;
        IF aCapper_ActualTorque_Nm[8] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[8] := TRUE; aCapper_CapAppliedOK[8] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[8] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[8] := TRUE; aCapper_CapAppliedOK[8] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[8] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[8] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[8] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[8] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[8] := 0; aCapper_ChuckEngageCmd[8] := FALSE;
        IF NOT aCapper_CapAppliedOK[8] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[8] := 0; aCapper_ChuckEngageCmd[8] := FALSE; aCapper_ActualTorque_Nm[8] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 09 (Angular Pitch Offset: 160.0 deg) -------------------- *)
aCapper_AngleOffset_deg[9] := 160.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[9];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[9] := 1; aCapper_ChuckEngageCmd[9] := FALSE; aCapper_ActualTorque_Nm[9] := 0.0;
        aCapper_RotationAngle_deg[9] := 0.0; aCapper_PitchDescent_mm[9] := 0.0; aCapper_CapAppliedOK[9] := TRUE;
        aCapper_HighTorqueFault[9] := FALSE; aCapper_LooseCapFault[9] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[9] := 2; aCapper_ChuckEngageCmd[9] := TRUE;
        aCapper_PitchDescent_mm[9] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[9] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[9] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[9] := 3; aCapper_ChuckEngageCmd[9] := TRUE;
        aCapper_PitchDescent_mm[9] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[9] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[9] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[9] := 4; aCapper_ChuckEngageCmd[9] := FALSE;
        IF aCapper_ActualTorque_Nm[9] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[9] := TRUE; aCapper_CapAppliedOK[9] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[9] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[9] := TRUE; aCapper_CapAppliedOK[9] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[9] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[9] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[9] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[9] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[9] := 0; aCapper_ChuckEngageCmd[9] := FALSE;
        IF NOT aCapper_CapAppliedOK[9] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[9] := 0; aCapper_ChuckEngageCmd[9] := FALSE; aCapper_ActualTorque_Nm[9] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 10 (Angular Pitch Offset: 180.0 deg) -------------------- *)
aCapper_AngleOffset_deg[10] := 180.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[10];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[10] := 1; aCapper_ChuckEngageCmd[10] := FALSE; aCapper_ActualTorque_Nm[10] := 0.0;
        aCapper_RotationAngle_deg[10] := 0.0; aCapper_PitchDescent_mm[10] := 0.0; aCapper_CapAppliedOK[10] := TRUE;
        aCapper_HighTorqueFault[10] := FALSE; aCapper_LooseCapFault[10] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[10] := 2; aCapper_ChuckEngageCmd[10] := TRUE;
        aCapper_PitchDescent_mm[10] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[10] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[10] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[10] := 3; aCapper_ChuckEngageCmd[10] := TRUE;
        aCapper_PitchDescent_mm[10] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[10] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[10] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[10] := 4; aCapper_ChuckEngageCmd[10] := FALSE;
        IF aCapper_ActualTorque_Nm[10] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[10] := TRUE; aCapper_CapAppliedOK[10] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[10] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[10] := TRUE; aCapper_CapAppliedOK[10] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[10] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[10] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[10] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[10] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[10] := 0; aCapper_ChuckEngageCmd[10] := FALSE;
        IF NOT aCapper_CapAppliedOK[10] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[10] := 0; aCapper_ChuckEngageCmd[10] := FALSE; aCapper_ActualTorque_Nm[10] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 11 (Angular Pitch Offset: 200.0 deg) -------------------- *)
aCapper_AngleOffset_deg[11] := 200.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[11];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[11] := 1; aCapper_ChuckEngageCmd[11] := FALSE; aCapper_ActualTorque_Nm[11] := 0.0;
        aCapper_RotationAngle_deg[11] := 0.0; aCapper_PitchDescent_mm[11] := 0.0; aCapper_CapAppliedOK[11] := TRUE;
        aCapper_HighTorqueFault[11] := FALSE; aCapper_LooseCapFault[11] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[11] := 2; aCapper_ChuckEngageCmd[11] := TRUE;
        aCapper_PitchDescent_mm[11] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[11] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[11] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[11] := 3; aCapper_ChuckEngageCmd[11] := TRUE;
        aCapper_PitchDescent_mm[11] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[11] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[11] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[11] := 4; aCapper_ChuckEngageCmd[11] := FALSE;
        IF aCapper_ActualTorque_Nm[11] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[11] := TRUE; aCapper_CapAppliedOK[11] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[11] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[11] := TRUE; aCapper_CapAppliedOK[11] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[11] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[11] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[11] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[11] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[11] := 0; aCapper_ChuckEngageCmd[11] := FALSE;
        IF NOT aCapper_CapAppliedOK[11] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[11] := 0; aCapper_ChuckEngageCmd[11] := FALSE; aCapper_ActualTorque_Nm[11] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 12 (Angular Pitch Offset: 220.0 deg) -------------------- *)
aCapper_AngleOffset_deg[12] := 220.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[12];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[12] := 1; aCapper_ChuckEngageCmd[12] := FALSE; aCapper_ActualTorque_Nm[12] := 0.0;
        aCapper_RotationAngle_deg[12] := 0.0; aCapper_PitchDescent_mm[12] := 0.0; aCapper_CapAppliedOK[12] := TRUE;
        aCapper_HighTorqueFault[12] := FALSE; aCapper_LooseCapFault[12] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[12] := 2; aCapper_ChuckEngageCmd[12] := TRUE;
        aCapper_PitchDescent_mm[12] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[12] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[12] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[12] := 3; aCapper_ChuckEngageCmd[12] := TRUE;
        aCapper_PitchDescent_mm[12] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[12] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[12] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[12] := 4; aCapper_ChuckEngageCmd[12] := FALSE;
        IF aCapper_ActualTorque_Nm[12] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[12] := TRUE; aCapper_CapAppliedOK[12] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[12] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[12] := TRUE; aCapper_CapAppliedOK[12] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[12] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[12] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[12] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[12] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[12] := 0; aCapper_ChuckEngageCmd[12] := FALSE;
        IF NOT aCapper_CapAppliedOK[12] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[12] := 0; aCapper_ChuckEngageCmd[12] := FALSE; aCapper_ActualTorque_Nm[12] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 13 (Angular Pitch Offset: 240.0 deg) -------------------- *)
aCapper_AngleOffset_deg[13] := 240.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[13];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[13] := 1; aCapper_ChuckEngageCmd[13] := FALSE; aCapper_ActualTorque_Nm[13] := 0.0;
        aCapper_RotationAngle_deg[13] := 0.0; aCapper_PitchDescent_mm[13] := 0.0; aCapper_CapAppliedOK[13] := TRUE;
        aCapper_HighTorqueFault[13] := FALSE; aCapper_LooseCapFault[13] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[13] := 2; aCapper_ChuckEngageCmd[13] := TRUE;
        aCapper_PitchDescent_mm[13] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[13] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[13] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[13] := 3; aCapper_ChuckEngageCmd[13] := TRUE;
        aCapper_PitchDescent_mm[13] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[13] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[13] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[13] := 4; aCapper_ChuckEngageCmd[13] := FALSE;
        IF aCapper_ActualTorque_Nm[13] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[13] := TRUE; aCapper_CapAppliedOK[13] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[13] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[13] := TRUE; aCapper_CapAppliedOK[13] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[13] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[13] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[13] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[13] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[13] := 0; aCapper_ChuckEngageCmd[13] := FALSE;
        IF NOT aCapper_CapAppliedOK[13] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[13] := 0; aCapper_ChuckEngageCmd[13] := FALSE; aCapper_ActualTorque_Nm[13] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 14 (Angular Pitch Offset: 260.0 deg) -------------------- *)
aCapper_AngleOffset_deg[14] := 260.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[14];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[14] := 1; aCapper_ChuckEngageCmd[14] := FALSE; aCapper_ActualTorque_Nm[14] := 0.0;
        aCapper_RotationAngle_deg[14] := 0.0; aCapper_PitchDescent_mm[14] := 0.0; aCapper_CapAppliedOK[14] := TRUE;
        aCapper_HighTorqueFault[14] := FALSE; aCapper_LooseCapFault[14] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[14] := 2; aCapper_ChuckEngageCmd[14] := TRUE;
        aCapper_PitchDescent_mm[14] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[14] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[14] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[14] := 3; aCapper_ChuckEngageCmd[14] := TRUE;
        aCapper_PitchDescent_mm[14] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[14] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[14] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[14] := 4; aCapper_ChuckEngageCmd[14] := FALSE;
        IF aCapper_ActualTorque_Nm[14] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[14] := TRUE; aCapper_CapAppliedOK[14] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[14] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[14] := TRUE; aCapper_CapAppliedOK[14] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[14] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[14] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[14] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[14] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[14] := 0; aCapper_ChuckEngageCmd[14] := FALSE;
        IF NOT aCapper_CapAppliedOK[14] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[14] := 0; aCapper_ChuckEngageCmd[14] := FALSE; aCapper_ActualTorque_Nm[14] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 15 (Angular Pitch Offset: 280.0 deg) -------------------- *)
aCapper_AngleOffset_deg[15] := 280.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[15];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[15] := 1; aCapper_ChuckEngageCmd[15] := FALSE; aCapper_ActualTorque_Nm[15] := 0.0;
        aCapper_RotationAngle_deg[15] := 0.0; aCapper_PitchDescent_mm[15] := 0.0; aCapper_CapAppliedOK[15] := TRUE;
        aCapper_HighTorqueFault[15] := FALSE; aCapper_LooseCapFault[15] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[15] := 2; aCapper_ChuckEngageCmd[15] := TRUE;
        aCapper_PitchDescent_mm[15] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[15] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[15] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[15] := 3; aCapper_ChuckEngageCmd[15] := TRUE;
        aCapper_PitchDescent_mm[15] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[15] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[15] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[15] := 4; aCapper_ChuckEngageCmd[15] := FALSE;
        IF aCapper_ActualTorque_Nm[15] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[15] := TRUE; aCapper_CapAppliedOK[15] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[15] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[15] := TRUE; aCapper_CapAppliedOK[15] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[15] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[15] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[15] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[15] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[15] := 0; aCapper_ChuckEngageCmd[15] := FALSE;
        IF NOT aCapper_CapAppliedOK[15] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[15] := 0; aCapper_ChuckEngageCmd[15] := FALSE; aCapper_ActualTorque_Nm[15] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 16 (Angular Pitch Offset: 300.0 deg) -------------------- *)
aCapper_AngleOffset_deg[16] := 300.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[16];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[16] := 1; aCapper_ChuckEngageCmd[16] := FALSE; aCapper_ActualTorque_Nm[16] := 0.0;
        aCapper_RotationAngle_deg[16] := 0.0; aCapper_PitchDescent_mm[16] := 0.0; aCapper_CapAppliedOK[16] := TRUE;
        aCapper_HighTorqueFault[16] := FALSE; aCapper_LooseCapFault[16] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[16] := 2; aCapper_ChuckEngageCmd[16] := TRUE;
        aCapper_PitchDescent_mm[16] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[16] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[16] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[16] := 3; aCapper_ChuckEngageCmd[16] := TRUE;
        aCapper_PitchDescent_mm[16] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[16] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[16] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[16] := 4; aCapper_ChuckEngageCmd[16] := FALSE;
        IF aCapper_ActualTorque_Nm[16] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[16] := TRUE; aCapper_CapAppliedOK[16] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[16] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[16] := TRUE; aCapper_CapAppliedOK[16] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[16] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[16] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[16] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[16] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[16] := 0; aCapper_ChuckEngageCmd[16] := FALSE;
        IF NOT aCapper_CapAppliedOK[16] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[16] := 0; aCapper_ChuckEngageCmd[16] := FALSE; aCapper_ActualTorque_Nm[16] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 17 (Angular Pitch Offset: 320.0 deg) -------------------- *)
aCapper_AngleOffset_deg[17] := 320.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[17];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[17] := 1; aCapper_ChuckEngageCmd[17] := FALSE; aCapper_ActualTorque_Nm[17] := 0.0;
        aCapper_RotationAngle_deg[17] := 0.0; aCapper_PitchDescent_mm[17] := 0.0; aCapper_CapAppliedOK[17] := TRUE;
        aCapper_HighTorqueFault[17] := FALSE; aCapper_LooseCapFault[17] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[17] := 2; aCapper_ChuckEngageCmd[17] := TRUE;
        aCapper_PitchDescent_mm[17] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[17] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[17] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[17] := 3; aCapper_ChuckEngageCmd[17] := TRUE;
        aCapper_PitchDescent_mm[17] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[17] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[17] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[17] := 4; aCapper_ChuckEngageCmd[17] := FALSE;
        IF aCapper_ActualTorque_Nm[17] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[17] := TRUE; aCapper_CapAppliedOK[17] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[17] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[17] := TRUE; aCapper_CapAppliedOK[17] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[17] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[17] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[17] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[17] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[17] := 0; aCapper_ChuckEngageCmd[17] := FALSE;
        IF NOT aCapper_CapAppliedOK[17] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[17] := 0; aCapper_ChuckEngageCmd[17] := FALSE; aCapper_ActualTorque_Nm[17] := 0.0;
END_IF;

(* -------------------- CAPPER HEAD 18 (Angular Pitch Offset: 340.0 deg) -------------------- *)
aCapper_AngleOffset_deg[18] := 340.0000;
rDeltaAngle_deg := rCapperCarouselAngle_deg + aCapper_AngleOffset_deg[18];
IF rDeltaAngle_deg >= 720.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 720.0; END_IF;
IF rDeltaAngle_deg >= 360.0 THEN rDeltaAngle_deg := rDeltaAngle_deg - 360.0; END_IF;
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    (* Sector 1: [0.0 .. 45.0 deg] Cap Pick-Up from Sterile Chute *)
    IF (rDeltaAngle_deg >= 0.0) AND (rDeltaAngle_deg < 45.0) THEN
        aCapper_State[18] := 1; aCapper_ChuckEngageCmd[18] := FALSE; aCapper_ActualTorque_Nm[18] := 0.0;
        aCapper_RotationAngle_deg[18] := 0.0; aCapper_PitchDescent_mm[18] := 0.0; aCapper_CapAppliedOK[18] := TRUE;
        aCapper_HighTorqueFault[18] := FALSE; aCapper_LooseCapFault[18] := FALSE;
    (* Sector 2: [45.0 .. 120.0 deg] Vertical Descent & Thread Lead Engagement *)
    ELSIF (rDeltaAngle_deg >= 45.0) AND (rDeltaAngle_deg < 120.0) THEN
        aCapper_State[18] := 2; aCapper_ChuckEngageCmd[18] := TRUE;
        aCapper_PitchDescent_mm[18] := rSpCapperPitchTarget_mm * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_RotationAngle_deg[18] := 180.0 * ((rDeltaAngle_deg - 45.0) / 75.0);
        aCapper_ActualTorque_Nm[18] := 0.45;
    (* Sector 3: [120.0 .. 270.0 deg] Magnetic Hysteresis Clutch Torque Ramp & Hermetic Sealing *)
    ELSIF (rDeltaAngle_deg >= 120.0) AND (rDeltaAngle_deg < 270.0) THEN
        aCapper_State[18] := 3; aCapper_ChuckEngageCmd[18] := TRUE;
        aCapper_PitchDescent_mm[18] := rSpCapperPitchTarget_mm;
        aCapper_RotationAngle_deg[18] := 180.0 + (440.0 * ((rDeltaAngle_deg - 120.0) / 150.0));
        aCapper_ActualTorque_Nm[18] := rSpCapperTorqueTarget_Nm * (1.0 - EXP(-0.035 * (rDeltaAngle_deg - 120.0)));
    (* Sector 4: [270.0 .. 320.0 deg] Chuck Retract & Optical Inspection *)
    ELSIF (rDeltaAngle_deg >= 270.0) AND (rDeltaAngle_deg < 320.0) THEN
        aCapper_State[18] := 4; aCapper_ChuckEngageCmd[18] := FALSE;
        IF aCapper_ActualTorque_Nm[18] < rSpCapperTorqueMin_Nm THEN aCapper_LooseCapFault[18] := TRUE; aCapper_CapAppliedOK[18] := FALSE; END_IF;
        IF aCapper_ActualTorque_Nm[18] > rSpCapperTorqueMax_Nm THEN aCapper_HighTorqueFault[18] := TRUE; aCapper_CapAppliedOK[18] := FALSE; END_IF;
        IF ABS(aCapper_RotationAngle_deg[18] - rSpCapperAngleTarget_deg) > rSpCapperAngleTol_deg THEN aCapper_CapAppliedOK[18] := FALSE; END_IF;
        IF ABS(aCapper_PitchDescent_mm[18] - rSpCapperPitchTarget_mm) > rSpCapperPitchTol_mm THEN aCapper_CapAppliedOK[18] := FALSE; END_IF;
    (* Sector 5: [320.0 .. 360.0 deg] Outfeed Starwheel Transfer *)
    ELSE
        aCapper_State[18] := 0; aCapper_ChuckEngageCmd[18] := FALSE;
        IF NOT aCapper_CapAppliedOK[18] THEN bRejectCappedBottle := TRUE; END_IF;
    END_IF;
ELSE
    aCapper_State[18] := 0; aCapper_ChuckEngageCmd[18] := FALSE; aCapper_ActualTorque_Nm[18] := 0.0;
END_IF;

(* 4.6 Cumulative Production & Rejection Accounting *)
IF bRejectBlowBottle OR bRejectFillBottle OR bRejectCappedBottle THEN
    nTotalBottlesRejected := nTotalBottlesRejected + 1;
    bRejectBlowBottle := FALSE;
    bRejectFillBottle := FALSE;
    bRejectCappedBottle := FALSE;
ELSIF (nPackMLStateCurrent = 6 (* EXECUTE *)) AND bSystemClock1Hz THEN
    nTotalBottlesProduced := nTotalBottlesProduced + 15;
END_IF;


(* ======================================================================================================================== *)
(* PHASE 5: 17-STAGE DETERMINISTIC PRODUCTION PackML FINITE STATE MACHINE (ISA-TR88.00.02) & VHP SEQUENCE                   *)
(* ======================================================================================================================== *)
(* Implements complete deterministic OMAC PackML state machine with formal state transitions, entry one-shots,             *)
(* dwell timing, process stabilization handshakes, continuous execution supervision, and VHP bio-decontamination.           *)
(* States:                                                                                                                  *)
(*    1: STOPPED       2: STARTING     3: IDLE         4: SUSPENDED     5: HOLDING       6: EXECUTE                         *)
(*    7: STOPPING      8: ABORTING     9: ABORTED     10: HELD         11: UNHOLDING    12: SUSPENDING                      *)
(*   13: UNSUSPENDING 14: RESETTING   15: COMPLETING  16: COMPLETE     17: CLEARING                                         *)
(* ======================================================================================================================== *)

(* Detect PackML State Entry One-Shot & Reset State Dwell Timer *)
IF nPackMLStateCurrent <> nPackMLStatePrevious THEN
    bStateEntryOneShot := TRUE;
    tStateDwellTimer_s := 0.0;
    nPackMLStatePrevious := nPackMLStateCurrent;
ELSE
    bStateEntryOneShot := FALSE;
    tStateDwellTimer_s := tStateDwellTimer_s + (rScanTime_ms / 1000.0);
END_IF;

(* Global High-Priority Abort Interlock Condition *)
(* Trips monoblock to ABORTING upon critical alarm, loss of safety loop, or loss of sterile barrier in EXECUTE *)
IF (bCriticalAlarmActive OR (NOT bSafetyCircuitArmed) OR (NOT bSafetyCircuitHealthy)) THEN
    IF (nPackMLStateCurrent <> 8 (* ABORTING *)) AND (nPackMLStateCurrent <> 9 (* ABORTED *)) THEN
        nPackMLStateCurrent := 8; (* ABORTING *)
        sPackMLStateNameCurrent := 'ABORTING';
    END_IF;
ELSIF (nPackMLStateCurrent = 6 (* EXECUTE *)) AND (NOT bSterileBarrierIntact) AND (NOT bCmdSterileBarrierOverride) THEN
    nPackMLStateCurrent := 8; (* Immediate abort on loss of Grade A aseptic enclosure *)
    sPackMLStateNameCurrent := 'ABORTING';
END_IF;

(* Master OMAC PackML Finite State Machine Case Dispatcher *)
CASE nPackMLStateCurrent OF

    1: (* -------------------- STATE 1: STOPPED -------------------- *)
        sPackMLStateNameCurrent := 'STOPPED';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Actuator Safing *)
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 0.0;
        bCmdP1PreBlowValve := FALSE;
        bCmdP2FinalBlowValve := FALSE;
        bCmdAirRecoveryValve := FALSE;
        bCmdExhaustVentValve := TRUE; (* Keep mold vents open in stopped *)
        rProductDosingValveLift_pct := 0.0;
        rServoStretchSpeed_mms := 0.0;
        (* Cleanroom isolator maintains positive barrier in standby *)
        rIsolatorFanVFD_pct := 40.0; (* Standby laminar flow ~35 Pa *)
        (* State Transition Logic *)
        IF bCmdReset AND bSafetyCircuitArmed AND bSafetyCircuitHealthy THEN
            nPackMLStateCurrent := 14; (* RESETTING *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    2: (* -------------------- STATE 2: STARTING -------------------- *)
        sPackMLStateNameCurrent := 'STARTING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Subsystem Startup Sequencing *)
        bMainTurretDriveEnable := TRUE;
        rMainTurretSpeed_rpm := 5.0; (* Creep speed for mechanical alignment *)
        rInfraredLampPower_pct := 45.0; (* Pre-warm quartz lamp elements *)
        rIsolatorFanVFD_pct := 85.0; (* Full laminar sweep across cleanroom *)
        bCmdExhaustVentValve := FALSE;
        (* Verification of Critical Process Readiness Criteria *)
        IF (tStateDwellTimer_s >= 6.0) THEN
            IF (rVotedIsolatorPress_Pa >= 42.0) AND (rHighPressSupply_bar >= 36.0) AND (rPneumaticServiceAir_bar >= 5.5) THEN
                nPackMLStateCurrent := 3; (* Transition to IDLE *)
            ELSIF (tStateDwellTimer_s >= 20.0) THEN
                (* Timeout failing to stabilize process pressures *)
                nPackMLStateCurrent := 7; (* STOPPING *)
            END_IF;
        END_IF;
        IF bCmdStop THEN
            nPackMLStateCurrent := 7; (* STOPPING *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    3: (* -------------------- STATE 3: IDLE -------------------- *)
        sPackMLStateNameCurrent := 'IDLE';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Standby Operation *)
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 30.0; (* Low standby filament heat *)
        rIsolatorFanVFD_pct := 75.0; (* Maintain nominal >45 Pa barrier *)
        bCmdExhaustVentValve := FALSE;
        rProductDosingValveLift_pct := 0.0;
        (* State Transitions *)
        IF bCmdStart THEN
            IF (rInfeedBottlePresence_Pct >= 50.0) AND bSterileBarrierIntact THEN
                nPackMLStateCurrent := 6; (* EXECUTE *)
            END_IF;
        ELSIF bCmdStop THEN
            nPackMLStateCurrent := 7; (* STOPPING *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    4: (* -------------------- STATE 4: SUSPENDED -------------------- *)
        sPackMLStateNameCurrent := 'SUSPENDED';
        bUnitExecuting := FALSE;
        bUnitSuspended := TRUE;
        bUnitFaulted := FALSE;
        (* Line Integration Suspension: Preform Starvation or Outfeed Accumulation *)
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 25.0; (* Throttle lamps to protect stationary PET *)
        rIsolatorFanVFD_pct := 80.0; (* Preserve Grade A sterile overpressure *)
        rProductDosingValveLift_pct := 0.0;
        (* Automatic or Commanded Resume *)
        IF (rInfeedBottlePresence_Pct >= 60.0) AND (rOutfeedBottleBacklog_Pct <= 30.0) THEN
            IF bCmdUnsuspend OR (tStateDwellTimer_s >= 2.0) THEN
                nPackMLStateCurrent := 13; (* UNSUSPENDING *)
            END_IF;
        END_IF;
        IF bCmdStop THEN
            nPackMLStateCurrent := 7; (* STOPPING *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    5: (* -------------------- STATE 5: HOLDING -------------------- *)
        sPackMLStateNameCurrent := 'HOLDING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Controlled Deceleration into Held Condition *)
        rMainTurretSpeed_rpm := MAX(0.0, rMainTurretSpeed_rpm - 3.5 * (rScanTime_ms / 1000.0));
        rInfraredLampPower_pct := MAX(20.0, rInfraredLampPower_pct - 15.0 * (rScanTime_ms / 1000.0));
        rProductDosingValveLift_pct := 0.0;
        IF (rMainTurretSpeed_rpm <= 0.1) OR (tStateDwellTimer_s >= 3.0) THEN
            rMainTurretSpeed_rpm := 0.0;
            bMainTurretDriveEnable := FALSE;
            nPackMLStateCurrent := 10; (* HELD *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    6: (* -------------------- STATE 6: EXECUTE -------------------- *)
        sPackMLStateNameCurrent := 'EXECUTE';
        bUnitExecuting := TRUE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        bMainTurretDriveEnable := TRUE;
        (* Nominal Automatic Line Velocity *)
        rMainTurretSpeed_rpm := (rSpLineSpeed_bph / 60.0) / 24.0; (* 37.5 rpm nominal *)
        (* MPC Controller modulates infrared power, blow valves, and isolator fan *)
        IF bCmdMPCEnable THEN
            rInfraredLampPower_pct := u_ctrl[1];
            rServoStretchSpeed_mms := u_ctrl[2] * 20.0; (* Scale Iq to mm/s *)
            rIsolatorFanVFD_pct := u_ctrl[5];
            rProductDosingValveLift_pct := u_ctrl[6];
        ELSE
            rInfraredLampPower_pct := 65.0;
            rServoStretchSpeed_mms := rSpStretchSpeed_mms;
            rIsolatorFanVFD_pct := 82.5;
            rProductDosingValveLift_pct := 90.0;
        END_IF;
        (* Dynamic Air Recovery Pilot Supervised *)
        IF bCmdAirRecoveryEnable AND (rVotedP2BlowPress_bar > 20.0) THEN
            bCmdAirRecoveryValve := TRUE;
        ELSE
            bCmdAirRecoveryValve := FALSE;
        END_IF;
        (* State Transition Supervision *)
        IF bCmdStop THEN
            nPackMLStateCurrent := 7; (* STOPPING *)
        ELSIF bCmdHold THEN
            nPackMLStateCurrent := 5; (* HOLDING *)
        ELSIF bCmdSuspend OR (rInfeedBottlePresence_Pct < 25.0) OR (rOutfeedBottleBacklog_Pct > 75.0) THEN
            nPackMLStateCurrent := 12; (* SUSPENDING *)
        ELSIF bCmdComplete THEN
            nPackMLStateCurrent := 15; (* COMPLETING *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    7: (* -------------------- STATE 7: STOPPING -------------------- *)
        sPackMLStateNameCurrent := 'STOPPING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Controlled Deceleration Ramp Down *)
        rMainTurretSpeed_rpm := MAX(0.0, rMainTurretSpeed_rpm - 4.0 * (rScanTime_ms / 1000.0));
        rInfraredLampPower_pct := MAX(0.0, rInfraredLampPower_pct - 20.0 * (rScanTime_ms / 1000.0));
        rProductDosingValveLift_pct := 0.0;
        bCmdP1PreBlowValve := FALSE;
        bCmdP2FinalBlowValve := FALSE;
        bCmdAirRecoveryValve := FALSE;
        bCmdExhaustVentValve := TRUE;
        IF (rMainTurretSpeed_rpm <= 0.05) OR (tStateDwellTimer_s >= 4.0) THEN
            rMainTurretSpeed_rpm := 0.0;
            bMainTurretDriveEnable := FALSE;
            nPackMLStateCurrent := 1; (* STOPPED *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    8: (* -------------------- STATE 8: ABORTING -------------------- *)
        sPackMLStateNameCurrent := 'ABORTING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := TRUE;
        (* Emergency Fast Deceleration & Pneumatic Discharge *)
        bMainTurretDriveEnable := FALSE; (* Immediate mechanical brake drop *)
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 0.0; (* Instant lamp power cutoff *)
        bCmdP1PreBlowValve := FALSE;
        bCmdP2FinalBlowValve := FALSE;
        bCmdAirRecoveryValve := FALSE;
        bCmdExhaustVentValve := TRUE; (* Open all fast dump vents *)
        rProductDosingValveLift_pct := 0.0;
        rServoStretchSpeed_mms := 0.0;
        IF tStateDwellTimer_s >= 1.5 THEN
            nPackMLStateCurrent := 9; (* ABORTED *)
        END_IF;

    9: (* -------------------- STATE 9: ABORTED -------------------- *)
        sPackMLStateNameCurrent := 'ABORTED';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := TRUE;
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 0.0;
        bCmdExhaustVentValve := TRUE;
        rProductDosingValveLift_pct := 0.0;
        (* Clearing requires safety loop healthy, critical alarms cleared, and Clear cmd *)
        IF bCmdClear AND bSafetyCircuitArmed AND bSafetyCircuitHealthy AND (NOT bCriticalAlarmActive) THEN
            nPackMLStateCurrent := 17; (* CLEARING *)
        END_IF;

    10: (* -------------------- STATE 10: HELD -------------------- *)
        sPackMLStateNameCurrent := 'HELD';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 20.0; (* Standby low thermal maintain *)
        rIsolatorFanVFD_pct := 75.0;
        rProductDosingValveLift_pct := 0.0;
        IF bCmdUnhold THEN
            nPackMLStateCurrent := 11; (* UNHOLDING *)
        ELSIF bCmdStop THEN
            nPackMLStateCurrent := 7; (* STOPPING *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    11: (* -------------------- STATE 11: UNHOLDING -------------------- *)
        sPackMLStateNameCurrent := 'UNHOLDING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Re-establish process temperatures and speeds *)
        bMainTurretDriveEnable := TRUE;
        rInfraredLampPower_pct := 60.0;
        rIsolatorFanVFD_pct := 82.0;
        IF (rVotedPreformTemp_degC >= (rSpPreformTemp_degC - rSpPreformTempTol_degC)) OR (tStateDwellTimer_s >= 5.0) THEN
            nPackMLStateCurrent := 6; (* EXECUTE *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    12: (* -------------------- STATE 12: SUSPENDING -------------------- *)
        sPackMLStateNameCurrent := 'SUSPENDING';
        bUnitExecuting := FALSE;
        bUnitSuspended := TRUE;
        bUnitFaulted := FALSE;
        (* Gentle Deceleration into Line Starvation/Backlog Pause *)
        rMainTurretSpeed_rpm := MAX(0.0, rMainTurretSpeed_rpm - 5.0 * (rScanTime_ms / 1000.0));
        rInfraredLampPower_pct := MAX(25.0, rInfraredLampPower_pct - 10.0 * (rScanTime_ms / 1000.0));
        rProductDosingValveLift_pct := 0.0;
        IF (rMainTurretSpeed_rpm <= 0.1) OR (tStateDwellTimer_s >= 2.5) THEN
            rMainTurretSpeed_rpm := 0.0;
            bMainTurretDriveEnable := FALSE;
            nPackMLStateCurrent := 4; (* SUSPENDED *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    13: (* -------------------- STATE 13: UNSUSPENDING -------------------- *)
        sPackMLStateNameCurrent := 'UNSUSPENDING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Acceleration back up to production speed *)
        bMainTurretDriveEnable := TRUE;
        rInfraredLampPower_pct := 65.0;
        rMainTurretSpeed_rpm := MIN((rSpLineSpeed_bph / 60.0) / 24.0, rMainTurretSpeed_rpm + 5.0 * (rScanTime_ms / 1000.0));
        IF (rMainTurretSpeed_rpm >= ((rSpLineSpeed_bph / 60.0) / 24.0) * 0.90) OR (tStateDwellTimer_s >= 3.0) THEN
            nPackMLStateCurrent := 6; (* EXECUTE *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    14: (* -------------------- STATE 14: RESETTING -------------------- *)
        sPackMLStateNameCurrent := 'RESETTING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        bMainTurretDriveEnable := TRUE;
        rMainTurretSpeed_rpm := 2.5; (* Slow alignment crawl *)
        bCmdExhaustVentValve := FALSE;
        rIsolatorFanVFD_pct := 70.0;
        rProductDosingValveLift_pct := 0.0;
        IF tStateDwellTimer_s >= 4.0 THEN
            rMainTurretSpeed_rpm := 0.0;
            bMainTurretDriveEnable := FALSE;
            nPackMLStateCurrent := 3; (* IDLE *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    15: (* -------------------- STATE 15: COMPLETING -------------------- *)
        sPackMLStateNameCurrent := 'COMPLETING';
        bUnitExecuting := TRUE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Purge active bottles through blow, fill, cap sections without feeding new preforms *)
        rMainTurretSpeed_rpm := 18.0; (* Moderate speed runout *)
        rInfraredLampPower_pct := 0.0; (* Shut off heating *)
        IF tStateDwellTimer_s >= 8.0 THEN
            rMainTurretSpeed_rpm := 0.0;
            bMainTurretDriveEnable := FALSE;
            nPackMLStateCurrent := 16; (* COMPLETE *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    16: (* -------------------- STATE 16: COMPLETE -------------------- *)
        sPackMLStateNameCurrent := 'COMPLETE';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 0.0;
        rProductDosingValveLift_pct := 0.0;
        IF bCmdReset THEN
            nPackMLStateCurrent := 14; (* RESETTING *)
        ELSIF bCmdStop THEN
            nPackMLStateCurrent := 1; (* STOPPED *)
        ELSIF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    17: (* -------------------- STATE 17: CLEARING -------------------- *)
        sPackMLStateNameCurrent := 'CLEARING';
        bUnitExecuting := FALSE;
        bUnitSuspended := FALSE;
        bUnitFaulted := FALSE;
        (* Reset internal fault counters and verify safety envelope *)
        bMainTurretDriveEnable := FALSE;
        rMainTurretSpeed_rpm := 0.0;
        rInfraredLampPower_pct := 0.0;
        bCmdExhaustVentValve := FALSE;
        IF tStateDwellTimer_s >= 2.0 THEN
            nPackMLStateCurrent := 1; (* STOPPED *)
        END_IF;
        IF bCmdAbort THEN
            nPackMLStateCurrent := 8; (* ABORTING *)
        END_IF;

    ELSE
        (* Default Fallback Trap *)
        nPackMLStateCurrent := 1; (* STOPPED *)
        sPackMLStateNameCurrent := 'STOPPED';
END_CASE;

(* ======================================================================================================================== *)
(* 5.2 AUTOMATED VAPORIZED HYDROGEN PEROXIDE (VHP) BIO-DECONTAMINATION SUB-SEQUENCE                                          *)
(* Evaluates 4-stage surface sterilization: 1: Conditioning, 2: Gassing, 3: Sterilization Dwell, 4: Aeration Flush          *)
(* ======================================================================================================================== *)
IF (iCmdUnitMode = 5 (* VHP_Sterilize *)) OR bCmdVHPBioDeconStart THEN
    IF bCmdVHPBioDeconAbort OR (NOT bSafetyCircuitArmed) THEN
        nVHPPhaseCurrent := 4; (* Fast-forward to Aeration exhaust *)
    END_IF;
    
    CASE nVHPPhaseCurrent OF
        0: (* VHP Idle *)
            IF bCmdVHPBioDeconStart THEN
                nVHPPhaseCurrent := 1; (* Initiate Conditioning *)
                tVHPPhaseTimer_s := 0.0;
                rCumulativeFo_min := 0.0;
            END_IF;

        1: (* Stage 1: Conditioning & Dehumidification *)
            (* Circulate clean dry air until isolator relative humidity < 30% and chamber temperature stabilizes ~32 deg C *)
            tVHPPhaseTimer_s := tVHPPhaseTimer_s + (rScanTime_ms / 1000.0);
            rIsolatorFanVFD_pct := 60.0;
            IF tVHPPhaseTimer_s >= 180.0 THEN (* 3 minutes conditioning *)
                nVHPPhaseCurrent := 2; (* Advance to Gassing *)
                tVHPPhaseTimer_s := 0.0;
            END_IF;

        2: (* Stage 2: Gassing / Injection *)
            (* Evaporate 35% liquid H2O2 into vapor and inject into laminar airflow plenum *)
            tVHPPhaseTimer_s := tVHPPhaseTimer_s + (rScanTime_ms / 1000.0);
            rIsolatorFanVFD_pct := 50.0;
            (* Integrate vapor concentration *)
            IF tVHPPhaseTimer_s >= 240.0 THEN (* 4 minutes gassing to achieve setpoint *)
                nVHPPhaseCurrent := 3; (* Advance to Sterilization Hold *)
                tVHPPhaseTimer_s := 0.0;
            END_IF;

        3: (* Stage 3: Bio-Decontamination Sterilization Hold (1,200 s target) *)
            (* Maintain gaseous H2O2 concentration >= 950 ppm across isolator enclosure *)
            tVHPPhaseTimer_s := tVHPPhaseTimer_s + (rScanTime_ms / 1000.0);
            rIsolatorFanVFD_pct := 45.0;
            (* Lethality Fo accumulation: rate = 1.0 min/min when above setpoint *)
            rCumulativeFo_min := rCumulativeFo_min + (rScanTime_ms / 60000.0);
            IF (tVHPPhaseTimer_s >= rSpVHPHoldTime_s) AND (rCumulativeFo_min >= 20.0) THEN
                nVHPPhaseCurrent := 4; (* Sterilization complete -> Start Aeration *)
                tVHPPhaseTimer_s := 0.0;
            END_IF;

        4: (* Stage 4: Aeration & Catalytic Decomposition *)
            (* Flush isolator with 100% fresh HEPA filtered air, routing exhaust through MnO2 catalytic converters *)
            tVHPPhaseTimer_s := tVHPPhaseTimer_s + (rScanTime_ms / 1000.0);
            rIsolatorFanVFD_pct := 100.0; (* Maximum purge airflow *)
            IF (rVHPCapResidual_ppm <= rSpVHPAerationLimit_ppm) AND (tVHPPhaseTimer_s >= 600.0) THEN
                nVHPPhaseCurrent := 0; (* Cycle complete, ready for production *)
                bSterileBarrierIntact := TRUE;
            END_IF;
    END_CASE;
ELSE
    nVHPPhaseCurrent := 0;
END_IF;


(* ======================================================================================================================== *)
(* PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE ESCALATION              *)
(* ======================================================================================================================== *)
(* Implements 24 industrial alarms across Priority 1 (Emergency/Critical), Priority 2 (Warning), and Priority 3 (Advisory):*)
(* Each alarm includes:                                                                                                     *)
(*   1. Directional threshold comparison (HH, H, L, LL) with deadband hysteresis to prevent chatter                         *)
(*   2. Deterministic on-delay debounce integration over cycle scan time Ts                                                 *)
(*   3. Persistent fault latching and unacknowledged operator notification                                                  *)
(*   4. Historical activation trip counting                                                                                 *)
(*   5. Bit-packing into 32-bit registers dwActiveAlarms_01 and dwActiveAlarms_02                                           *)
(*   6. Dynamic alarm priority escalation to bCriticalAlarmActive and bWarningAlarmActive                                   *)
(* ======================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 01: [P2Blow_HH] - P2 Final Blow Pressure High-High Critical Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 20.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 42.00 bar, Reset < 41.20 bar *)
IF (rVotedP2BlowPress_bar >= 42.0000) THEN
    rAlarm_01_DebounceTimer_ms := rAlarm_01_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_01_DebounceTimer_ms >= 20.0 THEN
        IF NOT bAlarm_01_TripLatched THEN
            bAlarm_01_TripLatched := TRUE;
            bAlarm_01_Unack := TRUE;
            nAlarm_01_TripCounter := nAlarm_01_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedP2BlowPress_bar < 41.2000) THEN
    rAlarm_01_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_01_Unack THEN
        bAlarm_01_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [41.20 .. 42.00] - retain current state *)
    rAlarm_01_DebounceTimer_ms := rAlarm_01_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_01_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 02: [P2Blow_LL] - P2 Final Blow Pressure Low-Low Critical Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 30.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 34.00 bar, Reset > 34.80 bar *)
IF (rVotedP2BlowPress_bar <= 34.0000) THEN
    rAlarm_02_DebounceTimer_ms := rAlarm_02_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_02_DebounceTimer_ms >= 30.0 THEN
        IF NOT bAlarm_02_TripLatched THEN
            bAlarm_02_TripLatched := TRUE;
            bAlarm_02_Unack := TRUE;
            nAlarm_02_TripCounter := nAlarm_02_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedP2BlowPress_bar > 34.8000) THEN
    rAlarm_02_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_02_Unack THEN
        bAlarm_02_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [34.00 .. 34.80] - retain current state *)
    rAlarm_02_DebounceTimer_ms := rAlarm_02_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_02_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 03: [P2Blow_H] - P2 Final Blow Pressure High Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 50.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 40.20 bar, Reset < 39.60 bar *)
IF (rVotedP2BlowPress_bar >= 40.2000) THEN
    rAlarm_03_DebounceTimer_ms := rAlarm_03_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_03_DebounceTimer_ms >= 50.0 THEN
        IF NOT bAlarm_03_TripLatched THEN
            bAlarm_03_TripLatched := TRUE;
            bAlarm_03_Unack := TRUE;
            nAlarm_03_TripCounter := nAlarm_03_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedP2BlowPress_bar < 39.6000) THEN
    rAlarm_03_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_03_Unack THEN
        bAlarm_03_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [39.60 .. 40.20] - retain current state *)
    rAlarm_03_DebounceTimer_ms := rAlarm_03_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_03_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 04: [P2Blow_L] - P2 Final Blow Pressure Low Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 50.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 36.80 bar, Reset > 37.40 bar *)
IF (rVotedP2BlowPress_bar <= 36.8000) THEN
    rAlarm_04_DebounceTimer_ms := rAlarm_04_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_04_DebounceTimer_ms >= 50.0 THEN
        IF NOT bAlarm_04_TripLatched THEN
            bAlarm_04_TripLatched := TRUE;
            bAlarm_04_Unack := TRUE;
            nAlarm_04_TripCounter := nAlarm_04_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedP2BlowPress_bar > 37.4000) THEN
    rAlarm_04_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_04_Unack THEN
        bAlarm_04_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [36.80 .. 37.40] - retain current state *)
    rAlarm_04_DebounceTimer_ms := rAlarm_04_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_04_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 05: [IsolatorPress_LL] - Sterile Isolator Barrier Overpressure Low-Low Aseptic Breach Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 25.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 30.00 Pa, Reset > 36.00 Pa *)
IF (rVotedIsolatorPress_Pa <= 30.0000) THEN
    rAlarm_05_DebounceTimer_ms := rAlarm_05_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_05_DebounceTimer_ms >= 25.0 THEN
        IF NOT bAlarm_05_TripLatched THEN
            bAlarm_05_TripLatched := TRUE;
            bAlarm_05_Unack := TRUE;
            nAlarm_05_TripCounter := nAlarm_05_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedIsolatorPress_Pa > 36.0000) THEN
    rAlarm_05_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_05_Unack THEN
        bAlarm_05_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [30.00 .. 36.00] - retain current state *)
    rAlarm_05_DebounceTimer_ms := rAlarm_05_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_05_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 06: [IsolatorPress_L] - Sterile Isolator Barrier Overpressure Low Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 80.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 42.00 Pa, Reset > 44.50 Pa *)
IF (rVotedIsolatorPress_Pa <= 42.0000) THEN
    rAlarm_06_DebounceTimer_ms := rAlarm_06_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_06_DebounceTimer_ms >= 80.0 THEN
        IF NOT bAlarm_06_TripLatched THEN
            bAlarm_06_TripLatched := TRUE;
            bAlarm_06_Unack := TRUE;
            nAlarm_06_TripCounter := nAlarm_06_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedIsolatorPress_Pa > 44.5000) THEN
    rAlarm_06_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_06_Unack THEN
        bAlarm_06_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [42.00 .. 44.50] - retain current state *)
    rAlarm_06_DebounceTimer_ms := rAlarm_06_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_06_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 07: [PreformTemp_HH] - Infrared Preform Heating Temperature High-High Degradation Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 30.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 125.00 deg C, Reset < 122.00 deg C *)
IF (rVotedPreformTemp_degC >= 125.0000) THEN
    rAlarm_07_DebounceTimer_ms := rAlarm_07_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_07_DebounceTimer_ms >= 30.0 THEN
        IF NOT bAlarm_07_TripLatched THEN
            bAlarm_07_TripLatched := TRUE;
            bAlarm_07_Unack := TRUE;
            nAlarm_07_TripCounter := nAlarm_07_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedPreformTemp_degC < 122.0000) THEN
    rAlarm_07_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_07_Unack THEN
        bAlarm_07_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [122.00 .. 125.00] - retain current state *)
    rAlarm_07_DebounceTimer_ms := rAlarm_07_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_07_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 08: [PreformTemp_LL] - Infrared Preform Heating Temperature Low-Low Crystallization Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 30.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 100.00 deg C, Reset > 103.50 deg C *)
IF (rVotedPreformTemp_degC <= 100.0000) THEN
    rAlarm_08_DebounceTimer_ms := rAlarm_08_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_08_DebounceTimer_ms >= 30.0 THEN
        IF NOT bAlarm_08_TripLatched THEN
            bAlarm_08_TripLatched := TRUE;
            bAlarm_08_Unack := TRUE;
            nAlarm_08_TripCounter := nAlarm_08_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedPreformTemp_degC > 103.5000) THEN
    rAlarm_08_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_08_Unack THEN
        bAlarm_08_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [100.00 .. 103.50] - retain current state *)
    rAlarm_08_DebounceTimer_ms := rAlarm_08_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_08_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 09: [PreformTemp_H] - Infrared Preform Heating Temperature High Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 60.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 120.00 deg C, Reset < 117.50 deg C *)
IF (rVotedPreformTemp_degC >= 120.0000) THEN
    rAlarm_09_DebounceTimer_ms := rAlarm_09_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_09_DebounceTimer_ms >= 60.0 THEN
        IF NOT bAlarm_09_TripLatched THEN
            bAlarm_09_TripLatched := TRUE;
            bAlarm_09_Unack := TRUE;
            nAlarm_09_TripCounter := nAlarm_09_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedPreformTemp_degC < 117.5000) THEN
    rAlarm_09_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_09_Unack THEN
        bAlarm_09_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [117.50 .. 120.00] - retain current state *)
    rAlarm_09_DebounceTimer_ms := rAlarm_09_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_09_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 10: [PreformTemp_L] - Infrared Preform Heating Temperature Low Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 60.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 108.00 deg C, Reset > 110.50 deg C *)
IF (rVotedPreformTemp_degC <= 108.0000) THEN
    rAlarm_10_DebounceTimer_ms := rAlarm_10_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_10_DebounceTimer_ms >= 60.0 THEN
        IF NOT bAlarm_10_TripLatched THEN
            bAlarm_10_TripLatched := TRUE;
            bAlarm_10_Unack := TRUE;
            nAlarm_10_TripCounter := nAlarm_10_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedPreformTemp_degC > 110.5000) THEN
    rAlarm_10_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_10_Unack THEN
        bAlarm_10_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [108.00 .. 110.50] - retain current state *)
    rAlarm_10_DebounceTimer_ms := rAlarm_10_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_10_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 11: [ProductPress_HH] - Sanitary Dosing Product Manifold Pressure High-High Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 25.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 3.20 bar, Reset < 3.00 bar *)
IF (rVotedProductPress_bar >= 3.2000) THEN
    rAlarm_11_DebounceTimer_ms := rAlarm_11_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_11_DebounceTimer_ms >= 25.0 THEN
        IF NOT bAlarm_11_TripLatched THEN
            bAlarm_11_TripLatched := TRUE;
            bAlarm_11_Unack := TRUE;
            nAlarm_11_TripCounter := nAlarm_11_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedProductPress_bar < 3.0000) THEN
    rAlarm_11_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_11_Unack THEN
        bAlarm_11_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [3.00 .. 3.20] - retain current state *)
    rAlarm_11_DebounceTimer_ms := rAlarm_11_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_11_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 12: [ProductPress_LL] - Sanitary Dosing Product Manifold Pressure Low-Low Cavitation Trip *)
(* Priority: 1 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 25.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 1.60 bar, Reset > 1.85 bar *)
IF (rVotedProductPress_bar <= 1.6000) THEN
    rAlarm_12_DebounceTimer_ms := rAlarm_12_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_12_DebounceTimer_ms >= 25.0 THEN
        IF NOT bAlarm_12_TripLatched THEN
            bAlarm_12_TripLatched := TRUE;
            bAlarm_12_Unack := TRUE;
            nAlarm_12_TripCounter := nAlarm_12_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedProductPress_bar > 1.8500) THEN
    rAlarm_12_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_12_Unack THEN
        bAlarm_12_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [1.60 .. 1.85] - retain current state *)
    rAlarm_12_DebounceTimer_ms := rAlarm_12_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_12_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 13: [ProductPress_H] - Sanitary Dosing Product Manifold Pressure High Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 50.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 2.80 bar, Reset < 2.65 bar *)
IF (rVotedProductPress_bar >= 2.8000) THEN
    rAlarm_13_DebounceTimer_ms := rAlarm_13_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_13_DebounceTimer_ms >= 50.0 THEN
        IF NOT bAlarm_13_TripLatched THEN
            bAlarm_13_TripLatched := TRUE;
            bAlarm_13_Unack := TRUE;
            nAlarm_13_TripCounter := nAlarm_13_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedProductPress_bar < 2.6500) THEN
    rAlarm_13_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_13_Unack THEN
        bAlarm_13_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [2.65 .. 2.80] - retain current state *)
    rAlarm_13_DebounceTimer_ms := rAlarm_13_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_13_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 14: [ProductPress_L] - Sanitary Dosing Product Manifold Pressure Low Warning *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 50.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 2.00 bar, Reset > 2.15 bar *)
IF (rVotedProductPress_bar <= 2.0000) THEN
    rAlarm_14_DebounceTimer_ms := rAlarm_14_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_14_DebounceTimer_ms >= 50.0 THEN
        IF NOT bAlarm_14_TripLatched THEN
            bAlarm_14_TripLatched := TRUE;
            bAlarm_14_Unack := TRUE;
            nAlarm_14_TripCounter := nAlarm_14_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rVotedProductPress_bar > 2.1500) THEN
    rAlarm_14_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_14_Unack THEN
        bAlarm_14_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [2.00 .. 2.15] - retain current state *)
    rAlarm_14_DebounceTimer_ms := rAlarm_14_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_14_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 15: [AirRecovPress_L] - Dynamic Air Recovery System Receiver Tank Pressure Low Advisory *)
(* Priority: 3 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 150.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 12.00 bar, Reset > 13.20 bar *)
IF (rAirRecoveryTankPress_bar <= 12.0000) THEN
    rAlarm_15_DebounceTimer_ms := rAlarm_15_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_15_DebounceTimer_ms >= 150.0 THEN
        IF NOT bAlarm_15_TripLatched THEN
            bAlarm_15_TripLatched := TRUE;
            bAlarm_15_Unack := TRUE;
            nAlarm_15_TripCounter := nAlarm_15_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rAirRecoveryTankPress_bar > 13.2000) THEN
    rAlarm_15_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_15_Unack THEN
        bAlarm_15_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [12.00 .. 13.20] - retain current state *)
    rAlarm_15_DebounceTimer_ms := rAlarm_15_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_15_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 16: [HEPAFilter_H] - Cleanroom HEPA H14 Filter High Differential Pressure Loading Warning *)
(* Priority: 3 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 500.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 250.00 Pa, Reset < 230.00 Pa *)
IF (rHEPAFilterDP_Pa >= 250.0000) THEN
    rAlarm_16_DebounceTimer_ms := rAlarm_16_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_16_DebounceTimer_ms >= 500.0 THEN
        IF NOT bAlarm_16_TripLatched THEN
            bAlarm_16_TripLatched := TRUE;
            bAlarm_16_Unack := TRUE;
            nAlarm_16_TripCounter := nAlarm_16_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rHEPAFilterDP_Pa < 230.0000) THEN
    rAlarm_16_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_16_Unack THEN
        bAlarm_16_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [230.00 .. 250.00] - retain current state *)
    rAlarm_16_DebounceTimer_ms := rAlarm_16_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_16_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 17: [TMR_P2_Fault] - TMR Triad 1 (P2 Blow Press) Sensor Discrepancy / Channel Hardware Fault *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 15.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Boolean Event Evaluation *)
IF (bTMR_P2BlowPress_Degraded OR bTMR_P2BlowPress_Tripped) THEN
    rAlarm_17_DebounceTimer_ms := rAlarm_17_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_17_DebounceTimer_ms >= 15.0 THEN
        IF NOT bAlarm_17_TripLatched THEN
            bAlarm_17_TripLatched := TRUE;
            bAlarm_17_Unack := TRUE;
            nAlarm_17_TripCounter := nAlarm_17_TripCounter + 1;
        END_IF;
    END_IF;
ELSE
    rAlarm_17_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_17_Unack THEN
        bAlarm_17_TripLatched := FALSE;
    END_IF;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_17_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 18: [TMR_Iso_Fault] - TMR Triad 2 (Isolator Press) Sensor Discrepancy / Channel Hardware Fault *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 15.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Boolean Event Evaluation *)
IF (bTMR_IsolatorPress_Degraded OR bTMR_IsolatorPress_Tripped) THEN
    rAlarm_18_DebounceTimer_ms := rAlarm_18_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_18_DebounceTimer_ms >= 15.0 THEN
        IF NOT bAlarm_18_TripLatched THEN
            bAlarm_18_TripLatched := TRUE;
            bAlarm_18_Unack := TRUE;
            nAlarm_18_TripCounter := nAlarm_18_TripCounter + 1;
        END_IF;
    END_IF;
ELSE
    rAlarm_18_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_18_Unack THEN
        bAlarm_18_TripLatched := FALSE;
    END_IF;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_18_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 19: [TMR_Temp_Fault] - TMR Triad 3 (Preform Temp) Sensor Discrepancy / Channel Hardware Fault *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 15.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Boolean Event Evaluation *)
IF (bTMR_PreformTemp_Degraded OR bTMR_PreformTemp_Tripped) THEN
    rAlarm_19_DebounceTimer_ms := rAlarm_19_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_19_DebounceTimer_ms >= 15.0 THEN
        IF NOT bAlarm_19_TripLatched THEN
            bAlarm_19_TripLatched := TRUE;
            bAlarm_19_Unack := TRUE;
            nAlarm_19_TripCounter := nAlarm_19_TripCounter + 1;
        END_IF;
    END_IF;
ELSE
    rAlarm_19_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_19_Unack THEN
        bAlarm_19_TripLatched := FALSE;
    END_IF;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_19_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 20: [TMR_Prod_Fault] - TMR Triad 4 (Product Press) Sensor Discrepancy / Channel Hardware Fault *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 15.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Boolean Event Evaluation *)
IF (bTMR_ProductPress_Degraded OR bTMR_ProductPress_Tripped) THEN
    rAlarm_20_DebounceTimer_ms := rAlarm_20_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_20_DebounceTimer_ms >= 15.0 THEN
        IF NOT bAlarm_20_TripLatched THEN
            bAlarm_20_TripLatched := TRUE;
            bAlarm_20_Unack := TRUE;
            nAlarm_20_TripCounter := nAlarm_20_TripCounter + 1;
        END_IF;
    END_IF;
ELSE
    rAlarm_20_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_20_Unack THEN
        bAlarm_20_TripLatched := FALSE;
    END_IF;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_20_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 21: [CapperHighTorque] - Rotary Capper Stripped Thread / Excessive Application Torque Alert *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 20.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Boolean Event Evaluation *)
IF (bRejectCappedBottle) THEN
    rAlarm_21_DebounceTimer_ms := rAlarm_21_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_21_DebounceTimer_ms >= 20.0 THEN
        IF NOT bAlarm_21_TripLatched THEN
            bAlarm_21_TripLatched := TRUE;
            bAlarm_21_Unack := TRUE;
            nAlarm_21_TripCounter := nAlarm_21_TripCounter + 1;
        END_IF;
    END_IF;
ELSE
    rAlarm_21_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_21_Unack THEN
        bAlarm_21_TripLatched := FALSE;
    END_IF;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_21_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 22: [CapperLooseCap] - Rotary Capper Under-Torqued / Hermetic Seal Integrity Failure Alert *)
(* Priority: 2 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 20.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Boolean Event Evaluation *)
IF (bRejectCappedBottle) THEN
    rAlarm_22_DebounceTimer_ms := rAlarm_22_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_22_DebounceTimer_ms >= 20.0 THEN
        IF NOT bAlarm_22_TripLatched THEN
            bAlarm_22_TripLatched := TRUE;
            bAlarm_22_Unack := TRUE;
            nAlarm_22_TripCounter := nAlarm_22_TripCounter + 1;
        END_IF;
    END_IF;
ELSE
    rAlarm_22_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_22_Unack THEN
        bAlarm_22_TripLatched := FALSE;
    END_IF;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_22_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 23: [InfeedStarve_L] - Preform Infeed Singulation Gravity Track Starvation Advisory *)
(* Priority: 3 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 200.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low-Going Threshold Evaluation: Trip <= 20.00 %, Reset > 45.00 % *)
IF (rInfeedBottlePresence_Pct <= 20.0000) THEN
    rAlarm_23_DebounceTimer_ms := rAlarm_23_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_23_DebounceTimer_ms >= 200.0 THEN
        IF NOT bAlarm_23_TripLatched THEN
            bAlarm_23_TripLatched := TRUE;
            bAlarm_23_Unack := TRUE;
            nAlarm_23_TripCounter := nAlarm_23_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rInfeedBottlePresence_Pct > 45.0000) THEN
    rAlarm_23_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_23_Unack THEN
        bAlarm_23_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [20.00 .. 45.00] - retain current state *)
    rAlarm_23_DebounceTimer_ms := rAlarm_23_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_23_Unack := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM 24: [OutfeedBacklog_H] - Finished Bottle Outfeed Discharge Conveyor Backlog Jam Advisory *)
(* Priority: 3 (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: 200.0 ms *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-Going Threshold Evaluation: Trip >= 80.00 %, Reset < 50.00 % *)
IF (rOutfeedBottleBacklog_Pct >= 80.0000) THEN
    rAlarm_24_DebounceTimer_ms := rAlarm_24_DebounceTimer_ms + rScanTime_ms;
    IF rAlarm_24_DebounceTimer_ms >= 200.0 THEN
        IF NOT bAlarm_24_TripLatched THEN
            bAlarm_24_TripLatched := TRUE;
            bAlarm_24_Unack := TRUE;
            nAlarm_24_TripCounter := nAlarm_24_TripCounter + 1;
        END_IF;
    END_IF;
ELSIF (rOutfeedBottleBacklog_Pct < 50.0000) THEN
    rAlarm_24_DebounceTimer_ms := 0.0;
    IF NOT bAlarm_24_Unack THEN
        bAlarm_24_TripLatched := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band [50.00 .. 80.00] - retain current state *)
    rAlarm_24_DebounceTimer_ms := rAlarm_24_DebounceTimer_ms;
END_IF;
(* Operator Acknowledge Handling *)
IF bCmdAlarmAckAll THEN
    bAlarm_24_Unack := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* 6.2 BIT-PACKING INTO 32-BIT INDUSTRIAL ALARM REGISTERS (dwActiveAlarms_01 & dwActiveAlarms_02)                           *)
(* ======================================================================================================================== *)
dwActiveAlarms_01 := 16#00000000;
IF bAlarm_01_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000001; (* Bit 00 *)
END_IF;
IF bAlarm_02_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000002; (* Bit 01 *)
END_IF;
IF bAlarm_03_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000004; (* Bit 02 *)
END_IF;
IF bAlarm_04_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000008; (* Bit 03 *)
END_IF;
IF bAlarm_05_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000010; (* Bit 04 *)
END_IF;
IF bAlarm_06_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000020; (* Bit 05 *)
END_IF;
IF bAlarm_07_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000040; (* Bit 06 *)
END_IF;
IF bAlarm_08_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000080; (* Bit 07 *)
END_IF;
IF bAlarm_09_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000100; (* Bit 08 *)
END_IF;
IF bAlarm_10_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000200; (* Bit 09 *)
END_IF;
IF bAlarm_11_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000400; (* Bit 10 *)
END_IF;
IF bAlarm_12_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00000800; (* Bit 11 *)
END_IF;
IF bAlarm_13_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00001000; (* Bit 12 *)
END_IF;
IF bAlarm_14_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00002000; (* Bit 13 *)
END_IF;
IF bAlarm_15_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00004000; (* Bit 14 *)
END_IF;
IF bAlarm_16_TripLatched THEN
    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#00008000; (* Bit 15 *)
END_IF;

dwActiveAlarms_02 := 16#00000000;
IF bAlarm_17_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000001; (* Bit 00 *)
END_IF;
IF bAlarm_18_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000002; (* Bit 01 *)
END_IF;
IF bAlarm_19_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000004; (* Bit 02 *)
END_IF;
IF bAlarm_20_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000008; (* Bit 03 *)
END_IF;
IF bAlarm_21_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000010; (* Bit 04 *)
END_IF;
IF bAlarm_22_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000020; (* Bit 05 *)
END_IF;
IF bAlarm_23_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000040; (* Bit 06 *)
END_IF;
IF bAlarm_24_TripLatched THEN
    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#00000080; (* Bit 07 *)
END_IF;

(* ======================================================================================================================== *)
(* 6.3 MASTER ALARM PRIORITY ESCALATION & TRIP EVALUATION                                                                   *)
(* Priority 1 Alarms: 01, 02, 05, 07, 08, 11, 12                                                                            *)
(* Priority 2 Alarms: 03, 04, 06, 09, 10, 13, 14, 17, 18, 19, 20, 21, 22                                                    *)
(* ======================================================================================================================== *)
IF bAlarm_01_TripLatched OR bAlarm_02_TripLatched OR bAlarm_05_TripLatched OR bAlarm_07_TripLatched OR bAlarm_08_TripLatched OR bAlarm_11_TripLatched OR bAlarm_12_TripLatched THEN
    bCriticalAlarmActive := TRUE;
ELSE
    bCriticalAlarmActive := FALSE;
END_IF;

IF bAlarm_03_TripLatched OR bAlarm_04_TripLatched OR bAlarm_06_TripLatched OR bAlarm_09_TripLatched OR bAlarm_10_TripLatched OR bAlarm_13_TripLatched OR bAlarm_14_TripLatched OR bAlarm_17_TripLatched OR bAlarm_18_TripLatched OR bAlarm_19_TripLatched OR bAlarm_20_TripLatched OR bAlarm_21_TripLatched OR bAlarm_22_TripLatched THEN
    bWarningAlarmActive := TRUE;
ELSE
    bWarningAlarmActive := FALSE;
END_IF;


(* ======================================================================================================================== *)
(* PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL INTERLOCKS                    *)
(* ======================================================================================================================== *)
(* Supervised Safety Instrumented Functions (SIFs):                                                                        *)
(*   SIF 1: Master Emergency Stop Dual-Channel Circuit (bSafetyEStop_ChA / bSafetyEStop_ChB)                              *)
(*   SIF 2: Sterile Isolator Enclosure Safety Gate Interlocks (bSafetyGate_ChA / bSafetyGate_ChB)                           *)
(*   SIF 3: Preform Infeed Tunnel Safety Light Curtain OSSD (bSafetyCurtainInfeed_OSSD1 / bSafetyCurtainInfeed_OSSD2)      *)
(*   SIF 4: Finished Bottle Discharge Safety Light Curtain OSSD (bSafetyCurtainOutfeed_OSSD1 / bSafetyCurtainOutfeed_OSSD2)*)
(*   SIF 5: 40-bar High-Pressure Pneumatic Safety Dump Valve Spool Feedback (bSafetyDumpValveFb_ChA / bSafetyDumpValveFb_ChB)*)
(* Diagnostics: Maximum 50.0 ms cross-channel discrepancy window, anti-tie-down rising-edge reset qualification,           *)
(* fail-safe fault latching, and 32-bit bit-packed diagnostics into dwSafetyStatusWord.                                    *)
(* ======================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 1: DUAL-CHANNEL EMERGENCY STOP PUSHBUTTON MONITORING (Cat 4 PL e) *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bSafetyEStop_ChA <> bSafetyEStop_ChB) THEN
    rSafetyEStopDiscrepancy_ms := rSafetyEStopDiscrepancy_ms + rScanTime_ms;
ELSE
    rSafetyEStopDiscrepancy_ms := 0.0;
END_IF;

IF (rSafetyEStopDiscrepancy_ms > 50.0) THEN
    (* Persistent channel discrepancy breach - latches circuit disarmed *)
    bSafetyCircuitArmed := FALSE;
END_IF;

IF (NOT bSafetyEStop_ChA) OR (NOT bSafetyEStop_ChB) THEN
    (* Immediate safety drop on de-energized contact *)
    bSafetyCircuitArmed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 2: DUAL-CHANNEL ISOLATOR ENCLOSURE ACCESS GATE MONITORING (Cat 4 PL e) *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bSafetyGate_ChA <> bSafetyGate_ChB) THEN
    rSafetyGateDiscrepancy_ms := rSafetyGateDiscrepancy_ms + rScanTime_ms;
ELSE
    rSafetyGateDiscrepancy_ms := 0.0;
END_IF;

IF (rSafetyGateDiscrepancy_ms > 50.0) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

IF (NOT bSafetyGate_ChA) OR (NOT bSafetyGate_ChB) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 3: INFEED PREFORM TUNNEL SAFETY LIGHT CURTAIN OSSD MONITORING (Cat 4 PL e) *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bSafetyCurtainInfeed_OSSD1 <> bSafetyCurtainInfeed_OSSD2) THEN
    rSafetyInfeedCurtainDisc_ms := rSafetyInfeedCurtainDisc_ms + rScanTime_ms;
ELSE
    rSafetyInfeedCurtainDisc_ms := 0.0;
END_IF;

IF (rSafetyInfeedCurtainDisc_ms > 30.0) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

IF (NOT bSafetyCurtainInfeed_OSSD1) OR (NOT bSafetyCurtainInfeed_OSSD2) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 4: DISCHARGE BOTTLE TUNNEL SAFETY LIGHT CURTAIN OSSD MONITORING (Cat 4 PL e) *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bSafetyCurtainOutfeed_OSSD1 <> bSafetyCurtainOutfeed_OSSD2) THEN
    rSafetyOutfeedCurtainDisc_ms := rSafetyOutfeedCurtainDisc_ms + rScanTime_ms;
ELSE
    rSafetyOutfeedCurtainDisc_ms := 0.0;
END_IF;

IF (rSafetyOutfeedCurtainDisc_ms > 30.0) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

IF (NOT bSafetyCurtainOutfeed_OSSD1) OR (NOT bSafetyCurtainOutfeed_OSSD2) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 5: 40-BAR HIGH-PRESSURE SAFETY DUMP VALVE SPOOL FEEDBACK SUPERVISION *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bSafetyDumpValveFb_ChA <> bSafetyDumpValveFb_ChB) THEN
    rSafetyDumpValveDisc_ms := rSafetyDumpValveDisc_ms + rScanTime_ms;
ELSE
    rSafetyDumpValveDisc_ms := 0.0;
END_IF;

IF (rSafetyDumpValveDisc_ms > 150.0) THEN
    bSafetyCircuitArmed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7.2 QUALIFIED ANTI-TIE-DOWN MANUAL RESET EVALUATION *)
(* Requires positive rising-edge on reset button with all safety devices healthy and zero discrepancies *)
(* ---------------------------------------------------------------------------------------------------- *)
bSafetyCircuitHealthy :=
    bSafetyEStop_ChA AND bSafetyEStop_ChB AND
    bSafetyGate_ChA AND bSafetyGate_ChB AND
    bSafetyCurtainInfeed_OSSD1 AND bSafetyCurtainInfeed_OSSD2 AND
    bSafetyCurtainOutfeed_OSSD1 AND bSafetyCurtainOutfeed_OSSD2 AND
    bSafetyDumpValveFb_ChA AND bSafetyDumpValveFb_ChB AND
    (rSafetyEStopDiscrepancy_ms = 0.0) AND
    (rSafetyGateDiscrepancy_ms = 0.0) AND
    (rSafetyInfeedCurtainDisc_ms = 0.0) AND
    (rSafetyOutfeedCurtainDisc_ms = 0.0) AND
    (rSafetyDumpValveDisc_ms = 0.0);

(* Rising Edge Detection on Manual Safety Reset Pushbutton *)
IF bSafetyResetButton AND (NOT bSafetyResetPrevScan) THEN
    IF bSafetyCircuitHealthy THEN
        bSafetyCircuitArmed := TRUE; (* Successfully arm Category 4 safety relays *)
    END_IF;
END_IF;
bSafetyResetPrevScan := bSafetyResetButton;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7.3 32-BIT BIT-PACKED SAFETY STATUS & DIAGNOSTICS REGISTER (dwSafetyStatusWord) *)
(* ---------------------------------------------------------------------------------------------------- *)
dwSafetyStatusWord := 16#00000000;
IF bSafetyEStop_ChA THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000001; END_IF; (* Bit 00: EStop ChA *)
IF bSafetyEStop_ChB THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000002; END_IF; (* Bit 01: EStop ChB *)
IF bSafetyGate_ChA THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000004; END_IF; (* Bit 02: Gate ChA *)
IF bSafetyGate_ChB THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000008; END_IF; (* Bit 03: Gate ChB *)
IF bSafetyCurtainInfeed_OSSD1 THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000010; END_IF; (* Bit 04: Infeed OSSD1 *)
IF bSafetyCurtainInfeed_OSSD2 THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000020; END_IF; (* Bit 05: Infeed OSSD2 *)
IF bSafetyCurtainOutfeed_OSSD1 THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000040; END_IF; (* Bit 06: Outfeed OSSD1 *)
IF bSafetyCurtainOutfeed_OSSD2 THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000080; END_IF; (* Bit 07: Outfeed OSSD2 *)
IF bSafetyDumpValveFb_ChA THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000100; END_IF; (* Bit 08: Dump Valve ChA *)
IF bSafetyDumpValveFb_ChB THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000200; END_IF; (* Bit 09: Dump Valve ChB *)
IF (rSafetyEStopDiscrepancy_ms > 0.0) THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000400; END_IF; (* Bit 10: EStop Disc *)
IF (rSafetyGateDiscrepancy_ms > 0.0) THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000800; END_IF; (* Bit 11: Gate Disc *)
IF (rSafetyInfeedCurtainDisc_ms > 0.0) THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00001000; END_IF; (* Bit 12: Infeed Disc *)
IF (rSafetyOutfeedCurtainDisc_ms > 0.0) THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00002000; END_IF; (* Bit 13: Outfeed Disc *)
IF (rSafetyDumpValveDisc_ms > 0.0) THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00004000; END_IF; (* Bit 14: Dump Disc *)
IF bSafetyCircuitHealthy THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00008000; END_IF; (* Bit 15: Loop Healthy *)
IF bSafetyCircuitArmed THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00010000; END_IF; (* Bit 16: System Armed *)
IF bSafetyResetButton THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00020000; END_IF; (* Bit 17: Reset PB Depressed *)


(* ======================================================================================================================== *)
(* PHASE 8: STATISTICAL PROCESS CONTROL (SPC), OEE METRICS & 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS             *)
(* ======================================================================================================================== *)
(* Evaluates 3 Critical Quality Attributes (CQAs) across rolling 50-bottle FIFO circular buffers:                           *)
(*   1. Net Dosing Liquid Fill Volume (Target: 500.0 mL, USL: 502.5 mL, LSL: 497.5 mL)                                     *)
(*   2. Capping Hermetic Application Torque (Target: 2.30 Nm, USL: 2.80 Nm, LSL: 1.80 Nm)                                   *)
(*   3. P2 High-Pressure Blow Molding Pressure (Target: 38.5 bar, USL: 40.5 bar, LSL: 36.5 bar)                            *)
(* Computes: Arithmetic sample mean mu, sample variance s^2, Newton-Raphson iterative square root standard deviation s,    *)
(* upper/lower capability indices (Cpu, Cpl), and critical process capability index Cpk.                                   *)
(* Integrates Overall Equipment Effectiveness (OEE = Availability * Performance * Quality) and packs diagnostic telemetry. *)
(* ======================================================================================================================== *)

(* 8.1 Circular FIFO Buffer Sample Injection upon Container Completion *)
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) AND bSystemClock1Hz THEN
    (* Store latest measured cavity, valve, and capper feedback *)
    aSPC_FillVolumeBuffer[nSPC_BufferPointer] := aValve_DosedVolume_mL[1];
    aSPC_CappingTorqueBuffer[nSPC_BufferPointer] := aCapper_ActualTorque_Nm[1];
    aSPC_P2BlowPressBuffer[nSPC_BufferPointer] := rVotedP2BlowPress_bar;
    
    (* Advance circular buffer pointer [1..50] *)
    nSPC_BufferPointer := nSPC_BufferPointer + 1;
    IF nSPC_BufferPointer > 50 THEN
        nSPC_BufferPointer := 1;
        bSPC_BufferFilled := TRUE;
    END_IF;
    IF NOT bSPC_BufferFilled THEN
        nSPC_PopulatedSamples := nSPC_PopulatedSamples + 1;
    ELSE
        nSPC_PopulatedSamples := 50;
    END_IF;
END_IF;

(* Manual Flush / Reset of SPC Quality Buffers *)
IF bCmdResetSPCBuffers THEN
    FOR i_idx := 1 TO 50 DO
        aSPC_FillVolumeBuffer[i_idx] := rSpFillVolume_mL;
        aSPC_CappingTorqueBuffer[i_idx] := rSpCapperTorqueTarget_Nm;
        aSPC_P2BlowPressBuffer[i_idx] := rSpP2FinalBlowPress_bar;
    END_FOR;
    nSPC_BufferPointer := 1;
    nSPC_PopulatedSamples := 50;
    bSPC_BufferFilled := TRUE;
END_IF;

(* ======================================================================================================================== *)
(* 8.2 CQA 1: ROLLING 50-BOTTLE FILL VOLUME STATISTICAL PROCESS CONTROL (SPC) [mL]                                         *)
(* Target: 500.0 mL, Lower Spec Limit (LSL): 497.5 mL, Upper Spec Limit (USL): 502.5 mL                                    *)
(* ======================================================================================================================== *)
rTempSum := 0.0;
FOR i_idx := 1 TO 50 DO
    rTempSum := rTempSum + aSPC_FillVolumeBuffer[i_idx];
END_FOR;
rMeanFillVolume_mL := rTempSum / 50.0;

(* Compute Sample Variance: s^2 = (1/(N-1)) * sum( (x_i - mu)^2 ) *)
rTempSumSquares := 0.0;
FOR i_idx := 1 TO 50 DO
    rTempDiff := aSPC_FillVolumeBuffer[i_idx] - rMeanFillVolume_mL;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
END_FOR;
rTempDiff := rTempSumSquares / 49.0; (* Variance s^2 *)

(* Deterministic 6-Iteration Newton-Raphson Iterative Square Root: sqrt(s^2) *)
IF rTempDiff > 0.00001 THEN
    rNewtonSqrt := rTempDiff * 0.5;
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 1 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 2 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 3 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 4 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 5 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 6 *)
    rStdDevFillVolume_mL := rNewtonSqrt;
ELSE
    rStdDevFillVolume_mL := 0.001;
END_IF;

(* Process Capability Indices Cpu, Cpl & Cpk *)
rTempSum := (502.5 - rMeanFillVolume_mL) / (3.0 * MAX(0.001, rStdDevFillVolume_mL)); (* Cpu *)
rTempSumSquares := (rMeanFillVolume_mL - 497.5) / (3.0 * MAX(0.001, rStdDevFillVolume_mL)); (* Cpl *)
rCpkFillVolume := MIN(rTempSum, rTempSumSquares);

(* ======================================================================================================================== *)
(* 8.3 CQA 2: ROLLING 50-BOTTLE CAPPING TORQUE STATISTICAL PROCESS CONTROL (SPC) [Nm]                                     *)
(* Target: 2.30 Nm, Lower Spec Limit (LSL): 1.80 Nm, Upper Spec Limit (USL): 2.80 Nm                                       *)
(* ======================================================================================================================== *)
rTempSum := 0.0;
FOR i_idx := 1 TO 50 DO
    rTempSum := rTempSum + aSPC_CappingTorqueBuffer[i_idx];
END_FOR;
rMeanCappingTorque_Nm := rTempSum / 50.0;

rTempSumSquares := 0.0;
FOR i_idx := 1 TO 50 DO
    rTempDiff := aSPC_CappingTorqueBuffer[i_idx] - rMeanCappingTorque_Nm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
END_FOR;
rTempDiff := rTempSumSquares / 49.0;

IF rTempDiff > 0.00001 THEN
    rNewtonSqrt := rTempDiff * 0.5;
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 1 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 2 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 3 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 4 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 5 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 6 *)
    rStdDevCappingTorque_Nm := rNewtonSqrt;
ELSE
    rStdDevCappingTorque_Nm := 0.001;
END_IF;

rTempSum := (2.80 - rMeanCappingTorque_Nm) / (3.0 * MAX(0.001, rStdDevCappingTorque_Nm)); (* Cpu *)
rTempSumSquares := (rMeanCappingTorque_Nm - 1.80) / (3.0 * MAX(0.001, rStdDevCappingTorque_Nm)); (* Cpl *)
rCpkCappingTorque := MIN(rTempSum, rTempSumSquares);

(* ======================================================================================================================== *)
(* 8.4 CQA 3: ROLLING 50-BOTTLE P2 BLOW PRESSURE STATISTICAL PROCESS CONTROL (SPC) [bar]                                  *)
(* Target: 38.5 bar, Lower Spec Limit (LSL): 36.5 bar, Upper Spec Limit (USL): 40.5 bar                                   *)
(* ======================================================================================================================== *)
rTempSum := 0.0;
FOR i_idx := 1 TO 50 DO
    rTempSum := rTempSum + aSPC_P2BlowPressBuffer[i_idx];
END_FOR;
rMeanP2BlowPress_bar := rTempSum / 50.0;

rTempSumSquares := 0.0;
FOR i_idx := 1 TO 50 DO
    rTempDiff := aSPC_P2BlowPressBuffer[i_idx] - rMeanP2BlowPress_bar;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
END_FOR;
rTempDiff := rTempSumSquares / 49.0;

IF rTempDiff > 0.00001 THEN
    rNewtonSqrt := rTempDiff * 0.5;
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 1 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 2 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 3 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 4 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 5 *)
    rNewtonSqrt := 0.5 * (rNewtonSqrt + (rTempDiff / rNewtonSqrt)); (* Iteration 6 *)
    rStdDevP2BlowPress_bar := rNewtonSqrt;
ELSE
    rStdDevP2BlowPress_bar := 0.001;
END_IF;

rTempSum := (40.5 - rMeanP2BlowPress_bar) / (3.0 * MAX(0.001, rStdDevP2BlowPress_bar)); (* Cpu *)
rTempSumSquares := (rMeanP2BlowPress_bar - 36.5) / (3.0 * MAX(0.001, rStdDevP2BlowPress_bar)); (* Cpl *)
rCpkP2BlowPress := MIN(rTempSum, rTempSumSquares);

(* ======================================================================================================================== *)
(* 8.5 OVERALL EQUIPMENT EFFECTIVENESS (OEE) CONTINUOUS FORMULATION                                                        *)
(* OEE = Availability * Performance * Quality                                                                              *)
(* ======================================================================================================================== *)
IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN
    rInstantLineSpeed_bph := rActualLineSpeed_bph;
    IF rSpLineSpeed_bph > 100.0 THEN
        rTempSum := MIN(1.0, rInstantLineSpeed_bph / rSpLineSpeed_bph); (* Performance factor *)
    ELSE
        rTempSum := 1.0;
    END_IF;
    
    IF nTotalBottlesProduced > 100 THEN
        rTempDiff := DINT_TO_REAL(nTotalBottlesProduced - nTotalBottlesRejected) / DINT_TO_REAL(nTotalBottlesProduced); (* Quality *)
    ELSE
        rTempDiff := 0.995;
    END_IF;
    
    (* Availability nominal factor: 0.965 in Execute *)
    rMonoblockOEE_pct := 0.965 * rTempSum * rTempDiff * 100.0;
ELSIF (nPackMLStateCurrent = 4 (* SUSPENDED *)) OR (nPackMLStateCurrent = 10 (* HELD *)) THEN
    rMonoblockOEE_pct := MAX(0.0, rMonoblockOEE_pct - 0.05);
END_IF;

(* ======================================================================================================================== *)
(* 8.6 CLEANROOM STERILE ISOLATOR OVERPRESSURE BARRIER VERIFICATION (> 45 Pa CORE)                                          *)
(* ======================================================================================================================== *)
IF (rVotedIsolatorPress_Pa >= 45.0) AND (NOT bSafetyGate_ChA) AND (NOT bSafetyGate_ChB) THEN
    bSterileBarrierIntact := FALSE; (* Gates open compromises barrier *)
ELSIF (rVotedIsolatorPress_Pa >= 45.0) AND bSafetyGate_ChA AND bSafetyGate_ChB THEN
    bSterileBarrierIntact := TRUE;
ELSE
    bSterileBarrierIntact := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* 8.7 32-BIT BIT-PACKED INDUSTRIAL OPERATIONAL STATUS REGISTERS (dwMonoblockStatus_01 & dwMonoblockStatus_02)               *)
(* ======================================================================================================================== *)
dwMonoblockStatus_01 := 16#00000000;
IF bMainTurretDriveEnable THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000001; END_IF; (* Bit 00 *)
IF (rInfraredLampPower_pct > 5.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000002; END_IF; (* Bit 01 *)
IF (rBlowCarouselAngle_deg > 0.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000004; END_IF; (* Bit 02 *)
IF (rFillCarouselAngle_deg > 0.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000008; END_IF; (* Bit 03 *)
IF (rCapperCarouselAngle_deg > 0.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000010; END_IF; (* Bit 04 *)
IF bCmdAirRecoveryValve THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000020; END_IF; (* Bit 05 *)
IF (rVotedIsolatorPress_Pa >= 45.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000040; END_IF; (* Bit 06 *)
IF (rVotedProductPress_bar >= 2.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000080; END_IF; (* Bit 07 *)
IF (rInfeedBottlePresence_Pct >= 50.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000100; END_IF; (* Bit 08 *)
IF (rOutfeedBottleBacklog_Pct <= 40.0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000200; END_IF; (* Bit 09 *)
IF (iCmdUnitMode = 4) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000400; END_IF; (* Bit 10: CIP/SIP *)
IF (nVHPPhaseCurrent > 0) THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00000800; END_IF; (* Bit 11: VHP *)
IF bCmdMPCEnable THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00001000; END_IF; (* Bit 12: MPC Active *)
IF bUnitExecuting THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00002000; END_IF; (* Bit 13: Executing *)
IF bSterileBarrierIntact THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00004000; END_IF; (* Bit 14: Barrier Intact *)
IF bSafetyCircuitArmed THEN dwMonoblockStatus_01 := dwMonoblockStatus_01 OR 16#00008000; END_IF; (* Bit 15: Safety Armed *)
(* PackML State Numeric Code (Bits 16..23) *)
dwMonoblockStatus_01 := dwMonoblockStatus_01 OR SHL(DINT_TO_DWORD(nPackMLStateCurrent AND 16#FF), 16);

dwMonoblockStatus_02 := 16#00000000;
(* VHP Phase Code (Bits 0..3) *)
dwMonoblockStatus_02 := dwMonoblockStatus_02 OR (DINT_TO_DWORD(nVHPPhaseCurrent) AND 16#0F);
IF (rCpkFillVolume >= 1.67) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000010; END_IF; (* Bit 04: Cpk Fill Good *)
IF (rCpkCappingTorque >= 1.67) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000020; END_IF; (* Bit 05: Cpk Torque Good *)
IF (rCpkP2BlowPress >= 1.67) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000040; END_IF; (* Bit 06: Cpk P2 Good *)
IF (rCpkFillVolume < 1.33) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000080; END_IF; (* Bit 07: Cpk Fill Warning *)
IF (rCpkCappingTorque < 1.33) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000100; END_IF; (* Bit 08: Cpk Torque Warning *)
IF (rCpkP2BlowPress < 1.33) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000200; END_IF; (* Bit 09: Cpk P2 Warning *)
IF bRejectBlowBottle THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000400; END_IF; (* Bit 10 *)
IF bRejectFillBottle THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00000800; END_IF; (* Bit 11 *)
IF bRejectCappedBottle THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00001000; END_IF; (* Bit 12 *)
IF (rAirRecoveryRecycled_L > 0.0) THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00002000; END_IF; (* Bit 13 *)
IF bCriticalAlarmActive THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00004000; END_IF; (* Bit 14 *)
IF bWarningAlarmActive THEN dwMonoblockStatus_02 := dwMonoblockStatus_02 OR 16#00008000; END_IF; (* Bit 15 *)


END_FUNCTION_BLOCK