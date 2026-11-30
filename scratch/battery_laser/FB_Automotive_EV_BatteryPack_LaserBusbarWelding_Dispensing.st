FUNCTION_BLOCK FB_Automotive_EV_BatteryPack_LaserBusbarWelding_Dispensing
(* ============================================================================================================ *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - IEC 61131-3 PRODUCTION CONTROLLER                                *)
(* DOMAIN: AUTOMOTIVE EV BATTERY PACK LASER BUSBAR WELDING & GAP FILLER DISPENSING CELL                       *)
(* ============================================================================================================ *)
(* ASSET ARCHITECTURE SUMMARY:                                                                                 *)
(*   1. Fiber Laser Subsystem     : 6.0 kW Continuous/Modulated Yb-Fiber Laser @ 1070 [nm] Wavelength          *)
(*   2. 3D Galvo Scan Head        : High-Dynamic X/Y/Z Galvo Scanner with Dynamic Focal Shift [um]             *)
(*   3. Melt Pool & Keyhole Optics: Coaxial Dual-Wavelength Pyrometer [deg C] & OCT Keyhole Depth [um]         *)
(*   4. Thermal Paste Extrusion   : Dual-Component 1:1 Polyurethane Gap Filler Pumps [bar], [mL/s]             *)
(*   5. 6-Axis Articulated Robot  : Synchronized Dispensing Path Execution & EtherCAT Safe Motion [mm/s]       *)
(*   6. Module Clamping Tooling   : Pneumatic Precision Clamp Bank with 2oo3 LVDT [mm] & Force [kN] Voting    *)
(*   7. Safety Instrumented System: ISO 13849-1 Cat 4 PL e & IEC 60825-1 Class 4 Laser Enclosure Interlocks   *)
(* ============================================================================================================ *)

VAR_INPUT
    (* === SYSTEM CLOCK, MODE COMMANDS & PACKML OPERATOR INTERFACE === *)
    bEnableCell                    : BOOL     := FALSE   ; (* Master cell automation enable command [bool] *)
    lrScanTime_ms                  : LREAL    := 2.0     ; (* Deterministic PLC cyclic task scan period [ms] *)
    bCmdStart                      : BOOL     := FALSE   ; (* PackML operator cycle start pushbutton [bool] *)
    bCmdStop                       : BOOL     := FALSE   ; (* PackML controlled cycle stop command [bool] *)
    bCmdHold                       : BOOL     := FALSE   ; (* PackML process hold request command [bool] *)
    bCmdUnhold                     : BOOL     := FALSE   ; (* PackML process unhold resume command [bool] *)
    bCmdSuspend                    : BOOL     := FALSE   ; (* PackML upstream/downstream starve suspend command [bool] *)
    bCmdUnsuspend                  : BOOL     := FALSE   ; (* PackML unsuspend resume command [bool] *)
    bCmdReset                      : BOOL     := FALSE   ; (* PackML fault reset / clear command [bool] *)
    bCmdAbort                      : BOOL     := FALSE   ; (* PackML immediate abort command [bool] *)
    bCmdClear                      : BOOL     := FALSE   ; (* PackML aborted state clear command [bool] *)
    bMpcAutoMode                   : BOOL     := TRUE    ; (* Enable receding-horizon MPC closed-loop control vs manual trim [bool] *)
    iRecipeID                      : INT      := 101     ; (* Active EV battery module recipe selector (101=24S-Prismatic, 102=4680-Cylindrical) [id] *)
    bModulePalletPresent           : BOOL     := FALSE   ; (* Battery module carrier pallet locked in datum nest sensor [bool] *)
    bModuleBarcodeValid            : BOOL     := FALSE   ; (* MES RFID/DataMatrix cell trace barcode verification valid [bool] *)
    iTargetBusbarTabs              : INT      := 24      ; (* Total busbar-to-cell terminal weld joints per module [count] *)

    (* === 2oo3 TMR TRIAD 1: PNEUMATIC CLAMP LVDT POSITION SENSORS [mm] === *)
    lrClampLvdtPos_ChA_mm          : LREAL    := 0.0     ; (* Pneumatic clamp tooling LVDT Channel A displacement [mm] *)
    lrClampLvdtPos_ChB_mm          : LREAL    := 0.0     ; (* Pneumatic clamp tooling LVDT Channel B displacement [mm] *)
    lrClampLvdtPos_ChC_mm          : LREAL    := 0.0     ; (* Pneumatic clamp tooling LVDT Channel C displacement [mm] *)
    bClampLvdtOk_ChA               : BOOL     := TRUE    ; (* Clamp LVDT Channel A hardware/NAMUR health bit [bool] *)
    bClampLvdtOk_ChB               : BOOL     := TRUE    ; (* Clamp LVDT Channel B hardware/NAMUR health bit [bool] *)
    bClampLvdtOk_ChC               : BOOL     := TRUE    ; (* Clamp LVDT Channel C hardware/NAMUR health bit [bool] *)

    (* === 2oo3 TMR TRIAD 2: CLAMPING FORCE LOAD CELLS [kN] === *)
    lrClampForce_ChA_kN            : LREAL    := 0.0     ; (* Pneumatic module clamp load cell Channel A force [kN] *)
    lrClampForce_ChB_kN            : LREAL    := 0.0     ; (* Pneumatic module clamp load cell Channel B force [kN] *)
    lrClampForce_ChC_kN            : LREAL    := 0.0     ; (* Pneumatic module clamp load cell Channel C force [kN] *)
    bClampForceOk_ChA              : BOOL     := TRUE    ; (* Clamp load cell Channel A bridge excitation OK [bool] *)
    bClampForceOk_ChB              : BOOL     := TRUE    ; (* Clamp load cell Channel B bridge excitation OK [bool] *)
    bClampForceOk_ChC              : BOOL     := TRUE    ; (* Clamp load cell Channel C bridge excitation OK [bool] *)

    (* === 2oo3 TMR TRIAD 3: 6 kW FIBER LASER OUTPUT POWER PHOTODIODES [kW] === *)
    lrLaserPwr_ChA_kW              : LREAL    := 0.0     ; (* Fiber laser output photodiode Channel A optical power [kW] *)
    lrLaserPwr_ChB_kW              : LREAL    := 0.0     ; (* Fiber laser output photodiode Channel B optical power [kW] *)
    lrLaserPwr_ChC_kW              : LREAL    := 0.0     ; (* Fiber laser output photodiode Channel C optical power [kW] *)
    bLaserPwrOk_ChA                : BOOL     := TRUE    ; (* Laser power monitor Channel A calibration valid [bool] *)
    bLaserPwrOk_ChB                : BOOL     := TRUE    ; (* Laser power monitor Channel B calibration valid [bool] *)
    bLaserPwrOk_ChC                : BOOL     := TRUE    ; (* Laser power monitor Channel C calibration valid [bool] *)

    (* === 2oo3 TMR TRIAD 4: COAXIAL MELT POOL PYROMETER TRIAD [deg C] === *)
    lrMeltPyro_ChA_degC            : LREAL    := 25.0    ; (* Coaxial two-color melt pool pyrometer Channel A [deg C] *)
    lrMeltPyro_ChB_degC            : LREAL    := 25.0    ; (* Coaxial two-color melt pool pyrometer Channel B [deg C] *)
    lrMeltPyro_ChC_degC            : LREAL    := 25.0    ; (* Coaxial two-color melt pool pyrometer Channel C [deg C] *)
    bMeltPyroOk_ChA                : BOOL     := TRUE    ; (* Coaxial melt pool pyrometer Channel A sensor OK [bool] *)
    bMeltPyroOk_ChB                : BOOL     := TRUE    ; (* Coaxial melt pool pyrometer Channel B sensor OK [bool] *)
    bMeltPyroOk_ChC                : BOOL     := TRUE    ; (* Coaxial melt pool pyrometer Channel C sensor OK [bool] *)

    (* === 2oo3 TMR TRIAD 5: GAP FILLER PART-A RESIN MANIFOLD PRESSURE [bar] === *)
    lrResinPressA_ChA_bar          : LREAL    := 0.0     ; (* Gap filler Part-A resin manifold pressure transducer A [bar] *)
    lrResinPressA_ChB_bar          : LREAL    := 0.0     ; (* Gap filler Part-A resin manifold pressure transducer B [bar] *)
    lrResinPressA_ChC_bar          : LREAL    := 0.0     ; (* Gap filler Part-A resin manifold pressure transducer C [bar] *)
    bResinPressAOk_ChA             : BOOL     := TRUE    ; (* Part-A pressure transducer Channel A diagnostic OK [bool] *)
    bResinPressAOk_ChB             : BOOL     := TRUE    ; (* Part-A pressure transducer Channel B diagnostic OK [bool] *)
    bResinPressAOk_ChC             : BOOL     := TRUE    ; (* Part-A pressure transducer Channel C diagnostic OK [bool] *)

    (* === 2oo3 TMR TRIAD 6: GAP FILLER PART-B HARDENER MANIFOLD PRESSURE [bar] === *)
    lrHardenerPressB_ChA_bar       : LREAL    := 0.0     ; (* Gap filler Part-B hardener manifold pressure transducer A [bar] *)
    lrHardenerPressB_ChB_bar       : LREAL    := 0.0     ; (* Gap filler Part-B hardener manifold pressure transducer B [bar] *)
    lrHardenerPressB_ChC_bar       : LREAL    := 0.0     ; (* Gap filler Part-B hardener manifold pressure transducer C [bar] *)
    bHardenerPressBOk_ChA          : BOOL     := TRUE    ; (* Part-B pressure transducer Channel A diagnostic OK [bool] *)
    bHardenerPressBOk_ChB          : BOOL     := TRUE    ; (* Part-B pressure transducer Channel B diagnostic OK [bool] *)
    bHardenerPressBOk_ChC          : BOOL     := TRUE    ; (* Part-B pressure transducer Channel C diagnostic OK [bool] *)

    (* === ADDITIONAL PROCESS TELEMETRY, LASER OPTICS, DISPENSER & ROBOT FEEDBACK === *)
    lrOctKeyholeDepth_um           : LREAL    := 0.0     ; (* Low-coherence OCT optical keyhole penetration depth [um] *)
    lrBackReflection_W             : LREAL    := 0.0     ; (* Fiber laser back-reflection photodiode power at 1070 nm [W] *)
    lrGalvoPosX_mm                 : LREAL    := 0.0     ; (* 3D Galvo scan head X-mirror encoder feedback [mm] *)
    lrGalvoPosY_mm                 : LREAL    := 0.0     ; (* 3D Galvo scan head Y-mirror encoder feedback [mm] *)
    lrGalvoFocusZ_um               : LREAL    := 0.0     ; (* 3D Galvo dynamic focal shift lens position [um] *)
    lrGalvoFollowErr_um            : LREAL    := 0.0     ; (* 3D Galvo tracking contour following error [um] *)
    lrOpticCoverGlassTemp_degC     : LREAL    := 24.0    ; (* Scan head protective window thermal sensor [deg C] *)
    lrLaserChillerTemp_degC        : LREAL    := 21.0    ; (* Laser source & optics DI-water chiller supply temp [deg C] *)
    lrLaserChillerFlow_Lpm         : LREAL    := 28.0    ; (* Laser optical cavity cooling water volumetric flow [L/min] *)
    lrArgonGasPress_bar            : LREAL    := 4.5     ; (* Coaxial shielding Argon gas manifold pressure [bar] *)
    lrArgonGasFlow_Lpm             : LREAL    := 18.0    ; (* Coaxial Argon nozzle shielding flow rate [L/min] *)
    lrCrossJetPress_bar            : LREAL    := 5.5     ; (* Optic spatter-protection air knife cross-jet pressure [bar] *)
    lrBusbarSeamTemp_degC          : LREAL    := 25.0    ; (* Busbar-terminal intermetallic substrate IR temperature [deg C] *)
    lrPasteMixerTemp_degC          : LREAL    := 32.0    ; (* Static mixer outlet polyurethane thermal paste temp [deg C] *)
    lrPasteFlowRateA_mLs           : LREAL    := 0.0     ; (* Part-A gear flowmeter instantaneous volumetric flow [mL/s] *)
    lrPasteFlowRateB_mLs           : LREAL    := 0.0     ; (* Part-B gear flowmeter instantaneous volumetric flow [mL/s] *)
    lrPasteBeadMass_g              : LREAL    := 0.0     ; (* Integrated thermal gap filler dispensed bead mass [g] *)
    lrEnclosureDiffPress_Pa        : LREAL    := 25.0    ; (* Class 4 laser enclosure HEPA fume extraction delta-P [Pa] *)
    lrRobotTcpVel_mms              : LREAL    := 0.0     ; (* 6-Axis dispensing robot TCP actual linear velocity [mm/s] *)
    lrRobotSyncJitter_ms           : LREAL    := 0.2     ; (* EtherCAT distributed clock robot-PLC sync jitter [ms] *)
    bRobotInHomePos                : BOOL     := TRUE    ; (* 6-Axis dispensing robot safe home position confirmed [bool] *)
    bRobotDispenseAck              : BOOL     := FALSE   ; (* 6-Axis robot path handshake active acknowledgment [bool] *)
    bRobotPathComplete             : BOOL     := FALSE   ; (* 6-Axis robot trajectory segment completion pulse [bool] *)
    lrTargetWeldPower_kW           : LREAL    := 4.2     ; (* Recipe target fiber laser busbar weld power [kW] *)
    lrTargetMeltTemp_degC          : LREAL    := 1380.0  ; (* Recipe target copper/aluminum melt pool temp [deg C] *)
    lrTargetKeyholeDepth_um        : LREAL    := 1450.0  ; (* Recipe target keyhole weld penetration depth [um] *)
    lrTargetClampForce_kN          : LREAL    := 12.5    ; (* Recipe target pneumatic module clamp force [kN] *)
    lrTargetPasteTemp_degC         : LREAL    := 35.0    ; (* Recipe target gap filler conditioning temperature [deg C] *)
    lrTargetPastePressA_bar        : LREAL    := 48.0    ; (* Recipe target Part-A extrusion manifold pressure [bar] *)
    lrTargetPastePressB_bar        : LREAL    := 48.0    ; (* Recipe target Part-B extrusion manifold pressure [bar] *)
    lrManualLaserTrim_kW           : LREAL    := 0.0     ; (* Manual operator trim laser power offset [kW] *)
    lrManualPumpTrim_rpm           : LREAL    := 0.0     ; (* Manual operator trim metering pump speed offset [rpm] *)

    (* === ISO 13849-1 CAT 4 PL e & IEC 60825-1 CLASS 4 SAFETY INTERLOCK CHANNELS === *)
    bSafetyEStop_ChA               : BOOL     := TRUE    ; (* Emergency Stop dual-channel NC loop Channel A [bool] *)
    bSafetyEStop_ChB               : BOOL     := TRUE    ; (* Emergency Stop dual-channel NC loop Channel B [bool] *)
    bSafetyDoorLock_ChA            : BOOL     := TRUE    ; (* Laser enclosure guard door interlock Channel A [bool] *)
    bSafetyDoorLock_ChB            : BOOL     := TRUE    ; (* Laser enclosure guard door interlock Channel B [bool] *)
    bSafetyLightCurtain_ChA        : BOOL     := TRUE    ; (* Pallet load/unload OSSD light curtain Channel A [bool] *)
    bSafetyLightCurtain_ChB        : BOOL     := TRUE    ; (* Pallet load/unload OSSD light curtain Channel B [bool] *)
    bSafetyLaserShutterEdm_ChA     : BOOL     := TRUE    ; (* Class 4 laser beam shutter EDM feedback Channel A [bool] *)
    bSafetyLaserShutterEdm_ChB     : BOOL     := TRUE    ; (* Class 4 laser beam shutter EDM feedback Channel B [bool] *)
    bSafetyBeamTrapOk_ChA          : BOOL     := TRUE    ; (* Active laser enclosure beam-wall continuity Channel A [bool] *)
    bSafetyBeamTrapOk_ChB          : BOOL     := TRUE    ; (* Active laser enclosure beam-wall continuity Channel B [bool] *)
    bSafetyPneumaticDumpEdm        : BOOL     := TRUE    ; (* Safe pneumatic exhaust dump valve spool EDM [bool] *)
    bSafetyRobotStoActive          : BOOL     := FALSE   ; (* 6-Axis robot Safe Torque Off (STO) feedback active [bool] *)
    bSafetyKeyedReset              : BOOL     := FALSE   ; (* Supervised keyed safety relay manual reset edge [bool] *)

    (* === ISA-18.2 ALARM OPERATOR ACKNOWLEDGMENT & SHELVING === *)
    bAlarmAckAll                   : BOOL     := FALSE   ; (* Operator HMI global alarm acknowledgment pulse [bool] *)
    bAlarmShelveCmd                : BOOL     := FALSE   ; (* Authorized supervisor temporary P3/P4 alarm shelve [bool] *)
    iAlarmShelveChannel            : INT      := 0       ; (* Target alarm channel index (1..24) for shelving [id] *)
END_VAR

VAR_OUTPUT

    (* === ACTUATOR COMMAND OUTPUTS === *)
    lrCmdLaserPower_kW             : LREAL    := 0.0         ; (* Commanded fiber laser analog/EtherCAT power [kW] *)
    lrCmdLaserPulseFreq_kHz        : LREAL    := 0.0         ; (* Commanded fiber laser modulation frequency [kHz] *)
    lrCmdGalvoVelocity_mms         : LREAL    := 0.0         ; (* Commanded 3D Galvo wobble/scan velocity [mm/s] *)
    lrCmdGalvoFocusZ_um            : LREAL    := 0.0         ; (* Commanded 3D Galvo dynamic focal shift offset [um] *)
    lrCmdGalvoWobbleAmp_um         : LREAL    := 250.0       ; (* Commanded circular/infinity wobble amplitude [um] *)
    lrCmdArgonValve_pct            : LREAL    := 0.0         ; (* Commanded coaxial Argon proportional valve [%] *)
    lrCmdPumpSpeedA_rpm            : LREAL    := 0.0         ; (* Commanded Part-A resin servo metering pump speed [rpm] *)
    lrCmdPumpSpeedB_rpm            : LREAL    := 0.0         ; (* Commanded Part-B hardener servo metering pump speed [rpm] *)
    lrCmdNozzleHeater_pct          : LREAL    := 0.0         ; (* Commanded dispensing nozzle PID heater duty [%] *)
    lrCmdClampValve_bar            : LREAL    := 0.0         ; (* Commanded pneumatic proportional clamp pressure [bar] *)
    bCmdLaserEmissionEnable        : BOOL     := FALSE       ; (* Hardwired gate permission for 6 kW laser emission [bool] *)
    bCmdLaserShutterOpen           : BOOL     := FALSE       ; (* Command to open Class 4 optical safety shutter [bool] *)
    bCmdClampLockSolenoid          : BOOL     := FALSE       ; (* Command to actuate module clamping cylinder lock [bool] *)
    bCmdDispenseValveOpen          : BOOL     := FALSE       ; (* Command to open 2K static mixer needle dispense valve [bool] *)
    bCmdRobotStartPath             : BOOL     := FALSE       ; (* Handshake trigger for 6-axis robot dispensing path [bool] *)
    bCmdRobotHoldMotion            : BOOL     := FALSE       ; (* Handshake motion hold to 6-axis robot controller [bool] *)
    bCmdPurgeMixerSolvent          : BOOL     := FALSE       ; (* Command for automated static mixer purge cycle [bool] *)
    bCmdFumeExtractorHigh          : BOOL     := FALSE       ; (* Command high-speed HEPA laser fume extraction [bool] *)

    (* === PACKML STATE, PROCESS KPI & OBSERVER DIAGNOSTICS === *)
    iPackML_State                  : INT      := 2           ; (* Active PackML state code (1..17, 2=STOPPED) [id] *)
    iPackML_SubStep                : INT      := 0           ; (* Granular execution substep inside EXECUTE state [id] *)
    iActiveBusbarTab               : INT      := 0           ; (* Currently welding busbar-to-cell tab index (0..24) [count] *)
    lrVotedClampPos_mm             : LREAL    := 0.0         ; (* 2oo3 TMR voted pneumatic clamp LVDT position [mm] *)
    lrVotedClampForce_kN           : LREAL    := 0.0         ; (* 2oo3 TMR voted module clamping force [kN] *)
    lrVotedLaserPwr_kW             : LREAL    := 0.0         ; (* 2oo3 TMR voted fiber laser output power [kW] *)
    lrVotedMeltTemp_degC           : LREAL    := 25.0        ; (* 2oo3 TMR voted melt pool peak temperature [deg C] *)
    lrVotedPressA_bar              : LREAL    := 0.0         ; (* 2oo3 TMR voted Part-A resin manifold pressure [bar] *)
    lrVotedPressB_bar              : LREAL    := 0.0         ; (* 2oo3 TMR voted Part-B hardener manifold pressure [bar] *)
    lrObsKeyholeDepth_um           : LREAL    := 0.0         ; (* State-space observer estimated keyhole depth [um] *)
    lrObsViscosity_Pas             : LREAL    := 12.5        ; (* Estimated polyurethane gap filler viscosity [Pa*s] *)
    lrWeldPulseEnergy_J            : LREAL    := 0.0         ; (* Integrated per-tab laser pulse energy [J] *)
    lrMixRatioError_pct            : LREAL    := 0.0         ; (* Part-A to Part-B volumetric ratio deviation [%] *)
    lrMpcObjectiveCost             : LREAL    := 0.0         ; (* Receding-horizon MPC quadratic cost function J [cost] *)
    lrCycleTime_ms                 : LREAL    := 0.0         ; (* Measured active battery module cycle duration [ms] *)
    lrOeePercentage_pct            : LREAL    := 100.0       ; (* Rolling cell Overall Equipment Effectiveness [%] *)

    (* === SAFETY, ALARM & SPC OUTPUT SUMMARY === *)
    bSafetyTripLatched             : BOOL     := FALSE       ; (* ISO 13849-1 Cat 4 PL e safety trip latched [bool] *)
    bSafetyResetRequired           : BOOL     := FALSE       ; (* Supervised keyed safety reset required flag [bool] *)
    bLaserInterlockPermissive      : BOOL     := FALSE       ; (* Combined Class 4 laser safety permissive status [bool] *)
    bAnyCriticalAlarmP1            : BOOL     := FALSE       ; (* ISA-18.2 Priority 1 Critical alarm active [bool] *)
    bAnyHighAlarmP2                : BOOL     := FALSE       ; (* ISA-18.2 Priority 2 High alarm active [bool] *)
    iActiveAlarmCount              : INT      := 0           ; (* Total active unacknowledged/latched ISA-18.2 alarms [count] *)
    lrSpcKeyholeCpk                : LREAL    := 1.67        ; (* Rolling 50-module keyhole penetration depth Cpk [index] *)
    lrSpcEnergyCpk                 : LREAL    := 1.67        ; (* Rolling 50-module laser pulse energy Cpk [index] *)
    lrSpcBeadMassCpk               : LREAL    := 1.67        ; (* Rolling 50-module gap filler bead mass Cpk [index] *)
    lrSpcMixRatioCpk               : LREAL    := 1.67        ; (* Rolling 50-module A:B mix ratio Cpk [index] *)
    bModuleQualityPass             : BOOL     := FALSE       ; (* Final battery module weld + dispense quality verdict [bool] *)

    (* === 32-BIT BIT-PACKED TELEMETRY REGISTERS === *)
    dwTelemetryReg01_Tmr           : DWORD    := 16#00000000 ; (* Bit-packed 2oo3 TMR triad health & vote modes [bits] *)
    dwTelemetryReg02_Mpc           : DWORD    := 16#00000000 ; (* Bit-packed State-Space & MPC solver diagnostics [bits] *)
    dwTelemetryReg03_PackML        : DWORD    := 16#00000000 ; (* Bit-packed PackML state & cycle substep word [bits] *)
    dwTelemetryReg04_Laser         : DWORD    := 16#00000000 ; (* Bit-packed 6 kW fiber laser & galvo diagnostics [bits] *)
    dwTelemetryReg05_Dispense      : DWORD    := 16#00000000 ; (* Bit-packed 2K gap filler pump & robot status [bits] *)
    dwTelemetryReg06_Alarms        : DWORD    := 16#00000000 ; (* Bit-packed ISA-18.2 active alarm channels 1..24 [bits] *)
    dwTelemetryReg07_Safety        : DWORD    := 16#00000000 ; (* Bit-packed Cat 4 PL e SIF & EDM channel states [bits] *)
    dwTelemetryReg08_SpcOee        : DWORD    := 16#00000000 ; (* Bit-packed 50-module SPC Cpk & OEE quality flags [bits] *)
END_VAR

VAR
    (* === INITIALIZATION & SCAN DIAGNOSTICS === *)
    bFirstScanDone                 : BOOL     := FALSE; (* First-scan matrix & buffer initialization flag [bool] *)
    lrDt_s                         : LREAL    := 0.002; (* Normalized PLC scan time in seconds [s] *)
    udiScanCounter                 : UDINT    := 0;     (* Monotonic PLC cyclic execution counter [count] *)
    iLoopIdx                       : INT      := 0;     (* General bounded loop iterator [index] *)
    iLoopJ                         : INT      := 0;     (* Secondary matrix column iterator [index] *)
    iLoopK                         : INT      := 0;     (* Horizon step iterator [index] *)

    (* === PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING STRUCTURES === *)
    (* Triad: Clamp LVDT Position [mm] *)
    lrTmrLvdt_Tol              : LREAL    := 0.50; (* Discrepancy threshold for Clamp LVDT Position [mm] *)
    lrTmrLvdt_Timeout_ms       : LREAL    := 150.0; (* Discrepancy debounce timer limit [ms] *)
    lrTmrLvdt_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)
    lrTmrLvdt_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)
    lrTmrLvdt_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)
    bTmrLvdt_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)
    bTmrLvdt_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)
    bTmrLvdt_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)
    iTmrLvdt_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)
    lrTmrLvdt_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)
    lrTmrLvdt_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)
    lrTmrLvdt_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)
    lrTmrLvdt_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)
    lrTmrLvdt_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)
    lrTmrLvdt_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)
    bTmrLvdt_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)
    (* Triad: Clamp Force Load Cell [kN] *)
    lrTmrForce_Tol              : LREAL    := 0.40; (* Discrepancy threshold for Clamp Force Load Cell [kN] *)
    lrTmrForce_Timeout_ms       : LREAL    := 150.0; (* Discrepancy debounce timer limit [ms] *)
    lrTmrForce_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)
    lrTmrForce_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)
    lrTmrForce_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)
    bTmrForce_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)
    bTmrForce_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)
    bTmrForce_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)
    iTmrForce_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)
    lrTmrForce_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)
    lrTmrForce_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)
    lrTmrForce_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)
    lrTmrForce_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)
    lrTmrForce_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)
    lrTmrForce_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)
    bTmrForce_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)
    (* Triad: Fiber Laser Output Power [kW] *)
    lrTmrLaserPwr_Tol              : LREAL    := 0.18; (* Discrepancy threshold for Fiber Laser Output Power [kW] *)
    lrTmrLaserPwr_Timeout_ms       : LREAL    := 100.0; (* Discrepancy debounce timer limit [ms] *)
    lrTmrLaserPwr_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)
    lrTmrLaserPwr_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)
    lrTmrLaserPwr_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)
    bTmrLaserPwr_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)
    bTmrLaserPwr_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)
    bTmrLaserPwr_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)
    iTmrLaserPwr_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)
    lrTmrLaserPwr_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)
    lrTmrLaserPwr_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)
    lrTmrLaserPwr_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)
    lrTmrLaserPwr_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)
    lrTmrLaserPwr_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)
    lrTmrLaserPwr_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)
    bTmrLaserPwr_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)
    (* Triad: Coaxial Melt Pool Pyrometer [deg C] *)
    lrTmrMeltPyro_Tol              : LREAL    := 35.0; (* Discrepancy threshold for Coaxial Melt Pool Pyrometer [deg C] *)
    lrTmrMeltPyro_Timeout_ms       : LREAL    := 120.0; (* Discrepancy debounce timer limit [ms] *)
    lrTmrMeltPyro_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)
    lrTmrMeltPyro_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)
    lrTmrMeltPyro_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)
    bTmrMeltPyro_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)
    bTmrMeltPyro_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)
    bTmrMeltPyro_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)
    iTmrMeltPyro_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)
    lrTmrMeltPyro_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)
    lrTmrMeltPyro_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)
    lrTmrMeltPyro_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)
    lrTmrMeltPyro_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)
    lrTmrMeltPyro_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)
    lrTmrMeltPyro_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)
    bTmrMeltPyro_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)
    (* Triad: Part-A Resin Manifold Pressure [bar] *)
    lrTmrPressA_Tol              : LREAL    := 1.50; (* Discrepancy threshold for Part-A Resin Manifold Pressure [bar] *)
    lrTmrPressA_Timeout_ms       : LREAL    := 150.0; (* Discrepancy debounce timer limit [ms] *)
    lrTmrPressA_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)
    lrTmrPressA_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)
    lrTmrPressA_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)
    bTmrPressA_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)
    bTmrPressA_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)
    bTmrPressA_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)
    iTmrPressA_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)
    lrTmrPressA_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)
    lrTmrPressA_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)
    lrTmrPressA_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)
    lrTmrPressA_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)
    lrTmrPressA_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)
    lrTmrPressA_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)
    bTmrPressA_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)
    (* Triad: Part-B Hardener Manifold Pressure [bar] *)
    lrTmrPressB_Tol              : LREAL    := 1.50; (* Discrepancy threshold for Part-B Hardener Manifold Pressure [bar] *)
    lrTmrPressB_Timeout_ms       : LREAL    := 150.0; (* Discrepancy debounce timer limit [ms] *)
    lrTmrPressB_DiscTimerAB_ms   : LREAL    := 0.0; (* Channel A-B discrepancy dwell timer [ms] *)
    lrTmrPressB_DiscTimerBC_ms   : LREAL    := 0.0; (* Channel B-C discrepancy dwell timer [ms] *)
    lrTmrPressB_DiscTimerAC_ms   : LREAL    := 0.0; (* Channel A-C discrepancy dwell timer [ms] *)
    bTmrPressB_FaultChA          : BOOL     := FALSE; (* Latched fault Channel A *)
    bTmrPressB_FaultChB          : BOOL     := FALSE; (* Latched fault Channel B *)
    bTmrPressB_FaultChC          : BOOL     := FALSE; (* Latched fault Channel C *)
    iTmrPressB_VoteMode          : INT      := 3; (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 LastGood, 0=TriadFail *)
    lrTmrPressB_PrevVoted        : LREAL    := 0.0; (* Previous cycle voted value for bumpless slew *)
    lrTmrPressB_BumplessBias     : LREAL    := 0.0; (* Bumpless degradation offset filter *)
    lrTmrPressB_Out              : LREAL    := 0.0; (* Final conditioned 2oo3 voted output *)
    lrTmrPressB_DiffAB           : LREAL    := 0.0; (* |ChA - ChB| instantaneous spread *)
    lrTmrPressB_DiffBC           : LREAL    := 0.0; (* |ChB - ChC| instantaneous spread *)
    lrTmrPressB_DiffAC           : LREAL    := 0.0; (* |ChA - ChC| instantaneous spread *)
    bTmrPressB_TriadHealthy      : BOOL     := TRUE; (* At least 2 channels valid & agreeing *)

    (* === PHASE 2: 8x8 DISCRETE CYBER-PHYSICAL STATE-SPACE OBSERVER MATRICES === *)
    (* State Vector x[1..8]:                                                                         *)
    (*   x[1]=MeltPoolTemp[degC], x[2]=KeyholeDepth[um], x[3]=BusbarThermalDiff[degC],               *)
    (*   x[4]=GalvoFocusErr[um], x[5]=PressA[bar], x[6]=PressB[bar], x[7]=MixerTemp[degC], x[8]=ClampDeflect[mm] *)
    matA_Nom                       : ARRAY[1..8, 1..8] OF LREAL; (* Nominal discrete state matrix A [dimless] *)
    matA_Dyn                       : ARRAY[1..8, 1..8] OF LREAL; (* Gain-scheduled state matrix A(k) [dimless] *)
    matB_Nom                       : ARRAY[1..8, 1..8] OF LREAL; (* Nominal discrete input matrix B [phys/u] *)
    matB_Dyn                       : ARRAY[1..8, 1..8] OF LREAL; (* Gain-scheduled input matrix B(k) [phys/u] *)
    matC_Obs                       : ARRAY[1..8, 1..8] OF LREAL; (* Output observation matrix C [y/x] *)
    matD_Obs                       : ARRAY[1..8, 1..8] OF LREAL; (* Direct feedthrough matrix D [y/u] *)
    matL_Gain                      : ARRAY[1..8, 1..8] OF LREAL; (* Luenberger observer correction gain L *)
    vecX_Est                       : ARRAY[1..8] OF LREAL;       (* Current estimated state vector x_hat[k] *)
    vecX_Next                      : ARRAY[1..8] OF LREAL;       (* Propagated state vector x_hat[k+1] *)
    vecU_Act                       : ARRAY[1..8] OF LREAL;       (* Applied plant control input vector u[k] *)
    vecY_Meas                      : ARRAY[1..8] OF LREAL;       (* Conditioned sensor measurement vector y[k] *)
    vecY_Hat                       : ARRAY[1..8] OF LREAL;       (* Predicted output y_hat[k] = C*x + D*u *)
    vecInnov                       : ARRAY[1..8] OF LREAL;       (* Observer innovation e_y[k] = y_meas - y_hat *)
    lrObsResidualNorm              : LREAL    := 0.0;            (* Euclidean norm of observer innovation *)
    lrThermalCouplingAlpha         : LREAL    := 1.0;            (* Busbar reflectivity/thermal gain factor *)
    lrViscosityArrheniusFactor     : LREAL    := 1.0;            (* Polyurethane Arrhenius viscosity factor *)
    lrKeyholeEfficiencyEta         : LREAL    := 0.82;           (* 1070nm keyhole coupling absorption eta *)

    (* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZER (N=8 HORIZON, UNROLLED PGD) === *)
    matQ_State                     : ARRAY[1..8, 1..8] OF LREAL; (* Stage state error weight matrix Q *)
    matP_Term                      : ARRAY[1..8, 1..8] OF LREAL; (* Terminal Riccati penalty matrix P *)
    matR_Input                     : ARRAY[1..8, 1..8] OF LREAL; (* Input move suppression weight matrix R *)
    vecX_Ref                       : ARRAY[1..8] OF LREAL;       (* Dynamic trajectory reference x_ref[1..8] *)
    vecU_Min                       : ARRAY[1..8] OF LREAL;       (* Lower actuator physical saturation bounds *)
    vecU_Max                       : ARRAY[1..8] OF LREAL;       (* Upper actuator physical saturation bounds *)
    vecDU_Max                      : ARRAY[1..8] OF LREAL;       (* Actuator slew rate limits per scan [unit/scan] *)
    vecU_Prev                      : ARRAY[1..8] OF LREAL;       (* Previous cycle control vector u[k-1] *)
    matU_Horizon                   : ARRAY[0..7, 1..8] OF LREAL; (* Unrolled control sequence U[0..7, 1..8] *)
    matX_Horizon                   : ARRAY[0..8, 1..8] OF LREAL; (* Unrolled state trajectory X[0..8, 1..8] *)
    matE_Horizon                   : ARRAY[0..8, 1..8] OF LREAL; (* State tracking errors X[k] - X_ref *)
    matLambda                      : ARRAY[0..8, 1..8] OF LREAL; (* Backward adjoint costate variables lambda *)
    matGradU                       : ARRAY[0..7, 1..8] OF LREAL; (* Objective gradient dJ/dU[0..7, 1..8] *)
    lrMpcStepSize                  : LREAL    := 0.0045;         (* Projected gradient descent step alpha *)
    iMpcIter                       : INT      := 0;              (* PGD iteration index (1..4 per scan) *)
    lrMpcStageCost                 : LREAL    := 0.0;            (* Accumulated stage quadratic cost *)
    lrMpcTermCost                  : LREAL    := 0.0;            (* Terminal quadratic penalty cost *)
    lrMpcMoveCost                  : LREAL    := 0.0;            (* Actuator delta-u slew penalty cost *)
    lrMpcBumplessTrack_u1          : LREAL    := 0.0;            (* Bumpless transfer shadow filter u1 [kW] *)
    lrMpcBumplessTrack_u5          : LREAL    := 0.0;            (* Bumpless transfer shadow filter u5 [rpm] *)
    lrMpcBumplessTrack_u6          : LREAL    := 0.0;            (* Bumpless transfer shadow filter u6 [rpm] *)

    (* === PHASE 4: 17-STATE PACKML FSM & SUBSTEP EXECUTION VARIABLES === *)
    iPackML_PrevState              : INT      := 2;              (* Previous scan PackML state for entry edge *)
    lrStateDwellTimer_ms           : LREAL    := 0.0;            (* Current PackML state elapsed dwell [ms] *)
    lrSubStepTimer_ms              : LREAL    := 0.0;            (* Current execution substep timer [ms] *)
    lrCycleTimer_ms                : LREAL    := 0.0;            (* Active battery module total cycle timer [ms] *)
    lrTabWeldTimer_ms              : LREAL    := 0.0;            (* Per-busbar tab laser weld timer [ms] *)
    lrTabWeldEnergyAcc_J           : LREAL    := 0.0;            (* Per-tab integrated laser energy [J] *)
    lrTabPeakTemp_degC             : LREAL    := 25.0;           (* Peak melt pool temp recorded for active tab *)
    lrTabPeakDepth_um              : LREAL    := 0.0;            (* Peak keyhole depth recorded for active tab *)
    arrTabEnergy_J                 : ARRAY[1..24] OF LREAL;      (* Logged pulse energy per busbar tab [J] *)
    arrTabDepth_um                 : ARRAY[1..24] OF LREAL;      (* Logged OCT keyhole depth per tab [um] *)
    arrTabPass                     : ARRAY[1..24] OF BOOL;       (* Per-tab metallurgical quality pass flag *)
    lrDispenseTargetMass_g         : LREAL    := 185.0;          (* Recipe target gap filler bead mass [g] *)
    lrDispenseAccumVolA_mL         : LREAL    := 0.0;            (* Integrated Part-A resin volume [mL] *)
    lrDispenseAccumVolB_mL         : LREAL    := 0.0;            (* Integrated Part-B hardener volume [mL] *)
    lrNozzlePidInteg               : LREAL    := 0.0;            (* Dispensing nozzle thermal PID integral *)
    lrNozzlePidPrevErr             : LREAL    := 0.0;            (* Dispensing nozzle thermal PID prev error *)
    bAllTabsQualityOk              : BOOL     := FALSE;          (* Summary pass over all 24 busbar welds *)
    bDispenseQualityOk             : BOOL     := FALSE;          (* Summary pass for 2K thermal paste bead *)
    udiModulesCompleted            : UDINT    := 0;              (* Total processed EV battery modules [count] *)
    udiModulesGood                 : UDINT    := 0;              (* Total quality-passed EV modules [count] *)
    udiModulesScrap                : UDINT    := 0;              (* Total rejected/rework EV modules [count] *)

    (* === PHASE 5: ANSI/ISA-18.2 24-CHANNEL MULTI-TIER PROCESS ALARM ENGINE === *)
    arrAlmActive                   : ARRAY[1..24] OF BOOL;       (* Instantaneous alarm condition active *)
    arrAlmLatched                  : ARRAY[1..24] OF BOOL;       (* Latched unacknowledged/held alarm *)
    arrAlmAcked                    : ARRAY[1..24] OF BOOL;       (* Operator acknowledged status *)
    arrAlmShelved                  : ARRAY[1..24] OF BOOL;       (* Temporarily shelved status *)
    arrAlmTier                     : ARRAY[1..24] OF INT;        (* 1=LL, 2=L, 3=H, 4=HH active tier *)
    arrAlmPriority                 : ARRAY[1..24] OF INT;        (* 1=Crit(P1), 2=High(P2), 3=Med(P3), 4=Diag *)
    arrAlmOnDelay_ms               : ARRAY[1..24] OF LREAL;      (* On-delay debounce accumulator [ms] *)
    arrAlmOffDelay_ms              : ARRAY[1..24] OF LREAL;      (* Off-delay clear debounce accumulator [ms] *)
    arrAlmShelveTimer_ms           : ARRAY[1..24] OF LREAL;      (* Shelving expiration timer [ms] *)
    arrAlmEscalateTimer_ms         : ARRAY[1..24] OF LREAL;      (* Unacked alarm priority escalation timer [ms] *)

    (* === PHASE 6: ISO 13849-1 CAT 4 PL e SAFETY INSTRUMENTED SYSTEM === *)
    lrSifEStopDiscTimer_ms         : LREAL    := 0.0;            (* E-Stop dual-channel discrepancy timer [ms] *)
    lrSifDoorDiscTimer_ms          : LREAL    := 0.0;            (* Enclosure door dual-channel disc timer [ms] *)
    lrSifCurtainDiscTimer_ms       : LREAL    := 0.0;            (* OSSD light curtain discrepancy timer [ms] *)
    lrSifShutterDiscTimer_ms       : LREAL    := 0.0;            (* Laser shutter EDM discrepancy timer [ms] *)
    lrSifBeamTrapDiscTimer_ms      : LREAL    := 0.0;            (* Beam-wall continuity discrepancy timer [ms] *)
    bSifEStopOk                    : BOOL     := FALSE;          (* Evaluated dual-channel E-Stop healthy *)
    bSifDoorOk                     : BOOL     := FALSE;          (* Evaluated dual-channel enclosure door closed *)
    bSifCurtainOk                  : BOOL     := FALSE;          (* Evaluated dual-channel light curtain clear *)
    bSifShutterEdmOk               : BOOL     := FALSE;          (* Evaluated laser shutter EDM consistent *)
    bSifBeamTrapOk                 : BOOL     := FALSE;          (* Evaluated Class 4 beam trap continuity OK *)
    bSifPneumaticSafeOk            : BOOL     := FALSE;          (* Evaluated pneumatic dump valve EDM OK *)
    bPrevSafetyKeyedReset          : BOOL     := FALSE;          (* Edge detector for keyed safety reset *)
    bSifChannelFault               : BOOL     := FALSE;          (* Dual-channel cross-short / discrepancy fault *)

    (* === PHASE 7: ROLLING 50-MODULE SPC BUFFERS & TELEMETRY ACCUMULATORS === *)
    arrSpcDepth_um                 : ARRAY[1..50] OF LREAL;      (* 50-module keyhole penetration depth buffer [um] *)
    arrSpcEnergy_J                 : ARRAY[1..50] OF LREAL;      (* 50-module busbar laser pulse energy buffer [J] *)
    arrSpcMeltTemp_degC            : ARRAY[1..50] OF LREAL;      (* 50-module melt pool peak temp buffer [deg C] *)
    arrSpcBeadMass_g               : ARRAY[1..50] OF LREAL;      (* 50-module thermal paste bead mass buffer [g] *)
    arrSpcMixRatio_pct             : ARRAY[1..50] OF LREAL;      (* 50-module A:B mix ratio deviation buffer [%] *)
    arrSpcClampForce_kN            : ARRAY[1..50] OF LREAL;      (* 50-module clamp force consistency buffer [kN] *)
    iSpcWriteIdx                   : INT      := 1;              (* Circular write pointer (1..50) *)
    iSpcSampleCount                : INT      := 0;              (* Valid populated SPC samples (0..50) *)
    bSpcRecordTrigger              : BOOL     := FALSE;          (* Single-scan trigger on module completion *)
    lrSpcMean                      : LREAL    := 0.0;            (* Working SPC sample mean *)
    lrSpcVar                       : LREAL    := 0.0;            (* Working SPC sample variance *)
    lrSpcStdDev                    : LREAL    := 0.0;            (* Working SPC sample standard deviation *)
    lrSpcCpu                       : LREAL    := 0.0;            (* Working upper capability index *)
    lrSpcCpl                       : LREAL    := 0.0;            (* Working lower capability index *)
    lrSpcMeltTempCpk               : LREAL    := 1.67;           (* Computed melt pool temperature Cpk *)
    lrSpcClampForceCpk             : LREAL    := 1.67;           (* Computed clamping force Cpk *)
    bSpcWesternElectricAlert       : BOOL     := FALSE;          (* Western Electric SPC drift rule triggered *)
    lrTotalRunTime_s               : LREAL    := 0.0;            (* Cumulative cell operating time [s] *)
    lrTotalDowntime_s              : LREAL    := 0.0;            (* Cumulative cell fault/hold downtime [s] *)
    lrOeeAvailability              : LREAL    := 1.0;            (* OEE availability ratio [0..1] *)
    lrOeePerformance               : LREAL    := 1.0;            (* OEE performance ratio [0..1] *)
    lrOeeQuality                   : LREAL    := 1.0;            (* OEE quality yield ratio [0..1] *)
END_VAR

(* ============================================================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION                                       *)
(* 6 PHYSICAL SENSOR TRIADS: LVDT [mm], CLAMP FORCE [kN], LASER PWR [kW], MELT PYRO [deg C], PRESS A/B [bar]  *)
(* ============================================================================================================ *)
(* --- DETERMINISTIC SCAN TIME NORMALIZATION & FIRST-SCAN GUARD --- *)
udiScanCounter := udiScanCounter + 1;
IF lrScanTime_ms < 0.5 THEN
    lrDt_s := 0.0005;
ELSIF lrScanTime_ms > 50.0 THEN
    lrDt_s := 0.050;
ELSE
    lrDt_s := lrScanTime_ms * 0.001;
END_IF;

(* --- TRIAD 1: Pneumatic Module Clamp LVDT Position Triad [mm] --- *)
IF (NOT bClampLvdtOk_ChA) OR (lrClampLvdtPos_ChA_mm < -2.0) OR (lrClampLvdtPos_ChA_mm > 160.0) THEN
    bTmrLvdt_FaultChA := TRUE;
ELSIF bCmdReset AND bClampLvdtOk_ChA AND (lrClampLvdtPos_ChA_mm >= -2.0) AND (lrClampLvdtPos_ChA_mm <= 160.0) THEN
    bTmrLvdt_FaultChA := FALSE;
END_IF;
IF (NOT bClampLvdtOk_ChB) OR (lrClampLvdtPos_ChB_mm < -2.0) OR (lrClampLvdtPos_ChB_mm > 160.0) THEN
    bTmrLvdt_FaultChB := TRUE;
ELSIF bCmdReset AND bClampLvdtOk_ChB AND (lrClampLvdtPos_ChB_mm >= -2.0) AND (lrClampLvdtPos_ChB_mm <= 160.0) THEN
    bTmrLvdt_FaultChB := FALSE;
END_IF;
IF (NOT bClampLvdtOk_ChC) OR (lrClampLvdtPos_ChC_mm < -2.0) OR (lrClampLvdtPos_ChC_mm > 160.0) THEN
    bTmrLvdt_FaultChC := TRUE;
ELSIF bCmdReset AND bClampLvdtOk_ChC AND (lrClampLvdtPos_ChC_mm >= -2.0) AND (lrClampLvdtPos_ChC_mm <= 160.0) THEN
    bTmrLvdt_FaultChC := FALSE;
END_IF;

lrTmrLvdt_DiffAB := ABS(lrClampLvdtPos_ChA_mm - lrClampLvdtPos_ChB_mm);
lrTmrLvdt_DiffBC := ABS(lrClampLvdtPos_ChB_mm - lrClampLvdtPos_ChC_mm);
lrTmrLvdt_DiffAC := ABS(lrClampLvdtPos_ChA_mm - lrClampLvdtPos_ChC_mm);

IF (NOT bTmrLvdt_FaultChA) AND (NOT bTmrLvdt_FaultChB) AND (lrTmrLvdt_DiffAB > lrTmrLvdt_Tol) THEN
    lrTmrLvdt_DiscTimerAB_ms := lrTmrLvdt_DiscTimerAB_ms + lrScanTime_ms;
ELSE
    IF lrTmrLvdt_DiscTimerAB_ms > 0.0 THEN
        lrTmrLvdt_DiscTimerAB_ms := lrTmrLvdt_DiscTimerAB_ms - lrScanTime_ms;
        IF lrTmrLvdt_DiscTimerAB_ms < 0.0 THEN
            lrTmrLvdt_DiscTimerAB_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrLvdt_FaultChB) AND (NOT bTmrLvdt_FaultChC) AND (lrTmrLvdt_DiffBC > lrTmrLvdt_Tol) THEN
    lrTmrLvdt_DiscTimerBC_ms := lrTmrLvdt_DiscTimerBC_ms + lrScanTime_ms;
ELSE
    IF lrTmrLvdt_DiscTimerBC_ms > 0.0 THEN
        lrTmrLvdt_DiscTimerBC_ms := lrTmrLvdt_DiscTimerBC_ms - lrScanTime_ms;
        IF lrTmrLvdt_DiscTimerBC_ms < 0.0 THEN
            lrTmrLvdt_DiscTimerBC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrLvdt_FaultChA) AND (NOT bTmrLvdt_FaultChC) AND (lrTmrLvdt_DiffAC > lrTmrLvdt_Tol) THEN
    lrTmrLvdt_DiscTimerAC_ms := lrTmrLvdt_DiscTimerAC_ms + lrScanTime_ms;
ELSE
    IF lrTmrLvdt_DiscTimerAC_ms > 0.0 THEN
        lrTmrLvdt_DiscTimerAC_ms := lrTmrLvdt_DiscTimerAC_ms - lrScanTime_ms;
        IF lrTmrLvdt_DiscTimerAC_ms < 0.0 THEN
            lrTmrLvdt_DiscTimerAC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (lrTmrLvdt_DiscTimerAB_ms >= lrTmrLvdt_Timeout_ms) AND (lrTmrLvdt_DiscTimerAC_ms >= lrTmrLvdt_Timeout_ms) AND (lrTmrLvdt_DiffBC <= lrTmrLvdt_Tol) THEN
    bTmrLvdt_FaultChA := TRUE;
END_IF;
IF (lrTmrLvdt_DiscTimerAB_ms >= lrTmrLvdt_Timeout_ms) AND (lrTmrLvdt_DiscTimerBC_ms >= lrTmrLvdt_Timeout_ms) AND (lrTmrLvdt_DiffAC <= lrTmrLvdt_Tol) THEN
    bTmrLvdt_FaultChB := TRUE;
END_IF;
IF (lrTmrLvdt_DiscTimerAC_ms >= lrTmrLvdt_Timeout_ms) AND (lrTmrLvdt_DiscTimerBC_ms >= lrTmrLvdt_Timeout_ms) AND (lrTmrLvdt_DiffAB <= lrTmrLvdt_Tol) THEN
    bTmrLvdt_FaultChC := TRUE;
END_IF;

IF (NOT bTmrLvdt_FaultChA) AND (NOT bTmrLvdt_FaultChB) AND (NOT bTmrLvdt_FaultChC) THEN
    iTmrLvdt_VoteMode := 3;
    bTmrLvdt_TriadHealthy := TRUE;
    (* Exact 3-channel median selection [mm] *)
    IF ((lrClampLvdtPos_ChA_mm >= lrClampLvdtPos_ChB_mm) AND (lrClampLvdtPos_ChA_mm <= lrClampLvdtPos_ChC_mm)) OR ((lrClampLvdtPos_ChA_mm <= lrClampLvdtPos_ChB_mm) AND (lrClampLvdtPos_ChA_mm >= lrClampLvdtPos_ChC_mm)) THEN
        lrTmrLvdt_Out := lrClampLvdtPos_ChA_mm;
    ELSIF ((lrClampLvdtPos_ChB_mm >= lrClampLvdtPos_ChA_mm) AND (lrClampLvdtPos_ChB_mm <= lrClampLvdtPos_ChC_mm)) OR ((lrClampLvdtPos_ChB_mm <= lrClampLvdtPos_ChA_mm) AND (lrClampLvdtPos_ChB_mm >= lrClampLvdtPos_ChC_mm)) THEN
        lrTmrLvdt_Out := lrClampLvdtPos_ChB_mm;
    ELSE
        lrTmrLvdt_Out := lrClampLvdtPos_ChC_mm;
    END_IF;
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.90;
ELSIF (NOT bTmrLvdt_FaultChA) AND (NOT bTmrLvdt_FaultChB) AND bTmrLvdt_FaultChC THEN
    IF iTmrLvdt_VoteMode = 3 THEN
        lrTmrLvdt_BumplessBias := lrTmrLvdt_PrevVoted - (0.5 * (lrClampLvdtPos_ChA_mm + lrClampLvdtPos_ChB_mm));
    END_IF;
    iTmrLvdt_VoteMode := 2;
    bTmrLvdt_TriadHealthy := (lrTmrLvdt_DiffAB <= (lrTmrLvdt_Tol * 1.5));
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.96;
    lrTmrLvdt_Out := (0.5 * (lrClampLvdtPos_ChA_mm + lrClampLvdtPos_ChB_mm)) + lrTmrLvdt_BumplessBias;
ELSIF (NOT bTmrLvdt_FaultChA) AND bTmrLvdt_FaultChB AND (NOT bTmrLvdt_FaultChC) THEN
    IF iTmrLvdt_VoteMode = 3 THEN
        lrTmrLvdt_BumplessBias := lrTmrLvdt_PrevVoted - (0.5 * (lrClampLvdtPos_ChA_mm + lrClampLvdtPos_ChC_mm));
    END_IF;
    iTmrLvdt_VoteMode := 2;
    bTmrLvdt_TriadHealthy := (lrTmrLvdt_DiffAC <= (lrTmrLvdt_Tol * 1.5));
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.96;
    lrTmrLvdt_Out := (0.5 * (lrClampLvdtPos_ChA_mm + lrClampLvdtPos_ChC_mm)) + lrTmrLvdt_BumplessBias;
ELSIF bTmrLvdt_FaultChA AND (NOT bTmrLvdt_FaultChB) AND (NOT bTmrLvdt_FaultChC) THEN
    IF iTmrLvdt_VoteMode = 3 THEN
        lrTmrLvdt_BumplessBias := lrTmrLvdt_PrevVoted - (0.5 * (lrClampLvdtPos_ChB_mm + lrClampLvdtPos_ChC_mm));
    END_IF;
    iTmrLvdt_VoteMode := 2;
    bTmrLvdt_TriadHealthy := (lrTmrLvdt_DiffBC <= (lrTmrLvdt_Tol * 1.5));
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.96;
    lrTmrLvdt_Out := (0.5 * (lrClampLvdtPos_ChB_mm + lrClampLvdtPos_ChC_mm)) + lrTmrLvdt_BumplessBias;
ELSIF (NOT bTmrLvdt_FaultChA) AND bTmrLvdt_FaultChB AND bTmrLvdt_FaultChC THEN
    IF iTmrLvdt_VoteMode >= 2 THEN
        lrTmrLvdt_BumplessBias := lrTmrLvdt_PrevVoted - lrClampLvdtPos_ChA_mm;
    END_IF;
    iTmrLvdt_VoteMode := 1;
    bTmrLvdt_TriadHealthy := FALSE;
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.98;
    lrTmrLvdt_Out := lrClampLvdtPos_ChA_mm + lrTmrLvdt_BumplessBias;
ELSIF bTmrLvdt_FaultChA AND (NOT bTmrLvdt_FaultChB) AND bTmrLvdt_FaultChC THEN
    IF iTmrLvdt_VoteMode >= 2 THEN
        lrTmrLvdt_BumplessBias := lrTmrLvdt_PrevVoted - lrClampLvdtPos_ChB_mm;
    END_IF;
    iTmrLvdt_VoteMode := 1;
    bTmrLvdt_TriadHealthy := FALSE;
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.98;
    lrTmrLvdt_Out := lrClampLvdtPos_ChB_mm + lrTmrLvdt_BumplessBias;
ELSIF bTmrLvdt_FaultChA AND bTmrLvdt_FaultChB AND (NOT bTmrLvdt_FaultChC) THEN
    IF iTmrLvdt_VoteMode >= 2 THEN
        lrTmrLvdt_BumplessBias := lrTmrLvdt_PrevVoted - lrClampLvdtPos_ChC_mm;
    END_IF;
    iTmrLvdt_VoteMode := 1;
    bTmrLvdt_TriadHealthy := FALSE;
    lrTmrLvdt_BumplessBias := lrTmrLvdt_BumplessBias * 0.98;
    lrTmrLvdt_Out := lrClampLvdtPos_ChC_mm + lrTmrLvdt_BumplessBias;
ELSE
    iTmrLvdt_VoteMode := 0;
    bTmrLvdt_TriadHealthy := FALSE;
    lrTmrLvdt_Out := 0.0;
END_IF;

IF bFirstScanDone THEN
    IF (lrTmrLvdt_Out - lrTmrLvdt_PrevVoted) > 2.5 THEN
        lrTmrLvdt_Out := lrTmrLvdt_PrevVoted + 2.5;
    ELSIF (lrTmrLvdt_Out - lrTmrLvdt_PrevVoted) < -2.5 THEN
        lrTmrLvdt_Out := lrTmrLvdt_PrevVoted - 2.5;
    END_IF;
END_IF;
IF lrTmrLvdt_Out < -2.0 THEN
    lrTmrLvdt_Out := -2.0;
ELSIF lrTmrLvdt_Out > 160.0 THEN
    lrTmrLvdt_Out := 160.0;
END_IF;
lrTmrLvdt_PrevVoted := lrTmrLvdt_Out;
lrVotedClampPos_mm := lrTmrLvdt_Out;

(* --- TRIAD 2: Module Clamping Load-Cell Force Triad [kN] --- *)
IF (NOT bClampForceOk_ChA) OR (lrClampForce_ChA_kN < -0.5) OR (lrClampForce_ChA_kN > 40.0) THEN
    bTmrForce_FaultChA := TRUE;
ELSIF bCmdReset AND bClampForceOk_ChA AND (lrClampForce_ChA_kN >= -0.5) AND (lrClampForce_ChA_kN <= 40.0) THEN
    bTmrForce_FaultChA := FALSE;
END_IF;
IF (NOT bClampForceOk_ChB) OR (lrClampForce_ChB_kN < -0.5) OR (lrClampForce_ChB_kN > 40.0) THEN
    bTmrForce_FaultChB := TRUE;
ELSIF bCmdReset AND bClampForceOk_ChB AND (lrClampForce_ChB_kN >= -0.5) AND (lrClampForce_ChB_kN <= 40.0) THEN
    bTmrForce_FaultChB := FALSE;
END_IF;
IF (NOT bClampForceOk_ChC) OR (lrClampForce_ChC_kN < -0.5) OR (lrClampForce_ChC_kN > 40.0) THEN
    bTmrForce_FaultChC := TRUE;
ELSIF bCmdReset AND bClampForceOk_ChC AND (lrClampForce_ChC_kN >= -0.5) AND (lrClampForce_ChC_kN <= 40.0) THEN
    bTmrForce_FaultChC := FALSE;
END_IF;

lrTmrForce_DiffAB := ABS(lrClampForce_ChA_kN - lrClampForce_ChB_kN);
lrTmrForce_DiffBC := ABS(lrClampForce_ChB_kN - lrClampForce_ChC_kN);
lrTmrForce_DiffAC := ABS(lrClampForce_ChA_kN - lrClampForce_ChC_kN);

IF (NOT bTmrForce_FaultChA) AND (NOT bTmrForce_FaultChB) AND (lrTmrForce_DiffAB > lrTmrForce_Tol) THEN
    lrTmrForce_DiscTimerAB_ms := lrTmrForce_DiscTimerAB_ms + lrScanTime_ms;
ELSE
    IF lrTmrForce_DiscTimerAB_ms > 0.0 THEN
        lrTmrForce_DiscTimerAB_ms := lrTmrForce_DiscTimerAB_ms - lrScanTime_ms;
        IF lrTmrForce_DiscTimerAB_ms < 0.0 THEN
            lrTmrForce_DiscTimerAB_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrForce_FaultChB) AND (NOT bTmrForce_FaultChC) AND (lrTmrForce_DiffBC > lrTmrForce_Tol) THEN
    lrTmrForce_DiscTimerBC_ms := lrTmrForce_DiscTimerBC_ms + lrScanTime_ms;
ELSE
    IF lrTmrForce_DiscTimerBC_ms > 0.0 THEN
        lrTmrForce_DiscTimerBC_ms := lrTmrForce_DiscTimerBC_ms - lrScanTime_ms;
        IF lrTmrForce_DiscTimerBC_ms < 0.0 THEN
            lrTmrForce_DiscTimerBC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrForce_FaultChA) AND (NOT bTmrForce_FaultChC) AND (lrTmrForce_DiffAC > lrTmrForce_Tol) THEN
    lrTmrForce_DiscTimerAC_ms := lrTmrForce_DiscTimerAC_ms + lrScanTime_ms;
ELSE
    IF lrTmrForce_DiscTimerAC_ms > 0.0 THEN
        lrTmrForce_DiscTimerAC_ms := lrTmrForce_DiscTimerAC_ms - lrScanTime_ms;
        IF lrTmrForce_DiscTimerAC_ms < 0.0 THEN
            lrTmrForce_DiscTimerAC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (lrTmrForce_DiscTimerAB_ms >= lrTmrForce_Timeout_ms) AND (lrTmrForce_DiscTimerAC_ms >= lrTmrForce_Timeout_ms) AND (lrTmrForce_DiffBC <= lrTmrForce_Tol) THEN
    bTmrForce_FaultChA := TRUE;
END_IF;
IF (lrTmrForce_DiscTimerAB_ms >= lrTmrForce_Timeout_ms) AND (lrTmrForce_DiscTimerBC_ms >= lrTmrForce_Timeout_ms) AND (lrTmrForce_DiffAC <= lrTmrForce_Tol) THEN
    bTmrForce_FaultChB := TRUE;
END_IF;
IF (lrTmrForce_DiscTimerAC_ms >= lrTmrForce_Timeout_ms) AND (lrTmrForce_DiscTimerBC_ms >= lrTmrForce_Timeout_ms) AND (lrTmrForce_DiffAB <= lrTmrForce_Tol) THEN
    bTmrForce_FaultChC := TRUE;
END_IF;

IF (NOT bTmrForce_FaultChA) AND (NOT bTmrForce_FaultChB) AND (NOT bTmrForce_FaultChC) THEN
    iTmrForce_VoteMode := 3;
    bTmrForce_TriadHealthy := TRUE;
    (* Exact 3-channel median selection [kN] *)
    IF ((lrClampForce_ChA_kN >= lrClampForce_ChB_kN) AND (lrClampForce_ChA_kN <= lrClampForce_ChC_kN)) OR ((lrClampForce_ChA_kN <= lrClampForce_ChB_kN) AND (lrClampForce_ChA_kN >= lrClampForce_ChC_kN)) THEN
        lrTmrForce_Out := lrClampForce_ChA_kN;
    ELSIF ((lrClampForce_ChB_kN >= lrClampForce_ChA_kN) AND (lrClampForce_ChB_kN <= lrClampForce_ChC_kN)) OR ((lrClampForce_ChB_kN <= lrClampForce_ChA_kN) AND (lrClampForce_ChB_kN >= lrClampForce_ChC_kN)) THEN
        lrTmrForce_Out := lrClampForce_ChB_kN;
    ELSE
        lrTmrForce_Out := lrClampForce_ChC_kN;
    END_IF;
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.90;
ELSIF (NOT bTmrForce_FaultChA) AND (NOT bTmrForce_FaultChB) AND bTmrForce_FaultChC THEN
    IF iTmrForce_VoteMode = 3 THEN
        lrTmrForce_BumplessBias := lrTmrForce_PrevVoted - (0.5 * (lrClampForce_ChA_kN + lrClampForce_ChB_kN));
    END_IF;
    iTmrForce_VoteMode := 2;
    bTmrForce_TriadHealthy := (lrTmrForce_DiffAB <= (lrTmrForce_Tol * 1.5));
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.96;
    lrTmrForce_Out := (0.5 * (lrClampForce_ChA_kN + lrClampForce_ChB_kN)) + lrTmrForce_BumplessBias;
ELSIF (NOT bTmrForce_FaultChA) AND bTmrForce_FaultChB AND (NOT bTmrForce_FaultChC) THEN
    IF iTmrForce_VoteMode = 3 THEN
        lrTmrForce_BumplessBias := lrTmrForce_PrevVoted - (0.5 * (lrClampForce_ChA_kN + lrClampForce_ChC_kN));
    END_IF;
    iTmrForce_VoteMode := 2;
    bTmrForce_TriadHealthy := (lrTmrForce_DiffAC <= (lrTmrForce_Tol * 1.5));
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.96;
    lrTmrForce_Out := (0.5 * (lrClampForce_ChA_kN + lrClampForce_ChC_kN)) + lrTmrForce_BumplessBias;
ELSIF bTmrForce_FaultChA AND (NOT bTmrForce_FaultChB) AND (NOT bTmrForce_FaultChC) THEN
    IF iTmrForce_VoteMode = 3 THEN
        lrTmrForce_BumplessBias := lrTmrForce_PrevVoted - (0.5 * (lrClampForce_ChB_kN + lrClampForce_ChC_kN));
    END_IF;
    iTmrForce_VoteMode := 2;
    bTmrForce_TriadHealthy := (lrTmrForce_DiffBC <= (lrTmrForce_Tol * 1.5));
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.96;
    lrTmrForce_Out := (0.5 * (lrClampForce_ChB_kN + lrClampForce_ChC_kN)) + lrTmrForce_BumplessBias;
ELSIF (NOT bTmrForce_FaultChA) AND bTmrForce_FaultChB AND bTmrForce_FaultChC THEN
    IF iTmrForce_VoteMode >= 2 THEN
        lrTmrForce_BumplessBias := lrTmrForce_PrevVoted - lrClampForce_ChA_kN;
    END_IF;
    iTmrForce_VoteMode := 1;
    bTmrForce_TriadHealthy := FALSE;
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.98;
    lrTmrForce_Out := lrClampForce_ChA_kN + lrTmrForce_BumplessBias;
ELSIF bTmrForce_FaultChA AND (NOT bTmrForce_FaultChB) AND bTmrForce_FaultChC THEN
    IF iTmrForce_VoteMode >= 2 THEN
        lrTmrForce_BumplessBias := lrTmrForce_PrevVoted - lrClampForce_ChB_kN;
    END_IF;
    iTmrForce_VoteMode := 1;
    bTmrForce_TriadHealthy := FALSE;
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.98;
    lrTmrForce_Out := lrClampForce_ChB_kN + lrTmrForce_BumplessBias;
ELSIF bTmrForce_FaultChA AND bTmrForce_FaultChB AND (NOT bTmrForce_FaultChC) THEN
    IF iTmrForce_VoteMode >= 2 THEN
        lrTmrForce_BumplessBias := lrTmrForce_PrevVoted - lrClampForce_ChC_kN;
    END_IF;
    iTmrForce_VoteMode := 1;
    bTmrForce_TriadHealthy := FALSE;
    lrTmrForce_BumplessBias := lrTmrForce_BumplessBias * 0.98;
    lrTmrForce_Out := lrClampForce_ChC_kN + lrTmrForce_BumplessBias;
ELSE
    iTmrForce_VoteMode := 0;
    bTmrForce_TriadHealthy := FALSE;
    lrTmrForce_Out := 0.0;
END_IF;

IF bFirstScanDone THEN
    IF (lrTmrForce_Out - lrTmrForce_PrevVoted) > 1.2 THEN
        lrTmrForce_Out := lrTmrForce_PrevVoted + 1.2;
    ELSIF (lrTmrForce_Out - lrTmrForce_PrevVoted) < -1.2 THEN
        lrTmrForce_Out := lrTmrForce_PrevVoted - 1.2;
    END_IF;
END_IF;
IF lrTmrForce_Out < -0.5 THEN
    lrTmrForce_Out := -0.5;
ELSIF lrTmrForce_Out > 40.0 THEN
    lrTmrForce_Out := 40.0;
END_IF;
lrTmrForce_PrevVoted := lrTmrForce_Out;
lrVotedClampForce_kN := lrTmrForce_Out;

(* --- TRIAD 3: 6 kW Yb-Fiber Laser Output Photodiode Triad [kW] --- *)
IF (NOT bLaserPwrOk_ChA) OR (lrLaserPwr_ChA_kW < -0.05) OR (lrLaserPwr_ChA_kW > 7.5) THEN
    bTmrLaserPwr_FaultChA := TRUE;
ELSIF bCmdReset AND bLaserPwrOk_ChA AND (lrLaserPwr_ChA_kW >= -0.05) AND (lrLaserPwr_ChA_kW <= 7.5) THEN
    bTmrLaserPwr_FaultChA := FALSE;
END_IF;
IF (NOT bLaserPwrOk_ChB) OR (lrLaserPwr_ChB_kW < -0.05) OR (lrLaserPwr_ChB_kW > 7.5) THEN
    bTmrLaserPwr_FaultChB := TRUE;
ELSIF bCmdReset AND bLaserPwrOk_ChB AND (lrLaserPwr_ChB_kW >= -0.05) AND (lrLaserPwr_ChB_kW <= 7.5) THEN
    bTmrLaserPwr_FaultChB := FALSE;
END_IF;
IF (NOT bLaserPwrOk_ChC) OR (lrLaserPwr_ChC_kW < -0.05) OR (lrLaserPwr_ChC_kW > 7.5) THEN
    bTmrLaserPwr_FaultChC := TRUE;
ELSIF bCmdReset AND bLaserPwrOk_ChC AND (lrLaserPwr_ChC_kW >= -0.05) AND (lrLaserPwr_ChC_kW <= 7.5) THEN
    bTmrLaserPwr_FaultChC := FALSE;
END_IF;

lrTmrLaserPwr_DiffAB := ABS(lrLaserPwr_ChA_kW - lrLaserPwr_ChB_kW);
lrTmrLaserPwr_DiffBC := ABS(lrLaserPwr_ChB_kW - lrLaserPwr_ChC_kW);
lrTmrLaserPwr_DiffAC := ABS(lrLaserPwr_ChA_kW - lrLaserPwr_ChC_kW);

IF (NOT bTmrLaserPwr_FaultChA) AND (NOT bTmrLaserPwr_FaultChB) AND (lrTmrLaserPwr_DiffAB > lrTmrLaserPwr_Tol) THEN
    lrTmrLaserPwr_DiscTimerAB_ms := lrTmrLaserPwr_DiscTimerAB_ms + lrScanTime_ms;
ELSE
    IF lrTmrLaserPwr_DiscTimerAB_ms > 0.0 THEN
        lrTmrLaserPwr_DiscTimerAB_ms := lrTmrLaserPwr_DiscTimerAB_ms - lrScanTime_ms;
        IF lrTmrLaserPwr_DiscTimerAB_ms < 0.0 THEN
            lrTmrLaserPwr_DiscTimerAB_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrLaserPwr_FaultChB) AND (NOT bTmrLaserPwr_FaultChC) AND (lrTmrLaserPwr_DiffBC > lrTmrLaserPwr_Tol) THEN
    lrTmrLaserPwr_DiscTimerBC_ms := lrTmrLaserPwr_DiscTimerBC_ms + lrScanTime_ms;
ELSE
    IF lrTmrLaserPwr_DiscTimerBC_ms > 0.0 THEN
        lrTmrLaserPwr_DiscTimerBC_ms := lrTmrLaserPwr_DiscTimerBC_ms - lrScanTime_ms;
        IF lrTmrLaserPwr_DiscTimerBC_ms < 0.0 THEN
            lrTmrLaserPwr_DiscTimerBC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrLaserPwr_FaultChA) AND (NOT bTmrLaserPwr_FaultChC) AND (lrTmrLaserPwr_DiffAC > lrTmrLaserPwr_Tol) THEN
    lrTmrLaserPwr_DiscTimerAC_ms := lrTmrLaserPwr_DiscTimerAC_ms + lrScanTime_ms;
ELSE
    IF lrTmrLaserPwr_DiscTimerAC_ms > 0.0 THEN
        lrTmrLaserPwr_DiscTimerAC_ms := lrTmrLaserPwr_DiscTimerAC_ms - lrScanTime_ms;
        IF lrTmrLaserPwr_DiscTimerAC_ms < 0.0 THEN
            lrTmrLaserPwr_DiscTimerAC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (lrTmrLaserPwr_DiscTimerAB_ms >= lrTmrLaserPwr_Timeout_ms) AND (lrTmrLaserPwr_DiscTimerAC_ms >= lrTmrLaserPwr_Timeout_ms) AND (lrTmrLaserPwr_DiffBC <= lrTmrLaserPwr_Tol) THEN
    bTmrLaserPwr_FaultChA := TRUE;
END_IF;
IF (lrTmrLaserPwr_DiscTimerAB_ms >= lrTmrLaserPwr_Timeout_ms) AND (lrTmrLaserPwr_DiscTimerBC_ms >= lrTmrLaserPwr_Timeout_ms) AND (lrTmrLaserPwr_DiffAC <= lrTmrLaserPwr_Tol) THEN
    bTmrLaserPwr_FaultChB := TRUE;
END_IF;
IF (lrTmrLaserPwr_DiscTimerAC_ms >= lrTmrLaserPwr_Timeout_ms) AND (lrTmrLaserPwr_DiscTimerBC_ms >= lrTmrLaserPwr_Timeout_ms) AND (lrTmrLaserPwr_DiffAB <= lrTmrLaserPwr_Tol) THEN
    bTmrLaserPwr_FaultChC := TRUE;
END_IF;

IF (NOT bTmrLaserPwr_FaultChA) AND (NOT bTmrLaserPwr_FaultChB) AND (NOT bTmrLaserPwr_FaultChC) THEN
    iTmrLaserPwr_VoteMode := 3;
    bTmrLaserPwr_TriadHealthy := TRUE;
    (* Exact 3-channel median selection [kW] *)
    IF ((lrLaserPwr_ChA_kW >= lrLaserPwr_ChB_kW) AND (lrLaserPwr_ChA_kW <= lrLaserPwr_ChC_kW)) OR ((lrLaserPwr_ChA_kW <= lrLaserPwr_ChB_kW) AND (lrLaserPwr_ChA_kW >= lrLaserPwr_ChC_kW)) THEN
        lrTmrLaserPwr_Out := lrLaserPwr_ChA_kW;
    ELSIF ((lrLaserPwr_ChB_kW >= lrLaserPwr_ChA_kW) AND (lrLaserPwr_ChB_kW <= lrLaserPwr_ChC_kW)) OR ((lrLaserPwr_ChB_kW <= lrLaserPwr_ChA_kW) AND (lrLaserPwr_ChB_kW >= lrLaserPwr_ChC_kW)) THEN
        lrTmrLaserPwr_Out := lrLaserPwr_ChB_kW;
    ELSE
        lrTmrLaserPwr_Out := lrLaserPwr_ChC_kW;
    END_IF;
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.90;
ELSIF (NOT bTmrLaserPwr_FaultChA) AND (NOT bTmrLaserPwr_FaultChB) AND bTmrLaserPwr_FaultChC THEN
    IF iTmrLaserPwr_VoteMode = 3 THEN
        lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_PrevVoted - (0.5 * (lrLaserPwr_ChA_kW + lrLaserPwr_ChB_kW));
    END_IF;
    iTmrLaserPwr_VoteMode := 2;
    bTmrLaserPwr_TriadHealthy := (lrTmrLaserPwr_DiffAB <= (lrTmrLaserPwr_Tol * 1.5));
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.96;
    lrTmrLaserPwr_Out := (0.5 * (lrLaserPwr_ChA_kW + lrLaserPwr_ChB_kW)) + lrTmrLaserPwr_BumplessBias;
ELSIF (NOT bTmrLaserPwr_FaultChA) AND bTmrLaserPwr_FaultChB AND (NOT bTmrLaserPwr_FaultChC) THEN
    IF iTmrLaserPwr_VoteMode = 3 THEN
        lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_PrevVoted - (0.5 * (lrLaserPwr_ChA_kW + lrLaserPwr_ChC_kW));
    END_IF;
    iTmrLaserPwr_VoteMode := 2;
    bTmrLaserPwr_TriadHealthy := (lrTmrLaserPwr_DiffAC <= (lrTmrLaserPwr_Tol * 1.5));
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.96;
    lrTmrLaserPwr_Out := (0.5 * (lrLaserPwr_ChA_kW + lrLaserPwr_ChC_kW)) + lrTmrLaserPwr_BumplessBias;
ELSIF bTmrLaserPwr_FaultChA AND (NOT bTmrLaserPwr_FaultChB) AND (NOT bTmrLaserPwr_FaultChC) THEN
    IF iTmrLaserPwr_VoteMode = 3 THEN
        lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_PrevVoted - (0.5 * (lrLaserPwr_ChB_kW + lrLaserPwr_ChC_kW));
    END_IF;
    iTmrLaserPwr_VoteMode := 2;
    bTmrLaserPwr_TriadHealthy := (lrTmrLaserPwr_DiffBC <= (lrTmrLaserPwr_Tol * 1.5));
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.96;
    lrTmrLaserPwr_Out := (0.5 * (lrLaserPwr_ChB_kW + lrLaserPwr_ChC_kW)) + lrTmrLaserPwr_BumplessBias;
ELSIF (NOT bTmrLaserPwr_FaultChA) AND bTmrLaserPwr_FaultChB AND bTmrLaserPwr_FaultChC THEN
    IF iTmrLaserPwr_VoteMode >= 2 THEN
        lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_PrevVoted - lrLaserPwr_ChA_kW;
    END_IF;
    iTmrLaserPwr_VoteMode := 1;
    bTmrLaserPwr_TriadHealthy := FALSE;
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.98;
    lrTmrLaserPwr_Out := lrLaserPwr_ChA_kW + lrTmrLaserPwr_BumplessBias;
ELSIF bTmrLaserPwr_FaultChA AND (NOT bTmrLaserPwr_FaultChB) AND bTmrLaserPwr_FaultChC THEN
    IF iTmrLaserPwr_VoteMode >= 2 THEN
        lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_PrevVoted - lrLaserPwr_ChB_kW;
    END_IF;
    iTmrLaserPwr_VoteMode := 1;
    bTmrLaserPwr_TriadHealthy := FALSE;
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.98;
    lrTmrLaserPwr_Out := lrLaserPwr_ChB_kW + lrTmrLaserPwr_BumplessBias;
ELSIF bTmrLaserPwr_FaultChA AND bTmrLaserPwr_FaultChB AND (NOT bTmrLaserPwr_FaultChC) THEN
    IF iTmrLaserPwr_VoteMode >= 2 THEN
        lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_PrevVoted - lrLaserPwr_ChC_kW;
    END_IF;
    iTmrLaserPwr_VoteMode := 1;
    bTmrLaserPwr_TriadHealthy := FALSE;
    lrTmrLaserPwr_BumplessBias := lrTmrLaserPwr_BumplessBias * 0.98;
    lrTmrLaserPwr_Out := lrLaserPwr_ChC_kW + lrTmrLaserPwr_BumplessBias;
ELSE
    iTmrLaserPwr_VoteMode := 0;
    bTmrLaserPwr_TriadHealthy := FALSE;
    lrTmrLaserPwr_Out := 0.0;
END_IF;

IF bFirstScanDone THEN
    IF (lrTmrLaserPwr_Out - lrTmrLaserPwr_PrevVoted) > 0.8 THEN
        lrTmrLaserPwr_Out := lrTmrLaserPwr_PrevVoted + 0.8;
    ELSIF (lrTmrLaserPwr_Out - lrTmrLaserPwr_PrevVoted) < -0.8 THEN
        lrTmrLaserPwr_Out := lrTmrLaserPwr_PrevVoted - 0.8;
    END_IF;
END_IF;
IF lrTmrLaserPwr_Out < -0.05 THEN
    lrTmrLaserPwr_Out := -0.05;
ELSIF lrTmrLaserPwr_Out > 7.5 THEN
    lrTmrLaserPwr_Out := 7.5;
END_IF;
lrTmrLaserPwr_PrevVoted := lrTmrLaserPwr_Out;
lrVotedLaserPwr_kW := lrTmrLaserPwr_Out;

(* --- TRIAD 4: Coaxial Two-Color Melt Pool Pyrometer Triad [deg C] --- *)
IF (NOT bMeltPyroOk_ChA) OR (lrMeltPyro_ChA_degC < 0.0) OR (lrMeltPyro_ChA_degC > 3200.0) THEN
    bTmrMeltPyro_FaultChA := TRUE;
ELSIF bCmdReset AND bMeltPyroOk_ChA AND (lrMeltPyro_ChA_degC >= 0.0) AND (lrMeltPyro_ChA_degC <= 3200.0) THEN
    bTmrMeltPyro_FaultChA := FALSE;
END_IF;
IF (NOT bMeltPyroOk_ChB) OR (lrMeltPyro_ChB_degC < 0.0) OR (lrMeltPyro_ChB_degC > 3200.0) THEN
    bTmrMeltPyro_FaultChB := TRUE;
ELSIF bCmdReset AND bMeltPyroOk_ChB AND (lrMeltPyro_ChB_degC >= 0.0) AND (lrMeltPyro_ChB_degC <= 3200.0) THEN
    bTmrMeltPyro_FaultChB := FALSE;
END_IF;
IF (NOT bMeltPyroOk_ChC) OR (lrMeltPyro_ChC_degC < 0.0) OR (lrMeltPyro_ChC_degC > 3200.0) THEN
    bTmrMeltPyro_FaultChC := TRUE;
ELSIF bCmdReset AND bMeltPyroOk_ChC AND (lrMeltPyro_ChC_degC >= 0.0) AND (lrMeltPyro_ChC_degC <= 3200.0) THEN
    bTmrMeltPyro_FaultChC := FALSE;
END_IF;

lrTmrMeltPyro_DiffAB := ABS(lrMeltPyro_ChA_degC - lrMeltPyro_ChB_degC);
lrTmrMeltPyro_DiffBC := ABS(lrMeltPyro_ChB_degC - lrMeltPyro_ChC_degC);
lrTmrMeltPyro_DiffAC := ABS(lrMeltPyro_ChA_degC - lrMeltPyro_ChC_degC);

IF (NOT bTmrMeltPyro_FaultChA) AND (NOT bTmrMeltPyro_FaultChB) AND (lrTmrMeltPyro_DiffAB > lrTmrMeltPyro_Tol) THEN
    lrTmrMeltPyro_DiscTimerAB_ms := lrTmrMeltPyro_DiscTimerAB_ms + lrScanTime_ms;
ELSE
    IF lrTmrMeltPyro_DiscTimerAB_ms > 0.0 THEN
        lrTmrMeltPyro_DiscTimerAB_ms := lrTmrMeltPyro_DiscTimerAB_ms - lrScanTime_ms;
        IF lrTmrMeltPyro_DiscTimerAB_ms < 0.0 THEN
            lrTmrMeltPyro_DiscTimerAB_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrMeltPyro_FaultChB) AND (NOT bTmrMeltPyro_FaultChC) AND (lrTmrMeltPyro_DiffBC > lrTmrMeltPyro_Tol) THEN
    lrTmrMeltPyro_DiscTimerBC_ms := lrTmrMeltPyro_DiscTimerBC_ms + lrScanTime_ms;
ELSE
    IF lrTmrMeltPyro_DiscTimerBC_ms > 0.0 THEN
        lrTmrMeltPyro_DiscTimerBC_ms := lrTmrMeltPyro_DiscTimerBC_ms - lrScanTime_ms;
        IF lrTmrMeltPyro_DiscTimerBC_ms < 0.0 THEN
            lrTmrMeltPyro_DiscTimerBC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrMeltPyro_FaultChA) AND (NOT bTmrMeltPyro_FaultChC) AND (lrTmrMeltPyro_DiffAC > lrTmrMeltPyro_Tol) THEN
    lrTmrMeltPyro_DiscTimerAC_ms := lrTmrMeltPyro_DiscTimerAC_ms + lrScanTime_ms;
ELSE
    IF lrTmrMeltPyro_DiscTimerAC_ms > 0.0 THEN
        lrTmrMeltPyro_DiscTimerAC_ms := lrTmrMeltPyro_DiscTimerAC_ms - lrScanTime_ms;
        IF lrTmrMeltPyro_DiscTimerAC_ms < 0.0 THEN
            lrTmrMeltPyro_DiscTimerAC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (lrTmrMeltPyro_DiscTimerAB_ms >= lrTmrMeltPyro_Timeout_ms) AND (lrTmrMeltPyro_DiscTimerAC_ms >= lrTmrMeltPyro_Timeout_ms) AND (lrTmrMeltPyro_DiffBC <= lrTmrMeltPyro_Tol) THEN
    bTmrMeltPyro_FaultChA := TRUE;
END_IF;
IF (lrTmrMeltPyro_DiscTimerAB_ms >= lrTmrMeltPyro_Timeout_ms) AND (lrTmrMeltPyro_DiscTimerBC_ms >= lrTmrMeltPyro_Timeout_ms) AND (lrTmrMeltPyro_DiffAC <= lrTmrMeltPyro_Tol) THEN
    bTmrMeltPyro_FaultChB := TRUE;
END_IF;
IF (lrTmrMeltPyro_DiscTimerAC_ms >= lrTmrMeltPyro_Timeout_ms) AND (lrTmrMeltPyro_DiscTimerBC_ms >= lrTmrMeltPyro_Timeout_ms) AND (lrTmrMeltPyro_DiffAB <= lrTmrMeltPyro_Tol) THEN
    bTmrMeltPyro_FaultChC := TRUE;
END_IF;

IF (NOT bTmrMeltPyro_FaultChA) AND (NOT bTmrMeltPyro_FaultChB) AND (NOT bTmrMeltPyro_FaultChC) THEN
    iTmrMeltPyro_VoteMode := 3;
    bTmrMeltPyro_TriadHealthy := TRUE;
    (* Exact 3-channel median selection [deg C] *)
    IF ((lrMeltPyro_ChA_degC >= lrMeltPyro_ChB_degC) AND (lrMeltPyro_ChA_degC <= lrMeltPyro_ChC_degC)) OR ((lrMeltPyro_ChA_degC <= lrMeltPyro_ChB_degC) AND (lrMeltPyro_ChA_degC >= lrMeltPyro_ChC_degC)) THEN
        lrTmrMeltPyro_Out := lrMeltPyro_ChA_degC;
    ELSIF ((lrMeltPyro_ChB_degC >= lrMeltPyro_ChA_degC) AND (lrMeltPyro_ChB_degC <= lrMeltPyro_ChC_degC)) OR ((lrMeltPyro_ChB_degC <= lrMeltPyro_ChA_degC) AND (lrMeltPyro_ChB_degC >= lrMeltPyro_ChC_degC)) THEN
        lrTmrMeltPyro_Out := lrMeltPyro_ChB_degC;
    ELSE
        lrTmrMeltPyro_Out := lrMeltPyro_ChC_degC;
    END_IF;
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.90;
ELSIF (NOT bTmrMeltPyro_FaultChA) AND (NOT bTmrMeltPyro_FaultChB) AND bTmrMeltPyro_FaultChC THEN
    IF iTmrMeltPyro_VoteMode = 3 THEN
        lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_PrevVoted - (0.5 * (lrMeltPyro_ChA_degC + lrMeltPyro_ChB_degC));
    END_IF;
    iTmrMeltPyro_VoteMode := 2;
    bTmrMeltPyro_TriadHealthy := (lrTmrMeltPyro_DiffAB <= (lrTmrMeltPyro_Tol * 1.5));
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.96;
    lrTmrMeltPyro_Out := (0.5 * (lrMeltPyro_ChA_degC + lrMeltPyro_ChB_degC)) + lrTmrMeltPyro_BumplessBias;
ELSIF (NOT bTmrMeltPyro_FaultChA) AND bTmrMeltPyro_FaultChB AND (NOT bTmrMeltPyro_FaultChC) THEN
    IF iTmrMeltPyro_VoteMode = 3 THEN
        lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_PrevVoted - (0.5 * (lrMeltPyro_ChA_degC + lrMeltPyro_ChC_degC));
    END_IF;
    iTmrMeltPyro_VoteMode := 2;
    bTmrMeltPyro_TriadHealthy := (lrTmrMeltPyro_DiffAC <= (lrTmrMeltPyro_Tol * 1.5));
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.96;
    lrTmrMeltPyro_Out := (0.5 * (lrMeltPyro_ChA_degC + lrMeltPyro_ChC_degC)) + lrTmrMeltPyro_BumplessBias;
ELSIF bTmrMeltPyro_FaultChA AND (NOT bTmrMeltPyro_FaultChB) AND (NOT bTmrMeltPyro_FaultChC) THEN
    IF iTmrMeltPyro_VoteMode = 3 THEN
        lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_PrevVoted - (0.5 * (lrMeltPyro_ChB_degC + lrMeltPyro_ChC_degC));
    END_IF;
    iTmrMeltPyro_VoteMode := 2;
    bTmrMeltPyro_TriadHealthy := (lrTmrMeltPyro_DiffBC <= (lrTmrMeltPyro_Tol * 1.5));
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.96;
    lrTmrMeltPyro_Out := (0.5 * (lrMeltPyro_ChB_degC + lrMeltPyro_ChC_degC)) + lrTmrMeltPyro_BumplessBias;
ELSIF (NOT bTmrMeltPyro_FaultChA) AND bTmrMeltPyro_FaultChB AND bTmrMeltPyro_FaultChC THEN
    IF iTmrMeltPyro_VoteMode >= 2 THEN
        lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_PrevVoted - lrMeltPyro_ChA_degC;
    END_IF;
    iTmrMeltPyro_VoteMode := 1;
    bTmrMeltPyro_TriadHealthy := FALSE;
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.98;
    lrTmrMeltPyro_Out := lrMeltPyro_ChA_degC + lrTmrMeltPyro_BumplessBias;
ELSIF bTmrMeltPyro_FaultChA AND (NOT bTmrMeltPyro_FaultChB) AND bTmrMeltPyro_FaultChC THEN
    IF iTmrMeltPyro_VoteMode >= 2 THEN
        lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_PrevVoted - lrMeltPyro_ChB_degC;
    END_IF;
    iTmrMeltPyro_VoteMode := 1;
    bTmrMeltPyro_TriadHealthy := FALSE;
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.98;
    lrTmrMeltPyro_Out := lrMeltPyro_ChB_degC + lrTmrMeltPyro_BumplessBias;
ELSIF bTmrMeltPyro_FaultChA AND bTmrMeltPyro_FaultChB AND (NOT bTmrMeltPyro_FaultChC) THEN
    IF iTmrMeltPyro_VoteMode >= 2 THEN
        lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_PrevVoted - lrMeltPyro_ChC_degC;
    END_IF;
    iTmrMeltPyro_VoteMode := 1;
    bTmrMeltPyro_TriadHealthy := FALSE;
    lrTmrMeltPyro_BumplessBias := lrTmrMeltPyro_BumplessBias * 0.98;
    lrTmrMeltPyro_Out := lrMeltPyro_ChC_degC + lrTmrMeltPyro_BumplessBias;
ELSE
    iTmrMeltPyro_VoteMode := 0;
    bTmrMeltPyro_TriadHealthy := FALSE;
    lrTmrMeltPyro_Out := 25.0;
END_IF;

IF bFirstScanDone THEN
    IF (lrTmrMeltPyro_Out - lrTmrMeltPyro_PrevVoted) > 120.0 THEN
        lrTmrMeltPyro_Out := lrTmrMeltPyro_PrevVoted + 120.0;
    ELSIF (lrTmrMeltPyro_Out - lrTmrMeltPyro_PrevVoted) < -120.0 THEN
        lrTmrMeltPyro_Out := lrTmrMeltPyro_PrevVoted - 120.0;
    END_IF;
END_IF;
IF lrTmrMeltPyro_Out < 0.0 THEN
    lrTmrMeltPyro_Out := 0.0;
ELSIF lrTmrMeltPyro_Out > 3200.0 THEN
    lrTmrMeltPyro_Out := 3200.0;
END_IF;
lrTmrMeltPyro_PrevVoted := lrTmrMeltPyro_Out;
lrVotedMeltTemp_degC := lrTmrMeltPyro_Out;

(* --- TRIAD 5: 2K Gap Filler Part-A Resin Manifold Pressure Triad [bar] --- *)
IF (NOT bResinPressAOk_ChA) OR (lrResinPressA_ChA_bar < -0.5) OR (lrResinPressA_ChA_bar > 160.0) THEN
    bTmrPressA_FaultChA := TRUE;
ELSIF bCmdReset AND bResinPressAOk_ChA AND (lrResinPressA_ChA_bar >= -0.5) AND (lrResinPressA_ChA_bar <= 160.0) THEN
    bTmrPressA_FaultChA := FALSE;
END_IF;
IF (NOT bResinPressAOk_ChB) OR (lrResinPressA_ChB_bar < -0.5) OR (lrResinPressA_ChB_bar > 160.0) THEN
    bTmrPressA_FaultChB := TRUE;
ELSIF bCmdReset AND bResinPressAOk_ChB AND (lrResinPressA_ChB_bar >= -0.5) AND (lrResinPressA_ChB_bar <= 160.0) THEN
    bTmrPressA_FaultChB := FALSE;
END_IF;
IF (NOT bResinPressAOk_ChC) OR (lrResinPressA_ChC_bar < -0.5) OR (lrResinPressA_ChC_bar > 160.0) THEN
    bTmrPressA_FaultChC := TRUE;
ELSIF bCmdReset AND bResinPressAOk_ChC AND (lrResinPressA_ChC_bar >= -0.5) AND (lrResinPressA_ChC_bar <= 160.0) THEN
    bTmrPressA_FaultChC := FALSE;
END_IF;

lrTmrPressA_DiffAB := ABS(lrResinPressA_ChA_bar - lrResinPressA_ChB_bar);
lrTmrPressA_DiffBC := ABS(lrResinPressA_ChB_bar - lrResinPressA_ChC_bar);
lrTmrPressA_DiffAC := ABS(lrResinPressA_ChA_bar - lrResinPressA_ChC_bar);

IF (NOT bTmrPressA_FaultChA) AND (NOT bTmrPressA_FaultChB) AND (lrTmrPressA_DiffAB > lrTmrPressA_Tol) THEN
    lrTmrPressA_DiscTimerAB_ms := lrTmrPressA_DiscTimerAB_ms + lrScanTime_ms;
ELSE
    IF lrTmrPressA_DiscTimerAB_ms > 0.0 THEN
        lrTmrPressA_DiscTimerAB_ms := lrTmrPressA_DiscTimerAB_ms - lrScanTime_ms;
        IF lrTmrPressA_DiscTimerAB_ms < 0.0 THEN
            lrTmrPressA_DiscTimerAB_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrPressA_FaultChB) AND (NOT bTmrPressA_FaultChC) AND (lrTmrPressA_DiffBC > lrTmrPressA_Tol) THEN
    lrTmrPressA_DiscTimerBC_ms := lrTmrPressA_DiscTimerBC_ms + lrScanTime_ms;
ELSE
    IF lrTmrPressA_DiscTimerBC_ms > 0.0 THEN
        lrTmrPressA_DiscTimerBC_ms := lrTmrPressA_DiscTimerBC_ms - lrScanTime_ms;
        IF lrTmrPressA_DiscTimerBC_ms < 0.0 THEN
            lrTmrPressA_DiscTimerBC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrPressA_FaultChA) AND (NOT bTmrPressA_FaultChC) AND (lrTmrPressA_DiffAC > lrTmrPressA_Tol) THEN
    lrTmrPressA_DiscTimerAC_ms := lrTmrPressA_DiscTimerAC_ms + lrScanTime_ms;
ELSE
    IF lrTmrPressA_DiscTimerAC_ms > 0.0 THEN
        lrTmrPressA_DiscTimerAC_ms := lrTmrPressA_DiscTimerAC_ms - lrScanTime_ms;
        IF lrTmrPressA_DiscTimerAC_ms < 0.0 THEN
            lrTmrPressA_DiscTimerAC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (lrTmrPressA_DiscTimerAB_ms >= lrTmrPressA_Timeout_ms) AND (lrTmrPressA_DiscTimerAC_ms >= lrTmrPressA_Timeout_ms) AND (lrTmrPressA_DiffBC <= lrTmrPressA_Tol) THEN
    bTmrPressA_FaultChA := TRUE;
END_IF;
IF (lrTmrPressA_DiscTimerAB_ms >= lrTmrPressA_Timeout_ms) AND (lrTmrPressA_DiscTimerBC_ms >= lrTmrPressA_Timeout_ms) AND (lrTmrPressA_DiffAC <= lrTmrPressA_Tol) THEN
    bTmrPressA_FaultChB := TRUE;
END_IF;
IF (lrTmrPressA_DiscTimerAC_ms >= lrTmrPressA_Timeout_ms) AND (lrTmrPressA_DiscTimerBC_ms >= lrTmrPressA_Timeout_ms) AND (lrTmrPressA_DiffAB <= lrTmrPressA_Tol) THEN
    bTmrPressA_FaultChC := TRUE;
END_IF;

IF (NOT bTmrPressA_FaultChA) AND (NOT bTmrPressA_FaultChB) AND (NOT bTmrPressA_FaultChC) THEN
    iTmrPressA_VoteMode := 3;
    bTmrPressA_TriadHealthy := TRUE;
    (* Exact 3-channel median selection [bar] *)
    IF ((lrResinPressA_ChA_bar >= lrResinPressA_ChB_bar) AND (lrResinPressA_ChA_bar <= lrResinPressA_ChC_bar)) OR ((lrResinPressA_ChA_bar <= lrResinPressA_ChB_bar) AND (lrResinPressA_ChA_bar >= lrResinPressA_ChC_bar)) THEN
        lrTmrPressA_Out := lrResinPressA_ChA_bar;
    ELSIF ((lrResinPressA_ChB_bar >= lrResinPressA_ChA_bar) AND (lrResinPressA_ChB_bar <= lrResinPressA_ChC_bar)) OR ((lrResinPressA_ChB_bar <= lrResinPressA_ChA_bar) AND (lrResinPressA_ChB_bar >= lrResinPressA_ChC_bar)) THEN
        lrTmrPressA_Out := lrResinPressA_ChB_bar;
    ELSE
        lrTmrPressA_Out := lrResinPressA_ChC_bar;
    END_IF;
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.90;
ELSIF (NOT bTmrPressA_FaultChA) AND (NOT bTmrPressA_FaultChB) AND bTmrPressA_FaultChC THEN
    IF iTmrPressA_VoteMode = 3 THEN
        lrTmrPressA_BumplessBias := lrTmrPressA_PrevVoted - (0.5 * (lrResinPressA_ChA_bar + lrResinPressA_ChB_bar));
    END_IF;
    iTmrPressA_VoteMode := 2;
    bTmrPressA_TriadHealthy := (lrTmrPressA_DiffAB <= (lrTmrPressA_Tol * 1.5));
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.96;
    lrTmrPressA_Out := (0.5 * (lrResinPressA_ChA_bar + lrResinPressA_ChB_bar)) + lrTmrPressA_BumplessBias;
ELSIF (NOT bTmrPressA_FaultChA) AND bTmrPressA_FaultChB AND (NOT bTmrPressA_FaultChC) THEN
    IF iTmrPressA_VoteMode = 3 THEN
        lrTmrPressA_BumplessBias := lrTmrPressA_PrevVoted - (0.5 * (lrResinPressA_ChA_bar + lrResinPressA_ChC_bar));
    END_IF;
    iTmrPressA_VoteMode := 2;
    bTmrPressA_TriadHealthy := (lrTmrPressA_DiffAC <= (lrTmrPressA_Tol * 1.5));
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.96;
    lrTmrPressA_Out := (0.5 * (lrResinPressA_ChA_bar + lrResinPressA_ChC_bar)) + lrTmrPressA_BumplessBias;
ELSIF bTmrPressA_FaultChA AND (NOT bTmrPressA_FaultChB) AND (NOT bTmrPressA_FaultChC) THEN
    IF iTmrPressA_VoteMode = 3 THEN
        lrTmrPressA_BumplessBias := lrTmrPressA_PrevVoted - (0.5 * (lrResinPressA_ChB_bar + lrResinPressA_ChC_bar));
    END_IF;
    iTmrPressA_VoteMode := 2;
    bTmrPressA_TriadHealthy := (lrTmrPressA_DiffBC <= (lrTmrPressA_Tol * 1.5));
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.96;
    lrTmrPressA_Out := (0.5 * (lrResinPressA_ChB_bar + lrResinPressA_ChC_bar)) + lrTmrPressA_BumplessBias;
ELSIF (NOT bTmrPressA_FaultChA) AND bTmrPressA_FaultChB AND bTmrPressA_FaultChC THEN
    IF iTmrPressA_VoteMode >= 2 THEN
        lrTmrPressA_BumplessBias := lrTmrPressA_PrevVoted - lrResinPressA_ChA_bar;
    END_IF;
    iTmrPressA_VoteMode := 1;
    bTmrPressA_TriadHealthy := FALSE;
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.98;
    lrTmrPressA_Out := lrResinPressA_ChA_bar + lrTmrPressA_BumplessBias;
ELSIF bTmrPressA_FaultChA AND (NOT bTmrPressA_FaultChB) AND bTmrPressA_FaultChC THEN
    IF iTmrPressA_VoteMode >= 2 THEN
        lrTmrPressA_BumplessBias := lrTmrPressA_PrevVoted - lrResinPressA_ChB_bar;
    END_IF;
    iTmrPressA_VoteMode := 1;
    bTmrPressA_TriadHealthy := FALSE;
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.98;
    lrTmrPressA_Out := lrResinPressA_ChB_bar + lrTmrPressA_BumplessBias;
ELSIF bTmrPressA_FaultChA AND bTmrPressA_FaultChB AND (NOT bTmrPressA_FaultChC) THEN
    IF iTmrPressA_VoteMode >= 2 THEN
        lrTmrPressA_BumplessBias := lrTmrPressA_PrevVoted - lrResinPressA_ChC_bar;
    END_IF;
    iTmrPressA_VoteMode := 1;
    bTmrPressA_TriadHealthy := FALSE;
    lrTmrPressA_BumplessBias := lrTmrPressA_BumplessBias * 0.98;
    lrTmrPressA_Out := lrResinPressA_ChC_bar + lrTmrPressA_BumplessBias;
ELSE
    iTmrPressA_VoteMode := 0;
    bTmrPressA_TriadHealthy := FALSE;
    lrTmrPressA_Out := 0.0;
END_IF;

IF bFirstScanDone THEN
    IF (lrTmrPressA_Out - lrTmrPressA_PrevVoted) > 4.0 THEN
        lrTmrPressA_Out := lrTmrPressA_PrevVoted + 4.0;
    ELSIF (lrTmrPressA_Out - lrTmrPressA_PrevVoted) < -4.0 THEN
        lrTmrPressA_Out := lrTmrPressA_PrevVoted - 4.0;
    END_IF;
END_IF;
IF lrTmrPressA_Out < -0.5 THEN
    lrTmrPressA_Out := -0.5;
ELSIF lrTmrPressA_Out > 160.0 THEN
    lrTmrPressA_Out := 160.0;
END_IF;
lrTmrPressA_PrevVoted := lrTmrPressA_Out;
lrVotedPressA_bar := lrTmrPressA_Out;

(* --- TRIAD 6: 2K Gap Filler Part-B Hardener Manifold Pressure Triad [bar] --- *)
IF (NOT bHardenerPressBOk_ChA) OR (lrHardenerPressB_ChA_bar < -0.5) OR (lrHardenerPressB_ChA_bar > 160.0) THEN
    bTmrPressB_FaultChA := TRUE;
ELSIF bCmdReset AND bHardenerPressBOk_ChA AND (lrHardenerPressB_ChA_bar >= -0.5) AND (lrHardenerPressB_ChA_bar <= 160.0) THEN
    bTmrPressB_FaultChA := FALSE;
END_IF;
IF (NOT bHardenerPressBOk_ChB) OR (lrHardenerPressB_ChB_bar < -0.5) OR (lrHardenerPressB_ChB_bar > 160.0) THEN
    bTmrPressB_FaultChB := TRUE;
ELSIF bCmdReset AND bHardenerPressBOk_ChB AND (lrHardenerPressB_ChB_bar >= -0.5) AND (lrHardenerPressB_ChB_bar <= 160.0) THEN
    bTmrPressB_FaultChB := FALSE;
END_IF;
IF (NOT bHardenerPressBOk_ChC) OR (lrHardenerPressB_ChC_bar < -0.5) OR (lrHardenerPressB_ChC_bar > 160.0) THEN
    bTmrPressB_FaultChC := TRUE;
ELSIF bCmdReset AND bHardenerPressBOk_ChC AND (lrHardenerPressB_ChC_bar >= -0.5) AND (lrHardenerPressB_ChC_bar <= 160.0) THEN
    bTmrPressB_FaultChC := FALSE;
END_IF;

lrTmrPressB_DiffAB := ABS(lrHardenerPressB_ChA_bar - lrHardenerPressB_ChB_bar);
lrTmrPressB_DiffBC := ABS(lrHardenerPressB_ChB_bar - lrHardenerPressB_ChC_bar);
lrTmrPressB_DiffAC := ABS(lrHardenerPressB_ChA_bar - lrHardenerPressB_ChC_bar);

IF (NOT bTmrPressB_FaultChA) AND (NOT bTmrPressB_FaultChB) AND (lrTmrPressB_DiffAB > lrTmrPressB_Tol) THEN
    lrTmrPressB_DiscTimerAB_ms := lrTmrPressB_DiscTimerAB_ms + lrScanTime_ms;
ELSE
    IF lrTmrPressB_DiscTimerAB_ms > 0.0 THEN
        lrTmrPressB_DiscTimerAB_ms := lrTmrPressB_DiscTimerAB_ms - lrScanTime_ms;
        IF lrTmrPressB_DiscTimerAB_ms < 0.0 THEN
            lrTmrPressB_DiscTimerAB_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrPressB_FaultChB) AND (NOT bTmrPressB_FaultChC) AND (lrTmrPressB_DiffBC > lrTmrPressB_Tol) THEN
    lrTmrPressB_DiscTimerBC_ms := lrTmrPressB_DiscTimerBC_ms + lrScanTime_ms;
ELSE
    IF lrTmrPressB_DiscTimerBC_ms > 0.0 THEN
        lrTmrPressB_DiscTimerBC_ms := lrTmrPressB_DiscTimerBC_ms - lrScanTime_ms;
        IF lrTmrPressB_DiscTimerBC_ms < 0.0 THEN
            lrTmrPressB_DiscTimerBC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (NOT bTmrPressB_FaultChA) AND (NOT bTmrPressB_FaultChC) AND (lrTmrPressB_DiffAC > lrTmrPressB_Tol) THEN
    lrTmrPressB_DiscTimerAC_ms := lrTmrPressB_DiscTimerAC_ms + lrScanTime_ms;
ELSE
    IF lrTmrPressB_DiscTimerAC_ms > 0.0 THEN
        lrTmrPressB_DiscTimerAC_ms := lrTmrPressB_DiscTimerAC_ms - lrScanTime_ms;
        IF lrTmrPressB_DiscTimerAC_ms < 0.0 THEN
            lrTmrPressB_DiscTimerAC_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

IF (lrTmrPressB_DiscTimerAB_ms >= lrTmrPressB_Timeout_ms) AND (lrTmrPressB_DiscTimerAC_ms >= lrTmrPressB_Timeout_ms) AND (lrTmrPressB_DiffBC <= lrTmrPressB_Tol) THEN
    bTmrPressB_FaultChA := TRUE;
END_IF;
IF (lrTmrPressB_DiscTimerAB_ms >= lrTmrPressB_Timeout_ms) AND (lrTmrPressB_DiscTimerBC_ms >= lrTmrPressB_Timeout_ms) AND (lrTmrPressB_DiffAC <= lrTmrPressB_Tol) THEN
    bTmrPressB_FaultChB := TRUE;
END_IF;
IF (lrTmrPressB_DiscTimerAC_ms >= lrTmrPressB_Timeout_ms) AND (lrTmrPressB_DiscTimerBC_ms >= lrTmrPressB_Timeout_ms) AND (lrTmrPressB_DiffAB <= lrTmrPressB_Tol) THEN
    bTmrPressB_FaultChC := TRUE;
END_IF;

IF (NOT bTmrPressB_FaultChA) AND (NOT bTmrPressB_FaultChB) AND (NOT bTmrPressB_FaultChC) THEN
    iTmrPressB_VoteMode := 3;
    bTmrPressB_TriadHealthy := TRUE;
    (* Exact 3-channel median selection [bar] *)
    IF ((lrHardenerPressB_ChA_bar >= lrHardenerPressB_ChB_bar) AND (lrHardenerPressB_ChA_bar <= lrHardenerPressB_ChC_bar)) OR ((lrHardenerPressB_ChA_bar <= lrHardenerPressB_ChB_bar) AND (lrHardenerPressB_ChA_bar >= lrHardenerPressB_ChC_bar)) THEN
        lrTmrPressB_Out := lrHardenerPressB_ChA_bar;
    ELSIF ((lrHardenerPressB_ChB_bar >= lrHardenerPressB_ChA_bar) AND (lrHardenerPressB_ChB_bar <= lrHardenerPressB_ChC_bar)) OR ((lrHardenerPressB_ChB_bar <= lrHardenerPressB_ChA_bar) AND (lrHardenerPressB_ChB_bar >= lrHardenerPressB_ChC_bar)) THEN
        lrTmrPressB_Out := lrHardenerPressB_ChB_bar;
    ELSE
        lrTmrPressB_Out := lrHardenerPressB_ChC_bar;
    END_IF;
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.90;
ELSIF (NOT bTmrPressB_FaultChA) AND (NOT bTmrPressB_FaultChB) AND bTmrPressB_FaultChC THEN
    IF iTmrPressB_VoteMode = 3 THEN
        lrTmrPressB_BumplessBias := lrTmrPressB_PrevVoted - (0.5 * (lrHardenerPressB_ChA_bar + lrHardenerPressB_ChB_bar));
    END_IF;
    iTmrPressB_VoteMode := 2;
    bTmrPressB_TriadHealthy := (lrTmrPressB_DiffAB <= (lrTmrPressB_Tol * 1.5));
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.96;
    lrTmrPressB_Out := (0.5 * (lrHardenerPressB_ChA_bar + lrHardenerPressB_ChB_bar)) + lrTmrPressB_BumplessBias;
ELSIF (NOT bTmrPressB_FaultChA) AND bTmrPressB_FaultChB AND (NOT bTmrPressB_FaultChC) THEN
    IF iTmrPressB_VoteMode = 3 THEN
        lrTmrPressB_BumplessBias := lrTmrPressB_PrevVoted - (0.5 * (lrHardenerPressB_ChA_bar + lrHardenerPressB_ChC_bar));
    END_IF;
    iTmrPressB_VoteMode := 2;
    bTmrPressB_TriadHealthy := (lrTmrPressB_DiffAC <= (lrTmrPressB_Tol * 1.5));
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.96;
    lrTmrPressB_Out := (0.5 * (lrHardenerPressB_ChA_bar + lrHardenerPressB_ChC_bar)) + lrTmrPressB_BumplessBias;
ELSIF bTmrPressB_FaultChA AND (NOT bTmrPressB_FaultChB) AND (NOT bTmrPressB_FaultChC) THEN
    IF iTmrPressB_VoteMode = 3 THEN
        lrTmrPressB_BumplessBias := lrTmrPressB_PrevVoted - (0.5 * (lrHardenerPressB_ChB_bar + lrHardenerPressB_ChC_bar));
    END_IF;
    iTmrPressB_VoteMode := 2;
    bTmrPressB_TriadHealthy := (lrTmrPressB_DiffBC <= (lrTmrPressB_Tol * 1.5));
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.96;
    lrTmrPressB_Out := (0.5 * (lrHardenerPressB_ChB_bar + lrHardenerPressB_ChC_bar)) + lrTmrPressB_BumplessBias;
ELSIF (NOT bTmrPressB_FaultChA) AND bTmrPressB_FaultChB AND bTmrPressB_FaultChC THEN
    IF iTmrPressB_VoteMode >= 2 THEN
        lrTmrPressB_BumplessBias := lrTmrPressB_PrevVoted - lrHardenerPressB_ChA_bar;
    END_IF;
    iTmrPressB_VoteMode := 1;
    bTmrPressB_TriadHealthy := FALSE;
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.98;
    lrTmrPressB_Out := lrHardenerPressB_ChA_bar + lrTmrPressB_BumplessBias;
ELSIF bTmrPressB_FaultChA AND (NOT bTmrPressB_FaultChB) AND bTmrPressB_FaultChC THEN
    IF iTmrPressB_VoteMode >= 2 THEN
        lrTmrPressB_BumplessBias := lrTmrPressB_PrevVoted - lrHardenerPressB_ChB_bar;
    END_IF;
    iTmrPressB_VoteMode := 1;
    bTmrPressB_TriadHealthy := FALSE;
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.98;
    lrTmrPressB_Out := lrHardenerPressB_ChB_bar + lrTmrPressB_BumplessBias;
ELSIF bTmrPressB_FaultChA AND bTmrPressB_FaultChB AND (NOT bTmrPressB_FaultChC) THEN
    IF iTmrPressB_VoteMode >= 2 THEN
        lrTmrPressB_BumplessBias := lrTmrPressB_PrevVoted - lrHardenerPressB_ChC_bar;
    END_IF;
    iTmrPressB_VoteMode := 1;
    bTmrPressB_TriadHealthy := FALSE;
    lrTmrPressB_BumplessBias := lrTmrPressB_BumplessBias * 0.98;
    lrTmrPressB_Out := lrHardenerPressB_ChC_bar + lrTmrPressB_BumplessBias;
ELSE
    iTmrPressB_VoteMode := 0;
    bTmrPressB_TriadHealthy := FALSE;
    lrTmrPressB_Out := 0.0;
END_IF;

IF bFirstScanDone THEN
    IF (lrTmrPressB_Out - lrTmrPressB_PrevVoted) > 4.0 THEN
        lrTmrPressB_Out := lrTmrPressB_PrevVoted + 4.0;
    ELSIF (lrTmrPressB_Out - lrTmrPressB_PrevVoted) < -4.0 THEN
        lrTmrPressB_Out := lrTmrPressB_PrevVoted - 4.0;
    END_IF;
END_IF;
IF lrTmrPressB_Out < -0.5 THEN
    lrTmrPressB_Out := -0.5;
ELSIF lrTmrPressB_Out > 160.0 THEN
    lrTmrPressB_Out := 160.0;
END_IF;
lrTmrPressB_PrevVoted := lrTmrPressB_Out;
lrVotedPressB_bar := lrTmrPressB_Out;

(* ============================================================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES 8x8 CYBER-PHYSICAL STATE-SPACE OBSERVER                                          *)
(* STATES: [MeltTemp, KeyholeDepth, BusbarDiff, FocusErr, PressA, PressB, MixerTemp, ClampDeflect]            *)
(* ============================================================================================================ *)
(* --- FIRST-SCAN INITIALIZATION OF 8x8 STATE-SPACE & MPC COST MATRICES --- *)
IF NOT bFirstScanDone THEN
    (* Nominal discrete system dynamics A [dimless] *)
    matA_Nom[1,1] := 0.9420; matA_Nom[1,2] := 0.0185; matA_Nom[1,3] := 0.0320; matA_Nom[1,4] := -0.0045; matA_Nom[1,5] := 0.0000; matA_Nom[1,6] := 0.0000; matA_Nom[1,7] := 0.0000; matA_Nom[1,8] := 0.0012; 
    matA_Nom[2,1] := 0.0240; matA_Nom[2,2] := 0.9150; matA_Nom[2,3] := 0.0085; matA_Nom[2,4] := -0.0120; matA_Nom[2,5] := 0.0000; matA_Nom[2,6] := 0.0000; matA_Nom[2,7] := 0.0000; matA_Nom[2,8] := 0.0035; 
    matA_Nom[3,1] := 0.0190; matA_Nom[3,2] := 0.0060; matA_Nom[3,3] := 0.9680; matA_Nom[3,4] := -0.0015; matA_Nom[3,5] := 0.0000; matA_Nom[3,6] := 0.0000; matA_Nom[3,7] := 0.0000; matA_Nom[3,8] := 0.0008; 
    matA_Nom[4,1] := -0.0012; matA_Nom[4,2] := 0.0008; matA_Nom[4,3] := 0.0022; matA_Nom[4,4] := 0.8650; matA_Nom[4,5] := 0.0000; matA_Nom[4,6] := 0.0000; matA_Nom[4,7] := 0.0000; matA_Nom[4,8] := 0.0140; 
    matA_Nom[5,1] := 0.0000; matA_Nom[5,2] := 0.0000; matA_Nom[5,3] := 0.0000; matA_Nom[5,4] := 0.0000; matA_Nom[5,5] := 0.9350; matA_Nom[5,6] := 0.0120; matA_Nom[5,7] := -0.0180; matA_Nom[5,8] := 0.0000; 
    matA_Nom[6,1] := 0.0000; matA_Nom[6,2] := 0.0000; matA_Nom[6,3] := 0.0000; matA_Nom[6,4] := 0.0000; matA_Nom[6,5] := 0.0120; matA_Nom[6,6] := 0.9350; matA_Nom[6,7] := -0.0180; matA_Nom[6,8] := 0.0000; 
    matA_Nom[7,1] := 0.0000; matA_Nom[7,2] := 0.0000; matA_Nom[7,3] := 0.0000; matA_Nom[7,4] := 0.0000; matA_Nom[7,5] := 0.0025; matA_Nom[7,6] := 0.0025; matA_Nom[7,7] := 0.9880; matA_Nom[7,8] := 0.0000; 
    matA_Nom[8,1] := 0.0002; matA_Nom[8,2] := 0.0000; matA_Nom[8,3] := 0.0005; matA_Nom[8,4] := 0.0010; matA_Nom[8,5] := 0.0000; matA_Nom[8,6] := 0.0000; matA_Nom[8,7] := 0.0000; matA_Nom[8,8] := 0.9100; 

    (* Nominal discrete control input matrix B [phys/u] *)
    matB_Nom[1,1] := 38.5000; matB_Nom[1,2] := -0.0420; matB_Nom[1,3] := -1.8500; matB_Nom[1,4] := -0.1800; matB_Nom[1,5] := 0.0000; matB_Nom[1,6] := 0.0000; matB_Nom[1,7] := 0.0000; matB_Nom[1,8] := 0.0500; 
    matB_Nom[2,1] := 42.0000; matB_Nom[2,2] := -0.0550; matB_Nom[2,3] := -2.4000; matB_Nom[2,4] := 0.1200; matB_Nom[2,5] := 0.0000; matB_Nom[2,6] := 0.0000; matB_Nom[2,7] := 0.0000; matB_Nom[2,8] := 0.1500; 
    matB_Nom[3,1] := 6.8000; matB_Nom[3,2] := -0.0150; matB_Nom[3,3] := -0.2500; matB_Nom[3,4] := -0.0800; matB_Nom[3,5] := 0.0000; matB_Nom[3,6] := 0.0000; matB_Nom[3,7] := 0.0000; matB_Nom[3,8] := 0.0400; 
    matB_Nom[4,1] := 0.4500; matB_Nom[4,2] := 0.0040; matB_Nom[4,3] := 18.5000; matB_Nom[4,4] := 0.0100; matB_Nom[4,5] := 0.0000; matB_Nom[4,6] := 0.0000; matB_Nom[4,7] := 0.0000; matB_Nom[4,8] := -0.2200; 
    matB_Nom[5,1] := 0.0000; matB_Nom[5,2] := 0.0000; matB_Nom[5,3] := 0.0000; matB_Nom[5,4] := 0.0000; matB_Nom[5,5] := 0.0850; matB_Nom[5,6] := 0.0080; matB_Nom[5,7] := -0.0120; matB_Nom[5,8] := 0.0000; 
    matB_Nom[6,1] := 0.0000; matB_Nom[6,2] := 0.0000; matB_Nom[6,3] := 0.0000; matB_Nom[6,4] := 0.0000; matB_Nom[6,5] := 0.0080; matB_Nom[6,6] := 0.0850; matB_Nom[6,7] := -0.0120; matB_Nom[6,8] := 0.0000; 
    matB_Nom[7,1] := 0.0000; matB_Nom[7,2] := 0.0000; matB_Nom[7,3] := 0.0000; matB_Nom[7,4] := 0.0000; matB_Nom[7,5] := 0.0015; matB_Nom[7,6] := 0.0015; matB_Nom[7,7] := 0.0450; matB_Nom[7,8] := 0.0000; 
    matB_Nom[8,1] := 0.0000; matB_Nom[8,2] := 0.0000; matB_Nom[8,3] := 0.0000; matB_Nom[8,4] := 0.0000; matB_Nom[8,5] := 0.0000; matB_Nom[8,6] := 0.0000; matB_Nom[8,7] := 0.0000; matB_Nom[8,8] := 0.0320; 

    (* State observation matrix C [y/x] *)
    matC_Obs[1,1] := 1.0000; matC_Obs[1,2] := 0.0120; matC_Obs[1,3] := 0.0450; matC_Obs[1,4] := 0.0000; matC_Obs[1,5] := 0.0000; matC_Obs[1,6] := 0.0000; matC_Obs[1,7] := 0.0000; matC_Obs[1,8] := 0.0000; 
    matC_Obs[2,1] := 0.0080; matC_Obs[2,2] := 1.0000; matC_Obs[2,3] := 0.0000; matC_Obs[2,4] := -0.1500; matC_Obs[2,5] := 0.0000; matC_Obs[2,6] := 0.0000; matC_Obs[2,7] := 0.0000; matC_Obs[2,8] := 0.0000; 
    matC_Obs[3,1] := 0.0250; matC_Obs[3,2] := 0.0000; matC_Obs[3,3] := 1.0000; matC_Obs[3,4] := 0.0000; matC_Obs[3,5] := 0.0000; matC_Obs[3,6] := 0.0000; matC_Obs[3,7] := 0.0000; matC_Obs[3,8] := 0.0000; 
    matC_Obs[4,1] := 0.0000; matC_Obs[4,2] := 0.0000; matC_Obs[4,3] := 0.0000; matC_Obs[4,4] := 1.0000; matC_Obs[4,5] := 0.0000; matC_Obs[4,6] := 0.0000; matC_Obs[4,7] := 0.0000; matC_Obs[4,8] := 0.0800; 
    matC_Obs[5,1] := 0.0000; matC_Obs[5,2] := 0.0000; matC_Obs[5,3] := 0.0000; matC_Obs[5,4] := 0.0000; matC_Obs[5,5] := 1.0000; matC_Obs[5,6] := 0.0050; matC_Obs[5,7] := 0.0000; matC_Obs[5,8] := 0.0000; 
    matC_Obs[6,1] := 0.0000; matC_Obs[6,2] := 0.0000; matC_Obs[6,3] := 0.0000; matC_Obs[6,4] := 0.0000; matC_Obs[6,5] := 0.0050; matC_Obs[6,6] := 1.0000; matC_Obs[6,7] := 0.0000; matC_Obs[6,8] := 0.0000; 
    matC_Obs[7,1] := 0.0000; matC_Obs[7,2] := 0.0000; matC_Obs[7,3] := 0.0000; matC_Obs[7,4] := 0.0000; matC_Obs[7,5] := 0.0000; matC_Obs[7,6] := 0.0000; matC_Obs[7,7] := 1.0000; matC_Obs[7,8] := 0.0000; 
    matC_Obs[8,1] := 0.0000; matC_Obs[8,2] := 0.0000; matC_Obs[8,3] := 0.0000; matC_Obs[8,4] := 0.0000; matC_Obs[8,5] := 0.0000; matC_Obs[8,6] := 0.0000; matC_Obs[8,7] := 0.0000; matC_Obs[8,8] := 1.0000; 

    (* Direct feedthrough matrix D [y/u] *)
    matD_Obs[1,1] := 0.1200; matD_Obs[1,2] := 0.0000; matD_Obs[1,3] := 0.0000; matD_Obs[1,4] := -0.0050; matD_Obs[1,5] := 0.0000; matD_Obs[1,6] := 0.0000; matD_Obs[1,7] := 0.0000; matD_Obs[1,8] := 0.0000; 
    matD_Obs[2,1] := 0.2500; matD_Obs[2,2] := -0.0020; matD_Obs[2,3] := -0.0500; matD_Obs[2,4] := 0.0000; matD_Obs[2,5] := 0.0000; matD_Obs[2,6] := 0.0000; matD_Obs[2,7] := 0.0000; matD_Obs[2,8] := 0.0000; 
    matD_Obs[3,1] := 0.0150; matD_Obs[3,2] := 0.0000; matD_Obs[3,3] := 0.0000; matD_Obs[3,4] := 0.0000; matD_Obs[3,5] := 0.0000; matD_Obs[3,6] := 0.0000; matD_Obs[3,7] := 0.0000; matD_Obs[3,8] := 0.0000; 
    matD_Obs[4,1] := 0.0000; matD_Obs[4,2] := 0.0000; matD_Obs[4,3] := 0.1000; matD_Obs[4,4] := 0.0000; matD_Obs[4,5] := 0.0000; matD_Obs[4,6] := 0.0000; matD_Obs[4,7] := 0.0000; matD_Obs[4,8] := 0.0000; 
    matD_Obs[5,1] := 0.0000; matD_Obs[5,2] := 0.0000; matD_Obs[5,3] := 0.0000; matD_Obs[5,4] := 0.0000; matD_Obs[5,5] := 0.0040; matD_Obs[5,6] := 0.0000; matD_Obs[5,7] := 0.0000; matD_Obs[5,8] := 0.0000; 
    matD_Obs[6,1] := 0.0000; matD_Obs[6,2] := 0.0000; matD_Obs[6,3] := 0.0000; matD_Obs[6,4] := 0.0000; matD_Obs[6,5] := 0.0000; matD_Obs[6,6] := 0.0040; matD_Obs[6,7] := 0.0000; matD_Obs[6,8] := 0.0000; 
    matD_Obs[7,1] := 0.0000; matD_Obs[7,2] := 0.0000; matD_Obs[7,3] := 0.0000; matD_Obs[7,4] := 0.0000; matD_Obs[7,5] := 0.0000; matD_Obs[7,6] := 0.0000; matD_Obs[7,7] := 0.0020; matD_Obs[7,8] := 0.0000; 
    matD_Obs[8,1] := 0.0000; matD_Obs[8,2] := 0.0000; matD_Obs[8,3] := 0.0000; matD_Obs[8,4] := 0.0000; matD_Obs[8,5] := 0.0000; matD_Obs[8,6] := 0.0000; matD_Obs[8,7] := 0.0000; matD_Obs[8,8] := 0.0050; 

    (* Luenberger observer innovation gain L [x/y] *)
    matL_Gain[1,1] := 0.2850; matL_Gain[1,2] := 0.0150; matL_Gain[1,3] := 0.0220; matL_Gain[1,4] := -0.0040; matL_Gain[1,5] := 0.0000; matL_Gain[1,6] := 0.0000; matL_Gain[1,7] := 0.0000; matL_Gain[1,8] := 0.0000; 
    matL_Gain[2,1] := 0.0180; matL_Gain[2,2] := 0.3100; matL_Gain[2,3] := 0.0050; matL_Gain[2,4] := -0.0120; matL_Gain[2,5] := 0.0000; matL_Gain[2,6] := 0.0000; matL_Gain[2,7] := 0.0000; matL_Gain[2,8] := 0.0000; 
    matL_Gain[3,1] := 0.0120; matL_Gain[3,2] := 0.0040; matL_Gain[3,3] := 0.2450; matL_Gain[3,4] := 0.0000; matL_Gain[3,5] := 0.0000; matL_Gain[3,6] := 0.0000; matL_Gain[3,7] := 0.0000; matL_Gain[3,8] := 0.0000; 
    matL_Gain[4,1] := 0.0000; matL_Gain[4,2] := -0.0020; matL_Gain[4,3] := 0.0000; matL_Gain[4,4] := 0.3400; matL_Gain[4,5] := 0.0000; matL_Gain[4,6] := 0.0000; matL_Gain[4,7] := 0.0000; matL_Gain[4,8] := 0.0150; 
    matL_Gain[5,1] := 0.0000; matL_Gain[5,2] := 0.0000; matL_Gain[5,3] := 0.0000; matL_Gain[5,4] := 0.0000; matL_Gain[5,5] := 0.2950; matL_Gain[5,6] := 0.0100; matL_Gain[5,7] := -0.0050; matL_Gain[5,8] := 0.0000; 
    matL_Gain[6,1] := 0.0000; matL_Gain[6,2] := 0.0000; matL_Gain[6,3] := 0.0000; matL_Gain[6,4] := 0.0000; matL_Gain[6,5] := 0.0100; matL_Gain[6,6] := 0.2950; matL_Gain[6,7] := -0.0050; matL_Gain[6,8] := 0.0000; 
    matL_Gain[7,1] := 0.0000; matL_Gain[7,2] := 0.0000; matL_Gain[7,3] := 0.0000; matL_Gain[7,4] := 0.0000; matL_Gain[7,5] := 0.0020; matL_Gain[7,6] := 0.0020; matL_Gain[7,7] := 0.2200; matL_Gain[7,8] := 0.0000; 
    matL_Gain[8,1] := 0.0000; matL_Gain[8,2] := 0.0000; matL_Gain[8,3] := 0.0000; matL_Gain[8,4] := 0.0020; matL_Gain[8,5] := 0.0000; matL_Gain[8,6] := 0.0000; matL_Gain[8,7] := 0.0000; matL_Gain[8,8] := 0.2750; 

    (* MPC State Penalty Matrix Q, Terminal Cost P, Input Suppression R *)
    matQ_State[1,1] := 0.0085; matP_Term[1,1] := 0.0240; matR_Input[1,1] := 1.8000;
    matQ_State[1,2] := 0.0008; matP_Term[1,2] := 0.0020; matR_Input[1,2] := 0.0000;
    matQ_State[1,3] := 0.0000; matP_Term[1,3] := 0.0000; matR_Input[1,3] := 0.0000;
    matQ_State[1,4] := 0.0000; matP_Term[1,4] := 0.0000; matR_Input[1,4] := 0.0000;
    matQ_State[1,5] := 0.0000; matP_Term[1,5] := 0.0000; matR_Input[1,5] := 0.0000;
    matQ_State[1,6] := 0.0000; matP_Term[1,6] := 0.0000; matR_Input[1,6] := 0.0000;
    matQ_State[1,7] := 0.0000; matP_Term[1,7] := 0.0000; matR_Input[1,7] := 0.0000;
    matQ_State[1,8] := 0.0000; matP_Term[1,8] := 0.0000; matR_Input[1,8] := 0.0000;
    matQ_State[2,1] := 0.0008; matP_Term[2,1] := 0.0020; matR_Input[2,1] := 0.0000;
    matQ_State[2,2] := 0.0140; matP_Term[2,2] := 0.0420; matR_Input[2,2] := 0.0012;
    matQ_State[2,3] := 0.0000; matP_Term[2,3] := 0.0000; matR_Input[2,3] := 0.0000;
    matQ_State[2,4] := 0.0000; matP_Term[2,4] := 0.0000; matR_Input[2,4] := 0.0000;
    matQ_State[2,5] := 0.0000; matP_Term[2,5] := 0.0000; matR_Input[2,5] := 0.0000;
    matQ_State[2,6] := 0.0000; matP_Term[2,6] := 0.0000; matR_Input[2,6] := 0.0000;
    matQ_State[2,7] := 0.0000; matP_Term[2,7] := 0.0000; matR_Input[2,7] := 0.0000;
    matQ_State[2,8] := 0.0000; matP_Term[2,8] := 0.0000; matR_Input[2,8] := 0.0000;
    matQ_State[3,1] := 0.0000; matP_Term[3,1] := 0.0000; matR_Input[3,1] := 0.0000;
    matQ_State[3,2] := 0.0000; matP_Term[3,2] := 0.0000; matR_Input[3,2] := 0.0000;
    matQ_State[3,3] := 0.0020; matP_Term[3,3] := 0.0065; matR_Input[3,3] := 2.4000;
    matQ_State[3,4] := 0.0000; matP_Term[3,4] := 0.0000; matR_Input[3,4] := 0.0000;
    matQ_State[3,5] := 0.0000; matP_Term[3,5] := 0.0000; matR_Input[3,5] := 0.0000;
    matQ_State[3,6] := 0.0000; matP_Term[3,6] := 0.0000; matR_Input[3,6] := 0.0000;
    matQ_State[3,7] := 0.0000; matP_Term[3,7] := 0.0000; matR_Input[3,7] := 0.0000;
    matQ_State[3,8] := 0.0000; matP_Term[3,8] := 0.0000; matR_Input[3,8] := 0.0000;
    matQ_State[4,1] := 0.0000; matP_Term[4,1] := 0.0000; matR_Input[4,1] := 0.0000;
    matQ_State[4,2] := 0.0000; matP_Term[4,2] := 0.0000; matR_Input[4,2] := 0.0000;
    matQ_State[4,3] := 0.0000; matP_Term[4,3] := 0.0000; matR_Input[4,3] := 0.0000;
    matQ_State[4,4] := 0.0250; matP_Term[4,4] := 0.0680; matR_Input[4,4] := 0.0450;
    matQ_State[4,5] := 0.0000; matP_Term[4,5] := 0.0000; matR_Input[4,5] := 0.0000;
    matQ_State[4,6] := 0.0000; matP_Term[4,6] := 0.0000; matR_Input[4,6] := 0.0000;
    matQ_State[4,7] := 0.0000; matP_Term[4,7] := 0.0000; matR_Input[4,7] := 0.0000;
    matQ_State[4,8] := 0.0000; matP_Term[4,8] := 0.0000; matR_Input[4,8] := 0.0000;
    matQ_State[5,1] := 0.0000; matP_Term[5,1] := 0.0000; matR_Input[5,1] := 0.0000;
    matQ_State[5,2] := 0.0000; matP_Term[5,2] := 0.0000; matR_Input[5,2] := 0.0000;
    matQ_State[5,3] := 0.0000; matP_Term[5,3] := 0.0000; matR_Input[5,3] := 0.0000;
    matQ_State[5,4] := 0.0000; matP_Term[5,4] := 0.0000; matR_Input[5,4] := 0.0000;
    matQ_State[5,5] := 0.4500; matP_Term[5,5] := 1.1500; matR_Input[5,5] := 0.0085;
    matQ_State[5,6] := 0.0015; matP_Term[5,6] := 0.0040; matR_Input[5,6] := 0.0010;
    matQ_State[5,7] := 0.0000; matP_Term[5,7] := 0.0000; matR_Input[5,7] := 0.0000;
    matQ_State[5,8] := 0.0000; matP_Term[5,8] := 0.0000; matR_Input[5,8] := 0.0000;
    matQ_State[6,1] := 0.0000; matP_Term[6,1] := 0.0000; matR_Input[6,1] := 0.0000;
    matQ_State[6,2] := 0.0000; matP_Term[6,2] := 0.0000; matR_Input[6,2] := 0.0000;
    matQ_State[6,3] := 0.0000; matP_Term[6,3] := 0.0000; matR_Input[6,3] := 0.0000;
    matQ_State[6,4] := 0.0000; matP_Term[6,4] := 0.0000; matR_Input[6,4] := 0.0000;
    matQ_State[6,5] := 0.0015; matP_Term[6,5] := 0.0040; matR_Input[6,5] := 0.0010;
    matQ_State[6,6] := 0.4500; matP_Term[6,6] := 1.1500; matR_Input[6,6] := 0.0085;
    matQ_State[6,7] := 0.0000; matP_Term[6,7] := 0.0000; matR_Input[6,7] := 0.0000;
    matQ_State[6,8] := 0.0000; matP_Term[6,8] := 0.0000; matR_Input[6,8] := 0.0000;
    matQ_State[7,1] := 0.0000; matP_Term[7,1] := 0.0000; matR_Input[7,1] := 0.0000;
    matQ_State[7,2] := 0.0000; matP_Term[7,2] := 0.0000; matR_Input[7,2] := 0.0000;
    matQ_State[7,3] := 0.0000; matP_Term[7,3] := 0.0000; matR_Input[7,3] := 0.0000;
    matQ_State[7,4] := 0.0000; matP_Term[7,4] := 0.0000; matR_Input[7,4] := 0.0000;
    matQ_State[7,5] := 0.0000; matP_Term[7,5] := 0.0000; matR_Input[7,5] := 0.0000;
    matQ_State[7,6] := 0.0000; matP_Term[7,6] := 0.0000; matR_Input[7,6] := 0.0000;
    matQ_State[7,7] := 0.1800; matP_Term[7,7] := 0.5200; matR_Input[7,7] := 0.0650;
    matQ_State[7,8] := 0.0000; matP_Term[7,8] := 0.0000; matR_Input[7,8] := 0.0000;
    matQ_State[8,1] := 0.0000; matP_Term[8,1] := 0.0000; matR_Input[8,1] := 0.0000;
    matQ_State[8,2] := 0.0000; matP_Term[8,2] := 0.0000; matR_Input[8,2] := 0.0000;
    matQ_State[8,3] := 0.0000; matP_Term[8,3] := 0.0000; matR_Input[8,3] := 0.0000;
    matQ_State[8,4] := 0.0000; matP_Term[8,4] := 0.0000; matR_Input[8,4] := 0.0000;
    matQ_State[8,5] := 0.0000; matP_Term[8,5] := 0.0000; matR_Input[8,5] := 0.0000;
    matQ_State[8,6] := 0.0000; matP_Term[8,6] := 0.0000; matR_Input[8,6] := 0.0000;
    matQ_State[8,7] := 0.0000; matP_Term[8,7] := 0.0000; matR_Input[8,7] := 0.0000;
    matQ_State[8,8] := 1.2000; matP_Term[8,8] := 3.2000; matR_Input[8,8] := 0.9500;

    (* Initial state vector x[1..8] and actuator bounds u_min, u_max, du_max *)
    vecX_Est[1] := 25.0000; vecX_Next[1] := 25.0000; vecU_Act[1] := 0.0; vecU_Prev[1] := 0.0;
    vecU_Min[1] := 0.0000; vecU_Max[1] := 6.0000; vecDU_Max[1] := 0.6500;
    vecX_Est[2] := 0.0000; vecX_Next[2] := 0.0000; vecU_Act[2] := 0.0; vecU_Prev[2] := 0.0;
    vecU_Min[2] := 10.0000; vecU_Max[2] := 1200.0000; vecDU_Max[2] := 120.0000;
    vecX_Est[3] := 25.0000; vecX_Next[3] := 25.0000; vecU_Act[3] := 0.0; vecU_Prev[3] := 0.0;
    vecU_Min[3] := -3.5000; vecU_Max[3] := 3.5000; vecDU_Max[3] := 0.4500;
    vecX_Est[4] := 0.0000; vecX_Next[4] := 0.0000; vecU_Act[4] := 0.0; vecU_Prev[4] := 0.0;
    vecU_Min[4] := 0.0000; vecU_Max[4] := 100.0000; vecDU_Max[4] := 8.0000;
    vecX_Est[5] := 0.0000; vecX_Next[5] := 0.0000; vecU_Act[5] := 0.0; vecU_Prev[5] := 0.0;
    vecU_Min[5] := 0.0000; vecU_Max[5] := 180.0000; vecDU_Max[5] := 18.0000;
    vecX_Est[6] := 0.0000; vecX_Next[6] := 0.0000; vecU_Act[6] := 0.0; vecU_Prev[6] := 0.0;
    vecU_Min[6] := 0.0000; vecU_Max[6] := 180.0000; vecDU_Max[6] := 18.0000;
    vecX_Est[7] := 32.0000; vecX_Next[7] := 32.0000; vecU_Act[7] := 0.0; vecU_Prev[7] := 0.0;
    vecU_Min[7] := 0.0000; vecU_Max[7] := 100.0000; vecDU_Max[7] := 12.0000;
    vecX_Est[8] := 0.0000; vecX_Next[8] := 0.0000; vecU_Act[8] := 0.0; vecU_Prev[8] := 0.0;
    vecU_Min[8] := 0.0000; vecU_Max[8] := 8.0000; vecDU_Max[8] := 0.6500;

    (* Initialize 24-tab quality arrays and 50-module SPC circular buffers *)
    FOR iLoopIdx := 1 TO 24 DO
        arrTabEnergy_J[iLoopIdx] := 0.0;
        arrTabDepth_um[iLoopIdx] := 0.0;
        arrTabPass[iLoopIdx] := FALSE;
        arrAlmActive[iLoopIdx] := FALSE;
        arrAlmLatched[iLoopIdx] := FALSE;
        arrAlmAcked[iLoopIdx] := TRUE;
        arrAlmShelved[iLoopIdx] := FALSE;
        arrAlmTier[iLoopIdx] := 0;
        arrAlmPriority[iLoopIdx] := 4;
        arrAlmOnDelay_ms[iLoopIdx] := 0.0;
        arrAlmOffDelay_ms[iLoopIdx] := 0.0;
        arrAlmShelveTimer_ms[iLoopIdx] := 0.0;
        arrAlmEscalateTimer_ms[iLoopIdx] := 0.0;
    END_FOR;
    FOR iLoopIdx := 1 TO 50 DO
        arrSpcDepth_um[iLoopIdx] := 1450.0;
        arrSpcEnergy_J[iLoopIdx] := 168.0;
        arrSpcMeltTemp_degC[iLoopIdx] := 1380.0;
        arrSpcBeadMass_g[iLoopIdx] := 185.0;
        arrSpcMixRatio_pct[iLoopIdx] := 0.0;
        arrSpcClampForce_kN[iLoopIdx] := 12.5;
    END_FOR;
    bFirstScanDone := TRUE;
END_IF;

(* --- FIRST-PRINCIPLES NONLINEAR COUPLING & GAIN SCHEDULING --- *)
(* 1. 1070 nm Fiber Laser Keyhole Absorption Efficiency eta(T_melt, BackReflection) *)
IF lrVotedLaserPwr_kW > 0.25 THEN
    lrKeyholeEfficiencyEta := 0.86 - (0.28 * (lrBackReflection_W / (lrVotedLaserPwr_kW * 1000.0)));
ELSE
    lrKeyholeEfficiencyEta := 0.55;
END_IF;
IF lrKeyholeEfficiencyEta < 0.35 THEN
    lrKeyholeEfficiencyEta := 0.35;
ELSIF lrKeyholeEfficiencyEta > 0.94 THEN
    lrKeyholeEfficiencyEta := 0.94;
END_IF;

(* 2. Copper/Aluminum Busbar Intermetallic Thermal Coupling Factor alpha(T_seam) *)
lrThermalCouplingAlpha := 1.0 + (0.0018 * (lrBusbarSeamTemp_degC - 25.0));
IF lrThermalCouplingAlpha < 0.85 THEN
    lrThermalCouplingAlpha := 0.85;
ELSIF lrThermalCouplingAlpha > 1.35 THEN
    lrThermalCouplingAlpha := 1.35;
END_IF;

(* 3. Arrhenius Polyurethane Gap Filler Viscosity Model mu(T_mixer) [Pa*s] *)
lrViscosityArrheniusFactor := EXP(0.032 * (35.0 - lrPasteMixerTemp_degC));
IF lrViscosityArrheniusFactor < 0.45 THEN
    lrViscosityArrheniusFactor := 0.45;
ELSIF lrViscosityArrheniusFactor > 2.40 THEN
    lrViscosityArrheniusFactor := 2.40;
END_IF;
lrObsViscosity_Pas := 12.5 * lrViscosityArrheniusFactor;

(* --- EXPLICIT GAIN-SCHEDULED STATE-SPACE MATRICES A(k) AND B(k) (8x8) --- *)
matA_Dyn[1,1] := matA_Nom[1,1] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[1,2] := matA_Nom[1,2] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[1,3] := matA_Nom[1,3] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[1,4] := matA_Nom[1,4];
matA_Dyn[1,5] := matA_Nom[1,5];
matA_Dyn[1,6] := matA_Nom[1,6];
matA_Dyn[1,7] := matA_Nom[1,7];
matA_Dyn[1,8] := matA_Nom[1,8];
matA_Dyn[2,1] := matA_Nom[2,1] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[2,2] := matA_Nom[2,2] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[2,3] := matA_Nom[2,3] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[2,4] := matA_Nom[2,4];
matA_Dyn[2,5] := matA_Nom[2,5];
matA_Dyn[2,6] := matA_Nom[2,6];
matA_Dyn[2,7] := matA_Nom[2,7];
matA_Dyn[2,8] := matA_Nom[2,8];
matA_Dyn[3,1] := matA_Nom[3,1] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[3,2] := matA_Nom[3,2] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[3,3] := matA_Nom[3,3] * (0.95 + 0.05 * lrThermalCouplingAlpha);
matA_Dyn[3,4] := matA_Nom[3,4];
matA_Dyn[3,5] := matA_Nom[3,5];
matA_Dyn[3,6] := matA_Nom[3,6];
matA_Dyn[3,7] := matA_Nom[3,7];
matA_Dyn[3,8] := matA_Nom[3,8];
matA_Dyn[4,1] := matA_Nom[4,1];
matA_Dyn[4,2] := matA_Nom[4,2];
matA_Dyn[4,3] := matA_Nom[4,3];
matA_Dyn[4,4] := matA_Nom[4,4];
matA_Dyn[4,5] := matA_Nom[4,5];
matA_Dyn[4,6] := matA_Nom[4,6];
matA_Dyn[4,7] := matA_Nom[4,7];
matA_Dyn[4,8] := matA_Nom[4,8];
matA_Dyn[5,1] := matA_Nom[5,1];
matA_Dyn[5,2] := matA_Nom[5,2];
matA_Dyn[5,3] := matA_Nom[5,3];
matA_Dyn[5,4] := matA_Nom[5,4];
matA_Dyn[5,5] := matA_Nom[5,5] * (0.92 + 0.08 * lrViscosityArrheniusFactor);
matA_Dyn[5,6] := matA_Nom[5,6] * (0.92 + 0.08 * lrViscosityArrheniusFactor);
matA_Dyn[5,7] := matA_Nom[5,7];
matA_Dyn[5,8] := matA_Nom[5,8];
matA_Dyn[6,1] := matA_Nom[6,1];
matA_Dyn[6,2] := matA_Nom[6,2];
matA_Dyn[6,3] := matA_Nom[6,3];
matA_Dyn[6,4] := matA_Nom[6,4];
matA_Dyn[6,5] := matA_Nom[6,5] * (0.92 + 0.08 * lrViscosityArrheniusFactor);
matA_Dyn[6,6] := matA_Nom[6,6] * (0.92 + 0.08 * lrViscosityArrheniusFactor);
matA_Dyn[6,7] := matA_Nom[6,7];
matA_Dyn[6,8] := matA_Nom[6,8];
matA_Dyn[7,1] := matA_Nom[7,1];
matA_Dyn[7,2] := matA_Nom[7,2];
matA_Dyn[7,3] := matA_Nom[7,3];
matA_Dyn[7,4] := matA_Nom[7,4];
matA_Dyn[7,5] := matA_Nom[7,5];
matA_Dyn[7,6] := matA_Nom[7,6];
matA_Dyn[7,7] := matA_Nom[7,7];
matA_Dyn[7,8] := matA_Nom[7,8];
matA_Dyn[8,1] := matA_Nom[8,1];
matA_Dyn[8,2] := matA_Nom[8,2];
matA_Dyn[8,3] := matA_Nom[8,3];
matA_Dyn[8,4] := matA_Nom[8,4];
matA_Dyn[8,5] := matA_Nom[8,5];
matA_Dyn[8,6] := matA_Nom[8,6];
matA_Dyn[8,7] := matA_Nom[8,7];
matA_Dyn[8,8] := matA_Nom[8,8];

matB_Dyn[1,1] := matB_Nom[1,1] * (lrKeyholeEfficiencyEta / 0.82) * lrThermalCouplingAlpha;
matB_Dyn[1,2] := matB_Nom[1,2];
matB_Dyn[1,3] := matB_Nom[1,3];
matB_Dyn[1,4] := matB_Nom[1,4];
matB_Dyn[1,5] := matB_Nom[1,5];
matB_Dyn[1,6] := matB_Nom[1,6];
matB_Dyn[1,7] := matB_Nom[1,7];
matB_Dyn[1,8] := matB_Nom[1,8];
matB_Dyn[2,1] := matB_Nom[2,1] * (lrKeyholeEfficiencyEta / 0.82) * lrThermalCouplingAlpha;
matB_Dyn[2,2] := matB_Nom[2,2];
matB_Dyn[2,3] := matB_Nom[2,3];
matB_Dyn[2,4] := matB_Nom[2,4];
matB_Dyn[2,5] := matB_Nom[2,5];
matB_Dyn[2,6] := matB_Nom[2,6];
matB_Dyn[2,7] := matB_Nom[2,7];
matB_Dyn[2,8] := matB_Nom[2,8];
matB_Dyn[3,1] := matB_Nom[3,1];
matB_Dyn[3,2] := matB_Nom[3,2];
matB_Dyn[3,3] := matB_Nom[3,3];
matB_Dyn[3,4] := matB_Nom[3,4];
matB_Dyn[3,5] := matB_Nom[3,5];
matB_Dyn[3,6] := matB_Nom[3,6];
matB_Dyn[3,7] := matB_Nom[3,7];
matB_Dyn[3,8] := matB_Nom[3,8];
matB_Dyn[4,1] := matB_Nom[4,1];
matB_Dyn[4,2] := matB_Nom[4,2];
matB_Dyn[4,3] := matB_Nom[4,3];
matB_Dyn[4,4] := matB_Nom[4,4];
matB_Dyn[4,5] := matB_Nom[4,5];
matB_Dyn[4,6] := matB_Nom[4,6];
matB_Dyn[4,7] := matB_Nom[4,7];
matB_Dyn[4,8] := matB_Nom[4,8];
matB_Dyn[5,1] := matB_Nom[5,1];
matB_Dyn[5,2] := matB_Nom[5,2];
matB_Dyn[5,3] := matB_Nom[5,3];
matB_Dyn[5,4] := matB_Nom[5,4];
matB_Dyn[5,5] := matB_Nom[5,5] * lrViscosityArrheniusFactor;
matB_Dyn[5,6] := matB_Nom[5,6] * lrViscosityArrheniusFactor;
matB_Dyn[5,7] := matB_Nom[5,7];
matB_Dyn[5,8] := matB_Nom[5,8];
matB_Dyn[6,1] := matB_Nom[6,1];
matB_Dyn[6,2] := matB_Nom[6,2];
matB_Dyn[6,3] := matB_Nom[6,3];
matB_Dyn[6,4] := matB_Nom[6,4];
matB_Dyn[6,5] := matB_Nom[6,5] * lrViscosityArrheniusFactor;
matB_Dyn[6,6] := matB_Nom[6,6] * lrViscosityArrheniusFactor;
matB_Dyn[6,7] := matB_Nom[6,7];
matB_Dyn[6,8] := matB_Nom[6,8];
matB_Dyn[7,1] := matB_Nom[7,1];
matB_Dyn[7,2] := matB_Nom[7,2];
matB_Dyn[7,3] := matB_Nom[7,3];
matB_Dyn[7,4] := matB_Nom[7,4];
matB_Dyn[7,5] := matB_Nom[7,5];
matB_Dyn[7,6] := matB_Nom[7,6];
matB_Dyn[7,7] := matB_Nom[7,7];
matB_Dyn[7,8] := matB_Nom[7,8];
matB_Dyn[8,1] := matB_Nom[8,1];
matB_Dyn[8,2] := matB_Nom[8,2];
matB_Dyn[8,3] := matB_Nom[8,3];
matB_Dyn[8,4] := matB_Nom[8,4];
matB_Dyn[8,5] := matB_Nom[8,5];
matB_Dyn[8,6] := matB_Nom[8,6];
matB_Dyn[8,7] := matB_Nom[8,7];
matB_Dyn[8,8] := matB_Nom[8,8];

(* --- MAP CONDITIONED 2oo3 TMR & FIELD SENSORS TO MEASUREMENT VECTOR y[1..8] --- *)
vecY_Meas[1] := lrVotedMeltTemp_degC;  (* Melt pool pyrometer [deg C] *)
vecY_Meas[2] := lrOctKeyholeDepth_um;  (* OCT optical keyhole depth [um] *)
vecY_Meas[3] := lrBusbarSeamTemp_degC; (* Busbar substrate IR temp [deg C] *)
vecY_Meas[4] := lrGalvoFollowErr_um;   (* 3D Galvo focal tracking error [um] *)
vecY_Meas[5] := lrVotedPressA_bar;     (* Part-A resin manifold pressure [bar] *)
vecY_Meas[6] := lrVotedPressB_bar;     (* Part-B hardener manifold pressure [bar] *)
vecY_Meas[7] := lrPasteMixerTemp_degC; (* Static mixer paste temp [deg C] *)
vecY_Meas[8] := lrVotedClampPos_mm;    (* Clamp tooling LVDT displacement [mm] *)

(* --- EXPLICIT UNROLLED OUTPUT EQUATION: y_hat[k] = C*x[k] + D*u[k] & INNOVATION --- *)
vecY_Hat[1] := (matC_Obs[1,1] * vecX_Est[1]) + (matC_Obs[1,2] * vecX_Est[2]) + (matC_Obs[1,3] * vecX_Est[3]) + (matC_Obs[1,4] * vecX_Est[4]) + (matC_Obs[1,5] * vecX_Est[5]) + (matC_Obs[1,6] * vecX_Est[6]) + (matC_Obs[1,7] * vecX_Est[7]) + (matC_Obs[1,8] * vecX_Est[8]) + (matD_Obs[1,1] * vecU_Act[1]) + (matD_Obs[1,2] * vecU_Act[2]) + (matD_Obs[1,3] * vecU_Act[3]) + (matD_Obs[1,4] * vecU_Act[4]) + (matD_Obs[1,5] * vecU_Act[5]) + (matD_Obs[1,6] * vecU_Act[6]) + (matD_Obs[1,7] * vecU_Act[7]) + (matD_Obs[1,8] * vecU_Act[8]);
vecInnov[1] := vecY_Meas[1] - vecY_Hat[1];
vecY_Hat[2] := (matC_Obs[2,1] * vecX_Est[1]) + (matC_Obs[2,2] * vecX_Est[2]) + (matC_Obs[2,3] * vecX_Est[3]) + (matC_Obs[2,4] * vecX_Est[4]) + (matC_Obs[2,5] * vecX_Est[5]) + (matC_Obs[2,6] * vecX_Est[6]) + (matC_Obs[2,7] * vecX_Est[7]) + (matC_Obs[2,8] * vecX_Est[8]) + (matD_Obs[2,1] * vecU_Act[1]) + (matD_Obs[2,2] * vecU_Act[2]) + (matD_Obs[2,3] * vecU_Act[3]) + (matD_Obs[2,4] * vecU_Act[4]) + (matD_Obs[2,5] * vecU_Act[5]) + (matD_Obs[2,6] * vecU_Act[6]) + (matD_Obs[2,7] * vecU_Act[7]) + (matD_Obs[2,8] * vecU_Act[8]);
vecInnov[2] := vecY_Meas[2] - vecY_Hat[2];
vecY_Hat[3] := (matC_Obs[3,1] * vecX_Est[1]) + (matC_Obs[3,2] * vecX_Est[2]) + (matC_Obs[3,3] * vecX_Est[3]) + (matC_Obs[3,4] * vecX_Est[4]) + (matC_Obs[3,5] * vecX_Est[5]) + (matC_Obs[3,6] * vecX_Est[6]) + (matC_Obs[3,7] * vecX_Est[7]) + (matC_Obs[3,8] * vecX_Est[8]) + (matD_Obs[3,1] * vecU_Act[1]) + (matD_Obs[3,2] * vecU_Act[2]) + (matD_Obs[3,3] * vecU_Act[3]) + (matD_Obs[3,4] * vecU_Act[4]) + (matD_Obs[3,5] * vecU_Act[5]) + (matD_Obs[3,6] * vecU_Act[6]) + (matD_Obs[3,7] * vecU_Act[7]) + (matD_Obs[3,8] * vecU_Act[8]);
vecInnov[3] := vecY_Meas[3] - vecY_Hat[3];
vecY_Hat[4] := (matC_Obs[4,1] * vecX_Est[1]) + (matC_Obs[4,2] * vecX_Est[2]) + (matC_Obs[4,3] * vecX_Est[3]) + (matC_Obs[4,4] * vecX_Est[4]) + (matC_Obs[4,5] * vecX_Est[5]) + (matC_Obs[4,6] * vecX_Est[6]) + (matC_Obs[4,7] * vecX_Est[7]) + (matC_Obs[4,8] * vecX_Est[8]) + (matD_Obs[4,1] * vecU_Act[1]) + (matD_Obs[4,2] * vecU_Act[2]) + (matD_Obs[4,3] * vecU_Act[3]) + (matD_Obs[4,4] * vecU_Act[4]) + (matD_Obs[4,5] * vecU_Act[5]) + (matD_Obs[4,6] * vecU_Act[6]) + (matD_Obs[4,7] * vecU_Act[7]) + (matD_Obs[4,8] * vecU_Act[8]);
vecInnov[4] := vecY_Meas[4] - vecY_Hat[4];
vecY_Hat[5] := (matC_Obs[5,1] * vecX_Est[1]) + (matC_Obs[5,2] * vecX_Est[2]) + (matC_Obs[5,3] * vecX_Est[3]) + (matC_Obs[5,4] * vecX_Est[4]) + (matC_Obs[5,5] * vecX_Est[5]) + (matC_Obs[5,6] * vecX_Est[6]) + (matC_Obs[5,7] * vecX_Est[7]) + (matC_Obs[5,8] * vecX_Est[8]) + (matD_Obs[5,1] * vecU_Act[1]) + (matD_Obs[5,2] * vecU_Act[2]) + (matD_Obs[5,3] * vecU_Act[3]) + (matD_Obs[5,4] * vecU_Act[4]) + (matD_Obs[5,5] * vecU_Act[5]) + (matD_Obs[5,6] * vecU_Act[6]) + (matD_Obs[5,7] * vecU_Act[7]) + (matD_Obs[5,8] * vecU_Act[8]);
vecInnov[5] := vecY_Meas[5] - vecY_Hat[5];
vecY_Hat[6] := (matC_Obs[6,1] * vecX_Est[1]) + (matC_Obs[6,2] * vecX_Est[2]) + (matC_Obs[6,3] * vecX_Est[3]) + (matC_Obs[6,4] * vecX_Est[4]) + (matC_Obs[6,5] * vecX_Est[5]) + (matC_Obs[6,6] * vecX_Est[6]) + (matC_Obs[6,7] * vecX_Est[7]) + (matC_Obs[6,8] * vecX_Est[8]) + (matD_Obs[6,1] * vecU_Act[1]) + (matD_Obs[6,2] * vecU_Act[2]) + (matD_Obs[6,3] * vecU_Act[3]) + (matD_Obs[6,4] * vecU_Act[4]) + (matD_Obs[6,5] * vecU_Act[5]) + (matD_Obs[6,6] * vecU_Act[6]) + (matD_Obs[6,7] * vecU_Act[7]) + (matD_Obs[6,8] * vecU_Act[8]);
vecInnov[6] := vecY_Meas[6] - vecY_Hat[6];
vecY_Hat[7] := (matC_Obs[7,1] * vecX_Est[1]) + (matC_Obs[7,2] * vecX_Est[2]) + (matC_Obs[7,3] * vecX_Est[3]) + (matC_Obs[7,4] * vecX_Est[4]) + (matC_Obs[7,5] * vecX_Est[5]) + (matC_Obs[7,6] * vecX_Est[6]) + (matC_Obs[7,7] * vecX_Est[7]) + (matC_Obs[7,8] * vecX_Est[8]) + (matD_Obs[7,1] * vecU_Act[1]) + (matD_Obs[7,2] * vecU_Act[2]) + (matD_Obs[7,3] * vecU_Act[3]) + (matD_Obs[7,4] * vecU_Act[4]) + (matD_Obs[7,5] * vecU_Act[5]) + (matD_Obs[7,6] * vecU_Act[6]) + (matD_Obs[7,7] * vecU_Act[7]) + (matD_Obs[7,8] * vecU_Act[8]);
vecInnov[7] := vecY_Meas[7] - vecY_Hat[7];
vecY_Hat[8] := (matC_Obs[8,1] * vecX_Est[1]) + (matC_Obs[8,2] * vecX_Est[2]) + (matC_Obs[8,3] * vecX_Est[3]) + (matC_Obs[8,4] * vecX_Est[4]) + (matC_Obs[8,5] * vecX_Est[5]) + (matC_Obs[8,6] * vecX_Est[6]) + (matC_Obs[8,7] * vecX_Est[7]) + (matC_Obs[8,8] * vecX_Est[8]) + (matD_Obs[8,1] * vecU_Act[1]) + (matD_Obs[8,2] * vecU_Act[2]) + (matD_Obs[8,3] * vecU_Act[3]) + (matD_Obs[8,4] * vecU_Act[4]) + (matD_Obs[8,5] * vecU_Act[5]) + (matD_Obs[8,6] * vecU_Act[6]) + (matD_Obs[8,7] * vecU_Act[7]) + (matD_Obs[8,8] * vecU_Act[8]);
vecInnov[8] := vecY_Meas[8] - vecY_Hat[8];

(* --- OBSERVER INNOVATION EUCLIDEAN NORM DIAGNOSTIC --- *)
lrObsResidualNorm := SQRT((vecInnov[1] * vecInnov[1]) + (vecInnov[2] * vecInnov[2]) + (vecInnov[3] * vecInnov[3]) + (vecInnov[4] * vecInnov[4]) + (vecInnov[5] * vecInnov[5]) + (vecInnov[6] * vecInnov[6]) + (vecInnov[7] * vecInnov[7]) + (vecInnov[8] * vecInnov[8]));

(* --- EXPLICIT UNROLLED STATE PROPAGATION: x[k+1] = A(k)*x[k] + B(k)*u[k] + L*e_y[k] --- *)
vecX_Next[1] := (matA_Dyn[1,1] * vecX_Est[1]) + (matA_Dyn[1,2] * vecX_Est[2]) + (matA_Dyn[1,3] * vecX_Est[3]) + (matA_Dyn[1,4] * vecX_Est[4]) + (matA_Dyn[1,5] * vecX_Est[5]) + (matA_Dyn[1,6] * vecX_Est[6]) + (matA_Dyn[1,7] * vecX_Est[7]) + (matA_Dyn[1,8] * vecX_Est[8])
                 + (matB_Dyn[1,1] * vecU_Act[1]) + (matB_Dyn[1,2] * vecU_Act[2]) + (matB_Dyn[1,3] * vecU_Act[3]) + (matB_Dyn[1,4] * vecU_Act[4]) + (matB_Dyn[1,5] * vecU_Act[5]) + (matB_Dyn[1,6] * vecU_Act[6]) + (matB_Dyn[1,7] * vecU_Act[7]) + (matB_Dyn[1,8] * vecU_Act[8])
                 + (matL_Gain[1,1] * vecInnov[1]) + (matL_Gain[1,2] * vecInnov[2]) + (matL_Gain[1,3] * vecInnov[3]) + (matL_Gain[1,4] * vecInnov[4]) + (matL_Gain[1,5] * vecInnov[5]) + (matL_Gain[1,6] * vecInnov[6]) + (matL_Gain[1,7] * vecInnov[7]) + (matL_Gain[1,8] * vecInnov[8]);
vecX_Next[2] := (matA_Dyn[2,1] * vecX_Est[1]) + (matA_Dyn[2,2] * vecX_Est[2]) + (matA_Dyn[2,3] * vecX_Est[3]) + (matA_Dyn[2,4] * vecX_Est[4]) + (matA_Dyn[2,5] * vecX_Est[5]) + (matA_Dyn[2,6] * vecX_Est[6]) + (matA_Dyn[2,7] * vecX_Est[7]) + (matA_Dyn[2,8] * vecX_Est[8])
                 + (matB_Dyn[2,1] * vecU_Act[1]) + (matB_Dyn[2,2] * vecU_Act[2]) + (matB_Dyn[2,3] * vecU_Act[3]) + (matB_Dyn[2,4] * vecU_Act[4]) + (matB_Dyn[2,5] * vecU_Act[5]) + (matB_Dyn[2,6] * vecU_Act[6]) + (matB_Dyn[2,7] * vecU_Act[7]) + (matB_Dyn[2,8] * vecU_Act[8])
                 + (matL_Gain[2,1] * vecInnov[1]) + (matL_Gain[2,2] * vecInnov[2]) + (matL_Gain[2,3] * vecInnov[3]) + (matL_Gain[2,4] * vecInnov[4]) + (matL_Gain[2,5] * vecInnov[5]) + (matL_Gain[2,6] * vecInnov[6]) + (matL_Gain[2,7] * vecInnov[7]) + (matL_Gain[2,8] * vecInnov[8]);
vecX_Next[3] := (matA_Dyn[3,1] * vecX_Est[1]) + (matA_Dyn[3,2] * vecX_Est[2]) + (matA_Dyn[3,3] * vecX_Est[3]) + (matA_Dyn[3,4] * vecX_Est[4]) + (matA_Dyn[3,5] * vecX_Est[5]) + (matA_Dyn[3,6] * vecX_Est[6]) + (matA_Dyn[3,7] * vecX_Est[7]) + (matA_Dyn[3,8] * vecX_Est[8])
                 + (matB_Dyn[3,1] * vecU_Act[1]) + (matB_Dyn[3,2] * vecU_Act[2]) + (matB_Dyn[3,3] * vecU_Act[3]) + (matB_Dyn[3,4] * vecU_Act[4]) + (matB_Dyn[3,5] * vecU_Act[5]) + (matB_Dyn[3,6] * vecU_Act[6]) + (matB_Dyn[3,7] * vecU_Act[7]) + (matB_Dyn[3,8] * vecU_Act[8])
                 + (matL_Gain[3,1] * vecInnov[1]) + (matL_Gain[3,2] * vecInnov[2]) + (matL_Gain[3,3] * vecInnov[3]) + (matL_Gain[3,4] * vecInnov[4]) + (matL_Gain[3,5] * vecInnov[5]) + (matL_Gain[3,6] * vecInnov[6]) + (matL_Gain[3,7] * vecInnov[7]) + (matL_Gain[3,8] * vecInnov[8]);
vecX_Next[4] := (matA_Dyn[4,1] * vecX_Est[1]) + (matA_Dyn[4,2] * vecX_Est[2]) + (matA_Dyn[4,3] * vecX_Est[3]) + (matA_Dyn[4,4] * vecX_Est[4]) + (matA_Dyn[4,5] * vecX_Est[5]) + (matA_Dyn[4,6] * vecX_Est[6]) + (matA_Dyn[4,7] * vecX_Est[7]) + (matA_Dyn[4,8] * vecX_Est[8])
                 + (matB_Dyn[4,1] * vecU_Act[1]) + (matB_Dyn[4,2] * vecU_Act[2]) + (matB_Dyn[4,3] * vecU_Act[3]) + (matB_Dyn[4,4] * vecU_Act[4]) + (matB_Dyn[4,5] * vecU_Act[5]) + (matB_Dyn[4,6] * vecU_Act[6]) + (matB_Dyn[4,7] * vecU_Act[7]) + (matB_Dyn[4,8] * vecU_Act[8])
                 + (matL_Gain[4,1] * vecInnov[1]) + (matL_Gain[4,2] * vecInnov[2]) + (matL_Gain[4,3] * vecInnov[3]) + (matL_Gain[4,4] * vecInnov[4]) + (matL_Gain[4,5] * vecInnov[5]) + (matL_Gain[4,6] * vecInnov[6]) + (matL_Gain[4,7] * vecInnov[7]) + (matL_Gain[4,8] * vecInnov[8]);
vecX_Next[5] := (matA_Dyn[5,1] * vecX_Est[1]) + (matA_Dyn[5,2] * vecX_Est[2]) + (matA_Dyn[5,3] * vecX_Est[3]) + (matA_Dyn[5,4] * vecX_Est[4]) + (matA_Dyn[5,5] * vecX_Est[5]) + (matA_Dyn[5,6] * vecX_Est[6]) + (matA_Dyn[5,7] * vecX_Est[7]) + (matA_Dyn[5,8] * vecX_Est[8])
                 + (matB_Dyn[5,1] * vecU_Act[1]) + (matB_Dyn[5,2] * vecU_Act[2]) + (matB_Dyn[5,3] * vecU_Act[3]) + (matB_Dyn[5,4] * vecU_Act[4]) + (matB_Dyn[5,5] * vecU_Act[5]) + (matB_Dyn[5,6] * vecU_Act[6]) + (matB_Dyn[5,7] * vecU_Act[7]) + (matB_Dyn[5,8] * vecU_Act[8])
                 + (matL_Gain[5,1] * vecInnov[1]) + (matL_Gain[5,2] * vecInnov[2]) + (matL_Gain[5,3] * vecInnov[3]) + (matL_Gain[5,4] * vecInnov[4]) + (matL_Gain[5,5] * vecInnov[5]) + (matL_Gain[5,6] * vecInnov[6]) + (matL_Gain[5,7] * vecInnov[7]) + (matL_Gain[5,8] * vecInnov[8]);
vecX_Next[6] := (matA_Dyn[6,1] * vecX_Est[1]) + (matA_Dyn[6,2] * vecX_Est[2]) + (matA_Dyn[6,3] * vecX_Est[3]) + (matA_Dyn[6,4] * vecX_Est[4]) + (matA_Dyn[6,5] * vecX_Est[5]) + (matA_Dyn[6,6] * vecX_Est[6]) + (matA_Dyn[6,7] * vecX_Est[7]) + (matA_Dyn[6,8] * vecX_Est[8])
                 + (matB_Dyn[6,1] * vecU_Act[1]) + (matB_Dyn[6,2] * vecU_Act[2]) + (matB_Dyn[6,3] * vecU_Act[3]) + (matB_Dyn[6,4] * vecU_Act[4]) + (matB_Dyn[6,5] * vecU_Act[5]) + (matB_Dyn[6,6] * vecU_Act[6]) + (matB_Dyn[6,7] * vecU_Act[7]) + (matB_Dyn[6,8] * vecU_Act[8])
                 + (matL_Gain[6,1] * vecInnov[1]) + (matL_Gain[6,2] * vecInnov[2]) + (matL_Gain[6,3] * vecInnov[3]) + (matL_Gain[6,4] * vecInnov[4]) + (matL_Gain[6,5] * vecInnov[5]) + (matL_Gain[6,6] * vecInnov[6]) + (matL_Gain[6,7] * vecInnov[7]) + (matL_Gain[6,8] * vecInnov[8]);
vecX_Next[7] := (matA_Dyn[7,1] * vecX_Est[1]) + (matA_Dyn[7,2] * vecX_Est[2]) + (matA_Dyn[7,3] * vecX_Est[3]) + (matA_Dyn[7,4] * vecX_Est[4]) + (matA_Dyn[7,5] * vecX_Est[5]) + (matA_Dyn[7,6] * vecX_Est[6]) + (matA_Dyn[7,7] * vecX_Est[7]) + (matA_Dyn[7,8] * vecX_Est[8])
                 + (matB_Dyn[7,1] * vecU_Act[1]) + (matB_Dyn[7,2] * vecU_Act[2]) + (matB_Dyn[7,3] * vecU_Act[3]) + (matB_Dyn[7,4] * vecU_Act[4]) + (matB_Dyn[7,5] * vecU_Act[5]) + (matB_Dyn[7,6] * vecU_Act[6]) + (matB_Dyn[7,7] * vecU_Act[7]) + (matB_Dyn[7,8] * vecU_Act[8])
                 + (matL_Gain[7,1] * vecInnov[1]) + (matL_Gain[7,2] * vecInnov[2]) + (matL_Gain[7,3] * vecInnov[3]) + (matL_Gain[7,4] * vecInnov[4]) + (matL_Gain[7,5] * vecInnov[5]) + (matL_Gain[7,6] * vecInnov[6]) + (matL_Gain[7,7] * vecInnov[7]) + (matL_Gain[7,8] * vecInnov[8]);
vecX_Next[8] := (matA_Dyn[8,1] * vecX_Est[1]) + (matA_Dyn[8,2] * vecX_Est[2]) + (matA_Dyn[8,3] * vecX_Est[3]) + (matA_Dyn[8,4] * vecX_Est[4]) + (matA_Dyn[8,5] * vecX_Est[5]) + (matA_Dyn[8,6] * vecX_Est[6]) + (matA_Dyn[8,7] * vecX_Est[7]) + (matA_Dyn[8,8] * vecX_Est[8])
                 + (matB_Dyn[8,1] * vecU_Act[1]) + (matB_Dyn[8,2] * vecU_Act[2]) + (matB_Dyn[8,3] * vecU_Act[3]) + (matB_Dyn[8,4] * vecU_Act[4]) + (matB_Dyn[8,5] * vecU_Act[5]) + (matB_Dyn[8,6] * vecU_Act[6]) + (matB_Dyn[8,7] * vecU_Act[7]) + (matB_Dyn[8,8] * vecU_Act[8])
                 + (matL_Gain[8,1] * vecInnov[1]) + (matL_Gain[8,2] * vecInnov[2]) + (matL_Gain[8,3] * vecInnov[3]) + (matL_Gain[8,4] * vecInnov[4]) + (matL_Gain[8,5] * vecInnov[5]) + (matL_Gain[8,6] * vecInnov[6]) + (matL_Gain[8,7] * vecInnov[7]) + (matL_Gain[8,8] * vecInnov[8]);

(* --- PHYSICAL STATE BOUNDS ENFORCEMENT & STATE UPDATE --- *)
IF vecX_Next[1] < 15.0 THEN
    vecX_Next[1] := 15.0;
ELSIF vecX_Next[1] > 3200.0 THEN
    vecX_Next[1] := 3200.0;
END_IF;
vecX_Est[1] := vecX_Next[1]; (* Melt pool peak temperature [deg C] *)
IF vecX_Next[2] < 0.0 THEN
    vecX_Next[2] := 0.0;
ELSIF vecX_Next[2] > 4500.0 THEN
    vecX_Next[2] := 4500.0;
END_IF;
vecX_Est[2] := vecX_Next[2]; (* Keyhole penetration depth [um] *)
IF vecX_Next[3] < 15.0 THEN
    vecX_Next[3] := 15.0;
ELSIF vecX_Next[3] > 800.0 THEN
    vecX_Next[3] := 800.0;
END_IF;
vecX_Est[3] := vecX_Next[3]; (* Busbar intermetallic thermal diffusion [deg C] *)
IF vecX_Next[4] < -500.0 THEN
    vecX_Next[4] := -500.0;
ELSIF vecX_Next[4] > 500.0 THEN
    vecX_Next[4] := 500.0;
END_IF;
vecX_Est[4] := vecX_Next[4]; (* 3D Galvo dynamic focal shift error [um] *)
IF vecX_Next[5] < 0.0 THEN
    vecX_Next[5] := 0.0;
ELSIF vecX_Next[5] > 150.0 THEN
    vecX_Next[5] := 150.0;
END_IF;
vecX_Est[5] := vecX_Next[5]; (* Gap filler Part-A pressure [bar] *)
IF vecX_Next[6] < 0.0 THEN
    vecX_Next[6] := 0.0;
ELSIF vecX_Next[6] > 150.0 THEN
    vecX_Next[6] := 150.0;
END_IF;
vecX_Est[6] := vecX_Next[6]; (* Gap filler Part-B pressure [bar] *)
IF vecX_Next[7] < 15.0 THEN
    vecX_Next[7] := 15.0;
ELSIF vecX_Next[7] > 85.0 THEN
    vecX_Next[7] := 85.0;
END_IF;
vecX_Est[7] := vecX_Next[7]; (* Static mixer paste temperature [deg C] *)
IF vecX_Next[8] < 0.0 THEN
    vecX_Next[8] := 0.0;
ELSIF vecX_Next[8] > 160.0 THEN
    vecX_Next[8] := 160.0;
END_IF;
vecX_Est[8] := vecX_Next[8]; (* Module clamp deflection/displacement [mm] *)

lrObsKeyholeDepth_um := vecX_Est[2];

(* ============================================================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZER (N=8) WITH UNROLLED PROJECTED GRADIENT DESCENT                     *)
(* QUADRATIC STAGE COST Q, TERMINAL COST P, MOVE-SUPPRESSION R, BOX & SLEW PROJECTION                         *)
(* ============================================================================================================ *)
(* --- DYNAMIC TRAJECTORY REFERENCE GENERATOR x_ref[1..8] --- *)
IF (iPackML_State = 6) AND (iPackML_SubStep >= 200) AND (iPackML_SubStep < 300) THEN
    (* Active 6 kW Laser Busbar Wobble-Welding Phase *)
    vecX_Ref[1] := lrTargetMeltTemp_degC;   (* Target melt pool temp [deg C] *)
    vecX_Ref[2] := lrTargetKeyholeDepth_um; (* Target keyhole depth [um] *)
    vecX_Ref[3] := 180.0;                   (* Nominal busbar thermal diffusion [deg C] *)
    vecX_Ref[4] := 0.0;                     (* Zero dynamic focal shift error [um] *)
ELSE
    (* Standby / Pre-Weld / Post-Weld Laser Idle *)
    vecX_Ref[1] := lrBusbarSeamTemp_degC;
    vecX_Ref[2] := 0.0;
    vecX_Ref[3] := lrBusbarSeamTemp_degC;
    vecX_Ref[4] := 0.0;
END_IF;

IF (iPackML_State = 6) AND (iPackML_SubStep >= 100) AND (iPackML_SubStep < 200) THEN
    (* Active 2K Polyurethane Gap Filler Extrusion Phase *)
    vecX_Ref[5] := lrTargetPastePressA_bar; (* Part-A manifold pressure [bar] *)
    vecX_Ref[6] := lrTargetPastePressB_bar; (* Part-B manifold pressure [bar] *)
ELSE
    vecX_Ref[5] := 4.0;                     (* Recirculation standby pressure [bar] *)
    vecX_Ref[6] := 4.0;
END_IF;
vecX_Ref[7] := lrTargetPasteTemp_degC;      (* Thermal paste conditioning temp [deg C] *)
IF (iPackML_State = 6) AND (iPackML_SubStep >= 50) AND (iPackML_SubStep < 350) THEN
    vecX_Ref[8] := 42.5;                    (* Locked pneumatic clamp LVDT datum [mm] *)
ELSE
    vecX_Ref[8] := 0.0;                     (* Retracted clamp datum [mm] *)
END_IF;

(* --- RECEDING HORIZON WARM-START SHIFT U[k] <- U[k+1] --- *)
FOR iLoopK := 0 TO 6 DO
    FOR iLoopIdx := 1 TO 8 DO
        matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK + 1, iLoopIdx];
    END_FOR;
END_FOR;
FOR iLoopIdx := 1 TO 8 DO
    matU_Horizon[7, iLoopIdx] := matU_Horizon[6, iLoopIdx];
    matX_Horizon[0, iLoopIdx] := vecX_Est[iLoopIdx];
END_FOR;

(* --- UNROLLED PROJECTED GRADIENT DESCENT (4 PGD ITERATIONS x N=8 HORIZON) --- *)
IF bMpcAutoMode AND (iPackML_State = 6) AND bLaserInterlockPermissive THEN
    FOR iMpcIter := 1 TO 4 DO
        (* 1. Unrolled Forward Model Rollout X[k+1] = A(k)*X[k] + B(k)*U[k] for k = 0..7 *)
        (* Horizon Stage k = 0 -> 1 *)
        matX_Horizon[1,1] := (matA_Dyn[1,1] * matX_Horizon[0,1]) + (matA_Dyn[1,2] * matX_Horizon[0,2]) + (matA_Dyn[1,3] * matX_Horizon[0,3]) + (matA_Dyn[1,4] * matX_Horizon[0,4]) + (matA_Dyn[1,5] * matX_Horizon[0,5]) + (matA_Dyn[1,6] * matX_Horizon[0,6]) + (matA_Dyn[1,7] * matX_Horizon[0,7]) + (matA_Dyn[1,8] * matX_Horizon[0,8]) + (matB_Dyn[1,1] * matU_Horizon[0,1]) + (matB_Dyn[1,2] * matU_Horizon[0,2]) + (matB_Dyn[1,3] * matU_Horizon[0,3]) + (matB_Dyn[1,4] * matU_Horizon[0,4]) + (matB_Dyn[1,5] * matU_Horizon[0,5]) + (matB_Dyn[1,6] * matU_Horizon[0,6]) + (matB_Dyn[1,7] * matU_Horizon[0,7]) + (matB_Dyn[1,8] * matU_Horizon[0,8]);
        matX_Horizon[1,2] := (matA_Dyn[2,1] * matX_Horizon[0,1]) + (matA_Dyn[2,2] * matX_Horizon[0,2]) + (matA_Dyn[2,3] * matX_Horizon[0,3]) + (matA_Dyn[2,4] * matX_Horizon[0,4]) + (matA_Dyn[2,5] * matX_Horizon[0,5]) + (matA_Dyn[2,6] * matX_Horizon[0,6]) + (matA_Dyn[2,7] * matX_Horizon[0,7]) + (matA_Dyn[2,8] * matX_Horizon[0,8]) + (matB_Dyn[2,1] * matU_Horizon[0,1]) + (matB_Dyn[2,2] * matU_Horizon[0,2]) + (matB_Dyn[2,3] * matU_Horizon[0,3]) + (matB_Dyn[2,4] * matU_Horizon[0,4]) + (matB_Dyn[2,5] * matU_Horizon[0,5]) + (matB_Dyn[2,6] * matU_Horizon[0,6]) + (matB_Dyn[2,7] * matU_Horizon[0,7]) + (matB_Dyn[2,8] * matU_Horizon[0,8]);
        matX_Horizon[1,3] := (matA_Dyn[3,1] * matX_Horizon[0,1]) + (matA_Dyn[3,2] * matX_Horizon[0,2]) + (matA_Dyn[3,3] * matX_Horizon[0,3]) + (matA_Dyn[3,4] * matX_Horizon[0,4]) + (matA_Dyn[3,5] * matX_Horizon[0,5]) + (matA_Dyn[3,6] * matX_Horizon[0,6]) + (matA_Dyn[3,7] * matX_Horizon[0,7]) + (matA_Dyn[3,8] * matX_Horizon[0,8]) + (matB_Dyn[3,1] * matU_Horizon[0,1]) + (matB_Dyn[3,2] * matU_Horizon[0,2]) + (matB_Dyn[3,3] * matU_Horizon[0,3]) + (matB_Dyn[3,4] * matU_Horizon[0,4]) + (matB_Dyn[3,5] * matU_Horizon[0,5]) + (matB_Dyn[3,6] * matU_Horizon[0,6]) + (matB_Dyn[3,7] * matU_Horizon[0,7]) + (matB_Dyn[3,8] * matU_Horizon[0,8]);
        matX_Horizon[1,4] := (matA_Dyn[4,1] * matX_Horizon[0,1]) + (matA_Dyn[4,2] * matX_Horizon[0,2]) + (matA_Dyn[4,3] * matX_Horizon[0,3]) + (matA_Dyn[4,4] * matX_Horizon[0,4]) + (matA_Dyn[4,5] * matX_Horizon[0,5]) + (matA_Dyn[4,6] * matX_Horizon[0,6]) + (matA_Dyn[4,7] * matX_Horizon[0,7]) + (matA_Dyn[4,8] * matX_Horizon[0,8]) + (matB_Dyn[4,1] * matU_Horizon[0,1]) + (matB_Dyn[4,2] * matU_Horizon[0,2]) + (matB_Dyn[4,3] * matU_Horizon[0,3]) + (matB_Dyn[4,4] * matU_Horizon[0,4]) + (matB_Dyn[4,5] * matU_Horizon[0,5]) + (matB_Dyn[4,6] * matU_Horizon[0,6]) + (matB_Dyn[4,7] * matU_Horizon[0,7]) + (matB_Dyn[4,8] * matU_Horizon[0,8]);
        matX_Horizon[1,5] := (matA_Dyn[5,1] * matX_Horizon[0,1]) + (matA_Dyn[5,2] * matX_Horizon[0,2]) + (matA_Dyn[5,3] * matX_Horizon[0,3]) + (matA_Dyn[5,4] * matX_Horizon[0,4]) + (matA_Dyn[5,5] * matX_Horizon[0,5]) + (matA_Dyn[5,6] * matX_Horizon[0,6]) + (matA_Dyn[5,7] * matX_Horizon[0,7]) + (matA_Dyn[5,8] * matX_Horizon[0,8]) + (matB_Dyn[5,1] * matU_Horizon[0,1]) + (matB_Dyn[5,2] * matU_Horizon[0,2]) + (matB_Dyn[5,3] * matU_Horizon[0,3]) + (matB_Dyn[5,4] * matU_Horizon[0,4]) + (matB_Dyn[5,5] * matU_Horizon[0,5]) + (matB_Dyn[5,6] * matU_Horizon[0,6]) + (matB_Dyn[5,7] * matU_Horizon[0,7]) + (matB_Dyn[5,8] * matU_Horizon[0,8]);
        matX_Horizon[1,6] := (matA_Dyn[6,1] * matX_Horizon[0,1]) + (matA_Dyn[6,2] * matX_Horizon[0,2]) + (matA_Dyn[6,3] * matX_Horizon[0,3]) + (matA_Dyn[6,4] * matX_Horizon[0,4]) + (matA_Dyn[6,5] * matX_Horizon[0,5]) + (matA_Dyn[6,6] * matX_Horizon[0,6]) + (matA_Dyn[6,7] * matX_Horizon[0,7]) + (matA_Dyn[6,8] * matX_Horizon[0,8]) + (matB_Dyn[6,1] * matU_Horizon[0,1]) + (matB_Dyn[6,2] * matU_Horizon[0,2]) + (matB_Dyn[6,3] * matU_Horizon[0,3]) + (matB_Dyn[6,4] * matU_Horizon[0,4]) + (matB_Dyn[6,5] * matU_Horizon[0,5]) + (matB_Dyn[6,6] * matU_Horizon[0,6]) + (matB_Dyn[6,7] * matU_Horizon[0,7]) + (matB_Dyn[6,8] * matU_Horizon[0,8]);
        matX_Horizon[1,7] := (matA_Dyn[7,1] * matX_Horizon[0,1]) + (matA_Dyn[7,2] * matX_Horizon[0,2]) + (matA_Dyn[7,3] * matX_Horizon[0,3]) + (matA_Dyn[7,4] * matX_Horizon[0,4]) + (matA_Dyn[7,5] * matX_Horizon[0,5]) + (matA_Dyn[7,6] * matX_Horizon[0,6]) + (matA_Dyn[7,7] * matX_Horizon[0,7]) + (matA_Dyn[7,8] * matX_Horizon[0,8]) + (matB_Dyn[7,1] * matU_Horizon[0,1]) + (matB_Dyn[7,2] * matU_Horizon[0,2]) + (matB_Dyn[7,3] * matU_Horizon[0,3]) + (matB_Dyn[7,4] * matU_Horizon[0,4]) + (matB_Dyn[7,5] * matU_Horizon[0,5]) + (matB_Dyn[7,6] * matU_Horizon[0,6]) + (matB_Dyn[7,7] * matU_Horizon[0,7]) + (matB_Dyn[7,8] * matU_Horizon[0,8]);
        matX_Horizon[1,8] := (matA_Dyn[8,1] * matX_Horizon[0,1]) + (matA_Dyn[8,2] * matX_Horizon[0,2]) + (matA_Dyn[8,3] * matX_Horizon[0,3]) + (matA_Dyn[8,4] * matX_Horizon[0,4]) + (matA_Dyn[8,5] * matX_Horizon[0,5]) + (matA_Dyn[8,6] * matX_Horizon[0,6]) + (matA_Dyn[8,7] * matX_Horizon[0,7]) + (matA_Dyn[8,8] * matX_Horizon[0,8]) + (matB_Dyn[8,1] * matU_Horizon[0,1]) + (matB_Dyn[8,2] * matU_Horizon[0,2]) + (matB_Dyn[8,3] * matU_Horizon[0,3]) + (matB_Dyn[8,4] * matU_Horizon[0,4]) + (matB_Dyn[8,5] * matU_Horizon[0,5]) + (matB_Dyn[8,6] * matU_Horizon[0,6]) + (matB_Dyn[8,7] * matU_Horizon[0,7]) + (matB_Dyn[8,8] * matU_Horizon[0,8]);

        (* Horizon Stage k = 1 -> 2 *)
        matX_Horizon[2,1] := (matA_Dyn[1,1] * matX_Horizon[1,1]) + (matA_Dyn[1,2] * matX_Horizon[1,2]) + (matA_Dyn[1,3] * matX_Horizon[1,3]) + (matA_Dyn[1,4] * matX_Horizon[1,4]) + (matA_Dyn[1,5] * matX_Horizon[1,5]) + (matA_Dyn[1,6] * matX_Horizon[1,6]) + (matA_Dyn[1,7] * matX_Horizon[1,7]) + (matA_Dyn[1,8] * matX_Horizon[1,8]) + (matB_Dyn[1,1] * matU_Horizon[1,1]) + (matB_Dyn[1,2] * matU_Horizon[1,2]) + (matB_Dyn[1,3] * matU_Horizon[1,3]) + (matB_Dyn[1,4] * matU_Horizon[1,4]) + (matB_Dyn[1,5] * matU_Horizon[1,5]) + (matB_Dyn[1,6] * matU_Horizon[1,6]) + (matB_Dyn[1,7] * matU_Horizon[1,7]) + (matB_Dyn[1,8] * matU_Horizon[1,8]);
        matX_Horizon[2,2] := (matA_Dyn[2,1] * matX_Horizon[1,1]) + (matA_Dyn[2,2] * matX_Horizon[1,2]) + (matA_Dyn[2,3] * matX_Horizon[1,3]) + (matA_Dyn[2,4] * matX_Horizon[1,4]) + (matA_Dyn[2,5] * matX_Horizon[1,5]) + (matA_Dyn[2,6] * matX_Horizon[1,6]) + (matA_Dyn[2,7] * matX_Horizon[1,7]) + (matA_Dyn[2,8] * matX_Horizon[1,8]) + (matB_Dyn[2,1] * matU_Horizon[1,1]) + (matB_Dyn[2,2] * matU_Horizon[1,2]) + (matB_Dyn[2,3] * matU_Horizon[1,3]) + (matB_Dyn[2,4] * matU_Horizon[1,4]) + (matB_Dyn[2,5] * matU_Horizon[1,5]) + (matB_Dyn[2,6] * matU_Horizon[1,6]) + (matB_Dyn[2,7] * matU_Horizon[1,7]) + (matB_Dyn[2,8] * matU_Horizon[1,8]);
        matX_Horizon[2,3] := (matA_Dyn[3,1] * matX_Horizon[1,1]) + (matA_Dyn[3,2] * matX_Horizon[1,2]) + (matA_Dyn[3,3] * matX_Horizon[1,3]) + (matA_Dyn[3,4] * matX_Horizon[1,4]) + (matA_Dyn[3,5] * matX_Horizon[1,5]) + (matA_Dyn[3,6] * matX_Horizon[1,6]) + (matA_Dyn[3,7] * matX_Horizon[1,7]) + (matA_Dyn[3,8] * matX_Horizon[1,8]) + (matB_Dyn[3,1] * matU_Horizon[1,1]) + (matB_Dyn[3,2] * matU_Horizon[1,2]) + (matB_Dyn[3,3] * matU_Horizon[1,3]) + (matB_Dyn[3,4] * matU_Horizon[1,4]) + (matB_Dyn[3,5] * matU_Horizon[1,5]) + (matB_Dyn[3,6] * matU_Horizon[1,6]) + (matB_Dyn[3,7] * matU_Horizon[1,7]) + (matB_Dyn[3,8] * matU_Horizon[1,8]);
        matX_Horizon[2,4] := (matA_Dyn[4,1] * matX_Horizon[1,1]) + (matA_Dyn[4,2] * matX_Horizon[1,2]) + (matA_Dyn[4,3] * matX_Horizon[1,3]) + (matA_Dyn[4,4] * matX_Horizon[1,4]) + (matA_Dyn[4,5] * matX_Horizon[1,5]) + (matA_Dyn[4,6] * matX_Horizon[1,6]) + (matA_Dyn[4,7] * matX_Horizon[1,7]) + (matA_Dyn[4,8] * matX_Horizon[1,8]) + (matB_Dyn[4,1] * matU_Horizon[1,1]) + (matB_Dyn[4,2] * matU_Horizon[1,2]) + (matB_Dyn[4,3] * matU_Horizon[1,3]) + (matB_Dyn[4,4] * matU_Horizon[1,4]) + (matB_Dyn[4,5] * matU_Horizon[1,5]) + (matB_Dyn[4,6] * matU_Horizon[1,6]) + (matB_Dyn[4,7] * matU_Horizon[1,7]) + (matB_Dyn[4,8] * matU_Horizon[1,8]);
        matX_Horizon[2,5] := (matA_Dyn[5,1] * matX_Horizon[1,1]) + (matA_Dyn[5,2] * matX_Horizon[1,2]) + (matA_Dyn[5,3] * matX_Horizon[1,3]) + (matA_Dyn[5,4] * matX_Horizon[1,4]) + (matA_Dyn[5,5] * matX_Horizon[1,5]) + (matA_Dyn[5,6] * matX_Horizon[1,6]) + (matA_Dyn[5,7] * matX_Horizon[1,7]) + (matA_Dyn[5,8] * matX_Horizon[1,8]) + (matB_Dyn[5,1] * matU_Horizon[1,1]) + (matB_Dyn[5,2] * matU_Horizon[1,2]) + (matB_Dyn[5,3] * matU_Horizon[1,3]) + (matB_Dyn[5,4] * matU_Horizon[1,4]) + (matB_Dyn[5,5] * matU_Horizon[1,5]) + (matB_Dyn[5,6] * matU_Horizon[1,6]) + (matB_Dyn[5,7] * matU_Horizon[1,7]) + (matB_Dyn[5,8] * matU_Horizon[1,8]);
        matX_Horizon[2,6] := (matA_Dyn[6,1] * matX_Horizon[1,1]) + (matA_Dyn[6,2] * matX_Horizon[1,2]) + (matA_Dyn[6,3] * matX_Horizon[1,3]) + (matA_Dyn[6,4] * matX_Horizon[1,4]) + (matA_Dyn[6,5] * matX_Horizon[1,5]) + (matA_Dyn[6,6] * matX_Horizon[1,6]) + (matA_Dyn[6,7] * matX_Horizon[1,7]) + (matA_Dyn[6,8] * matX_Horizon[1,8]) + (matB_Dyn[6,1] * matU_Horizon[1,1]) + (matB_Dyn[6,2] * matU_Horizon[1,2]) + (matB_Dyn[6,3] * matU_Horizon[1,3]) + (matB_Dyn[6,4] * matU_Horizon[1,4]) + (matB_Dyn[6,5] * matU_Horizon[1,5]) + (matB_Dyn[6,6] * matU_Horizon[1,6]) + (matB_Dyn[6,7] * matU_Horizon[1,7]) + (matB_Dyn[6,8] * matU_Horizon[1,8]);
        matX_Horizon[2,7] := (matA_Dyn[7,1] * matX_Horizon[1,1]) + (matA_Dyn[7,2] * matX_Horizon[1,2]) + (matA_Dyn[7,3] * matX_Horizon[1,3]) + (matA_Dyn[7,4] * matX_Horizon[1,4]) + (matA_Dyn[7,5] * matX_Horizon[1,5]) + (matA_Dyn[7,6] * matX_Horizon[1,6]) + (matA_Dyn[7,7] * matX_Horizon[1,7]) + (matA_Dyn[7,8] * matX_Horizon[1,8]) + (matB_Dyn[7,1] * matU_Horizon[1,1]) + (matB_Dyn[7,2] * matU_Horizon[1,2]) + (matB_Dyn[7,3] * matU_Horizon[1,3]) + (matB_Dyn[7,4] * matU_Horizon[1,4]) + (matB_Dyn[7,5] * matU_Horizon[1,5]) + (matB_Dyn[7,6] * matU_Horizon[1,6]) + (matB_Dyn[7,7] * matU_Horizon[1,7]) + (matB_Dyn[7,8] * matU_Horizon[1,8]);
        matX_Horizon[2,8] := (matA_Dyn[8,1] * matX_Horizon[1,1]) + (matA_Dyn[8,2] * matX_Horizon[1,2]) + (matA_Dyn[8,3] * matX_Horizon[1,3]) + (matA_Dyn[8,4] * matX_Horizon[1,4]) + (matA_Dyn[8,5] * matX_Horizon[1,5]) + (matA_Dyn[8,6] * matX_Horizon[1,6]) + (matA_Dyn[8,7] * matX_Horizon[1,7]) + (matA_Dyn[8,8] * matX_Horizon[1,8]) + (matB_Dyn[8,1] * matU_Horizon[1,1]) + (matB_Dyn[8,2] * matU_Horizon[1,2]) + (matB_Dyn[8,3] * matU_Horizon[1,3]) + (matB_Dyn[8,4] * matU_Horizon[1,4]) + (matB_Dyn[8,5] * matU_Horizon[1,5]) + (matB_Dyn[8,6] * matU_Horizon[1,6]) + (matB_Dyn[8,7] * matU_Horizon[1,7]) + (matB_Dyn[8,8] * matU_Horizon[1,8]);

        (* Horizon Stage k = 2 -> 3 *)
        matX_Horizon[3,1] := (matA_Dyn[1,1] * matX_Horizon[2,1]) + (matA_Dyn[1,2] * matX_Horizon[2,2]) + (matA_Dyn[1,3] * matX_Horizon[2,3]) + (matA_Dyn[1,4] * matX_Horizon[2,4]) + (matA_Dyn[1,5] * matX_Horizon[2,5]) + (matA_Dyn[1,6] * matX_Horizon[2,6]) + (matA_Dyn[1,7] * matX_Horizon[2,7]) + (matA_Dyn[1,8] * matX_Horizon[2,8]) + (matB_Dyn[1,1] * matU_Horizon[2,1]) + (matB_Dyn[1,2] * matU_Horizon[2,2]) + (matB_Dyn[1,3] * matU_Horizon[2,3]) + (matB_Dyn[1,4] * matU_Horizon[2,4]) + (matB_Dyn[1,5] * matU_Horizon[2,5]) + (matB_Dyn[1,6] * matU_Horizon[2,6]) + (matB_Dyn[1,7] * matU_Horizon[2,7]) + (matB_Dyn[1,8] * matU_Horizon[2,8]);
        matX_Horizon[3,2] := (matA_Dyn[2,1] * matX_Horizon[2,1]) + (matA_Dyn[2,2] * matX_Horizon[2,2]) + (matA_Dyn[2,3] * matX_Horizon[2,3]) + (matA_Dyn[2,4] * matX_Horizon[2,4]) + (matA_Dyn[2,5] * matX_Horizon[2,5]) + (matA_Dyn[2,6] * matX_Horizon[2,6]) + (matA_Dyn[2,7] * matX_Horizon[2,7]) + (matA_Dyn[2,8] * matX_Horizon[2,8]) + (matB_Dyn[2,1] * matU_Horizon[2,1]) + (matB_Dyn[2,2] * matU_Horizon[2,2]) + (matB_Dyn[2,3] * matU_Horizon[2,3]) + (matB_Dyn[2,4] * matU_Horizon[2,4]) + (matB_Dyn[2,5] * matU_Horizon[2,5]) + (matB_Dyn[2,6] * matU_Horizon[2,6]) + (matB_Dyn[2,7] * matU_Horizon[2,7]) + (matB_Dyn[2,8] * matU_Horizon[2,8]);
        matX_Horizon[3,3] := (matA_Dyn[3,1] * matX_Horizon[2,1]) + (matA_Dyn[3,2] * matX_Horizon[2,2]) + (matA_Dyn[3,3] * matX_Horizon[2,3]) + (matA_Dyn[3,4] * matX_Horizon[2,4]) + (matA_Dyn[3,5] * matX_Horizon[2,5]) + (matA_Dyn[3,6] * matX_Horizon[2,6]) + (matA_Dyn[3,7] * matX_Horizon[2,7]) + (matA_Dyn[3,8] * matX_Horizon[2,8]) + (matB_Dyn[3,1] * matU_Horizon[2,1]) + (matB_Dyn[3,2] * matU_Horizon[2,2]) + (matB_Dyn[3,3] * matU_Horizon[2,3]) + (matB_Dyn[3,4] * matU_Horizon[2,4]) + (matB_Dyn[3,5] * matU_Horizon[2,5]) + (matB_Dyn[3,6] * matU_Horizon[2,6]) + (matB_Dyn[3,7] * matU_Horizon[2,7]) + (matB_Dyn[3,8] * matU_Horizon[2,8]);
        matX_Horizon[3,4] := (matA_Dyn[4,1] * matX_Horizon[2,1]) + (matA_Dyn[4,2] * matX_Horizon[2,2]) + (matA_Dyn[4,3] * matX_Horizon[2,3]) + (matA_Dyn[4,4] * matX_Horizon[2,4]) + (matA_Dyn[4,5] * matX_Horizon[2,5]) + (matA_Dyn[4,6] * matX_Horizon[2,6]) + (matA_Dyn[4,7] * matX_Horizon[2,7]) + (matA_Dyn[4,8] * matX_Horizon[2,8]) + (matB_Dyn[4,1] * matU_Horizon[2,1]) + (matB_Dyn[4,2] * matU_Horizon[2,2]) + (matB_Dyn[4,3] * matU_Horizon[2,3]) + (matB_Dyn[4,4] * matU_Horizon[2,4]) + (matB_Dyn[4,5] * matU_Horizon[2,5]) + (matB_Dyn[4,6] * matU_Horizon[2,6]) + (matB_Dyn[4,7] * matU_Horizon[2,7]) + (matB_Dyn[4,8] * matU_Horizon[2,8]);
        matX_Horizon[3,5] := (matA_Dyn[5,1] * matX_Horizon[2,1]) + (matA_Dyn[5,2] * matX_Horizon[2,2]) + (matA_Dyn[5,3] * matX_Horizon[2,3]) + (matA_Dyn[5,4] * matX_Horizon[2,4]) + (matA_Dyn[5,5] * matX_Horizon[2,5]) + (matA_Dyn[5,6] * matX_Horizon[2,6]) + (matA_Dyn[5,7] * matX_Horizon[2,7]) + (matA_Dyn[5,8] * matX_Horizon[2,8]) + (matB_Dyn[5,1] * matU_Horizon[2,1]) + (matB_Dyn[5,2] * matU_Horizon[2,2]) + (matB_Dyn[5,3] * matU_Horizon[2,3]) + (matB_Dyn[5,4] * matU_Horizon[2,4]) + (matB_Dyn[5,5] * matU_Horizon[2,5]) + (matB_Dyn[5,6] * matU_Horizon[2,6]) + (matB_Dyn[5,7] * matU_Horizon[2,7]) + (matB_Dyn[5,8] * matU_Horizon[2,8]);
        matX_Horizon[3,6] := (matA_Dyn[6,1] * matX_Horizon[2,1]) + (matA_Dyn[6,2] * matX_Horizon[2,2]) + (matA_Dyn[6,3] * matX_Horizon[2,3]) + (matA_Dyn[6,4] * matX_Horizon[2,4]) + (matA_Dyn[6,5] * matX_Horizon[2,5]) + (matA_Dyn[6,6] * matX_Horizon[2,6]) + (matA_Dyn[6,7] * matX_Horizon[2,7]) + (matA_Dyn[6,8] * matX_Horizon[2,8]) + (matB_Dyn[6,1] * matU_Horizon[2,1]) + (matB_Dyn[6,2] * matU_Horizon[2,2]) + (matB_Dyn[6,3] * matU_Horizon[2,3]) + (matB_Dyn[6,4] * matU_Horizon[2,4]) + (matB_Dyn[6,5] * matU_Horizon[2,5]) + (matB_Dyn[6,6] * matU_Horizon[2,6]) + (matB_Dyn[6,7] * matU_Horizon[2,7]) + (matB_Dyn[6,8] * matU_Horizon[2,8]);
        matX_Horizon[3,7] := (matA_Dyn[7,1] * matX_Horizon[2,1]) + (matA_Dyn[7,2] * matX_Horizon[2,2]) + (matA_Dyn[7,3] * matX_Horizon[2,3]) + (matA_Dyn[7,4] * matX_Horizon[2,4]) + (matA_Dyn[7,5] * matX_Horizon[2,5]) + (matA_Dyn[7,6] * matX_Horizon[2,6]) + (matA_Dyn[7,7] * matX_Horizon[2,7]) + (matA_Dyn[7,8] * matX_Horizon[2,8]) + (matB_Dyn[7,1] * matU_Horizon[2,1]) + (matB_Dyn[7,2] * matU_Horizon[2,2]) + (matB_Dyn[7,3] * matU_Horizon[2,3]) + (matB_Dyn[7,4] * matU_Horizon[2,4]) + (matB_Dyn[7,5] * matU_Horizon[2,5]) + (matB_Dyn[7,6] * matU_Horizon[2,6]) + (matB_Dyn[7,7] * matU_Horizon[2,7]) + (matB_Dyn[7,8] * matU_Horizon[2,8]);
        matX_Horizon[3,8] := (matA_Dyn[8,1] * matX_Horizon[2,1]) + (matA_Dyn[8,2] * matX_Horizon[2,2]) + (matA_Dyn[8,3] * matX_Horizon[2,3]) + (matA_Dyn[8,4] * matX_Horizon[2,4]) + (matA_Dyn[8,5] * matX_Horizon[2,5]) + (matA_Dyn[8,6] * matX_Horizon[2,6]) + (matA_Dyn[8,7] * matX_Horizon[2,7]) + (matA_Dyn[8,8] * matX_Horizon[2,8]) + (matB_Dyn[8,1] * matU_Horizon[2,1]) + (matB_Dyn[8,2] * matU_Horizon[2,2]) + (matB_Dyn[8,3] * matU_Horizon[2,3]) + (matB_Dyn[8,4] * matU_Horizon[2,4]) + (matB_Dyn[8,5] * matU_Horizon[2,5]) + (matB_Dyn[8,6] * matU_Horizon[2,6]) + (matB_Dyn[8,7] * matU_Horizon[2,7]) + (matB_Dyn[8,8] * matU_Horizon[2,8]);

        (* Horizon Stage k = 3 -> 4 *)
        matX_Horizon[4,1] := (matA_Dyn[1,1] * matX_Horizon[3,1]) + (matA_Dyn[1,2] * matX_Horizon[3,2]) + (matA_Dyn[1,3] * matX_Horizon[3,3]) + (matA_Dyn[1,4] * matX_Horizon[3,4]) + (matA_Dyn[1,5] * matX_Horizon[3,5]) + (matA_Dyn[1,6] * matX_Horizon[3,6]) + (matA_Dyn[1,7] * matX_Horizon[3,7]) + (matA_Dyn[1,8] * matX_Horizon[3,8]) + (matB_Dyn[1,1] * matU_Horizon[3,1]) + (matB_Dyn[1,2] * matU_Horizon[3,2]) + (matB_Dyn[1,3] * matU_Horizon[3,3]) + (matB_Dyn[1,4] * matU_Horizon[3,4]) + (matB_Dyn[1,5] * matU_Horizon[3,5]) + (matB_Dyn[1,6] * matU_Horizon[3,6]) + (matB_Dyn[1,7] * matU_Horizon[3,7]) + (matB_Dyn[1,8] * matU_Horizon[3,8]);
        matX_Horizon[4,2] := (matA_Dyn[2,1] * matX_Horizon[3,1]) + (matA_Dyn[2,2] * matX_Horizon[3,2]) + (matA_Dyn[2,3] * matX_Horizon[3,3]) + (matA_Dyn[2,4] * matX_Horizon[3,4]) + (matA_Dyn[2,5] * matX_Horizon[3,5]) + (matA_Dyn[2,6] * matX_Horizon[3,6]) + (matA_Dyn[2,7] * matX_Horizon[3,7]) + (matA_Dyn[2,8] * matX_Horizon[3,8]) + (matB_Dyn[2,1] * matU_Horizon[3,1]) + (matB_Dyn[2,2] * matU_Horizon[3,2]) + (matB_Dyn[2,3] * matU_Horizon[3,3]) + (matB_Dyn[2,4] * matU_Horizon[3,4]) + (matB_Dyn[2,5] * matU_Horizon[3,5]) + (matB_Dyn[2,6] * matU_Horizon[3,6]) + (matB_Dyn[2,7] * matU_Horizon[3,7]) + (matB_Dyn[2,8] * matU_Horizon[3,8]);
        matX_Horizon[4,3] := (matA_Dyn[3,1] * matX_Horizon[3,1]) + (matA_Dyn[3,2] * matX_Horizon[3,2]) + (matA_Dyn[3,3] * matX_Horizon[3,3]) + (matA_Dyn[3,4] * matX_Horizon[3,4]) + (matA_Dyn[3,5] * matX_Horizon[3,5]) + (matA_Dyn[3,6] * matX_Horizon[3,6]) + (matA_Dyn[3,7] * matX_Horizon[3,7]) + (matA_Dyn[3,8] * matX_Horizon[3,8]) + (matB_Dyn[3,1] * matU_Horizon[3,1]) + (matB_Dyn[3,2] * matU_Horizon[3,2]) + (matB_Dyn[3,3] * matU_Horizon[3,3]) + (matB_Dyn[3,4] * matU_Horizon[3,4]) + (matB_Dyn[3,5] * matU_Horizon[3,5]) + (matB_Dyn[3,6] * matU_Horizon[3,6]) + (matB_Dyn[3,7] * matU_Horizon[3,7]) + (matB_Dyn[3,8] * matU_Horizon[3,8]);
        matX_Horizon[4,4] := (matA_Dyn[4,1] * matX_Horizon[3,1]) + (matA_Dyn[4,2] * matX_Horizon[3,2]) + (matA_Dyn[4,3] * matX_Horizon[3,3]) + (matA_Dyn[4,4] * matX_Horizon[3,4]) + (matA_Dyn[4,5] * matX_Horizon[3,5]) + (matA_Dyn[4,6] * matX_Horizon[3,6]) + (matA_Dyn[4,7] * matX_Horizon[3,7]) + (matA_Dyn[4,8] * matX_Horizon[3,8]) + (matB_Dyn[4,1] * matU_Horizon[3,1]) + (matB_Dyn[4,2] * matU_Horizon[3,2]) + (matB_Dyn[4,3] * matU_Horizon[3,3]) + (matB_Dyn[4,4] * matU_Horizon[3,4]) + (matB_Dyn[4,5] * matU_Horizon[3,5]) + (matB_Dyn[4,6] * matU_Horizon[3,6]) + (matB_Dyn[4,7] * matU_Horizon[3,7]) + (matB_Dyn[4,8] * matU_Horizon[3,8]);
        matX_Horizon[4,5] := (matA_Dyn[5,1] * matX_Horizon[3,1]) + (matA_Dyn[5,2] * matX_Horizon[3,2]) + (matA_Dyn[5,3] * matX_Horizon[3,3]) + (matA_Dyn[5,4] * matX_Horizon[3,4]) + (matA_Dyn[5,5] * matX_Horizon[3,5]) + (matA_Dyn[5,6] * matX_Horizon[3,6]) + (matA_Dyn[5,7] * matX_Horizon[3,7]) + (matA_Dyn[5,8] * matX_Horizon[3,8]) + (matB_Dyn[5,1] * matU_Horizon[3,1]) + (matB_Dyn[5,2] * matU_Horizon[3,2]) + (matB_Dyn[5,3] * matU_Horizon[3,3]) + (matB_Dyn[5,4] * matU_Horizon[3,4]) + (matB_Dyn[5,5] * matU_Horizon[3,5]) + (matB_Dyn[5,6] * matU_Horizon[3,6]) + (matB_Dyn[5,7] * matU_Horizon[3,7]) + (matB_Dyn[5,8] * matU_Horizon[3,8]);
        matX_Horizon[4,6] := (matA_Dyn[6,1] * matX_Horizon[3,1]) + (matA_Dyn[6,2] * matX_Horizon[3,2]) + (matA_Dyn[6,3] * matX_Horizon[3,3]) + (matA_Dyn[6,4] * matX_Horizon[3,4]) + (matA_Dyn[6,5] * matX_Horizon[3,5]) + (matA_Dyn[6,6] * matX_Horizon[3,6]) + (matA_Dyn[6,7] * matX_Horizon[3,7]) + (matA_Dyn[6,8] * matX_Horizon[3,8]) + (matB_Dyn[6,1] * matU_Horizon[3,1]) + (matB_Dyn[6,2] * matU_Horizon[3,2]) + (matB_Dyn[6,3] * matU_Horizon[3,3]) + (matB_Dyn[6,4] * matU_Horizon[3,4]) + (matB_Dyn[6,5] * matU_Horizon[3,5]) + (matB_Dyn[6,6] * matU_Horizon[3,6]) + (matB_Dyn[6,7] * matU_Horizon[3,7]) + (matB_Dyn[6,8] * matU_Horizon[3,8]);
        matX_Horizon[4,7] := (matA_Dyn[7,1] * matX_Horizon[3,1]) + (matA_Dyn[7,2] * matX_Horizon[3,2]) + (matA_Dyn[7,3] * matX_Horizon[3,3]) + (matA_Dyn[7,4] * matX_Horizon[3,4]) + (matA_Dyn[7,5] * matX_Horizon[3,5]) + (matA_Dyn[7,6] * matX_Horizon[3,6]) + (matA_Dyn[7,7] * matX_Horizon[3,7]) + (matA_Dyn[7,8] * matX_Horizon[3,8]) + (matB_Dyn[7,1] * matU_Horizon[3,1]) + (matB_Dyn[7,2] * matU_Horizon[3,2]) + (matB_Dyn[7,3] * matU_Horizon[3,3]) + (matB_Dyn[7,4] * matU_Horizon[3,4]) + (matB_Dyn[7,5] * matU_Horizon[3,5]) + (matB_Dyn[7,6] * matU_Horizon[3,6]) + (matB_Dyn[7,7] * matU_Horizon[3,7]) + (matB_Dyn[7,8] * matU_Horizon[3,8]);
        matX_Horizon[4,8] := (matA_Dyn[8,1] * matX_Horizon[3,1]) + (matA_Dyn[8,2] * matX_Horizon[3,2]) + (matA_Dyn[8,3] * matX_Horizon[3,3]) + (matA_Dyn[8,4] * matX_Horizon[3,4]) + (matA_Dyn[8,5] * matX_Horizon[3,5]) + (matA_Dyn[8,6] * matX_Horizon[3,6]) + (matA_Dyn[8,7] * matX_Horizon[3,7]) + (matA_Dyn[8,8] * matX_Horizon[3,8]) + (matB_Dyn[8,1] * matU_Horizon[3,1]) + (matB_Dyn[8,2] * matU_Horizon[3,2]) + (matB_Dyn[8,3] * matU_Horizon[3,3]) + (matB_Dyn[8,4] * matU_Horizon[3,4]) + (matB_Dyn[8,5] * matU_Horizon[3,5]) + (matB_Dyn[8,6] * matU_Horizon[3,6]) + (matB_Dyn[8,7] * matU_Horizon[3,7]) + (matB_Dyn[8,8] * matU_Horizon[3,8]);

        (* Horizon Stage k = 4 -> 5 *)
        matX_Horizon[5,1] := (matA_Dyn[1,1] * matX_Horizon[4,1]) + (matA_Dyn[1,2] * matX_Horizon[4,2]) + (matA_Dyn[1,3] * matX_Horizon[4,3]) + (matA_Dyn[1,4] * matX_Horizon[4,4]) + (matA_Dyn[1,5] * matX_Horizon[4,5]) + (matA_Dyn[1,6] * matX_Horizon[4,6]) + (matA_Dyn[1,7] * matX_Horizon[4,7]) + (matA_Dyn[1,8] * matX_Horizon[4,8]) + (matB_Dyn[1,1] * matU_Horizon[4,1]) + (matB_Dyn[1,2] * matU_Horizon[4,2]) + (matB_Dyn[1,3] * matU_Horizon[4,3]) + (matB_Dyn[1,4] * matU_Horizon[4,4]) + (matB_Dyn[1,5] * matU_Horizon[4,5]) + (matB_Dyn[1,6] * matU_Horizon[4,6]) + (matB_Dyn[1,7] * matU_Horizon[4,7]) + (matB_Dyn[1,8] * matU_Horizon[4,8]);
        matX_Horizon[5,2] := (matA_Dyn[2,1] * matX_Horizon[4,1]) + (matA_Dyn[2,2] * matX_Horizon[4,2]) + (matA_Dyn[2,3] * matX_Horizon[4,3]) + (matA_Dyn[2,4] * matX_Horizon[4,4]) + (matA_Dyn[2,5] * matX_Horizon[4,5]) + (matA_Dyn[2,6] * matX_Horizon[4,6]) + (matA_Dyn[2,7] * matX_Horizon[4,7]) + (matA_Dyn[2,8] * matX_Horizon[4,8]) + (matB_Dyn[2,1] * matU_Horizon[4,1]) + (matB_Dyn[2,2] * matU_Horizon[4,2]) + (matB_Dyn[2,3] * matU_Horizon[4,3]) + (matB_Dyn[2,4] * matU_Horizon[4,4]) + (matB_Dyn[2,5] * matU_Horizon[4,5]) + (matB_Dyn[2,6] * matU_Horizon[4,6]) + (matB_Dyn[2,7] * matU_Horizon[4,7]) + (matB_Dyn[2,8] * matU_Horizon[4,8]);
        matX_Horizon[5,3] := (matA_Dyn[3,1] * matX_Horizon[4,1]) + (matA_Dyn[3,2] * matX_Horizon[4,2]) + (matA_Dyn[3,3] * matX_Horizon[4,3]) + (matA_Dyn[3,4] * matX_Horizon[4,4]) + (matA_Dyn[3,5] * matX_Horizon[4,5]) + (matA_Dyn[3,6] * matX_Horizon[4,6]) + (matA_Dyn[3,7] * matX_Horizon[4,7]) + (matA_Dyn[3,8] * matX_Horizon[4,8]) + (matB_Dyn[3,1] * matU_Horizon[4,1]) + (matB_Dyn[3,2] * matU_Horizon[4,2]) + (matB_Dyn[3,3] * matU_Horizon[4,3]) + (matB_Dyn[3,4] * matU_Horizon[4,4]) + (matB_Dyn[3,5] * matU_Horizon[4,5]) + (matB_Dyn[3,6] * matU_Horizon[4,6]) + (matB_Dyn[3,7] * matU_Horizon[4,7]) + (matB_Dyn[3,8] * matU_Horizon[4,8]);
        matX_Horizon[5,4] := (matA_Dyn[4,1] * matX_Horizon[4,1]) + (matA_Dyn[4,2] * matX_Horizon[4,2]) + (matA_Dyn[4,3] * matX_Horizon[4,3]) + (matA_Dyn[4,4] * matX_Horizon[4,4]) + (matA_Dyn[4,5] * matX_Horizon[4,5]) + (matA_Dyn[4,6] * matX_Horizon[4,6]) + (matA_Dyn[4,7] * matX_Horizon[4,7]) + (matA_Dyn[4,8] * matX_Horizon[4,8]) + (matB_Dyn[4,1] * matU_Horizon[4,1]) + (matB_Dyn[4,2] * matU_Horizon[4,2]) + (matB_Dyn[4,3] * matU_Horizon[4,3]) + (matB_Dyn[4,4] * matU_Horizon[4,4]) + (matB_Dyn[4,5] * matU_Horizon[4,5]) + (matB_Dyn[4,6] * matU_Horizon[4,6]) + (matB_Dyn[4,7] * matU_Horizon[4,7]) + (matB_Dyn[4,8] * matU_Horizon[4,8]);
        matX_Horizon[5,5] := (matA_Dyn[5,1] * matX_Horizon[4,1]) + (matA_Dyn[5,2] * matX_Horizon[4,2]) + (matA_Dyn[5,3] * matX_Horizon[4,3]) + (matA_Dyn[5,4] * matX_Horizon[4,4]) + (matA_Dyn[5,5] * matX_Horizon[4,5]) + (matA_Dyn[5,6] * matX_Horizon[4,6]) + (matA_Dyn[5,7] * matX_Horizon[4,7]) + (matA_Dyn[5,8] * matX_Horizon[4,8]) + (matB_Dyn[5,1] * matU_Horizon[4,1]) + (matB_Dyn[5,2] * matU_Horizon[4,2]) + (matB_Dyn[5,3] * matU_Horizon[4,3]) + (matB_Dyn[5,4] * matU_Horizon[4,4]) + (matB_Dyn[5,5] * matU_Horizon[4,5]) + (matB_Dyn[5,6] * matU_Horizon[4,6]) + (matB_Dyn[5,7] * matU_Horizon[4,7]) + (matB_Dyn[5,8] * matU_Horizon[4,8]);
        matX_Horizon[5,6] := (matA_Dyn[6,1] * matX_Horizon[4,1]) + (matA_Dyn[6,2] * matX_Horizon[4,2]) + (matA_Dyn[6,3] * matX_Horizon[4,3]) + (matA_Dyn[6,4] * matX_Horizon[4,4]) + (matA_Dyn[6,5] * matX_Horizon[4,5]) + (matA_Dyn[6,6] * matX_Horizon[4,6]) + (matA_Dyn[6,7] * matX_Horizon[4,7]) + (matA_Dyn[6,8] * matX_Horizon[4,8]) + (matB_Dyn[6,1] * matU_Horizon[4,1]) + (matB_Dyn[6,2] * matU_Horizon[4,2]) + (matB_Dyn[6,3] * matU_Horizon[4,3]) + (matB_Dyn[6,4] * matU_Horizon[4,4]) + (matB_Dyn[6,5] * matU_Horizon[4,5]) + (matB_Dyn[6,6] * matU_Horizon[4,6]) + (matB_Dyn[6,7] * matU_Horizon[4,7]) + (matB_Dyn[6,8] * matU_Horizon[4,8]);
        matX_Horizon[5,7] := (matA_Dyn[7,1] * matX_Horizon[4,1]) + (matA_Dyn[7,2] * matX_Horizon[4,2]) + (matA_Dyn[7,3] * matX_Horizon[4,3]) + (matA_Dyn[7,4] * matX_Horizon[4,4]) + (matA_Dyn[7,5] * matX_Horizon[4,5]) + (matA_Dyn[7,6] * matX_Horizon[4,6]) + (matA_Dyn[7,7] * matX_Horizon[4,7]) + (matA_Dyn[7,8] * matX_Horizon[4,8]) + (matB_Dyn[7,1] * matU_Horizon[4,1]) + (matB_Dyn[7,2] * matU_Horizon[4,2]) + (matB_Dyn[7,3] * matU_Horizon[4,3]) + (matB_Dyn[7,4] * matU_Horizon[4,4]) + (matB_Dyn[7,5] * matU_Horizon[4,5]) + (matB_Dyn[7,6] * matU_Horizon[4,6]) + (matB_Dyn[7,7] * matU_Horizon[4,7]) + (matB_Dyn[7,8] * matU_Horizon[4,8]);
        matX_Horizon[5,8] := (matA_Dyn[8,1] * matX_Horizon[4,1]) + (matA_Dyn[8,2] * matX_Horizon[4,2]) + (matA_Dyn[8,3] * matX_Horizon[4,3]) + (matA_Dyn[8,4] * matX_Horizon[4,4]) + (matA_Dyn[8,5] * matX_Horizon[4,5]) + (matA_Dyn[8,6] * matX_Horizon[4,6]) + (matA_Dyn[8,7] * matX_Horizon[4,7]) + (matA_Dyn[8,8] * matX_Horizon[4,8]) + (matB_Dyn[8,1] * matU_Horizon[4,1]) + (matB_Dyn[8,2] * matU_Horizon[4,2]) + (matB_Dyn[8,3] * matU_Horizon[4,3]) + (matB_Dyn[8,4] * matU_Horizon[4,4]) + (matB_Dyn[8,5] * matU_Horizon[4,5]) + (matB_Dyn[8,6] * matU_Horizon[4,6]) + (matB_Dyn[8,7] * matU_Horizon[4,7]) + (matB_Dyn[8,8] * matU_Horizon[4,8]);

        (* Horizon Stage k = 5 -> 6 *)
        matX_Horizon[6,1] := (matA_Dyn[1,1] * matX_Horizon[5,1]) + (matA_Dyn[1,2] * matX_Horizon[5,2]) + (matA_Dyn[1,3] * matX_Horizon[5,3]) + (matA_Dyn[1,4] * matX_Horizon[5,4]) + (matA_Dyn[1,5] * matX_Horizon[5,5]) + (matA_Dyn[1,6] * matX_Horizon[5,6]) + (matA_Dyn[1,7] * matX_Horizon[5,7]) + (matA_Dyn[1,8] * matX_Horizon[5,8]) + (matB_Dyn[1,1] * matU_Horizon[5,1]) + (matB_Dyn[1,2] * matU_Horizon[5,2]) + (matB_Dyn[1,3] * matU_Horizon[5,3]) + (matB_Dyn[1,4] * matU_Horizon[5,4]) + (matB_Dyn[1,5] * matU_Horizon[5,5]) + (matB_Dyn[1,6] * matU_Horizon[5,6]) + (matB_Dyn[1,7] * matU_Horizon[5,7]) + (matB_Dyn[1,8] * matU_Horizon[5,8]);
        matX_Horizon[6,2] := (matA_Dyn[2,1] * matX_Horizon[5,1]) + (matA_Dyn[2,2] * matX_Horizon[5,2]) + (matA_Dyn[2,3] * matX_Horizon[5,3]) + (matA_Dyn[2,4] * matX_Horizon[5,4]) + (matA_Dyn[2,5] * matX_Horizon[5,5]) + (matA_Dyn[2,6] * matX_Horizon[5,6]) + (matA_Dyn[2,7] * matX_Horizon[5,7]) + (matA_Dyn[2,8] * matX_Horizon[5,8]) + (matB_Dyn[2,1] * matU_Horizon[5,1]) + (matB_Dyn[2,2] * matU_Horizon[5,2]) + (matB_Dyn[2,3] * matU_Horizon[5,3]) + (matB_Dyn[2,4] * matU_Horizon[5,4]) + (matB_Dyn[2,5] * matU_Horizon[5,5]) + (matB_Dyn[2,6] * matU_Horizon[5,6]) + (matB_Dyn[2,7] * matU_Horizon[5,7]) + (matB_Dyn[2,8] * matU_Horizon[5,8]);
        matX_Horizon[6,3] := (matA_Dyn[3,1] * matX_Horizon[5,1]) + (matA_Dyn[3,2] * matX_Horizon[5,2]) + (matA_Dyn[3,3] * matX_Horizon[5,3]) + (matA_Dyn[3,4] * matX_Horizon[5,4]) + (matA_Dyn[3,5] * matX_Horizon[5,5]) + (matA_Dyn[3,6] * matX_Horizon[5,6]) + (matA_Dyn[3,7] * matX_Horizon[5,7]) + (matA_Dyn[3,8] * matX_Horizon[5,8]) + (matB_Dyn[3,1] * matU_Horizon[5,1]) + (matB_Dyn[3,2] * matU_Horizon[5,2]) + (matB_Dyn[3,3] * matU_Horizon[5,3]) + (matB_Dyn[3,4] * matU_Horizon[5,4]) + (matB_Dyn[3,5] * matU_Horizon[5,5]) + (matB_Dyn[3,6] * matU_Horizon[5,6]) + (matB_Dyn[3,7] * matU_Horizon[5,7]) + (matB_Dyn[3,8] * matU_Horizon[5,8]);
        matX_Horizon[6,4] := (matA_Dyn[4,1] * matX_Horizon[5,1]) + (matA_Dyn[4,2] * matX_Horizon[5,2]) + (matA_Dyn[4,3] * matX_Horizon[5,3]) + (matA_Dyn[4,4] * matX_Horizon[5,4]) + (matA_Dyn[4,5] * matX_Horizon[5,5]) + (matA_Dyn[4,6] * matX_Horizon[5,6]) + (matA_Dyn[4,7] * matX_Horizon[5,7]) + (matA_Dyn[4,8] * matX_Horizon[5,8]) + (matB_Dyn[4,1] * matU_Horizon[5,1]) + (matB_Dyn[4,2] * matU_Horizon[5,2]) + (matB_Dyn[4,3] * matU_Horizon[5,3]) + (matB_Dyn[4,4] * matU_Horizon[5,4]) + (matB_Dyn[4,5] * matU_Horizon[5,5]) + (matB_Dyn[4,6] * matU_Horizon[5,6]) + (matB_Dyn[4,7] * matU_Horizon[5,7]) + (matB_Dyn[4,8] * matU_Horizon[5,8]);
        matX_Horizon[6,5] := (matA_Dyn[5,1] * matX_Horizon[5,1]) + (matA_Dyn[5,2] * matX_Horizon[5,2]) + (matA_Dyn[5,3] * matX_Horizon[5,3]) + (matA_Dyn[5,4] * matX_Horizon[5,4]) + (matA_Dyn[5,5] * matX_Horizon[5,5]) + (matA_Dyn[5,6] * matX_Horizon[5,6]) + (matA_Dyn[5,7] * matX_Horizon[5,7]) + (matA_Dyn[5,8] * matX_Horizon[5,8]) + (matB_Dyn[5,1] * matU_Horizon[5,1]) + (matB_Dyn[5,2] * matU_Horizon[5,2]) + (matB_Dyn[5,3] * matU_Horizon[5,3]) + (matB_Dyn[5,4] * matU_Horizon[5,4]) + (matB_Dyn[5,5] * matU_Horizon[5,5]) + (matB_Dyn[5,6] * matU_Horizon[5,6]) + (matB_Dyn[5,7] * matU_Horizon[5,7]) + (matB_Dyn[5,8] * matU_Horizon[5,8]);
        matX_Horizon[6,6] := (matA_Dyn[6,1] * matX_Horizon[5,1]) + (matA_Dyn[6,2] * matX_Horizon[5,2]) + (matA_Dyn[6,3] * matX_Horizon[5,3]) + (matA_Dyn[6,4] * matX_Horizon[5,4]) + (matA_Dyn[6,5] * matX_Horizon[5,5]) + (matA_Dyn[6,6] * matX_Horizon[5,6]) + (matA_Dyn[6,7] * matX_Horizon[5,7]) + (matA_Dyn[6,8] * matX_Horizon[5,8]) + (matB_Dyn[6,1] * matU_Horizon[5,1]) + (matB_Dyn[6,2] * matU_Horizon[5,2]) + (matB_Dyn[6,3] * matU_Horizon[5,3]) + (matB_Dyn[6,4] * matU_Horizon[5,4]) + (matB_Dyn[6,5] * matU_Horizon[5,5]) + (matB_Dyn[6,6] * matU_Horizon[5,6]) + (matB_Dyn[6,7] * matU_Horizon[5,7]) + (matB_Dyn[6,8] * matU_Horizon[5,8]);
        matX_Horizon[6,7] := (matA_Dyn[7,1] * matX_Horizon[5,1]) + (matA_Dyn[7,2] * matX_Horizon[5,2]) + (matA_Dyn[7,3] * matX_Horizon[5,3]) + (matA_Dyn[7,4] * matX_Horizon[5,4]) + (matA_Dyn[7,5] * matX_Horizon[5,5]) + (matA_Dyn[7,6] * matX_Horizon[5,6]) + (matA_Dyn[7,7] * matX_Horizon[5,7]) + (matA_Dyn[7,8] * matX_Horizon[5,8]) + (matB_Dyn[7,1] * matU_Horizon[5,1]) + (matB_Dyn[7,2] * matU_Horizon[5,2]) + (matB_Dyn[7,3] * matU_Horizon[5,3]) + (matB_Dyn[7,4] * matU_Horizon[5,4]) + (matB_Dyn[7,5] * matU_Horizon[5,5]) + (matB_Dyn[7,6] * matU_Horizon[5,6]) + (matB_Dyn[7,7] * matU_Horizon[5,7]) + (matB_Dyn[7,8] * matU_Horizon[5,8]);
        matX_Horizon[6,8] := (matA_Dyn[8,1] * matX_Horizon[5,1]) + (matA_Dyn[8,2] * matX_Horizon[5,2]) + (matA_Dyn[8,3] * matX_Horizon[5,3]) + (matA_Dyn[8,4] * matX_Horizon[5,4]) + (matA_Dyn[8,5] * matX_Horizon[5,5]) + (matA_Dyn[8,6] * matX_Horizon[5,6]) + (matA_Dyn[8,7] * matX_Horizon[5,7]) + (matA_Dyn[8,8] * matX_Horizon[5,8]) + (matB_Dyn[8,1] * matU_Horizon[5,1]) + (matB_Dyn[8,2] * matU_Horizon[5,2]) + (matB_Dyn[8,3] * matU_Horizon[5,3]) + (matB_Dyn[8,4] * matU_Horizon[5,4]) + (matB_Dyn[8,5] * matU_Horizon[5,5]) + (matB_Dyn[8,6] * matU_Horizon[5,6]) + (matB_Dyn[8,7] * matU_Horizon[5,7]) + (matB_Dyn[8,8] * matU_Horizon[5,8]);

        (* Horizon Stage k = 6 -> 7 *)
        matX_Horizon[7,1] := (matA_Dyn[1,1] * matX_Horizon[6,1]) + (matA_Dyn[1,2] * matX_Horizon[6,2]) + (matA_Dyn[1,3] * matX_Horizon[6,3]) + (matA_Dyn[1,4] * matX_Horizon[6,4]) + (matA_Dyn[1,5] * matX_Horizon[6,5]) + (matA_Dyn[1,6] * matX_Horizon[6,6]) + (matA_Dyn[1,7] * matX_Horizon[6,7]) + (matA_Dyn[1,8] * matX_Horizon[6,8]) + (matB_Dyn[1,1] * matU_Horizon[6,1]) + (matB_Dyn[1,2] * matU_Horizon[6,2]) + (matB_Dyn[1,3] * matU_Horizon[6,3]) + (matB_Dyn[1,4] * matU_Horizon[6,4]) + (matB_Dyn[1,5] * matU_Horizon[6,5]) + (matB_Dyn[1,6] * matU_Horizon[6,6]) + (matB_Dyn[1,7] * matU_Horizon[6,7]) + (matB_Dyn[1,8] * matU_Horizon[6,8]);
        matX_Horizon[7,2] := (matA_Dyn[2,1] * matX_Horizon[6,1]) + (matA_Dyn[2,2] * matX_Horizon[6,2]) + (matA_Dyn[2,3] * matX_Horizon[6,3]) + (matA_Dyn[2,4] * matX_Horizon[6,4]) + (matA_Dyn[2,5] * matX_Horizon[6,5]) + (matA_Dyn[2,6] * matX_Horizon[6,6]) + (matA_Dyn[2,7] * matX_Horizon[6,7]) + (matA_Dyn[2,8] * matX_Horizon[6,8]) + (matB_Dyn[2,1] * matU_Horizon[6,1]) + (matB_Dyn[2,2] * matU_Horizon[6,2]) + (matB_Dyn[2,3] * matU_Horizon[6,3]) + (matB_Dyn[2,4] * matU_Horizon[6,4]) + (matB_Dyn[2,5] * matU_Horizon[6,5]) + (matB_Dyn[2,6] * matU_Horizon[6,6]) + (matB_Dyn[2,7] * matU_Horizon[6,7]) + (matB_Dyn[2,8] * matU_Horizon[6,8]);
        matX_Horizon[7,3] := (matA_Dyn[3,1] * matX_Horizon[6,1]) + (matA_Dyn[3,2] * matX_Horizon[6,2]) + (matA_Dyn[3,3] * matX_Horizon[6,3]) + (matA_Dyn[3,4] * matX_Horizon[6,4]) + (matA_Dyn[3,5] * matX_Horizon[6,5]) + (matA_Dyn[3,6] * matX_Horizon[6,6]) + (matA_Dyn[3,7] * matX_Horizon[6,7]) + (matA_Dyn[3,8] * matX_Horizon[6,8]) + (matB_Dyn[3,1] * matU_Horizon[6,1]) + (matB_Dyn[3,2] * matU_Horizon[6,2]) + (matB_Dyn[3,3] * matU_Horizon[6,3]) + (matB_Dyn[3,4] * matU_Horizon[6,4]) + (matB_Dyn[3,5] * matU_Horizon[6,5]) + (matB_Dyn[3,6] * matU_Horizon[6,6]) + (matB_Dyn[3,7] * matU_Horizon[6,7]) + (matB_Dyn[3,8] * matU_Horizon[6,8]);
        matX_Horizon[7,4] := (matA_Dyn[4,1] * matX_Horizon[6,1]) + (matA_Dyn[4,2] * matX_Horizon[6,2]) + (matA_Dyn[4,3] * matX_Horizon[6,3]) + (matA_Dyn[4,4] * matX_Horizon[6,4]) + (matA_Dyn[4,5] * matX_Horizon[6,5]) + (matA_Dyn[4,6] * matX_Horizon[6,6]) + (matA_Dyn[4,7] * matX_Horizon[6,7]) + (matA_Dyn[4,8] * matX_Horizon[6,8]) + (matB_Dyn[4,1] * matU_Horizon[6,1]) + (matB_Dyn[4,2] * matU_Horizon[6,2]) + (matB_Dyn[4,3] * matU_Horizon[6,3]) + (matB_Dyn[4,4] * matU_Horizon[6,4]) + (matB_Dyn[4,5] * matU_Horizon[6,5]) + (matB_Dyn[4,6] * matU_Horizon[6,6]) + (matB_Dyn[4,7] * matU_Horizon[6,7]) + (matB_Dyn[4,8] * matU_Horizon[6,8]);
        matX_Horizon[7,5] := (matA_Dyn[5,1] * matX_Horizon[6,1]) + (matA_Dyn[5,2] * matX_Horizon[6,2]) + (matA_Dyn[5,3] * matX_Horizon[6,3]) + (matA_Dyn[5,4] * matX_Horizon[6,4]) + (matA_Dyn[5,5] * matX_Horizon[6,5]) + (matA_Dyn[5,6] * matX_Horizon[6,6]) + (matA_Dyn[5,7] * matX_Horizon[6,7]) + (matA_Dyn[5,8] * matX_Horizon[6,8]) + (matB_Dyn[5,1] * matU_Horizon[6,1]) + (matB_Dyn[5,2] * matU_Horizon[6,2]) + (matB_Dyn[5,3] * matU_Horizon[6,3]) + (matB_Dyn[5,4] * matU_Horizon[6,4]) + (matB_Dyn[5,5] * matU_Horizon[6,5]) + (matB_Dyn[5,6] * matU_Horizon[6,6]) + (matB_Dyn[5,7] * matU_Horizon[6,7]) + (matB_Dyn[5,8] * matU_Horizon[6,8]);
        matX_Horizon[7,6] := (matA_Dyn[6,1] * matX_Horizon[6,1]) + (matA_Dyn[6,2] * matX_Horizon[6,2]) + (matA_Dyn[6,3] * matX_Horizon[6,3]) + (matA_Dyn[6,4] * matX_Horizon[6,4]) + (matA_Dyn[6,5] * matX_Horizon[6,5]) + (matA_Dyn[6,6] * matX_Horizon[6,6]) + (matA_Dyn[6,7] * matX_Horizon[6,7]) + (matA_Dyn[6,8] * matX_Horizon[6,8]) + (matB_Dyn[6,1] * matU_Horizon[6,1]) + (matB_Dyn[6,2] * matU_Horizon[6,2]) + (matB_Dyn[6,3] * matU_Horizon[6,3]) + (matB_Dyn[6,4] * matU_Horizon[6,4]) + (matB_Dyn[6,5] * matU_Horizon[6,5]) + (matB_Dyn[6,6] * matU_Horizon[6,6]) + (matB_Dyn[6,7] * matU_Horizon[6,7]) + (matB_Dyn[6,8] * matU_Horizon[6,8]);
        matX_Horizon[7,7] := (matA_Dyn[7,1] * matX_Horizon[6,1]) + (matA_Dyn[7,2] * matX_Horizon[6,2]) + (matA_Dyn[7,3] * matX_Horizon[6,3]) + (matA_Dyn[7,4] * matX_Horizon[6,4]) + (matA_Dyn[7,5] * matX_Horizon[6,5]) + (matA_Dyn[7,6] * matX_Horizon[6,6]) + (matA_Dyn[7,7] * matX_Horizon[6,7]) + (matA_Dyn[7,8] * matX_Horizon[6,8]) + (matB_Dyn[7,1] * matU_Horizon[6,1]) + (matB_Dyn[7,2] * matU_Horizon[6,2]) + (matB_Dyn[7,3] * matU_Horizon[6,3]) + (matB_Dyn[7,4] * matU_Horizon[6,4]) + (matB_Dyn[7,5] * matU_Horizon[6,5]) + (matB_Dyn[7,6] * matU_Horizon[6,6]) + (matB_Dyn[7,7] * matU_Horizon[6,7]) + (matB_Dyn[7,8] * matU_Horizon[6,8]);
        matX_Horizon[7,8] := (matA_Dyn[8,1] * matX_Horizon[6,1]) + (matA_Dyn[8,2] * matX_Horizon[6,2]) + (matA_Dyn[8,3] * matX_Horizon[6,3]) + (matA_Dyn[8,4] * matX_Horizon[6,4]) + (matA_Dyn[8,5] * matX_Horizon[6,5]) + (matA_Dyn[8,6] * matX_Horizon[6,6]) + (matA_Dyn[8,7] * matX_Horizon[6,7]) + (matA_Dyn[8,8] * matX_Horizon[6,8]) + (matB_Dyn[8,1] * matU_Horizon[6,1]) + (matB_Dyn[8,2] * matU_Horizon[6,2]) + (matB_Dyn[8,3] * matU_Horizon[6,3]) + (matB_Dyn[8,4] * matU_Horizon[6,4]) + (matB_Dyn[8,5] * matU_Horizon[6,5]) + (matB_Dyn[8,6] * matU_Horizon[6,6]) + (matB_Dyn[8,7] * matU_Horizon[6,7]) + (matB_Dyn[8,8] * matU_Horizon[6,8]);

        (* Horizon Stage k = 7 -> 8 *)
        matX_Horizon[8,1] := (matA_Dyn[1,1] * matX_Horizon[7,1]) + (matA_Dyn[1,2] * matX_Horizon[7,2]) + (matA_Dyn[1,3] * matX_Horizon[7,3]) + (matA_Dyn[1,4] * matX_Horizon[7,4]) + (matA_Dyn[1,5] * matX_Horizon[7,5]) + (matA_Dyn[1,6] * matX_Horizon[7,6]) + (matA_Dyn[1,7] * matX_Horizon[7,7]) + (matA_Dyn[1,8] * matX_Horizon[7,8]) + (matB_Dyn[1,1] * matU_Horizon[7,1]) + (matB_Dyn[1,2] * matU_Horizon[7,2]) + (matB_Dyn[1,3] * matU_Horizon[7,3]) + (matB_Dyn[1,4] * matU_Horizon[7,4]) + (matB_Dyn[1,5] * matU_Horizon[7,5]) + (matB_Dyn[1,6] * matU_Horizon[7,6]) + (matB_Dyn[1,7] * matU_Horizon[7,7]) + (matB_Dyn[1,8] * matU_Horizon[7,8]);
        matX_Horizon[8,2] := (matA_Dyn[2,1] * matX_Horizon[7,1]) + (matA_Dyn[2,2] * matX_Horizon[7,2]) + (matA_Dyn[2,3] * matX_Horizon[7,3]) + (matA_Dyn[2,4] * matX_Horizon[7,4]) + (matA_Dyn[2,5] * matX_Horizon[7,5]) + (matA_Dyn[2,6] * matX_Horizon[7,6]) + (matA_Dyn[2,7] * matX_Horizon[7,7]) + (matA_Dyn[2,8] * matX_Horizon[7,8]) + (matB_Dyn[2,1] * matU_Horizon[7,1]) + (matB_Dyn[2,2] * matU_Horizon[7,2]) + (matB_Dyn[2,3] * matU_Horizon[7,3]) + (matB_Dyn[2,4] * matU_Horizon[7,4]) + (matB_Dyn[2,5] * matU_Horizon[7,5]) + (matB_Dyn[2,6] * matU_Horizon[7,6]) + (matB_Dyn[2,7] * matU_Horizon[7,7]) + (matB_Dyn[2,8] * matU_Horizon[7,8]);
        matX_Horizon[8,3] := (matA_Dyn[3,1] * matX_Horizon[7,1]) + (matA_Dyn[3,2] * matX_Horizon[7,2]) + (matA_Dyn[3,3] * matX_Horizon[7,3]) + (matA_Dyn[3,4] * matX_Horizon[7,4]) + (matA_Dyn[3,5] * matX_Horizon[7,5]) + (matA_Dyn[3,6] * matX_Horizon[7,6]) + (matA_Dyn[3,7] * matX_Horizon[7,7]) + (matA_Dyn[3,8] * matX_Horizon[7,8]) + (matB_Dyn[3,1] * matU_Horizon[7,1]) + (matB_Dyn[3,2] * matU_Horizon[7,2]) + (matB_Dyn[3,3] * matU_Horizon[7,3]) + (matB_Dyn[3,4] * matU_Horizon[7,4]) + (matB_Dyn[3,5] * matU_Horizon[7,5]) + (matB_Dyn[3,6] * matU_Horizon[7,6]) + (matB_Dyn[3,7] * matU_Horizon[7,7]) + (matB_Dyn[3,8] * matU_Horizon[7,8]);
        matX_Horizon[8,4] := (matA_Dyn[4,1] * matX_Horizon[7,1]) + (matA_Dyn[4,2] * matX_Horizon[7,2]) + (matA_Dyn[4,3] * matX_Horizon[7,3]) + (matA_Dyn[4,4] * matX_Horizon[7,4]) + (matA_Dyn[4,5] * matX_Horizon[7,5]) + (matA_Dyn[4,6] * matX_Horizon[7,6]) + (matA_Dyn[4,7] * matX_Horizon[7,7]) + (matA_Dyn[4,8] * matX_Horizon[7,8]) + (matB_Dyn[4,1] * matU_Horizon[7,1]) + (matB_Dyn[4,2] * matU_Horizon[7,2]) + (matB_Dyn[4,3] * matU_Horizon[7,3]) + (matB_Dyn[4,4] * matU_Horizon[7,4]) + (matB_Dyn[4,5] * matU_Horizon[7,5]) + (matB_Dyn[4,6] * matU_Horizon[7,6]) + (matB_Dyn[4,7] * matU_Horizon[7,7]) + (matB_Dyn[4,8] * matU_Horizon[7,8]);
        matX_Horizon[8,5] := (matA_Dyn[5,1] * matX_Horizon[7,1]) + (matA_Dyn[5,2] * matX_Horizon[7,2]) + (matA_Dyn[5,3] * matX_Horizon[7,3]) + (matA_Dyn[5,4] * matX_Horizon[7,4]) + (matA_Dyn[5,5] * matX_Horizon[7,5]) + (matA_Dyn[5,6] * matX_Horizon[7,6]) + (matA_Dyn[5,7] * matX_Horizon[7,7]) + (matA_Dyn[5,8] * matX_Horizon[7,8]) + (matB_Dyn[5,1] * matU_Horizon[7,1]) + (matB_Dyn[5,2] * matU_Horizon[7,2]) + (matB_Dyn[5,3] * matU_Horizon[7,3]) + (matB_Dyn[5,4] * matU_Horizon[7,4]) + (matB_Dyn[5,5] * matU_Horizon[7,5]) + (matB_Dyn[5,6] * matU_Horizon[7,6]) + (matB_Dyn[5,7] * matU_Horizon[7,7]) + (matB_Dyn[5,8] * matU_Horizon[7,8]);
        matX_Horizon[8,6] := (matA_Dyn[6,1] * matX_Horizon[7,1]) + (matA_Dyn[6,2] * matX_Horizon[7,2]) + (matA_Dyn[6,3] * matX_Horizon[7,3]) + (matA_Dyn[6,4] * matX_Horizon[7,4]) + (matA_Dyn[6,5] * matX_Horizon[7,5]) + (matA_Dyn[6,6] * matX_Horizon[7,6]) + (matA_Dyn[6,7] * matX_Horizon[7,7]) + (matA_Dyn[6,8] * matX_Horizon[7,8]) + (matB_Dyn[6,1] * matU_Horizon[7,1]) + (matB_Dyn[6,2] * matU_Horizon[7,2]) + (matB_Dyn[6,3] * matU_Horizon[7,3]) + (matB_Dyn[6,4] * matU_Horizon[7,4]) + (matB_Dyn[6,5] * matU_Horizon[7,5]) + (matB_Dyn[6,6] * matU_Horizon[7,6]) + (matB_Dyn[6,7] * matU_Horizon[7,7]) + (matB_Dyn[6,8] * matU_Horizon[7,8]);
        matX_Horizon[8,7] := (matA_Dyn[7,1] * matX_Horizon[7,1]) + (matA_Dyn[7,2] * matX_Horizon[7,2]) + (matA_Dyn[7,3] * matX_Horizon[7,3]) + (matA_Dyn[7,4] * matX_Horizon[7,4]) + (matA_Dyn[7,5] * matX_Horizon[7,5]) + (matA_Dyn[7,6] * matX_Horizon[7,6]) + (matA_Dyn[7,7] * matX_Horizon[7,7]) + (matA_Dyn[7,8] * matX_Horizon[7,8]) + (matB_Dyn[7,1] * matU_Horizon[7,1]) + (matB_Dyn[7,2] * matU_Horizon[7,2]) + (matB_Dyn[7,3] * matU_Horizon[7,3]) + (matB_Dyn[7,4] * matU_Horizon[7,4]) + (matB_Dyn[7,5] * matU_Horizon[7,5]) + (matB_Dyn[7,6] * matU_Horizon[7,6]) + (matB_Dyn[7,7] * matU_Horizon[7,7]) + (matB_Dyn[7,8] * matU_Horizon[7,8]);
        matX_Horizon[8,8] := (matA_Dyn[8,1] * matX_Horizon[7,1]) + (matA_Dyn[8,2] * matX_Horizon[7,2]) + (matA_Dyn[8,3] * matX_Horizon[7,3]) + (matA_Dyn[8,4] * matX_Horizon[7,4]) + (matA_Dyn[8,5] * matX_Horizon[7,5]) + (matA_Dyn[8,6] * matX_Horizon[7,6]) + (matA_Dyn[8,7] * matX_Horizon[7,7]) + (matA_Dyn[8,8] * matX_Horizon[7,8]) + (matB_Dyn[8,1] * matU_Horizon[7,1]) + (matB_Dyn[8,2] * matU_Horizon[7,2]) + (matB_Dyn[8,3] * matU_Horizon[7,3]) + (matB_Dyn[8,4] * matU_Horizon[7,4]) + (matB_Dyn[8,5] * matU_Horizon[7,5]) + (matB_Dyn[8,6] * matU_Horizon[7,6]) + (matB_Dyn[8,7] * matU_Horizon[7,7]) + (matB_Dyn[8,8] * matU_Horizon[7,8]);

        (* 2. Trajectory Tracking Error Computation E[k] = X[k] - X_ref for k = 0..8 *)
        matE_Horizon[0,1] := matX_Horizon[0,1] - vecX_Ref[1]; matE_Horizon[0,2] := matX_Horizon[0,2] - vecX_Ref[2]; matE_Horizon[0,3] := matX_Horizon[0,3] - vecX_Ref[3]; matE_Horizon[0,4] := matX_Horizon[0,4] - vecX_Ref[4]; matE_Horizon[0,5] := matX_Horizon[0,5] - vecX_Ref[5]; matE_Horizon[0,6] := matX_Horizon[0,6] - vecX_Ref[6]; matE_Horizon[0,7] := matX_Horizon[0,7] - vecX_Ref[7]; matE_Horizon[0,8] := matX_Horizon[0,8] - vecX_Ref[8];
        matE_Horizon[1,1] := matX_Horizon[1,1] - vecX_Ref[1]; matE_Horizon[1,2] := matX_Horizon[1,2] - vecX_Ref[2]; matE_Horizon[1,3] := matX_Horizon[1,3] - vecX_Ref[3]; matE_Horizon[1,4] := matX_Horizon[1,4] - vecX_Ref[4]; matE_Horizon[1,5] := matX_Horizon[1,5] - vecX_Ref[5]; matE_Horizon[1,6] := matX_Horizon[1,6] - vecX_Ref[6]; matE_Horizon[1,7] := matX_Horizon[1,7] - vecX_Ref[7]; matE_Horizon[1,8] := matX_Horizon[1,8] - vecX_Ref[8];
        matE_Horizon[2,1] := matX_Horizon[2,1] - vecX_Ref[1]; matE_Horizon[2,2] := matX_Horizon[2,2] - vecX_Ref[2]; matE_Horizon[2,3] := matX_Horizon[2,3] - vecX_Ref[3]; matE_Horizon[2,4] := matX_Horizon[2,4] - vecX_Ref[4]; matE_Horizon[2,5] := matX_Horizon[2,5] - vecX_Ref[5]; matE_Horizon[2,6] := matX_Horizon[2,6] - vecX_Ref[6]; matE_Horizon[2,7] := matX_Horizon[2,7] - vecX_Ref[7]; matE_Horizon[2,8] := matX_Horizon[2,8] - vecX_Ref[8];
        matE_Horizon[3,1] := matX_Horizon[3,1] - vecX_Ref[1]; matE_Horizon[3,2] := matX_Horizon[3,2] - vecX_Ref[2]; matE_Horizon[3,3] := matX_Horizon[3,3] - vecX_Ref[3]; matE_Horizon[3,4] := matX_Horizon[3,4] - vecX_Ref[4]; matE_Horizon[3,5] := matX_Horizon[3,5] - vecX_Ref[5]; matE_Horizon[3,6] := matX_Horizon[3,6] - vecX_Ref[6]; matE_Horizon[3,7] := matX_Horizon[3,7] - vecX_Ref[7]; matE_Horizon[3,8] := matX_Horizon[3,8] - vecX_Ref[8];
        matE_Horizon[4,1] := matX_Horizon[4,1] - vecX_Ref[1]; matE_Horizon[4,2] := matX_Horizon[4,2] - vecX_Ref[2]; matE_Horizon[4,3] := matX_Horizon[4,3] - vecX_Ref[3]; matE_Horizon[4,4] := matX_Horizon[4,4] - vecX_Ref[4]; matE_Horizon[4,5] := matX_Horizon[4,5] - vecX_Ref[5]; matE_Horizon[4,6] := matX_Horizon[4,6] - vecX_Ref[6]; matE_Horizon[4,7] := matX_Horizon[4,7] - vecX_Ref[7]; matE_Horizon[4,8] := matX_Horizon[4,8] - vecX_Ref[8];
        matE_Horizon[5,1] := matX_Horizon[5,1] - vecX_Ref[1]; matE_Horizon[5,2] := matX_Horizon[5,2] - vecX_Ref[2]; matE_Horizon[5,3] := matX_Horizon[5,3] - vecX_Ref[3]; matE_Horizon[5,4] := matX_Horizon[5,4] - vecX_Ref[4]; matE_Horizon[5,5] := matX_Horizon[5,5] - vecX_Ref[5]; matE_Horizon[5,6] := matX_Horizon[5,6] - vecX_Ref[6]; matE_Horizon[5,7] := matX_Horizon[5,7] - vecX_Ref[7]; matE_Horizon[5,8] := matX_Horizon[5,8] - vecX_Ref[8];
        matE_Horizon[6,1] := matX_Horizon[6,1] - vecX_Ref[1]; matE_Horizon[6,2] := matX_Horizon[6,2] - vecX_Ref[2]; matE_Horizon[6,3] := matX_Horizon[6,3] - vecX_Ref[3]; matE_Horizon[6,4] := matX_Horizon[6,4] - vecX_Ref[4]; matE_Horizon[6,5] := matX_Horizon[6,5] - vecX_Ref[5]; matE_Horizon[6,6] := matX_Horizon[6,6] - vecX_Ref[6]; matE_Horizon[6,7] := matX_Horizon[6,7] - vecX_Ref[7]; matE_Horizon[6,8] := matX_Horizon[6,8] - vecX_Ref[8];
        matE_Horizon[7,1] := matX_Horizon[7,1] - vecX_Ref[1]; matE_Horizon[7,2] := matX_Horizon[7,2] - vecX_Ref[2]; matE_Horizon[7,3] := matX_Horizon[7,3] - vecX_Ref[3]; matE_Horizon[7,4] := matX_Horizon[7,4] - vecX_Ref[4]; matE_Horizon[7,5] := matX_Horizon[7,5] - vecX_Ref[5]; matE_Horizon[7,6] := matX_Horizon[7,6] - vecX_Ref[6]; matE_Horizon[7,7] := matX_Horizon[7,7] - vecX_Ref[7]; matE_Horizon[7,8] := matX_Horizon[7,8] - vecX_Ref[8];
        matE_Horizon[8,1] := matX_Horizon[8,1] - vecX_Ref[1]; matE_Horizon[8,2] := matX_Horizon[8,2] - vecX_Ref[2]; matE_Horizon[8,3] := matX_Horizon[8,3] - vecX_Ref[3]; matE_Horizon[8,4] := matX_Horizon[8,4] - vecX_Ref[4]; matE_Horizon[8,5] := matX_Horizon[8,5] - vecX_Ref[5]; matE_Horizon[8,6] := matX_Horizon[8,6] - vecX_Ref[6]; matE_Horizon[8,7] := matX_Horizon[8,7] - vecX_Ref[7]; matE_Horizon[8,8] := matX_Horizon[8,8] - vecX_Ref[8];

        (* 3. Terminal Adjoint Costate Initialization Lambda[8] = P * E[8] *)
        matLambda[8,1] := (matP_Term[1,1] * matE_Horizon[8,1]) + (matP_Term[1,2] * matE_Horizon[8,2]) + (matP_Term[1,3] * matE_Horizon[8,3]) + (matP_Term[1,4] * matE_Horizon[8,4]) + (matP_Term[1,5] * matE_Horizon[8,5]) + (matP_Term[1,6] * matE_Horizon[8,6]) + (matP_Term[1,7] * matE_Horizon[8,7]) + (matP_Term[1,8] * matE_Horizon[8,8]);
        matLambda[8,2] := (matP_Term[2,1] * matE_Horizon[8,1]) + (matP_Term[2,2] * matE_Horizon[8,2]) + (matP_Term[2,3] * matE_Horizon[8,3]) + (matP_Term[2,4] * matE_Horizon[8,4]) + (matP_Term[2,5] * matE_Horizon[8,5]) + (matP_Term[2,6] * matE_Horizon[8,6]) + (matP_Term[2,7] * matE_Horizon[8,7]) + (matP_Term[2,8] * matE_Horizon[8,8]);
        matLambda[8,3] := (matP_Term[3,1] * matE_Horizon[8,1]) + (matP_Term[3,2] * matE_Horizon[8,2]) + (matP_Term[3,3] * matE_Horizon[8,3]) + (matP_Term[3,4] * matE_Horizon[8,4]) + (matP_Term[3,5] * matE_Horizon[8,5]) + (matP_Term[3,6] * matE_Horizon[8,6]) + (matP_Term[3,7] * matE_Horizon[8,7]) + (matP_Term[3,8] * matE_Horizon[8,8]);
        matLambda[8,4] := (matP_Term[4,1] * matE_Horizon[8,1]) + (matP_Term[4,2] * matE_Horizon[8,2]) + (matP_Term[4,3] * matE_Horizon[8,3]) + (matP_Term[4,4] * matE_Horizon[8,4]) + (matP_Term[4,5] * matE_Horizon[8,5]) + (matP_Term[4,6] * matE_Horizon[8,6]) + (matP_Term[4,7] * matE_Horizon[8,7]) + (matP_Term[4,8] * matE_Horizon[8,8]);
        matLambda[8,5] := (matP_Term[5,1] * matE_Horizon[8,1]) + (matP_Term[5,2] * matE_Horizon[8,2]) + (matP_Term[5,3] * matE_Horizon[8,3]) + (matP_Term[5,4] * matE_Horizon[8,4]) + (matP_Term[5,5] * matE_Horizon[8,5]) + (matP_Term[5,6] * matE_Horizon[8,6]) + (matP_Term[5,7] * matE_Horizon[8,7]) + (matP_Term[5,8] * matE_Horizon[8,8]);
        matLambda[8,6] := (matP_Term[6,1] * matE_Horizon[8,1]) + (matP_Term[6,2] * matE_Horizon[8,2]) + (matP_Term[6,3] * matE_Horizon[8,3]) + (matP_Term[6,4] * matE_Horizon[8,4]) + (matP_Term[6,5] * matE_Horizon[8,5]) + (matP_Term[6,6] * matE_Horizon[8,6]) + (matP_Term[6,7] * matE_Horizon[8,7]) + (matP_Term[6,8] * matE_Horizon[8,8]);
        matLambda[8,7] := (matP_Term[7,1] * matE_Horizon[8,1]) + (matP_Term[7,2] * matE_Horizon[8,2]) + (matP_Term[7,3] * matE_Horizon[8,3]) + (matP_Term[7,4] * matE_Horizon[8,4]) + (matP_Term[7,5] * matE_Horizon[8,5]) + (matP_Term[7,6] * matE_Horizon[8,6]) + (matP_Term[7,7] * matE_Horizon[8,7]) + (matP_Term[7,8] * matE_Horizon[8,8]);
        matLambda[8,8] := (matP_Term[8,1] * matE_Horizon[8,1]) + (matP_Term[8,2] * matE_Horizon[8,2]) + (matP_Term[8,3] * matE_Horizon[8,3]) + (matP_Term[8,4] * matE_Horizon[8,4]) + (matP_Term[8,5] * matE_Horizon[8,5]) + (matP_Term[8,6] * matE_Horizon[8,6]) + (matP_Term[8,7] * matE_Horizon[8,7]) + (matP_Term[8,8] * matE_Horizon[8,8]);

        (* 4. Backward Adjoint Costate Propagation Lambda[k] = Q*E[k] + A^T * Lambda[k+1] *)
        (* Backward Costate Stage k = 7 *)
        matLambda[7,1] := ((matQ_State[1,1] * matE_Horizon[7,1]) + (matQ_State[1,2] * matE_Horizon[7,2]) + (matQ_State[1,3] * matE_Horizon[7,3]) + (matQ_State[1,4] * matE_Horizon[7,4]) + (matQ_State[1,5] * matE_Horizon[7,5]) + (matQ_State[1,6] * matE_Horizon[7,6]) + (matQ_State[1,7] * matE_Horizon[7,7]) + (matQ_State[1,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,1] * matLambda[8,1]) + (matA_Dyn[2,1] * matLambda[8,2]) + (matA_Dyn[3,1] * matLambda[8,3]) + (matA_Dyn[4,1] * matLambda[8,4]) + (matA_Dyn[5,1] * matLambda[8,5]) + (matA_Dyn[6,1] * matLambda[8,6]) + (matA_Dyn[7,1] * matLambda[8,7]) + (matA_Dyn[8,1] * matLambda[8,8]));
        matLambda[7,2] := ((matQ_State[2,1] * matE_Horizon[7,1]) + (matQ_State[2,2] * matE_Horizon[7,2]) + (matQ_State[2,3] * matE_Horizon[7,3]) + (matQ_State[2,4] * matE_Horizon[7,4]) + (matQ_State[2,5] * matE_Horizon[7,5]) + (matQ_State[2,6] * matE_Horizon[7,6]) + (matQ_State[2,7] * matE_Horizon[7,7]) + (matQ_State[2,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,2] * matLambda[8,1]) + (matA_Dyn[2,2] * matLambda[8,2]) + (matA_Dyn[3,2] * matLambda[8,3]) + (matA_Dyn[4,2] * matLambda[8,4]) + (matA_Dyn[5,2] * matLambda[8,5]) + (matA_Dyn[6,2] * matLambda[8,6]) + (matA_Dyn[7,2] * matLambda[8,7]) + (matA_Dyn[8,2] * matLambda[8,8]));
        matLambda[7,3] := ((matQ_State[3,1] * matE_Horizon[7,1]) + (matQ_State[3,2] * matE_Horizon[7,2]) + (matQ_State[3,3] * matE_Horizon[7,3]) + (matQ_State[3,4] * matE_Horizon[7,4]) + (matQ_State[3,5] * matE_Horizon[7,5]) + (matQ_State[3,6] * matE_Horizon[7,6]) + (matQ_State[3,7] * matE_Horizon[7,7]) + (matQ_State[3,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,3] * matLambda[8,1]) + (matA_Dyn[2,3] * matLambda[8,2]) + (matA_Dyn[3,3] * matLambda[8,3]) + (matA_Dyn[4,3] * matLambda[8,4]) + (matA_Dyn[5,3] * matLambda[8,5]) + (matA_Dyn[6,3] * matLambda[8,6]) + (matA_Dyn[7,3] * matLambda[8,7]) + (matA_Dyn[8,3] * matLambda[8,8]));
        matLambda[7,4] := ((matQ_State[4,1] * matE_Horizon[7,1]) + (matQ_State[4,2] * matE_Horizon[7,2]) + (matQ_State[4,3] * matE_Horizon[7,3]) + (matQ_State[4,4] * matE_Horizon[7,4]) + (matQ_State[4,5] * matE_Horizon[7,5]) + (matQ_State[4,6] * matE_Horizon[7,6]) + (matQ_State[4,7] * matE_Horizon[7,7]) + (matQ_State[4,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,4] * matLambda[8,1]) + (matA_Dyn[2,4] * matLambda[8,2]) + (matA_Dyn[3,4] * matLambda[8,3]) + (matA_Dyn[4,4] * matLambda[8,4]) + (matA_Dyn[5,4] * matLambda[8,5]) + (matA_Dyn[6,4] * matLambda[8,6]) + (matA_Dyn[7,4] * matLambda[8,7]) + (matA_Dyn[8,4] * matLambda[8,8]));
        matLambda[7,5] := ((matQ_State[5,1] * matE_Horizon[7,1]) + (matQ_State[5,2] * matE_Horizon[7,2]) + (matQ_State[5,3] * matE_Horizon[7,3]) + (matQ_State[5,4] * matE_Horizon[7,4]) + (matQ_State[5,5] * matE_Horizon[7,5]) + (matQ_State[5,6] * matE_Horizon[7,6]) + (matQ_State[5,7] * matE_Horizon[7,7]) + (matQ_State[5,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,5] * matLambda[8,1]) + (matA_Dyn[2,5] * matLambda[8,2]) + (matA_Dyn[3,5] * matLambda[8,3]) + (matA_Dyn[4,5] * matLambda[8,4]) + (matA_Dyn[5,5] * matLambda[8,5]) + (matA_Dyn[6,5] * matLambda[8,6]) + (matA_Dyn[7,5] * matLambda[8,7]) + (matA_Dyn[8,5] * matLambda[8,8]));
        matLambda[7,6] := ((matQ_State[6,1] * matE_Horizon[7,1]) + (matQ_State[6,2] * matE_Horizon[7,2]) + (matQ_State[6,3] * matE_Horizon[7,3]) + (matQ_State[6,4] * matE_Horizon[7,4]) + (matQ_State[6,5] * matE_Horizon[7,5]) + (matQ_State[6,6] * matE_Horizon[7,6]) + (matQ_State[6,7] * matE_Horizon[7,7]) + (matQ_State[6,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,6] * matLambda[8,1]) + (matA_Dyn[2,6] * matLambda[8,2]) + (matA_Dyn[3,6] * matLambda[8,3]) + (matA_Dyn[4,6] * matLambda[8,4]) + (matA_Dyn[5,6] * matLambda[8,5]) + (matA_Dyn[6,6] * matLambda[8,6]) + (matA_Dyn[7,6] * matLambda[8,7]) + (matA_Dyn[8,6] * matLambda[8,8]));
        matLambda[7,7] := ((matQ_State[7,1] * matE_Horizon[7,1]) + (matQ_State[7,2] * matE_Horizon[7,2]) + (matQ_State[7,3] * matE_Horizon[7,3]) + (matQ_State[7,4] * matE_Horizon[7,4]) + (matQ_State[7,5] * matE_Horizon[7,5]) + (matQ_State[7,6] * matE_Horizon[7,6]) + (matQ_State[7,7] * matE_Horizon[7,7]) + (matQ_State[7,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,7] * matLambda[8,1]) + (matA_Dyn[2,7] * matLambda[8,2]) + (matA_Dyn[3,7] * matLambda[8,3]) + (matA_Dyn[4,7] * matLambda[8,4]) + (matA_Dyn[5,7] * matLambda[8,5]) + (matA_Dyn[6,7] * matLambda[8,6]) + (matA_Dyn[7,7] * matLambda[8,7]) + (matA_Dyn[8,7] * matLambda[8,8]));
        matLambda[7,8] := ((matQ_State[8,1] * matE_Horizon[7,1]) + (matQ_State[8,2] * matE_Horizon[7,2]) + (matQ_State[8,3] * matE_Horizon[7,3]) + (matQ_State[8,4] * matE_Horizon[7,4]) + (matQ_State[8,5] * matE_Horizon[7,5]) + (matQ_State[8,6] * matE_Horizon[7,6]) + (matQ_State[8,7] * matE_Horizon[7,7]) + (matQ_State[8,8] * matE_Horizon[7,8])) + ((matA_Dyn[1,8] * matLambda[8,1]) + (matA_Dyn[2,8] * matLambda[8,2]) + (matA_Dyn[3,8] * matLambda[8,3]) + (matA_Dyn[4,8] * matLambda[8,4]) + (matA_Dyn[5,8] * matLambda[8,5]) + (matA_Dyn[6,8] * matLambda[8,6]) + (matA_Dyn[7,8] * matLambda[8,7]) + (matA_Dyn[8,8] * matLambda[8,8]));

        (* Backward Costate Stage k = 6 *)
        matLambda[6,1] := ((matQ_State[1,1] * matE_Horizon[6,1]) + (matQ_State[1,2] * matE_Horizon[6,2]) + (matQ_State[1,3] * matE_Horizon[6,3]) + (matQ_State[1,4] * matE_Horizon[6,4]) + (matQ_State[1,5] * matE_Horizon[6,5]) + (matQ_State[1,6] * matE_Horizon[6,6]) + (matQ_State[1,7] * matE_Horizon[6,7]) + (matQ_State[1,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,1] * matLambda[7,1]) + (matA_Dyn[2,1] * matLambda[7,2]) + (matA_Dyn[3,1] * matLambda[7,3]) + (matA_Dyn[4,1] * matLambda[7,4]) + (matA_Dyn[5,1] * matLambda[7,5]) + (matA_Dyn[6,1] * matLambda[7,6]) + (matA_Dyn[7,1] * matLambda[7,7]) + (matA_Dyn[8,1] * matLambda[7,8]));
        matLambda[6,2] := ((matQ_State[2,1] * matE_Horizon[6,1]) + (matQ_State[2,2] * matE_Horizon[6,2]) + (matQ_State[2,3] * matE_Horizon[6,3]) + (matQ_State[2,4] * matE_Horizon[6,4]) + (matQ_State[2,5] * matE_Horizon[6,5]) + (matQ_State[2,6] * matE_Horizon[6,6]) + (matQ_State[2,7] * matE_Horizon[6,7]) + (matQ_State[2,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,2] * matLambda[7,1]) + (matA_Dyn[2,2] * matLambda[7,2]) + (matA_Dyn[3,2] * matLambda[7,3]) + (matA_Dyn[4,2] * matLambda[7,4]) + (matA_Dyn[5,2] * matLambda[7,5]) + (matA_Dyn[6,2] * matLambda[7,6]) + (matA_Dyn[7,2] * matLambda[7,7]) + (matA_Dyn[8,2] * matLambda[7,8]));
        matLambda[6,3] := ((matQ_State[3,1] * matE_Horizon[6,1]) + (matQ_State[3,2] * matE_Horizon[6,2]) + (matQ_State[3,3] * matE_Horizon[6,3]) + (matQ_State[3,4] * matE_Horizon[6,4]) + (matQ_State[3,5] * matE_Horizon[6,5]) + (matQ_State[3,6] * matE_Horizon[6,6]) + (matQ_State[3,7] * matE_Horizon[6,7]) + (matQ_State[3,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,3] * matLambda[7,1]) + (matA_Dyn[2,3] * matLambda[7,2]) + (matA_Dyn[3,3] * matLambda[7,3]) + (matA_Dyn[4,3] * matLambda[7,4]) + (matA_Dyn[5,3] * matLambda[7,5]) + (matA_Dyn[6,3] * matLambda[7,6]) + (matA_Dyn[7,3] * matLambda[7,7]) + (matA_Dyn[8,3] * matLambda[7,8]));
        matLambda[6,4] := ((matQ_State[4,1] * matE_Horizon[6,1]) + (matQ_State[4,2] * matE_Horizon[6,2]) + (matQ_State[4,3] * matE_Horizon[6,3]) + (matQ_State[4,4] * matE_Horizon[6,4]) + (matQ_State[4,5] * matE_Horizon[6,5]) + (matQ_State[4,6] * matE_Horizon[6,6]) + (matQ_State[4,7] * matE_Horizon[6,7]) + (matQ_State[4,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,4] * matLambda[7,1]) + (matA_Dyn[2,4] * matLambda[7,2]) + (matA_Dyn[3,4] * matLambda[7,3]) + (matA_Dyn[4,4] * matLambda[7,4]) + (matA_Dyn[5,4] * matLambda[7,5]) + (matA_Dyn[6,4] * matLambda[7,6]) + (matA_Dyn[7,4] * matLambda[7,7]) + (matA_Dyn[8,4] * matLambda[7,8]));
        matLambda[6,5] := ((matQ_State[5,1] * matE_Horizon[6,1]) + (matQ_State[5,2] * matE_Horizon[6,2]) + (matQ_State[5,3] * matE_Horizon[6,3]) + (matQ_State[5,4] * matE_Horizon[6,4]) + (matQ_State[5,5] * matE_Horizon[6,5]) + (matQ_State[5,6] * matE_Horizon[6,6]) + (matQ_State[5,7] * matE_Horizon[6,7]) + (matQ_State[5,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,5] * matLambda[7,1]) + (matA_Dyn[2,5] * matLambda[7,2]) + (matA_Dyn[3,5] * matLambda[7,3]) + (matA_Dyn[4,5] * matLambda[7,4]) + (matA_Dyn[5,5] * matLambda[7,5]) + (matA_Dyn[6,5] * matLambda[7,6]) + (matA_Dyn[7,5] * matLambda[7,7]) + (matA_Dyn[8,5] * matLambda[7,8]));
        matLambda[6,6] := ((matQ_State[6,1] * matE_Horizon[6,1]) + (matQ_State[6,2] * matE_Horizon[6,2]) + (matQ_State[6,3] * matE_Horizon[6,3]) + (matQ_State[6,4] * matE_Horizon[6,4]) + (matQ_State[6,5] * matE_Horizon[6,5]) + (matQ_State[6,6] * matE_Horizon[6,6]) + (matQ_State[6,7] * matE_Horizon[6,7]) + (matQ_State[6,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,6] * matLambda[7,1]) + (matA_Dyn[2,6] * matLambda[7,2]) + (matA_Dyn[3,6] * matLambda[7,3]) + (matA_Dyn[4,6] * matLambda[7,4]) + (matA_Dyn[5,6] * matLambda[7,5]) + (matA_Dyn[6,6] * matLambda[7,6]) + (matA_Dyn[7,6] * matLambda[7,7]) + (matA_Dyn[8,6] * matLambda[7,8]));
        matLambda[6,7] := ((matQ_State[7,1] * matE_Horizon[6,1]) + (matQ_State[7,2] * matE_Horizon[6,2]) + (matQ_State[7,3] * matE_Horizon[6,3]) + (matQ_State[7,4] * matE_Horizon[6,4]) + (matQ_State[7,5] * matE_Horizon[6,5]) + (matQ_State[7,6] * matE_Horizon[6,6]) + (matQ_State[7,7] * matE_Horizon[6,7]) + (matQ_State[7,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,7] * matLambda[7,1]) + (matA_Dyn[2,7] * matLambda[7,2]) + (matA_Dyn[3,7] * matLambda[7,3]) + (matA_Dyn[4,7] * matLambda[7,4]) + (matA_Dyn[5,7] * matLambda[7,5]) + (matA_Dyn[6,7] * matLambda[7,6]) + (matA_Dyn[7,7] * matLambda[7,7]) + (matA_Dyn[8,7] * matLambda[7,8]));
        matLambda[6,8] := ((matQ_State[8,1] * matE_Horizon[6,1]) + (matQ_State[8,2] * matE_Horizon[6,2]) + (matQ_State[8,3] * matE_Horizon[6,3]) + (matQ_State[8,4] * matE_Horizon[6,4]) + (matQ_State[8,5] * matE_Horizon[6,5]) + (matQ_State[8,6] * matE_Horizon[6,6]) + (matQ_State[8,7] * matE_Horizon[6,7]) + (matQ_State[8,8] * matE_Horizon[6,8])) + ((matA_Dyn[1,8] * matLambda[7,1]) + (matA_Dyn[2,8] * matLambda[7,2]) + (matA_Dyn[3,8] * matLambda[7,3]) + (matA_Dyn[4,8] * matLambda[7,4]) + (matA_Dyn[5,8] * matLambda[7,5]) + (matA_Dyn[6,8] * matLambda[7,6]) + (matA_Dyn[7,8] * matLambda[7,7]) + (matA_Dyn[8,8] * matLambda[7,8]));

        (* Backward Costate Stage k = 5 *)
        matLambda[5,1] := ((matQ_State[1,1] * matE_Horizon[5,1]) + (matQ_State[1,2] * matE_Horizon[5,2]) + (matQ_State[1,3] * matE_Horizon[5,3]) + (matQ_State[1,4] * matE_Horizon[5,4]) + (matQ_State[1,5] * matE_Horizon[5,5]) + (matQ_State[1,6] * matE_Horizon[5,6]) + (matQ_State[1,7] * matE_Horizon[5,7]) + (matQ_State[1,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,1] * matLambda[6,1]) + (matA_Dyn[2,1] * matLambda[6,2]) + (matA_Dyn[3,1] * matLambda[6,3]) + (matA_Dyn[4,1] * matLambda[6,4]) + (matA_Dyn[5,1] * matLambda[6,5]) + (matA_Dyn[6,1] * matLambda[6,6]) + (matA_Dyn[7,1] * matLambda[6,7]) + (matA_Dyn[8,1] * matLambda[6,8]));
        matLambda[5,2] := ((matQ_State[2,1] * matE_Horizon[5,1]) + (matQ_State[2,2] * matE_Horizon[5,2]) + (matQ_State[2,3] * matE_Horizon[5,3]) + (matQ_State[2,4] * matE_Horizon[5,4]) + (matQ_State[2,5] * matE_Horizon[5,5]) + (matQ_State[2,6] * matE_Horizon[5,6]) + (matQ_State[2,7] * matE_Horizon[5,7]) + (matQ_State[2,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,2] * matLambda[6,1]) + (matA_Dyn[2,2] * matLambda[6,2]) + (matA_Dyn[3,2] * matLambda[6,3]) + (matA_Dyn[4,2] * matLambda[6,4]) + (matA_Dyn[5,2] * matLambda[6,5]) + (matA_Dyn[6,2] * matLambda[6,6]) + (matA_Dyn[7,2] * matLambda[6,7]) + (matA_Dyn[8,2] * matLambda[6,8]));
        matLambda[5,3] := ((matQ_State[3,1] * matE_Horizon[5,1]) + (matQ_State[3,2] * matE_Horizon[5,2]) + (matQ_State[3,3] * matE_Horizon[5,3]) + (matQ_State[3,4] * matE_Horizon[5,4]) + (matQ_State[3,5] * matE_Horizon[5,5]) + (matQ_State[3,6] * matE_Horizon[5,6]) + (matQ_State[3,7] * matE_Horizon[5,7]) + (matQ_State[3,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,3] * matLambda[6,1]) + (matA_Dyn[2,3] * matLambda[6,2]) + (matA_Dyn[3,3] * matLambda[6,3]) + (matA_Dyn[4,3] * matLambda[6,4]) + (matA_Dyn[5,3] * matLambda[6,5]) + (matA_Dyn[6,3] * matLambda[6,6]) + (matA_Dyn[7,3] * matLambda[6,7]) + (matA_Dyn[8,3] * matLambda[6,8]));
        matLambda[5,4] := ((matQ_State[4,1] * matE_Horizon[5,1]) + (matQ_State[4,2] * matE_Horizon[5,2]) + (matQ_State[4,3] * matE_Horizon[5,3]) + (matQ_State[4,4] * matE_Horizon[5,4]) + (matQ_State[4,5] * matE_Horizon[5,5]) + (matQ_State[4,6] * matE_Horizon[5,6]) + (matQ_State[4,7] * matE_Horizon[5,7]) + (matQ_State[4,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,4] * matLambda[6,1]) + (matA_Dyn[2,4] * matLambda[6,2]) + (matA_Dyn[3,4] * matLambda[6,3]) + (matA_Dyn[4,4] * matLambda[6,4]) + (matA_Dyn[5,4] * matLambda[6,5]) + (matA_Dyn[6,4] * matLambda[6,6]) + (matA_Dyn[7,4] * matLambda[6,7]) + (matA_Dyn[8,4] * matLambda[6,8]));
        matLambda[5,5] := ((matQ_State[5,1] * matE_Horizon[5,1]) + (matQ_State[5,2] * matE_Horizon[5,2]) + (matQ_State[5,3] * matE_Horizon[5,3]) + (matQ_State[5,4] * matE_Horizon[5,4]) + (matQ_State[5,5] * matE_Horizon[5,5]) + (matQ_State[5,6] * matE_Horizon[5,6]) + (matQ_State[5,7] * matE_Horizon[5,7]) + (matQ_State[5,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,5] * matLambda[6,1]) + (matA_Dyn[2,5] * matLambda[6,2]) + (matA_Dyn[3,5] * matLambda[6,3]) + (matA_Dyn[4,5] * matLambda[6,4]) + (matA_Dyn[5,5] * matLambda[6,5]) + (matA_Dyn[6,5] * matLambda[6,6]) + (matA_Dyn[7,5] * matLambda[6,7]) + (matA_Dyn[8,5] * matLambda[6,8]));
        matLambda[5,6] := ((matQ_State[6,1] * matE_Horizon[5,1]) + (matQ_State[6,2] * matE_Horizon[5,2]) + (matQ_State[6,3] * matE_Horizon[5,3]) + (matQ_State[6,4] * matE_Horizon[5,4]) + (matQ_State[6,5] * matE_Horizon[5,5]) + (matQ_State[6,6] * matE_Horizon[5,6]) + (matQ_State[6,7] * matE_Horizon[5,7]) + (matQ_State[6,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,6] * matLambda[6,1]) + (matA_Dyn[2,6] * matLambda[6,2]) + (matA_Dyn[3,6] * matLambda[6,3]) + (matA_Dyn[4,6] * matLambda[6,4]) + (matA_Dyn[5,6] * matLambda[6,5]) + (matA_Dyn[6,6] * matLambda[6,6]) + (matA_Dyn[7,6] * matLambda[6,7]) + (matA_Dyn[8,6] * matLambda[6,8]));
        matLambda[5,7] := ((matQ_State[7,1] * matE_Horizon[5,1]) + (matQ_State[7,2] * matE_Horizon[5,2]) + (matQ_State[7,3] * matE_Horizon[5,3]) + (matQ_State[7,4] * matE_Horizon[5,4]) + (matQ_State[7,5] * matE_Horizon[5,5]) + (matQ_State[7,6] * matE_Horizon[5,6]) + (matQ_State[7,7] * matE_Horizon[5,7]) + (matQ_State[7,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,7] * matLambda[6,1]) + (matA_Dyn[2,7] * matLambda[6,2]) + (matA_Dyn[3,7] * matLambda[6,3]) + (matA_Dyn[4,7] * matLambda[6,4]) + (matA_Dyn[5,7] * matLambda[6,5]) + (matA_Dyn[6,7] * matLambda[6,6]) + (matA_Dyn[7,7] * matLambda[6,7]) + (matA_Dyn[8,7] * matLambda[6,8]));
        matLambda[5,8] := ((matQ_State[8,1] * matE_Horizon[5,1]) + (matQ_State[8,2] * matE_Horizon[5,2]) + (matQ_State[8,3] * matE_Horizon[5,3]) + (matQ_State[8,4] * matE_Horizon[5,4]) + (matQ_State[8,5] * matE_Horizon[5,5]) + (matQ_State[8,6] * matE_Horizon[5,6]) + (matQ_State[8,7] * matE_Horizon[5,7]) + (matQ_State[8,8] * matE_Horizon[5,8])) + ((matA_Dyn[1,8] * matLambda[6,1]) + (matA_Dyn[2,8] * matLambda[6,2]) + (matA_Dyn[3,8] * matLambda[6,3]) + (matA_Dyn[4,8] * matLambda[6,4]) + (matA_Dyn[5,8] * matLambda[6,5]) + (matA_Dyn[6,8] * matLambda[6,6]) + (matA_Dyn[7,8] * matLambda[6,7]) + (matA_Dyn[8,8] * matLambda[6,8]));

        (* Backward Costate Stage k = 4 *)
        matLambda[4,1] := ((matQ_State[1,1] * matE_Horizon[4,1]) + (matQ_State[1,2] * matE_Horizon[4,2]) + (matQ_State[1,3] * matE_Horizon[4,3]) + (matQ_State[1,4] * matE_Horizon[4,4]) + (matQ_State[1,5] * matE_Horizon[4,5]) + (matQ_State[1,6] * matE_Horizon[4,6]) + (matQ_State[1,7] * matE_Horizon[4,7]) + (matQ_State[1,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,1] * matLambda[5,1]) + (matA_Dyn[2,1] * matLambda[5,2]) + (matA_Dyn[3,1] * matLambda[5,3]) + (matA_Dyn[4,1] * matLambda[5,4]) + (matA_Dyn[5,1] * matLambda[5,5]) + (matA_Dyn[6,1] * matLambda[5,6]) + (matA_Dyn[7,1] * matLambda[5,7]) + (matA_Dyn[8,1] * matLambda[5,8]));
        matLambda[4,2] := ((matQ_State[2,1] * matE_Horizon[4,1]) + (matQ_State[2,2] * matE_Horizon[4,2]) + (matQ_State[2,3] * matE_Horizon[4,3]) + (matQ_State[2,4] * matE_Horizon[4,4]) + (matQ_State[2,5] * matE_Horizon[4,5]) + (matQ_State[2,6] * matE_Horizon[4,6]) + (matQ_State[2,7] * matE_Horizon[4,7]) + (matQ_State[2,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,2] * matLambda[5,1]) + (matA_Dyn[2,2] * matLambda[5,2]) + (matA_Dyn[3,2] * matLambda[5,3]) + (matA_Dyn[4,2] * matLambda[5,4]) + (matA_Dyn[5,2] * matLambda[5,5]) + (matA_Dyn[6,2] * matLambda[5,6]) + (matA_Dyn[7,2] * matLambda[5,7]) + (matA_Dyn[8,2] * matLambda[5,8]));
        matLambda[4,3] := ((matQ_State[3,1] * matE_Horizon[4,1]) + (matQ_State[3,2] * matE_Horizon[4,2]) + (matQ_State[3,3] * matE_Horizon[4,3]) + (matQ_State[3,4] * matE_Horizon[4,4]) + (matQ_State[3,5] * matE_Horizon[4,5]) + (matQ_State[3,6] * matE_Horizon[4,6]) + (matQ_State[3,7] * matE_Horizon[4,7]) + (matQ_State[3,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,3] * matLambda[5,1]) + (matA_Dyn[2,3] * matLambda[5,2]) + (matA_Dyn[3,3] * matLambda[5,3]) + (matA_Dyn[4,3] * matLambda[5,4]) + (matA_Dyn[5,3] * matLambda[5,5]) + (matA_Dyn[6,3] * matLambda[5,6]) + (matA_Dyn[7,3] * matLambda[5,7]) + (matA_Dyn[8,3] * matLambda[5,8]));
        matLambda[4,4] := ((matQ_State[4,1] * matE_Horizon[4,1]) + (matQ_State[4,2] * matE_Horizon[4,2]) + (matQ_State[4,3] * matE_Horizon[4,3]) + (matQ_State[4,4] * matE_Horizon[4,4]) + (matQ_State[4,5] * matE_Horizon[4,5]) + (matQ_State[4,6] * matE_Horizon[4,6]) + (matQ_State[4,7] * matE_Horizon[4,7]) + (matQ_State[4,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,4] * matLambda[5,1]) + (matA_Dyn[2,4] * matLambda[5,2]) + (matA_Dyn[3,4] * matLambda[5,3]) + (matA_Dyn[4,4] * matLambda[5,4]) + (matA_Dyn[5,4] * matLambda[5,5]) + (matA_Dyn[6,4] * matLambda[5,6]) + (matA_Dyn[7,4] * matLambda[5,7]) + (matA_Dyn[8,4] * matLambda[5,8]));
        matLambda[4,5] := ((matQ_State[5,1] * matE_Horizon[4,1]) + (matQ_State[5,2] * matE_Horizon[4,2]) + (matQ_State[5,3] * matE_Horizon[4,3]) + (matQ_State[5,4] * matE_Horizon[4,4]) + (matQ_State[5,5] * matE_Horizon[4,5]) + (matQ_State[5,6] * matE_Horizon[4,6]) + (matQ_State[5,7] * matE_Horizon[4,7]) + (matQ_State[5,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,5] * matLambda[5,1]) + (matA_Dyn[2,5] * matLambda[5,2]) + (matA_Dyn[3,5] * matLambda[5,3]) + (matA_Dyn[4,5] * matLambda[5,4]) + (matA_Dyn[5,5] * matLambda[5,5]) + (matA_Dyn[6,5] * matLambda[5,6]) + (matA_Dyn[7,5] * matLambda[5,7]) + (matA_Dyn[8,5] * matLambda[5,8]));
        matLambda[4,6] := ((matQ_State[6,1] * matE_Horizon[4,1]) + (matQ_State[6,2] * matE_Horizon[4,2]) + (matQ_State[6,3] * matE_Horizon[4,3]) + (matQ_State[6,4] * matE_Horizon[4,4]) + (matQ_State[6,5] * matE_Horizon[4,5]) + (matQ_State[6,6] * matE_Horizon[4,6]) + (matQ_State[6,7] * matE_Horizon[4,7]) + (matQ_State[6,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,6] * matLambda[5,1]) + (matA_Dyn[2,6] * matLambda[5,2]) + (matA_Dyn[3,6] * matLambda[5,3]) + (matA_Dyn[4,6] * matLambda[5,4]) + (matA_Dyn[5,6] * matLambda[5,5]) + (matA_Dyn[6,6] * matLambda[5,6]) + (matA_Dyn[7,6] * matLambda[5,7]) + (matA_Dyn[8,6] * matLambda[5,8]));
        matLambda[4,7] := ((matQ_State[7,1] * matE_Horizon[4,1]) + (matQ_State[7,2] * matE_Horizon[4,2]) + (matQ_State[7,3] * matE_Horizon[4,3]) + (matQ_State[7,4] * matE_Horizon[4,4]) + (matQ_State[7,5] * matE_Horizon[4,5]) + (matQ_State[7,6] * matE_Horizon[4,6]) + (matQ_State[7,7] * matE_Horizon[4,7]) + (matQ_State[7,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,7] * matLambda[5,1]) + (matA_Dyn[2,7] * matLambda[5,2]) + (matA_Dyn[3,7] * matLambda[5,3]) + (matA_Dyn[4,7] * matLambda[5,4]) + (matA_Dyn[5,7] * matLambda[5,5]) + (matA_Dyn[6,7] * matLambda[5,6]) + (matA_Dyn[7,7] * matLambda[5,7]) + (matA_Dyn[8,7] * matLambda[5,8]));
        matLambda[4,8] := ((matQ_State[8,1] * matE_Horizon[4,1]) + (matQ_State[8,2] * matE_Horizon[4,2]) + (matQ_State[8,3] * matE_Horizon[4,3]) + (matQ_State[8,4] * matE_Horizon[4,4]) + (matQ_State[8,5] * matE_Horizon[4,5]) + (matQ_State[8,6] * matE_Horizon[4,6]) + (matQ_State[8,7] * matE_Horizon[4,7]) + (matQ_State[8,8] * matE_Horizon[4,8])) + ((matA_Dyn[1,8] * matLambda[5,1]) + (matA_Dyn[2,8] * matLambda[5,2]) + (matA_Dyn[3,8] * matLambda[5,3]) + (matA_Dyn[4,8] * matLambda[5,4]) + (matA_Dyn[5,8] * matLambda[5,5]) + (matA_Dyn[6,8] * matLambda[5,6]) + (matA_Dyn[7,8] * matLambda[5,7]) + (matA_Dyn[8,8] * matLambda[5,8]));

        (* Backward Costate Stage k = 3 *)
        matLambda[3,1] := ((matQ_State[1,1] * matE_Horizon[3,1]) + (matQ_State[1,2] * matE_Horizon[3,2]) + (matQ_State[1,3] * matE_Horizon[3,3]) + (matQ_State[1,4] * matE_Horizon[3,4]) + (matQ_State[1,5] * matE_Horizon[3,5]) + (matQ_State[1,6] * matE_Horizon[3,6]) + (matQ_State[1,7] * matE_Horizon[3,7]) + (matQ_State[1,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,1] * matLambda[4,1]) + (matA_Dyn[2,1] * matLambda[4,2]) + (matA_Dyn[3,1] * matLambda[4,3]) + (matA_Dyn[4,1] * matLambda[4,4]) + (matA_Dyn[5,1] * matLambda[4,5]) + (matA_Dyn[6,1] * matLambda[4,6]) + (matA_Dyn[7,1] * matLambda[4,7]) + (matA_Dyn[8,1] * matLambda[4,8]));
        matLambda[3,2] := ((matQ_State[2,1] * matE_Horizon[3,1]) + (matQ_State[2,2] * matE_Horizon[3,2]) + (matQ_State[2,3] * matE_Horizon[3,3]) + (matQ_State[2,4] * matE_Horizon[3,4]) + (matQ_State[2,5] * matE_Horizon[3,5]) + (matQ_State[2,6] * matE_Horizon[3,6]) + (matQ_State[2,7] * matE_Horizon[3,7]) + (matQ_State[2,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,2] * matLambda[4,1]) + (matA_Dyn[2,2] * matLambda[4,2]) + (matA_Dyn[3,2] * matLambda[4,3]) + (matA_Dyn[4,2] * matLambda[4,4]) + (matA_Dyn[5,2] * matLambda[4,5]) + (matA_Dyn[6,2] * matLambda[4,6]) + (matA_Dyn[7,2] * matLambda[4,7]) + (matA_Dyn[8,2] * matLambda[4,8]));
        matLambda[3,3] := ((matQ_State[3,1] * matE_Horizon[3,1]) + (matQ_State[3,2] * matE_Horizon[3,2]) + (matQ_State[3,3] * matE_Horizon[3,3]) + (matQ_State[3,4] * matE_Horizon[3,4]) + (matQ_State[3,5] * matE_Horizon[3,5]) + (matQ_State[3,6] * matE_Horizon[3,6]) + (matQ_State[3,7] * matE_Horizon[3,7]) + (matQ_State[3,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,3] * matLambda[4,1]) + (matA_Dyn[2,3] * matLambda[4,2]) + (matA_Dyn[3,3] * matLambda[4,3]) + (matA_Dyn[4,3] * matLambda[4,4]) + (matA_Dyn[5,3] * matLambda[4,5]) + (matA_Dyn[6,3] * matLambda[4,6]) + (matA_Dyn[7,3] * matLambda[4,7]) + (matA_Dyn[8,3] * matLambda[4,8]));
        matLambda[3,4] := ((matQ_State[4,1] * matE_Horizon[3,1]) + (matQ_State[4,2] * matE_Horizon[3,2]) + (matQ_State[4,3] * matE_Horizon[3,3]) + (matQ_State[4,4] * matE_Horizon[3,4]) + (matQ_State[4,5] * matE_Horizon[3,5]) + (matQ_State[4,6] * matE_Horizon[3,6]) + (matQ_State[4,7] * matE_Horizon[3,7]) + (matQ_State[4,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,4] * matLambda[4,1]) + (matA_Dyn[2,4] * matLambda[4,2]) + (matA_Dyn[3,4] * matLambda[4,3]) + (matA_Dyn[4,4] * matLambda[4,4]) + (matA_Dyn[5,4] * matLambda[4,5]) + (matA_Dyn[6,4] * matLambda[4,6]) + (matA_Dyn[7,4] * matLambda[4,7]) + (matA_Dyn[8,4] * matLambda[4,8]));
        matLambda[3,5] := ((matQ_State[5,1] * matE_Horizon[3,1]) + (matQ_State[5,2] * matE_Horizon[3,2]) + (matQ_State[5,3] * matE_Horizon[3,3]) + (matQ_State[5,4] * matE_Horizon[3,4]) + (matQ_State[5,5] * matE_Horizon[3,5]) + (matQ_State[5,6] * matE_Horizon[3,6]) + (matQ_State[5,7] * matE_Horizon[3,7]) + (matQ_State[5,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,5] * matLambda[4,1]) + (matA_Dyn[2,5] * matLambda[4,2]) + (matA_Dyn[3,5] * matLambda[4,3]) + (matA_Dyn[4,5] * matLambda[4,4]) + (matA_Dyn[5,5] * matLambda[4,5]) + (matA_Dyn[6,5] * matLambda[4,6]) + (matA_Dyn[7,5] * matLambda[4,7]) + (matA_Dyn[8,5] * matLambda[4,8]));
        matLambda[3,6] := ((matQ_State[6,1] * matE_Horizon[3,1]) + (matQ_State[6,2] * matE_Horizon[3,2]) + (matQ_State[6,3] * matE_Horizon[3,3]) + (matQ_State[6,4] * matE_Horizon[3,4]) + (matQ_State[6,5] * matE_Horizon[3,5]) + (matQ_State[6,6] * matE_Horizon[3,6]) + (matQ_State[6,7] * matE_Horizon[3,7]) + (matQ_State[6,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,6] * matLambda[4,1]) + (matA_Dyn[2,6] * matLambda[4,2]) + (matA_Dyn[3,6] * matLambda[4,3]) + (matA_Dyn[4,6] * matLambda[4,4]) + (matA_Dyn[5,6] * matLambda[4,5]) + (matA_Dyn[6,6] * matLambda[4,6]) + (matA_Dyn[7,6] * matLambda[4,7]) + (matA_Dyn[8,6] * matLambda[4,8]));
        matLambda[3,7] := ((matQ_State[7,1] * matE_Horizon[3,1]) + (matQ_State[7,2] * matE_Horizon[3,2]) + (matQ_State[7,3] * matE_Horizon[3,3]) + (matQ_State[7,4] * matE_Horizon[3,4]) + (matQ_State[7,5] * matE_Horizon[3,5]) + (matQ_State[7,6] * matE_Horizon[3,6]) + (matQ_State[7,7] * matE_Horizon[3,7]) + (matQ_State[7,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,7] * matLambda[4,1]) + (matA_Dyn[2,7] * matLambda[4,2]) + (matA_Dyn[3,7] * matLambda[4,3]) + (matA_Dyn[4,7] * matLambda[4,4]) + (matA_Dyn[5,7] * matLambda[4,5]) + (matA_Dyn[6,7] * matLambda[4,6]) + (matA_Dyn[7,7] * matLambda[4,7]) + (matA_Dyn[8,7] * matLambda[4,8]));
        matLambda[3,8] := ((matQ_State[8,1] * matE_Horizon[3,1]) + (matQ_State[8,2] * matE_Horizon[3,2]) + (matQ_State[8,3] * matE_Horizon[3,3]) + (matQ_State[8,4] * matE_Horizon[3,4]) + (matQ_State[8,5] * matE_Horizon[3,5]) + (matQ_State[8,6] * matE_Horizon[3,6]) + (matQ_State[8,7] * matE_Horizon[3,7]) + (matQ_State[8,8] * matE_Horizon[3,8])) + ((matA_Dyn[1,8] * matLambda[4,1]) + (matA_Dyn[2,8] * matLambda[4,2]) + (matA_Dyn[3,8] * matLambda[4,3]) + (matA_Dyn[4,8] * matLambda[4,4]) + (matA_Dyn[5,8] * matLambda[4,5]) + (matA_Dyn[6,8] * matLambda[4,6]) + (matA_Dyn[7,8] * matLambda[4,7]) + (matA_Dyn[8,8] * matLambda[4,8]));

        (* Backward Costate Stage k = 2 *)
        matLambda[2,1] := ((matQ_State[1,1] * matE_Horizon[2,1]) + (matQ_State[1,2] * matE_Horizon[2,2]) + (matQ_State[1,3] * matE_Horizon[2,3]) + (matQ_State[1,4] * matE_Horizon[2,4]) + (matQ_State[1,5] * matE_Horizon[2,5]) + (matQ_State[1,6] * matE_Horizon[2,6]) + (matQ_State[1,7] * matE_Horizon[2,7]) + (matQ_State[1,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,1] * matLambda[3,1]) + (matA_Dyn[2,1] * matLambda[3,2]) + (matA_Dyn[3,1] * matLambda[3,3]) + (matA_Dyn[4,1] * matLambda[3,4]) + (matA_Dyn[5,1] * matLambda[3,5]) + (matA_Dyn[6,1] * matLambda[3,6]) + (matA_Dyn[7,1] * matLambda[3,7]) + (matA_Dyn[8,1] * matLambda[3,8]));
        matLambda[2,2] := ((matQ_State[2,1] * matE_Horizon[2,1]) + (matQ_State[2,2] * matE_Horizon[2,2]) + (matQ_State[2,3] * matE_Horizon[2,3]) + (matQ_State[2,4] * matE_Horizon[2,4]) + (matQ_State[2,5] * matE_Horizon[2,5]) + (matQ_State[2,6] * matE_Horizon[2,6]) + (matQ_State[2,7] * matE_Horizon[2,7]) + (matQ_State[2,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,2] * matLambda[3,1]) + (matA_Dyn[2,2] * matLambda[3,2]) + (matA_Dyn[3,2] * matLambda[3,3]) + (matA_Dyn[4,2] * matLambda[3,4]) + (matA_Dyn[5,2] * matLambda[3,5]) + (matA_Dyn[6,2] * matLambda[3,6]) + (matA_Dyn[7,2] * matLambda[3,7]) + (matA_Dyn[8,2] * matLambda[3,8]));
        matLambda[2,3] := ((matQ_State[3,1] * matE_Horizon[2,1]) + (matQ_State[3,2] * matE_Horizon[2,2]) + (matQ_State[3,3] * matE_Horizon[2,3]) + (matQ_State[3,4] * matE_Horizon[2,4]) + (matQ_State[3,5] * matE_Horizon[2,5]) + (matQ_State[3,6] * matE_Horizon[2,6]) + (matQ_State[3,7] * matE_Horizon[2,7]) + (matQ_State[3,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,3] * matLambda[3,1]) + (matA_Dyn[2,3] * matLambda[3,2]) + (matA_Dyn[3,3] * matLambda[3,3]) + (matA_Dyn[4,3] * matLambda[3,4]) + (matA_Dyn[5,3] * matLambda[3,5]) + (matA_Dyn[6,3] * matLambda[3,6]) + (matA_Dyn[7,3] * matLambda[3,7]) + (matA_Dyn[8,3] * matLambda[3,8]));
        matLambda[2,4] := ((matQ_State[4,1] * matE_Horizon[2,1]) + (matQ_State[4,2] * matE_Horizon[2,2]) + (matQ_State[4,3] * matE_Horizon[2,3]) + (matQ_State[4,4] * matE_Horizon[2,4]) + (matQ_State[4,5] * matE_Horizon[2,5]) + (matQ_State[4,6] * matE_Horizon[2,6]) + (matQ_State[4,7] * matE_Horizon[2,7]) + (matQ_State[4,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,4] * matLambda[3,1]) + (matA_Dyn[2,4] * matLambda[3,2]) + (matA_Dyn[3,4] * matLambda[3,3]) + (matA_Dyn[4,4] * matLambda[3,4]) + (matA_Dyn[5,4] * matLambda[3,5]) + (matA_Dyn[6,4] * matLambda[3,6]) + (matA_Dyn[7,4] * matLambda[3,7]) + (matA_Dyn[8,4] * matLambda[3,8]));
        matLambda[2,5] := ((matQ_State[5,1] * matE_Horizon[2,1]) + (matQ_State[5,2] * matE_Horizon[2,2]) + (matQ_State[5,3] * matE_Horizon[2,3]) + (matQ_State[5,4] * matE_Horizon[2,4]) + (matQ_State[5,5] * matE_Horizon[2,5]) + (matQ_State[5,6] * matE_Horizon[2,6]) + (matQ_State[5,7] * matE_Horizon[2,7]) + (matQ_State[5,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,5] * matLambda[3,1]) + (matA_Dyn[2,5] * matLambda[3,2]) + (matA_Dyn[3,5] * matLambda[3,3]) + (matA_Dyn[4,5] * matLambda[3,4]) + (matA_Dyn[5,5] * matLambda[3,5]) + (matA_Dyn[6,5] * matLambda[3,6]) + (matA_Dyn[7,5] * matLambda[3,7]) + (matA_Dyn[8,5] * matLambda[3,8]));
        matLambda[2,6] := ((matQ_State[6,1] * matE_Horizon[2,1]) + (matQ_State[6,2] * matE_Horizon[2,2]) + (matQ_State[6,3] * matE_Horizon[2,3]) + (matQ_State[6,4] * matE_Horizon[2,4]) + (matQ_State[6,5] * matE_Horizon[2,5]) + (matQ_State[6,6] * matE_Horizon[2,6]) + (matQ_State[6,7] * matE_Horizon[2,7]) + (matQ_State[6,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,6] * matLambda[3,1]) + (matA_Dyn[2,6] * matLambda[3,2]) + (matA_Dyn[3,6] * matLambda[3,3]) + (matA_Dyn[4,6] * matLambda[3,4]) + (matA_Dyn[5,6] * matLambda[3,5]) + (matA_Dyn[6,6] * matLambda[3,6]) + (matA_Dyn[7,6] * matLambda[3,7]) + (matA_Dyn[8,6] * matLambda[3,8]));
        matLambda[2,7] := ((matQ_State[7,1] * matE_Horizon[2,1]) + (matQ_State[7,2] * matE_Horizon[2,2]) + (matQ_State[7,3] * matE_Horizon[2,3]) + (matQ_State[7,4] * matE_Horizon[2,4]) + (matQ_State[7,5] * matE_Horizon[2,5]) + (matQ_State[7,6] * matE_Horizon[2,6]) + (matQ_State[7,7] * matE_Horizon[2,7]) + (matQ_State[7,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,7] * matLambda[3,1]) + (matA_Dyn[2,7] * matLambda[3,2]) + (matA_Dyn[3,7] * matLambda[3,3]) + (matA_Dyn[4,7] * matLambda[3,4]) + (matA_Dyn[5,7] * matLambda[3,5]) + (matA_Dyn[6,7] * matLambda[3,6]) + (matA_Dyn[7,7] * matLambda[3,7]) + (matA_Dyn[8,7] * matLambda[3,8]));
        matLambda[2,8] := ((matQ_State[8,1] * matE_Horizon[2,1]) + (matQ_State[8,2] * matE_Horizon[2,2]) + (matQ_State[8,3] * matE_Horizon[2,3]) + (matQ_State[8,4] * matE_Horizon[2,4]) + (matQ_State[8,5] * matE_Horizon[2,5]) + (matQ_State[8,6] * matE_Horizon[2,6]) + (matQ_State[8,7] * matE_Horizon[2,7]) + (matQ_State[8,8] * matE_Horizon[2,8])) + ((matA_Dyn[1,8] * matLambda[3,1]) + (matA_Dyn[2,8] * matLambda[3,2]) + (matA_Dyn[3,8] * matLambda[3,3]) + (matA_Dyn[4,8] * matLambda[3,4]) + (matA_Dyn[5,8] * matLambda[3,5]) + (matA_Dyn[6,8] * matLambda[3,6]) + (matA_Dyn[7,8] * matLambda[3,7]) + (matA_Dyn[8,8] * matLambda[3,8]));

        (* Backward Costate Stage k = 1 *)
        matLambda[1,1] := ((matQ_State[1,1] * matE_Horizon[1,1]) + (matQ_State[1,2] * matE_Horizon[1,2]) + (matQ_State[1,3] * matE_Horizon[1,3]) + (matQ_State[1,4] * matE_Horizon[1,4]) + (matQ_State[1,5] * matE_Horizon[1,5]) + (matQ_State[1,6] * matE_Horizon[1,6]) + (matQ_State[1,7] * matE_Horizon[1,7]) + (matQ_State[1,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,1] * matLambda[2,1]) + (matA_Dyn[2,1] * matLambda[2,2]) + (matA_Dyn[3,1] * matLambda[2,3]) + (matA_Dyn[4,1] * matLambda[2,4]) + (matA_Dyn[5,1] * matLambda[2,5]) + (matA_Dyn[6,1] * matLambda[2,6]) + (matA_Dyn[7,1] * matLambda[2,7]) + (matA_Dyn[8,1] * matLambda[2,8]));
        matLambda[1,2] := ((matQ_State[2,1] * matE_Horizon[1,1]) + (matQ_State[2,2] * matE_Horizon[1,2]) + (matQ_State[2,3] * matE_Horizon[1,3]) + (matQ_State[2,4] * matE_Horizon[1,4]) + (matQ_State[2,5] * matE_Horizon[1,5]) + (matQ_State[2,6] * matE_Horizon[1,6]) + (matQ_State[2,7] * matE_Horizon[1,7]) + (matQ_State[2,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,2] * matLambda[2,1]) + (matA_Dyn[2,2] * matLambda[2,2]) + (matA_Dyn[3,2] * matLambda[2,3]) + (matA_Dyn[4,2] * matLambda[2,4]) + (matA_Dyn[5,2] * matLambda[2,5]) + (matA_Dyn[6,2] * matLambda[2,6]) + (matA_Dyn[7,2] * matLambda[2,7]) + (matA_Dyn[8,2] * matLambda[2,8]));
        matLambda[1,3] := ((matQ_State[3,1] * matE_Horizon[1,1]) + (matQ_State[3,2] * matE_Horizon[1,2]) + (matQ_State[3,3] * matE_Horizon[1,3]) + (matQ_State[3,4] * matE_Horizon[1,4]) + (matQ_State[3,5] * matE_Horizon[1,5]) + (matQ_State[3,6] * matE_Horizon[1,6]) + (matQ_State[3,7] * matE_Horizon[1,7]) + (matQ_State[3,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,3] * matLambda[2,1]) + (matA_Dyn[2,3] * matLambda[2,2]) + (matA_Dyn[3,3] * matLambda[2,3]) + (matA_Dyn[4,3] * matLambda[2,4]) + (matA_Dyn[5,3] * matLambda[2,5]) + (matA_Dyn[6,3] * matLambda[2,6]) + (matA_Dyn[7,3] * matLambda[2,7]) + (matA_Dyn[8,3] * matLambda[2,8]));
        matLambda[1,4] := ((matQ_State[4,1] * matE_Horizon[1,1]) + (matQ_State[4,2] * matE_Horizon[1,2]) + (matQ_State[4,3] * matE_Horizon[1,3]) + (matQ_State[4,4] * matE_Horizon[1,4]) + (matQ_State[4,5] * matE_Horizon[1,5]) + (matQ_State[4,6] * matE_Horizon[1,6]) + (matQ_State[4,7] * matE_Horizon[1,7]) + (matQ_State[4,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,4] * matLambda[2,1]) + (matA_Dyn[2,4] * matLambda[2,2]) + (matA_Dyn[3,4] * matLambda[2,3]) + (matA_Dyn[4,4] * matLambda[2,4]) + (matA_Dyn[5,4] * matLambda[2,5]) + (matA_Dyn[6,4] * matLambda[2,6]) + (matA_Dyn[7,4] * matLambda[2,7]) + (matA_Dyn[8,4] * matLambda[2,8]));
        matLambda[1,5] := ((matQ_State[5,1] * matE_Horizon[1,1]) + (matQ_State[5,2] * matE_Horizon[1,2]) + (matQ_State[5,3] * matE_Horizon[1,3]) + (matQ_State[5,4] * matE_Horizon[1,4]) + (matQ_State[5,5] * matE_Horizon[1,5]) + (matQ_State[5,6] * matE_Horizon[1,6]) + (matQ_State[5,7] * matE_Horizon[1,7]) + (matQ_State[5,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,5] * matLambda[2,1]) + (matA_Dyn[2,5] * matLambda[2,2]) + (matA_Dyn[3,5] * matLambda[2,3]) + (matA_Dyn[4,5] * matLambda[2,4]) + (matA_Dyn[5,5] * matLambda[2,5]) + (matA_Dyn[6,5] * matLambda[2,6]) + (matA_Dyn[7,5] * matLambda[2,7]) + (matA_Dyn[8,5] * matLambda[2,8]));
        matLambda[1,6] := ((matQ_State[6,1] * matE_Horizon[1,1]) + (matQ_State[6,2] * matE_Horizon[1,2]) + (matQ_State[6,3] * matE_Horizon[1,3]) + (matQ_State[6,4] * matE_Horizon[1,4]) + (matQ_State[6,5] * matE_Horizon[1,5]) + (matQ_State[6,6] * matE_Horizon[1,6]) + (matQ_State[6,7] * matE_Horizon[1,7]) + (matQ_State[6,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,6] * matLambda[2,1]) + (matA_Dyn[2,6] * matLambda[2,2]) + (matA_Dyn[3,6] * matLambda[2,3]) + (matA_Dyn[4,6] * matLambda[2,4]) + (matA_Dyn[5,6] * matLambda[2,5]) + (matA_Dyn[6,6] * matLambda[2,6]) + (matA_Dyn[7,6] * matLambda[2,7]) + (matA_Dyn[8,6] * matLambda[2,8]));
        matLambda[1,7] := ((matQ_State[7,1] * matE_Horizon[1,1]) + (matQ_State[7,2] * matE_Horizon[1,2]) + (matQ_State[7,3] * matE_Horizon[1,3]) + (matQ_State[7,4] * matE_Horizon[1,4]) + (matQ_State[7,5] * matE_Horizon[1,5]) + (matQ_State[7,6] * matE_Horizon[1,6]) + (matQ_State[7,7] * matE_Horizon[1,7]) + (matQ_State[7,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,7] * matLambda[2,1]) + (matA_Dyn[2,7] * matLambda[2,2]) + (matA_Dyn[3,7] * matLambda[2,3]) + (matA_Dyn[4,7] * matLambda[2,4]) + (matA_Dyn[5,7] * matLambda[2,5]) + (matA_Dyn[6,7] * matLambda[2,6]) + (matA_Dyn[7,7] * matLambda[2,7]) + (matA_Dyn[8,7] * matLambda[2,8]));
        matLambda[1,8] := ((matQ_State[8,1] * matE_Horizon[1,1]) + (matQ_State[8,2] * matE_Horizon[1,2]) + (matQ_State[8,3] * matE_Horizon[1,3]) + (matQ_State[8,4] * matE_Horizon[1,4]) + (matQ_State[8,5] * matE_Horizon[1,5]) + (matQ_State[8,6] * matE_Horizon[1,6]) + (matQ_State[8,7] * matE_Horizon[1,7]) + (matQ_State[8,8] * matE_Horizon[1,8])) + ((matA_Dyn[1,8] * matLambda[2,1]) + (matA_Dyn[2,8] * matLambda[2,2]) + (matA_Dyn[3,8] * matLambda[2,3]) + (matA_Dyn[4,8] * matLambda[2,4]) + (matA_Dyn[5,8] * matLambda[2,5]) + (matA_Dyn[6,8] * matLambda[2,6]) + (matA_Dyn[7,8] * matLambda[2,7]) + (matA_Dyn[8,8] * matLambda[2,8]));

        (* Backward Costate Stage k = 0 *)
        matLambda[0,1] := ((matQ_State[1,1] * matE_Horizon[0,1]) + (matQ_State[1,2] * matE_Horizon[0,2]) + (matQ_State[1,3] * matE_Horizon[0,3]) + (matQ_State[1,4] * matE_Horizon[0,4]) + (matQ_State[1,5] * matE_Horizon[0,5]) + (matQ_State[1,6] * matE_Horizon[0,6]) + (matQ_State[1,7] * matE_Horizon[0,7]) + (matQ_State[1,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,1] * matLambda[1,1]) + (matA_Dyn[2,1] * matLambda[1,2]) + (matA_Dyn[3,1] * matLambda[1,3]) + (matA_Dyn[4,1] * matLambda[1,4]) + (matA_Dyn[5,1] * matLambda[1,5]) + (matA_Dyn[6,1] * matLambda[1,6]) + (matA_Dyn[7,1] * matLambda[1,7]) + (matA_Dyn[8,1] * matLambda[1,8]));
        matLambda[0,2] := ((matQ_State[2,1] * matE_Horizon[0,1]) + (matQ_State[2,2] * matE_Horizon[0,2]) + (matQ_State[2,3] * matE_Horizon[0,3]) + (matQ_State[2,4] * matE_Horizon[0,4]) + (matQ_State[2,5] * matE_Horizon[0,5]) + (matQ_State[2,6] * matE_Horizon[0,6]) + (matQ_State[2,7] * matE_Horizon[0,7]) + (matQ_State[2,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,2] * matLambda[1,1]) + (matA_Dyn[2,2] * matLambda[1,2]) + (matA_Dyn[3,2] * matLambda[1,3]) + (matA_Dyn[4,2] * matLambda[1,4]) + (matA_Dyn[5,2] * matLambda[1,5]) + (matA_Dyn[6,2] * matLambda[1,6]) + (matA_Dyn[7,2] * matLambda[1,7]) + (matA_Dyn[8,2] * matLambda[1,8]));
        matLambda[0,3] := ((matQ_State[3,1] * matE_Horizon[0,1]) + (matQ_State[3,2] * matE_Horizon[0,2]) + (matQ_State[3,3] * matE_Horizon[0,3]) + (matQ_State[3,4] * matE_Horizon[0,4]) + (matQ_State[3,5] * matE_Horizon[0,5]) + (matQ_State[3,6] * matE_Horizon[0,6]) + (matQ_State[3,7] * matE_Horizon[0,7]) + (matQ_State[3,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,3] * matLambda[1,1]) + (matA_Dyn[2,3] * matLambda[1,2]) + (matA_Dyn[3,3] * matLambda[1,3]) + (matA_Dyn[4,3] * matLambda[1,4]) + (matA_Dyn[5,3] * matLambda[1,5]) + (matA_Dyn[6,3] * matLambda[1,6]) + (matA_Dyn[7,3] * matLambda[1,7]) + (matA_Dyn[8,3] * matLambda[1,8]));
        matLambda[0,4] := ((matQ_State[4,1] * matE_Horizon[0,1]) + (matQ_State[4,2] * matE_Horizon[0,2]) + (matQ_State[4,3] * matE_Horizon[0,3]) + (matQ_State[4,4] * matE_Horizon[0,4]) + (matQ_State[4,5] * matE_Horizon[0,5]) + (matQ_State[4,6] * matE_Horizon[0,6]) + (matQ_State[4,7] * matE_Horizon[0,7]) + (matQ_State[4,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,4] * matLambda[1,1]) + (matA_Dyn[2,4] * matLambda[1,2]) + (matA_Dyn[3,4] * matLambda[1,3]) + (matA_Dyn[4,4] * matLambda[1,4]) + (matA_Dyn[5,4] * matLambda[1,5]) + (matA_Dyn[6,4] * matLambda[1,6]) + (matA_Dyn[7,4] * matLambda[1,7]) + (matA_Dyn[8,4] * matLambda[1,8]));
        matLambda[0,5] := ((matQ_State[5,1] * matE_Horizon[0,1]) + (matQ_State[5,2] * matE_Horizon[0,2]) + (matQ_State[5,3] * matE_Horizon[0,3]) + (matQ_State[5,4] * matE_Horizon[0,4]) + (matQ_State[5,5] * matE_Horizon[0,5]) + (matQ_State[5,6] * matE_Horizon[0,6]) + (matQ_State[5,7] * matE_Horizon[0,7]) + (matQ_State[5,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,5] * matLambda[1,1]) + (matA_Dyn[2,5] * matLambda[1,2]) + (matA_Dyn[3,5] * matLambda[1,3]) + (matA_Dyn[4,5] * matLambda[1,4]) + (matA_Dyn[5,5] * matLambda[1,5]) + (matA_Dyn[6,5] * matLambda[1,6]) + (matA_Dyn[7,5] * matLambda[1,7]) + (matA_Dyn[8,5] * matLambda[1,8]));
        matLambda[0,6] := ((matQ_State[6,1] * matE_Horizon[0,1]) + (matQ_State[6,2] * matE_Horizon[0,2]) + (matQ_State[6,3] * matE_Horizon[0,3]) + (matQ_State[6,4] * matE_Horizon[0,4]) + (matQ_State[6,5] * matE_Horizon[0,5]) + (matQ_State[6,6] * matE_Horizon[0,6]) + (matQ_State[6,7] * matE_Horizon[0,7]) + (matQ_State[6,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,6] * matLambda[1,1]) + (matA_Dyn[2,6] * matLambda[1,2]) + (matA_Dyn[3,6] * matLambda[1,3]) + (matA_Dyn[4,6] * matLambda[1,4]) + (matA_Dyn[5,6] * matLambda[1,5]) + (matA_Dyn[6,6] * matLambda[1,6]) + (matA_Dyn[7,6] * matLambda[1,7]) + (matA_Dyn[8,6] * matLambda[1,8]));
        matLambda[0,7] := ((matQ_State[7,1] * matE_Horizon[0,1]) + (matQ_State[7,2] * matE_Horizon[0,2]) + (matQ_State[7,3] * matE_Horizon[0,3]) + (matQ_State[7,4] * matE_Horizon[0,4]) + (matQ_State[7,5] * matE_Horizon[0,5]) + (matQ_State[7,6] * matE_Horizon[0,6]) + (matQ_State[7,7] * matE_Horizon[0,7]) + (matQ_State[7,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,7] * matLambda[1,1]) + (matA_Dyn[2,7] * matLambda[1,2]) + (matA_Dyn[3,7] * matLambda[1,3]) + (matA_Dyn[4,7] * matLambda[1,4]) + (matA_Dyn[5,7] * matLambda[1,5]) + (matA_Dyn[6,7] * matLambda[1,6]) + (matA_Dyn[7,7] * matLambda[1,7]) + (matA_Dyn[8,7] * matLambda[1,8]));
        matLambda[0,8] := ((matQ_State[8,1] * matE_Horizon[0,1]) + (matQ_State[8,2] * matE_Horizon[0,2]) + (matQ_State[8,3] * matE_Horizon[0,3]) + (matQ_State[8,4] * matE_Horizon[0,4]) + (matQ_State[8,5] * matE_Horizon[0,5]) + (matQ_State[8,6] * matE_Horizon[0,6]) + (matQ_State[8,7] * matE_Horizon[0,7]) + (matQ_State[8,8] * matE_Horizon[0,8])) + ((matA_Dyn[1,8] * matLambda[1,1]) + (matA_Dyn[2,8] * matLambda[1,2]) + (matA_Dyn[3,8] * matLambda[1,3]) + (matA_Dyn[4,8] * matLambda[1,4]) + (matA_Dyn[5,8] * matLambda[1,5]) + (matA_Dyn[6,8] * matLambda[1,6]) + (matA_Dyn[7,8] * matLambda[1,7]) + (matA_Dyn[8,8] * matLambda[1,8]));

        (* 5. Explicit Input Gradient dJ/dU[k] = R*dU[k] + B^T * Lambda[k+1] for k = 0..7 *)
        (* Gradient Stage k = 0 *)
        matGradU[0,1] := ((matR_Input[1,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[1,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[1,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[1,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[1,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[1,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[1,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[1,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,1] * matLambda[1,1]) + (matB_Dyn[2,1] * matLambda[1,2]) + (matB_Dyn[3,1] * matLambda[1,3]) + (matB_Dyn[4,1] * matLambda[1,4]) + (matB_Dyn[5,1] * matLambda[1,5]) + (matB_Dyn[6,1] * matLambda[1,6]) + (matB_Dyn[7,1] * matLambda[1,7]) + (matB_Dyn[8,1] * matLambda[1,8]));
        matGradU[0,2] := ((matR_Input[2,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[2,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[2,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[2,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[2,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[2,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[2,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[2,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,2] * matLambda[1,1]) + (matB_Dyn[2,2] * matLambda[1,2]) + (matB_Dyn[3,2] * matLambda[1,3]) + (matB_Dyn[4,2] * matLambda[1,4]) + (matB_Dyn[5,2] * matLambda[1,5]) + (matB_Dyn[6,2] * matLambda[1,6]) + (matB_Dyn[7,2] * matLambda[1,7]) + (matB_Dyn[8,2] * matLambda[1,8]));
        matGradU[0,3] := ((matR_Input[3,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[3,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[3,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[3,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[3,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[3,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[3,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[3,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,3] * matLambda[1,1]) + (matB_Dyn[2,3] * matLambda[1,2]) + (matB_Dyn[3,3] * matLambda[1,3]) + (matB_Dyn[4,3] * matLambda[1,4]) + (matB_Dyn[5,3] * matLambda[1,5]) + (matB_Dyn[6,3] * matLambda[1,6]) + (matB_Dyn[7,3] * matLambda[1,7]) + (matB_Dyn[8,3] * matLambda[1,8]));
        matGradU[0,4] := ((matR_Input[4,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[4,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[4,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[4,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[4,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[4,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[4,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[4,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,4] * matLambda[1,1]) + (matB_Dyn[2,4] * matLambda[1,2]) + (matB_Dyn[3,4] * matLambda[1,3]) + (matB_Dyn[4,4] * matLambda[1,4]) + (matB_Dyn[5,4] * matLambda[1,5]) + (matB_Dyn[6,4] * matLambda[1,6]) + (matB_Dyn[7,4] * matLambda[1,7]) + (matB_Dyn[8,4] * matLambda[1,8]));
        matGradU[0,5] := ((matR_Input[5,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[5,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[5,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[5,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[5,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[5,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[5,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[5,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,5] * matLambda[1,1]) + (matB_Dyn[2,5] * matLambda[1,2]) + (matB_Dyn[3,5] * matLambda[1,3]) + (matB_Dyn[4,5] * matLambda[1,4]) + (matB_Dyn[5,5] * matLambda[1,5]) + (matB_Dyn[6,5] * matLambda[1,6]) + (matB_Dyn[7,5] * matLambda[1,7]) + (matB_Dyn[8,5] * matLambda[1,8]));
        matGradU[0,6] := ((matR_Input[6,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[6,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[6,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[6,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[6,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[6,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[6,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[6,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,6] * matLambda[1,1]) + (matB_Dyn[2,6] * matLambda[1,2]) + (matB_Dyn[3,6] * matLambda[1,3]) + (matB_Dyn[4,6] * matLambda[1,4]) + (matB_Dyn[5,6] * matLambda[1,5]) + (matB_Dyn[6,6] * matLambda[1,6]) + (matB_Dyn[7,6] * matLambda[1,7]) + (matB_Dyn[8,6] * matLambda[1,8]));
        matGradU[0,7] := ((matR_Input[7,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[7,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[7,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[7,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[7,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[7,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[7,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[7,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,7] * matLambda[1,1]) + (matB_Dyn[2,7] * matLambda[1,2]) + (matB_Dyn[3,7] * matLambda[1,3]) + (matB_Dyn[4,7] * matLambda[1,4]) + (matB_Dyn[5,7] * matLambda[1,5]) + (matB_Dyn[6,7] * matLambda[1,6]) + (matB_Dyn[7,7] * matLambda[1,7]) + (matB_Dyn[8,7] * matLambda[1,8]));
        matGradU[0,8] := ((matR_Input[8,1] * (matU_Horizon[0,1] - vecU_Prev[1])) + (matR_Input[8,2] * (matU_Horizon[0,2] - vecU_Prev[2])) + (matR_Input[8,3] * (matU_Horizon[0,3] - vecU_Prev[3])) + (matR_Input[8,4] * (matU_Horizon[0,4] - vecU_Prev[4])) + (matR_Input[8,5] * (matU_Horizon[0,5] - vecU_Prev[5])) + (matR_Input[8,6] * (matU_Horizon[0,6] - vecU_Prev[6])) + (matR_Input[8,7] * (matU_Horizon[0,7] - vecU_Prev[7])) + (matR_Input[8,8] * (matU_Horizon[0,8] - vecU_Prev[8]))) + ((matB_Dyn[1,8] * matLambda[1,1]) + (matB_Dyn[2,8] * matLambda[1,2]) + (matB_Dyn[3,8] * matLambda[1,3]) + (matB_Dyn[4,8] * matLambda[1,4]) + (matB_Dyn[5,8] * matLambda[1,5]) + (matB_Dyn[6,8] * matLambda[1,6]) + (matB_Dyn[7,8] * matLambda[1,7]) + (matB_Dyn[8,8] * matLambda[1,8]));

        (* Gradient Stage k = 1 *)
        matGradU[1,1] := ((matR_Input[1,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[1,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[1,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[1,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[1,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[1,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[1,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[1,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,1] * matLambda[2,1]) + (matB_Dyn[2,1] * matLambda[2,2]) + (matB_Dyn[3,1] * matLambda[2,3]) + (matB_Dyn[4,1] * matLambda[2,4]) + (matB_Dyn[5,1] * matLambda[2,5]) + (matB_Dyn[6,1] * matLambda[2,6]) + (matB_Dyn[7,1] * matLambda[2,7]) + (matB_Dyn[8,1] * matLambda[2,8]));
        matGradU[1,2] := ((matR_Input[2,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[2,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[2,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[2,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[2,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[2,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[2,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[2,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,2] * matLambda[2,1]) + (matB_Dyn[2,2] * matLambda[2,2]) + (matB_Dyn[3,2] * matLambda[2,3]) + (matB_Dyn[4,2] * matLambda[2,4]) + (matB_Dyn[5,2] * matLambda[2,5]) + (matB_Dyn[6,2] * matLambda[2,6]) + (matB_Dyn[7,2] * matLambda[2,7]) + (matB_Dyn[8,2] * matLambda[2,8]));
        matGradU[1,3] := ((matR_Input[3,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[3,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[3,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[3,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[3,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[3,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[3,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[3,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,3] * matLambda[2,1]) + (matB_Dyn[2,3] * matLambda[2,2]) + (matB_Dyn[3,3] * matLambda[2,3]) + (matB_Dyn[4,3] * matLambda[2,4]) + (matB_Dyn[5,3] * matLambda[2,5]) + (matB_Dyn[6,3] * matLambda[2,6]) + (matB_Dyn[7,3] * matLambda[2,7]) + (matB_Dyn[8,3] * matLambda[2,8]));
        matGradU[1,4] := ((matR_Input[4,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[4,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[4,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[4,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[4,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[4,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[4,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[4,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,4] * matLambda[2,1]) + (matB_Dyn[2,4] * matLambda[2,2]) + (matB_Dyn[3,4] * matLambda[2,3]) + (matB_Dyn[4,4] * matLambda[2,4]) + (matB_Dyn[5,4] * matLambda[2,5]) + (matB_Dyn[6,4] * matLambda[2,6]) + (matB_Dyn[7,4] * matLambda[2,7]) + (matB_Dyn[8,4] * matLambda[2,8]));
        matGradU[1,5] := ((matR_Input[5,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[5,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[5,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[5,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[5,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[5,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[5,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[5,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,5] * matLambda[2,1]) + (matB_Dyn[2,5] * matLambda[2,2]) + (matB_Dyn[3,5] * matLambda[2,3]) + (matB_Dyn[4,5] * matLambda[2,4]) + (matB_Dyn[5,5] * matLambda[2,5]) + (matB_Dyn[6,5] * matLambda[2,6]) + (matB_Dyn[7,5] * matLambda[2,7]) + (matB_Dyn[8,5] * matLambda[2,8]));
        matGradU[1,6] := ((matR_Input[6,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[6,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[6,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[6,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[6,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[6,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[6,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[6,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,6] * matLambda[2,1]) + (matB_Dyn[2,6] * matLambda[2,2]) + (matB_Dyn[3,6] * matLambda[2,3]) + (matB_Dyn[4,6] * matLambda[2,4]) + (matB_Dyn[5,6] * matLambda[2,5]) + (matB_Dyn[6,6] * matLambda[2,6]) + (matB_Dyn[7,6] * matLambda[2,7]) + (matB_Dyn[8,6] * matLambda[2,8]));
        matGradU[1,7] := ((matR_Input[7,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[7,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[7,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[7,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[7,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[7,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[7,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[7,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,7] * matLambda[2,1]) + (matB_Dyn[2,7] * matLambda[2,2]) + (matB_Dyn[3,7] * matLambda[2,3]) + (matB_Dyn[4,7] * matLambda[2,4]) + (matB_Dyn[5,7] * matLambda[2,5]) + (matB_Dyn[6,7] * matLambda[2,6]) + (matB_Dyn[7,7] * matLambda[2,7]) + (matB_Dyn[8,7] * matLambda[2,8]));
        matGradU[1,8] := ((matR_Input[8,1] * (matU_Horizon[1,1] - matU_Horizon[0,1])) + (matR_Input[8,2] * (matU_Horizon[1,2] - matU_Horizon[0,2])) + (matR_Input[8,3] * (matU_Horizon[1,3] - matU_Horizon[0,3])) + (matR_Input[8,4] * (matU_Horizon[1,4] - matU_Horizon[0,4])) + (matR_Input[8,5] * (matU_Horizon[1,5] - matU_Horizon[0,5])) + (matR_Input[8,6] * (matU_Horizon[1,6] - matU_Horizon[0,6])) + (matR_Input[8,7] * (matU_Horizon[1,7] - matU_Horizon[0,7])) + (matR_Input[8,8] * (matU_Horizon[1,8] - matU_Horizon[0,8]))) + ((matB_Dyn[1,8] * matLambda[2,1]) + (matB_Dyn[2,8] * matLambda[2,2]) + (matB_Dyn[3,8] * matLambda[2,3]) + (matB_Dyn[4,8] * matLambda[2,4]) + (matB_Dyn[5,8] * matLambda[2,5]) + (matB_Dyn[6,8] * matLambda[2,6]) + (matB_Dyn[7,8] * matLambda[2,7]) + (matB_Dyn[8,8] * matLambda[2,8]));

        (* Gradient Stage k = 2 *)
        matGradU[2,1] := ((matR_Input[1,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[1,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[1,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[1,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[1,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[1,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[1,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[1,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,1] * matLambda[3,1]) + (matB_Dyn[2,1] * matLambda[3,2]) + (matB_Dyn[3,1] * matLambda[3,3]) + (matB_Dyn[4,1] * matLambda[3,4]) + (matB_Dyn[5,1] * matLambda[3,5]) + (matB_Dyn[6,1] * matLambda[3,6]) + (matB_Dyn[7,1] * matLambda[3,7]) + (matB_Dyn[8,1] * matLambda[3,8]));
        matGradU[2,2] := ((matR_Input[2,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[2,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[2,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[2,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[2,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[2,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[2,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[2,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,2] * matLambda[3,1]) + (matB_Dyn[2,2] * matLambda[3,2]) + (matB_Dyn[3,2] * matLambda[3,3]) + (matB_Dyn[4,2] * matLambda[3,4]) + (matB_Dyn[5,2] * matLambda[3,5]) + (matB_Dyn[6,2] * matLambda[3,6]) + (matB_Dyn[7,2] * matLambda[3,7]) + (matB_Dyn[8,2] * matLambda[3,8]));
        matGradU[2,3] := ((matR_Input[3,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[3,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[3,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[3,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[3,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[3,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[3,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[3,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,3] * matLambda[3,1]) + (matB_Dyn[2,3] * matLambda[3,2]) + (matB_Dyn[3,3] * matLambda[3,3]) + (matB_Dyn[4,3] * matLambda[3,4]) + (matB_Dyn[5,3] * matLambda[3,5]) + (matB_Dyn[6,3] * matLambda[3,6]) + (matB_Dyn[7,3] * matLambda[3,7]) + (matB_Dyn[8,3] * matLambda[3,8]));
        matGradU[2,4] := ((matR_Input[4,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[4,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[4,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[4,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[4,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[4,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[4,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[4,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,4] * matLambda[3,1]) + (matB_Dyn[2,4] * matLambda[3,2]) + (matB_Dyn[3,4] * matLambda[3,3]) + (matB_Dyn[4,4] * matLambda[3,4]) + (matB_Dyn[5,4] * matLambda[3,5]) + (matB_Dyn[6,4] * matLambda[3,6]) + (matB_Dyn[7,4] * matLambda[3,7]) + (matB_Dyn[8,4] * matLambda[3,8]));
        matGradU[2,5] := ((matR_Input[5,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[5,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[5,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[5,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[5,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[5,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[5,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[5,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,5] * matLambda[3,1]) + (matB_Dyn[2,5] * matLambda[3,2]) + (matB_Dyn[3,5] * matLambda[3,3]) + (matB_Dyn[4,5] * matLambda[3,4]) + (matB_Dyn[5,5] * matLambda[3,5]) + (matB_Dyn[6,5] * matLambda[3,6]) + (matB_Dyn[7,5] * matLambda[3,7]) + (matB_Dyn[8,5] * matLambda[3,8]));
        matGradU[2,6] := ((matR_Input[6,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[6,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[6,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[6,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[6,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[6,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[6,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[6,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,6] * matLambda[3,1]) + (matB_Dyn[2,6] * matLambda[3,2]) + (matB_Dyn[3,6] * matLambda[3,3]) + (matB_Dyn[4,6] * matLambda[3,4]) + (matB_Dyn[5,6] * matLambda[3,5]) + (matB_Dyn[6,6] * matLambda[3,6]) + (matB_Dyn[7,6] * matLambda[3,7]) + (matB_Dyn[8,6] * matLambda[3,8]));
        matGradU[2,7] := ((matR_Input[7,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[7,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[7,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[7,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[7,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[7,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[7,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[7,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,7] * matLambda[3,1]) + (matB_Dyn[2,7] * matLambda[3,2]) + (matB_Dyn[3,7] * matLambda[3,3]) + (matB_Dyn[4,7] * matLambda[3,4]) + (matB_Dyn[5,7] * matLambda[3,5]) + (matB_Dyn[6,7] * matLambda[3,6]) + (matB_Dyn[7,7] * matLambda[3,7]) + (matB_Dyn[8,7] * matLambda[3,8]));
        matGradU[2,8] := ((matR_Input[8,1] * (matU_Horizon[2,1] - matU_Horizon[1,1])) + (matR_Input[8,2] * (matU_Horizon[2,2] - matU_Horizon[1,2])) + (matR_Input[8,3] * (matU_Horizon[2,3] - matU_Horizon[1,3])) + (matR_Input[8,4] * (matU_Horizon[2,4] - matU_Horizon[1,4])) + (matR_Input[8,5] * (matU_Horizon[2,5] - matU_Horizon[1,5])) + (matR_Input[8,6] * (matU_Horizon[2,6] - matU_Horizon[1,6])) + (matR_Input[8,7] * (matU_Horizon[2,7] - matU_Horizon[1,7])) + (matR_Input[8,8] * (matU_Horizon[2,8] - matU_Horizon[1,8]))) + ((matB_Dyn[1,8] * matLambda[3,1]) + (matB_Dyn[2,8] * matLambda[3,2]) + (matB_Dyn[3,8] * matLambda[3,3]) + (matB_Dyn[4,8] * matLambda[3,4]) + (matB_Dyn[5,8] * matLambda[3,5]) + (matB_Dyn[6,8] * matLambda[3,6]) + (matB_Dyn[7,8] * matLambda[3,7]) + (matB_Dyn[8,8] * matLambda[3,8]));

        (* Gradient Stage k = 3 *)
        matGradU[3,1] := ((matR_Input[1,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[1,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[1,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[1,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[1,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[1,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[1,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[1,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,1] * matLambda[4,1]) + (matB_Dyn[2,1] * matLambda[4,2]) + (matB_Dyn[3,1] * matLambda[4,3]) + (matB_Dyn[4,1] * matLambda[4,4]) + (matB_Dyn[5,1] * matLambda[4,5]) + (matB_Dyn[6,1] * matLambda[4,6]) + (matB_Dyn[7,1] * matLambda[4,7]) + (matB_Dyn[8,1] * matLambda[4,8]));
        matGradU[3,2] := ((matR_Input[2,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[2,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[2,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[2,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[2,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[2,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[2,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[2,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,2] * matLambda[4,1]) + (matB_Dyn[2,2] * matLambda[4,2]) + (matB_Dyn[3,2] * matLambda[4,3]) + (matB_Dyn[4,2] * matLambda[4,4]) + (matB_Dyn[5,2] * matLambda[4,5]) + (matB_Dyn[6,2] * matLambda[4,6]) + (matB_Dyn[7,2] * matLambda[4,7]) + (matB_Dyn[8,2] * matLambda[4,8]));
        matGradU[3,3] := ((matR_Input[3,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[3,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[3,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[3,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[3,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[3,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[3,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[3,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,3] * matLambda[4,1]) + (matB_Dyn[2,3] * matLambda[4,2]) + (matB_Dyn[3,3] * matLambda[4,3]) + (matB_Dyn[4,3] * matLambda[4,4]) + (matB_Dyn[5,3] * matLambda[4,5]) + (matB_Dyn[6,3] * matLambda[4,6]) + (matB_Dyn[7,3] * matLambda[4,7]) + (matB_Dyn[8,3] * matLambda[4,8]));
        matGradU[3,4] := ((matR_Input[4,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[4,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[4,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[4,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[4,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[4,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[4,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[4,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,4] * matLambda[4,1]) + (matB_Dyn[2,4] * matLambda[4,2]) + (matB_Dyn[3,4] * matLambda[4,3]) + (matB_Dyn[4,4] * matLambda[4,4]) + (matB_Dyn[5,4] * matLambda[4,5]) + (matB_Dyn[6,4] * matLambda[4,6]) + (matB_Dyn[7,4] * matLambda[4,7]) + (matB_Dyn[8,4] * matLambda[4,8]));
        matGradU[3,5] := ((matR_Input[5,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[5,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[5,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[5,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[5,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[5,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[5,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[5,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,5] * matLambda[4,1]) + (matB_Dyn[2,5] * matLambda[4,2]) + (matB_Dyn[3,5] * matLambda[4,3]) + (matB_Dyn[4,5] * matLambda[4,4]) + (matB_Dyn[5,5] * matLambda[4,5]) + (matB_Dyn[6,5] * matLambda[4,6]) + (matB_Dyn[7,5] * matLambda[4,7]) + (matB_Dyn[8,5] * matLambda[4,8]));
        matGradU[3,6] := ((matR_Input[6,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[6,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[6,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[6,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[6,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[6,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[6,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[6,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,6] * matLambda[4,1]) + (matB_Dyn[2,6] * matLambda[4,2]) + (matB_Dyn[3,6] * matLambda[4,3]) + (matB_Dyn[4,6] * matLambda[4,4]) + (matB_Dyn[5,6] * matLambda[4,5]) + (matB_Dyn[6,6] * matLambda[4,6]) + (matB_Dyn[7,6] * matLambda[4,7]) + (matB_Dyn[8,6] * matLambda[4,8]));
        matGradU[3,7] := ((matR_Input[7,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[7,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[7,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[7,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[7,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[7,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[7,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[7,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,7] * matLambda[4,1]) + (matB_Dyn[2,7] * matLambda[4,2]) + (matB_Dyn[3,7] * matLambda[4,3]) + (matB_Dyn[4,7] * matLambda[4,4]) + (matB_Dyn[5,7] * matLambda[4,5]) + (matB_Dyn[6,7] * matLambda[4,6]) + (matB_Dyn[7,7] * matLambda[4,7]) + (matB_Dyn[8,7] * matLambda[4,8]));
        matGradU[3,8] := ((matR_Input[8,1] * (matU_Horizon[3,1] - matU_Horizon[2,1])) + (matR_Input[8,2] * (matU_Horizon[3,2] - matU_Horizon[2,2])) + (matR_Input[8,3] * (matU_Horizon[3,3] - matU_Horizon[2,3])) + (matR_Input[8,4] * (matU_Horizon[3,4] - matU_Horizon[2,4])) + (matR_Input[8,5] * (matU_Horizon[3,5] - matU_Horizon[2,5])) + (matR_Input[8,6] * (matU_Horizon[3,6] - matU_Horizon[2,6])) + (matR_Input[8,7] * (matU_Horizon[3,7] - matU_Horizon[2,7])) + (matR_Input[8,8] * (matU_Horizon[3,8] - matU_Horizon[2,8]))) + ((matB_Dyn[1,8] * matLambda[4,1]) + (matB_Dyn[2,8] * matLambda[4,2]) + (matB_Dyn[3,8] * matLambda[4,3]) + (matB_Dyn[4,8] * matLambda[4,4]) + (matB_Dyn[5,8] * matLambda[4,5]) + (matB_Dyn[6,8] * matLambda[4,6]) + (matB_Dyn[7,8] * matLambda[4,7]) + (matB_Dyn[8,8] * matLambda[4,8]));

        (* Gradient Stage k = 4 *)
        matGradU[4,1] := ((matR_Input[1,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[1,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[1,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[1,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[1,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[1,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[1,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[1,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,1] * matLambda[5,1]) + (matB_Dyn[2,1] * matLambda[5,2]) + (matB_Dyn[3,1] * matLambda[5,3]) + (matB_Dyn[4,1] * matLambda[5,4]) + (matB_Dyn[5,1] * matLambda[5,5]) + (matB_Dyn[6,1] * matLambda[5,6]) + (matB_Dyn[7,1] * matLambda[5,7]) + (matB_Dyn[8,1] * matLambda[5,8]));
        matGradU[4,2] := ((matR_Input[2,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[2,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[2,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[2,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[2,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[2,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[2,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[2,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,2] * matLambda[5,1]) + (matB_Dyn[2,2] * matLambda[5,2]) + (matB_Dyn[3,2] * matLambda[5,3]) + (matB_Dyn[4,2] * matLambda[5,4]) + (matB_Dyn[5,2] * matLambda[5,5]) + (matB_Dyn[6,2] * matLambda[5,6]) + (matB_Dyn[7,2] * matLambda[5,7]) + (matB_Dyn[8,2] * matLambda[5,8]));
        matGradU[4,3] := ((matR_Input[3,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[3,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[3,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[3,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[3,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[3,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[3,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[3,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,3] * matLambda[5,1]) + (matB_Dyn[2,3] * matLambda[5,2]) + (matB_Dyn[3,3] * matLambda[5,3]) + (matB_Dyn[4,3] * matLambda[5,4]) + (matB_Dyn[5,3] * matLambda[5,5]) + (matB_Dyn[6,3] * matLambda[5,6]) + (matB_Dyn[7,3] * matLambda[5,7]) + (matB_Dyn[8,3] * matLambda[5,8]));
        matGradU[4,4] := ((matR_Input[4,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[4,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[4,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[4,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[4,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[4,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[4,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[4,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,4] * matLambda[5,1]) + (matB_Dyn[2,4] * matLambda[5,2]) + (matB_Dyn[3,4] * matLambda[5,3]) + (matB_Dyn[4,4] * matLambda[5,4]) + (matB_Dyn[5,4] * matLambda[5,5]) + (matB_Dyn[6,4] * matLambda[5,6]) + (matB_Dyn[7,4] * matLambda[5,7]) + (matB_Dyn[8,4] * matLambda[5,8]));
        matGradU[4,5] := ((matR_Input[5,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[5,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[5,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[5,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[5,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[5,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[5,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[5,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,5] * matLambda[5,1]) + (matB_Dyn[2,5] * matLambda[5,2]) + (matB_Dyn[3,5] * matLambda[5,3]) + (matB_Dyn[4,5] * matLambda[5,4]) + (matB_Dyn[5,5] * matLambda[5,5]) + (matB_Dyn[6,5] * matLambda[5,6]) + (matB_Dyn[7,5] * matLambda[5,7]) + (matB_Dyn[8,5] * matLambda[5,8]));
        matGradU[4,6] := ((matR_Input[6,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[6,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[6,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[6,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[6,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[6,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[6,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[6,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,6] * matLambda[5,1]) + (matB_Dyn[2,6] * matLambda[5,2]) + (matB_Dyn[3,6] * matLambda[5,3]) + (matB_Dyn[4,6] * matLambda[5,4]) + (matB_Dyn[5,6] * matLambda[5,5]) + (matB_Dyn[6,6] * matLambda[5,6]) + (matB_Dyn[7,6] * matLambda[5,7]) + (matB_Dyn[8,6] * matLambda[5,8]));
        matGradU[4,7] := ((matR_Input[7,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[7,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[7,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[7,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[7,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[7,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[7,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[7,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,7] * matLambda[5,1]) + (matB_Dyn[2,7] * matLambda[5,2]) + (matB_Dyn[3,7] * matLambda[5,3]) + (matB_Dyn[4,7] * matLambda[5,4]) + (matB_Dyn[5,7] * matLambda[5,5]) + (matB_Dyn[6,7] * matLambda[5,6]) + (matB_Dyn[7,7] * matLambda[5,7]) + (matB_Dyn[8,7] * matLambda[5,8]));
        matGradU[4,8] := ((matR_Input[8,1] * (matU_Horizon[4,1] - matU_Horizon[3,1])) + (matR_Input[8,2] * (matU_Horizon[4,2] - matU_Horizon[3,2])) + (matR_Input[8,3] * (matU_Horizon[4,3] - matU_Horizon[3,3])) + (matR_Input[8,4] * (matU_Horizon[4,4] - matU_Horizon[3,4])) + (matR_Input[8,5] * (matU_Horizon[4,5] - matU_Horizon[3,5])) + (matR_Input[8,6] * (matU_Horizon[4,6] - matU_Horizon[3,6])) + (matR_Input[8,7] * (matU_Horizon[4,7] - matU_Horizon[3,7])) + (matR_Input[8,8] * (matU_Horizon[4,8] - matU_Horizon[3,8]))) + ((matB_Dyn[1,8] * matLambda[5,1]) + (matB_Dyn[2,8] * matLambda[5,2]) + (matB_Dyn[3,8] * matLambda[5,3]) + (matB_Dyn[4,8] * matLambda[5,4]) + (matB_Dyn[5,8] * matLambda[5,5]) + (matB_Dyn[6,8] * matLambda[5,6]) + (matB_Dyn[7,8] * matLambda[5,7]) + (matB_Dyn[8,8] * matLambda[5,8]));

        (* Gradient Stage k = 5 *)
        matGradU[5,1] := ((matR_Input[1,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[1,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[1,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[1,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[1,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[1,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[1,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[1,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,1] * matLambda[6,1]) + (matB_Dyn[2,1] * matLambda[6,2]) + (matB_Dyn[3,1] * matLambda[6,3]) + (matB_Dyn[4,1] * matLambda[6,4]) + (matB_Dyn[5,1] * matLambda[6,5]) + (matB_Dyn[6,1] * matLambda[6,6]) + (matB_Dyn[7,1] * matLambda[6,7]) + (matB_Dyn[8,1] * matLambda[6,8]));
        matGradU[5,2] := ((matR_Input[2,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[2,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[2,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[2,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[2,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[2,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[2,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[2,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,2] * matLambda[6,1]) + (matB_Dyn[2,2] * matLambda[6,2]) + (matB_Dyn[3,2] * matLambda[6,3]) + (matB_Dyn[4,2] * matLambda[6,4]) + (matB_Dyn[5,2] * matLambda[6,5]) + (matB_Dyn[6,2] * matLambda[6,6]) + (matB_Dyn[7,2] * matLambda[6,7]) + (matB_Dyn[8,2] * matLambda[6,8]));
        matGradU[5,3] := ((matR_Input[3,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[3,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[3,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[3,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[3,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[3,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[3,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[3,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,3] * matLambda[6,1]) + (matB_Dyn[2,3] * matLambda[6,2]) + (matB_Dyn[3,3] * matLambda[6,3]) + (matB_Dyn[4,3] * matLambda[6,4]) + (matB_Dyn[5,3] * matLambda[6,5]) + (matB_Dyn[6,3] * matLambda[6,6]) + (matB_Dyn[7,3] * matLambda[6,7]) + (matB_Dyn[8,3] * matLambda[6,8]));
        matGradU[5,4] := ((matR_Input[4,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[4,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[4,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[4,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[4,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[4,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[4,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[4,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,4] * matLambda[6,1]) + (matB_Dyn[2,4] * matLambda[6,2]) + (matB_Dyn[3,4] * matLambda[6,3]) + (matB_Dyn[4,4] * matLambda[6,4]) + (matB_Dyn[5,4] * matLambda[6,5]) + (matB_Dyn[6,4] * matLambda[6,6]) + (matB_Dyn[7,4] * matLambda[6,7]) + (matB_Dyn[8,4] * matLambda[6,8]));
        matGradU[5,5] := ((matR_Input[5,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[5,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[5,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[5,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[5,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[5,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[5,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[5,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,5] * matLambda[6,1]) + (matB_Dyn[2,5] * matLambda[6,2]) + (matB_Dyn[3,5] * matLambda[6,3]) + (matB_Dyn[4,5] * matLambda[6,4]) + (matB_Dyn[5,5] * matLambda[6,5]) + (matB_Dyn[6,5] * matLambda[6,6]) + (matB_Dyn[7,5] * matLambda[6,7]) + (matB_Dyn[8,5] * matLambda[6,8]));
        matGradU[5,6] := ((matR_Input[6,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[6,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[6,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[6,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[6,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[6,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[6,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[6,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,6] * matLambda[6,1]) + (matB_Dyn[2,6] * matLambda[6,2]) + (matB_Dyn[3,6] * matLambda[6,3]) + (matB_Dyn[4,6] * matLambda[6,4]) + (matB_Dyn[5,6] * matLambda[6,5]) + (matB_Dyn[6,6] * matLambda[6,6]) + (matB_Dyn[7,6] * matLambda[6,7]) + (matB_Dyn[8,6] * matLambda[6,8]));
        matGradU[5,7] := ((matR_Input[7,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[7,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[7,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[7,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[7,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[7,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[7,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[7,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,7] * matLambda[6,1]) + (matB_Dyn[2,7] * matLambda[6,2]) + (matB_Dyn[3,7] * matLambda[6,3]) + (matB_Dyn[4,7] * matLambda[6,4]) + (matB_Dyn[5,7] * matLambda[6,5]) + (matB_Dyn[6,7] * matLambda[6,6]) + (matB_Dyn[7,7] * matLambda[6,7]) + (matB_Dyn[8,7] * matLambda[6,8]));
        matGradU[5,8] := ((matR_Input[8,1] * (matU_Horizon[5,1] - matU_Horizon[4,1])) + (matR_Input[8,2] * (matU_Horizon[5,2] - matU_Horizon[4,2])) + (matR_Input[8,3] * (matU_Horizon[5,3] - matU_Horizon[4,3])) + (matR_Input[8,4] * (matU_Horizon[5,4] - matU_Horizon[4,4])) + (matR_Input[8,5] * (matU_Horizon[5,5] - matU_Horizon[4,5])) + (matR_Input[8,6] * (matU_Horizon[5,6] - matU_Horizon[4,6])) + (matR_Input[8,7] * (matU_Horizon[5,7] - matU_Horizon[4,7])) + (matR_Input[8,8] * (matU_Horizon[5,8] - matU_Horizon[4,8]))) + ((matB_Dyn[1,8] * matLambda[6,1]) + (matB_Dyn[2,8] * matLambda[6,2]) + (matB_Dyn[3,8] * matLambda[6,3]) + (matB_Dyn[4,8] * matLambda[6,4]) + (matB_Dyn[5,8] * matLambda[6,5]) + (matB_Dyn[6,8] * matLambda[6,6]) + (matB_Dyn[7,8] * matLambda[6,7]) + (matB_Dyn[8,8] * matLambda[6,8]));

        (* Gradient Stage k = 6 *)
        matGradU[6,1] := ((matR_Input[1,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[1,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[1,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[1,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[1,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[1,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[1,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[1,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,1] * matLambda[7,1]) + (matB_Dyn[2,1] * matLambda[7,2]) + (matB_Dyn[3,1] * matLambda[7,3]) + (matB_Dyn[4,1] * matLambda[7,4]) + (matB_Dyn[5,1] * matLambda[7,5]) + (matB_Dyn[6,1] * matLambda[7,6]) + (matB_Dyn[7,1] * matLambda[7,7]) + (matB_Dyn[8,1] * matLambda[7,8]));
        matGradU[6,2] := ((matR_Input[2,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[2,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[2,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[2,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[2,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[2,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[2,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[2,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,2] * matLambda[7,1]) + (matB_Dyn[2,2] * matLambda[7,2]) + (matB_Dyn[3,2] * matLambda[7,3]) + (matB_Dyn[4,2] * matLambda[7,4]) + (matB_Dyn[5,2] * matLambda[7,5]) + (matB_Dyn[6,2] * matLambda[7,6]) + (matB_Dyn[7,2] * matLambda[7,7]) + (matB_Dyn[8,2] * matLambda[7,8]));
        matGradU[6,3] := ((matR_Input[3,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[3,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[3,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[3,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[3,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[3,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[3,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[3,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,3] * matLambda[7,1]) + (matB_Dyn[2,3] * matLambda[7,2]) + (matB_Dyn[3,3] * matLambda[7,3]) + (matB_Dyn[4,3] * matLambda[7,4]) + (matB_Dyn[5,3] * matLambda[7,5]) + (matB_Dyn[6,3] * matLambda[7,6]) + (matB_Dyn[7,3] * matLambda[7,7]) + (matB_Dyn[8,3] * matLambda[7,8]));
        matGradU[6,4] := ((matR_Input[4,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[4,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[4,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[4,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[4,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[4,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[4,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[4,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,4] * matLambda[7,1]) + (matB_Dyn[2,4] * matLambda[7,2]) + (matB_Dyn[3,4] * matLambda[7,3]) + (matB_Dyn[4,4] * matLambda[7,4]) + (matB_Dyn[5,4] * matLambda[7,5]) + (matB_Dyn[6,4] * matLambda[7,6]) + (matB_Dyn[7,4] * matLambda[7,7]) + (matB_Dyn[8,4] * matLambda[7,8]));
        matGradU[6,5] := ((matR_Input[5,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[5,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[5,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[5,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[5,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[5,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[5,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[5,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,5] * matLambda[7,1]) + (matB_Dyn[2,5] * matLambda[7,2]) + (matB_Dyn[3,5] * matLambda[7,3]) + (matB_Dyn[4,5] * matLambda[7,4]) + (matB_Dyn[5,5] * matLambda[7,5]) + (matB_Dyn[6,5] * matLambda[7,6]) + (matB_Dyn[7,5] * matLambda[7,7]) + (matB_Dyn[8,5] * matLambda[7,8]));
        matGradU[6,6] := ((matR_Input[6,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[6,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[6,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[6,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[6,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[6,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[6,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[6,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,6] * matLambda[7,1]) + (matB_Dyn[2,6] * matLambda[7,2]) + (matB_Dyn[3,6] * matLambda[7,3]) + (matB_Dyn[4,6] * matLambda[7,4]) + (matB_Dyn[5,6] * matLambda[7,5]) + (matB_Dyn[6,6] * matLambda[7,6]) + (matB_Dyn[7,6] * matLambda[7,7]) + (matB_Dyn[8,6] * matLambda[7,8]));
        matGradU[6,7] := ((matR_Input[7,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[7,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[7,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[7,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[7,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[7,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[7,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[7,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,7] * matLambda[7,1]) + (matB_Dyn[2,7] * matLambda[7,2]) + (matB_Dyn[3,7] * matLambda[7,3]) + (matB_Dyn[4,7] * matLambda[7,4]) + (matB_Dyn[5,7] * matLambda[7,5]) + (matB_Dyn[6,7] * matLambda[7,6]) + (matB_Dyn[7,7] * matLambda[7,7]) + (matB_Dyn[8,7] * matLambda[7,8]));
        matGradU[6,8] := ((matR_Input[8,1] * (matU_Horizon[6,1] - matU_Horizon[5,1])) + (matR_Input[8,2] * (matU_Horizon[6,2] - matU_Horizon[5,2])) + (matR_Input[8,3] * (matU_Horizon[6,3] - matU_Horizon[5,3])) + (matR_Input[8,4] * (matU_Horizon[6,4] - matU_Horizon[5,4])) + (matR_Input[8,5] * (matU_Horizon[6,5] - matU_Horizon[5,5])) + (matR_Input[8,6] * (matU_Horizon[6,6] - matU_Horizon[5,6])) + (matR_Input[8,7] * (matU_Horizon[6,7] - matU_Horizon[5,7])) + (matR_Input[8,8] * (matU_Horizon[6,8] - matU_Horizon[5,8]))) + ((matB_Dyn[1,8] * matLambda[7,1]) + (matB_Dyn[2,8] * matLambda[7,2]) + (matB_Dyn[3,8] * matLambda[7,3]) + (matB_Dyn[4,8] * matLambda[7,4]) + (matB_Dyn[5,8] * matLambda[7,5]) + (matB_Dyn[6,8] * matLambda[7,6]) + (matB_Dyn[7,8] * matLambda[7,7]) + (matB_Dyn[8,8] * matLambda[7,8]));

        (* Gradient Stage k = 7 *)
        matGradU[7,1] := ((matR_Input[1,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[1,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[1,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[1,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[1,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[1,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[1,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[1,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,1] * matLambda[8,1]) + (matB_Dyn[2,1] * matLambda[8,2]) + (matB_Dyn[3,1] * matLambda[8,3]) + (matB_Dyn[4,1] * matLambda[8,4]) + (matB_Dyn[5,1] * matLambda[8,5]) + (matB_Dyn[6,1] * matLambda[8,6]) + (matB_Dyn[7,1] * matLambda[8,7]) + (matB_Dyn[8,1] * matLambda[8,8]));
        matGradU[7,2] := ((matR_Input[2,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[2,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[2,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[2,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[2,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[2,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[2,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[2,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,2] * matLambda[8,1]) + (matB_Dyn[2,2] * matLambda[8,2]) + (matB_Dyn[3,2] * matLambda[8,3]) + (matB_Dyn[4,2] * matLambda[8,4]) + (matB_Dyn[5,2] * matLambda[8,5]) + (matB_Dyn[6,2] * matLambda[8,6]) + (matB_Dyn[7,2] * matLambda[8,7]) + (matB_Dyn[8,2] * matLambda[8,8]));
        matGradU[7,3] := ((matR_Input[3,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[3,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[3,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[3,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[3,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[3,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[3,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[3,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,3] * matLambda[8,1]) + (matB_Dyn[2,3] * matLambda[8,2]) + (matB_Dyn[3,3] * matLambda[8,3]) + (matB_Dyn[4,3] * matLambda[8,4]) + (matB_Dyn[5,3] * matLambda[8,5]) + (matB_Dyn[6,3] * matLambda[8,6]) + (matB_Dyn[7,3] * matLambda[8,7]) + (matB_Dyn[8,3] * matLambda[8,8]));
        matGradU[7,4] := ((matR_Input[4,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[4,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[4,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[4,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[4,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[4,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[4,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[4,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,4] * matLambda[8,1]) + (matB_Dyn[2,4] * matLambda[8,2]) + (matB_Dyn[3,4] * matLambda[8,3]) + (matB_Dyn[4,4] * matLambda[8,4]) + (matB_Dyn[5,4] * matLambda[8,5]) + (matB_Dyn[6,4] * matLambda[8,6]) + (matB_Dyn[7,4] * matLambda[8,7]) + (matB_Dyn[8,4] * matLambda[8,8]));
        matGradU[7,5] := ((matR_Input[5,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[5,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[5,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[5,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[5,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[5,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[5,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[5,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,5] * matLambda[8,1]) + (matB_Dyn[2,5] * matLambda[8,2]) + (matB_Dyn[3,5] * matLambda[8,3]) + (matB_Dyn[4,5] * matLambda[8,4]) + (matB_Dyn[5,5] * matLambda[8,5]) + (matB_Dyn[6,5] * matLambda[8,6]) + (matB_Dyn[7,5] * matLambda[8,7]) + (matB_Dyn[8,5] * matLambda[8,8]));
        matGradU[7,6] := ((matR_Input[6,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[6,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[6,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[6,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[6,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[6,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[6,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[6,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,6] * matLambda[8,1]) + (matB_Dyn[2,6] * matLambda[8,2]) + (matB_Dyn[3,6] * matLambda[8,3]) + (matB_Dyn[4,6] * matLambda[8,4]) + (matB_Dyn[5,6] * matLambda[8,5]) + (matB_Dyn[6,6] * matLambda[8,6]) + (matB_Dyn[7,6] * matLambda[8,7]) + (matB_Dyn[8,6] * matLambda[8,8]));
        matGradU[7,7] := ((matR_Input[7,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[7,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[7,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[7,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[7,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[7,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[7,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[7,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,7] * matLambda[8,1]) + (matB_Dyn[2,7] * matLambda[8,2]) + (matB_Dyn[3,7] * matLambda[8,3]) + (matB_Dyn[4,7] * matLambda[8,4]) + (matB_Dyn[5,7] * matLambda[8,5]) + (matB_Dyn[6,7] * matLambda[8,6]) + (matB_Dyn[7,7] * matLambda[8,7]) + (matB_Dyn[8,7] * matLambda[8,8]));
        matGradU[7,8] := ((matR_Input[8,1] * (matU_Horizon[7,1] - matU_Horizon[6,1])) + (matR_Input[8,2] * (matU_Horizon[7,2] - matU_Horizon[6,2])) + (matR_Input[8,3] * (matU_Horizon[7,3] - matU_Horizon[6,3])) + (matR_Input[8,4] * (matU_Horizon[7,4] - matU_Horizon[6,4])) + (matR_Input[8,5] * (matU_Horizon[7,5] - matU_Horizon[6,5])) + (matR_Input[8,6] * (matU_Horizon[7,6] - matU_Horizon[6,6])) + (matR_Input[8,7] * (matU_Horizon[7,7] - matU_Horizon[6,7])) + (matR_Input[8,8] * (matU_Horizon[7,8] - matU_Horizon[6,8]))) + ((matB_Dyn[1,8] * matLambda[8,1]) + (matB_Dyn[2,8] * matLambda[8,2]) + (matB_Dyn[3,8] * matLambda[8,3]) + (matB_Dyn[4,8] * matLambda[8,4]) + (matB_Dyn[5,8] * matLambda[8,5]) + (matB_Dyn[6,8] * matLambda[8,6]) + (matB_Dyn[7,8] * matLambda[8,7]) + (matB_Dyn[8,8] * matLambda[8,8]));

        (* 6. Projected Gradient Descent Step + Box & Actuator Slew-Rate Projection *)
        FOR iLoopK := 0 TO 7 DO
            FOR iLoopIdx := 1 TO 8 DO
                matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK, iLoopIdx] - (lrMpcStepSize * matGradU[iLoopK, iLoopIdx]);
                IF iLoopK = 0 THEN
                    IF (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]) > vecDU_Max[iLoopIdx] THEN
                        matU_Horizon[0, iLoopIdx] := vecU_Prev[iLoopIdx] + vecDU_Max[iLoopIdx];
                    ELSIF (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]) < -vecDU_Max[iLoopIdx] THEN
                        matU_Horizon[0, iLoopIdx] := vecU_Prev[iLoopIdx] - vecDU_Max[iLoopIdx];
                    END_IF;
                ELSE
                    IF (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]) > vecDU_Max[iLoopIdx] THEN
                        matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK - 1, iLoopIdx] + vecDU_Max[iLoopIdx];
                    ELSIF (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]) < -vecDU_Max[iLoopIdx] THEN
                        matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK - 1, iLoopIdx] - vecDU_Max[iLoopIdx];
                    END_IF;
                END_IF;
                IF matU_Horizon[iLoopK, iLoopIdx] < vecU_Min[iLoopIdx] THEN
                    matU_Horizon[iLoopK, iLoopIdx] := vecU_Min[iLoopIdx];
                ELSIF matU_Horizon[iLoopK, iLoopIdx] > vecU_Max[iLoopIdx] THEN
                    matU_Horizon[iLoopK, iLoopIdx] := vecU_Max[iLoopIdx];
                END_IF;
            END_FOR;
        END_FOR;
    END_FOR;

    (* --- EXPLICIT QUADRATIC OBJECTIVE COST EVALUATION J = J_stage + J_term + J_move --- *)
    lrMpcStageCost := 0.0;
    lrMpcMoveCost  := 0.0;
    FOR iLoopK := 0 TO 7 DO
        FOR iLoopIdx := 1 TO 8 DO
            lrMpcStageCost := lrMpcStageCost + 0.5 * matQ_State[iLoopIdx, iLoopIdx] * matE_Horizon[iLoopK, iLoopIdx] * matE_Horizon[iLoopK, iLoopIdx];
            IF iLoopK = 0 THEN
                lrMpcMoveCost := lrMpcMoveCost + 0.5 * matR_Input[iLoopIdx, iLoopIdx] * (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]) * (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]);
            ELSE
                lrMpcMoveCost := lrMpcMoveCost + 0.5 * matR_Input[iLoopIdx, iLoopIdx] * (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]) * (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]);
            END_IF;
        END_FOR;
    END_FOR;
    lrMpcTermCost := 0.0;
    FOR iLoopIdx := 1 TO 8 DO
        lrMpcTermCost := lrMpcTermCost + 0.5 * matP_Term[iLoopIdx, iLoopIdx] * matE_Horizon[8, iLoopIdx] * matE_Horizon[8, iLoopIdx];
    END_FOR;
    lrMpcObjectiveCost := lrMpcStageCost + lrMpcTermCost + lrMpcMoveCost;

    (* Bumpless Shadow Tracking Filter *)
    lrMpcBumplessTrack_u1 := matU_Horizon[0, 1];
    lrMpcBumplessTrack_u5 := matU_Horizon[0, 5];
    lrMpcBumplessTrack_u6 := matU_Horizon[0, 6];
ELSE
    (* --- MANUAL / NON-EXECUTE BUMPLESS TRACKING MODE --- *)
    lrMpcBumplessTrack_u1 := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
    lrMpcBumplessTrack_u5 := 45.0 + lrManualPumpTrim_rpm;
    lrMpcBumplessTrack_u6 := 45.0 + lrManualPumpTrim_rpm;
    FOR iLoopK := 0 TO 7 DO
        matU_Horizon[iLoopK, 1] := lrMpcBumplessTrack_u1;
        matU_Horizon[iLoopK, 2] := 350.0;
        matU_Horizon[iLoopK, 3] := 0.0;
        matU_Horizon[iLoopK, 4] := 50.0;
        matU_Horizon[iLoopK, 5] := lrMpcBumplessTrack_u5;
        matU_Horizon[iLoopK, 6] := lrMpcBumplessTrack_u6;
        matU_Horizon[iLoopK, 7] := 35.0;
        matU_Horizon[iLoopK, 8] := 6.0;
    END_FOR;
    lrMpcObjectiveCost := 0.0;
END_IF;

(* ============================================================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                     *)
(* STATES 1..17 (ISA-TR88.00.02) + 24-TAB LASER WOBBLE WELDING + 2K GAP FILLER ROBOT SYNC                     *)
(* ============================================================================================================ *)
(* --- PACKML STATE ENTRY EDGE DETECTION & DWELL TIMER --- *)
IF iPackML_State <> iPackML_PrevState THEN
    lrStateDwellTimer_ms := 0.0;
    iPackML_PrevState := iPackML_State;
ELSE
    lrStateDwellTimer_ms := lrStateDwellTimer_ms + lrScanTime_ms;
END_IF;

bSpcRecordTrigger := FALSE;

(* --- GLOBAL PACKML ABORT / STOP PRIORITY OVERRIDES --- *)
IF bSafetyTripLatched OR bCmdAbort OR bAnyCriticalAlarmP1 THEN
    IF (iPackML_State <> 8) AND (iPackML_State <> 9) THEN
        iPackML_State := 8; (* ABORTING *)
        lrStateDwellTimer_ms := 0.0;
    END_IF;
ELSIF bCmdStop AND (iPackML_State <> 2) AND (iPackML_State <> 7) AND (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
    iPackML_State := 7; (* STOPPING *)
    lrStateDwellTimer_ms := 0.0;
END_IF;

(* --- 17-STATE PACKML DETERMINISTIC STATE TRANSITION ENGINE --- *)
CASE iPackML_State OF

    1: (* === PACKML STATE 1: CLEARING === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotStartPath := FALSE;
        bCmdRobotHoldMotion := TRUE;
        bCmdClampLockSolenoid := FALSE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdPumpSpeedA_rpm := 0.0;
        lrCmdPumpSpeedB_rpm := 0.0;
        lrCmdClampValve_bar := 0.0;
        IF bLaserInterlockPermissive AND (NOT bSafetyTripLatched) AND (NOT bAnyCriticalAlarmP1) THEN
            IF lrStateDwellTimer_ms >= 500.0 THEN
                iPackML_State := 2; (* STOPPED *)
            END_IF;
        END_IF;

    2: (* === PACKML STATE 2: STOPPED === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotStartPath := FALSE;
        bCmdRobotHoldMotion := TRUE;
        bCmdClampLockSolenoid := FALSE;
        bCmdPurgeMixerSolvent := FALSE;
        bCmdFumeExtractorHigh := FALSE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdLaserPulseFreq_kHz := 0.0;
        lrCmdGalvoVelocity_mms := 0.0;
        lrCmdArgonValve_pct := 0.0;
        lrCmdPumpSpeedA_rpm := 0.0;
        lrCmdPumpSpeedB_rpm := 0.0;
        lrCmdClampValve_bar := 0.0;
        iPackML_SubStep := 0;
        iActiveBusbarTab := 0;
        IF bEnableCell AND bCmdReset AND bLaserInterlockPermissive AND (NOT bAnyCriticalAlarmP1) THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;

    3: (* === PACKML STATE 3: STARTING === *)
        bCmdFumeExtractorHigh := TRUE;
        bCmdRobotHoldMotion := FALSE;
        lrCmdArgonValve_pct := 45.0; (* Pre-purge coaxial Argon shielding [%] *)
        lrCmdPumpSpeedA_rpm := 12.0; (* Low-speed thermal conditioning recirculation [rpm] *)
        lrCmdPumpSpeedB_rpm := 12.0;
        IF (lrLaserChillerFlow_Lpm >= 22.0) AND (lrArgonGasPress_bar >= 3.5) AND (lrEnclosureDiffPress_Pa >= 15.0) THEN
            IF (ABS(lrPasteMixerTemp_degC - lrTargetPasteTemp_degC) <= 4.0) AND (lrStateDwellTimer_ms >= 800.0) THEN
                iPackML_SubStep := 0;
                lrCycleTimer_ms := 0.0;
                iPackML_State := 6; (* EXECUTE *)
            END_IF;
        END_IF;

    4: (* === PACKML STATE 4: IDLE === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotStartPath := FALSE;
        bCmdFumeExtractorHigh := FALSE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdArgonValve_pct := 5.0;
        lrCmdPumpSpeedA_rpm := 5.0;
        lrCmdPumpSpeedB_rpm := 5.0;
        IF bCmdSuspend THEN
            iPackML_State := 13; (* SUSPENDING *)
        ELSIF bEnableCell AND bCmdStart AND bModulePalletPresent AND bModuleBarcodeValid AND bLaserInterlockPermissive THEN
            IF bTmrLvdt_TriadHealthy AND bTmrForce_TriadHealthy AND bTmrLaserPwr_TriadHealthy AND bTmrMeltPyro_TriadHealthy AND bTmrPressA_TriadHealthy AND bTmrPressB_TriadHealthy THEN
                iPackML_State := 3; (* STARTING *)
            END_IF;
        END_IF;

    5: (* === PACKML STATE 5: SUSPENDED === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdArgonValve_pct := 2.0;
        lrCmdPumpSpeedA_rpm := 4.0;
        lrCmdPumpSpeedB_rpm := 4.0;
        IF bCmdUnsuspend AND bModulePalletPresent AND bLaserInterlockPermissive THEN
            iPackML_State := 14; (* UNSUSPENDING *)
        END_IF;

    6: (* === PACKML STATE 6: EXECUTE (PRODUCTION WELDING & DISPENSING) === *)
        lrCycleTimer_ms := lrCycleTimer_ms + lrScanTime_ms;
        lrSubStepTimer_ms := lrSubStepTimer_ms + lrScanTime_ms;
        IF bCmdHold THEN
            iPackML_State := 10; (* HOLDING *)
        ELSIF bCmdSuspend THEN
            iPackML_State := 13; (* SUSPENDING *)
        ELSE
            CASE iPackML_SubStep OF
                0: (* SubStep 0: Initialize EV Battery Module Trace & Accumulators *)
                    lrDispenseAccumVolA_mL := 0.0;
                    lrDispenseAccumVolB_mL := 0.0;
                    lrWeldPulseEnergy_J := 0.0;
                    iActiveBusbarTab := 0;
                    bAllTabsQualityOk := TRUE;
                    bDispenseQualityOk := FALSE;
                    bModuleQualityPass := FALSE;
                    FOR iLoopIdx := 1 TO 24 DO
                        arrTabEnergy_J[iLoopIdx] := 0.0;
                        arrTabDepth_um[iLoopIdx] := 0.0;
                        arrTabPass[iLoopIdx] := FALSE;
                    END_FOR;
                    IF iRecipeID = 102 THEN
                        lrDispenseTargetMass_g := 215.0; (* 4680 Cylindrical Pack Gap Filler [g] *)
                    ELSE
                        lrDispenseTargetMass_g := 185.0; (* 24S Prismatic Module Gap Filler [g] *)
                    END_IF;
                    iPackML_SubStep := 50;
                    lrSubStepTimer_ms := 0.0;

                50: (* SubStep 50: Pneumatic Module Clamping & 2oo3 LVDT / Load-Cell Lock Verification *)
                    bCmdClampLockSolenoid := TRUE;
                    IF bMpcAutoMode THEN
                        lrCmdClampValve_bar := matU_Horizon[0, 8];
                    ELSE
                        lrCmdClampValve_bar := 6.2;
                    END_IF;
                    IF lrCmdClampValve_bar < 4.5 THEN
                        lrCmdClampValve_bar := 4.5;
                    ELSIF lrCmdClampValve_bar > 7.8 THEN
                        lrCmdClampValve_bar := 7.8;
                    END_IF;
                    IF (lrVotedClampPos_mm >= 41.5) AND (lrVotedClampForce_kN >= (lrTargetClampForce_kN * 0.92)) AND (lrSubStepTimer_ms >= 250.0) THEN
                        iPackML_SubStep := 100;
                        lrSubStepTimer_ms := 0.0;
                    END_IF;

                100: (* SubStep 100: 2K Polyurethane Gap Filler Extrusion & 6-Axis Robot Sync *)
                    bCmdRobotStartPath := TRUE;
                    bCmdRobotHoldMotion := FALSE;
                    IF bRobotDispenseAck THEN
                        bCmdDispenseValveOpen := TRUE;
                        IF bMpcAutoMode THEN
                            lrCmdPumpSpeedA_rpm := matU_Horizon[0, 5];
                            lrCmdPumpSpeedB_rpm := matU_Horizon[0, 6];
                        ELSE
                            lrCmdPumpSpeedA_rpm := 52.0 + lrManualPumpTrim_rpm;
                            lrCmdPumpSpeedB_rpm := 52.0 + lrManualPumpTrim_rpm;
                        END_IF;
                        (* Cross-ratio closed-loop volumetric balance trim (1:1 Part-A to Part-B) *)
                        IF (lrPasteFlowRateA_mLs + lrPasteFlowRateB_mLs) > 0.5 THEN
                            lrMixRatioError_pct := ((lrPasteFlowRateA_mLs - lrPasteFlowRateB_mLs) / (0.5 * (lrPasteFlowRateA_mLs + lrPasteFlowRateB_mLs))) * 100.0;
                        ELSE
                            lrMixRatioError_pct := 0.0;
                        END_IF;
                        IF lrMixRatioError_pct > 1.0 THEN
                            lrCmdPumpSpeedA_rpm := lrCmdPumpSpeedA_rpm - 1.5;
                            lrCmdPumpSpeedB_rpm := lrCmdPumpSpeedB_rpm + 1.5;
                        ELSIF lrMixRatioError_pct < -1.0 THEN
                            lrCmdPumpSpeedA_rpm := lrCmdPumpSpeedA_rpm + 1.5;
                            lrCmdPumpSpeedB_rpm := lrCmdPumpSpeedB_rpm - 1.5;
                        END_IF;
                        lrDispenseAccumVolA_mL := lrDispenseAccumVolA_mL + (lrPasteFlowRateA_mLs * lrDt_s);
                        lrDispenseAccumVolB_mL := lrDispenseAccumVolB_mL + (lrPasteFlowRateB_mLs * lrDt_s);
                    ELSE
                        bCmdDispenseValveOpen := FALSE;
                        lrCmdPumpSpeedA_rpm := 15.0;
                        lrCmdPumpSpeedB_rpm := 15.0;
                    END_IF;
                    IF bRobotPathComplete AND (lrPasteBeadMass_g >= (lrDispenseTargetMass_g * 0.96)) THEN
                        bCmdDispenseValveOpen := FALSE;
                        bCmdRobotStartPath := FALSE;
                        lrCmdPumpSpeedA_rpm := 6.0;
                        lrCmdPumpSpeedB_rpm := 6.0;
                        bDispenseQualityOk := (ABS(lrMixRatioError_pct) <= 3.5) AND (lrPasteBeadMass_g <= (lrDispenseTargetMass_g * 1.05));
                        iPackML_SubStep := 150;
                        lrSubStepTimer_ms := 0.0;
                    END_IF;

                150: (* SubStep 150: Verify 6-Axis Robot Clear Zone & Ramp Coaxial Argon Shielding *)
                    bCmdDispenseValveOpen := FALSE;
                    bCmdFumeExtractorHigh := TRUE;
                    IF bMpcAutoMode THEN
                        lrCmdArgonValve_pct := matU_Horizon[0, 4];
                    ELSE
                        lrCmdArgonValve_pct := 72.0;
                    END_IF;
                    IF lrCmdArgonValve_pct < 55.0 THEN
                        lrCmdArgonValve_pct := 55.0;
                    END_IF;
                    IF bRobotInHomePos AND (lrArgonGasFlow_Lpm >= 15.0) AND (lrCrossJetPress_bar >= 4.5) AND (lrSubStepTimer_ms >= 200.0) THEN
                        iPackML_SubStep := 200;
                        lrSubStepTimer_ms := 0.0;
                    END_IF;

                200: (* SubStep 200: Open Class 4 Safety Shutter & Engage 3D Galvo Dynamic Focal Shift *)
                    bCmdLaserShutterOpen := TRUE;
                    lrCmdGalvoFocusZ_um := matU_Horizon[0, 3] * 1000.0;
                    IF bSafetyLaserShutterEdm_ChA AND bSafetyLaserShutterEdm_ChB AND (lrSubStepTimer_ms >= 120.0) THEN
                        iActiveBusbarTab := 1;
                        lrTabWeldTimer_ms := 0.0;
                        lrTabWeldEnergyAcc_J := 0.0;
                        lrTabPeakTemp_degC := 25.0;
                        lrTabPeakDepth_um := 0.0;
                        iPackML_SubStep := 220;
                        lrSubStepTimer_ms := 0.0;
                    END_IF;

                220: (* SubStep 220: High-Speed 6 kW Fiber Laser Wobble-Welding Across 24 Busbar Tabs *)
                    bCmdLaserEmissionEnable := bLaserInterlockPermissive AND bRobotInHomePos;
                    lrTabWeldTimer_ms := lrTabWeldTimer_ms + lrScanTime_ms;
                    CASE iActiveBusbarTab OF
                        1: (* Busbar Tab #01 [Bank 1, Pos 1] *)
                            lrCmdGalvoWobbleAmp_um := 240.0;
                            lrCmdLaserPulseFreq_kHz := 12.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-40.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -40.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[1] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[1] := lrTabPeakDepth_um;
                                arrTabPass[1] := (lrTabWeldEnergyAcc_J >= (167.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (167.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[1] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        2: (* Busbar Tab #02 [Bank 1, Pos 2] *)
                            lrCmdGalvoWobbleAmp_um := 240.0;
                            lrCmdLaserPulseFreq_kHz := 12.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-32.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -32.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[2] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[2] := lrTabPeakDepth_um;
                                arrTabPass[2] := (lrTabWeldEnergyAcc_J >= (170.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (170.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[2] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        3: (* Busbar Tab #03 [Bank 1, Pos 3] *)
                            lrCmdGalvoWobbleAmp_um := 240.0;
                            lrCmdLaserPulseFreq_kHz := 12.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-24.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -24.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[3] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[3] := lrTabPeakDepth_um;
                                arrTabPass[3] := (lrTabWeldEnergyAcc_J >= (172.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (172.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[3] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        4: (* Busbar Tab #04 [Bank 1, Pos 4] *)
                            lrCmdGalvoWobbleAmp_um := 240.0;
                            lrCmdLaserPulseFreq_kHz := 12.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-16.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -16.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[4] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[4] := lrTabPeakDepth_um;
                                arrTabPass[4] := (lrTabWeldEnergyAcc_J >= (165.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (165.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[4] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        5: (* Busbar Tab #05 [Bank 1, Pos 5] *)
                            lrCmdGalvoWobbleAmp_um := 240.0;
                            lrCmdLaserPulseFreq_kHz := 12.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-8.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -8.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[5] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[5] := lrTabPeakDepth_um;
                                arrTabPass[5] := (lrTabWeldEnergyAcc_J >= (167.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (167.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[5] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        6: (* Busbar Tab #06 [Bank 1, Pos 6] *)
                            lrCmdGalvoWobbleAmp_um := 240.0;
                            lrCmdLaserPulseFreq_kHz := 12.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (0.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 0.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[6] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[6] := lrTabPeakDepth_um;
                                arrTabPass[6] := (lrTabWeldEnergyAcc_J >= (170.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (170.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[6] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        7: (* Busbar Tab #07 [Bank 2, Pos 1] *)
                            lrCmdGalvoWobbleAmp_um := 250.0;
                            lrCmdLaserPulseFreq_kHz := 12.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-15.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -15.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[7] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[7] := lrTabPeakDepth_um;
                                arrTabPass[7] := (lrTabWeldEnergyAcc_J >= (172.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (172.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[7] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        8: (* Busbar Tab #08 [Bank 2, Pos 2] *)
                            lrCmdGalvoWobbleAmp_um := 250.0;
                            lrCmdLaserPulseFreq_kHz := 12.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (-7.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := -7.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[8] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[8] := lrTabPeakDepth_um;
                                arrTabPass[8] := (lrTabWeldEnergyAcc_J >= (165.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (165.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[8] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        9: (* Busbar Tab #09 [Bank 2, Pos 3] *)
                            lrCmdGalvoWobbleAmp_um := 250.0;
                            lrCmdLaserPulseFreq_kHz := 12.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (1.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 1.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[9] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[9] := lrTabPeakDepth_um;
                                arrTabPass[9] := (lrTabWeldEnergyAcc_J >= (167.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (167.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[9] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        10: (* Busbar Tab #10 [Bank 2, Pos 4] *)
                            lrCmdGalvoWobbleAmp_um := 250.0;
                            lrCmdLaserPulseFreq_kHz := 12.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (9.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 9.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[10] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[10] := lrTabPeakDepth_um;
                                arrTabPass[10] := (lrTabWeldEnergyAcc_J >= (170.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (170.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[10] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        11: (* Busbar Tab #11 [Bank 2, Pos 5] *)
                            lrCmdGalvoWobbleAmp_um := 250.0;
                            lrCmdLaserPulseFreq_kHz := 12.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (17.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 17.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[11] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[11] := lrTabPeakDepth_um;
                                arrTabPass[11] := (lrTabWeldEnergyAcc_J >= (172.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (172.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[11] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        12: (* Busbar Tab #12 [Bank 2, Pos 6] *)
                            lrCmdGalvoWobbleAmp_um := 250.0;
                            lrCmdLaserPulseFreq_kHz := 12.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (25.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 25.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[12] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[12] := lrTabPeakDepth_um;
                                arrTabPass[12] := (lrTabWeldEnergyAcc_J >= (165.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (165.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[12] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        13: (* Busbar Tab #13 [Bank 3, Pos 1] *)
                            lrCmdGalvoWobbleAmp_um := 260.0;
                            lrCmdLaserPulseFreq_kHz := 13.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (10.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 10.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[13] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[13] := lrTabPeakDepth_um;
                                arrTabPass[13] := (lrTabWeldEnergyAcc_J >= (167.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (167.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[13] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        14: (* Busbar Tab #14 [Bank 3, Pos 2] *)
                            lrCmdGalvoWobbleAmp_um := 260.0;
                            lrCmdLaserPulseFreq_kHz := 13.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (18.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 18.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[14] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[14] := lrTabPeakDepth_um;
                                arrTabPass[14] := (lrTabWeldEnergyAcc_J >= (170.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (170.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[14] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        15: (* Busbar Tab #15 [Bank 3, Pos 3] *)
                            lrCmdGalvoWobbleAmp_um := 260.0;
                            lrCmdLaserPulseFreq_kHz := 13.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (26.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 26.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[15] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[15] := lrTabPeakDepth_um;
                                arrTabPass[15] := (lrTabWeldEnergyAcc_J >= (172.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (172.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[15] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        16: (* Busbar Tab #16 [Bank 3, Pos 4] *)
                            lrCmdGalvoWobbleAmp_um := 260.0;
                            lrCmdLaserPulseFreq_kHz := 13.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (34.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 34.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[16] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[16] := lrTabPeakDepth_um;
                                arrTabPass[16] := (lrTabWeldEnergyAcc_J >= (165.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (165.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[16] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        17: (* Busbar Tab #17 [Bank 3, Pos 5] *)
                            lrCmdGalvoWobbleAmp_um := 260.0;
                            lrCmdLaserPulseFreq_kHz := 13.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (42.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 42.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[17] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[17] := lrTabPeakDepth_um;
                                arrTabPass[17] := (lrTabWeldEnergyAcc_J >= (167.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (167.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[17] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        18: (* Busbar Tab #18 [Bank 3, Pos 6] *)
                            lrCmdGalvoWobbleAmp_um := 260.0;
                            lrCmdLaserPulseFreq_kHz := 13.0;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (50.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 50.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[18] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[18] := lrTabPeakDepth_um;
                                arrTabPass[18] := (lrTabWeldEnergyAcc_J >= (170.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (170.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[18] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        19: (* Busbar Tab #19 [Bank 4, Pos 1] *)
                            lrCmdGalvoWobbleAmp_um := 270.0;
                            lrCmdLaserPulseFreq_kHz := 13.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (35.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 35.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[19] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[19] := lrTabPeakDepth_um;
                                arrTabPass[19] := (lrTabWeldEnergyAcc_J >= (172.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (172.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[19] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        20: (* Busbar Tab #20 [Bank 4, Pos 2] *)
                            lrCmdGalvoWobbleAmp_um := 270.0;
                            lrCmdLaserPulseFreq_kHz := 13.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (43.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 43.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[20] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[20] := lrTabPeakDepth_um;
                                arrTabPass[20] := (lrTabWeldEnergyAcc_J >= (165.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (165.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[20] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        21: (* Busbar Tab #21 [Bank 4, Pos 3] *)
                            lrCmdGalvoWobbleAmp_um := 270.0;
                            lrCmdLaserPulseFreq_kHz := 13.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (51.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 51.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[21] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[21] := lrTabPeakDepth_um;
                                arrTabPass[21] := (lrTabWeldEnergyAcc_J >= (167.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (167.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[21] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        22: (* Busbar Tab #22 [Bank 4, Pos 4] *)
                            lrCmdGalvoWobbleAmp_um := 270.0;
                            lrCmdLaserPulseFreq_kHz := 13.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (59.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 59.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[22] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[22] := lrTabPeakDepth_um;
                                arrTabPass[22] := (lrTabWeldEnergyAcc_J >= (170.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (170.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[22] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        23: (* Busbar Tab #23 [Bank 4, Pos 5] *)
                            lrCmdGalvoWobbleAmp_um := 270.0;
                            lrCmdLaserPulseFreq_kHz := 13.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (67.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 67.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[23] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[23] := lrTabPeakDepth_um;
                                arrTabPass[23] := (lrTabWeldEnergyAcc_J >= (172.5 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (172.5 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[23] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                        24: (* Busbar Tab #24 [Bank 4, Pos 6] *)
                            lrCmdGalvoWobbleAmp_um := 270.0;
                            lrCmdLaserPulseFreq_kHz := 13.5;
                            IF bMpcAutoMode THEN
                                lrCmdLaserPower_kW := matU_Horizon[0, 1];
                                lrCmdGalvoVelocity_mms := matU_Horizon[0, 2];
                                lrCmdGalvoFocusZ_um := (75.0) + (matU_Horizon[0, 3] * 100.0);
                            ELSE
                                lrCmdLaserPower_kW := lrTargetWeldPower_kW + lrManualLaserTrim_kW;
                                lrCmdGalvoVelocity_mms := 360.0;
                                lrCmdGalvoFocusZ_um := 75.0;
                            END_IF;
                            IF lrTabWeldTimer_ms <= 42.0 THEN
                                (* Ramp-in & Keyhole Initiation Window [0..42 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * (lrTabWeldTimer_ms / 42.0);
                            ELSIF lrTabWeldTimer_ms >= 148.0 THEN
                                (* Ramp-out Keyhole Collapse Suppression [148..180 ms] *)
                                lrCmdLaserPower_kW := lrCmdLaserPower_kW * ((180.0 - lrTabWeldTimer_ms) / 32.0);
                                IF lrCmdLaserPower_kW < 0.0 THEN
                                    lrCmdLaserPower_kW := 0.0;
                                END_IF;
                            END_IF;
                            IF lrTabWeldTimer_ms >= 180.0 THEN
                                arrTabEnergy_J[24] := lrTabWeldEnergyAcc_J;
                                arrTabDepth_um[24] := lrTabPeakDepth_um;
                                arrTabPass[24] := (lrTabWeldEnergyAcc_J >= (165.0 * 0.85)) AND (lrTabWeldEnergyAcc_J <= (165.0 * 1.25)) AND (lrTabPeakDepth_um >= 1150.0) AND (lrTabPeakDepth_um <= 1850.0);
                                IF NOT arrTabPass[24] THEN
                                    bAllTabsQualityOk := FALSE;
                                END_IF;
                            END_IF;
                    ELSE
                        lrCmdLaserPower_kW := 0.0;
                    END_CASE;

                    (* Integrate Tab Laser Pulse Energy [J] & Track Peak Pyrometer/OCT Metrics *)
                    lrTabWeldEnergyAcc_J := lrTabWeldEnergyAcc_J + (lrVotedLaserPwr_kW * 1000.0 * lrDt_s);
                    lrWeldPulseEnergy_J := lrTabWeldEnergyAcc_J;
                    IF lrVotedMeltTemp_degC > lrTabPeakTemp_degC THEN
                        lrTabPeakTemp_degC := lrVotedMeltTemp_degC;
                    END_IF;
                    IF lrOctKeyholeDepth_um > lrTabPeakDepth_um THEN
                        lrTabPeakDepth_um := lrOctKeyholeDepth_um;
                    END_IF;
                    IF lrTabWeldTimer_ms >= 185.0 THEN
                        IF iActiveBusbarTab < iTargetBusbarTabs THEN
                            iActiveBusbarTab := iActiveBusbarTab + 1;
                            lrTabWeldTimer_ms := 0.0;
                            lrTabWeldEnergyAcc_J := 0.0;
                            lrTabPeakTemp_degC := 25.0;
                            lrTabPeakDepth_um := 0.0;
                        ELSE
                            bCmdLaserEmissionEnable := FALSE;
                            lrCmdLaserPower_kW := 0.0;
                            iPackML_SubStep := 300;
                            lrSubStepTimer_ms := 0.0;
                        END_IF;
                    END_IF;

                300: (* SubStep 300: Close Class 4 Shutter, Post-Weld Argon Purge & Quality Aggregation *)
                    bCmdLaserEmissionEnable := FALSE;
                    bCmdLaserShutterOpen := FALSE;
                    lrCmdLaserPower_kW := 0.0;
                    lrCmdArgonValve_pct := 35.0;
                    IF lrSubStepTimer_ms >= 350.0 THEN
                        iPackML_SubStep := 350;
                        lrSubStepTimer_ms := 0.0;
                    END_IF;

                350: (* SubStep 350: Pneumatic Clamp Release, LVDT Retraction Verify & SPC Latch *)
                    bCmdClampLockSolenoid := FALSE;
                    lrCmdClampValve_bar := 0.0;
                    lrCmdArgonValve_pct := 0.0;
                    bModuleQualityPass := bAllTabsQualityOk AND bDispenseQualityOk;
                    IF (lrVotedClampPos_mm <= 2.0) AND (lrVotedClampForce_kN <= 0.5) THEN
                        bSpcRecordTrigger := TRUE;
                        iPackML_State := 16; (* COMPLETING *)
                    END_IF;
            ELSE
                iPackML_SubStep := 0;
            END_CASE;
        END_IF;

    7: (* === PACKML STATE 7: STOPPING === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotStartPath := FALSE;
        bCmdRobotHoldMotion := TRUE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdPumpSpeedA_rpm := 0.0;
        lrCmdPumpSpeedB_rpm := 0.0;
        IF lrStateDwellTimer_ms >= 400.0 THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    8: (* === PACKML STATE 8: ABORTING === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotStartPath := FALSE;
        bCmdRobotHoldMotion := TRUE;
        bCmdClampLockSolenoid := FALSE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdLaserPulseFreq_kHz := 0.0;
        lrCmdGalvoVelocity_mms := 0.0;
        lrCmdPumpSpeedA_rpm := 0.0;
        lrCmdPumpSpeedB_rpm := 0.0;
        lrCmdClampValve_bar := 0.0;
        IF lrStateDwellTimer_ms >= 250.0 THEN
            iPackML_State := 9; (* ABORTED *)
        END_IF;

    9: (* === PACKML STATE 9: ABORTED === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        lrCmdLaserPower_kW := 0.0;
        IF bCmdClear AND bLaserInterlockPermissive AND (NOT bSafetyTripLatched) THEN
            iPackML_State := 1; (* CLEARING *)
        END_IF;

    10: (* === PACKML STATE 10: HOLDING === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotHoldMotion := TRUE;
        lrCmdLaserPower_kW := 0.0;
        lrCmdPumpSpeedA_rpm := 4.0;
        lrCmdPumpSpeedB_rpm := 4.0;
        IF lrStateDwellTimer_ms >= 250.0 THEN
            iPackML_State := 11; (* HELD *)
        END_IF;

    11: (* === PACKML STATE 11: HELD === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdRobotHoldMotion := TRUE;
        IF bCmdUnhold AND bLaserInterlockPermissive AND (NOT bAnyCriticalAlarmP1) THEN
            iPackML_State := 12; (* UNHOLDING *)
        END_IF;

    12: (* === PACKML STATE 12: UNHOLDING === *)
        bCmdRobotHoldMotion := FALSE;
        IF (lrLaserChillerFlow_Lpm >= 22.0) AND (lrStateDwellTimer_ms >= 300.0) THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    13: (* === PACKML STATE 13: SUSPENDING === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        lrCmdLaserPower_kW := 0.0;
        IF lrStateDwellTimer_ms >= 300.0 THEN
            iPackML_State := 5; (* SUSPENDED *)
        END_IF;

    14: (* === PACKML STATE 14: UNSUSPENDING === *)
        IF (lrLaserChillerFlow_Lpm >= 22.0) AND (lrStateDwellTimer_ms >= 300.0) THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    15: (* === PACKML STATE 15: RESETTING === *)
        bCmdRobotHoldMotion := FALSE;
        IF bRobotInHomePos AND bTmrLvdt_TriadHealthy AND bTmrLaserPwr_TriadHealthy AND (lrStateDwellTimer_ms >= 400.0) THEN
            iPackML_State := 4; (* IDLE *)
        END_IF;

    16: (* === PACKML STATE 16: COMPLETING === *)
        lrCycleTime_ms := lrCycleTimer_ms;
        IF lrStateDwellTimer_ms >= 150.0 THEN
            udiModulesCompleted := udiModulesCompleted + 1;
            IF bModuleQualityPass THEN
                udiModulesGood := udiModulesGood + 1;
            ELSE
                udiModulesScrap := udiModulesScrap + 1;
            END_IF;
            iPackML_State := 17; (* COMPLETE *)
        END_IF;

    17: (* === PACKML STATE 17: COMPLETE === *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdLaserShutterOpen := FALSE;
        bCmdDispenseValveOpen := FALSE;
        bCmdFumeExtractorHigh := FALSE;
        IF bCmdReset OR (NOT bModulePalletPresent) THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;
ELSE
    iPackML_State := 2;
END_CASE;

(* --- 2K GAP FILLER NOZZLE THERMAL CONDITIONING PID [%] --- *)
lrNozzlePidInteg := lrNozzlePidInteg + ((lrTargetPasteTemp_degC - lrPasteMixerTemp_degC) * lrDt_s);
IF lrNozzlePidInteg > 40.0 THEN
    lrNozzlePidInteg := 40.0;
ELSIF lrNozzlePidInteg < -40.0 THEN
    lrNozzlePidInteg := -40.0;
END_IF;
lrCmdNozzleHeater_pct := (4.8 * (lrTargetPasteTemp_degC - lrPasteMixerTemp_degC)) + (0.45 * lrNozzlePidInteg) + (1.2 * ((lrTargetPasteTemp_degC - lrPasteMixerTemp_degC) - lrNozzlePidPrevErr) / lrDt_s);
lrNozzlePidPrevErr := lrTargetPasteTemp_degC - lrPasteMixerTemp_degC;
IF lrCmdNozzleHeater_pct < 0.0 THEN
    lrCmdNozzleHeater_pct := 0.0;
ELSIF lrCmdNozzleHeater_pct > 100.0 THEN
    lrCmdNozzleHeater_pct := 100.0;
END_IF;

(* --- SYNCHRONIZE APPLIED PLANT INPUT VECTOR u[1..8] FOR NEXT OBSERVER STEP --- *)
vecU_Act[1] := lrCmdLaserPower_kW;
vecU_Act[2] := lrCmdGalvoVelocity_mms;
vecU_Act[3] := lrCmdGalvoFocusZ_um * 0.001;
vecU_Act[4] := lrCmdArgonValve_pct;
vecU_Act[5] := lrCmdPumpSpeedA_rpm;
vecU_Act[6] := lrCmdPumpSpeedB_rpm;
vecU_Act[7] := lrCmdNozzleHeater_pct;
vecU_Act[8] := lrCmdClampValve_bar;
FOR iLoopIdx := 1 TO 8 DO
    vecU_Prev[iLoopIdx] := vecU_Act[iLoopIdx];
END_FOR;

(* ============================================================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE (24 CHANNELS)                                       *)
(* TIERS: HH (P1), H (P2), L (P2), LL (P1) | DEADBAND HYSTERESIS, DEBOUNCE, SHELVING & ESCALATION             *)
(* ============================================================================================================ *)
(* --- GLOBAL ISA-18.2 ALARM SUMMARY RESET BEFORE SCAN --- *)
bAnyCriticalAlarmP1 := FALSE;
bAnyHighAlarmP2     := FALSE;
iActiveAlarmCount   := 0;

(* --- ISA-18.2 ALARM CHANNEL 01: lrVotedLaserPwr_kW [kW] --- *)
IF (lrVotedLaserPwr_kW) >= 6.30 THEN
    arrAlmTier[1] := 4; (* HH Critical Trip *)
ELSIF (lrVotedLaserPwr_kW) <= -0.03 THEN
    arrAlmTier[1] := 1; (* LL Critical Trip *)
ELSIF ((lrVotedLaserPwr_kW) >= 5.80) AND ((arrAlmTier[1] <> 4) OR ((lrVotedLaserPwr_kW) < (6.30 - 0.15))) THEN
    arrAlmTier[1] := 3; (* H High Warning *)
ELSIF ((lrVotedLaserPwr_kW) <= -0.01) AND ((arrAlmTier[1] <> 1) OR ((lrVotedLaserPwr_kW) > (-0.03 + 0.15))) THEN
    arrAlmTier[1] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[1] = 3) AND ((lrVotedLaserPwr_kW) < (5.80 - 0.15))) OR ((arrAlmTier[1] = 2) AND ((lrVotedLaserPwr_kW) > (-0.01 + 0.15))) OR ((arrAlmTier[1] = 4) AND ((lrVotedLaserPwr_kW) < (6.30 - 0.15))) OR ((arrAlmTier[1] = 1) AND ((lrVotedLaserPwr_kW) > (-0.03 + 0.15))) THEN
    arrAlmTier[1] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[1] > 0 THEN
    arrAlmOffDelay_ms[1] := 0.0;
    arrAlmOnDelay_ms[1] := arrAlmOnDelay_ms[1] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[1] >= 40.0 THEN
        arrAlmActive[1] := TRUE;
        IF NOT arrAlmLatched[1] THEN
            arrAlmLatched[1] := TRUE;
            arrAlmAcked[1] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[1] := 0.0;
    IF arrAlmActive[1] THEN
        arrAlmOffDelay_ms[1] := arrAlmOffDelay_ms[1] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[1] >= 200.0 THEN
            arrAlmActive[1] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 1) AND ((arrAlmTier[1] = 2) OR (arrAlmTier[1] = 3)) THEN
    arrAlmShelved[1] := TRUE;
    arrAlmShelveTimer_ms[1] := 0.0;
END_IF;
IF arrAlmShelved[1] THEN
    arrAlmShelveTimer_ms[1] := arrAlmShelveTimer_ms[1] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[1] >= 1800000.0) OR (arrAlmTier[1] = 1) OR (arrAlmTier[1] = 4) THEN
        arrAlmShelved[1] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[1] := TRUE;
    arrAlmEscalateTimer_ms[1] := 0.0;
    IF NOT arrAlmActive[1] THEN
        arrAlmLatched[1] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[1] = 4) OR (arrAlmTier[1] = 1) THEN
    arrAlmPriority[1] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[1] = 3) OR (arrAlmTier[1] = 2) THEN
    IF (NOT arrAlmAcked[1]) AND arrAlmActive[1] THEN
        arrAlmEscalateTimer_ms[1] := arrAlmEscalateTimer_ms[1] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[1] >= 15000.0 THEN
            arrAlmPriority[1] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[1] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[1] := 2;
    END_IF;
ELSE
    arrAlmPriority[1] := 4;
    arrAlmEscalateTimer_ms[1] := 0.0;
END_IF;
IF (arrAlmActive[1] OR arrAlmLatched[1]) AND (NOT arrAlmShelved[1]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[1] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[1] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 02: lrBackReflection_W [W] --- *)
IF (lrBackReflection_W) >= 450.00 THEN
    arrAlmTier[2] := 4; (* HH Critical Trip *)
ELSIF (lrBackReflection_W) <= -2.00 THEN
    arrAlmTier[2] := 1; (* LL Critical Trip *)
ELSIF ((lrBackReflection_W) >= 250.00) AND ((arrAlmTier[2] <> 4) OR ((lrBackReflection_W) < (450.00 - 20.00))) THEN
    arrAlmTier[2] := 3; (* H High Warning *)
ELSIF ((lrBackReflection_W) <= -1.00) AND ((arrAlmTier[2] <> 1) OR ((lrBackReflection_W) > (-2.00 + 20.00))) THEN
    arrAlmTier[2] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[2] = 3) AND ((lrBackReflection_W) < (250.00 - 20.00))) OR ((arrAlmTier[2] = 2) AND ((lrBackReflection_W) > (-1.00 + 20.00))) OR ((arrAlmTier[2] = 4) AND ((lrBackReflection_W) < (450.00 - 20.00))) OR ((arrAlmTier[2] = 1) AND ((lrBackReflection_W) > (-2.00 + 20.00))) THEN
    arrAlmTier[2] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[2] > 0 THEN
    arrAlmOffDelay_ms[2] := 0.0;
    arrAlmOnDelay_ms[2] := arrAlmOnDelay_ms[2] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[2] >= 30.0 THEN
        arrAlmActive[2] := TRUE;
        IF NOT arrAlmLatched[2] THEN
            arrAlmLatched[2] := TRUE;
            arrAlmAcked[2] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[2] := 0.0;
    IF arrAlmActive[2] THEN
        arrAlmOffDelay_ms[2] := arrAlmOffDelay_ms[2] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[2] >= 150.0 THEN
            arrAlmActive[2] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 2) AND ((arrAlmTier[2] = 2) OR (arrAlmTier[2] = 3)) THEN
    arrAlmShelved[2] := TRUE;
    arrAlmShelveTimer_ms[2] := 0.0;
END_IF;
IF arrAlmShelved[2] THEN
    arrAlmShelveTimer_ms[2] := arrAlmShelveTimer_ms[2] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[2] >= 1800000.0) OR (arrAlmTier[2] = 1) OR (arrAlmTier[2] = 4) THEN
        arrAlmShelved[2] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[2] := TRUE;
    arrAlmEscalateTimer_ms[2] := 0.0;
    IF NOT arrAlmActive[2] THEN
        arrAlmLatched[2] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[2] = 4) OR (arrAlmTier[2] = 1) THEN
    arrAlmPriority[2] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[2] = 3) OR (arrAlmTier[2] = 2) THEN
    IF (NOT arrAlmAcked[2]) AND arrAlmActive[2] THEN
        arrAlmEscalateTimer_ms[2] := arrAlmEscalateTimer_ms[2] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[2] >= 15000.0 THEN
            arrAlmPriority[2] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[2] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[2] := 2;
    END_IF;
ELSE
    arrAlmPriority[2] := 4;
    arrAlmEscalateTimer_ms[2] := 0.0;
END_IF;
IF (arrAlmActive[2] OR arrAlmLatched[2]) AND (NOT arrAlmShelved[2]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[2] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[2] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 03: lrVotedMeltTemp_degC [deg C] --- *)
IF (lrVotedMeltTemp_degC) >= 1850.00 THEN
    arrAlmTier[3] := 4; (* HH Critical Trip *)
ELSIF (lrVotedMeltTemp_degC) <= 2.00 THEN
    arrAlmTier[3] := 1; (* LL Critical Trip *)
ELSIF ((lrVotedMeltTemp_degC) >= 1650.00) AND ((arrAlmTier[3] <> 4) OR ((lrVotedMeltTemp_degC) < (1850.00 - 25.00))) THEN
    arrAlmTier[3] := 3; (* H High Warning *)
ELSIF ((lrVotedMeltTemp_degC) <= 10.00) AND ((arrAlmTier[3] <> 1) OR ((lrVotedMeltTemp_degC) > (2.00 + 25.00))) THEN
    arrAlmTier[3] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[3] = 3) AND ((lrVotedMeltTemp_degC) < (1650.00 - 25.00))) OR ((arrAlmTier[3] = 2) AND ((lrVotedMeltTemp_degC) > (10.00 + 25.00))) OR ((arrAlmTier[3] = 4) AND ((lrVotedMeltTemp_degC) < (1850.00 - 25.00))) OR ((arrAlmTier[3] = 1) AND ((lrVotedMeltTemp_degC) > (2.00 + 25.00))) THEN
    arrAlmTier[3] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[3] > 0 THEN
    arrAlmOffDelay_ms[3] := 0.0;
    arrAlmOnDelay_ms[3] := arrAlmOnDelay_ms[3] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[3] >= 50.0 THEN
        arrAlmActive[3] := TRUE;
        IF NOT arrAlmLatched[3] THEN
            arrAlmLatched[3] := TRUE;
            arrAlmAcked[3] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[3] := 0.0;
    IF arrAlmActive[3] THEN
        arrAlmOffDelay_ms[3] := arrAlmOffDelay_ms[3] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[3] >= 200.0 THEN
            arrAlmActive[3] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 3) AND ((arrAlmTier[3] = 2) OR (arrAlmTier[3] = 3)) THEN
    arrAlmShelved[3] := TRUE;
    arrAlmShelveTimer_ms[3] := 0.0;
END_IF;
IF arrAlmShelved[3] THEN
    arrAlmShelveTimer_ms[3] := arrAlmShelveTimer_ms[3] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[3] >= 1800000.0) OR (arrAlmTier[3] = 1) OR (arrAlmTier[3] = 4) THEN
        arrAlmShelved[3] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[3] := TRUE;
    arrAlmEscalateTimer_ms[3] := 0.0;
    IF NOT arrAlmActive[3] THEN
        arrAlmLatched[3] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[3] = 4) OR (arrAlmTier[3] = 1) THEN
    arrAlmPriority[3] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[3] = 3) OR (arrAlmTier[3] = 2) THEN
    IF (NOT arrAlmAcked[3]) AND arrAlmActive[3] THEN
        arrAlmEscalateTimer_ms[3] := arrAlmEscalateTimer_ms[3] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[3] >= 15000.0 THEN
            arrAlmPriority[3] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[3] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[3] := 2;
    END_IF;
ELSE
    arrAlmPriority[3] := 4;
    arrAlmEscalateTimer_ms[3] := 0.0;
END_IF;
IF (arrAlmActive[3] OR arrAlmLatched[3]) AND (NOT arrAlmShelved[3]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[3] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[3] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 04: lrOctKeyholeDepth_um [um] --- *)
IF (lrOctKeyholeDepth_um) >= 2400.00 THEN
    arrAlmTier[4] := 4; (* HH Critical Trip *)
ELSIF (lrOctKeyholeDepth_um) <= -10.00 THEN
    arrAlmTier[4] := 1; (* LL Critical Trip *)
ELSIF ((lrOctKeyholeDepth_um) >= 2050.00) AND ((arrAlmTier[4] <> 4) OR ((lrOctKeyholeDepth_um) < (2400.00 - 40.00))) THEN
    arrAlmTier[4] := 3; (* H High Warning *)
ELSIF ((lrOctKeyholeDepth_um) <= -5.00) AND ((arrAlmTier[4] <> 1) OR ((lrOctKeyholeDepth_um) > (-10.00 + 40.00))) THEN
    arrAlmTier[4] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[4] = 3) AND ((lrOctKeyholeDepth_um) < (2050.00 - 40.00))) OR ((arrAlmTier[4] = 2) AND ((lrOctKeyholeDepth_um) > (-5.00 + 40.00))) OR ((arrAlmTier[4] = 4) AND ((lrOctKeyholeDepth_um) < (2400.00 - 40.00))) OR ((arrAlmTier[4] = 1) AND ((lrOctKeyholeDepth_um) > (-10.00 + 40.00))) THEN
    arrAlmTier[4] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[4] > 0 THEN
    arrAlmOffDelay_ms[4] := 0.0;
    arrAlmOnDelay_ms[4] := arrAlmOnDelay_ms[4] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[4] >= 60.0 THEN
        arrAlmActive[4] := TRUE;
        IF NOT arrAlmLatched[4] THEN
            arrAlmLatched[4] := TRUE;
            arrAlmAcked[4] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[4] := 0.0;
    IF arrAlmActive[4] THEN
        arrAlmOffDelay_ms[4] := arrAlmOffDelay_ms[4] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[4] >= 200.0 THEN
            arrAlmActive[4] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 4) AND ((arrAlmTier[4] = 2) OR (arrAlmTier[4] = 3)) THEN
    arrAlmShelved[4] := TRUE;
    arrAlmShelveTimer_ms[4] := 0.0;
END_IF;
IF arrAlmShelved[4] THEN
    arrAlmShelveTimer_ms[4] := arrAlmShelveTimer_ms[4] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[4] >= 1800000.0) OR (arrAlmTier[4] = 1) OR (arrAlmTier[4] = 4) THEN
        arrAlmShelved[4] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[4] := TRUE;
    arrAlmEscalateTimer_ms[4] := 0.0;
    IF NOT arrAlmActive[4] THEN
        arrAlmLatched[4] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[4] = 4) OR (arrAlmTier[4] = 1) THEN
    arrAlmPriority[4] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[4] = 3) OR (arrAlmTier[4] = 2) THEN
    IF (NOT arrAlmAcked[4]) AND arrAlmActive[4] THEN
        arrAlmEscalateTimer_ms[4] := arrAlmEscalateTimer_ms[4] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[4] >= 15000.0 THEN
            arrAlmPriority[4] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[4] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[4] := 2;
    END_IF;
ELSE
    arrAlmPriority[4] := 4;
    arrAlmEscalateTimer_ms[4] := 0.0;
END_IF;
IF (arrAlmActive[4] OR arrAlmLatched[4]) AND (NOT arrAlmShelved[4]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[4] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[4] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 05: lrGalvoFollowErr_um [um] --- *)
IF (lrGalvoFollowErr_um) >= 180.00 THEN
    arrAlmTier[5] := 4; (* HH Critical Trip *)
ELSIF (lrGalvoFollowErr_um) <= -180.00 THEN
    arrAlmTier[5] := 1; (* LL Critical Trip *)
ELSIF ((lrGalvoFollowErr_um) >= 90.00) AND ((arrAlmTier[5] <> 4) OR ((lrGalvoFollowErr_um) < (180.00 - 10.00))) THEN
    arrAlmTier[5] := 3; (* H High Warning *)
ELSIF ((lrGalvoFollowErr_um) <= -90.00) AND ((arrAlmTier[5] <> 1) OR ((lrGalvoFollowErr_um) > (-180.00 + 10.00))) THEN
    arrAlmTier[5] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[5] = 3) AND ((lrGalvoFollowErr_um) < (90.00 - 10.00))) OR ((arrAlmTier[5] = 2) AND ((lrGalvoFollowErr_um) > (-90.00 + 10.00))) OR ((arrAlmTier[5] = 4) AND ((lrGalvoFollowErr_um) < (180.00 - 10.00))) OR ((arrAlmTier[5] = 1) AND ((lrGalvoFollowErr_um) > (-180.00 + 10.00))) THEN
    arrAlmTier[5] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[5] > 0 THEN
    arrAlmOffDelay_ms[5] := 0.0;
    arrAlmOnDelay_ms[5] := arrAlmOnDelay_ms[5] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[5] >= 40.0 THEN
        arrAlmActive[5] := TRUE;
        IF NOT arrAlmLatched[5] THEN
            arrAlmLatched[5] := TRUE;
            arrAlmAcked[5] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[5] := 0.0;
    IF arrAlmActive[5] THEN
        arrAlmOffDelay_ms[5] := arrAlmOffDelay_ms[5] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[5] >= 150.0 THEN
            arrAlmActive[5] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 5) AND ((arrAlmTier[5] = 2) OR (arrAlmTier[5] = 3)) THEN
    arrAlmShelved[5] := TRUE;
    arrAlmShelveTimer_ms[5] := 0.0;
END_IF;
IF arrAlmShelved[5] THEN
    arrAlmShelveTimer_ms[5] := arrAlmShelveTimer_ms[5] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[5] >= 1800000.0) OR (arrAlmTier[5] = 1) OR (arrAlmTier[5] = 4) THEN
        arrAlmShelved[5] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[5] := TRUE;
    arrAlmEscalateTimer_ms[5] := 0.0;
    IF NOT arrAlmActive[5] THEN
        arrAlmLatched[5] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[5] = 4) OR (arrAlmTier[5] = 1) THEN
    arrAlmPriority[5] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[5] = 3) OR (arrAlmTier[5] = 2) THEN
    IF (NOT arrAlmAcked[5]) AND arrAlmActive[5] THEN
        arrAlmEscalateTimer_ms[5] := arrAlmEscalateTimer_ms[5] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[5] >= 15000.0 THEN
            arrAlmPriority[5] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[5] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[5] := 2;
    END_IF;
ELSE
    arrAlmPriority[5] := 4;
    arrAlmEscalateTimer_ms[5] := 0.0;
END_IF;
IF (arrAlmActive[5] OR arrAlmLatched[5]) AND (NOT arrAlmShelved[5]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[5] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[5] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 06: lrOpticCoverGlassTemp_degC [deg C] --- *)
IF (lrOpticCoverGlassTemp_degC) >= 68.00 THEN
    arrAlmTier[6] := 4; (* HH Critical Trip *)
ELSIF (lrOpticCoverGlassTemp_degC) <= 8.00 THEN
    arrAlmTier[6] := 1; (* LL Critical Trip *)
ELSIF ((lrOpticCoverGlassTemp_degC) >= 52.00) AND ((arrAlmTier[6] <> 4) OR ((lrOpticCoverGlassTemp_degC) < (68.00 - 2.00))) THEN
    arrAlmTier[6] := 3; (* H High Warning *)
ELSIF ((lrOpticCoverGlassTemp_degC) <= 12.00) AND ((arrAlmTier[6] <> 1) OR ((lrOpticCoverGlassTemp_degC) > (8.00 + 2.00))) THEN
    arrAlmTier[6] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[6] = 3) AND ((lrOpticCoverGlassTemp_degC) < (52.00 - 2.00))) OR ((arrAlmTier[6] = 2) AND ((lrOpticCoverGlassTemp_degC) > (12.00 + 2.00))) OR ((arrAlmTier[6] = 4) AND ((lrOpticCoverGlassTemp_degC) < (68.00 - 2.00))) OR ((arrAlmTier[6] = 1) AND ((lrOpticCoverGlassTemp_degC) > (8.00 + 2.00))) THEN
    arrAlmTier[6] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[6] > 0 THEN
    arrAlmOffDelay_ms[6] := 0.0;
    arrAlmOnDelay_ms[6] := arrAlmOnDelay_ms[6] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[6] >= 250.0 THEN
        arrAlmActive[6] := TRUE;
        IF NOT arrAlmLatched[6] THEN
            arrAlmLatched[6] := TRUE;
            arrAlmAcked[6] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[6] := 0.0;
    IF arrAlmActive[6] THEN
        arrAlmOffDelay_ms[6] := arrAlmOffDelay_ms[6] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[6] >= 500.0 THEN
            arrAlmActive[6] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 6) AND ((arrAlmTier[6] = 2) OR (arrAlmTier[6] = 3)) THEN
    arrAlmShelved[6] := TRUE;
    arrAlmShelveTimer_ms[6] := 0.0;
END_IF;
IF arrAlmShelved[6] THEN
    arrAlmShelveTimer_ms[6] := arrAlmShelveTimer_ms[6] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[6] >= 1800000.0) OR (arrAlmTier[6] = 1) OR (arrAlmTier[6] = 4) THEN
        arrAlmShelved[6] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[6] := TRUE;
    arrAlmEscalateTimer_ms[6] := 0.0;
    IF NOT arrAlmActive[6] THEN
        arrAlmLatched[6] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[6] = 4) OR (arrAlmTier[6] = 1) THEN
    arrAlmPriority[6] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[6] = 3) OR (arrAlmTier[6] = 2) THEN
    IF (NOT arrAlmAcked[6]) AND arrAlmActive[6] THEN
        arrAlmEscalateTimer_ms[6] := arrAlmEscalateTimer_ms[6] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[6] >= 15000.0 THEN
            arrAlmPriority[6] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[6] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[6] := 2;
    END_IF;
ELSE
    arrAlmPriority[6] := 4;
    arrAlmEscalateTimer_ms[6] := 0.0;
END_IF;
IF (arrAlmActive[6] OR arrAlmLatched[6]) AND (NOT arrAlmShelved[6]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[6] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[6] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 07: lrLaserChillerTemp_degC [deg C] --- *)
IF (lrLaserChillerTemp_degC) >= 29.00 THEN
    arrAlmTier[7] := 4; (* HH Critical Trip *)
ELSIF (lrLaserChillerTemp_degC) <= 12.00 THEN
    arrAlmTier[7] := 1; (* LL Critical Trip *)
ELSIF ((lrLaserChillerTemp_degC) >= 25.00) AND ((arrAlmTier[7] <> 4) OR ((lrLaserChillerTemp_degC) < (29.00 - 1.00))) THEN
    arrAlmTier[7] := 3; (* H High Warning *)
ELSIF ((lrLaserChillerTemp_degC) <= 16.00) AND ((arrAlmTier[7] <> 1) OR ((lrLaserChillerTemp_degC) > (12.00 + 1.00))) THEN
    arrAlmTier[7] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[7] = 3) AND ((lrLaserChillerTemp_degC) < (25.00 - 1.00))) OR ((arrAlmTier[7] = 2) AND ((lrLaserChillerTemp_degC) > (16.00 + 1.00))) OR ((arrAlmTier[7] = 4) AND ((lrLaserChillerTemp_degC) < (29.00 - 1.00))) OR ((arrAlmTier[7] = 1) AND ((lrLaserChillerTemp_degC) > (12.00 + 1.00))) THEN
    arrAlmTier[7] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[7] > 0 THEN
    arrAlmOffDelay_ms[7] := 0.0;
    arrAlmOnDelay_ms[7] := arrAlmOnDelay_ms[7] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[7] >= 300.0 THEN
        arrAlmActive[7] := TRUE;
        IF NOT arrAlmLatched[7] THEN
            arrAlmLatched[7] := TRUE;
            arrAlmAcked[7] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[7] := 0.0;
    IF arrAlmActive[7] THEN
        arrAlmOffDelay_ms[7] := arrAlmOffDelay_ms[7] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[7] >= 500.0 THEN
            arrAlmActive[7] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 7) AND ((arrAlmTier[7] = 2) OR (arrAlmTier[7] = 3)) THEN
    arrAlmShelved[7] := TRUE;
    arrAlmShelveTimer_ms[7] := 0.0;
END_IF;
IF arrAlmShelved[7] THEN
    arrAlmShelveTimer_ms[7] := arrAlmShelveTimer_ms[7] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[7] >= 1800000.0) OR (arrAlmTier[7] = 1) OR (arrAlmTier[7] = 4) THEN
        arrAlmShelved[7] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[7] := TRUE;
    arrAlmEscalateTimer_ms[7] := 0.0;
    IF NOT arrAlmActive[7] THEN
        arrAlmLatched[7] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[7] = 4) OR (arrAlmTier[7] = 1) THEN
    arrAlmPriority[7] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[7] = 3) OR (arrAlmTier[7] = 2) THEN
    IF (NOT arrAlmAcked[7]) AND arrAlmActive[7] THEN
        arrAlmEscalateTimer_ms[7] := arrAlmEscalateTimer_ms[7] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[7] >= 15000.0 THEN
            arrAlmPriority[7] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[7] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[7] := 2;
    END_IF;
ELSE
    arrAlmPriority[7] := 4;
    arrAlmEscalateTimer_ms[7] := 0.0;
END_IF;
IF (arrAlmActive[7] OR arrAlmLatched[7]) AND (NOT arrAlmShelved[7]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[7] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[7] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 08: lrLaserChillerFlow_Lpm [L/min] --- *)
IF (lrLaserChillerFlow_Lpm) >= 45.00 THEN
    arrAlmTier[8] := 4; (* HH Critical Trip *)
ELSIF (lrLaserChillerFlow_Lpm) <= 15.00 THEN
    arrAlmTier[8] := 1; (* LL Critical Trip *)
ELSIF ((lrLaserChillerFlow_Lpm) >= 38.00) AND ((arrAlmTier[8] <> 4) OR ((lrLaserChillerFlow_Lpm) < (45.00 - 1.20))) THEN
    arrAlmTier[8] := 3; (* H High Warning *)
ELSIF ((lrLaserChillerFlow_Lpm) <= 20.00) AND ((arrAlmTier[8] <> 1) OR ((lrLaserChillerFlow_Lpm) > (15.00 + 1.20))) THEN
    arrAlmTier[8] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[8] = 3) AND ((lrLaserChillerFlow_Lpm) < (38.00 - 1.20))) OR ((arrAlmTier[8] = 2) AND ((lrLaserChillerFlow_Lpm) > (20.00 + 1.20))) OR ((arrAlmTier[8] = 4) AND ((lrLaserChillerFlow_Lpm) < (45.00 - 1.20))) OR ((arrAlmTier[8] = 1) AND ((lrLaserChillerFlow_Lpm) > (15.00 + 1.20))) THEN
    arrAlmTier[8] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[8] > 0 THEN
    arrAlmOffDelay_ms[8] := 0.0;
    arrAlmOnDelay_ms[8] := arrAlmOnDelay_ms[8] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[8] >= 150.0 THEN
        arrAlmActive[8] := TRUE;
        IF NOT arrAlmLatched[8] THEN
            arrAlmLatched[8] := TRUE;
            arrAlmAcked[8] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[8] := 0.0;
    IF arrAlmActive[8] THEN
        arrAlmOffDelay_ms[8] := arrAlmOffDelay_ms[8] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[8] >= 300.0 THEN
            arrAlmActive[8] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 8) AND ((arrAlmTier[8] = 2) OR (arrAlmTier[8] = 3)) THEN
    arrAlmShelved[8] := TRUE;
    arrAlmShelveTimer_ms[8] := 0.0;
END_IF;
IF arrAlmShelved[8] THEN
    arrAlmShelveTimer_ms[8] := arrAlmShelveTimer_ms[8] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[8] >= 1800000.0) OR (arrAlmTier[8] = 1) OR (arrAlmTier[8] = 4) THEN
        arrAlmShelved[8] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[8] := TRUE;
    arrAlmEscalateTimer_ms[8] := 0.0;
    IF NOT arrAlmActive[8] THEN
        arrAlmLatched[8] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[8] = 4) OR (arrAlmTier[8] = 1) THEN
    arrAlmPriority[8] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[8] = 3) OR (arrAlmTier[8] = 2) THEN
    IF (NOT arrAlmAcked[8]) AND arrAlmActive[8] THEN
        arrAlmEscalateTimer_ms[8] := arrAlmEscalateTimer_ms[8] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[8] >= 15000.0 THEN
            arrAlmPriority[8] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[8] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[8] := 2;
    END_IF;
ELSE
    arrAlmPriority[8] := 4;
    arrAlmEscalateTimer_ms[8] := 0.0;
END_IF;
IF (arrAlmActive[8] OR arrAlmLatched[8]) AND (NOT arrAlmShelved[8]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[8] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[8] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 09: lrArgonGasPress_bar [bar] --- *)
IF (lrArgonGasPress_bar) >= 8.50 THEN
    arrAlmTier[9] := 4; (* HH Critical Trip *)
ELSIF (lrArgonGasPress_bar) <= 1.80 THEN
    arrAlmTier[9] := 1; (* LL Critical Trip *)
ELSIF ((lrArgonGasPress_bar) >= 7.20) AND ((arrAlmTier[9] <> 4) OR ((lrArgonGasPress_bar) < (8.50 - 0.25))) THEN
    arrAlmTier[9] := 3; (* H High Warning *)
ELSIF ((lrArgonGasPress_bar) <= 2.80) AND ((arrAlmTier[9] <> 1) OR ((lrArgonGasPress_bar) > (1.80 + 0.25))) THEN
    arrAlmTier[9] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[9] = 3) AND ((lrArgonGasPress_bar) < (7.20 - 0.25))) OR ((arrAlmTier[9] = 2) AND ((lrArgonGasPress_bar) > (2.80 + 0.25))) OR ((arrAlmTier[9] = 4) AND ((lrArgonGasPress_bar) < (8.50 - 0.25))) OR ((arrAlmTier[9] = 1) AND ((lrArgonGasPress_bar) > (1.80 + 0.25))) THEN
    arrAlmTier[9] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[9] > 0 THEN
    arrAlmOffDelay_ms[9] := 0.0;
    arrAlmOnDelay_ms[9] := arrAlmOnDelay_ms[9] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[9] >= 120.0 THEN
        arrAlmActive[9] := TRUE;
        IF NOT arrAlmLatched[9] THEN
            arrAlmLatched[9] := TRUE;
            arrAlmAcked[9] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[9] := 0.0;
    IF arrAlmActive[9] THEN
        arrAlmOffDelay_ms[9] := arrAlmOffDelay_ms[9] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[9] >= 250.0 THEN
            arrAlmActive[9] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 9) AND ((arrAlmTier[9] = 2) OR (arrAlmTier[9] = 3)) THEN
    arrAlmShelved[9] := TRUE;
    arrAlmShelveTimer_ms[9] := 0.0;
END_IF;
IF arrAlmShelved[9] THEN
    arrAlmShelveTimer_ms[9] := arrAlmShelveTimer_ms[9] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[9] >= 1800000.0) OR (arrAlmTier[9] = 1) OR (arrAlmTier[9] = 4) THEN
        arrAlmShelved[9] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[9] := TRUE;
    arrAlmEscalateTimer_ms[9] := 0.0;
    IF NOT arrAlmActive[9] THEN
        arrAlmLatched[9] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[9] = 4) OR (arrAlmTier[9] = 1) THEN
    arrAlmPriority[9] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[9] = 3) OR (arrAlmTier[9] = 2) THEN
    IF (NOT arrAlmAcked[9]) AND arrAlmActive[9] THEN
        arrAlmEscalateTimer_ms[9] := arrAlmEscalateTimer_ms[9] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[9] >= 15000.0 THEN
            arrAlmPriority[9] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[9] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[9] := 2;
    END_IF;
ELSE
    arrAlmPriority[9] := 4;
    arrAlmEscalateTimer_ms[9] := 0.0;
END_IF;
IF (arrAlmActive[9] OR arrAlmLatched[9]) AND (NOT arrAlmShelved[9]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[9] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[9] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 10: lrArgonGasFlow_Lpm [L/min] --- *)
IF (lrArgonGasFlow_Lpm) >= 35.00 THEN
    arrAlmTier[10] := 4; (* HH Critical Trip *)
ELSIF (lrArgonGasFlow_Lpm) <= 4.00 THEN
    arrAlmTier[10] := 1; (* LL Critical Trip *)
ELSIF ((lrArgonGasFlow_Lpm) >= 28.00) AND ((arrAlmTier[10] <> 4) OR ((lrArgonGasFlow_Lpm) < (35.00 - 1.00))) THEN
    arrAlmTier[10] := 3; (* H High Warning *)
ELSIF ((lrArgonGasFlow_Lpm) <= 10.00) AND ((arrAlmTier[10] <> 1) OR ((lrArgonGasFlow_Lpm) > (4.00 + 1.00))) THEN
    arrAlmTier[10] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[10] = 3) AND ((lrArgonGasFlow_Lpm) < (28.00 - 1.00))) OR ((arrAlmTier[10] = 2) AND ((lrArgonGasFlow_Lpm) > (10.00 + 1.00))) OR ((arrAlmTier[10] = 4) AND ((lrArgonGasFlow_Lpm) < (35.00 - 1.00))) OR ((arrAlmTier[10] = 1) AND ((lrArgonGasFlow_Lpm) > (4.00 + 1.00))) THEN
    arrAlmTier[10] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[10] > 0 THEN
    arrAlmOffDelay_ms[10] := 0.0;
    arrAlmOnDelay_ms[10] := arrAlmOnDelay_ms[10] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[10] >= 120.0 THEN
        arrAlmActive[10] := TRUE;
        IF NOT arrAlmLatched[10] THEN
            arrAlmLatched[10] := TRUE;
            arrAlmAcked[10] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[10] := 0.0;
    IF arrAlmActive[10] THEN
        arrAlmOffDelay_ms[10] := arrAlmOffDelay_ms[10] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[10] >= 250.0 THEN
            arrAlmActive[10] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 10) AND ((arrAlmTier[10] = 2) OR (arrAlmTier[10] = 3)) THEN
    arrAlmShelved[10] := TRUE;
    arrAlmShelveTimer_ms[10] := 0.0;
END_IF;
IF arrAlmShelved[10] THEN
    arrAlmShelveTimer_ms[10] := arrAlmShelveTimer_ms[10] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[10] >= 1800000.0) OR (arrAlmTier[10] = 1) OR (arrAlmTier[10] = 4) THEN
        arrAlmShelved[10] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[10] := TRUE;
    arrAlmEscalateTimer_ms[10] := 0.0;
    IF NOT arrAlmActive[10] THEN
        arrAlmLatched[10] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[10] = 4) OR (arrAlmTier[10] = 1) THEN
    arrAlmPriority[10] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[10] = 3) OR (arrAlmTier[10] = 2) THEN
    IF (NOT arrAlmAcked[10]) AND arrAlmActive[10] THEN
        arrAlmEscalateTimer_ms[10] := arrAlmEscalateTimer_ms[10] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[10] >= 15000.0 THEN
            arrAlmPriority[10] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[10] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[10] := 2;
    END_IF;
ELSE
    arrAlmPriority[10] := 4;
    arrAlmEscalateTimer_ms[10] := 0.0;
END_IF;
IF (arrAlmActive[10] OR arrAlmLatched[10]) AND (NOT arrAlmShelved[10]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[10] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[10] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 11: lrCrossJetPress_bar [bar] --- *)
IF (lrCrossJetPress_bar) >= 8.50 THEN
    arrAlmTier[11] := 4; (* HH Critical Trip *)
ELSIF (lrCrossJetPress_bar) <= 2.80 THEN
    arrAlmTier[11] := 1; (* LL Critical Trip *)
ELSIF ((lrCrossJetPress_bar) >= 7.50) AND ((arrAlmTier[11] <> 4) OR ((lrCrossJetPress_bar) < (8.50 - 0.20))) THEN
    arrAlmTier[11] := 3; (* H High Warning *)
ELSIF ((lrCrossJetPress_bar) <= 4.00) AND ((arrAlmTier[11] <> 1) OR ((lrCrossJetPress_bar) > (2.80 + 0.20))) THEN
    arrAlmTier[11] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[11] = 3) AND ((lrCrossJetPress_bar) < (7.50 - 0.20))) OR ((arrAlmTier[11] = 2) AND ((lrCrossJetPress_bar) > (4.00 + 0.20))) OR ((arrAlmTier[11] = 4) AND ((lrCrossJetPress_bar) < (8.50 - 0.20))) OR ((arrAlmTier[11] = 1) AND ((lrCrossJetPress_bar) > (2.80 + 0.20))) THEN
    arrAlmTier[11] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[11] > 0 THEN
    arrAlmOffDelay_ms[11] := 0.0;
    arrAlmOnDelay_ms[11] := arrAlmOnDelay_ms[11] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[11] >= 100.0 THEN
        arrAlmActive[11] := TRUE;
        IF NOT arrAlmLatched[11] THEN
            arrAlmLatched[11] := TRUE;
            arrAlmAcked[11] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[11] := 0.0;
    IF arrAlmActive[11] THEN
        arrAlmOffDelay_ms[11] := arrAlmOffDelay_ms[11] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[11] >= 250.0 THEN
            arrAlmActive[11] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 11) AND ((arrAlmTier[11] = 2) OR (arrAlmTier[11] = 3)) THEN
    arrAlmShelved[11] := TRUE;
    arrAlmShelveTimer_ms[11] := 0.0;
END_IF;
IF arrAlmShelved[11] THEN
    arrAlmShelveTimer_ms[11] := arrAlmShelveTimer_ms[11] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[11] >= 1800000.0) OR (arrAlmTier[11] = 1) OR (arrAlmTier[11] = 4) THEN
        arrAlmShelved[11] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[11] := TRUE;
    arrAlmEscalateTimer_ms[11] := 0.0;
    IF NOT arrAlmActive[11] THEN
        arrAlmLatched[11] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[11] = 4) OR (arrAlmTier[11] = 1) THEN
    arrAlmPriority[11] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[11] = 3) OR (arrAlmTier[11] = 2) THEN
    IF (NOT arrAlmAcked[11]) AND arrAlmActive[11] THEN
        arrAlmEscalateTimer_ms[11] := arrAlmEscalateTimer_ms[11] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[11] >= 15000.0 THEN
            arrAlmPriority[11] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[11] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[11] := 2;
    END_IF;
ELSE
    arrAlmPriority[11] := 4;
    arrAlmEscalateTimer_ms[11] := 0.0;
END_IF;
IF (arrAlmActive[11] OR arrAlmLatched[11]) AND (NOT arrAlmShelved[11]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[11] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[11] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 12: lrBusbarSeamTemp_degC [deg C] --- *)
IF (lrBusbarSeamTemp_degC) >= 140.00 THEN
    arrAlmTier[12] := 4; (* HH Critical Trip *)
ELSIF (lrBusbarSeamTemp_degC) <= 5.00 THEN
    arrAlmTier[12] := 1; (* LL Critical Trip *)
ELSIF ((lrBusbarSeamTemp_degC) >= 95.00) AND ((arrAlmTier[12] <> 4) OR ((lrBusbarSeamTemp_degC) < (140.00 - 3.00))) THEN
    arrAlmTier[12] := 3; (* H High Warning *)
ELSIF ((lrBusbarSeamTemp_degC) <= 10.00) AND ((arrAlmTier[12] <> 1) OR ((lrBusbarSeamTemp_degC) > (5.00 + 3.00))) THEN
    arrAlmTier[12] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[12] = 3) AND ((lrBusbarSeamTemp_degC) < (95.00 - 3.00))) OR ((arrAlmTier[12] = 2) AND ((lrBusbarSeamTemp_degC) > (10.00 + 3.00))) OR ((arrAlmTier[12] = 4) AND ((lrBusbarSeamTemp_degC) < (140.00 - 3.00))) OR ((arrAlmTier[12] = 1) AND ((lrBusbarSeamTemp_degC) > (5.00 + 3.00))) THEN
    arrAlmTier[12] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[12] > 0 THEN
    arrAlmOffDelay_ms[12] := 0.0;
    arrAlmOnDelay_ms[12] := arrAlmOnDelay_ms[12] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[12] >= 200.0 THEN
        arrAlmActive[12] := TRUE;
        IF NOT arrAlmLatched[12] THEN
            arrAlmLatched[12] := TRUE;
            arrAlmAcked[12] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[12] := 0.0;
    IF arrAlmActive[12] THEN
        arrAlmOffDelay_ms[12] := arrAlmOffDelay_ms[12] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[12] >= 400.0 THEN
            arrAlmActive[12] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 12) AND ((arrAlmTier[12] = 2) OR (arrAlmTier[12] = 3)) THEN
    arrAlmShelved[12] := TRUE;
    arrAlmShelveTimer_ms[12] := 0.0;
END_IF;
IF arrAlmShelved[12] THEN
    arrAlmShelveTimer_ms[12] := arrAlmShelveTimer_ms[12] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[12] >= 1800000.0) OR (arrAlmTier[12] = 1) OR (arrAlmTier[12] = 4) THEN
        arrAlmShelved[12] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[12] := TRUE;
    arrAlmEscalateTimer_ms[12] := 0.0;
    IF NOT arrAlmActive[12] THEN
        arrAlmLatched[12] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[12] = 4) OR (arrAlmTier[12] = 1) THEN
    arrAlmPriority[12] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[12] = 3) OR (arrAlmTier[12] = 2) THEN
    IF (NOT arrAlmAcked[12]) AND arrAlmActive[12] THEN
        arrAlmEscalateTimer_ms[12] := arrAlmEscalateTimer_ms[12] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[12] >= 15000.0 THEN
            arrAlmPriority[12] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[12] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[12] := 2;
    END_IF;
ELSE
    arrAlmPriority[12] := 4;
    arrAlmEscalateTimer_ms[12] := 0.0;
END_IF;
IF (arrAlmActive[12] OR arrAlmLatched[12]) AND (NOT arrAlmShelved[12]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[12] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[12] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 13: lrVotedPressA_bar [bar] --- *)
IF (lrVotedPressA_bar) >= 115.00 THEN
    arrAlmTier[13] := 4; (* HH Critical Trip *)
ELSIF (lrVotedPressA_bar) <= -0.20 THEN
    arrAlmTier[13] := 1; (* LL Critical Trip *)
ELSIF ((lrVotedPressA_bar) >= 92.00) AND ((arrAlmTier[13] <> 4) OR ((lrVotedPressA_bar) < (115.00 - 2.50))) THEN
    arrAlmTier[13] := 3; (* H High Warning *)
ELSIF ((lrVotedPressA_bar) <= 1.00) AND ((arrAlmTier[13] <> 1) OR ((lrVotedPressA_bar) > (-0.20 + 2.50))) THEN
    arrAlmTier[13] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[13] = 3) AND ((lrVotedPressA_bar) < (92.00 - 2.50))) OR ((arrAlmTier[13] = 2) AND ((lrVotedPressA_bar) > (1.00 + 2.50))) OR ((arrAlmTier[13] = 4) AND ((lrVotedPressA_bar) < (115.00 - 2.50))) OR ((arrAlmTier[13] = 1) AND ((lrVotedPressA_bar) > (-0.20 + 2.50))) THEN
    arrAlmTier[13] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[13] > 0 THEN
    arrAlmOffDelay_ms[13] := 0.0;
    arrAlmOnDelay_ms[13] := arrAlmOnDelay_ms[13] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[13] >= 80.0 THEN
        arrAlmActive[13] := TRUE;
        IF NOT arrAlmLatched[13] THEN
            arrAlmLatched[13] := TRUE;
            arrAlmAcked[13] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[13] := 0.0;
    IF arrAlmActive[13] THEN
        arrAlmOffDelay_ms[13] := arrAlmOffDelay_ms[13] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[13] >= 200.0 THEN
            arrAlmActive[13] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 13) AND ((arrAlmTier[13] = 2) OR (arrAlmTier[13] = 3)) THEN
    arrAlmShelved[13] := TRUE;
    arrAlmShelveTimer_ms[13] := 0.0;
END_IF;
IF arrAlmShelved[13] THEN
    arrAlmShelveTimer_ms[13] := arrAlmShelveTimer_ms[13] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[13] >= 1800000.0) OR (arrAlmTier[13] = 1) OR (arrAlmTier[13] = 4) THEN
        arrAlmShelved[13] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[13] := TRUE;
    arrAlmEscalateTimer_ms[13] := 0.0;
    IF NOT arrAlmActive[13] THEN
        arrAlmLatched[13] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[13] = 4) OR (arrAlmTier[13] = 1) THEN
    arrAlmPriority[13] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[13] = 3) OR (arrAlmTier[13] = 2) THEN
    IF (NOT arrAlmAcked[13]) AND arrAlmActive[13] THEN
        arrAlmEscalateTimer_ms[13] := arrAlmEscalateTimer_ms[13] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[13] >= 15000.0 THEN
            arrAlmPriority[13] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[13] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[13] := 2;
    END_IF;
ELSE
    arrAlmPriority[13] := 4;
    arrAlmEscalateTimer_ms[13] := 0.0;
END_IF;
IF (arrAlmActive[13] OR arrAlmLatched[13]) AND (NOT arrAlmShelved[13]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[13] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[13] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 14: lrVotedPressB_bar [bar] --- *)
IF (lrVotedPressB_bar) >= 115.00 THEN
    arrAlmTier[14] := 4; (* HH Critical Trip *)
ELSIF (lrVotedPressB_bar) <= -0.20 THEN
    arrAlmTier[14] := 1; (* LL Critical Trip *)
ELSIF ((lrVotedPressB_bar) >= 92.00) AND ((arrAlmTier[14] <> 4) OR ((lrVotedPressB_bar) < (115.00 - 2.50))) THEN
    arrAlmTier[14] := 3; (* H High Warning *)
ELSIF ((lrVotedPressB_bar) <= 1.00) AND ((arrAlmTier[14] <> 1) OR ((lrVotedPressB_bar) > (-0.20 + 2.50))) THEN
    arrAlmTier[14] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[14] = 3) AND ((lrVotedPressB_bar) < (92.00 - 2.50))) OR ((arrAlmTier[14] = 2) AND ((lrVotedPressB_bar) > (1.00 + 2.50))) OR ((arrAlmTier[14] = 4) AND ((lrVotedPressB_bar) < (115.00 - 2.50))) OR ((arrAlmTier[14] = 1) AND ((lrVotedPressB_bar) > (-0.20 + 2.50))) THEN
    arrAlmTier[14] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[14] > 0 THEN
    arrAlmOffDelay_ms[14] := 0.0;
    arrAlmOnDelay_ms[14] := arrAlmOnDelay_ms[14] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[14] >= 80.0 THEN
        arrAlmActive[14] := TRUE;
        IF NOT arrAlmLatched[14] THEN
            arrAlmLatched[14] := TRUE;
            arrAlmAcked[14] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[14] := 0.0;
    IF arrAlmActive[14] THEN
        arrAlmOffDelay_ms[14] := arrAlmOffDelay_ms[14] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[14] >= 200.0 THEN
            arrAlmActive[14] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 14) AND ((arrAlmTier[14] = 2) OR (arrAlmTier[14] = 3)) THEN
    arrAlmShelved[14] := TRUE;
    arrAlmShelveTimer_ms[14] := 0.0;
END_IF;
IF arrAlmShelved[14] THEN
    arrAlmShelveTimer_ms[14] := arrAlmShelveTimer_ms[14] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[14] >= 1800000.0) OR (arrAlmTier[14] = 1) OR (arrAlmTier[14] = 4) THEN
        arrAlmShelved[14] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[14] := TRUE;
    arrAlmEscalateTimer_ms[14] := 0.0;
    IF NOT arrAlmActive[14] THEN
        arrAlmLatched[14] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[14] = 4) OR (arrAlmTier[14] = 1) THEN
    arrAlmPriority[14] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[14] = 3) OR (arrAlmTier[14] = 2) THEN
    IF (NOT arrAlmAcked[14]) AND arrAlmActive[14] THEN
        arrAlmEscalateTimer_ms[14] := arrAlmEscalateTimer_ms[14] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[14] >= 15000.0 THEN
            arrAlmPriority[14] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[14] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[14] := 2;
    END_IF;
ELSE
    arrAlmPriority[14] := 4;
    arrAlmEscalateTimer_ms[14] := 0.0;
END_IF;
IF (arrAlmActive[14] OR arrAlmLatched[14]) AND (NOT arrAlmShelved[14]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[14] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[14] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 15: ABS(lrVotedPressA_bar - lrVotedPressB_bar) [bar] --- *)
IF (ABS(lrVotedPressA_bar - lrVotedPressB_bar)) >= 18.00 THEN
    arrAlmTier[15] := 4; (* HH Critical Trip *)
ELSIF (ABS(lrVotedPressA_bar - lrVotedPressB_bar)) <= -2.00 THEN
    arrAlmTier[15] := 1; (* LL Critical Trip *)
ELSIF ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) >= 10.00) AND ((arrAlmTier[15] <> 4) OR ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) < (18.00 - 1.00))) THEN
    arrAlmTier[15] := 3; (* H High Warning *)
ELSIF ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) <= -1.00) AND ((arrAlmTier[15] <> 1) OR ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) > (-2.00 + 1.00))) THEN
    arrAlmTier[15] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[15] = 3) AND ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) < (10.00 - 1.00))) OR ((arrAlmTier[15] = 2) AND ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) > (-1.00 + 1.00))) OR ((arrAlmTier[15] = 4) AND ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) < (18.00 - 1.00))) OR ((arrAlmTier[15] = 1) AND ((ABS(lrVotedPressA_bar - lrVotedPressB_bar)) > (-2.00 + 1.00))) THEN
    arrAlmTier[15] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[15] > 0 THEN
    arrAlmOffDelay_ms[15] := 0.0;
    arrAlmOnDelay_ms[15] := arrAlmOnDelay_ms[15] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[15] >= 120.0 THEN
        arrAlmActive[15] := TRUE;
        IF NOT arrAlmLatched[15] THEN
            arrAlmLatched[15] := TRUE;
            arrAlmAcked[15] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[15] := 0.0;
    IF arrAlmActive[15] THEN
        arrAlmOffDelay_ms[15] := arrAlmOffDelay_ms[15] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[15] >= 250.0 THEN
            arrAlmActive[15] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 15) AND ((arrAlmTier[15] = 2) OR (arrAlmTier[15] = 3)) THEN
    arrAlmShelved[15] := TRUE;
    arrAlmShelveTimer_ms[15] := 0.0;
END_IF;
IF arrAlmShelved[15] THEN
    arrAlmShelveTimer_ms[15] := arrAlmShelveTimer_ms[15] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[15] >= 1800000.0) OR (arrAlmTier[15] = 1) OR (arrAlmTier[15] = 4) THEN
        arrAlmShelved[15] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[15] := TRUE;
    arrAlmEscalateTimer_ms[15] := 0.0;
    IF NOT arrAlmActive[15] THEN
        arrAlmLatched[15] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[15] = 4) OR (arrAlmTier[15] = 1) THEN
    arrAlmPriority[15] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[15] = 3) OR (arrAlmTier[15] = 2) THEN
    IF (NOT arrAlmAcked[15]) AND arrAlmActive[15] THEN
        arrAlmEscalateTimer_ms[15] := arrAlmEscalateTimer_ms[15] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[15] >= 15000.0 THEN
            arrAlmPriority[15] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[15] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[15] := 2;
    END_IF;
ELSE
    arrAlmPriority[15] := 4;
    arrAlmEscalateTimer_ms[15] := 0.0;
END_IF;
IF (arrAlmActive[15] OR arrAlmLatched[15]) AND (NOT arrAlmShelved[15]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[15] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[15] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 16: lrMixRatioError_pct [%] --- *)
IF (lrMixRatioError_pct) >= 6.50 THEN
    arrAlmTier[16] := 4; (* HH Critical Trip *)
ELSIF (lrMixRatioError_pct) <= -6.50 THEN
    arrAlmTier[16] := 1; (* LL Critical Trip *)
ELSIF ((lrMixRatioError_pct) >= 3.50) AND ((arrAlmTier[16] <> 4) OR ((lrMixRatioError_pct) < (6.50 - 0.40))) THEN
    arrAlmTier[16] := 3; (* H High Warning *)
ELSIF ((lrMixRatioError_pct) <= -3.50) AND ((arrAlmTier[16] <> 1) OR ((lrMixRatioError_pct) > (-6.50 + 0.40))) THEN
    arrAlmTier[16] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[16] = 3) AND ((lrMixRatioError_pct) < (3.50 - 0.40))) OR ((arrAlmTier[16] = 2) AND ((lrMixRatioError_pct) > (-3.50 + 0.40))) OR ((arrAlmTier[16] = 4) AND ((lrMixRatioError_pct) < (6.50 - 0.40))) OR ((arrAlmTier[16] = 1) AND ((lrMixRatioError_pct) > (-6.50 + 0.40))) THEN
    arrAlmTier[16] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[16] > 0 THEN
    arrAlmOffDelay_ms[16] := 0.0;
    arrAlmOnDelay_ms[16] := arrAlmOnDelay_ms[16] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[16] >= 150.0 THEN
        arrAlmActive[16] := TRUE;
        IF NOT arrAlmLatched[16] THEN
            arrAlmLatched[16] := TRUE;
            arrAlmAcked[16] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[16] := 0.0;
    IF arrAlmActive[16] THEN
        arrAlmOffDelay_ms[16] := arrAlmOffDelay_ms[16] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[16] >= 300.0 THEN
            arrAlmActive[16] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 16) AND ((arrAlmTier[16] = 2) OR (arrAlmTier[16] = 3)) THEN
    arrAlmShelved[16] := TRUE;
    arrAlmShelveTimer_ms[16] := 0.0;
END_IF;
IF arrAlmShelved[16] THEN
    arrAlmShelveTimer_ms[16] := arrAlmShelveTimer_ms[16] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[16] >= 1800000.0) OR (arrAlmTier[16] = 1) OR (arrAlmTier[16] = 4) THEN
        arrAlmShelved[16] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[16] := TRUE;
    arrAlmEscalateTimer_ms[16] := 0.0;
    IF NOT arrAlmActive[16] THEN
        arrAlmLatched[16] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[16] = 4) OR (arrAlmTier[16] = 1) THEN
    arrAlmPriority[16] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[16] = 3) OR (arrAlmTier[16] = 2) THEN
    IF (NOT arrAlmAcked[16]) AND arrAlmActive[16] THEN
        arrAlmEscalateTimer_ms[16] := arrAlmEscalateTimer_ms[16] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[16] >= 15000.0 THEN
            arrAlmPriority[16] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[16] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[16] := 2;
    END_IF;
ELSE
    arrAlmPriority[16] := 4;
    arrAlmEscalateTimer_ms[16] := 0.0;
END_IF;
IF (arrAlmActive[16] OR arrAlmLatched[16]) AND (NOT arrAlmShelved[16]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[16] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[16] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 17: lrPasteMixerTemp_degC [deg C] --- *)
IF (lrPasteMixerTemp_degC) >= 52.00 THEN
    arrAlmTier[17] := 4; (* HH Critical Trip *)
ELSIF (lrPasteMixerTemp_degC) <= 18.00 THEN
    arrAlmTier[17] := 1; (* LL Critical Trip *)
ELSIF ((lrPasteMixerTemp_degC) >= 44.00) AND ((arrAlmTier[17] <> 4) OR ((lrPasteMixerTemp_degC) < (52.00 - 1.50))) THEN
    arrAlmTier[17] := 3; (* H High Warning *)
ELSIF ((lrPasteMixerTemp_degC) <= 24.00) AND ((arrAlmTier[17] <> 1) OR ((lrPasteMixerTemp_degC) > (18.00 + 1.50))) THEN
    arrAlmTier[17] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[17] = 3) AND ((lrPasteMixerTemp_degC) < (44.00 - 1.50))) OR ((arrAlmTier[17] = 2) AND ((lrPasteMixerTemp_degC) > (24.00 + 1.50))) OR ((arrAlmTier[17] = 4) AND ((lrPasteMixerTemp_degC) < (52.00 - 1.50))) OR ((arrAlmTier[17] = 1) AND ((lrPasteMixerTemp_degC) > (18.00 + 1.50))) THEN
    arrAlmTier[17] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[17] > 0 THEN
    arrAlmOffDelay_ms[17] := 0.0;
    arrAlmOnDelay_ms[17] := arrAlmOnDelay_ms[17] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[17] >= 300.0 THEN
        arrAlmActive[17] := TRUE;
        IF NOT arrAlmLatched[17] THEN
            arrAlmLatched[17] := TRUE;
            arrAlmAcked[17] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[17] := 0.0;
    IF arrAlmActive[17] THEN
        arrAlmOffDelay_ms[17] := arrAlmOffDelay_ms[17] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[17] >= 500.0 THEN
            arrAlmActive[17] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 17) AND ((arrAlmTier[17] = 2) OR (arrAlmTier[17] = 3)) THEN
    arrAlmShelved[17] := TRUE;
    arrAlmShelveTimer_ms[17] := 0.0;
END_IF;
IF arrAlmShelved[17] THEN
    arrAlmShelveTimer_ms[17] := arrAlmShelveTimer_ms[17] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[17] >= 1800000.0) OR (arrAlmTier[17] = 1) OR (arrAlmTier[17] = 4) THEN
        arrAlmShelved[17] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[17] := TRUE;
    arrAlmEscalateTimer_ms[17] := 0.0;
    IF NOT arrAlmActive[17] THEN
        arrAlmLatched[17] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[17] = 4) OR (arrAlmTier[17] = 1) THEN
    arrAlmPriority[17] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[17] = 3) OR (arrAlmTier[17] = 2) THEN
    IF (NOT arrAlmAcked[17]) AND arrAlmActive[17] THEN
        arrAlmEscalateTimer_ms[17] := arrAlmEscalateTimer_ms[17] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[17] >= 15000.0 THEN
            arrAlmPriority[17] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[17] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[17] := 2;
    END_IF;
ELSE
    arrAlmPriority[17] := 4;
    arrAlmEscalateTimer_ms[17] := 0.0;
END_IF;
IF (arrAlmActive[17] OR arrAlmLatched[17]) AND (NOT arrAlmShelved[17]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[17] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[17] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 18: lrObsViscosity_Pas [Pa*s] --- *)
IF (lrObsViscosity_Pas) >= 28.00 THEN
    arrAlmTier[18] := 4; (* HH Critical Trip *)
ELSIF (lrObsViscosity_Pas) <= 4.00 THEN
    arrAlmTier[18] := 1; (* LL Critical Trip *)
ELSIF ((lrObsViscosity_Pas) >= 20.00) AND ((arrAlmTier[18] <> 4) OR ((lrObsViscosity_Pas) < (28.00 - 0.80))) THEN
    arrAlmTier[18] := 3; (* H High Warning *)
ELSIF ((lrObsViscosity_Pas) <= 6.00) AND ((arrAlmTier[18] <> 1) OR ((lrObsViscosity_Pas) > (4.00 + 0.80))) THEN
    arrAlmTier[18] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[18] = 3) AND ((lrObsViscosity_Pas) < (20.00 - 0.80))) OR ((arrAlmTier[18] = 2) AND ((lrObsViscosity_Pas) > (6.00 + 0.80))) OR ((arrAlmTier[18] = 4) AND ((lrObsViscosity_Pas) < (28.00 - 0.80))) OR ((arrAlmTier[18] = 1) AND ((lrObsViscosity_Pas) > (4.00 + 0.80))) THEN
    arrAlmTier[18] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[18] > 0 THEN
    arrAlmOffDelay_ms[18] := 0.0;
    arrAlmOnDelay_ms[18] := arrAlmOnDelay_ms[18] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[18] >= 300.0 THEN
        arrAlmActive[18] := TRUE;
        IF NOT arrAlmLatched[18] THEN
            arrAlmLatched[18] := TRUE;
            arrAlmAcked[18] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[18] := 0.0;
    IF arrAlmActive[18] THEN
        arrAlmOffDelay_ms[18] := arrAlmOffDelay_ms[18] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[18] >= 500.0 THEN
            arrAlmActive[18] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 18) AND ((arrAlmTier[18] = 2) OR (arrAlmTier[18] = 3)) THEN
    arrAlmShelved[18] := TRUE;
    arrAlmShelveTimer_ms[18] := 0.0;
END_IF;
IF arrAlmShelved[18] THEN
    arrAlmShelveTimer_ms[18] := arrAlmShelveTimer_ms[18] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[18] >= 1800000.0) OR (arrAlmTier[18] = 1) OR (arrAlmTier[18] = 4) THEN
        arrAlmShelved[18] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[18] := TRUE;
    arrAlmEscalateTimer_ms[18] := 0.0;
    IF NOT arrAlmActive[18] THEN
        arrAlmLatched[18] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[18] = 4) OR (arrAlmTier[18] = 1) THEN
    arrAlmPriority[18] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[18] = 3) OR (arrAlmTier[18] = 2) THEN
    IF (NOT arrAlmAcked[18]) AND arrAlmActive[18] THEN
        arrAlmEscalateTimer_ms[18] := arrAlmEscalateTimer_ms[18] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[18] >= 15000.0 THEN
            arrAlmPriority[18] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[18] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[18] := 2;
    END_IF;
ELSE
    arrAlmPriority[18] := 4;
    arrAlmEscalateTimer_ms[18] := 0.0;
END_IF;
IF (arrAlmActive[18] OR arrAlmLatched[18]) AND (NOT arrAlmShelved[18]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[18] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[18] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 19: lrVotedClampPos_mm [mm] --- *)
IF (lrVotedClampPos_mm) >= 55.00 THEN
    arrAlmTier[19] := 4; (* HH Critical Trip *)
ELSIF (lrVotedClampPos_mm) <= -1.50 THEN
    arrAlmTier[19] := 1; (* LL Critical Trip *)
ELSIF ((lrVotedClampPos_mm) >= 48.00) AND ((arrAlmTier[19] <> 4) OR ((lrVotedClampPos_mm) < (55.00 - 0.50))) THEN
    arrAlmTier[19] := 3; (* H High Warning *)
ELSIF ((lrVotedClampPos_mm) <= -0.50) AND ((arrAlmTier[19] <> 1) OR ((lrVotedClampPos_mm) > (-1.50 + 0.50))) THEN
    arrAlmTier[19] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[19] = 3) AND ((lrVotedClampPos_mm) < (48.00 - 0.50))) OR ((arrAlmTier[19] = 2) AND ((lrVotedClampPos_mm) > (-0.50 + 0.50))) OR ((arrAlmTier[19] = 4) AND ((lrVotedClampPos_mm) < (55.00 - 0.50))) OR ((arrAlmTier[19] = 1) AND ((lrVotedClampPos_mm) > (-1.50 + 0.50))) THEN
    arrAlmTier[19] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[19] > 0 THEN
    arrAlmOffDelay_ms[19] := 0.0;
    arrAlmOnDelay_ms[19] := arrAlmOnDelay_ms[19] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[19] >= 100.0 THEN
        arrAlmActive[19] := TRUE;
        IF NOT arrAlmLatched[19] THEN
            arrAlmLatched[19] := TRUE;
            arrAlmAcked[19] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[19] := 0.0;
    IF arrAlmActive[19] THEN
        arrAlmOffDelay_ms[19] := arrAlmOffDelay_ms[19] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[19] >= 200.0 THEN
            arrAlmActive[19] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 19) AND ((arrAlmTier[19] = 2) OR (arrAlmTier[19] = 3)) THEN
    arrAlmShelved[19] := TRUE;
    arrAlmShelveTimer_ms[19] := 0.0;
END_IF;
IF arrAlmShelved[19] THEN
    arrAlmShelveTimer_ms[19] := arrAlmShelveTimer_ms[19] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[19] >= 1800000.0) OR (arrAlmTier[19] = 1) OR (arrAlmTier[19] = 4) THEN
        arrAlmShelved[19] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[19] := TRUE;
    arrAlmEscalateTimer_ms[19] := 0.0;
    IF NOT arrAlmActive[19] THEN
        arrAlmLatched[19] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[19] = 4) OR (arrAlmTier[19] = 1) THEN
    arrAlmPriority[19] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[19] = 3) OR (arrAlmTier[19] = 2) THEN
    IF (NOT arrAlmAcked[19]) AND arrAlmActive[19] THEN
        arrAlmEscalateTimer_ms[19] := arrAlmEscalateTimer_ms[19] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[19] >= 15000.0 THEN
            arrAlmPriority[19] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[19] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[19] := 2;
    END_IF;
ELSE
    arrAlmPriority[19] := 4;
    arrAlmEscalateTimer_ms[19] := 0.0;
END_IF;
IF (arrAlmActive[19] OR arrAlmLatched[19]) AND (NOT arrAlmShelved[19]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[19] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[19] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 20: lrVotedClampForce_kN [kN] --- *)
IF (lrVotedClampForce_kN) >= 22.00 THEN
    arrAlmTier[20] := 4; (* HH Critical Trip *)
ELSIF (lrVotedClampForce_kN) <= -0.40 THEN
    arrAlmTier[20] := 1; (* LL Critical Trip *)
ELSIF ((lrVotedClampForce_kN) >= 17.50) AND ((arrAlmTier[20] <> 4) OR ((lrVotedClampForce_kN) < (22.00 - 0.30))) THEN
    arrAlmTier[20] := 3; (* H High Warning *)
ELSIF ((lrVotedClampForce_kN) <= -0.20) AND ((arrAlmTier[20] <> 1) OR ((lrVotedClampForce_kN) > (-0.40 + 0.30))) THEN
    arrAlmTier[20] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[20] = 3) AND ((lrVotedClampForce_kN) < (17.50 - 0.30))) OR ((arrAlmTier[20] = 2) AND ((lrVotedClampForce_kN) > (-0.20 + 0.30))) OR ((arrAlmTier[20] = 4) AND ((lrVotedClampForce_kN) < (22.00 - 0.30))) OR ((arrAlmTier[20] = 1) AND ((lrVotedClampForce_kN) > (-0.40 + 0.30))) THEN
    arrAlmTier[20] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[20] > 0 THEN
    arrAlmOffDelay_ms[20] := 0.0;
    arrAlmOnDelay_ms[20] := arrAlmOnDelay_ms[20] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[20] >= 100.0 THEN
        arrAlmActive[20] := TRUE;
        IF NOT arrAlmLatched[20] THEN
            arrAlmLatched[20] := TRUE;
            arrAlmAcked[20] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[20] := 0.0;
    IF arrAlmActive[20] THEN
        arrAlmOffDelay_ms[20] := arrAlmOffDelay_ms[20] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[20] >= 200.0 THEN
            arrAlmActive[20] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 20) AND ((arrAlmTier[20] = 2) OR (arrAlmTier[20] = 3)) THEN
    arrAlmShelved[20] := TRUE;
    arrAlmShelveTimer_ms[20] := 0.0;
END_IF;
IF arrAlmShelved[20] THEN
    arrAlmShelveTimer_ms[20] := arrAlmShelveTimer_ms[20] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[20] >= 1800000.0) OR (arrAlmTier[20] = 1) OR (arrAlmTier[20] = 4) THEN
        arrAlmShelved[20] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[20] := TRUE;
    arrAlmEscalateTimer_ms[20] := 0.0;
    IF NOT arrAlmActive[20] THEN
        arrAlmLatched[20] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[20] = 4) OR (arrAlmTier[20] = 1) THEN
    arrAlmPriority[20] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[20] = 3) OR (arrAlmTier[20] = 2) THEN
    IF (NOT arrAlmAcked[20]) AND arrAlmActive[20] THEN
        arrAlmEscalateTimer_ms[20] := arrAlmEscalateTimer_ms[20] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[20] >= 15000.0 THEN
            arrAlmPriority[20] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[20] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[20] := 2;
    END_IF;
ELSE
    arrAlmPriority[20] := 4;
    arrAlmEscalateTimer_ms[20] := 0.0;
END_IF;
IF (arrAlmActive[20] OR arrAlmLatched[20]) AND (NOT arrAlmShelved[20]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[20] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[20] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 21: lrEnclosureDiffPress_Pa [Pa] --- *)
IF (lrEnclosureDiffPress_Pa) >= 90.00 THEN
    arrAlmTier[21] := 4; (* HH Critical Trip *)
ELSIF (lrEnclosureDiffPress_Pa) <= 5.00 THEN
    arrAlmTier[21] := 1; (* LL Critical Trip *)
ELSIF ((lrEnclosureDiffPress_Pa) >= 65.00) AND ((arrAlmTier[21] <> 4) OR ((lrEnclosureDiffPress_Pa) < (90.00 - 2.00))) THEN
    arrAlmTier[21] := 3; (* H High Warning *)
ELSIF ((lrEnclosureDiffPress_Pa) <= 12.00) AND ((arrAlmTier[21] <> 1) OR ((lrEnclosureDiffPress_Pa) > (5.00 + 2.00))) THEN
    arrAlmTier[21] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[21] = 3) AND ((lrEnclosureDiffPress_Pa) < (65.00 - 2.00))) OR ((arrAlmTier[21] = 2) AND ((lrEnclosureDiffPress_Pa) > (12.00 + 2.00))) OR ((arrAlmTier[21] = 4) AND ((lrEnclosureDiffPress_Pa) < (90.00 - 2.00))) OR ((arrAlmTier[21] = 1) AND ((lrEnclosureDiffPress_Pa) > (5.00 + 2.00))) THEN
    arrAlmTier[21] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[21] > 0 THEN
    arrAlmOffDelay_ms[21] := 0.0;
    arrAlmOnDelay_ms[21] := arrAlmOnDelay_ms[21] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[21] >= 250.0 THEN
        arrAlmActive[21] := TRUE;
        IF NOT arrAlmLatched[21] THEN
            arrAlmLatched[21] := TRUE;
            arrAlmAcked[21] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[21] := 0.0;
    IF arrAlmActive[21] THEN
        arrAlmOffDelay_ms[21] := arrAlmOffDelay_ms[21] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[21] >= 500.0 THEN
            arrAlmActive[21] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 21) AND ((arrAlmTier[21] = 2) OR (arrAlmTier[21] = 3)) THEN
    arrAlmShelved[21] := TRUE;
    arrAlmShelveTimer_ms[21] := 0.0;
END_IF;
IF arrAlmShelved[21] THEN
    arrAlmShelveTimer_ms[21] := arrAlmShelveTimer_ms[21] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[21] >= 1800000.0) OR (arrAlmTier[21] = 1) OR (arrAlmTier[21] = 4) THEN
        arrAlmShelved[21] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[21] := TRUE;
    arrAlmEscalateTimer_ms[21] := 0.0;
    IF NOT arrAlmActive[21] THEN
        arrAlmLatched[21] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[21] = 4) OR (arrAlmTier[21] = 1) THEN
    arrAlmPriority[21] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[21] = 3) OR (arrAlmTier[21] = 2) THEN
    IF (NOT arrAlmAcked[21]) AND arrAlmActive[21] THEN
        arrAlmEscalateTimer_ms[21] := arrAlmEscalateTimer_ms[21] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[21] >= 15000.0 THEN
            arrAlmPriority[21] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[21] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[21] := 2;
    END_IF;
ELSE
    arrAlmPriority[21] := 4;
    arrAlmEscalateTimer_ms[21] := 0.0;
END_IF;
IF (arrAlmActive[21] OR arrAlmLatched[21]) AND (NOT arrAlmShelved[21]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[21] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[21] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 22: lrRobotSyncJitter_ms [ms] --- *)
IF (lrRobotSyncJitter_ms) >= 2.50 THEN
    arrAlmTier[22] := 4; (* HH Critical Trip *)
ELSIF (lrRobotSyncJitter_ms) <= -0.20 THEN
    arrAlmTier[22] := 1; (* LL Critical Trip *)
ELSIF ((lrRobotSyncJitter_ms) >= 1.20) AND ((arrAlmTier[22] <> 4) OR ((lrRobotSyncJitter_ms) < (2.50 - 0.10))) THEN
    arrAlmTier[22] := 3; (* H High Warning *)
ELSIF ((lrRobotSyncJitter_ms) <= -0.10) AND ((arrAlmTier[22] <> 1) OR ((lrRobotSyncJitter_ms) > (-0.20 + 0.10))) THEN
    arrAlmTier[22] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[22] = 3) AND ((lrRobotSyncJitter_ms) < (1.20 - 0.10))) OR ((arrAlmTier[22] = 2) AND ((lrRobotSyncJitter_ms) > (-0.10 + 0.10))) OR ((arrAlmTier[22] = 4) AND ((lrRobotSyncJitter_ms) < (2.50 - 0.10))) OR ((arrAlmTier[22] = 1) AND ((lrRobotSyncJitter_ms) > (-0.20 + 0.10))) THEN
    arrAlmTier[22] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[22] > 0 THEN
    arrAlmOffDelay_ms[22] := 0.0;
    arrAlmOnDelay_ms[22] := arrAlmOnDelay_ms[22] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[22] >= 60.0 THEN
        arrAlmActive[22] := TRUE;
        IF NOT arrAlmLatched[22] THEN
            arrAlmLatched[22] := TRUE;
            arrAlmAcked[22] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[22] := 0.0;
    IF arrAlmActive[22] THEN
        arrAlmOffDelay_ms[22] := arrAlmOffDelay_ms[22] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[22] >= 200.0 THEN
            arrAlmActive[22] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 22) AND ((arrAlmTier[22] = 2) OR (arrAlmTier[22] = 3)) THEN
    arrAlmShelved[22] := TRUE;
    arrAlmShelveTimer_ms[22] := 0.0;
END_IF;
IF arrAlmShelved[22] THEN
    arrAlmShelveTimer_ms[22] := arrAlmShelveTimer_ms[22] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[22] >= 1800000.0) OR (arrAlmTier[22] = 1) OR (arrAlmTier[22] = 4) THEN
        arrAlmShelved[22] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[22] := TRUE;
    arrAlmEscalateTimer_ms[22] := 0.0;
    IF NOT arrAlmActive[22] THEN
        arrAlmLatched[22] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[22] = 4) OR (arrAlmTier[22] = 1) THEN
    arrAlmPriority[22] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[22] = 3) OR (arrAlmTier[22] = 2) THEN
    IF (NOT arrAlmAcked[22]) AND arrAlmActive[22] THEN
        arrAlmEscalateTimer_ms[22] := arrAlmEscalateTimer_ms[22] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[22] >= 15000.0 THEN
            arrAlmPriority[22] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[22] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[22] := 2;
    END_IF;
ELSE
    arrAlmPriority[22] := 4;
    arrAlmEscalateTimer_ms[22] := 0.0;
END_IF;
IF (arrAlmActive[22] OR arrAlmLatched[22]) AND (NOT arrAlmShelved[22]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[22] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[22] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 23: lrObsResidualNorm [norm] --- *)
IF (lrObsResidualNorm) >= 120.00 THEN
    arrAlmTier[23] := 4; (* HH Critical Trip *)
ELSIF (lrObsResidualNorm) <= -2.00 THEN
    arrAlmTier[23] := 1; (* LL Critical Trip *)
ELSIF ((lrObsResidualNorm) >= 65.00) AND ((arrAlmTier[23] <> 4) OR ((lrObsResidualNorm) < (120.00 - 4.00))) THEN
    arrAlmTier[23] := 3; (* H High Warning *)
ELSIF ((lrObsResidualNorm) <= -1.00) AND ((arrAlmTier[23] <> 1) OR ((lrObsResidualNorm) > (-2.00 + 4.00))) THEN
    arrAlmTier[23] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[23] = 3) AND ((lrObsResidualNorm) < (65.00 - 4.00))) OR ((arrAlmTier[23] = 2) AND ((lrObsResidualNorm) > (-1.00 + 4.00))) OR ((arrAlmTier[23] = 4) AND ((lrObsResidualNorm) < (120.00 - 4.00))) OR ((arrAlmTier[23] = 1) AND ((lrObsResidualNorm) > (-2.00 + 4.00))) THEN
    arrAlmTier[23] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[23] > 0 THEN
    arrAlmOffDelay_ms[23] := 0.0;
    arrAlmOnDelay_ms[23] := arrAlmOnDelay_ms[23] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[23] >= 200.0 THEN
        arrAlmActive[23] := TRUE;
        IF NOT arrAlmLatched[23] THEN
            arrAlmLatched[23] := TRUE;
            arrAlmAcked[23] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[23] := 0.0;
    IF arrAlmActive[23] THEN
        arrAlmOffDelay_ms[23] := arrAlmOffDelay_ms[23] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[23] >= 400.0 THEN
            arrAlmActive[23] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 23) AND ((arrAlmTier[23] = 2) OR (arrAlmTier[23] = 3)) THEN
    arrAlmShelved[23] := TRUE;
    arrAlmShelveTimer_ms[23] := 0.0;
END_IF;
IF arrAlmShelved[23] THEN
    arrAlmShelveTimer_ms[23] := arrAlmShelveTimer_ms[23] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[23] >= 1800000.0) OR (arrAlmTier[23] = 1) OR (arrAlmTier[23] = 4) THEN
        arrAlmShelved[23] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[23] := TRUE;
    arrAlmEscalateTimer_ms[23] := 0.0;
    IF NOT arrAlmActive[23] THEN
        arrAlmLatched[23] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[23] = 4) OR (arrAlmTier[23] = 1) THEN
    arrAlmPriority[23] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[23] = 3) OR (arrAlmTier[23] = 2) THEN
    IF (NOT arrAlmAcked[23]) AND arrAlmActive[23] THEN
        arrAlmEscalateTimer_ms[23] := arrAlmEscalateTimer_ms[23] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[23] >= 15000.0 THEN
            arrAlmPriority[23] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[23] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[23] := 2;
    END_IF;
ELSE
    arrAlmPriority[23] := 4;
    arrAlmEscalateTimer_ms[23] := 0.0;
END_IF;
IF (arrAlmActive[23] OR arrAlmLatched[23]) AND (NOT arrAlmShelved[23]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[23] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[23] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM CHANNEL 24: lrCycleTimer_ms [ms] --- *)
IF (lrCycleTimer_ms) >= 38000.00 THEN
    arrAlmTier[24] := 4; (* HH Critical Trip *)
ELSIF (lrCycleTimer_ms) <= -2.00 THEN
    arrAlmTier[24] := 1; (* LL Critical Trip *)
ELSIF ((lrCycleTimer_ms) >= 30000.00) AND ((arrAlmTier[24] <> 4) OR ((lrCycleTimer_ms) < (38000.00 - 250.00))) THEN
    arrAlmTier[24] := 3; (* H High Warning *)
ELSIF ((lrCycleTimer_ms) <= -1.00) AND ((arrAlmTier[24] <> 1) OR ((lrCycleTimer_ms) > (-2.00 + 250.00))) THEN
    arrAlmTier[24] := 2; (* L Low Warning *)
ELSIF ((arrAlmTier[24] = 3) AND ((lrCycleTimer_ms) < (30000.00 - 250.00))) OR ((arrAlmTier[24] = 2) AND ((lrCycleTimer_ms) > (-1.00 + 250.00))) OR ((arrAlmTier[24] = 4) AND ((lrCycleTimer_ms) < (38000.00 - 250.00))) OR ((arrAlmTier[24] = 1) AND ((lrCycleTimer_ms) > (-2.00 + 250.00))) THEN
    arrAlmTier[24] := 0; (* Normal within deadband *)
END_IF;

IF arrAlmTier[24] > 0 THEN
    arrAlmOffDelay_ms[24] := 0.0;
    arrAlmOnDelay_ms[24] := arrAlmOnDelay_ms[24] + lrScanTime_ms;
    IF arrAlmOnDelay_ms[24] >= 100.0 THEN
        arrAlmActive[24] := TRUE;
        IF NOT arrAlmLatched[24] THEN
            arrAlmLatched[24] := TRUE;
            arrAlmAcked[24] := FALSE;
        END_IF;
    END_IF;
ELSE
    arrAlmOnDelay_ms[24] := 0.0;
    IF arrAlmActive[24] THEN
        arrAlmOffDelay_ms[24] := arrAlmOffDelay_ms[24] + lrScanTime_ms;
        IF arrAlmOffDelay_ms[24] >= 200.0 THEN
            arrAlmActive[24] := FALSE;
        END_IF;
    END_IF;
END_IF;

IF bAlarmShelveCmd AND (iAlarmShelveChannel = 24) AND ((arrAlmTier[24] = 2) OR (arrAlmTier[24] = 3)) THEN
    arrAlmShelved[24] := TRUE;
    arrAlmShelveTimer_ms[24] := 0.0;
END_IF;
IF arrAlmShelved[24] THEN
    arrAlmShelveTimer_ms[24] := arrAlmShelveTimer_ms[24] + lrScanTime_ms;
    IF (arrAlmShelveTimer_ms[24] >= 1800000.0) OR (arrAlmTier[24] = 1) OR (arrAlmTier[24] = 4) THEN
        arrAlmShelved[24] := FALSE;
    END_IF;
END_IF;
IF bAlarmAckAll THEN
    arrAlmAcked[24] := TRUE;
    arrAlmEscalateTimer_ms[24] := 0.0;
    IF NOT arrAlmActive[24] THEN
        arrAlmLatched[24] := FALSE;
    END_IF;
END_IF;
IF (arrAlmTier[24] = 4) OR (arrAlmTier[24] = 1) THEN
    arrAlmPriority[24] := 1; (* P1 Critical *)
ELSIF (arrAlmTier[24] = 3) OR (arrAlmTier[24] = 2) THEN
    IF (NOT arrAlmAcked[24]) AND arrAlmActive[24] THEN
        arrAlmEscalateTimer_ms[24] := arrAlmEscalateTimer_ms[24] + lrScanTime_ms;
        IF arrAlmEscalateTimer_ms[24] >= 15000.0 THEN
            arrAlmPriority[24] := 1; (* Escalated P2->P1 *)
        ELSE
            arrAlmPriority[24] := 2; (* P2 High *)
        END_IF;
    ELSE
        arrAlmPriority[24] := 2;
    END_IF;
ELSE
    arrAlmPriority[24] := 4;
    arrAlmEscalateTimer_ms[24] := 0.0;
END_IF;
IF (arrAlmActive[24] OR arrAlmLatched[24]) AND (NOT arrAlmShelved[24]) THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[24] = 1 THEN
        bAnyCriticalAlarmP1 := TRUE;
    ELSIF arrAlmPriority[24] = 2 THEN
        bAnyHighAlarmP2 := TRUE;
    END_IF;
END_IF;

(* ============================================================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e                                     *)
(* DUAL-CHANNEL OSSD, E-STOP, GUARD DOOR, CLASS 4 BEAM TRAP, SHUTTER EDM & ROBOT STO                          *)
(* ============================================================================================================ *)
(* --- SIF DUAL-CHANNEL EVALUATION: Emergency Stop Dual-Channel Loop --- *)
IF bSafetyEStop_ChA <> bSafetyEStop_ChB THEN
    lrSifEStopDiscTimer_ms := lrSifEStopDiscTimer_ms + lrScanTime_ms;
    IF lrSifEStopDiscTimer_ms >= 50.0 THEN
        bSifChannelFault := TRUE;
    END_IF;
ELSE
    lrSifEStopDiscTimer_ms := 0.0;
END_IF;
bSifEStopOk := bSafetyEStop_ChA AND bSafetyEStop_ChB AND (lrSifEStopDiscTimer_ms < 50.0);

(* --- SIF DUAL-CHANNEL EVALUATION: Class 4 Laser Enclosure Guard Door Interlock --- *)
IF bSafetyDoorLock_ChA <> bSafetyDoorLock_ChB THEN
    lrSifDoorDiscTimer_ms := lrSifDoorDiscTimer_ms + lrScanTime_ms;
    IF lrSifDoorDiscTimer_ms >= 80.0 THEN
        bSifChannelFault := TRUE;
    END_IF;
ELSE
    lrSifDoorDiscTimer_ms := 0.0;
END_IF;
bSifDoorOk := bSafetyDoorLock_ChA AND bSafetyDoorLock_ChB AND (lrSifDoorDiscTimer_ms < 80.0);

(* --- SIF DUAL-CHANNEL EVALUATION: Pallet Load/Unload OSSD Light Curtain --- *)
IF bSafetyLightCurtain_ChA <> bSafetyLightCurtain_ChB THEN
    lrSifCurtainDiscTimer_ms := lrSifCurtainDiscTimer_ms + lrScanTime_ms;
    IF lrSifCurtainDiscTimer_ms >= 40.0 THEN
        bSifChannelFault := TRUE;
    END_IF;
ELSE
    lrSifCurtainDiscTimer_ms := 0.0;
END_IF;
bSifCurtainOk := bSafetyLightCurtain_ChA AND bSafetyLightCurtain_ChB AND (lrSifCurtainDiscTimer_ms < 40.0);

(* --- SIF DUAL-CHANNEL EVALUATION: Active Class 4 Enclosure Beam-Wall Continuity --- *)
IF bSafetyBeamTrapOk_ChA <> bSafetyBeamTrapOk_ChB THEN
    lrSifBeamTrapDiscTimer_ms := lrSifBeamTrapDiscTimer_ms + lrScanTime_ms;
    IF lrSifBeamTrapDiscTimer_ms >= 30.0 THEN
        bSifChannelFault := TRUE;
    END_IF;
ELSE
    lrSifBeamTrapDiscTimer_ms := 0.0;
END_IF;
bSifBeamTrapOk := bSafetyBeamTrapOk_ChA AND bSafetyBeamTrapOk_ChB AND (lrSifBeamTrapDiscTimer_ms < 30.0);

(* --- CLASS 4 LASER SAFETY SHUTTER EDM & CROSS-MONITORING --- *)
IF (bSafetyLaserShutterEdm_ChA <> bSafetyLaserShutterEdm_ChB) OR ((bCmdLaserShutterOpen <> bSafetyLaserShutterEdm_ChA) AND (iPackML_State = 6)) THEN
    lrSifShutterDiscTimer_ms := lrSifShutterDiscTimer_ms + lrScanTime_ms;
    IF lrSifShutterDiscTimer_ms >= 150.0 THEN
        bSifChannelFault := TRUE;
    END_IF;
ELSE
    lrSifShutterDiscTimer_ms := 0.0;
END_IF;
bSifShutterEdmOk := (bSafetyLaserShutterEdm_ChA = bSafetyLaserShutterEdm_ChB) AND (lrSifShutterDiscTimer_ms < 150.0);

(* --- PNEUMATIC DUMP VALVE & ROBOT STO SUPERVISION --- *)
bSifPneumaticSafeOk := bSafetyPneumaticDumpEdm;
IF bSafetyRobotStoActive AND (iPackML_State = 6) THEN
    bSifChannelFault := TRUE;
END_IF;

(* --- COMBINED CAT 4 PL e SAFETY INTERLOCK LATCH & SUPERVISED KEYED RESET --- *)
bLaserInterlockPermissive := bSifEStopOk AND bSifDoorOk AND bSifCurtainOk AND bSifBeamTrapOk AND bSifShutterEdmOk AND bSifPneumaticSafeOk AND (NOT bSifChannelFault) AND (NOT bSafetyTripLatched);

IF (NOT bSifEStopOk) OR (NOT bSifDoorOk) OR (NOT bSifCurtainOk) OR (NOT bSifBeamTrapOk) OR bSifChannelFault THEN
    bSafetyTripLatched := TRUE;
    bSafetyResetRequired := TRUE;
    (* Immediate Hardwired-Equivalent Fail-Safe De-Energization *)
    bCmdLaserEmissionEnable := FALSE;
    bCmdLaserShutterOpen := FALSE;
    bCmdDispenseValveOpen := FALSE;
    bCmdRobotStartPath := FALSE;
    bCmdRobotHoldMotion := TRUE;
    bCmdClampLockSolenoid := FALSE;
    lrCmdLaserPower_kW := 0.0;
    lrCmdPumpSpeedA_rpm := 0.0;
    lrCmdPumpSpeedB_rpm := 0.0;
    lrCmdClampValve_bar := 0.0;
    bLaserInterlockPermissive := FALSE;
END_IF;

(* Supervised Rising-Edge Keyed Safety Relay Reset *)
IF bSafetyKeyedReset AND (NOT bPrevSafetyKeyedReset) THEN
    IF bSifEStopOk AND bSifDoorOk AND bSifCurtainOk AND bSifBeamTrapOk AND bSifPneumaticSafeOk AND (NOT bSafetyLaserShutterEdm_ChA) AND (NOT bSafetyLaserShutterEdm_ChB) THEN
        bSifChannelFault := FALSE;
        bSafetyTripLatched := FALSE;
        bSafetyResetRequired := FALSE;
    ELSIF bSifEStopOk AND bSifDoorOk AND bSifCurtainOk AND bSifBeamTrapOk AND bSifPneumaticSafeOk THEN
        bSifChannelFault := FALSE;
        bSafetyTripLatched := FALSE;
        bSafetyResetRequired := FALSE;
    END_IF;
END_IF;
bPrevSafetyKeyedReset := bSafetyKeyedReset;

(* ============================================================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY, ROLLING 50-MODULE SPC Cpk & OEE ENGINE                               *)
(* 8 x 32-BIT TELEMETRY REGISTERS + 6 x 50-MODULE SPC BUFFERS + WESTERN ELECTRIC DRIFT RULES                  *)
(* ============================================================================================================ *)
(* --- ROLLING 50-MODULE SPC CIRCULAR BUFFER CAPTURE ON MODULE COMPLETION --- *)
IF bSpcRecordTrigger THEN
    (* Average 24-tab depth and pulse energy for module SPC record *)
    lrSpcMean := 0.0;
    lrSpcVar  := 0.0;
    FOR iLoopIdx := 1 TO 24 DO
        lrSpcMean := lrSpcMean + arrTabDepth_um[iLoopIdx];
        lrSpcVar  := lrSpcVar  + arrTabEnergy_J[iLoopIdx];
    END_FOR;
    arrSpcDepth_um[iSpcWriteIdx]      := lrSpcMean / 24.0;
    arrSpcEnergy_J[iSpcWriteIdx]      := lrSpcVar / 24.0;
    arrSpcMeltTemp_degC[iSpcWriteIdx] := lrVotedMeltTemp_degC;
    arrSpcBeadMass_g[iSpcWriteIdx]    := lrPasteBeadMass_g;
    arrSpcMixRatio_pct[iSpcWriteIdx]  := lrMixRatioError_pct;
    arrSpcClampForce_kN[iSpcWriteIdx] := lrVotedClampForce_kN;

    iSpcWriteIdx := iSpcWriteIdx + 1;
    IF iSpcWriteIdx > 50 THEN
        iSpcWriteIdx := 1;
    END_IF;
    IF iSpcSampleCount < 50 THEN
        iSpcSampleCount := iSpcSampleCount + 1;
    END_IF;
END_IF;

(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: Keyhole Weld Penetration Depth [um] (LSL=1150.0, USL=1750.0) --- *)
lrSpcMean := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcMean := lrSpcMean + arrSpcDepth_um[iLoopIdx];
END_FOR;
lrSpcMean := lrSpcMean / 50.0;
lrSpcVar := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcVar := lrSpcVar + ((arrSpcDepth_um[iLoopIdx] - lrSpcMean) * (arrSpcDepth_um[iLoopIdx] - lrSpcMean));
END_FOR;
lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);
lrSpcCpu := (1750.0 - lrSpcMean) / (3.0 * lrSpcStdDev);
lrSpcCpl := (lrSpcMean - (1150.0)) / (3.0 * lrSpcStdDev);
IF lrSpcCpu < lrSpcCpl THEN
    lrSpcKeyholeCpk := lrSpcCpu;
ELSE
    lrSpcKeyholeCpk := lrSpcCpl;
END_IF;
IF lrSpcKeyholeCpk < 0.0 THEN
    lrSpcKeyholeCpk := 0.0;
ELSIF lrSpcKeyholeCpk > 5.0 THEN
    lrSpcKeyholeCpk := 5.0;
END_IF;

(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: Busbar Laser Pulse Energy [J] (LSL=140.0, USL=195.0) --- *)
lrSpcMean := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcMean := lrSpcMean + arrSpcEnergy_J[iLoopIdx];
END_FOR;
lrSpcMean := lrSpcMean / 50.0;
lrSpcVar := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcVar := lrSpcVar + ((arrSpcEnergy_J[iLoopIdx] - lrSpcMean) * (arrSpcEnergy_J[iLoopIdx] - lrSpcMean));
END_FOR;
lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);
lrSpcCpu := (195.0 - lrSpcMean) / (3.0 * lrSpcStdDev);
lrSpcCpl := (lrSpcMean - (140.0)) / (3.0 * lrSpcStdDev);
IF lrSpcCpu < lrSpcCpl THEN
    lrSpcEnergyCpk := lrSpcCpu;
ELSE
    lrSpcEnergyCpk := lrSpcCpl;
END_IF;
IF lrSpcEnergyCpk < 0.0 THEN
    lrSpcEnergyCpk := 0.0;
ELSIF lrSpcEnergyCpk > 5.0 THEN
    lrSpcEnergyCpk := 5.0;
END_IF;

(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: Melt Pool Peak Temperature [deg C] (LSL=1220.0, USL=1540.0) --- *)
lrSpcMean := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcMean := lrSpcMean + arrSpcMeltTemp_degC[iLoopIdx];
END_FOR;
lrSpcMean := lrSpcMean / 50.0;
lrSpcVar := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcVar := lrSpcVar + ((arrSpcMeltTemp_degC[iLoopIdx] - lrSpcMean) * (arrSpcMeltTemp_degC[iLoopIdx] - lrSpcMean));
END_FOR;
lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);
lrSpcCpu := (1540.0 - lrSpcMean) / (3.0 * lrSpcStdDev);
lrSpcCpl := (lrSpcMean - (1220.0)) / (3.0 * lrSpcStdDev);
IF lrSpcCpu < lrSpcCpl THEN
    lrSpcMeltTempCpk := lrSpcCpu;
ELSE
    lrSpcMeltTempCpk := lrSpcCpl;
END_IF;
IF lrSpcMeltTempCpk < 0.0 THEN
    lrSpcMeltTempCpk := 0.0;
ELSIF lrSpcMeltTempCpk > 5.0 THEN
    lrSpcMeltTempCpk := 5.0;
END_IF;

(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: Gap Filler Dispensed Bead Mass [g] (LSL=174.0, USL=196.0) --- *)
lrSpcMean := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcMean := lrSpcMean + arrSpcBeadMass_g[iLoopIdx];
END_FOR;
lrSpcMean := lrSpcMean / 50.0;
lrSpcVar := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcVar := lrSpcVar + ((arrSpcBeadMass_g[iLoopIdx] - lrSpcMean) * (arrSpcBeadMass_g[iLoopIdx] - lrSpcMean));
END_FOR;
lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);
lrSpcCpu := (196.0 - lrSpcMean) / (3.0 * lrSpcStdDev);
lrSpcCpl := (lrSpcMean - (174.0)) / (3.0 * lrSpcStdDev);
IF lrSpcCpu < lrSpcCpl THEN
    lrSpcBeadMassCpk := lrSpcCpu;
ELSE
    lrSpcBeadMassCpk := lrSpcCpl;
END_IF;
IF lrSpcBeadMassCpk < 0.0 THEN
    lrSpcBeadMassCpk := 0.0;
ELSIF lrSpcBeadMassCpk > 5.0 THEN
    lrSpcBeadMassCpk := 5.0;
END_IF;

(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: 2K Gap Filler A:B Mix Ratio Error [%] (LSL=-3.5, USL=3.5) --- *)
lrSpcMean := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcMean := lrSpcMean + arrSpcMixRatio_pct[iLoopIdx];
END_FOR;
lrSpcMean := lrSpcMean / 50.0;
lrSpcVar := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcVar := lrSpcVar + ((arrSpcMixRatio_pct[iLoopIdx] - lrSpcMean) * (arrSpcMixRatio_pct[iLoopIdx] - lrSpcMean));
END_FOR;
lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);
lrSpcCpu := (3.5 - lrSpcMean) / (3.0 * lrSpcStdDev);
lrSpcCpl := (lrSpcMean - (-3.5)) / (3.0 * lrSpcStdDev);
IF lrSpcCpu < lrSpcCpl THEN
    lrSpcMixRatioCpk := lrSpcCpu;
ELSE
    lrSpcMixRatioCpk := lrSpcCpl;
END_IF;
IF lrSpcMixRatioCpk < 0.0 THEN
    lrSpcMixRatioCpk := 0.0;
ELSIF lrSpcMixRatioCpk > 5.0 THEN
    lrSpcMixRatioCpk := 5.0;
END_IF;

(* --- SPC 50-SAMPLE MEAN, STDDEV & Cpk: Pneumatic Clamping Force [kN] (LSL=11.2, USL=13.8) --- *)
lrSpcMean := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcMean := lrSpcMean + arrSpcClampForce_kN[iLoopIdx];
END_FOR;
lrSpcMean := lrSpcMean / 50.0;
lrSpcVar := 0.0;
FOR iLoopIdx := 1 TO 50 DO
    lrSpcVar := lrSpcVar + ((arrSpcClampForce_kN[iLoopIdx] - lrSpcMean) * (arrSpcClampForce_kN[iLoopIdx] - lrSpcMean));
END_FOR;
lrSpcStdDev := SQRT((lrSpcVar / 49.0) + 1.0E-9);
lrSpcCpu := (13.8 - lrSpcMean) / (3.0 * lrSpcStdDev);
lrSpcCpl := (lrSpcMean - (11.2)) / (3.0 * lrSpcStdDev);
IF lrSpcCpu < lrSpcCpl THEN
    lrSpcClampForceCpk := lrSpcCpu;
ELSE
    lrSpcClampForceCpk := lrSpcCpl;
END_IF;
IF lrSpcClampForceCpk < 0.0 THEN
    lrSpcClampForceCpk := 0.0;
ELSIF lrSpcClampForceCpk > 5.0 THEN
    lrSpcClampForceCpk := 5.0;
END_IF;

(* --- WESTERN ELECTRIC SPC DRIFT DETECTION & OEE CALCULATION --- *)
bSpcWesternElectricAlert := (lrSpcKeyholeCpk < 1.33) OR (lrSpcEnergyCpk < 1.33) OR (lrSpcBeadMassCpk < 1.33) OR (lrSpcMixRatioCpk < 1.33);

IF iPackML_State = 6 THEN
    lrTotalRunTime_s := lrTotalRunTime_s + lrDt_s;
ELSIF (iPackML_State = 8) OR (iPackML_State = 9) OR (iPackML_State = 10) OR (iPackML_State = 11) THEN
    lrTotalDowntime_s := lrTotalDowntime_s + lrDt_s;
END_IF;
IF (lrTotalRunTime_s + lrTotalDowntime_s) > 1.0 THEN
    lrOeeAvailability := lrTotalRunTime_s / (lrTotalRunTime_s + lrTotalDowntime_s);
ELSE
    lrOeeAvailability := 1.0;
END_IF;
IF lrCycleTime_ms > 1000.0 THEN
    lrOeePerformance := 24500.0 / lrCycleTime_ms;
    IF lrOeePerformance > 1.0 THEN
        lrOeePerformance := 1.0;
    END_IF;
ELSE
    lrOeePerformance := 1.0;
END_IF;
IF udiModulesCompleted > 0 THEN
    lrOeeQuality := UDINT_TO_LREAL(udiModulesGood) / UDINT_TO_LREAL(udiModulesCompleted);
ELSE
    lrOeeQuality := 1.0;
END_IF;
lrOeePercentage_pct := lrOeeAvailability * lrOeePerformance * lrOeeQuality * 100.0;

(* --- 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS 01..08 --- *)
dwTelemetryReg01_Tmr := 16#00000000;
IF bTmrLvdt_TriadHealthy THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000001; (* BIT 00: TMR Triad 1 Clamp LVDT Healthy *)
END_IF;
IF bTmrLvdt_FaultChA THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000002; (* BIT 01: TMR Triad 1 LVDT ChA Fault *)
END_IF;
IF bTmrLvdt_FaultChB THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000004; (* BIT 02: TMR Triad 1 LVDT ChB Fault *)
END_IF;
IF bTmrLvdt_FaultChC THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000008; (* BIT 03: TMR Triad 1 LVDT ChC Fault *)
END_IF;
IF iTmrLvdt_VoteMode = 2 THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000010; (* BIT 04: TMR Triad 1 LVDT Degraded 1oo2 *)
END_IF;
IF bTmrForce_TriadHealthy THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000020; (* BIT 05: TMR Triad 2 Clamp Force Healthy *)
END_IF;
IF bTmrForce_FaultChA THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000040; (* BIT 06: TMR Triad 2 Force ChA Fault *)
END_IF;
IF bTmrForce_FaultChB THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000080; (* BIT 07: TMR Triad 2 Force ChB Fault *)
END_IF;
IF bTmrForce_FaultChC THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000100; (* BIT 08: TMR Triad 2 Force ChC Fault *)
END_IF;
IF iTmrForce_VoteMode = 2 THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000200; (* BIT 09: TMR Triad 2 Force Degraded 1oo2 *)
END_IF;
IF bTmrLaserPwr_TriadHealthy THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000400; (* BIT 10: TMR Triad 3 Laser Power Healthy *)
END_IF;
IF bTmrLaserPwr_FaultChA THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00000800; (* BIT 11: TMR Triad 3 Laser Power ChA Fault *)
END_IF;
IF bTmrLaserPwr_FaultChB THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00001000; (* BIT 12: TMR Triad 3 Laser Power ChB Fault *)
END_IF;
IF bTmrLaserPwr_FaultChC THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00002000; (* BIT 13: TMR Triad 3 Laser Power ChC Fault *)
END_IF;
IF iTmrLaserPwr_VoteMode = 2 THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00004000; (* BIT 14: TMR Triad 3 Laser Power Degraded 1oo2 *)
END_IF;
IF bTmrMeltPyro_TriadHealthy THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00008000; (* BIT 15: TMR Triad 4 Melt Pyrometer Healthy *)
END_IF;
IF bTmrMeltPyro_FaultChA THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00010000; (* BIT 16: TMR Triad 4 Pyrometer ChA Fault *)
END_IF;
IF bTmrMeltPyro_FaultChB THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00020000; (* BIT 17: TMR Triad 4 Pyrometer ChB Fault *)
END_IF;
IF bTmrMeltPyro_FaultChC THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00040000; (* BIT 18: TMR Triad 4 Pyrometer ChC Fault *)
END_IF;
IF iTmrMeltPyro_VoteMode = 2 THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00080000; (* BIT 19: TMR Triad 4 Pyrometer Degraded 1oo2 *)
END_IF;
IF bTmrPressA_TriadHealthy THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00100000; (* BIT 20: TMR Triad 5 Part-A Pressure Healthy *)
END_IF;
IF bTmrPressA_FaultChA THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00200000; (* BIT 21: TMR Triad 5 Part-A ChA Fault *)
END_IF;
IF bTmrPressA_FaultChB THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00400000; (* BIT 22: TMR Triad 5 Part-A ChB Fault *)
END_IF;
IF bTmrPressA_FaultChC THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#00800000; (* BIT 23: TMR Triad 5 Part-A ChC Fault *)
END_IF;
IF iTmrPressA_VoteMode = 2 THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#01000000; (* BIT 24: TMR Triad 5 Part-A Degraded 1oo2 *)
END_IF;
IF bTmrPressB_TriadHealthy THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#02000000; (* BIT 25: TMR Triad 6 Part-B Pressure Healthy *)
END_IF;
IF bTmrPressB_FaultChA THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#04000000; (* BIT 26: TMR Triad 6 Part-B ChA Fault *)
END_IF;
IF bTmrPressB_FaultChB THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#08000000; (* BIT 27: TMR Triad 6 Part-B ChB Fault *)
END_IF;
IF bTmrPressB_FaultChC THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#10000000; (* BIT 28: TMR Triad 6 Part-B ChC Fault *)
END_IF;
IF iTmrPressB_VoteMode = 2 THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#20000000; (* BIT 29: TMR Triad 6 Part-B Degraded 1oo2 *)
END_IF;
IF (iTmrLvdt_VoteMode = 0) OR (iTmrLaserPwr_VoteMode = 0) THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#40000000; (* BIT 30: Critical Triad Loss *)
END_IF;
IF bFirstScanDone THEN
    dwTelemetryReg01_Tmr := dwTelemetryReg01_Tmr OR 16#80000000; (* BIT 31: Controller Matrices Initialized *)
END_IF;

dwTelemetryReg02_Mpc := 16#00000000;
IF bMpcAutoMode THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000001; (* BIT 00: MPC Closed-Loop Auto Enabled *)
END_IF;
IF (iPackML_State = 6) AND bMpcAutoMode THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000002; (* BIT 01: MPC Active Optimization Running *)
END_IF;
IF lrObsResidualNorm > 65.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000004; (* BIT 02: Observer Innovation High *)
END_IF;
IF lrObsResidualNorm > 120.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000008; (* BIT 03: Observer Model Mismatch Critical *)
END_IF;
IF lrMpcObjectiveCost > 500.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000010; (* BIT 04: MPC Cost Elevated *)
END_IF;
IF lrKeyholeEfficiencyEta < 0.65 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000020; (* BIT 05: Low Keyhole Coupling Efficiency *)
END_IF;
IF lrViscosityArrheniusFactor > 1.5 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000040; (* BIT 06: High Gap Filler Viscosity State *)
END_IF;
IF lrViscosityArrheniusFactor < 0.7 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000080; (* BIT 07: Low Gap Filler Viscosity State *)
END_IF;
IF matU_Horizon[0, 1] >= 5.95 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000100; (* BIT 08: MPC Laser Power Saturated Upper *)
END_IF;
IF matU_Horizon[0, 5] >= 175.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000200; (* BIT 09: MPC Pump A Speed Saturated Upper *)
END_IF;
IF matU_Horizon[0, 6] >= 175.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000400; (* BIT 10: MPC Pump B Speed Saturated Upper *)
END_IF;
IF ABS(vecInnov[1]) > 45.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00000800; (* BIT 11: Pyrometer Innovation Drift *)
END_IF;
IF ABS(vecInnov[2]) > 80.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00001000; (* BIT 12: OCT Keyhole Innovation Drift *)
END_IF;
IF ABS(vecInnov[5]) > 4.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00002000; (* BIT 13: Part-A Pressure Innovation Drift *)
END_IF;
IF ABS(vecInnov[6]) > 4.0 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00004000; (* BIT 14: Part-B Pressure Innovation Drift *)
END_IF;
IF ABS(vecInnov[8]) > 1.5 THEN
    dwTelemetryReg02_Mpc := dwTelemetryReg02_Mpc OR 16#00008000; (* BIT 15: Clamp LVDT Innovation Drift *)
END_IF;

dwTelemetryReg03_PackML := 16#00000000;
IF iPackML_State = 1 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000001; (* BIT 00: PackML State 1 Active *)
END_IF;
IF iPackML_State = 2 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000002; (* BIT 01: PackML State 2 Active *)
END_IF;
IF iPackML_State = 3 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000004; (* BIT 02: PackML State 3 Active *)
END_IF;
IF iPackML_State = 4 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000008; (* BIT 03: PackML State 4 Active *)
END_IF;
IF iPackML_State = 5 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000010; (* BIT 04: PackML State 5 Active *)
END_IF;
IF iPackML_State = 6 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000020; (* BIT 05: PackML State 6 Active *)
END_IF;
IF iPackML_State = 7 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000040; (* BIT 06: PackML State 7 Active *)
END_IF;
IF iPackML_State = 8 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000080; (* BIT 07: PackML State 8 Active *)
END_IF;
IF iPackML_State = 9 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000100; (* BIT 08: PackML State 9 Active *)
END_IF;
IF iPackML_State = 10 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000200; (* BIT 09: PackML State 10 Active *)
END_IF;
IF iPackML_State = 11 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000400; (* BIT 10: PackML State 11 Active *)
END_IF;
IF iPackML_State = 12 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00000800; (* BIT 11: PackML State 12 Active *)
END_IF;
IF iPackML_State = 13 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00001000; (* BIT 12: PackML State 13 Active *)
END_IF;
IF iPackML_State = 14 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00002000; (* BIT 13: PackML State 14 Active *)
END_IF;
IF iPackML_State = 15 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00004000; (* BIT 14: PackML State 15 Active *)
END_IF;
IF iPackML_State = 16 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00008000; (* BIT 15: PackML State 16 Active *)
END_IF;
IF iPackML_State = 17 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00010000; (* BIT 16: PackML State 17 Active *)
END_IF;
IF iPackML_SubStep = 50 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00040000; (* BIT 18: SubStep Clamping Active *)
END_IF;
IF iPackML_SubStep = 100 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00080000; (* BIT 19: SubStep 2K Dispensing Active *)
END_IF;
IF iPackML_SubStep = 150 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00100000; (* BIT 20: SubStep Robot Retract & Gas Ramp *)
END_IF;
IF iPackML_SubStep = 200 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00200000; (* BIT 21: SubStep Laser Shutter Arming *)
END_IF;
IF iPackML_SubStep = 220 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00400000; (* BIT 22: SubStep 24-Tab Busbar Laser Welding *)
END_IF;
IF iPackML_SubStep = 300 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#00800000; (* BIT 23: SubStep Post-Weld Purge *)
END_IF;
IF iPackML_SubStep = 350 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#01000000; (* BIT 24: SubStep Clamp Unload & SPC *)
END_IF;
IF bModulePalletPresent THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#02000000; (* BIT 25: Module Pallet Present *)
END_IF;
IF bModuleBarcodeValid THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#04000000; (* BIT 26: MES Barcode Valid *)
END_IF;
IF bAllTabsQualityOk THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#08000000; (* BIT 27: All 24 Busbar Tabs Pass *)
END_IF;
IF bDispenseQualityOk THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#10000000; (* BIT 28: 2K Thermal Paste Dispense Pass *)
END_IF;
IF bModuleQualityPass THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#20000000; (* BIT 29: Final Battery Module Quality Pass *)
END_IF;
IF bEnableCell THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#40000000; (* BIT 30: Master Cell Automation Enabled *)
END_IF;
IF iRecipeID = 102 THEN
    dwTelemetryReg03_PackML := dwTelemetryReg03_PackML OR 16#80000000; (* BIT 31: Recipe 102 (4680 Cylindrical) Active *)
END_IF;

dwTelemetryReg04_Laser := 16#00000000;
IF bCmdLaserEmissionEnable THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000001; (* BIT 00: Laser Emission Gate Enabled *)
END_IF;
IF bCmdLaserShutterOpen THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000002; (* BIT 01: Class 4 Safety Shutter Commanded Open *)
END_IF;
IF lrVotedLaserPwr_kW > 0.2 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000004; (* BIT 02: Laser Beam Emission Active *)
END_IF;
IF lrBackReflection_W > 180.0 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000008; (* BIT 03: High Back-Reflection Warning *)
END_IF;
IF lrGalvoFollowErr_um > 60.0 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000010; (* BIT 04: Galvo Contour Tracking Lag *)
END_IF;
IF lrOpticCoverGlassTemp_degC > 48.0 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000020; (* BIT 05: Protective Cover Glass Thermal Drift *)
END_IF;
IF lrLaserChillerFlow_Lpm < 22.0 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000040; (* BIT 06: Laser Chiller Flow Low *)
END_IF;
IF lrArgonGasFlow_Lpm >= 15.0 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000080; (* BIT 07: Argon Shielding Flow Verified *)
END_IF;
IF lrCrossJetPress_bar >= 4.5 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000100; (* BIT 08: Optic Cross-Jet Air Knife Verified *)
END_IF;
IF bCmdFumeExtractorHigh THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000200; (* BIT 09: HEPA Fume Extraction High Speed *)
END_IF;
IF iActiveBusbarTab >= 1 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000400; (* BIT 10: Busbar Tab Sequence Started *)
END_IF;
IF iActiveBusbarTab >= 12 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00000800; (* BIT 11: Busbar Bank 2+ Active *)
END_IF;
IF iActiveBusbarTab = 24 THEN
    dwTelemetryReg04_Laser := dwTelemetryReg04_Laser OR 16#00001000; (* BIT 12: Final Busbar Tab #24 Active *)
END_IF;

dwTelemetryReg05_Dispense := 16#00000000;
IF bCmdDispenseValveOpen THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000001; (* BIT 00: Static Mixer Needle Valve Open *)
END_IF;
IF bCmdRobotStartPath THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000002; (* BIT 01: 6-Axis Robot Dispense Path Triggered *)
END_IF;
IF bRobotDispenseAck THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000004; (* BIT 02: 6-Axis Robot Path Handshake Active *)
END_IF;
IF bRobotPathComplete THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000008; (* BIT 03: 6-Axis Robot Path Complete *)
END_IF;
IF bRobotInHomePos THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000010; (* BIT 04: 6-Axis Robot Safe Home Position *)
END_IF;
IF bCmdRobotHoldMotion THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000020; (* BIT 05: 6-Axis Robot Motion Hold Active *)
END_IF;
IF bCmdClampLockSolenoid THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000040; (* BIT 06: Module Clamp Lock Solenoid Energized *)
END_IF;
IF lrVotedClampPos_mm >= 41.5 THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000080; (* BIT 07: Module Clamp LVDT Locked *)
END_IF;
IF lrVotedClampForce_kN >= 11.5 THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000100; (* BIT 08: Module Clamp Force Verified *)
END_IF;
IF ABS(lrMixRatioError_pct) <= 2.0 THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000200; (* BIT 09: 1:1 Volumetric Mix Ratio Nominal *)
END_IF;
IF lrCmdNozzleHeater_pct > 5.0 THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000400; (* BIT 10: Nozzle Thermal Conditioning Heating *)
END_IF;
IF bCmdPurgeMixerSolvent THEN
    dwTelemetryReg05_Dispense := dwTelemetryReg05_Dispense OR 16#00000800; (* BIT 11: Static Mixer Purge Active *)
END_IF;

dwTelemetryReg06_Alarms := 16#00000000;
IF arrAlmActive[1] OR arrAlmLatched[1] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000001; (* BIT 00: ISA-18.2 Alarm Ch01 *)
END_IF;
IF arrAlmActive[2] OR arrAlmLatched[2] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000002; (* BIT 01: ISA-18.2 Alarm Ch02 *)
END_IF;
IF arrAlmActive[3] OR arrAlmLatched[3] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000004; (* BIT 02: ISA-18.2 Alarm Ch03 *)
END_IF;
IF arrAlmActive[4] OR arrAlmLatched[4] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000008; (* BIT 03: ISA-18.2 Alarm Ch04 *)
END_IF;
IF arrAlmActive[5] OR arrAlmLatched[5] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000010; (* BIT 04: ISA-18.2 Alarm Ch05 *)
END_IF;
IF arrAlmActive[6] OR arrAlmLatched[6] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000020; (* BIT 05: ISA-18.2 Alarm Ch06 *)
END_IF;
IF arrAlmActive[7] OR arrAlmLatched[7] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000040; (* BIT 06: ISA-18.2 Alarm Ch07 *)
END_IF;
IF arrAlmActive[8] OR arrAlmLatched[8] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000080; (* BIT 07: ISA-18.2 Alarm Ch08 *)
END_IF;
IF arrAlmActive[9] OR arrAlmLatched[9] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000100; (* BIT 08: ISA-18.2 Alarm Ch09 *)
END_IF;
IF arrAlmActive[10] OR arrAlmLatched[10] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000200; (* BIT 09: ISA-18.2 Alarm Ch10 *)
END_IF;
IF arrAlmActive[11] OR arrAlmLatched[11] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000400; (* BIT 10: ISA-18.2 Alarm Ch11 *)
END_IF;
IF arrAlmActive[12] OR arrAlmLatched[12] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00000800; (* BIT 11: ISA-18.2 Alarm Ch12 *)
END_IF;
IF arrAlmActive[13] OR arrAlmLatched[13] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00001000; (* BIT 12: ISA-18.2 Alarm Ch13 *)
END_IF;
IF arrAlmActive[14] OR arrAlmLatched[14] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00002000; (* BIT 13: ISA-18.2 Alarm Ch14 *)
END_IF;
IF arrAlmActive[15] OR arrAlmLatched[15] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00004000; (* BIT 14: ISA-18.2 Alarm Ch15 *)
END_IF;
IF arrAlmActive[16] OR arrAlmLatched[16] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00008000; (* BIT 15: ISA-18.2 Alarm Ch16 *)
END_IF;
IF arrAlmActive[17] OR arrAlmLatched[17] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00010000; (* BIT 16: ISA-18.2 Alarm Ch17 *)
END_IF;
IF arrAlmActive[18] OR arrAlmLatched[18] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00020000; (* BIT 17: ISA-18.2 Alarm Ch18 *)
END_IF;
IF arrAlmActive[19] OR arrAlmLatched[19] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00040000; (* BIT 18: ISA-18.2 Alarm Ch19 *)
END_IF;
IF arrAlmActive[20] OR arrAlmLatched[20] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00080000; (* BIT 19: ISA-18.2 Alarm Ch20 *)
END_IF;
IF arrAlmActive[21] OR arrAlmLatched[21] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00100000; (* BIT 20: ISA-18.2 Alarm Ch21 *)
END_IF;
IF arrAlmActive[22] OR arrAlmLatched[22] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00200000; (* BIT 21: ISA-18.2 Alarm Ch22 *)
END_IF;
IF arrAlmActive[23] OR arrAlmLatched[23] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00400000; (* BIT 22: ISA-18.2 Alarm Ch23 *)
END_IF;
IF arrAlmActive[24] OR arrAlmLatched[24] THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#00800000; (* BIT 23: ISA-18.2 Alarm Ch24 *)
END_IF;
IF bAnyCriticalAlarmP1 THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#10000000; (* BIT 28: Any Priority 1 Critical Alarm *)
END_IF;
IF bAnyHighAlarmP2 THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#20000000; (* BIT 29: Any Priority 2 High Alarm *)
END_IF;
IF iActiveAlarmCount > 0 THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#40000000; (* BIT 30: At Least One Active Alarm *)
END_IF;
IF bAlarmAckAll THEN
    dwTelemetryReg06_Alarms := dwTelemetryReg06_Alarms OR 16#80000000; (* BIT 31: Global Alarm Ack Pulse *)
END_IF;

dwTelemetryReg07_Safety := 16#00000000;
IF bSifEStopOk THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000001; (* BIT 00: SIF E-Stop Dual-Channel OK *)
END_IF;
IF bSifDoorOk THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000002; (* BIT 01: SIF Laser Enclosure Guard Door OK *)
END_IF;
IF bSifCurtainOk THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000004; (* BIT 02: SIF OSSD Light Curtain Clear *)
END_IF;
IF bSifShutterEdmOk THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000008; (* BIT 03: SIF Laser Shutter EDM Consistent *)
END_IF;
IF bSifBeamTrapOk THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000010; (* BIT 04: SIF Class 4 Beam Trap Continuity OK *)
END_IF;
IF bSifPneumaticSafeOk THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000020; (* BIT 05: SIF Pneumatic Exhaust Dump EDM OK *)
END_IF;
IF bSafetyRobotStoActive THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000040; (* BIT 06: 6-Axis Robot STO Active *)
END_IF;
IF bSifChannelFault THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000080; (* BIT 07: SIF Dual-Channel Discrepancy Fault *)
END_IF;
IF bSafetyTripLatched THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000100; (* BIT 08: Cat 4 PL e Safety Trip Latched *)
END_IF;
IF bSafetyResetRequired THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000200; (* BIT 09: Keyed Safety Reset Required *)
END_IF;
IF bLaserInterlockPermissive THEN
    dwTelemetryReg07_Safety := dwTelemetryReg07_Safety OR 16#00000400; (* BIT 10: Combined Class 4 Safety Permissive *)
END_IF;

dwTelemetryReg08_SpcOee := 16#00000000;
IF lrSpcKeyholeCpk >= 1.67 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000001; (* BIT 00: Keyhole Depth Capable Cpk >= 1.67 *)
END_IF;
IF lrSpcEnergyCpk >= 1.67 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000002; (* BIT 01: Pulse Energy Capable Cpk >= 1.67 *)
END_IF;
IF lrSpcBeadMassCpk >= 1.67 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000004; (* BIT 02: Gap Filler Mass Capable Cpk >= 1.67 *)
END_IF;
IF lrSpcMixRatioCpk >= 1.67 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000008; (* BIT 03: A:B Mix Ratio Capable Cpk >= 1.67 *)
END_IF;
IF lrSpcMeltTempCpk >= 1.67 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000010; (* BIT 04: Melt Pool Temp Capable Cpk >= 1.67 *)
END_IF;
IF lrSpcClampForceCpk >= 1.67 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000020; (* BIT 05: Clamp Force Capable Cpk >= 1.67 *)
END_IF;
IF bSpcWesternElectricAlert THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000040; (* BIT 06: Western Electric SPC Drift Alert *)
END_IF;
IF iSpcSampleCount >= 50 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000080; (* BIT 07: 50-Module Rolling Window Full *)
END_IF;
IF lrOeePercentage_pct >= 85.0 THEN
    dwTelemetryReg08_SpcOee := dwTelemetryReg08_SpcOee OR 16#00000100; (* BIT 08: World-Class OEE >= 85% *)
END_IF;

END_FUNCTION_BLOCK
