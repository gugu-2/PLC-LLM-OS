FUNCTION_BLOCK FB_Electronics_SMT_StencilPrinter_ClosedLoopSPI
(* ============================================================================ *)
(* MODULE      : FB_Electronics_SMT_StencilPrinter_ClosedLoopSPI               *)
(* DOMAIN      : Electronics & Semiconductor Packaging - High-Speed SMT Printing*)
(* STANDARD    : IEC 61131-3 Ed.3 Structured Text / ISA-88 / ISA-18.2 / PL e    *)
(* ARCHITECTURE: 2oo3 TMR + 8x8 State-Space + N=8 MPC + 17-State PackML + SPC   *)
(* ASSET       : Dual-Lane SMT Stencil Printer with Closed-Loop 3D SPI Auto-Trim*)
(* PERFORMANCE : <0.5 [um] Alignment, 0-250 [N] Squeegee Downforce, Thixotropic *)
(*               Viscosity Observer, Multi-Stage Under-Stencil Wiper (USW)      *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Master PLC Clock, Mode Commands & PackML Operator Interface --- *)
    bEnable                     : BOOL := FALSE;    (* Master FB enable command [-] *)
    rCycleTime_ms               : LREAL := 0.50;    (* Deterministic PLC scan period [ms] *)
    bCmdStart                   : BOOL := FALSE;    (* PackML operator Start command [-] *)
    bCmdStop                    : BOOL := FALSE;    (* PackML operator Stop command [-] *)
    bCmdHold                    : BOOL := FALSE;    (* PackML operator Hold command [-] *)
    bCmdUnhold                  : BOOL := FALSE;    (* PackML operator Unhold command [-] *)
    bCmdSuspend                 : BOOL := FALSE;    (* PackML operator Suspend command [-] *)
    bCmdUnsuspend               : BOOL := FALSE;    (* PackML operator Unsuspend command [-] *)
    bCmdReset                   : BOOL := FALSE;    (* PackML operator Reset command [-] *)
    bCmdAbort                   : BOOL := FALSE;    (* PackML operator Abort command [-] *)
    bCmdClear                   : BOOL := FALSE;    (* PackML operator Clear fault command [-] *)
    bAutoMode                   : BOOL := TRUE;     (* TRUE=Closed-Loop MPC Auto, FALSE=Manual Trim [-] *)
    bAlarmAckAll                : BOOL := FALSE;    (* ANSI/ISA-18.2 global alarm acknowledge [-] *)
    bSpcResetStats              : BOOL := FALSE;    (* Reset 50-board SPC circular buffers [-] *)
    bLane1Active                : BOOL := TRUE;     (* Enable Lane 1 conveyor transport [-] *)
    bLane2Active                : BOOL := TRUE;     (* Enable Lane 2 conveyor transport [-] *)

    (* --- Recipe & Process Setpoints --- *)
    rSpSqueegeeDownforce_N      : LREAL := 85.0;    (* Squeegee target print downforce 10..250 [N] *)
    rSpPrintSpeed_mms           : LREAL := 60.0;    (* Squeegee traverse print velocity 10..250 [mm/s] *)
    rSpPrintAngle_deg           : LREAL := 60.0;    (* Motorized squeegee attack angle 45..65 [deg] *)
    rSpSeparationSpeed_ums      : LREAL := 500.0;   (* Stencil peeling separation speed 50..5000 [um/s] *)
    rSpSeparationDistance_mm    : LREAL := 3.0;     (* Slow separation peel stroke distance [mm] *)
    rSpFastSeparationSpeed_mms  : LREAL := 25.0;    (* Fast descent velocity after peeling [mm/s] *)
    rSpStencilSnapOff_mm        : LREAL := 0.0;     (* Stencil on-contact print gap offset [mm] *)
    rSpBoardClampPress_bar      : LREAL := 4.2;     (* Pneumatic side snugger clamp pressure [bar] *)
    rSpNestVacuum_mbar          : LREAL := -720.0;  (* PCB backup pin vacuum table hold-down [mbar] *)
    rSpWiperVacuum_mbar         : LREAL := -350.0;  (* Under-stencil cleaning vacuum suction [mbar] *)
    rSpSolventPress_bar         : LREAL := 2.2;     (* Wiper solvent injection pressure [bar] *)
    rSpTargetPasteRollDia_mm    : LREAL := 15.0;    (* Target solder paste bead roll diameter [mm] *)
    rSpMaxIdleTimeBeforeKnead_s : LREAL := 300.0;   (* Max printer idle time before knead routine [s] *)
    iSpWiperFrequency_boards    : INT := 5;         (* Wipe cycle execution frequency [boards] *)
    iSpWiperMode                : INT := 3;         (* 1=Dry, 2=Wet-Vacuum, 3=Wet-Vacuum-Dry [-] *)
    rSpWiperStrokeSpeed_mms     : LREAL := 40.0;    (* Under-stencil wiper traverse velocity [mm/s] *)
    rSpWiperPaperFeed_mm        : LREAL := 15.0;    (* Wiper paper advance length per wash cycle [mm] *)

    (* --- Downstream 3D SPI Closed-Loop Interface (IPC-CFX / Hermes) --- *)
    bSpiDataValid               : BOOL := FALSE;    (* Downstream 3D SPI valid telemetry strobe [-] *)
    rSpiVolumePercent           : LREAL := 102.5;   (* Mean solder paste deposit volume percent [%] *)
    rSpiHeight_um               : LREAL := 122.0;   (* Mean solder paste deposit height [um] *)
    rSpiAreaPercent             : LREAL := 99.8;    (* Mean solder paste deposit coverage area [%] *)
    rSpiOffsetX_um              : LREAL := 1.20;    (* Measured global solder paste X offset [um] *)
    rSpiOffsetY_um              : LREAL := -0.85;   (* Measured global solder paste Y offset [um] *)
    rSpiOffsetTheta_urad        : LREAL := 4.50;    (* Measured global solder paste yaw rotation [urad] *)
    bSpiBridgeDetected          : BOOL := FALSE;    (* 3D SPI solder bridging fault flag [-] *)
    bSpiApertureClogDetected    : BOOL := FALSE;    (* 3D SPI insufficient volume / stencil clog flag [-] *)

    (* --- Sensor Triad 1: Squeegee Front Downforce Load Cells [N] --- *)
    rSqueegeeForceFront_ChA_N   : LREAL := 0.0;     (* Front squeegee load cell Ch A [N] *)
    rSqueegeeForceFront_ChB_N   : LREAL := 0.0;     (* Front squeegee load cell Ch B [N] *)
    rSqueegeeForceFront_ChC_N   : LREAL := 0.0;     (* Front squeegee load cell Ch C [N] *)

    (* --- Sensor Triad 2: Squeegee Rear Downforce Load Cells [N] --- *)
    rSqueegeeForceRear_ChA_N    : LREAL := 0.0;     (* Rear squeegee load cell Ch A [N] *)
    rSqueegeeForceRear_ChB_N    : LREAL := 0.0;     (* Rear squeegee load cell Ch B [N] *)
    rSqueegeeForceRear_ChC_N    : LREAL := 0.0;     (* Rear squeegee load cell Ch C [N] *)

    (* --- Sensor Triad 3: Under-Stencil Wiper Vacuum Transducers [mbar] --- *)
    rWiperVac_ChA_mbar          : LREAL := 0.0;     (* Under-stencil wiper vacuum sensor Ch A [mbar] *)
    rWiperVac_ChB_mbar          : LREAL := 0.0;     (* Under-stencil wiper vacuum sensor Ch B [mbar] *)
    rWiperVac_ChC_mbar          : LREAL := 0.0;     (* Under-stencil wiper vacuum sensor Ch C [mbar] *)

    (* --- Sensor Triad 4: Solvent Delivery Pressure / Nest Vacuum [bar / mbar] --- *)
    rSolventPress_ChA_bar       : LREAL := 0.0;     (* Solvent line pressure transducer Ch A [bar] *)
    rSolventPress_ChB_bar       : LREAL := 0.0;     (* Solvent line pressure transducer Ch B [bar] *)
    rSolventPress_ChC_bar       : LREAL := 0.0;     (* Solvent line pressure transducer Ch C [bar] *)

    (* --- Machine Vision Alignment Dual-Camera Feedback --- *)
    bPcbFidCaptured             : BOOL := FALSE;    (* Machine vision PCB fiducial capture valid [-] *)
    bStencilFidCaptured         : BOOL := FALSE;    (* Machine vision stencil fiducial capture valid [-] *)
    rCamPcbFid1_X_um            : LREAL := 0.0;     (* Look-down camera PCB fiducial 1 X pos [um] *)
    rCamPcbFid1_Y_um            : LREAL := 0.0;     (* Look-down camera PCB fiducial 1 Y pos [um] *)
    rCamPcbFid2_X_um            : LREAL := 0.0;     (* Look-down camera PCB fiducial 2 X pos [um] *)
    rCamPcbFid2_Y_um            : LREAL := 0.0;     (* Look-down camera PCB fiducial 2 Y pos [um] *)
    rCamStencilFid1_X_um        : LREAL := 0.0;     (* Look-up camera stencil fiducial 1 X pos [um] *)
    rCamStencilFid1_Y_um        : LREAL := 0.0;     (* Look-up camera stencil fiducial 1 Y pos [um] *)
    rCamStencilFid2_X_um        : LREAL := 0.0;     (* Look-up camera stencil fiducial 2 X pos [um] *)
    rCamStencilFid2_Y_um        : LREAL := 0.0;     (* Look-up camera stencil fiducial 2 Y pos [um] *)

    (* --- Environmental, Paste Rheology & Physical Position Sensors --- *)
    rPasteRollDia_mm            : LREAL := 15.0;    (* Laser profile paste roll diameter [mm] *)
    rAmbientTemp_degC           : LREAL := 23.5;    (* Enclosure internal temperature [deg C] *)
    rAmbientHumidity_pct        : LREAL := 45.0;    (* Enclosure relative humidity [%] *)
    rWiperPaperRollRemain_pct   : LREAL := 85.0;    (* Wiper paper roll remaining capacity [%] *)
    rSolventLevel_pct           : LREAL := 90.0;    (* Cleaning solvent reservoir level [%] *)
    rSqueegeePos_mm             : LREAL := 0.0;     (* Squeegee linear drive position [mm] *)
    rZLiftTablePos_mm           : LREAL := 0.0;     (* Z-axis lift table vertical position [mm] *)
    rLane1BoardInPosSensor      : BOOL := FALSE;    (* Lane 1 optical board-in-position sensor [-] *)
    rLane2BoardInPosSensor      : BOOL := FALSE;    (* Lane 2 optical board-in-position sensor [-] *)

    (* --- Dual-Channel ISO 13849-1 Cat 4 PL e Safety System Inputs --- *)
    bSafetyEStop_ChA            : BOOL := TRUE;     (* Emergency Stop push-button loop Ch A [-] *)
    bSafetyEStop_ChB            : BOOL := TRUE;     (* Emergency Stop push-button loop Ch B [-] *)
    bSafetyLightCurtainLane1_ChA: BOOL := TRUE;     (* Conveyor Lane 1 light curtain OSSD1 [-] *)
    bSafetyLightCurtainLane1_ChB: BOOL := TRUE;     (* Conveyor Lane 1 light curtain OSSD2 [-] *)
    bSafetyLightCurtainLane2_ChA: BOOL := TRUE;     (* Conveyor Lane 2 light curtain OSSD1 [-] *)
    bSafetyLightCurtainLane2_ChB: BOOL := TRUE;     (* Conveyor Lane 2 light curtain OSSD2 [-] *)
    bSafetyHoodGuard_ChA        : BOOL := TRUE;     (* Safety interlock hood top cover Ch A [-] *)
    bSafetyHoodGuard_ChB        : BOOL := TRUE;     (* Safety interlock hood top cover Ch B [-] *)
    bSafetyEdm_Feedback         : BOOL := TRUE;     (* External Device Monitoring contactor feedback [-] *)
END_VAR

VAR_OUTPUT
    (* --- Motion Actuator & Servo Commands --- *)
    rCmdSqueegeeFrontForce_N    : LREAL := 0.0;     (* Proportional valve command Front Squeegee [N] *)
    rCmdSqueegeeRearForce_N     : LREAL := 0.0;     (* Proportional valve command Rear Squeegee [N] *)
    rCmdSqueegeeVelocity_mms    : LREAL := 0.0;     (* Squeegee traverse drive velocity setpoint [mm/s] *)
    rCmdSqueegeeAngle_deg       : LREAL := 60.0;    (* Motorized blade attack angle command [deg] *)
    rCmdZLiftVelocity_ums       : LREAL := 0.0;     (* Z-axis lift table peeling velocity command [um/s] *)
    rCmdZLiftTargetPos_mm       : LREAL := 0.0;     (* Z-axis lift table target position [mm] *)
    rCmdUvwStageX_um            : LREAL := 0.0;     (* Fine UVW alignment stage X target [um] *)
    rCmdUvwStageY_um            : LREAL := 0.0;     (* Fine UVW alignment stage Y target [um] *)
    rCmdUvwStageTheta_urad      : LREAL := 0.0;     (* Fine UVW alignment stage Theta target [urad] *)

    (* --- Under-Stencil Cleaning Actuator Commands --- *)
    rCmdWiperVacuumVfd_pct      : LREAL := 0.0;     (* Under-stencil cleaning vacuum blower command [%] *)
    bCmdSolventPumpEnable       : BOOL := FALSE;    (* Cleaning solvent injection pump run command [-] *)
    rCmdSolventFlow_mlmin       : LREAL := 0.0;     (* Cleaning solvent metering flow command [ml/min] *)
    rCmdWiperTrolleyVel_mms     : LREAL := 0.0;     (* Wiper carriage traverse velocity [mm/s] *)
    bCmdWiperPaperAdvance       : BOOL := FALSE;    (* Wiper indexing motor paper advance pulse [-] *)

    (* --- Dual-Lane Conveyor & Tooling Nest Actuator Commands --- *)
    bCmdLane1ConveyorRun        : BOOL := FALSE;    (* Lane 1 conveyor motor run forward [-] *)
    rCmdLane1ConveyorSpeed_mms  : LREAL := 0.0;     (* Lane 1 conveyor belt velocity [mm/s] *)
    bCmdLane1ClampClose         : BOOL := FALSE;    (* Lane 1 pneumatic edge snugger clamp [-] *)
    bCmdLane1NestVacuumOn       : BOOL := FALSE;    (* Lane 1 backup tooling nest vacuum valve [-] *)
    bCmdLane2ConveyorRun        : BOOL := FALSE;    (* Lane 2 conveyor motor run forward [-] *)
    rCmdLane2ConveyorSpeed_mms  : LREAL := 0.0;     (* Lane 2 conveyor belt velocity [mm/s] *)
    bCmdLane2ClampClose         : BOOL := FALSE;    (* Lane 2 pneumatic edge snugger clamp [-] *)
    bCmdLane2NestVacuumOn       : BOOL := FALSE;    (* Lane 2 backup tooling nest vacuum valve [-] *)

    (* --- Auto Solder Paste Replenishment Actuator Commands --- *)
    bCmdPasteDispenserRun       : BOOL := FALSE;    (* Auto paste dispenser stepper run command [-] *)
    rCmdPasteDoseVolume_mg      : LREAL := 0.0;     (* Auto paste dispenser target dose [mg] *)
    bPasteReplenishAlarm        : BOOL := FALSE;    (* Paste cartridge empty / replenishment alarm [-] *)

    (* --- PackML FSM & Cycle Execution Status --- *)
    iPackMLState                : INT := 1;         (* PackML state enumeration 0..17 [-] *)
    sPackMLState                : STRING[32] := 'UNDEFINED'; (* PackML human-readable state string [-] *)
    iPrintSequenceStep          : INT := 0;         (* Execute sub-step sequencer index 0..15 [-] *)
    bReadyToPrint               : BOOL := FALSE;    (* Ready to receive PCB and print [-] *)
    bPrintingActive             : BOOL := FALSE;    (* Stencil printing stroke in progress [-] *)
    bCycleCompleted             : BOOL := FALSE;    (* Print cycle finished successfully pulse [-] *)
    rCurrentCycleTime_s         : LREAL := 0.0;     (* Total elapsed print cycle duration [s] *)
    diTotalBoardsPrinted        : DINT := 0;        (* Total board production counter [boards] *)

    (* --- Cyber-Physical State & Rheology Estimates --- *)
    rEstPasteViscosity_Pas      : LREAL := 195.0;   (* Estimated thixotropic solder paste viscosity [Pa.s] *)
    rEstPasteShearRate_s1       : LREAL := 120.0;   (* Estimated shear strain rate under squeegee [1/s] *)
    rEstPasteRollingDrag_N      : LREAL := 12.5;    (* Estimated paste roll dynamic resistance [N] *)
    rEstSpiCorrOffsetX_um       : LREAL := 0.0;     (* Filtered 3D SPI closed-loop X offset trim [um] *)
    rEstSpiCorrOffsetY_um       : LREAL := 0.0;     (* Filtered 3D SPI closed-loop Y offset trim [um] *)
    rEstSpiCorrOffsetTheta_urad : LREAL := 0.0;     (* Filtered 3D SPI closed-loop Theta offset [urad] *)

    (* --- 50-Board Rolling Statistical Process Control (SPC) Metrics --- *)
    rSpcMeanVolume_pct          : LREAL := 100.0;   (* 50-board rolling mean paste volume [%] *)
    rSpcStdDevVolume_pct        : LREAL := 3.20;    (* 50-board rolling standard deviation volume [%] *)
    rSpcCpkVolume               : LREAL := 1.85;    (* 50-board process capability index Cpk volume [-] *)
    rSpcCpkHeight               : LREAL := 1.78;    (* 50-board process capability index Cpk height [-] *)
    rSpcCpkDownforce            : LREAL := 1.92;    (* 50-board process capability index Cpk force [-] *)
    rSpcCpkAlignX               : LREAL := 2.05;    (* 50-board process capability index Cpk align X [-] *)
    rSpcCpkAlignY               : LREAL := 2.01;    (* 50-board process capability index Cpk align Y [-] *)

    (* --- 32-Bit Bit-Packed Telemetry, Alarm & Safety Registers --- *)
    bAlarmActive                : BOOL := FALSE;    (* Process alarm active summary [-] *)
    bAlarmTripEmergency         : BOOL := FALSE;    (* Critical trip emergency alarm active [-] *)
    bSafetyStoRelease           : BOOL := FALSE;    (* Category 4 PL e Safe Torque Off permit [-] *)
    bSafetyContactorRelease     : BOOL := FALSE;    (* Safety relay master contactor power permit [-] *)
    bSafetyZoneHealthy          : BOOL := FALSE;    (* All safety interlocks and curtains healthy [-] *)
    dwDeviceStatus              : DWORD := 16#00000000; (* 32-bit device operational telemetry [-] *)
    dwAlarmSummaryWord1         : DWORD := 16#00000000; (* 32-bit ISA-18.2 process alarms bitfield 1 [-] *)
    dwAlarmSummaryWord2         : DWORD := 16#00000000; (* 32-bit ISA-18.2 process alarms bitfield 2 [-] *)
    dwSafetyStatusWord          : DWORD := 16#00000000; (* 32-bit ISO 13849-1 safety diagnostics [-] *)
    dwSpcStatusWord             : DWORD := 16#00000000; (* 32-bit SPC capability and Nelson alarm status [-] *)
    dwLane1Status               : DWORD := 16#00000000; (* 32-bit Lane 1 conveyor & clamp bitfield [-] *)
    dwLane2Status               : DWORD := 16#00000000; (* 32-bit Lane 2 conveyor & clamp bitfield [-] *)
    dwMpcDiagStatus             : DWORD := 16#00000000; (* 32-bit MPC solver diagnostics & active bounds [-] *)
END_VAR

VAR
    (* ======================================================================== *)
    (* INTERNAL STATE VARIABLES: MATRICES, OBSERVERS, MPC & CONTROLLERS        *)
    (* ======================================================================== *)
    bMatricesInitialized        : BOOL := FALSE;    (* State-space matrices initialized flag [-] *)
    rDt_s                       : LREAL := 0.0005;  (* PLC cycle period converted to seconds [s] *)
    A_Sys                       : ARRAY[0..7, 0..7] OF LREAL; (* Discrete state transition matrix A (8x8) *)
    B_Sys                       : ARRAY[0..7, 0..5] OF LREAL; (* Discrete input coupling matrix B (8x6) *)
    C_Sys                       : ARRAY[0..7, 0..7] OF LREAL; (* Discrete output observation matrix C (8x8) *)
    D_Sys                       : ARRAY[0..7, 0..5] OF LREAL; (* Discrete direct feedthrough matrix D (8x6) *)
    L_Obs                       : ARRAY[0..7, 0..7] OF LREAL; (* Luenberger observer innovation gain (8x8) *)

    (* State Vector x[0..7] and Measurements y[0..7]: *)
    (*   x[0]: Front Squeegee Downforce [N]         y[0]: TMR Front Force [N] *)
    (*   x[1]: Rear Squeegee Downforce [N]          y[1]: TMR Rear Force [N] *)
    (*   x[2]: Squeegee Print Velocity [mm/s]       y[2]: Squeegee Linear Speed [mm/s] *)
    (*   x[3]: Z-Lift Separation Speed [um/s]       y[3]: Z-Lift Table Speed [um/s] *)
    (*   x[4]: PCB-Stencil Align X Residual [um]    y[4]: Vision+SPI X Offset [um] *)
    (*   x[5]: PCB-Stencil Align Y Residual [um]    y[5]: Vision+SPI Y Offset [um] *)
    (*   x[6]: Solder Paste Viscosity Dev [Pa.s]    y[6]: Rheometer / Model Dev [Pa.s] *)
    (*   x[7]: Under-Stencil Vacuum Level [mbar]    y[7]: TMR Wiper Vacuum [mbar] *)
    x_State                     : ARRAY[0..7] OF LREAL; (* Estimated continuous state vector *)
    x_HatNext                   : ARRAY[0..7] OF LREAL; (* Observer one-step lookahead vector *)
    y_Meas                      : ARRAY[0..7] OF LREAL; (* Actual observed output vector *)
    y_Pred                      : ARRAY[0..7] OF LREAL; (* Model predicted output vector *)
    y_Innov                     : ARRAY[0..7] OF LREAL; (* Innovation / residual vector y - y_hat *)

    (* Input Control Vector u[0..5]: *)
    (*   u[0]: Front Pressure Valve Command [N]     u[3]: Z-Lift Separation Velocity [um/s] *)
    (*   u[1]: Rear Pressure Valve Command [N]      u[4]: UVW Align Stage Correction [um] *)
    (*   u[2]: Squeegee Traverse Drive Command [mm/s] u[5]: Wiper Vacuum Blower Command [%] *)
    u_Control                   : ARRAY[0..5] OF LREAL; (* Current cycle control input vector *)
    u_Prev                      : ARRAY[0..5] OF LREAL; (* Previous cycle control input vector *)

    (* Dynamic Dynamic Reference Trajectories for MPC: *)
    rDynamicRefFrontForce_N     : LREAL := 0.0;       (* Dynamic reference target front force [N] *)
    rDynamicRefRearForce_N      : LREAL := 0.0;       (* Dynamic reference target rear force [N] *)
    rDynamicRefSpeed_mms        : LREAL := 0.0;       (* Dynamic reference traverse speed [mm/s] *)
    rDynamicRefSepSpeed_ums     : LREAL := 0.0;       (* Dynamic reference peel speed [um/s] *)
    rDynamicRefVac_mbar         : LREAL := 0.0;       (* Dynamic reference wiper vacuum [mbar] *)

    (* --- Model Predictive Control (MPC) Cost Matrices & Horizons (N=8) --- *)
    Q_MPC                       : ARRAY[0..7, 0..7] OF LREAL; (* State quadratic penalty matrix (8x8) *)
    R_MPC                       : ARRAY[0..5, 0..5] OF LREAL; (* Input quadratic penalty matrix (6x6) *)
    P_MPC                       : ARRAY[0..7, 0..7] OF LREAL; (* Terminal Riccati penalty matrix (8x8) *)
    x_Pred                      : ARRAY[0..8, 0..7] OF LREAL; (* Forward predicted state rollout N=8 *)
    u_Horiz                     : ARRAY[0..7, 0..5] OF LREAL; (* Receding control horizon trajectories *)
    x_Ref                       : ARRAY[0..7] OF LREAL;       (* Dynamic reference target state vector *)
    arrMpcErr                   : ARRAY[0..8, 0..7] OF LREAL; (* Horizon state tracking error e[k] *)
    lambda_Costate              : ARRAY[0..8, 0..7] OF LREAL; (* Backward adjoint costates lambda[k] *)
    arrMpcGrad                  : ARRAY[0..7, 0..5] OF LREAL; (* Analytical control gradient dJ/du *)
    u_Min                       : ARRAY[0..5] OF LREAL;       (* Lower actuator box constraints *)
    u_Max                       : ARRAY[0..5] OF LREAL;       (* Upper actuator box constraints *)
    deltaU_Max                  : ARRAY[0..5] OF LREAL;       (* Actuator maximum slew rate limits *)
    rMpcStepSize                : LREAL := 0.024;             (* Projected gradient descent step alpha *)
    rMpcAlphaEff                : LREAL := 0.024;             (* Effective adaptive gradient step size *)
    rMpcCostCurr                : LREAL := 0.0;               (* Current total predicted horizon cost *)
    rMpcStageCost               : LREAL := 0.0;               (* Temporary stage cost accumulator *)
    rMpcTermCost                : LREAL := 0.0;               (* Temporary terminal cost accumulator *)

    (* --- 2oo3 Triple Modular Redundancy (TMR) Sensor Structures --- *)
    (* Triads: 0=Squeegee Front, 1=Squeegee Rear, 2=Wiper Vacuum, 3=Solvent Press *)
    arrTmrChA                   : ARRAY[0..3] OF LREAL;       (* Input channel A buffer per triad *)
    arrTmrChB                   : ARRAY[0..3] OF LREAL;       (* Input channel B buffer per triad *)
    arrTmrChC                   : ARRAY[0..3] OF LREAL;       (* Input channel C buffer per triad *)
    arrTmrRangeMin              : ARRAY[0..3] OF LREAL;       (* Lower plausible physical limit *)
    arrTmrRangeMax              : ARRAY[0..3] OF LREAL;       (* Upper plausible physical limit *)
    arrTmrTol                   : ARRAY[0..3] OF LREAL;       (* Allowable discrepancy tolerance *)
    bTmrOorA                    : BOOL := FALSE;              (* Channel A out-of-range flag *)
    bTmrOorB                    : BOOL := FALSE;              (* Channel B out-of-range flag *)
    bTmrOorC                    : BOOL := FALSE;              (* Channel C out-of-range flag *)
    rTmrDiffAB                  : LREAL := 0.0;               (* Absolute pairwise difference A-B *)
    rTmrDiffBC                  : LREAL := 0.0;               (* Absolute pairwise difference B-C *)
    rTmrDiffAC                  : LREAL := 0.0;               (* Absolute pairwise difference A-C *)
    arrTmrDiscTimerAB_ms        : ARRAY[0..3] OF LREAL;       (* Discrepancy accumulation timer AB [ms] *)
    arrTmrDiscTimerBC_ms        : ARRAY[0..3] OF LREAL;       (* Discrepancy accumulation timer BC [ms] *)
    arrTmrDiscTimerAC_ms        : ARRAY[0..3] OF LREAL;       (* Discrepancy accumulation timer AC [ms] *)
    rTmrDiscLimit_ms            : LREAL := 50.0;              (* Fault latching debounce threshold [ms] *)
    bTmrLatchedDiscAB           : BOOL := FALSE;              (* Latched discrepancy A-B *)
    bTmrLatchedDiscBC           : BOOL := FALSE;              (* Latched discrepancy B-C *)
    bTmrLatchedDiscAC           : BOOL := FALSE;              (* Latched discrepancy A-C *)
    arrTmrFaultA                : ARRAY[0..3] OF BOOL;        (* Fault latched channel A *)
    arrTmrFaultB                : ARRAY[0..3] OF BOOL;        (* Fault latched channel B *)
    arrTmrFaultC                : ARRAY[0..3] OF BOOL;        (* Fault latched channel C *)
    arrTmrDiscrepancyAlarm      : ARRAY[0..3] OF BOOL;        (* Discrepancy alarm active per triad *)
    iTmrHealthyCnt              : INT := 3;                   (* Healthy channel count 0..3 *)
    rVotedVal                   : ARRAY[0..3] OF LREAL;       (* Voted 2oo3 median output value *)
    rVotedSqueegeeForceFront_N  : LREAL := 0.0;               (* Voted front squeegee force [N] *)
    rVotedSqueegeeForceRear_N   : LREAL := 0.0;               (* Voted rear squeegee force [N] *)
    rVotedWiperVac_mbar         : LREAL := 0.0;               (* Voted cleaning vacuum level [mbar] *)
    rVotedSolventPress_bar      : LREAL := 0.0;               (* Voted solvent delivery pressure [bar] *)

    (* --- Solder Paste Rheology Observer & Thixotropic State --- *)
    rPasteYieldStress_Pa        : LREAL := 85.0;  (* Herschel-Bulkley initial yield stress tau_0 [Pa] *)
    rPasteConsistency_K         : LREAL := 32.5;  (* Consistency coefficient K [Pa.s^n] *)
    rPasteFlowIndex_n           : LREAL := 0.42;  (* Pseudoplastic shear-thinning exponent n [-] *)
    rPasteThixRecoveryRate      : LREAL := 0.005; (* Structural thixotropic rebuilding rate [1/s] *)
    rPasteThixBreakdownRate     : LREAL := 0.045; (* Shear-induced viscosity breakdown rate [1/s] *)
    rPasteStructureParam        : LREAL := 0.85;  (* Thixotropic structural parameter lambda 0..1 *)
    rPrinterIdleTimer_s         : LREAL := 0.0;   (* Cumulative printer idle duration timer [s] *)
    bNeedKneadingCycle          : BOOL := FALSE;  (* Solder paste cold / restiffened flag [-] *)
    iKneadingStrokesDone        : INT := 0;       (* Squeegee dummy kneading strokes completed *)

    (* --- Downstream 3D SPI Closed-Loop Recursive Offset Filter --- *)
    rSpiFilteredOffsetX_um      : LREAL := 0.0;   (* EWMA filtered SPI X correction trim [um] *)
    rSpiFilteredOffsetY_um      : LREAL := 0.0;   (* EWMA filtered SPI Y correction trim [um] *)
    rSpiFilteredOffsetTheta_urad: LREAL := 0.0;   (* EWMA filtered SPI Theta correction [urad] *)
    rSpiGainFactor              : LREAL := 0.35;  (* Feedback gain factor (damped auto-offset) *)
    rSpiDeadband_um             : LREAL := 0.50;  (* Deadband beneath which trim is suppressed [um] *)
    rSpiMaxCorrectionLimit_um   : LREAL := 12.0;  (* Hard clamp on SPI closed-loop correction [um] *)
    iSpiConsecutiveAnomalies    : INT := 0;       (* Outlier / abnormal SPI reading counter *)

    (* --- PackML Finite State Machine Variables (ISA-TR88.00.02) --- *)
    eState                      : INT := 0;       (* Current internal PackML state 0..17 *)
    ePrevState                  : INT := 0;       (* Previous cycle PackML state 0..17 *)
    rStateDwell_ms              : LREAL := 0.0;   (* State dwell and transition timer [ms] *)
    iSubStep                    : INT := 0;       (* Unrolled execute step sequencer 0..15 *)
    rSubStepTimer_ms            : LREAL := 0.0;   (* Execute step timer [ms] *)
    bActiveLaneIsLane1          : BOOL := TRUE;   (* Active production lane routing flag *)
    bStrokeIsForward            : BOOL := TRUE;   (* True=Front stroke (+Y), False=Rear (-Y) *)
    iBoardsSinceLastWipe        : INT := 0;       (* Production boards printed since last wash *)
    bWipeCycleRequested         : BOOL := FALSE;  (* Wiper cycle trigger latch *)
    iWiperSubStep               : INT := 0;       (* Under-stencil wiper sequence step 0..8 *)
    rWiperSubStepTimer_ms       : LREAL := 0.0;   (* Wiper sequence dwell timer [ms] *)
    rVisionAlignErrX_um         : LREAL := 0.0;   (* Vision residual error X [um] *)
    rVisionAlignErrY_um         : LREAL := 0.0;   (* Vision residual error Y [um] *)
    rVisionAlignErrTheta_urad   : LREAL := 0.0;   (* Vision residual error Theta [urad] *)
    bVisionAligned              : BOOL := FALSE;  (* Sub-micron vision fiducials aligned flag *)
    bPurgeReady                 : BOOL := TRUE;   (* Environmental cleanliness permit *)

    (* --- ANSI/ISA-18.2 Process Alarm Matrix Structures (24 Channels) --- *)
    arrAlmPV                    : ARRAY[0..23] OF LREAL;   (* Process Variable input per channel *)
    arrAlmHH_Lim                : ARRAY[0..23] OF LREAL;   (* High-High Trip Limit *)
    arrAlmH_Lim                 : ARRAY[0..23] OF LREAL;   (* High Trip Limit *)
    arrAlmL_Lim                 : ARRAY[0..23] OF LREAL;   (* Low Trip Limit *)
    arrAlmLL_Lim                : ARRAY[0..23] OF LREAL;   (* Low-Low Trip Limit *)
    arrAlmDeadband              : ARRAY[0..23] OF LREAL;   (* Hysteresis deadband *)
    arrAlmOnDelay_ms            : ARRAY[0..23] OF LREAL;   (* Qualification delay setting [ms] *)
    arrAlmOffDelay_ms           : ARRAY[0..23] OF LREAL;   (* De-qualification delay setting [ms] *)
    arrAlmTimerOn_ms            : ARRAY[0..23] OF LREAL;   (* Debounce on timer [ms] *)
    arrAlmTimerOff_ms           : ARRAY[0..23] OF LREAL;   (* Debounce off timer [ms] *)
    arrAlmStateHH               : ARRAY[0..23] OF BOOL;    (* Latched active High-High state *)
    arrAlmStateH                : ARRAY[0..23] OF BOOL;    (* Latched active High state *)
    arrAlmStateL                : ARRAY[0..23] OF BOOL;    (* Latched active Low state *)
    arrAlmStateLL               : ARRAY[0..23] OF BOOL;    (* Latched active Low-Low state *)
    arrAlmUnacked               : ARRAY[0..23] OF BOOL;    (* Unacknowledged alarm flag *)
    arrAlmShelved               : ARRAY[0..23] OF BOOL;    (* Operator shelved alarm flag *)
    arrAlmPriority              : ARRAY[0..23] OF INT;     (* 1=Info, 2=Low, 3=Med, 4=High, 5=Crit *)
    bAlmRawTrip                 : BOOL := FALSE;           (* Intermediate raw trip flag *)
    bAlmRawClear                : BOOL := FALSE;           (* Intermediate raw clear flag *)
    iHighestAlarmPriority       : INT := 0;                (* Current highest active alarm priority *)
    iActiveAlarmCount           : INT := 0;                (* Total count of active alarms *)

    (* --- Rolling 50-Board Statistical Process Control (SPC) Engine --- *)
    arrSpcVol                   : ARRAY[0..49] OF LREAL;   (* Circular buffer: Paste Volume [%] *)
    arrSpcHeight                : ARRAY[0..49] OF LREAL;   (* Circular buffer: Paste Height [um] *)
    arrSpcForce                 : ARRAY[0..49] OF LREAL;   (* Circular buffer: Print Downforce [N] *)
    arrSpcAlignX                : ARRAY[0..49] OF LREAL;   (* Circular buffer: Alignment Offset X [um] *)
    arrSpcAlignY                : ARRAY[0..49] OF LREAL;   (* Circular buffer: Alignment Offset Y [um] *)
    iSpcIndex                   : INT := 0;                (* Circular buffer write head pointer *)
    iSpcSampleCount             : INT := 0;                (* Valid accumulated samples (max 50) *)
    rSpcVolSum                  : LREAL := 0.0;            (* Sum of volume samples *)
    rSpcVolSqDiff               : LREAL := 0.0;            (* Sum of squared deviations for volume *)
    rSpcHeightSum               : LREAL := 0.0;            (* Sum of height samples *)
    rSpcHeightSqDiff            : LREAL := 0.0;            (* Sum of squared deviations for height *)
    rSpcForceSum                : LREAL := 0.0;            (* Sum of force samples *)
    rSpcForceSqDiff             : LREAL := 0.0;            (* Sum of squared deviations for force *)
    rSpcAlignXSum               : LREAL := 0.0;            (* Sum of align X samples *)
    rSpcAlignXSqDiff            : LREAL := 0.0;            (* Sum of squared deviations for align X *)
    rSpcAlignYSum               : LREAL := 0.0;            (* Sum of align Y samples *)
    rSpcAlignYSqDiff            : LREAL := 0.0;            (* Sum of squared deviations for align Y *)
    bSpcNelsonRule1_Vol         : BOOL := FALSE;           (* Sample beyond 3-sigma limit *)
    bSpcNelsonRule2_Vol         : BOOL := FALSE;           (* 9 points in a row on same side of mean *)
    bSpcNelsonRule3_Vol         : BOOL := FALSE;           (* 6 points in a row continually increasing *)

    (* --- ISO 13849-1 Category 4 PL e Safety Diagnostics --- *)
    bSifGlobalLatched           : BOOL := FALSE;           (* Master safety interlock latched trip *)
    bSafetyEStopTripped         : BOOL := FALSE;           (* Emergency Stop circuit tripped *)
    bSafetyCurtainTripped       : BOOL := FALSE;           (* Light curtain penetration tripped *)
    bSafetyHoodTripped          : BOOL := FALSE;           (* Hood interlock opened during cycle *)
    bSafetyEdmFault             : BOOL := FALSE;           (* External contactor welding / EDM fault *)
    bSafetyLatchedFault         : BOOL := FALSE;           (* Permanent safety latch requiring reset *)
    rSafetyDiscrepancyTimer     : LREAL := 0.0;            (* Dual-channel cross-monitoring timer [s] *)
    rCycleTimer_s               : LREAL := 0.0;            (* Production cycle stopwatch [s] *)
    iLoopIdx                    : INT := 0;                (* General iteration loop counter *)
    jLoopIdx                    : INT := 0;                (* General iteration loop counter *)
    kLoopIdx                    : INT := 0;                (* General iteration loop counter *)
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION        *)
(* ============================================================================ *)
IF rCycleTime_ms > 0.05 THEN
    rDt_s := rCycleTime_ms * 0.001;
ELSE
    rDt_s := 0.0005;
END_IF;

(* --- Triad 0: Squeegee_Front_Force [N] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[0] := rSqueegeeForceFront_ChA_N;
arrTmrChB[0] := rSqueegeeForceFront_ChB_N;
arrTmrChC[0] := rSqueegeeForceFront_ChC_N;
arrTmrRangeMin[0] := -5.0;
arrTmrRangeMax[0] := 300.0;
arrTmrTol[0] := 4.5;

bTmrOorA := (arrTmrChA[0] < arrTmrRangeMin[0]) OR (arrTmrChA[0] > arrTmrRangeMax[0]);
bTmrOorB := (arrTmrChB[0] < arrTmrRangeMin[0]) OR (arrTmrChB[0] > arrTmrRangeMax[0]);
bTmrOorC := (arrTmrChC[0] < arrTmrRangeMin[0]) OR (arrTmrChC[0] > arrTmrRangeMax[0]);

rTmrDiffAB := ABS(arrTmrChA[0] - arrTmrChB[0]);
rTmrDiffBC := ABS(arrTmrChB[0] - arrTmrChC[0]);
rTmrDiffAC := ABS(arrTmrChA[0] - arrTmrChC[0]);

IF (rTmrDiffAB > arrTmrTol[0]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[0] := arrTmrDiscTimerAB_ms[0] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[0] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[0] := arrTmrDiscTimerAB_ms[0] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[0] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[0]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[0] := arrTmrDiscTimerBC_ms[0] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[0] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[0] := arrTmrDiscTimerBC_ms[0] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[0] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[0]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[0] := arrTmrDiscTimerAC_ms[0] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[0] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[0] := arrTmrDiscTimerAC_ms[0] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[0] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[0] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[0] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[0] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[0] := bTmrOorA;
    arrTmrFaultB[0] := bTmrOorB;
    arrTmrFaultC[0] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[0] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[0] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[0] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[0] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[0] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[0] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[0] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;

IF iTmrHealthyCnt = 3 THEN
    (* All 3 channels healthy: True 2oo3 median selection *)
    IF ((arrTmrChA[0] >= arrTmrChB[0]) AND (arrTmrChA[0] <= arrTmrChC[0])) OR
       ((arrTmrChA[0] <= arrTmrChB[0]) AND (arrTmrChA[0] >= arrTmrChC[0])) THEN
        rVotedVal[0] := arrTmrChA[0];
    ELSIF ((arrTmrChB[0] >= arrTmrChA[0]) AND (arrTmrChB[0] <= arrTmrChC[0])) OR
          ((arrTmrChB[0] <= arrTmrChA[0]) AND (arrTmrChB[0] >= arrTmrChC[0])) THEN
        rVotedVal[0] := arrTmrChB[0];
    ELSE
        rVotedVal[0] := arrTmrChC[0];
    END_IF;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1 Channel degraded: Average of 2 remaining healthy channels *)
    IF arrTmrFaultA[0] THEN
        rVotedVal[0] := (arrTmrChB[0] + arrTmrChC[0]) * 0.5;
    ELSIF arrTmrFaultB[0] THEN
        rVotedVal[0] := (arrTmrChA[0] + arrTmrChC[0]) * 0.5;
    ELSE
        rVotedVal[0] := (arrTmrChA[0] + arrTmrChB[0]) * 0.5;
    END_IF;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 2 Channels degraded: Fallback to single remaining healthy channel *)
    IF NOT arrTmrFaultA[0] THEN
        rVotedVal[0] := arrTmrChA[0];
    ELSIF NOT arrTmrFaultB[0] THEN
        rVotedVal[0] := arrTmrChB[0];
    ELSE
        rVotedVal[0] := arrTmrChC[0];
    END_IF;
ELSE
    (* All channels faulted: Safe default fallback and safety interlock trip *)
    rVotedVal[0] := 85.0;
    bSifGlobalLatched := TRUE;
END_IF;

rVotedSqueegeeForceFront_N := rVotedVal[0];

(* --- Triad 1: Squeegee_Rear_Force [N] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[1] := rSqueegeeForceRear_ChA_N;
arrTmrChB[1] := rSqueegeeForceRear_ChB_N;
arrTmrChC[1] := rSqueegeeForceRear_ChC_N;
arrTmrRangeMin[1] := -5.0;
arrTmrRangeMax[1] := 300.0;
arrTmrTol[1] := 4.5;

bTmrOorA := (arrTmrChA[1] < arrTmrRangeMin[1]) OR (arrTmrChA[1] > arrTmrRangeMax[1]);
bTmrOorB := (arrTmrChB[1] < arrTmrRangeMin[1]) OR (arrTmrChB[1] > arrTmrRangeMax[1]);
bTmrOorC := (arrTmrChC[1] < arrTmrRangeMin[1]) OR (arrTmrChC[1] > arrTmrRangeMax[1]);

rTmrDiffAB := ABS(arrTmrChA[1] - arrTmrChB[1]);
rTmrDiffBC := ABS(arrTmrChB[1] - arrTmrChC[1]);
rTmrDiffAC := ABS(arrTmrChA[1] - arrTmrChC[1]);

IF (rTmrDiffAB > arrTmrTol[1]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[1] := arrTmrDiscTimerAB_ms[1] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[1] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[1] := arrTmrDiscTimerAB_ms[1] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[1] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[1]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[1] := arrTmrDiscTimerBC_ms[1] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[1] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[1] := arrTmrDiscTimerBC_ms[1] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[1] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[1]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[1] := arrTmrDiscTimerAC_ms[1] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[1] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[1] := arrTmrDiscTimerAC_ms[1] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[1] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[1] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[1] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[1] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[1] := bTmrOorA;
    arrTmrFaultB[1] := bTmrOorB;
    arrTmrFaultC[1] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[1] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[1] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[1] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[1] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[1] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[1] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[1] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;

IF iTmrHealthyCnt = 3 THEN
    (* All 3 channels healthy: True 2oo3 median selection *)
    IF ((arrTmrChA[1] >= arrTmrChB[1]) AND (arrTmrChA[1] <= arrTmrChC[1])) OR
       ((arrTmrChA[1] <= arrTmrChB[1]) AND (arrTmrChA[1] >= arrTmrChC[1])) THEN
        rVotedVal[1] := arrTmrChA[1];
    ELSIF ((arrTmrChB[1] >= arrTmrChA[1]) AND (arrTmrChB[1] <= arrTmrChC[1])) OR
          ((arrTmrChB[1] <= arrTmrChA[1]) AND (arrTmrChB[1] >= arrTmrChC[1])) THEN
        rVotedVal[1] := arrTmrChB[1];
    ELSE
        rVotedVal[1] := arrTmrChC[1];
    END_IF;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1 Channel degraded: Average of 2 remaining healthy channels *)
    IF arrTmrFaultA[1] THEN
        rVotedVal[1] := (arrTmrChB[1] + arrTmrChC[1]) * 0.5;
    ELSIF arrTmrFaultB[1] THEN
        rVotedVal[1] := (arrTmrChA[1] + arrTmrChC[1]) * 0.5;
    ELSE
        rVotedVal[1] := (arrTmrChA[1] + arrTmrChB[1]) * 0.5;
    END_IF;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 2 Channels degraded: Fallback to single remaining healthy channel *)
    IF NOT arrTmrFaultA[1] THEN
        rVotedVal[1] := arrTmrChA[1];
    ELSIF NOT arrTmrFaultB[1] THEN
        rVotedVal[1] := arrTmrChB[1];
    ELSE
        rVotedVal[1] := arrTmrChC[1];
    END_IF;
ELSE
    (* All channels faulted: Safe default fallback and safety interlock trip *)
    rVotedVal[1] := 85.0;
    bSifGlobalLatched := TRUE;
END_IF;

rVotedSqueegeeForceRear_N := rVotedVal[1];

(* --- Triad 2: Wiper_Vacuum_Level [mbar] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[2] := rWiperVac_ChA_mbar;
arrTmrChB[2] := rWiperVac_ChB_mbar;
arrTmrChC[2] := rWiperVac_ChC_mbar;
arrTmrRangeMin[2] := -900.0;
arrTmrRangeMax[2] := 50.0;
arrTmrTol[2] := 25.0;

bTmrOorA := (arrTmrChA[2] < arrTmrRangeMin[2]) OR (arrTmrChA[2] > arrTmrRangeMax[2]);
bTmrOorB := (arrTmrChB[2] < arrTmrRangeMin[2]) OR (arrTmrChB[2] > arrTmrRangeMax[2]);
bTmrOorC := (arrTmrChC[2] < arrTmrRangeMin[2]) OR (arrTmrChC[2] > arrTmrRangeMax[2]);

rTmrDiffAB := ABS(arrTmrChA[2] - arrTmrChB[2]);
rTmrDiffBC := ABS(arrTmrChB[2] - arrTmrChC[2]);
rTmrDiffAC := ABS(arrTmrChA[2] - arrTmrChC[2]);

IF (rTmrDiffAB > arrTmrTol[2]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[2] := arrTmrDiscTimerAB_ms[2] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[2] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[2] := arrTmrDiscTimerAB_ms[2] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[2] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[2]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[2] := arrTmrDiscTimerBC_ms[2] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[2] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[2] := arrTmrDiscTimerBC_ms[2] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[2] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[2]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[2] := arrTmrDiscTimerAC_ms[2] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[2] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[2] := arrTmrDiscTimerAC_ms[2] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[2] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[2] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[2] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[2] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[2] := bTmrOorA;
    arrTmrFaultB[2] := bTmrOorB;
    arrTmrFaultC[2] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[2] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[2] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[2] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[2] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[2] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[2] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[2] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;

IF iTmrHealthyCnt = 3 THEN
    (* All 3 channels healthy: True 2oo3 median selection *)
    IF ((arrTmrChA[2] >= arrTmrChB[2]) AND (arrTmrChA[2] <= arrTmrChC[2])) OR
       ((arrTmrChA[2] <= arrTmrChB[2]) AND (arrTmrChA[2] >= arrTmrChC[2])) THEN
        rVotedVal[2] := arrTmrChA[2];
    ELSIF ((arrTmrChB[2] >= arrTmrChA[2]) AND (arrTmrChB[2] <= arrTmrChC[2])) OR
          ((arrTmrChB[2] <= arrTmrChA[2]) AND (arrTmrChB[2] >= arrTmrChC[2])) THEN
        rVotedVal[2] := arrTmrChB[2];
    ELSE
        rVotedVal[2] := arrTmrChC[2];
    END_IF;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1 Channel degraded: Average of 2 remaining healthy channels *)
    IF arrTmrFaultA[2] THEN
        rVotedVal[2] := (arrTmrChB[2] + arrTmrChC[2]) * 0.5;
    ELSIF arrTmrFaultB[2] THEN
        rVotedVal[2] := (arrTmrChA[2] + arrTmrChC[2]) * 0.5;
    ELSE
        rVotedVal[2] := (arrTmrChA[2] + arrTmrChB[2]) * 0.5;
    END_IF;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 2 Channels degraded: Fallback to single remaining healthy channel *)
    IF NOT arrTmrFaultA[2] THEN
        rVotedVal[2] := arrTmrChA[2];
    ELSIF NOT arrTmrFaultB[2] THEN
        rVotedVal[2] := arrTmrChB[2];
    ELSE
        rVotedVal[2] := arrTmrChC[2];
    END_IF;
ELSE
    (* All channels faulted: Safe default fallback and safety interlock trip *)
    rVotedVal[2] := -350.0;
    bSifGlobalLatched := TRUE;
END_IF;

rVotedWiperVac_mbar := rVotedVal[2];

(* --- Triad 3: Solvent_Line_Press [bar] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[3] := rSolventPress_ChA_bar;
arrTmrChB[3] := rSolventPress_ChB_bar;
arrTmrChC[3] := rSolventPress_ChC_bar;
arrTmrRangeMin[3] := 0.0;
arrTmrRangeMax[3] := 6.0;
arrTmrTol[3] := 0.25;

bTmrOorA := (arrTmrChA[3] < arrTmrRangeMin[3]) OR (arrTmrChA[3] > arrTmrRangeMax[3]);
bTmrOorB := (arrTmrChB[3] < arrTmrRangeMin[3]) OR (arrTmrChB[3] > arrTmrRangeMax[3]);
bTmrOorC := (arrTmrChC[3] < arrTmrRangeMin[3]) OR (arrTmrChC[3] > arrTmrRangeMax[3]);

rTmrDiffAB := ABS(arrTmrChA[3] - arrTmrChB[3]);
rTmrDiffBC := ABS(arrTmrChB[3] - arrTmrChC[3]);
rTmrDiffAC := ABS(arrTmrChA[3] - arrTmrChC[3]);

IF (rTmrDiffAB > arrTmrTol[3]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[3] := arrTmrDiscTimerAB_ms[3] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[3] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[3] := arrTmrDiscTimerAB_ms[3] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[3] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[3]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[3] := arrTmrDiscTimerBC_ms[3] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[3] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[3] := arrTmrDiscTimerBC_ms[3] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[3] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[3]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[3] := arrTmrDiscTimerAC_ms[3] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[3] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[3] := arrTmrDiscTimerAC_ms[3] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[3] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[3] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[3] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[3] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[3] := bTmrOorA;
    arrTmrFaultB[3] := bTmrOorB;
    arrTmrFaultC[3] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[3] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[3] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[3] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[3] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[3] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[3] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[3] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;

IF iTmrHealthyCnt = 3 THEN
    (* All 3 channels healthy: True 2oo3 median selection *)
    IF ((arrTmrChA[3] >= arrTmrChB[3]) AND (arrTmrChA[3] <= arrTmrChC[3])) OR
       ((arrTmrChA[3] <= arrTmrChB[3]) AND (arrTmrChA[3] >= arrTmrChC[3])) THEN
        rVotedVal[3] := arrTmrChA[3];
    ELSIF ((arrTmrChB[3] >= arrTmrChA[3]) AND (arrTmrChB[3] <= arrTmrChC[3])) OR
          ((arrTmrChB[3] <= arrTmrChA[3]) AND (arrTmrChB[3] >= arrTmrChC[3])) THEN
        rVotedVal[3] := arrTmrChB[3];
    ELSE
        rVotedVal[3] := arrTmrChC[3];
    END_IF;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1 Channel degraded: Average of 2 remaining healthy channels *)
    IF arrTmrFaultA[3] THEN
        rVotedVal[3] := (arrTmrChB[3] + arrTmrChC[3]) * 0.5;
    ELSIF arrTmrFaultB[3] THEN
        rVotedVal[3] := (arrTmrChA[3] + arrTmrChC[3]) * 0.5;
    ELSE
        rVotedVal[3] := (arrTmrChA[3] + arrTmrChB[3]) * 0.5;
    END_IF;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 2 Channels degraded: Fallback to single remaining healthy channel *)
    IF NOT arrTmrFaultA[3] THEN
        rVotedVal[3] := arrTmrChA[3];
    ELSIF NOT arrTmrFaultB[3] THEN
        rVotedVal[3] := arrTmrChB[3];
    ELSE
        rVotedVal[3] := arrTmrChC[3];
    END_IF;
ELSE
    (* All channels faulted: Safe default fallback and safety interlock trip *)
    rVotedVal[3] := 2.2;
    bSifGlobalLatched := TRUE;
END_IF;

rVotedSolventPress_bar := rVotedVal[3];

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MODEL & 8x8 OBSERVER  *)
(* ============================================================================ *)
(* State Vector x[0..7]:                                                      *)
(*   x[0]: Front Squeegee Downforce [N]      x[4]: PCB-Stencil Align X Err [um]*)
(*   x[1]: Rear Squeegee Downforce [N]       x[5]: PCB-Stencil Align Y Err [um]*)
(*   x[2]: Squeegee Traverse Speed [mm/s]    x[6]: Solder Paste Visc Dev [Pa.s]*)
(*   x[3]: Z-Lift Separation Speed [um/s]    x[7]: Wiper Vacuum Level [mbar]   *)
(* Input Vector u[0..5]:                                                      *)
(*   u[0]: Front Force Valve Command [N]     u[3]: Z-Lift Separation Cmd [um/s]*)
(*   u[1]: Rear Force Valve Command [N]      u[4]: UVW Align Correction [um]   *)
(*   u[2]: Traverse Servo Velocity [mm/s]    u[5]: Wiper Vacuum Blower [%]     *)
(* ============================================================================ *)

IF NOT bMatricesInitialized THEN
    (* --- 2.1 Explicit 8x8 Discrete State Transition Matrix A_Sys (Ts=0.50ms) --- *)
    A_Sys[0,0] := +0.985000;
    A_Sys[0,1] := +0.000000;
    A_Sys[0,2] := -0.012500;
    A_Sys[0,3] := +0.000000;
    A_Sys[0,4] := +0.000000;
    A_Sys[0,5] := +0.000000;
    A_Sys[0,6] := +0.004500;
    A_Sys[0,7] := +0.000000;
    A_Sys[1,0] := +0.000000;
    A_Sys[1,1] := +0.985000;
    A_Sys[1,2] := +0.012500;
    A_Sys[1,3] := +0.000000;
    A_Sys[1,4] := +0.000000;
    A_Sys[1,5] := +0.000000;
    A_Sys[1,6] := +0.004500;
    A_Sys[1,7] := +0.000000;
    A_Sys[2,0] := -0.000850;
    A_Sys[2,1] := +0.000850;
    A_Sys[2,2] := +0.992000;
    A_Sys[2,3] := +0.000000;
    A_Sys[2,4] := +0.000000;
    A_Sys[2,5] := +0.000000;
    A_Sys[2,6] := -0.002800;
    A_Sys[2,7] := +0.000000;
    A_Sys[3,0] := +0.000000;
    A_Sys[3,1] := +0.000000;
    A_Sys[3,2] := +0.000000;
    A_Sys[3,3] := +0.978000;
    A_Sys[3,4] := +0.000000;
    A_Sys[3,5] := +0.000000;
    A_Sys[3,6] := -0.001500;
    A_Sys[3,7] := -0.000250;
    A_Sys[4,0] := +0.000000;
    A_Sys[4,1] := +0.000000;
    A_Sys[4,2] := +0.000150;
    A_Sys[4,3] := +0.000000;
    A_Sys[4,4] := +0.995000;
    A_Sys[4,5] := +0.000120;
    A_Sys[4,6] := +0.000000;
    A_Sys[4,7] := +0.000000;
    A_Sys[5,0] := +0.000000;
    A_Sys[5,1] := +0.000000;
    A_Sys[5,2] := +0.000120;
    A_Sys[5,3] := +0.000000;
    A_Sys[5,4] := -0.000120;
    A_Sys[5,5] := +0.995000;
    A_Sys[5,6] := +0.000000;
    A_Sys[5,7] := +0.000000;
    A_Sys[6,0] := +0.000350;
    A_Sys[6,1] := +0.000350;
    A_Sys[6,2] := -0.001850;
    A_Sys[6,3] := +0.000000;
    A_Sys[6,4] := +0.000000;
    A_Sys[6,5] := +0.000000;
    A_Sys[6,6] := +0.982000;
    A_Sys[6,7] := +0.000000;
    A_Sys[7,0] := +0.000000;
    A_Sys[7,1] := +0.000000;
    A_Sys[7,2] := +0.000000;
    A_Sys[7,3] := +0.000150;
    A_Sys[7,4] := +0.000000;
    A_Sys[7,5] := +0.000000;
    A_Sys[7,6] := +0.000000;
    A_Sys[7,7] := +0.989000;

    (* --- 2.2 Explicit 8x6 Discrete Input Coupling Matrix B_Sys --- *)
    B_Sys[0,0] := +0.015000;
    B_Sys[0,1] := +0.000000;
    B_Sys[0,2] := +0.000250;
    B_Sys[0,3] := +0.000000;
    B_Sys[0,4] := +0.000000;
    B_Sys[0,5] := +0.000000;
    B_Sys[1,0] := +0.000000;
    B_Sys[1,1] := +0.015000;
    B_Sys[1,2] := -0.000250;
    B_Sys[1,3] := +0.000000;
    B_Sys[1,4] := +0.000000;
    B_Sys[1,5] := +0.000000;
    B_Sys[2,0] := -0.000120;
    B_Sys[2,1] := +0.000120;
    B_Sys[2,2] := +0.008000;
    B_Sys[2,3] := +0.000000;
    B_Sys[2,4] := +0.000000;
    B_Sys[2,5] := +0.000000;
    B_Sys[3,0] := +0.000000;
    B_Sys[3,1] := +0.000000;
    B_Sys[3,2] := +0.000000;
    B_Sys[3,3] := +0.022000;
    B_Sys[3,4] := +0.000000;
    B_Sys[3,5] := +0.000150;
    B_Sys[4,0] := +0.000000;
    B_Sys[4,1] := +0.000000;
    B_Sys[4,2] := +0.000050;
    B_Sys[4,3] := +0.000000;
    B_Sys[4,4] := -0.095000;
    B_Sys[4,5] := +0.000000;
    B_Sys[5,0] := +0.000000;
    B_Sys[5,1] := +0.000000;
    B_Sys[5,2] := +0.000040;
    B_Sys[5,3] := +0.000000;
    B_Sys[5,4] := -0.000500;
    B_Sys[5,5] := +0.000000;
    B_Sys[6,0] := +0.000150;
    B_Sys[6,1] := +0.000150;
    B_Sys[6,2] := -0.000850;
    B_Sys[6,3] := +0.000000;
    B_Sys[6,4] := +0.000000;
    B_Sys[6,5] := +0.000000;
    B_Sys[7,0] := +0.000000;
    B_Sys[7,1] := +0.000000;
    B_Sys[7,2] := +0.000000;
    B_Sys[7,3] := +0.000080;
    B_Sys[7,4] := +0.000000;
    B_Sys[7,5] := -0.350000;

    (* --- 2.3 Explicit 8x8 Output Observation Matrix C_Sys --- *)
    C_Sys[0,0] := +1.000000;
    C_Sys[0,1] := +0.000000;
    C_Sys[0,2] := +0.000000;
    C_Sys[0,3] := +0.000000;
    C_Sys[0,4] := +0.000000;
    C_Sys[0,5] := +0.000000;
    C_Sys[0,6] := +0.000000;
    C_Sys[0,7] := +0.000000;
    C_Sys[1,0] := +0.000000;
    C_Sys[1,1] := +1.000000;
    C_Sys[1,2] := +0.000000;
    C_Sys[1,3] := +0.000000;
    C_Sys[1,4] := +0.000000;
    C_Sys[1,5] := +0.000000;
    C_Sys[1,6] := +0.000000;
    C_Sys[1,7] := +0.000000;
    C_Sys[2,0] := +0.000000;
    C_Sys[2,1] := +0.000000;
    C_Sys[2,2] := +1.000000;
    C_Sys[2,3] := +0.000000;
    C_Sys[2,4] := +0.000000;
    C_Sys[2,5] := +0.000000;
    C_Sys[2,6] := +0.000000;
    C_Sys[2,7] := +0.000000;
    C_Sys[3,0] := +0.000000;
    C_Sys[3,1] := +0.000000;
    C_Sys[3,2] := +0.000000;
    C_Sys[3,3] := +1.000000;
    C_Sys[3,4] := +0.000000;
    C_Sys[3,5] := +0.000000;
    C_Sys[3,6] := +0.000000;
    C_Sys[3,7] := +0.000000;
    C_Sys[4,0] := +0.000000;
    C_Sys[4,1] := +0.000000;
    C_Sys[4,2] := +0.000000;
    C_Sys[4,3] := +0.000000;
    C_Sys[4,4] := +1.000000;
    C_Sys[4,5] := +0.000000;
    C_Sys[4,6] := +0.000000;
    C_Sys[4,7] := +0.000000;
    C_Sys[5,0] := +0.000000;
    C_Sys[5,1] := +0.000000;
    C_Sys[5,2] := +0.000000;
    C_Sys[5,3] := +0.000000;
    C_Sys[5,4] := +0.000000;
    C_Sys[5,5] := +1.000000;
    C_Sys[5,6] := +0.000000;
    C_Sys[5,7] := +0.000000;
    C_Sys[6,0] := +0.000000;
    C_Sys[6,1] := +0.000000;
    C_Sys[6,2] := +0.000000;
    C_Sys[6,3] := +0.000000;
    C_Sys[6,4] := +0.000000;
    C_Sys[6,5] := +0.000000;
    C_Sys[6,6] := +1.000000;
    C_Sys[6,7] := +0.000000;
    C_Sys[7,0] := +0.000000;
    C_Sys[7,1] := +0.000000;
    C_Sys[7,2] := +0.000000;
    C_Sys[7,3] := +0.000000;
    C_Sys[7,4] := +0.000000;
    C_Sys[7,5] := +0.000000;
    C_Sys[7,6] := +0.000000;
    C_Sys[7,7] := +1.000000;

    (* --- 2.4 Explicit 8x6 Direct Feedthrough Matrix D_Sys --- *)
    D_Sys[0,0] := +0.005000;
    D_Sys[0,1] := +0.000000;
    D_Sys[0,2] := +0.000000;
    D_Sys[0,3] := +0.000000;
    D_Sys[0,4] := +0.000000;
    D_Sys[0,5] := +0.000000;
    D_Sys[1,0] := +0.000000;
    D_Sys[1,1] := +0.005000;
    D_Sys[1,2] := +0.000000;
    D_Sys[1,3] := +0.000000;
    D_Sys[1,4] := +0.000000;
    D_Sys[1,5] := +0.000000;
    D_Sys[2,0] := +0.000000;
    D_Sys[2,1] := +0.000000;
    D_Sys[2,2] := +0.002500;
    D_Sys[2,3] := +0.000000;
    D_Sys[2,4] := +0.000000;
    D_Sys[2,5] := +0.000000;
    D_Sys[3,0] := +0.000000;
    D_Sys[3,1] := +0.000000;
    D_Sys[3,2] := +0.000000;
    D_Sys[3,3] := +0.001500;
    D_Sys[3,4] := +0.000000;
    D_Sys[3,5] := +0.000000;
    D_Sys[4,0] := +0.000000;
    D_Sys[4,1] := +0.000000;
    D_Sys[4,2] := +0.000000;
    D_Sys[4,3] := +0.000000;
    D_Sys[4,4] := +0.008500;
    D_Sys[4,5] := +0.000000;
    D_Sys[5,0] := +0.000000;
    D_Sys[5,1] := +0.000000;
    D_Sys[5,2] := +0.000000;
    D_Sys[5,3] := +0.000000;
    D_Sys[5,4] := +0.000500;
    D_Sys[5,5] := +0.000000;
    D_Sys[6,0] := +0.000000;
    D_Sys[6,1] := +0.000000;
    D_Sys[6,2] := +0.000000;
    D_Sys[6,3] := +0.000000;
    D_Sys[6,4] := +0.000000;
    D_Sys[6,5] := +0.000000;
    D_Sys[7,0] := +0.000000;
    D_Sys[7,1] := +0.000000;
    D_Sys[7,2] := +0.000000;
    D_Sys[7,3] := +0.000000;
    D_Sys[7,4] := +0.000000;
    D_Sys[7,5] := +0.015000;

    (* --- 2.5 Explicit 8x8 Luenberger Observer Gain Matrix L_Obs --- *)
    L_Obs[0,0] := +0.285000;
    L_Obs[0,1] := +0.000000;
    L_Obs[0,2] := -0.002500;
    L_Obs[0,3] := +0.000000;
    L_Obs[0,4] := +0.000000;
    L_Obs[0,5] := +0.000000;
    L_Obs[0,6] := +0.001200;
    L_Obs[0,7] := +0.000000;
    L_Obs[1,0] := +0.000000;
    L_Obs[1,1] := +0.285000;
    L_Obs[1,2] := +0.002500;
    L_Obs[1,3] := +0.000000;
    L_Obs[1,4] := +0.000000;
    L_Obs[1,5] := +0.000000;
    L_Obs[1,6] := +0.001200;
    L_Obs[1,7] := +0.000000;
    L_Obs[2,0] := -0.001500;
    L_Obs[2,1] := +0.001500;
    L_Obs[2,2] := +0.245000;
    L_Obs[2,3] := +0.000000;
    L_Obs[2,4] := +0.000000;
    L_Obs[2,5] := +0.000000;
    L_Obs[2,6] := -0.000850;
    L_Obs[2,7] := +0.000000;
    L_Obs[3,0] := +0.000000;
    L_Obs[3,1] := +0.000000;
    L_Obs[3,2] := +0.000000;
    L_Obs[3,3] := +0.315000;
    L_Obs[3,4] := +0.000000;
    L_Obs[3,5] := +0.000000;
    L_Obs[3,6] := -0.000450;
    L_Obs[3,7] := -0.000120;
    L_Obs[4,0] := +0.000000;
    L_Obs[4,1] := +0.000000;
    L_Obs[4,2] := +0.000025;
    L_Obs[4,3] := +0.000000;
    L_Obs[4,4] := +0.345000;
    L_Obs[4,5] := +0.000250;
    L_Obs[4,6] := +0.000000;
    L_Obs[4,7] := +0.000000;
    L_Obs[5,0] := +0.000000;
    L_Obs[5,1] := +0.000000;
    L_Obs[5,2] := +0.000020;
    L_Obs[5,3] := +0.000000;
    L_Obs[5,4] := -0.000250;
    L_Obs[5,5] := +0.345000;
    L_Obs[5,6] := +0.000000;
    L_Obs[5,7] := +0.000000;
    L_Obs[6,0] := +0.000850;
    L_Obs[6,1] := +0.000850;
    L_Obs[6,2] := -0.000450;
    L_Obs[6,3] := +0.000000;
    L_Obs[6,4] := +0.000000;
    L_Obs[6,5] := +0.000000;
    L_Obs[6,6] := +0.265000;
    L_Obs[6,7] := +0.000000;
    L_Obs[7,0] := +0.000000;
    L_Obs[7,1] := +0.000000;
    L_Obs[7,2] := +0.000000;
    L_Obs[7,3] := +0.000050;
    L_Obs[7,4] := +0.000000;
    L_Obs[7,5] := +0.000000;
    L_Obs[7,6] := +0.000000;
    L_Obs[7,7] := +0.275000;

    (* --- 2.6 Explicit MPC State Penalty Matrix Q_MPC (8x8) --- *)
    Q_MPC[0,0] := 1.850000;
    Q_MPC[0,1] := 0.000000;
    Q_MPC[0,2] := 0.000000;
    Q_MPC[0,3] := 0.000000;
    Q_MPC[0,4] := 0.000000;
    Q_MPC[0,5] := 0.000000;
    Q_MPC[0,6] := 0.000000;
    Q_MPC[0,7] := 0.000000;
    Q_MPC[1,0] := 0.000000;
    Q_MPC[1,1] := 1.850000;
    Q_MPC[1,2] := 0.000000;
    Q_MPC[1,3] := 0.000000;
    Q_MPC[1,4] := 0.000000;
    Q_MPC[1,5] := 0.000000;
    Q_MPC[1,6] := 0.000000;
    Q_MPC[1,7] := 0.000000;
    Q_MPC[2,0] := 0.000000;
    Q_MPC[2,1] := 0.000000;
    Q_MPC[2,2] := 0.450000;
    Q_MPC[2,3] := 0.000000;
    Q_MPC[2,4] := 0.000000;
    Q_MPC[2,5] := 0.000000;
    Q_MPC[2,6] := 0.000000;
    Q_MPC[2,7] := 0.000000;
    Q_MPC[3,0] := 0.000000;
    Q_MPC[3,1] := 0.000000;
    Q_MPC[3,2] := 0.000000;
    Q_MPC[3,3] := 1.250000;
    Q_MPC[3,4] := 0.000000;
    Q_MPC[3,5] := 0.000000;
    Q_MPC[3,6] := 0.000000;
    Q_MPC[3,7] := 0.000000;
    Q_MPC[4,0] := 0.000000;
    Q_MPC[4,1] := 0.000000;
    Q_MPC[4,2] := 0.000000;
    Q_MPC[4,3] := 0.000000;
    Q_MPC[4,4] := 15.000000;
    Q_MPC[4,5] := 0.250000;
    Q_MPC[4,6] := 0.000000;
    Q_MPC[4,7] := 0.000000;
    Q_MPC[5,0] := 0.000000;
    Q_MPC[5,1] := 0.000000;
    Q_MPC[5,2] := 0.000000;
    Q_MPC[5,3] := 0.000000;
    Q_MPC[5,4] := 0.250000;
    Q_MPC[5,5] := 15.000000;
    Q_MPC[5,6] := 0.000000;
    Q_MPC[5,7] := 0.000000;
    Q_MPC[6,0] := 0.000000;
    Q_MPC[6,1] := 0.000000;
    Q_MPC[6,2] := 0.000000;
    Q_MPC[6,3] := 0.000000;
    Q_MPC[6,4] := 0.000000;
    Q_MPC[6,5] := 0.000000;
    Q_MPC[6,6] := 0.350000;
    Q_MPC[6,7] := 0.000000;
    Q_MPC[7,0] := 0.000000;
    Q_MPC[7,1] := 0.000000;
    Q_MPC[7,2] := 0.000000;
    Q_MPC[7,3] := 0.000000;
    Q_MPC[7,4] := 0.000000;
    Q_MPC[7,5] := 0.000000;
    Q_MPC[7,6] := 0.000000;
    Q_MPC[7,7] := 0.080000;

    (* --- 2.7 Explicit MPC Control Penalty Matrix R_MPC (6x6) --- *)
    R_MPC[0,0] := 0.120000;
    R_MPC[0,1] := 0.000000;
    R_MPC[0,2] := 0.000000;
    R_MPC[0,3] := 0.000000;
    R_MPC[0,4] := 0.000000;
    R_MPC[0,5] := 0.000000;
    R_MPC[1,0] := 0.000000;
    R_MPC[1,1] := 0.120000;
    R_MPC[1,2] := 0.000000;
    R_MPC[1,3] := 0.000000;
    R_MPC[1,4] := 0.000000;
    R_MPC[1,5] := 0.000000;
    R_MPC[2,0] := 0.000000;
    R_MPC[2,1] := 0.000000;
    R_MPC[2,2] := 0.060000;
    R_MPC[2,3] := 0.000000;
    R_MPC[2,4] := 0.000000;
    R_MPC[2,5] := 0.000000;
    R_MPC[3,0] := 0.000000;
    R_MPC[3,1] := 0.000000;
    R_MPC[3,2] := 0.000000;
    R_MPC[3,3] := 0.080000;
    R_MPC[3,4] := 0.000000;
    R_MPC[3,5] := 0.000000;
    R_MPC[4,0] := 0.000000;
    R_MPC[4,1] := 0.000000;
    R_MPC[4,2] := 0.000000;
    R_MPC[4,3] := 0.000000;
    R_MPC[4,4] := 0.450000;
    R_MPC[4,5] := 0.000000;
    R_MPC[5,0] := 0.000000;
    R_MPC[5,1] := 0.000000;
    R_MPC[5,2] := 0.000000;
    R_MPC[5,3] := 0.000000;
    R_MPC[5,4] := 0.000000;
    R_MPC[5,5] := 0.040000;

    (* --- 2.8 Explicit MPC Terminal Riccati Matrix P_MPC (8x8) --- *)
    P_MPC[0,0] := 4.200000;
    P_MPC[0,1] := 0.000000;
    P_MPC[0,2] := 0.000000;
    P_MPC[0,3] := 0.000000;
    P_MPC[0,4] := 0.000000;
    P_MPC[0,5] := 0.000000;
    P_MPC[0,6] := 0.000000;
    P_MPC[0,7] := 0.000000;
    P_MPC[1,0] := 0.000000;
    P_MPC[1,1] := 4.200000;
    P_MPC[1,2] := 0.000000;
    P_MPC[1,3] := 0.000000;
    P_MPC[1,4] := 0.000000;
    P_MPC[1,5] := 0.000000;
    P_MPC[1,6] := 0.000000;
    P_MPC[1,7] := 0.000000;
    P_MPC[2,0] := 0.000000;
    P_MPC[2,1] := 0.000000;
    P_MPC[2,2] := 1.150000;
    P_MPC[2,3] := 0.000000;
    P_MPC[2,4] := 0.000000;
    P_MPC[2,5] := 0.000000;
    P_MPC[2,6] := 0.000000;
    P_MPC[2,7] := 0.000000;
    P_MPC[3,0] := 0.000000;
    P_MPC[3,1] := 0.000000;
    P_MPC[3,2] := 0.000000;
    P_MPC[3,3] := 3.450000;
    P_MPC[3,4] := 0.000000;
    P_MPC[3,5] := 0.000000;
    P_MPC[3,6] := 0.000000;
    P_MPC[3,7] := 0.000000;
    P_MPC[4,0] := 0.000000;
    P_MPC[4,1] := 0.000000;
    P_MPC[4,2] := 0.000000;
    P_MPC[4,3] := 0.000000;
    P_MPC[4,4] := 38.000000;
    P_MPC[4,5] := 0.850000;
    P_MPC[4,6] := 0.000000;
    P_MPC[4,7] := 0.000000;
    P_MPC[5,0] := 0.000000;
    P_MPC[5,1] := 0.000000;
    P_MPC[5,2] := 0.000000;
    P_MPC[5,3] := 0.000000;
    P_MPC[5,4] := 0.850000;
    P_MPC[5,5] := 38.000000;
    P_MPC[5,6] := 0.000000;
    P_MPC[5,7] := 0.000000;
    P_MPC[6,0] := 0.000000;
    P_MPC[6,1] := 0.000000;
    P_MPC[6,2] := 0.000000;
    P_MPC[6,3] := 0.000000;
    P_MPC[6,4] := 0.000000;
    P_MPC[6,5] := 0.000000;
    P_MPC[6,6] := 0.950000;
    P_MPC[6,7] := 0.000000;
    P_MPC[7,0] := 0.000000;
    P_MPC[7,1] := 0.000000;
    P_MPC[7,2] := 0.000000;
    P_MPC[7,3] := 0.000000;
    P_MPC[7,4] := 0.000000;
    P_MPC[7,5] := 0.000000;
    P_MPC[7,6] := 0.000000;
    P_MPC[7,7] := 0.220000;

    (* --- 2.9 Actuator Box Limits & Maximum Slew Constraints --- *)
    u_Min[0] := 0.0;
    u_Max[0] := 250.0;
    deltaU_Max[0] := 15.0;
    u_Min[1] := 0.0;
    u_Max[1] := 250.0;
    deltaU_Max[1] := 15.0;
    u_Min[2] := -250.0;
    u_Max[2] := 250.0;
    deltaU_Max[2] := 25.0;
    u_Min[3] := 0.0;
    u_Max[3] := 5000.0;
    deltaU_Max[3] := 250.0;
    u_Min[4] := -25.0;
    u_Max[4] := 25.0;
    deltaU_Max[4] := 2.5;
    u_Min[5] := 0.0;
    u_Max[5] := 100.0;
    deltaU_Max[5] := 10.0;

    bMatricesInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* 2.10 NON-NEWTONIAN THIXOTROPIC SOLDER PASTE RHEOLOGY OBSERVER               *)
(* ============================================================================ *)
(* Solder Paste Shear Strain Rate under squeegee blade attack angle [1/s] *)
IF ABS(u_Control[2]) > 0.1 THEN
    rEstPasteShearRate_s1 := (ABS(u_Control[2]) * 1000.0 * COS(rSpPrintAngle_deg * 3.14159265 / 180.0)) / 150.0;
ELSE
    rEstPasteShearRate_s1 := 0.05;
END_IF;

(* Herschel-Bulkley Non-Newtonian Apparent Viscosity Formulation [Pa.s] *)
rEstPasteViscosity_Pas := rPasteConsistency_K * EXP((rPasteFlowIndex_n - 1.0) * LN(MAX(rEstPasteShearRate_s1, 0.1))) +
                          (rPasteYieldStress_Pa / MAX(rEstPasteShearRate_s1, 0.1));

(* Environmental Temperature and Humidity Compensation Factors *)
rEstPasteViscosity_Pas := rEstPasteViscosity_Pas * (1.0 - 0.015 * (rAmbientTemp_degC - 23.5)) *
                          (1.0 + 0.005 * (rAmbientHumidity_pct - 45.0));

(* Paste Rolling Hydrodynamic Resistance Drag Force on Squeegee [N] *)
rEstPasteRollingDrag_N := 0.045 * (rPasteRollDia_mm * rPasteRollDia_mm) * (ABS(u_Control[2]) / 60.0);

(* Real-Time Thixotropic Structural Parameter Evolution (Rebuilding vs Breakdown) *)
rPasteStructureParam := rPasteStructureParam + (rPasteThixRecoveryRate * (1.0 - rPasteStructureParam) -
                        rPasteThixBreakdownRate * rEstPasteShearRate_s1 * rPasteStructureParam) * rDt_s;
IF rPasteStructureParam > 1.0 THEN
    rPasteStructureParam := 1.0;
ELSIF rPasteStructureParam < 0.05 THEN
    rPasteStructureParam := 0.05;
END_IF;

(* Solder Paste Stiffening on Idle Detection & Kneading Requirement *)
IF ABS(u_Control[2]) < 0.5 THEN
    rPrinterIdleTimer_s := rPrinterIdleTimer_s + rDt_s;
ELSE
    rPrinterIdleTimer_s := 0.0;
END_IF;
IF rPrinterIdleTimer_s >= rSpMaxIdleTimeBeforeKnead_s THEN
    bNeedKneadingCycle := TRUE;
END_IF;

(* ============================================================================ *)
(* 2.11 DOWNSTREAM 3D SPI CLOSED-LOOP RECURSIVE OFFSET INTEGRATION             *)
(* ============================================================================ *)
IF bSpiDataValid THEN
    (* Chauvenet / Outlier Rejection Check *)
    IF (ABS(rSpiOffsetX_um) <= 30.0) AND (ABS(rSpiOffsetY_um) <= 30.0) AND (ABS(rSpiOffsetTheta_urad) <= 150.0) THEN
        (* Recursive EWMA Auto-Trim Filter with Deadband Elimination *)
        IF ABS(rSpiOffsetX_um) > rSpiDeadband_um THEN
            rSpiFilteredOffsetX_um := (1.0 - rSpiGainFactor) * rSpiFilteredOffsetX_um + rSpiGainFactor * rSpiOffsetX_um;
        END_IF;
        IF ABS(rSpiOffsetY_um) > rSpiDeadband_um THEN
            rSpiFilteredOffsetY_um := (1.0 - rSpiGainFactor) * rSpiFilteredOffsetY_um + rSpiGainFactor * rSpiOffsetY_um;
        END_IF;
        IF ABS(rSpiOffsetTheta_urad) > 1.5 THEN
            rSpiFilteredOffsetTheta_urad := (1.0 - rSpiGainFactor) * rSpiFilteredOffsetTheta_urad + rSpiGainFactor * rSpiOffsetTheta_urad;
        END_IF;
        iSpiConsecutiveAnomalies := 0;
    ELSE
        iSpiConsecutiveAnomalies := iSpiConsecutiveAnomalies + 1;
    END_IF;

    (* Hard Saturation Clamp on Closed-Loop Offset Correction *)
    IF rSpiFilteredOffsetX_um > rSpiMaxCorrectionLimit_um THEN
        rSpiFilteredOffsetX_um := rSpiMaxCorrectionLimit_um;
    ELSIF rSpiFilteredOffsetX_um < -rSpiMaxCorrectionLimit_um THEN
        rSpiFilteredOffsetX_um := -rSpiMaxCorrectionLimit_um;
    END_IF;
    IF rSpiFilteredOffsetY_um > rSpiMaxCorrectionLimit_um THEN
        rSpiFilteredOffsetY_um := rSpiMaxCorrectionLimit_um;
    ELSIF rSpiFilteredOffsetY_um < -rSpiMaxCorrectionLimit_um THEN
        rSpiFilteredOffsetY_um := -rSpiMaxCorrectionLimit_um;
    END_IF;
END_IF;
rEstSpiCorrOffsetX_um := rSpiFilteredOffsetX_um;
rEstSpiCorrOffsetY_um := rSpiFilteredOffsetY_um;
rEstSpiCorrOffsetTheta_urad := rSpiFilteredOffsetTheta_urad;

(* ============================================================================ *)
(* 2.12 SUB-MICRON MACHINE VISION PCB & STENCIL FIDUCIAL ALIGNMENT             *)
(* ============================================================================ *)
IF bPcbFidCaptured AND bStencilFidCaptured THEN
    rVisionAlignErrX_um := ((rCamPcbFid1_X_um + rCamPcbFid2_X_um) - (rCamStencilFid1_X_um + rCamStencilFid2_X_um)) * 0.5;
    rVisionAlignErrY_um := ((rCamPcbFid1_Y_um + rCamPcbFid2_Y_um) - (rCamStencilFid1_Y_um + rCamStencilFid2_Y_um)) * 0.5;
    rVisionAlignErrTheta_urad := ((rCamPcbFid2_Y_um - rCamPcbFid1_Y_um) - (rCamStencilFid2_Y_um - rCamStencilFid1_Y_um)) / 250.0;
    bVisionAligned := (ABS(rVisionAlignErrX_um) < 0.50) AND (ABS(rVisionAlignErrY_um) < 0.50) AND (ABS(rVisionAlignErrTheta_urad) < 2.50);
ELSE
    bVisionAligned := FALSE;
END_IF;

(* ============================================================================ *)
(* 2.13 ASSEMBLE SENSOR MEASUREMENT VECTOR y_Meas[0..7]                        *)
(* ============================================================================ *)
y_Meas[0] := rVotedSqueegeeForceFront_N;
y_Meas[1] := rVotedSqueegeeForceRear_N;
y_Meas[2] := u_Control[2]; (* Squeegee velocity feedback [mm/s] *)
y_Meas[3] := u_Control[3]; (* Z-lift separation speed feedback [um/s] *)
y_Meas[4] := rVisionAlignErrX_um + rEstSpiCorrOffsetX_um;
y_Meas[5] := rVisionAlignErrY_um + rEstSpiCorrOffsetY_um;
y_Meas[6] := rEstPasteViscosity_Pas - 195.0; (* Viscosity deviation from nominal *)
y_Meas[7] := rVotedWiperVac_mbar;

(* ============================================================================ *)
(* 2.14 UNROLLED LUENBERGER OBSERVER INNOVATION & NEXT STATE ESTIMATION         *)
(* ============================================================================ *)
y_Pred[0] := C_Sys[0,0] * x_State[0] + D_Sys[0,0] * u_Control[0];
y_Pred[1] := C_Sys[1,1] * x_State[1] + D_Sys[1,1] * u_Control[1];
y_Pred[2] := C_Sys[2,2] * x_State[2] + D_Sys[2,2] * u_Control[2];
y_Pred[3] := C_Sys[3,3] * x_State[3] + D_Sys[3,3] * u_Control[3];
y_Pred[4] := C_Sys[4,4] * x_State[4] + D_Sys[4,4] * u_Control[4];
y_Pred[5] := C_Sys[5,5] * x_State[5] + D_Sys[5,4] * u_Control[4];
y_Pred[6] := C_Sys[6,6] * x_State[6];
y_Pred[7] := C_Sys[7,7] * x_State[7] + D_Sys[7,5] * u_Control[5];

y_Innov[0] := y_Meas[0] - y_Pred[0];
y_Innov[1] := y_Meas[1] - y_Pred[1];
y_Innov[2] := y_Meas[2] - y_Pred[2];
y_Innov[3] := y_Meas[3] - y_Pred[3];
y_Innov[4] := y_Meas[4] - y_Pred[4];
y_Innov[5] := y_Meas[5] - y_Pred[5];
y_Innov[6] := y_Meas[6] - y_Pred[6];
y_Innov[7] := y_Meas[7] - y_Pred[7];

x_HatNext[0] := A_Sys[0,0] * x_State[0] + A_Sys[0,1] * x_State[1] + A_Sys[0,2] * x_State[2] + A_Sys[0,3] * x_State[3] + A_Sys[0,4] * x_State[4] + A_Sys[0,5] * x_State[5] + A_Sys[0,6] * x_State[6] + A_Sys[0,7] * x_State[7] + B_Sys[0,0] * u_Control[0] + B_Sys[0,1] * u_Control[1] + B_Sys[0,2] * u_Control[2] + B_Sys[0,3] * u_Control[3] + B_Sys[0,4] * u_Control[4] + B_Sys[0,5] * u_Control[5] + L_Obs[0,0] * y_Innov[0] + L_Obs[0,1] * y_Innov[1] + L_Obs[0,2] * y_Innov[2] + L_Obs[0,3] * y_Innov[3] + L_Obs[0,4] * y_Innov[4] + L_Obs[0,5] * y_Innov[5] + L_Obs[0,6] * y_Innov[6] + L_Obs[0,7] * y_Innov[7];
x_HatNext[1] := A_Sys[1,0] * x_State[0] + A_Sys[1,1] * x_State[1] + A_Sys[1,2] * x_State[2] + A_Sys[1,3] * x_State[3] + A_Sys[1,4] * x_State[4] + A_Sys[1,5] * x_State[5] + A_Sys[1,6] * x_State[6] + A_Sys[1,7] * x_State[7] + B_Sys[1,0] * u_Control[0] + B_Sys[1,1] * u_Control[1] + B_Sys[1,2] * u_Control[2] + B_Sys[1,3] * u_Control[3] + B_Sys[1,4] * u_Control[4] + B_Sys[1,5] * u_Control[5] + L_Obs[1,0] * y_Innov[0] + L_Obs[1,1] * y_Innov[1] + L_Obs[1,2] * y_Innov[2] + L_Obs[1,3] * y_Innov[3] + L_Obs[1,4] * y_Innov[4] + L_Obs[1,5] * y_Innov[5] + L_Obs[1,6] * y_Innov[6] + L_Obs[1,7] * y_Innov[7];
x_HatNext[2] := A_Sys[2,0] * x_State[0] + A_Sys[2,1] * x_State[1] + A_Sys[2,2] * x_State[2] + A_Sys[2,3] * x_State[3] + A_Sys[2,4] * x_State[4] + A_Sys[2,5] * x_State[5] + A_Sys[2,6] * x_State[6] + A_Sys[2,7] * x_State[7] + B_Sys[2,0] * u_Control[0] + B_Sys[2,1] * u_Control[1] + B_Sys[2,2] * u_Control[2] + B_Sys[2,3] * u_Control[3] + B_Sys[2,4] * u_Control[4] + B_Sys[2,5] * u_Control[5] + L_Obs[2,0] * y_Innov[0] + L_Obs[2,1] * y_Innov[1] + L_Obs[2,2] * y_Innov[2] + L_Obs[2,3] * y_Innov[3] + L_Obs[2,4] * y_Innov[4] + L_Obs[2,5] * y_Innov[5] + L_Obs[2,6] * y_Innov[6] + L_Obs[2,7] * y_Innov[7];
x_HatNext[3] := A_Sys[3,0] * x_State[0] + A_Sys[3,1] * x_State[1] + A_Sys[3,2] * x_State[2] + A_Sys[3,3] * x_State[3] + A_Sys[3,4] * x_State[4] + A_Sys[3,5] * x_State[5] + A_Sys[3,6] * x_State[6] + A_Sys[3,7] * x_State[7] + B_Sys[3,0] * u_Control[0] + B_Sys[3,1] * u_Control[1] + B_Sys[3,2] * u_Control[2] + B_Sys[3,3] * u_Control[3] + B_Sys[3,4] * u_Control[4] + B_Sys[3,5] * u_Control[5] + L_Obs[3,0] * y_Innov[0] + L_Obs[3,1] * y_Innov[1] + L_Obs[3,2] * y_Innov[2] + L_Obs[3,3] * y_Innov[3] + L_Obs[3,4] * y_Innov[4] + L_Obs[3,5] * y_Innov[5] + L_Obs[3,6] * y_Innov[6] + L_Obs[3,7] * y_Innov[7];
x_HatNext[4] := A_Sys[4,0] * x_State[0] + A_Sys[4,1] * x_State[1] + A_Sys[4,2] * x_State[2] + A_Sys[4,3] * x_State[3] + A_Sys[4,4] * x_State[4] + A_Sys[4,5] * x_State[5] + A_Sys[4,6] * x_State[6] + A_Sys[4,7] * x_State[7] + B_Sys[4,0] * u_Control[0] + B_Sys[4,1] * u_Control[1] + B_Sys[4,2] * u_Control[2] + B_Sys[4,3] * u_Control[3] + B_Sys[4,4] * u_Control[4] + B_Sys[4,5] * u_Control[5] + L_Obs[4,0] * y_Innov[0] + L_Obs[4,1] * y_Innov[1] + L_Obs[4,2] * y_Innov[2] + L_Obs[4,3] * y_Innov[3] + L_Obs[4,4] * y_Innov[4] + L_Obs[4,5] * y_Innov[5] + L_Obs[4,6] * y_Innov[6] + L_Obs[4,7] * y_Innov[7];
x_HatNext[5] := A_Sys[5,0] * x_State[0] + A_Sys[5,1] * x_State[1] + A_Sys[5,2] * x_State[2] + A_Sys[5,3] * x_State[3] + A_Sys[5,4] * x_State[4] + A_Sys[5,5] * x_State[5] + A_Sys[5,6] * x_State[6] + A_Sys[5,7] * x_State[7] + B_Sys[5,0] * u_Control[0] + B_Sys[5,1] * u_Control[1] + B_Sys[5,2] * u_Control[2] + B_Sys[5,3] * u_Control[3] + B_Sys[5,4] * u_Control[4] + B_Sys[5,5] * u_Control[5] + L_Obs[5,0] * y_Innov[0] + L_Obs[5,1] * y_Innov[1] + L_Obs[5,2] * y_Innov[2] + L_Obs[5,3] * y_Innov[3] + L_Obs[5,4] * y_Innov[4] + L_Obs[5,5] * y_Innov[5] + L_Obs[5,6] * y_Innov[6] + L_Obs[5,7] * y_Innov[7];
x_HatNext[6] := A_Sys[6,0] * x_State[0] + A_Sys[6,1] * x_State[1] + A_Sys[6,2] * x_State[2] + A_Sys[6,3] * x_State[3] + A_Sys[6,4] * x_State[4] + A_Sys[6,5] * x_State[5] + A_Sys[6,6] * x_State[6] + A_Sys[6,7] * x_State[7] + B_Sys[6,0] * u_Control[0] + B_Sys[6,1] * u_Control[1] + B_Sys[6,2] * u_Control[2] + B_Sys[6,3] * u_Control[3] + B_Sys[6,4] * u_Control[4] + B_Sys[6,5] * u_Control[5] + L_Obs[6,0] * y_Innov[0] + L_Obs[6,1] * y_Innov[1] + L_Obs[6,2] * y_Innov[2] + L_Obs[6,3] * y_Innov[3] + L_Obs[6,4] * y_Innov[4] + L_Obs[6,5] * y_Innov[5] + L_Obs[6,6] * y_Innov[6] + L_Obs[6,7] * y_Innov[7];
x_HatNext[7] := A_Sys[7,0] * x_State[0] + A_Sys[7,1] * x_State[1] + A_Sys[7,2] * x_State[2] + A_Sys[7,3] * x_State[3] + A_Sys[7,4] * x_State[4] + A_Sys[7,5] * x_State[5] + A_Sys[7,6] * x_State[6] + A_Sys[7,7] * x_State[7] + B_Sys[7,0] * u_Control[0] + B_Sys[7,1] * u_Control[1] + B_Sys[7,2] * u_Control[2] + B_Sys[7,3] * u_Control[3] + B_Sys[7,4] * u_Control[4] + B_Sys[7,5] * u_Control[5] + L_Obs[7,0] * y_Innov[0] + L_Obs[7,1] * y_Innov[1] + L_Obs[7,2] * y_Innov[2] + L_Obs[7,3] * y_Innov[3] + L_Obs[7,4] * y_Innov[4] + L_Obs[7,5] * y_Innov[5] + L_Obs[7,6] * y_Innov[6] + L_Obs[7,7] * y_Innov[7];

x_State[0] := x_HatNext[0];
x_State[1] := x_HatNext[1];
x_State[2] := x_HatNext[2];
x_State[3] := x_HatNext[3];
x_State[4] := x_HatNext[4];
x_State[5] := x_HatNext[5];
x_State[6] := x_HatNext[6];
x_State[7] := x_HatNext[7];

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & SLEW CONSTRAINTS   *)
(* ============================================================================ *)

(* --- 3.1 Assemble Dynamic Reference State Trajectory x_Ref[0..7] --- *)
x_Ref[0] := rDynamicRefFrontForce_N;
x_Ref[1] := rDynamicRefRearForce_N;
x_Ref[2] := rDynamicRefSpeed_mms;
x_Ref[3] := rDynamicRefSepSpeed_ums;
x_Ref[4] := 0.0; (* Target PCB-to-stencil X alignment residual = 0.0 [um] *)
x_Ref[5] := 0.0; (* Target PCB-to-stencil Y alignment residual = 0.0 [um] *)
x_Ref[6] := 0.0; (* Target paste viscosity deviation from nominal = 0.0 [Pa.s] *)
x_Ref[7] := rDynamicRefVac_mbar;

(* --- 3.2 Warm-Start Receding-Horizon Control Shift u_Horiz[k] <- u_Horiz[k+1] --- *)
u_Horiz[0,0] := u_Horiz[1,0];
u_Horiz[0,1] := u_Horiz[1,1];
u_Horiz[0,2] := u_Horiz[1,2];
u_Horiz[0,3] := u_Horiz[1,3];
u_Horiz[0,4] := u_Horiz[1,4];
u_Horiz[0,5] := u_Horiz[1,5];
u_Horiz[1,0] := u_Horiz[2,0];
u_Horiz[1,1] := u_Horiz[2,1];
u_Horiz[1,2] := u_Horiz[2,2];
u_Horiz[1,3] := u_Horiz[2,3];
u_Horiz[1,4] := u_Horiz[2,4];
u_Horiz[1,5] := u_Horiz[2,5];
u_Horiz[2,0] := u_Horiz[3,0];
u_Horiz[2,1] := u_Horiz[3,1];
u_Horiz[2,2] := u_Horiz[3,2];
u_Horiz[2,3] := u_Horiz[3,3];
u_Horiz[2,4] := u_Horiz[3,4];
u_Horiz[2,5] := u_Horiz[3,5];
u_Horiz[3,0] := u_Horiz[4,0];
u_Horiz[3,1] := u_Horiz[4,1];
u_Horiz[3,2] := u_Horiz[4,2];
u_Horiz[3,3] := u_Horiz[4,3];
u_Horiz[3,4] := u_Horiz[4,4];
u_Horiz[3,5] := u_Horiz[4,5];
u_Horiz[4,0] := u_Horiz[5,0];
u_Horiz[4,1] := u_Horiz[5,1];
u_Horiz[4,2] := u_Horiz[5,2];
u_Horiz[4,3] := u_Horiz[5,3];
u_Horiz[4,4] := u_Horiz[5,4];
u_Horiz[4,5] := u_Horiz[5,5];
u_Horiz[5,0] := u_Horiz[6,0];
u_Horiz[5,1] := u_Horiz[6,1];
u_Horiz[5,2] := u_Horiz[6,2];
u_Horiz[5,3] := u_Horiz[6,3];
u_Horiz[5,4] := u_Horiz[6,4];
u_Horiz[5,5] := u_Horiz[6,5];
u_Horiz[6,0] := u_Horiz[7,0];
u_Horiz[6,1] := u_Horiz[7,1];
u_Horiz[6,2] := u_Horiz[7,2];
u_Horiz[6,3] := u_Horiz[7,3];
u_Horiz[6,4] := u_Horiz[7,4];
u_Horiz[6,5] := u_Horiz[7,5];
u_Horiz[7,0] := u_Horiz[6,0];
u_Horiz[7,1] := u_Horiz[6,1];
u_Horiz[7,2] := u_Horiz[6,2];
u_Horiz[7,3] := u_Horiz[6,3];
u_Horiz[7,4] := u_Horiz[6,4];
u_Horiz[7,5] := u_Horiz[6,5];

(* Seed Initial Prediction State x_Pred[0, 0..7] from Current Estimated State x_State *)
x_Pred[0,0] := x_State[0];
x_Pred[0,1] := x_State[1];
x_Pred[0,2] := x_State[2];
x_Pred[0,3] := x_State[3];
x_Pred[0,4] := x_State[4];
x_Pred[0,5] := x_State[5];
x_Pred[0,6] := x_State[6];
x_Pred[0,7] := x_State[7];

(* Adaptive Gradient Descent Step Size based on SMT Print Cycle Active Phase *)
IF (eState = 11) AND ((iSubStep = 8) OR (iSubStep = 9) OR (iSubStep = 10)) THEN
    rMpcAlphaEff := 0.016; (* Tight closed-loop convergence during squeegee stroke & peel *)
ELSE
    rMpcAlphaEff := rMpcStepSize;
END_IF;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS 1 OF 2 (UNROLLED N=8 HORIZON)        *)
(* ======================================================================== *)
rMpcCostCurr := 0.0;

(* --- Pass 1 Forward Prediction Step k=0 -> k=1 --- *)
x_Pred[1,0] := A_Sys[0,0] * x_Pred[0,0] + A_Sys[0,1] * x_Pred[0,1] + A_Sys[0,2] * x_Pred[0,2] + A_Sys[0,3] * x_Pred[0,3] + A_Sys[0,4] * x_Pred[0,4] + A_Sys[0,5] * x_Pred[0,5] + A_Sys[0,6] * x_Pred[0,6] + A_Sys[0,7] * x_Pred[0,7] + B_Sys[0,0] * u_Horiz[0,0] + B_Sys[0,1] * u_Horiz[0,1] + B_Sys[0,2] * u_Horiz[0,2] + B_Sys[0,3] * u_Horiz[0,3] + B_Sys[0,4] * u_Horiz[0,4] + B_Sys[0,5] * u_Horiz[0,5];
x_Pred[1,1] := A_Sys[1,0] * x_Pred[0,0] + A_Sys[1,1] * x_Pred[0,1] + A_Sys[1,2] * x_Pred[0,2] + A_Sys[1,3] * x_Pred[0,3] + A_Sys[1,4] * x_Pred[0,4] + A_Sys[1,5] * x_Pred[0,5] + A_Sys[1,6] * x_Pred[0,6] + A_Sys[1,7] * x_Pred[0,7] + B_Sys[1,0] * u_Horiz[0,0] + B_Sys[1,1] * u_Horiz[0,1] + B_Sys[1,2] * u_Horiz[0,2] + B_Sys[1,3] * u_Horiz[0,3] + B_Sys[1,4] * u_Horiz[0,4] + B_Sys[1,5] * u_Horiz[0,5];
x_Pred[1,2] := A_Sys[2,0] * x_Pred[0,0] + A_Sys[2,1] * x_Pred[0,1] + A_Sys[2,2] * x_Pred[0,2] + A_Sys[2,3] * x_Pred[0,3] + A_Sys[2,4] * x_Pred[0,4] + A_Sys[2,5] * x_Pred[0,5] + A_Sys[2,6] * x_Pred[0,6] + A_Sys[2,7] * x_Pred[0,7] + B_Sys[2,0] * u_Horiz[0,0] + B_Sys[2,1] * u_Horiz[0,1] + B_Sys[2,2] * u_Horiz[0,2] + B_Sys[2,3] * u_Horiz[0,3] + B_Sys[2,4] * u_Horiz[0,4] + B_Sys[2,5] * u_Horiz[0,5];
x_Pred[1,3] := A_Sys[3,0] * x_Pred[0,0] + A_Sys[3,1] * x_Pred[0,1] + A_Sys[3,2] * x_Pred[0,2] + A_Sys[3,3] * x_Pred[0,3] + A_Sys[3,4] * x_Pred[0,4] + A_Sys[3,5] * x_Pred[0,5] + A_Sys[3,6] * x_Pred[0,6] + A_Sys[3,7] * x_Pred[0,7] + B_Sys[3,0] * u_Horiz[0,0] + B_Sys[3,1] * u_Horiz[0,1] + B_Sys[3,2] * u_Horiz[0,2] + B_Sys[3,3] * u_Horiz[0,3] + B_Sys[3,4] * u_Horiz[0,4] + B_Sys[3,5] * u_Horiz[0,5];
x_Pred[1,4] := A_Sys[4,0] * x_Pred[0,0] + A_Sys[4,1] * x_Pred[0,1] + A_Sys[4,2] * x_Pred[0,2] + A_Sys[4,3] * x_Pred[0,3] + A_Sys[4,4] * x_Pred[0,4] + A_Sys[4,5] * x_Pred[0,5] + A_Sys[4,6] * x_Pred[0,6] + A_Sys[4,7] * x_Pred[0,7] + B_Sys[4,0] * u_Horiz[0,0] + B_Sys[4,1] * u_Horiz[0,1] + B_Sys[4,2] * u_Horiz[0,2] + B_Sys[4,3] * u_Horiz[0,3] + B_Sys[4,4] * u_Horiz[0,4] + B_Sys[4,5] * u_Horiz[0,5];
x_Pred[1,5] := A_Sys[5,0] * x_Pred[0,0] + A_Sys[5,1] * x_Pred[0,1] + A_Sys[5,2] * x_Pred[0,2] + A_Sys[5,3] * x_Pred[0,3] + A_Sys[5,4] * x_Pred[0,4] + A_Sys[5,5] * x_Pred[0,5] + A_Sys[5,6] * x_Pred[0,6] + A_Sys[5,7] * x_Pred[0,7] + B_Sys[5,0] * u_Horiz[0,0] + B_Sys[5,1] * u_Horiz[0,1] + B_Sys[5,2] * u_Horiz[0,2] + B_Sys[5,3] * u_Horiz[0,3] + B_Sys[5,4] * u_Horiz[0,4] + B_Sys[5,5] * u_Horiz[0,5];
x_Pred[1,6] := A_Sys[6,0] * x_Pred[0,0] + A_Sys[6,1] * x_Pred[0,1] + A_Sys[6,2] * x_Pred[0,2] + A_Sys[6,3] * x_Pred[0,3] + A_Sys[6,4] * x_Pred[0,4] + A_Sys[6,5] * x_Pred[0,5] + A_Sys[6,6] * x_Pred[0,6] + A_Sys[6,7] * x_Pred[0,7] + B_Sys[6,0] * u_Horiz[0,0] + B_Sys[6,1] * u_Horiz[0,1] + B_Sys[6,2] * u_Horiz[0,2] + B_Sys[6,3] * u_Horiz[0,3] + B_Sys[6,4] * u_Horiz[0,4] + B_Sys[6,5] * u_Horiz[0,5];
x_Pred[1,7] := A_Sys[7,0] * x_Pred[0,0] + A_Sys[7,1] * x_Pred[0,1] + A_Sys[7,2] * x_Pred[0,2] + A_Sys[7,3] * x_Pred[0,3] + A_Sys[7,4] * x_Pred[0,4] + A_Sys[7,5] * x_Pred[0,5] + A_Sys[7,6] * x_Pred[0,6] + A_Sys[7,7] * x_Pred[0,7] + B_Sys[7,0] * u_Horiz[0,0] + B_Sys[7,1] * u_Horiz[0,1] + B_Sys[7,2] * u_Horiz[0,2] + B_Sys[7,3] * u_Horiz[0,3] + B_Sys[7,4] * u_Horiz[0,4] + B_Sys[7,5] * u_Horiz[0,5];
arrMpcErr[0,0] := x_Pred[0,0] - x_Ref[0];
arrMpcErr[0,1] := x_Pred[0,1] - x_Ref[1];
arrMpcErr[0,2] := x_Pred[0,2] - x_Ref[2];
arrMpcErr[0,3] := x_Pred[0,3] - x_Ref[3];
arrMpcErr[0,4] := x_Pred[0,4] - x_Ref[4];
arrMpcErr[0,5] := x_Pred[0,5] - x_Ref[5];
arrMpcErr[0,6] := x_Pred[0,6] - x_Ref[6];
arrMpcErr[0,7] := x_Pred[0,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[0,0] * Q_MPC[0,0] * arrMpcErr[0,0] + arrMpcErr[0,1] * Q_MPC[1,1] * arrMpcErr[0,1] + arrMpcErr[0,2] * Q_MPC[2,2] * arrMpcErr[0,2] + arrMpcErr[0,3] * Q_MPC[3,3] * arrMpcErr[0,3] + arrMpcErr[0,4] * Q_MPC[4,4] * arrMpcErr[0,4] + arrMpcErr[0,5] * Q_MPC[5,5] * arrMpcErr[0,5] + arrMpcErr[0,6] * Q_MPC[6,6] * arrMpcErr[0,6] + arrMpcErr[0,7] * Q_MPC[7,7] * arrMpcErr[0,7] + 2.0 * arrMpcErr[0,4] * Q_MPC[4,5] * arrMpcErr[0,5] + u_Horiz[0,0] * R_MPC[0,0] * u_Horiz[0,0] + u_Horiz[0,1] * R_MPC[1,1] * u_Horiz[0,1] + u_Horiz[0,2] * R_MPC[2,2] * u_Horiz[0,2] + u_Horiz[0,3] * R_MPC[3,3] * u_Horiz[0,3] + u_Horiz[0,4] * R_MPC[4,4] * u_Horiz[0,4] + u_Horiz[0,5] * R_MPC[5,5] * u_Horiz[0,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=1 -> k=2 --- *)
x_Pred[2,0] := A_Sys[0,0] * x_Pred[1,0] + A_Sys[0,1] * x_Pred[1,1] + A_Sys[0,2] * x_Pred[1,2] + A_Sys[0,3] * x_Pred[1,3] + A_Sys[0,4] * x_Pred[1,4] + A_Sys[0,5] * x_Pred[1,5] + A_Sys[0,6] * x_Pred[1,6] + A_Sys[0,7] * x_Pred[1,7] + B_Sys[0,0] * u_Horiz[1,0] + B_Sys[0,1] * u_Horiz[1,1] + B_Sys[0,2] * u_Horiz[1,2] + B_Sys[0,3] * u_Horiz[1,3] + B_Sys[0,4] * u_Horiz[1,4] + B_Sys[0,5] * u_Horiz[1,5];
x_Pred[2,1] := A_Sys[1,0] * x_Pred[1,0] + A_Sys[1,1] * x_Pred[1,1] + A_Sys[1,2] * x_Pred[1,2] + A_Sys[1,3] * x_Pred[1,3] + A_Sys[1,4] * x_Pred[1,4] + A_Sys[1,5] * x_Pred[1,5] + A_Sys[1,6] * x_Pred[1,6] + A_Sys[1,7] * x_Pred[1,7] + B_Sys[1,0] * u_Horiz[1,0] + B_Sys[1,1] * u_Horiz[1,1] + B_Sys[1,2] * u_Horiz[1,2] + B_Sys[1,3] * u_Horiz[1,3] + B_Sys[1,4] * u_Horiz[1,4] + B_Sys[1,5] * u_Horiz[1,5];
x_Pred[2,2] := A_Sys[2,0] * x_Pred[1,0] + A_Sys[2,1] * x_Pred[1,1] + A_Sys[2,2] * x_Pred[1,2] + A_Sys[2,3] * x_Pred[1,3] + A_Sys[2,4] * x_Pred[1,4] + A_Sys[2,5] * x_Pred[1,5] + A_Sys[2,6] * x_Pred[1,6] + A_Sys[2,7] * x_Pred[1,7] + B_Sys[2,0] * u_Horiz[1,0] + B_Sys[2,1] * u_Horiz[1,1] + B_Sys[2,2] * u_Horiz[1,2] + B_Sys[2,3] * u_Horiz[1,3] + B_Sys[2,4] * u_Horiz[1,4] + B_Sys[2,5] * u_Horiz[1,5];
x_Pred[2,3] := A_Sys[3,0] * x_Pred[1,0] + A_Sys[3,1] * x_Pred[1,1] + A_Sys[3,2] * x_Pred[1,2] + A_Sys[3,3] * x_Pred[1,3] + A_Sys[3,4] * x_Pred[1,4] + A_Sys[3,5] * x_Pred[1,5] + A_Sys[3,6] * x_Pred[1,6] + A_Sys[3,7] * x_Pred[1,7] + B_Sys[3,0] * u_Horiz[1,0] + B_Sys[3,1] * u_Horiz[1,1] + B_Sys[3,2] * u_Horiz[1,2] + B_Sys[3,3] * u_Horiz[1,3] + B_Sys[3,4] * u_Horiz[1,4] + B_Sys[3,5] * u_Horiz[1,5];
x_Pred[2,4] := A_Sys[4,0] * x_Pred[1,0] + A_Sys[4,1] * x_Pred[1,1] + A_Sys[4,2] * x_Pred[1,2] + A_Sys[4,3] * x_Pred[1,3] + A_Sys[4,4] * x_Pred[1,4] + A_Sys[4,5] * x_Pred[1,5] + A_Sys[4,6] * x_Pred[1,6] + A_Sys[4,7] * x_Pred[1,7] + B_Sys[4,0] * u_Horiz[1,0] + B_Sys[4,1] * u_Horiz[1,1] + B_Sys[4,2] * u_Horiz[1,2] + B_Sys[4,3] * u_Horiz[1,3] + B_Sys[4,4] * u_Horiz[1,4] + B_Sys[4,5] * u_Horiz[1,5];
x_Pred[2,5] := A_Sys[5,0] * x_Pred[1,0] + A_Sys[5,1] * x_Pred[1,1] + A_Sys[5,2] * x_Pred[1,2] + A_Sys[5,3] * x_Pred[1,3] + A_Sys[5,4] * x_Pred[1,4] + A_Sys[5,5] * x_Pred[1,5] + A_Sys[5,6] * x_Pred[1,6] + A_Sys[5,7] * x_Pred[1,7] + B_Sys[5,0] * u_Horiz[1,0] + B_Sys[5,1] * u_Horiz[1,1] + B_Sys[5,2] * u_Horiz[1,2] + B_Sys[5,3] * u_Horiz[1,3] + B_Sys[5,4] * u_Horiz[1,4] + B_Sys[5,5] * u_Horiz[1,5];
x_Pred[2,6] := A_Sys[6,0] * x_Pred[1,0] + A_Sys[6,1] * x_Pred[1,1] + A_Sys[6,2] * x_Pred[1,2] + A_Sys[6,3] * x_Pred[1,3] + A_Sys[6,4] * x_Pred[1,4] + A_Sys[6,5] * x_Pred[1,5] + A_Sys[6,6] * x_Pred[1,6] + A_Sys[6,7] * x_Pred[1,7] + B_Sys[6,0] * u_Horiz[1,0] + B_Sys[6,1] * u_Horiz[1,1] + B_Sys[6,2] * u_Horiz[1,2] + B_Sys[6,3] * u_Horiz[1,3] + B_Sys[6,4] * u_Horiz[1,4] + B_Sys[6,5] * u_Horiz[1,5];
x_Pred[2,7] := A_Sys[7,0] * x_Pred[1,0] + A_Sys[7,1] * x_Pred[1,1] + A_Sys[7,2] * x_Pred[1,2] + A_Sys[7,3] * x_Pred[1,3] + A_Sys[7,4] * x_Pred[1,4] + A_Sys[7,5] * x_Pred[1,5] + A_Sys[7,6] * x_Pred[1,6] + A_Sys[7,7] * x_Pred[1,7] + B_Sys[7,0] * u_Horiz[1,0] + B_Sys[7,1] * u_Horiz[1,1] + B_Sys[7,2] * u_Horiz[1,2] + B_Sys[7,3] * u_Horiz[1,3] + B_Sys[7,4] * u_Horiz[1,4] + B_Sys[7,5] * u_Horiz[1,5];
arrMpcErr[1,0] := x_Pred[1,0] - x_Ref[0];
arrMpcErr[1,1] := x_Pred[1,1] - x_Ref[1];
arrMpcErr[1,2] := x_Pred[1,2] - x_Ref[2];
arrMpcErr[1,3] := x_Pred[1,3] - x_Ref[3];
arrMpcErr[1,4] := x_Pred[1,4] - x_Ref[4];
arrMpcErr[1,5] := x_Pred[1,5] - x_Ref[5];
arrMpcErr[1,6] := x_Pred[1,6] - x_Ref[6];
arrMpcErr[1,7] := x_Pred[1,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[1,0] * Q_MPC[0,0] * arrMpcErr[1,0] + arrMpcErr[1,1] * Q_MPC[1,1] * arrMpcErr[1,1] + arrMpcErr[1,2] * Q_MPC[2,2] * arrMpcErr[1,2] + arrMpcErr[1,3] * Q_MPC[3,3] * arrMpcErr[1,3] + arrMpcErr[1,4] * Q_MPC[4,4] * arrMpcErr[1,4] + arrMpcErr[1,5] * Q_MPC[5,5] * arrMpcErr[1,5] + arrMpcErr[1,6] * Q_MPC[6,6] * arrMpcErr[1,6] + arrMpcErr[1,7] * Q_MPC[7,7] * arrMpcErr[1,7] + 2.0 * arrMpcErr[1,4] * Q_MPC[4,5] * arrMpcErr[1,5] + u_Horiz[1,0] * R_MPC[0,0] * u_Horiz[1,0] + u_Horiz[1,1] * R_MPC[1,1] * u_Horiz[1,1] + u_Horiz[1,2] * R_MPC[2,2] * u_Horiz[1,2] + u_Horiz[1,3] * R_MPC[3,3] * u_Horiz[1,3] + u_Horiz[1,4] * R_MPC[4,4] * u_Horiz[1,4] + u_Horiz[1,5] * R_MPC[5,5] * u_Horiz[1,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=2 -> k=3 --- *)
x_Pred[3,0] := A_Sys[0,0] * x_Pred[2,0] + A_Sys[0,1] * x_Pred[2,1] + A_Sys[0,2] * x_Pred[2,2] + A_Sys[0,3] * x_Pred[2,3] + A_Sys[0,4] * x_Pred[2,4] + A_Sys[0,5] * x_Pred[2,5] + A_Sys[0,6] * x_Pred[2,6] + A_Sys[0,7] * x_Pred[2,7] + B_Sys[0,0] * u_Horiz[2,0] + B_Sys[0,1] * u_Horiz[2,1] + B_Sys[0,2] * u_Horiz[2,2] + B_Sys[0,3] * u_Horiz[2,3] + B_Sys[0,4] * u_Horiz[2,4] + B_Sys[0,5] * u_Horiz[2,5];
x_Pred[3,1] := A_Sys[1,0] * x_Pred[2,0] + A_Sys[1,1] * x_Pred[2,1] + A_Sys[1,2] * x_Pred[2,2] + A_Sys[1,3] * x_Pred[2,3] + A_Sys[1,4] * x_Pred[2,4] + A_Sys[1,5] * x_Pred[2,5] + A_Sys[1,6] * x_Pred[2,6] + A_Sys[1,7] * x_Pred[2,7] + B_Sys[1,0] * u_Horiz[2,0] + B_Sys[1,1] * u_Horiz[2,1] + B_Sys[1,2] * u_Horiz[2,2] + B_Sys[1,3] * u_Horiz[2,3] + B_Sys[1,4] * u_Horiz[2,4] + B_Sys[1,5] * u_Horiz[2,5];
x_Pred[3,2] := A_Sys[2,0] * x_Pred[2,0] + A_Sys[2,1] * x_Pred[2,1] + A_Sys[2,2] * x_Pred[2,2] + A_Sys[2,3] * x_Pred[2,3] + A_Sys[2,4] * x_Pred[2,4] + A_Sys[2,5] * x_Pred[2,5] + A_Sys[2,6] * x_Pred[2,6] + A_Sys[2,7] * x_Pred[2,7] + B_Sys[2,0] * u_Horiz[2,0] + B_Sys[2,1] * u_Horiz[2,1] + B_Sys[2,2] * u_Horiz[2,2] + B_Sys[2,3] * u_Horiz[2,3] + B_Sys[2,4] * u_Horiz[2,4] + B_Sys[2,5] * u_Horiz[2,5];
x_Pred[3,3] := A_Sys[3,0] * x_Pred[2,0] + A_Sys[3,1] * x_Pred[2,1] + A_Sys[3,2] * x_Pred[2,2] + A_Sys[3,3] * x_Pred[2,3] + A_Sys[3,4] * x_Pred[2,4] + A_Sys[3,5] * x_Pred[2,5] + A_Sys[3,6] * x_Pred[2,6] + A_Sys[3,7] * x_Pred[2,7] + B_Sys[3,0] * u_Horiz[2,0] + B_Sys[3,1] * u_Horiz[2,1] + B_Sys[3,2] * u_Horiz[2,2] + B_Sys[3,3] * u_Horiz[2,3] + B_Sys[3,4] * u_Horiz[2,4] + B_Sys[3,5] * u_Horiz[2,5];
x_Pred[3,4] := A_Sys[4,0] * x_Pred[2,0] + A_Sys[4,1] * x_Pred[2,1] + A_Sys[4,2] * x_Pred[2,2] + A_Sys[4,3] * x_Pred[2,3] + A_Sys[4,4] * x_Pred[2,4] + A_Sys[4,5] * x_Pred[2,5] + A_Sys[4,6] * x_Pred[2,6] + A_Sys[4,7] * x_Pred[2,7] + B_Sys[4,0] * u_Horiz[2,0] + B_Sys[4,1] * u_Horiz[2,1] + B_Sys[4,2] * u_Horiz[2,2] + B_Sys[4,3] * u_Horiz[2,3] + B_Sys[4,4] * u_Horiz[2,4] + B_Sys[4,5] * u_Horiz[2,5];
x_Pred[3,5] := A_Sys[5,0] * x_Pred[2,0] + A_Sys[5,1] * x_Pred[2,1] + A_Sys[5,2] * x_Pred[2,2] + A_Sys[5,3] * x_Pred[2,3] + A_Sys[5,4] * x_Pred[2,4] + A_Sys[5,5] * x_Pred[2,5] + A_Sys[5,6] * x_Pred[2,6] + A_Sys[5,7] * x_Pred[2,7] + B_Sys[5,0] * u_Horiz[2,0] + B_Sys[5,1] * u_Horiz[2,1] + B_Sys[5,2] * u_Horiz[2,2] + B_Sys[5,3] * u_Horiz[2,3] + B_Sys[5,4] * u_Horiz[2,4] + B_Sys[5,5] * u_Horiz[2,5];
x_Pred[3,6] := A_Sys[6,0] * x_Pred[2,0] + A_Sys[6,1] * x_Pred[2,1] + A_Sys[6,2] * x_Pred[2,2] + A_Sys[6,3] * x_Pred[2,3] + A_Sys[6,4] * x_Pred[2,4] + A_Sys[6,5] * x_Pred[2,5] + A_Sys[6,6] * x_Pred[2,6] + A_Sys[6,7] * x_Pred[2,7] + B_Sys[6,0] * u_Horiz[2,0] + B_Sys[6,1] * u_Horiz[2,1] + B_Sys[6,2] * u_Horiz[2,2] + B_Sys[6,3] * u_Horiz[2,3] + B_Sys[6,4] * u_Horiz[2,4] + B_Sys[6,5] * u_Horiz[2,5];
x_Pred[3,7] := A_Sys[7,0] * x_Pred[2,0] + A_Sys[7,1] * x_Pred[2,1] + A_Sys[7,2] * x_Pred[2,2] + A_Sys[7,3] * x_Pred[2,3] + A_Sys[7,4] * x_Pred[2,4] + A_Sys[7,5] * x_Pred[2,5] + A_Sys[7,6] * x_Pred[2,6] + A_Sys[7,7] * x_Pred[2,7] + B_Sys[7,0] * u_Horiz[2,0] + B_Sys[7,1] * u_Horiz[2,1] + B_Sys[7,2] * u_Horiz[2,2] + B_Sys[7,3] * u_Horiz[2,3] + B_Sys[7,4] * u_Horiz[2,4] + B_Sys[7,5] * u_Horiz[2,5];
arrMpcErr[2,0] := x_Pred[2,0] - x_Ref[0];
arrMpcErr[2,1] := x_Pred[2,1] - x_Ref[1];
arrMpcErr[2,2] := x_Pred[2,2] - x_Ref[2];
arrMpcErr[2,3] := x_Pred[2,3] - x_Ref[3];
arrMpcErr[2,4] := x_Pred[2,4] - x_Ref[4];
arrMpcErr[2,5] := x_Pred[2,5] - x_Ref[5];
arrMpcErr[2,6] := x_Pred[2,6] - x_Ref[6];
arrMpcErr[2,7] := x_Pred[2,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[2,0] * Q_MPC[0,0] * arrMpcErr[2,0] + arrMpcErr[2,1] * Q_MPC[1,1] * arrMpcErr[2,1] + arrMpcErr[2,2] * Q_MPC[2,2] * arrMpcErr[2,2] + arrMpcErr[2,3] * Q_MPC[3,3] * arrMpcErr[2,3] + arrMpcErr[2,4] * Q_MPC[4,4] * arrMpcErr[2,4] + arrMpcErr[2,5] * Q_MPC[5,5] * arrMpcErr[2,5] + arrMpcErr[2,6] * Q_MPC[6,6] * arrMpcErr[2,6] + arrMpcErr[2,7] * Q_MPC[7,7] * arrMpcErr[2,7] + 2.0 * arrMpcErr[2,4] * Q_MPC[4,5] * arrMpcErr[2,5] + u_Horiz[2,0] * R_MPC[0,0] * u_Horiz[2,0] + u_Horiz[2,1] * R_MPC[1,1] * u_Horiz[2,1] + u_Horiz[2,2] * R_MPC[2,2] * u_Horiz[2,2] + u_Horiz[2,3] * R_MPC[3,3] * u_Horiz[2,3] + u_Horiz[2,4] * R_MPC[4,4] * u_Horiz[2,4] + u_Horiz[2,5] * R_MPC[5,5] * u_Horiz[2,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=3 -> k=4 --- *)
x_Pred[4,0] := A_Sys[0,0] * x_Pred[3,0] + A_Sys[0,1] * x_Pred[3,1] + A_Sys[0,2] * x_Pred[3,2] + A_Sys[0,3] * x_Pred[3,3] + A_Sys[0,4] * x_Pred[3,4] + A_Sys[0,5] * x_Pred[3,5] + A_Sys[0,6] * x_Pred[3,6] + A_Sys[0,7] * x_Pred[3,7] + B_Sys[0,0] * u_Horiz[3,0] + B_Sys[0,1] * u_Horiz[3,1] + B_Sys[0,2] * u_Horiz[3,2] + B_Sys[0,3] * u_Horiz[3,3] + B_Sys[0,4] * u_Horiz[3,4] + B_Sys[0,5] * u_Horiz[3,5];
x_Pred[4,1] := A_Sys[1,0] * x_Pred[3,0] + A_Sys[1,1] * x_Pred[3,1] + A_Sys[1,2] * x_Pred[3,2] + A_Sys[1,3] * x_Pred[3,3] + A_Sys[1,4] * x_Pred[3,4] + A_Sys[1,5] * x_Pred[3,5] + A_Sys[1,6] * x_Pred[3,6] + A_Sys[1,7] * x_Pred[3,7] + B_Sys[1,0] * u_Horiz[3,0] + B_Sys[1,1] * u_Horiz[3,1] + B_Sys[1,2] * u_Horiz[3,2] + B_Sys[1,3] * u_Horiz[3,3] + B_Sys[1,4] * u_Horiz[3,4] + B_Sys[1,5] * u_Horiz[3,5];
x_Pred[4,2] := A_Sys[2,0] * x_Pred[3,0] + A_Sys[2,1] * x_Pred[3,1] + A_Sys[2,2] * x_Pred[3,2] + A_Sys[2,3] * x_Pred[3,3] + A_Sys[2,4] * x_Pred[3,4] + A_Sys[2,5] * x_Pred[3,5] + A_Sys[2,6] * x_Pred[3,6] + A_Sys[2,7] * x_Pred[3,7] + B_Sys[2,0] * u_Horiz[3,0] + B_Sys[2,1] * u_Horiz[3,1] + B_Sys[2,2] * u_Horiz[3,2] + B_Sys[2,3] * u_Horiz[3,3] + B_Sys[2,4] * u_Horiz[3,4] + B_Sys[2,5] * u_Horiz[3,5];
x_Pred[4,3] := A_Sys[3,0] * x_Pred[3,0] + A_Sys[3,1] * x_Pred[3,1] + A_Sys[3,2] * x_Pred[3,2] + A_Sys[3,3] * x_Pred[3,3] + A_Sys[3,4] * x_Pred[3,4] + A_Sys[3,5] * x_Pred[3,5] + A_Sys[3,6] * x_Pred[3,6] + A_Sys[3,7] * x_Pred[3,7] + B_Sys[3,0] * u_Horiz[3,0] + B_Sys[3,1] * u_Horiz[3,1] + B_Sys[3,2] * u_Horiz[3,2] + B_Sys[3,3] * u_Horiz[3,3] + B_Sys[3,4] * u_Horiz[3,4] + B_Sys[3,5] * u_Horiz[3,5];
x_Pred[4,4] := A_Sys[4,0] * x_Pred[3,0] + A_Sys[4,1] * x_Pred[3,1] + A_Sys[4,2] * x_Pred[3,2] + A_Sys[4,3] * x_Pred[3,3] + A_Sys[4,4] * x_Pred[3,4] + A_Sys[4,5] * x_Pred[3,5] + A_Sys[4,6] * x_Pred[3,6] + A_Sys[4,7] * x_Pred[3,7] + B_Sys[4,0] * u_Horiz[3,0] + B_Sys[4,1] * u_Horiz[3,1] + B_Sys[4,2] * u_Horiz[3,2] + B_Sys[4,3] * u_Horiz[3,3] + B_Sys[4,4] * u_Horiz[3,4] + B_Sys[4,5] * u_Horiz[3,5];
x_Pred[4,5] := A_Sys[5,0] * x_Pred[3,0] + A_Sys[5,1] * x_Pred[3,1] + A_Sys[5,2] * x_Pred[3,2] + A_Sys[5,3] * x_Pred[3,3] + A_Sys[5,4] * x_Pred[3,4] + A_Sys[5,5] * x_Pred[3,5] + A_Sys[5,6] * x_Pred[3,6] + A_Sys[5,7] * x_Pred[3,7] + B_Sys[5,0] * u_Horiz[3,0] + B_Sys[5,1] * u_Horiz[3,1] + B_Sys[5,2] * u_Horiz[3,2] + B_Sys[5,3] * u_Horiz[3,3] + B_Sys[5,4] * u_Horiz[3,4] + B_Sys[5,5] * u_Horiz[3,5];
x_Pred[4,6] := A_Sys[6,0] * x_Pred[3,0] + A_Sys[6,1] * x_Pred[3,1] + A_Sys[6,2] * x_Pred[3,2] + A_Sys[6,3] * x_Pred[3,3] + A_Sys[6,4] * x_Pred[3,4] + A_Sys[6,5] * x_Pred[3,5] + A_Sys[6,6] * x_Pred[3,6] + A_Sys[6,7] * x_Pred[3,7] + B_Sys[6,0] * u_Horiz[3,0] + B_Sys[6,1] * u_Horiz[3,1] + B_Sys[6,2] * u_Horiz[3,2] + B_Sys[6,3] * u_Horiz[3,3] + B_Sys[6,4] * u_Horiz[3,4] + B_Sys[6,5] * u_Horiz[3,5];
x_Pred[4,7] := A_Sys[7,0] * x_Pred[3,0] + A_Sys[7,1] * x_Pred[3,1] + A_Sys[7,2] * x_Pred[3,2] + A_Sys[7,3] * x_Pred[3,3] + A_Sys[7,4] * x_Pred[3,4] + A_Sys[7,5] * x_Pred[3,5] + A_Sys[7,6] * x_Pred[3,6] + A_Sys[7,7] * x_Pred[3,7] + B_Sys[7,0] * u_Horiz[3,0] + B_Sys[7,1] * u_Horiz[3,1] + B_Sys[7,2] * u_Horiz[3,2] + B_Sys[7,3] * u_Horiz[3,3] + B_Sys[7,4] * u_Horiz[3,4] + B_Sys[7,5] * u_Horiz[3,5];
arrMpcErr[3,0] := x_Pred[3,0] - x_Ref[0];
arrMpcErr[3,1] := x_Pred[3,1] - x_Ref[1];
arrMpcErr[3,2] := x_Pred[3,2] - x_Ref[2];
arrMpcErr[3,3] := x_Pred[3,3] - x_Ref[3];
arrMpcErr[3,4] := x_Pred[3,4] - x_Ref[4];
arrMpcErr[3,5] := x_Pred[3,5] - x_Ref[5];
arrMpcErr[3,6] := x_Pred[3,6] - x_Ref[6];
arrMpcErr[3,7] := x_Pred[3,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[3,0] * Q_MPC[0,0] * arrMpcErr[3,0] + arrMpcErr[3,1] * Q_MPC[1,1] * arrMpcErr[3,1] + arrMpcErr[3,2] * Q_MPC[2,2] * arrMpcErr[3,2] + arrMpcErr[3,3] * Q_MPC[3,3] * arrMpcErr[3,3] + arrMpcErr[3,4] * Q_MPC[4,4] * arrMpcErr[3,4] + arrMpcErr[3,5] * Q_MPC[5,5] * arrMpcErr[3,5] + arrMpcErr[3,6] * Q_MPC[6,6] * arrMpcErr[3,6] + arrMpcErr[3,7] * Q_MPC[7,7] * arrMpcErr[3,7] + 2.0 * arrMpcErr[3,4] * Q_MPC[4,5] * arrMpcErr[3,5] + u_Horiz[3,0] * R_MPC[0,0] * u_Horiz[3,0] + u_Horiz[3,1] * R_MPC[1,1] * u_Horiz[3,1] + u_Horiz[3,2] * R_MPC[2,2] * u_Horiz[3,2] + u_Horiz[3,3] * R_MPC[3,3] * u_Horiz[3,3] + u_Horiz[3,4] * R_MPC[4,4] * u_Horiz[3,4] + u_Horiz[3,5] * R_MPC[5,5] * u_Horiz[3,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=4 -> k=5 --- *)
x_Pred[5,0] := A_Sys[0,0] * x_Pred[4,0] + A_Sys[0,1] * x_Pred[4,1] + A_Sys[0,2] * x_Pred[4,2] + A_Sys[0,3] * x_Pred[4,3] + A_Sys[0,4] * x_Pred[4,4] + A_Sys[0,5] * x_Pred[4,5] + A_Sys[0,6] * x_Pred[4,6] + A_Sys[0,7] * x_Pred[4,7] + B_Sys[0,0] * u_Horiz[4,0] + B_Sys[0,1] * u_Horiz[4,1] + B_Sys[0,2] * u_Horiz[4,2] + B_Sys[0,3] * u_Horiz[4,3] + B_Sys[0,4] * u_Horiz[4,4] + B_Sys[0,5] * u_Horiz[4,5];
x_Pred[5,1] := A_Sys[1,0] * x_Pred[4,0] + A_Sys[1,1] * x_Pred[4,1] + A_Sys[1,2] * x_Pred[4,2] + A_Sys[1,3] * x_Pred[4,3] + A_Sys[1,4] * x_Pred[4,4] + A_Sys[1,5] * x_Pred[4,5] + A_Sys[1,6] * x_Pred[4,6] + A_Sys[1,7] * x_Pred[4,7] + B_Sys[1,0] * u_Horiz[4,0] + B_Sys[1,1] * u_Horiz[4,1] + B_Sys[1,2] * u_Horiz[4,2] + B_Sys[1,3] * u_Horiz[4,3] + B_Sys[1,4] * u_Horiz[4,4] + B_Sys[1,5] * u_Horiz[4,5];
x_Pred[5,2] := A_Sys[2,0] * x_Pred[4,0] + A_Sys[2,1] * x_Pred[4,1] + A_Sys[2,2] * x_Pred[4,2] + A_Sys[2,3] * x_Pred[4,3] + A_Sys[2,4] * x_Pred[4,4] + A_Sys[2,5] * x_Pred[4,5] + A_Sys[2,6] * x_Pred[4,6] + A_Sys[2,7] * x_Pred[4,7] + B_Sys[2,0] * u_Horiz[4,0] + B_Sys[2,1] * u_Horiz[4,1] + B_Sys[2,2] * u_Horiz[4,2] + B_Sys[2,3] * u_Horiz[4,3] + B_Sys[2,4] * u_Horiz[4,4] + B_Sys[2,5] * u_Horiz[4,5];
x_Pred[5,3] := A_Sys[3,0] * x_Pred[4,0] + A_Sys[3,1] * x_Pred[4,1] + A_Sys[3,2] * x_Pred[4,2] + A_Sys[3,3] * x_Pred[4,3] + A_Sys[3,4] * x_Pred[4,4] + A_Sys[3,5] * x_Pred[4,5] + A_Sys[3,6] * x_Pred[4,6] + A_Sys[3,7] * x_Pred[4,7] + B_Sys[3,0] * u_Horiz[4,0] + B_Sys[3,1] * u_Horiz[4,1] + B_Sys[3,2] * u_Horiz[4,2] + B_Sys[3,3] * u_Horiz[4,3] + B_Sys[3,4] * u_Horiz[4,4] + B_Sys[3,5] * u_Horiz[4,5];
x_Pred[5,4] := A_Sys[4,0] * x_Pred[4,0] + A_Sys[4,1] * x_Pred[4,1] + A_Sys[4,2] * x_Pred[4,2] + A_Sys[4,3] * x_Pred[4,3] + A_Sys[4,4] * x_Pred[4,4] + A_Sys[4,5] * x_Pred[4,5] + A_Sys[4,6] * x_Pred[4,6] + A_Sys[4,7] * x_Pred[4,7] + B_Sys[4,0] * u_Horiz[4,0] + B_Sys[4,1] * u_Horiz[4,1] + B_Sys[4,2] * u_Horiz[4,2] + B_Sys[4,3] * u_Horiz[4,3] + B_Sys[4,4] * u_Horiz[4,4] + B_Sys[4,5] * u_Horiz[4,5];
x_Pred[5,5] := A_Sys[5,0] * x_Pred[4,0] + A_Sys[5,1] * x_Pred[4,1] + A_Sys[5,2] * x_Pred[4,2] + A_Sys[5,3] * x_Pred[4,3] + A_Sys[5,4] * x_Pred[4,4] + A_Sys[5,5] * x_Pred[4,5] + A_Sys[5,6] * x_Pred[4,6] + A_Sys[5,7] * x_Pred[4,7] + B_Sys[5,0] * u_Horiz[4,0] + B_Sys[5,1] * u_Horiz[4,1] + B_Sys[5,2] * u_Horiz[4,2] + B_Sys[5,3] * u_Horiz[4,3] + B_Sys[5,4] * u_Horiz[4,4] + B_Sys[5,5] * u_Horiz[4,5];
x_Pred[5,6] := A_Sys[6,0] * x_Pred[4,0] + A_Sys[6,1] * x_Pred[4,1] + A_Sys[6,2] * x_Pred[4,2] + A_Sys[6,3] * x_Pred[4,3] + A_Sys[6,4] * x_Pred[4,4] + A_Sys[6,5] * x_Pred[4,5] + A_Sys[6,6] * x_Pred[4,6] + A_Sys[6,7] * x_Pred[4,7] + B_Sys[6,0] * u_Horiz[4,0] + B_Sys[6,1] * u_Horiz[4,1] + B_Sys[6,2] * u_Horiz[4,2] + B_Sys[6,3] * u_Horiz[4,3] + B_Sys[6,4] * u_Horiz[4,4] + B_Sys[6,5] * u_Horiz[4,5];
x_Pred[5,7] := A_Sys[7,0] * x_Pred[4,0] + A_Sys[7,1] * x_Pred[4,1] + A_Sys[7,2] * x_Pred[4,2] + A_Sys[7,3] * x_Pred[4,3] + A_Sys[7,4] * x_Pred[4,4] + A_Sys[7,5] * x_Pred[4,5] + A_Sys[7,6] * x_Pred[4,6] + A_Sys[7,7] * x_Pred[4,7] + B_Sys[7,0] * u_Horiz[4,0] + B_Sys[7,1] * u_Horiz[4,1] + B_Sys[7,2] * u_Horiz[4,2] + B_Sys[7,3] * u_Horiz[4,3] + B_Sys[7,4] * u_Horiz[4,4] + B_Sys[7,5] * u_Horiz[4,5];
arrMpcErr[4,0] := x_Pred[4,0] - x_Ref[0];
arrMpcErr[4,1] := x_Pred[4,1] - x_Ref[1];
arrMpcErr[4,2] := x_Pred[4,2] - x_Ref[2];
arrMpcErr[4,3] := x_Pred[4,3] - x_Ref[3];
arrMpcErr[4,4] := x_Pred[4,4] - x_Ref[4];
arrMpcErr[4,5] := x_Pred[4,5] - x_Ref[5];
arrMpcErr[4,6] := x_Pred[4,6] - x_Ref[6];
arrMpcErr[4,7] := x_Pred[4,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[4,0] * Q_MPC[0,0] * arrMpcErr[4,0] + arrMpcErr[4,1] * Q_MPC[1,1] * arrMpcErr[4,1] + arrMpcErr[4,2] * Q_MPC[2,2] * arrMpcErr[4,2] + arrMpcErr[4,3] * Q_MPC[3,3] * arrMpcErr[4,3] + arrMpcErr[4,4] * Q_MPC[4,4] * arrMpcErr[4,4] + arrMpcErr[4,5] * Q_MPC[5,5] * arrMpcErr[4,5] + arrMpcErr[4,6] * Q_MPC[6,6] * arrMpcErr[4,6] + arrMpcErr[4,7] * Q_MPC[7,7] * arrMpcErr[4,7] + 2.0 * arrMpcErr[4,4] * Q_MPC[4,5] * arrMpcErr[4,5] + u_Horiz[4,0] * R_MPC[0,0] * u_Horiz[4,0] + u_Horiz[4,1] * R_MPC[1,1] * u_Horiz[4,1] + u_Horiz[4,2] * R_MPC[2,2] * u_Horiz[4,2] + u_Horiz[4,3] * R_MPC[3,3] * u_Horiz[4,3] + u_Horiz[4,4] * R_MPC[4,4] * u_Horiz[4,4] + u_Horiz[4,5] * R_MPC[5,5] * u_Horiz[4,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=5 -> k=6 --- *)
x_Pred[6,0] := A_Sys[0,0] * x_Pred[5,0] + A_Sys[0,1] * x_Pred[5,1] + A_Sys[0,2] * x_Pred[5,2] + A_Sys[0,3] * x_Pred[5,3] + A_Sys[0,4] * x_Pred[5,4] + A_Sys[0,5] * x_Pred[5,5] + A_Sys[0,6] * x_Pred[5,6] + A_Sys[0,7] * x_Pred[5,7] + B_Sys[0,0] * u_Horiz[5,0] + B_Sys[0,1] * u_Horiz[5,1] + B_Sys[0,2] * u_Horiz[5,2] + B_Sys[0,3] * u_Horiz[5,3] + B_Sys[0,4] * u_Horiz[5,4] + B_Sys[0,5] * u_Horiz[5,5];
x_Pred[6,1] := A_Sys[1,0] * x_Pred[5,0] + A_Sys[1,1] * x_Pred[5,1] + A_Sys[1,2] * x_Pred[5,2] + A_Sys[1,3] * x_Pred[5,3] + A_Sys[1,4] * x_Pred[5,4] + A_Sys[1,5] * x_Pred[5,5] + A_Sys[1,6] * x_Pred[5,6] + A_Sys[1,7] * x_Pred[5,7] + B_Sys[1,0] * u_Horiz[5,0] + B_Sys[1,1] * u_Horiz[5,1] + B_Sys[1,2] * u_Horiz[5,2] + B_Sys[1,3] * u_Horiz[5,3] + B_Sys[1,4] * u_Horiz[5,4] + B_Sys[1,5] * u_Horiz[5,5];
x_Pred[6,2] := A_Sys[2,0] * x_Pred[5,0] + A_Sys[2,1] * x_Pred[5,1] + A_Sys[2,2] * x_Pred[5,2] + A_Sys[2,3] * x_Pred[5,3] + A_Sys[2,4] * x_Pred[5,4] + A_Sys[2,5] * x_Pred[5,5] + A_Sys[2,6] * x_Pred[5,6] + A_Sys[2,7] * x_Pred[5,7] + B_Sys[2,0] * u_Horiz[5,0] + B_Sys[2,1] * u_Horiz[5,1] + B_Sys[2,2] * u_Horiz[5,2] + B_Sys[2,3] * u_Horiz[5,3] + B_Sys[2,4] * u_Horiz[5,4] + B_Sys[2,5] * u_Horiz[5,5];
x_Pred[6,3] := A_Sys[3,0] * x_Pred[5,0] + A_Sys[3,1] * x_Pred[5,1] + A_Sys[3,2] * x_Pred[5,2] + A_Sys[3,3] * x_Pred[5,3] + A_Sys[3,4] * x_Pred[5,4] + A_Sys[3,5] * x_Pred[5,5] + A_Sys[3,6] * x_Pred[5,6] + A_Sys[3,7] * x_Pred[5,7] + B_Sys[3,0] * u_Horiz[5,0] + B_Sys[3,1] * u_Horiz[5,1] + B_Sys[3,2] * u_Horiz[5,2] + B_Sys[3,3] * u_Horiz[5,3] + B_Sys[3,4] * u_Horiz[5,4] + B_Sys[3,5] * u_Horiz[5,5];
x_Pred[6,4] := A_Sys[4,0] * x_Pred[5,0] + A_Sys[4,1] * x_Pred[5,1] + A_Sys[4,2] * x_Pred[5,2] + A_Sys[4,3] * x_Pred[5,3] + A_Sys[4,4] * x_Pred[5,4] + A_Sys[4,5] * x_Pred[5,5] + A_Sys[4,6] * x_Pred[5,6] + A_Sys[4,7] * x_Pred[5,7] + B_Sys[4,0] * u_Horiz[5,0] + B_Sys[4,1] * u_Horiz[5,1] + B_Sys[4,2] * u_Horiz[5,2] + B_Sys[4,3] * u_Horiz[5,3] + B_Sys[4,4] * u_Horiz[5,4] + B_Sys[4,5] * u_Horiz[5,5];
x_Pred[6,5] := A_Sys[5,0] * x_Pred[5,0] + A_Sys[5,1] * x_Pred[5,1] + A_Sys[5,2] * x_Pred[5,2] + A_Sys[5,3] * x_Pred[5,3] + A_Sys[5,4] * x_Pred[5,4] + A_Sys[5,5] * x_Pred[5,5] + A_Sys[5,6] * x_Pred[5,6] + A_Sys[5,7] * x_Pred[5,7] + B_Sys[5,0] * u_Horiz[5,0] + B_Sys[5,1] * u_Horiz[5,1] + B_Sys[5,2] * u_Horiz[5,2] + B_Sys[5,3] * u_Horiz[5,3] + B_Sys[5,4] * u_Horiz[5,4] + B_Sys[5,5] * u_Horiz[5,5];
x_Pred[6,6] := A_Sys[6,0] * x_Pred[5,0] + A_Sys[6,1] * x_Pred[5,1] + A_Sys[6,2] * x_Pred[5,2] + A_Sys[6,3] * x_Pred[5,3] + A_Sys[6,4] * x_Pred[5,4] + A_Sys[6,5] * x_Pred[5,5] + A_Sys[6,6] * x_Pred[5,6] + A_Sys[6,7] * x_Pred[5,7] + B_Sys[6,0] * u_Horiz[5,0] + B_Sys[6,1] * u_Horiz[5,1] + B_Sys[6,2] * u_Horiz[5,2] + B_Sys[6,3] * u_Horiz[5,3] + B_Sys[6,4] * u_Horiz[5,4] + B_Sys[6,5] * u_Horiz[5,5];
x_Pred[6,7] := A_Sys[7,0] * x_Pred[5,0] + A_Sys[7,1] * x_Pred[5,1] + A_Sys[7,2] * x_Pred[5,2] + A_Sys[7,3] * x_Pred[5,3] + A_Sys[7,4] * x_Pred[5,4] + A_Sys[7,5] * x_Pred[5,5] + A_Sys[7,6] * x_Pred[5,6] + A_Sys[7,7] * x_Pred[5,7] + B_Sys[7,0] * u_Horiz[5,0] + B_Sys[7,1] * u_Horiz[5,1] + B_Sys[7,2] * u_Horiz[5,2] + B_Sys[7,3] * u_Horiz[5,3] + B_Sys[7,4] * u_Horiz[5,4] + B_Sys[7,5] * u_Horiz[5,5];
arrMpcErr[5,0] := x_Pred[5,0] - x_Ref[0];
arrMpcErr[5,1] := x_Pred[5,1] - x_Ref[1];
arrMpcErr[5,2] := x_Pred[5,2] - x_Ref[2];
arrMpcErr[5,3] := x_Pred[5,3] - x_Ref[3];
arrMpcErr[5,4] := x_Pred[5,4] - x_Ref[4];
arrMpcErr[5,5] := x_Pred[5,5] - x_Ref[5];
arrMpcErr[5,6] := x_Pred[5,6] - x_Ref[6];
arrMpcErr[5,7] := x_Pred[5,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[5,0] * Q_MPC[0,0] * arrMpcErr[5,0] + arrMpcErr[5,1] * Q_MPC[1,1] * arrMpcErr[5,1] + arrMpcErr[5,2] * Q_MPC[2,2] * arrMpcErr[5,2] + arrMpcErr[5,3] * Q_MPC[3,3] * arrMpcErr[5,3] + arrMpcErr[5,4] * Q_MPC[4,4] * arrMpcErr[5,4] + arrMpcErr[5,5] * Q_MPC[5,5] * arrMpcErr[5,5] + arrMpcErr[5,6] * Q_MPC[6,6] * arrMpcErr[5,6] + arrMpcErr[5,7] * Q_MPC[7,7] * arrMpcErr[5,7] + 2.0 * arrMpcErr[5,4] * Q_MPC[4,5] * arrMpcErr[5,5] + u_Horiz[5,0] * R_MPC[0,0] * u_Horiz[5,0] + u_Horiz[5,1] * R_MPC[1,1] * u_Horiz[5,1] + u_Horiz[5,2] * R_MPC[2,2] * u_Horiz[5,2] + u_Horiz[5,3] * R_MPC[3,3] * u_Horiz[5,3] + u_Horiz[5,4] * R_MPC[4,4] * u_Horiz[5,4] + u_Horiz[5,5] * R_MPC[5,5] * u_Horiz[5,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=6 -> k=7 --- *)
x_Pred[7,0] := A_Sys[0,0] * x_Pred[6,0] + A_Sys[0,1] * x_Pred[6,1] + A_Sys[0,2] * x_Pred[6,2] + A_Sys[0,3] * x_Pred[6,3] + A_Sys[0,4] * x_Pred[6,4] + A_Sys[0,5] * x_Pred[6,5] + A_Sys[0,6] * x_Pred[6,6] + A_Sys[0,7] * x_Pred[6,7] + B_Sys[0,0] * u_Horiz[6,0] + B_Sys[0,1] * u_Horiz[6,1] + B_Sys[0,2] * u_Horiz[6,2] + B_Sys[0,3] * u_Horiz[6,3] + B_Sys[0,4] * u_Horiz[6,4] + B_Sys[0,5] * u_Horiz[6,5];
x_Pred[7,1] := A_Sys[1,0] * x_Pred[6,0] + A_Sys[1,1] * x_Pred[6,1] + A_Sys[1,2] * x_Pred[6,2] + A_Sys[1,3] * x_Pred[6,3] + A_Sys[1,4] * x_Pred[6,4] + A_Sys[1,5] * x_Pred[6,5] + A_Sys[1,6] * x_Pred[6,6] + A_Sys[1,7] * x_Pred[6,7] + B_Sys[1,0] * u_Horiz[6,0] + B_Sys[1,1] * u_Horiz[6,1] + B_Sys[1,2] * u_Horiz[6,2] + B_Sys[1,3] * u_Horiz[6,3] + B_Sys[1,4] * u_Horiz[6,4] + B_Sys[1,5] * u_Horiz[6,5];
x_Pred[7,2] := A_Sys[2,0] * x_Pred[6,0] + A_Sys[2,1] * x_Pred[6,1] + A_Sys[2,2] * x_Pred[6,2] + A_Sys[2,3] * x_Pred[6,3] + A_Sys[2,4] * x_Pred[6,4] + A_Sys[2,5] * x_Pred[6,5] + A_Sys[2,6] * x_Pred[6,6] + A_Sys[2,7] * x_Pred[6,7] + B_Sys[2,0] * u_Horiz[6,0] + B_Sys[2,1] * u_Horiz[6,1] + B_Sys[2,2] * u_Horiz[6,2] + B_Sys[2,3] * u_Horiz[6,3] + B_Sys[2,4] * u_Horiz[6,4] + B_Sys[2,5] * u_Horiz[6,5];
x_Pred[7,3] := A_Sys[3,0] * x_Pred[6,0] + A_Sys[3,1] * x_Pred[6,1] + A_Sys[3,2] * x_Pred[6,2] + A_Sys[3,3] * x_Pred[6,3] + A_Sys[3,4] * x_Pred[6,4] + A_Sys[3,5] * x_Pred[6,5] + A_Sys[3,6] * x_Pred[6,6] + A_Sys[3,7] * x_Pred[6,7] + B_Sys[3,0] * u_Horiz[6,0] + B_Sys[3,1] * u_Horiz[6,1] + B_Sys[3,2] * u_Horiz[6,2] + B_Sys[3,3] * u_Horiz[6,3] + B_Sys[3,4] * u_Horiz[6,4] + B_Sys[3,5] * u_Horiz[6,5];
x_Pred[7,4] := A_Sys[4,0] * x_Pred[6,0] + A_Sys[4,1] * x_Pred[6,1] + A_Sys[4,2] * x_Pred[6,2] + A_Sys[4,3] * x_Pred[6,3] + A_Sys[4,4] * x_Pred[6,4] + A_Sys[4,5] * x_Pred[6,5] + A_Sys[4,6] * x_Pred[6,6] + A_Sys[4,7] * x_Pred[6,7] + B_Sys[4,0] * u_Horiz[6,0] + B_Sys[4,1] * u_Horiz[6,1] + B_Sys[4,2] * u_Horiz[6,2] + B_Sys[4,3] * u_Horiz[6,3] + B_Sys[4,4] * u_Horiz[6,4] + B_Sys[4,5] * u_Horiz[6,5];
x_Pred[7,5] := A_Sys[5,0] * x_Pred[6,0] + A_Sys[5,1] * x_Pred[6,1] + A_Sys[5,2] * x_Pred[6,2] + A_Sys[5,3] * x_Pred[6,3] + A_Sys[5,4] * x_Pred[6,4] + A_Sys[5,5] * x_Pred[6,5] + A_Sys[5,6] * x_Pred[6,6] + A_Sys[5,7] * x_Pred[6,7] + B_Sys[5,0] * u_Horiz[6,0] + B_Sys[5,1] * u_Horiz[6,1] + B_Sys[5,2] * u_Horiz[6,2] + B_Sys[5,3] * u_Horiz[6,3] + B_Sys[5,4] * u_Horiz[6,4] + B_Sys[5,5] * u_Horiz[6,5];
x_Pred[7,6] := A_Sys[6,0] * x_Pred[6,0] + A_Sys[6,1] * x_Pred[6,1] + A_Sys[6,2] * x_Pred[6,2] + A_Sys[6,3] * x_Pred[6,3] + A_Sys[6,4] * x_Pred[6,4] + A_Sys[6,5] * x_Pred[6,5] + A_Sys[6,6] * x_Pred[6,6] + A_Sys[6,7] * x_Pred[6,7] + B_Sys[6,0] * u_Horiz[6,0] + B_Sys[6,1] * u_Horiz[6,1] + B_Sys[6,2] * u_Horiz[6,2] + B_Sys[6,3] * u_Horiz[6,3] + B_Sys[6,4] * u_Horiz[6,4] + B_Sys[6,5] * u_Horiz[6,5];
x_Pred[7,7] := A_Sys[7,0] * x_Pred[6,0] + A_Sys[7,1] * x_Pred[6,1] + A_Sys[7,2] * x_Pred[6,2] + A_Sys[7,3] * x_Pred[6,3] + A_Sys[7,4] * x_Pred[6,4] + A_Sys[7,5] * x_Pred[6,5] + A_Sys[7,6] * x_Pred[6,6] + A_Sys[7,7] * x_Pred[6,7] + B_Sys[7,0] * u_Horiz[6,0] + B_Sys[7,1] * u_Horiz[6,1] + B_Sys[7,2] * u_Horiz[6,2] + B_Sys[7,3] * u_Horiz[6,3] + B_Sys[7,4] * u_Horiz[6,4] + B_Sys[7,5] * u_Horiz[6,5];
arrMpcErr[6,0] := x_Pred[6,0] - x_Ref[0];
arrMpcErr[6,1] := x_Pred[6,1] - x_Ref[1];
arrMpcErr[6,2] := x_Pred[6,2] - x_Ref[2];
arrMpcErr[6,3] := x_Pred[6,3] - x_Ref[3];
arrMpcErr[6,4] := x_Pred[6,4] - x_Ref[4];
arrMpcErr[6,5] := x_Pred[6,5] - x_Ref[5];
arrMpcErr[6,6] := x_Pred[6,6] - x_Ref[6];
arrMpcErr[6,7] := x_Pred[6,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[6,0] * Q_MPC[0,0] * arrMpcErr[6,0] + arrMpcErr[6,1] * Q_MPC[1,1] * arrMpcErr[6,1] + arrMpcErr[6,2] * Q_MPC[2,2] * arrMpcErr[6,2] + arrMpcErr[6,3] * Q_MPC[3,3] * arrMpcErr[6,3] + arrMpcErr[6,4] * Q_MPC[4,4] * arrMpcErr[6,4] + arrMpcErr[6,5] * Q_MPC[5,5] * arrMpcErr[6,5] + arrMpcErr[6,6] * Q_MPC[6,6] * arrMpcErr[6,6] + arrMpcErr[6,7] * Q_MPC[7,7] * arrMpcErr[6,7] + 2.0 * arrMpcErr[6,4] * Q_MPC[4,5] * arrMpcErr[6,5] + u_Horiz[6,0] * R_MPC[0,0] * u_Horiz[6,0] + u_Horiz[6,1] * R_MPC[1,1] * u_Horiz[6,1] + u_Horiz[6,2] * R_MPC[2,2] * u_Horiz[6,2] + u_Horiz[6,3] * R_MPC[3,3] * u_Horiz[6,3] + u_Horiz[6,4] * R_MPC[4,4] * u_Horiz[6,4] + u_Horiz[6,5] * R_MPC[5,5] * u_Horiz[6,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=7 -> k=8 --- *)
x_Pred[8,0] := A_Sys[0,0] * x_Pred[7,0] + A_Sys[0,1] * x_Pred[7,1] + A_Sys[0,2] * x_Pred[7,2] + A_Sys[0,3] * x_Pred[7,3] + A_Sys[0,4] * x_Pred[7,4] + A_Sys[0,5] * x_Pred[7,5] + A_Sys[0,6] * x_Pred[7,6] + A_Sys[0,7] * x_Pred[7,7] + B_Sys[0,0] * u_Horiz[7,0] + B_Sys[0,1] * u_Horiz[7,1] + B_Sys[0,2] * u_Horiz[7,2] + B_Sys[0,3] * u_Horiz[7,3] + B_Sys[0,4] * u_Horiz[7,4] + B_Sys[0,5] * u_Horiz[7,5];
x_Pred[8,1] := A_Sys[1,0] * x_Pred[7,0] + A_Sys[1,1] * x_Pred[7,1] + A_Sys[1,2] * x_Pred[7,2] + A_Sys[1,3] * x_Pred[7,3] + A_Sys[1,4] * x_Pred[7,4] + A_Sys[1,5] * x_Pred[7,5] + A_Sys[1,6] * x_Pred[7,6] + A_Sys[1,7] * x_Pred[7,7] + B_Sys[1,0] * u_Horiz[7,0] + B_Sys[1,1] * u_Horiz[7,1] + B_Sys[1,2] * u_Horiz[7,2] + B_Sys[1,3] * u_Horiz[7,3] + B_Sys[1,4] * u_Horiz[7,4] + B_Sys[1,5] * u_Horiz[7,5];
x_Pred[8,2] := A_Sys[2,0] * x_Pred[7,0] + A_Sys[2,1] * x_Pred[7,1] + A_Sys[2,2] * x_Pred[7,2] + A_Sys[2,3] * x_Pred[7,3] + A_Sys[2,4] * x_Pred[7,4] + A_Sys[2,5] * x_Pred[7,5] + A_Sys[2,6] * x_Pred[7,6] + A_Sys[2,7] * x_Pred[7,7] + B_Sys[2,0] * u_Horiz[7,0] + B_Sys[2,1] * u_Horiz[7,1] + B_Sys[2,2] * u_Horiz[7,2] + B_Sys[2,3] * u_Horiz[7,3] + B_Sys[2,4] * u_Horiz[7,4] + B_Sys[2,5] * u_Horiz[7,5];
x_Pred[8,3] := A_Sys[3,0] * x_Pred[7,0] + A_Sys[3,1] * x_Pred[7,1] + A_Sys[3,2] * x_Pred[7,2] + A_Sys[3,3] * x_Pred[7,3] + A_Sys[3,4] * x_Pred[7,4] + A_Sys[3,5] * x_Pred[7,5] + A_Sys[3,6] * x_Pred[7,6] + A_Sys[3,7] * x_Pred[7,7] + B_Sys[3,0] * u_Horiz[7,0] + B_Sys[3,1] * u_Horiz[7,1] + B_Sys[3,2] * u_Horiz[7,2] + B_Sys[3,3] * u_Horiz[7,3] + B_Sys[3,4] * u_Horiz[7,4] + B_Sys[3,5] * u_Horiz[7,5];
x_Pred[8,4] := A_Sys[4,0] * x_Pred[7,0] + A_Sys[4,1] * x_Pred[7,1] + A_Sys[4,2] * x_Pred[7,2] + A_Sys[4,3] * x_Pred[7,3] + A_Sys[4,4] * x_Pred[7,4] + A_Sys[4,5] * x_Pred[7,5] + A_Sys[4,6] * x_Pred[7,6] + A_Sys[4,7] * x_Pred[7,7] + B_Sys[4,0] * u_Horiz[7,0] + B_Sys[4,1] * u_Horiz[7,1] + B_Sys[4,2] * u_Horiz[7,2] + B_Sys[4,3] * u_Horiz[7,3] + B_Sys[4,4] * u_Horiz[7,4] + B_Sys[4,5] * u_Horiz[7,5];
x_Pred[8,5] := A_Sys[5,0] * x_Pred[7,0] + A_Sys[5,1] * x_Pred[7,1] + A_Sys[5,2] * x_Pred[7,2] + A_Sys[5,3] * x_Pred[7,3] + A_Sys[5,4] * x_Pred[7,4] + A_Sys[5,5] * x_Pred[7,5] + A_Sys[5,6] * x_Pred[7,6] + A_Sys[5,7] * x_Pred[7,7] + B_Sys[5,0] * u_Horiz[7,0] + B_Sys[5,1] * u_Horiz[7,1] + B_Sys[5,2] * u_Horiz[7,2] + B_Sys[5,3] * u_Horiz[7,3] + B_Sys[5,4] * u_Horiz[7,4] + B_Sys[5,5] * u_Horiz[7,5];
x_Pred[8,6] := A_Sys[6,0] * x_Pred[7,0] + A_Sys[6,1] * x_Pred[7,1] + A_Sys[6,2] * x_Pred[7,2] + A_Sys[6,3] * x_Pred[7,3] + A_Sys[6,4] * x_Pred[7,4] + A_Sys[6,5] * x_Pred[7,5] + A_Sys[6,6] * x_Pred[7,6] + A_Sys[6,7] * x_Pred[7,7] + B_Sys[6,0] * u_Horiz[7,0] + B_Sys[6,1] * u_Horiz[7,1] + B_Sys[6,2] * u_Horiz[7,2] + B_Sys[6,3] * u_Horiz[7,3] + B_Sys[6,4] * u_Horiz[7,4] + B_Sys[6,5] * u_Horiz[7,5];
x_Pred[8,7] := A_Sys[7,0] * x_Pred[7,0] + A_Sys[7,1] * x_Pred[7,1] + A_Sys[7,2] * x_Pred[7,2] + A_Sys[7,3] * x_Pred[7,3] + A_Sys[7,4] * x_Pred[7,4] + A_Sys[7,5] * x_Pred[7,5] + A_Sys[7,6] * x_Pred[7,6] + A_Sys[7,7] * x_Pred[7,7] + B_Sys[7,0] * u_Horiz[7,0] + B_Sys[7,1] * u_Horiz[7,1] + B_Sys[7,2] * u_Horiz[7,2] + B_Sys[7,3] * u_Horiz[7,3] + B_Sys[7,4] * u_Horiz[7,4] + B_Sys[7,5] * u_Horiz[7,5];
arrMpcErr[7,0] := x_Pred[7,0] - x_Ref[0];
arrMpcErr[7,1] := x_Pred[7,1] - x_Ref[1];
arrMpcErr[7,2] := x_Pred[7,2] - x_Ref[2];
arrMpcErr[7,3] := x_Pred[7,3] - x_Ref[3];
arrMpcErr[7,4] := x_Pred[7,4] - x_Ref[4];
arrMpcErr[7,5] := x_Pred[7,5] - x_Ref[5];
arrMpcErr[7,6] := x_Pred[7,6] - x_Ref[6];
arrMpcErr[7,7] := x_Pred[7,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[7,0] * Q_MPC[0,0] * arrMpcErr[7,0] + arrMpcErr[7,1] * Q_MPC[1,1] * arrMpcErr[7,1] + arrMpcErr[7,2] * Q_MPC[2,2] * arrMpcErr[7,2] + arrMpcErr[7,3] * Q_MPC[3,3] * arrMpcErr[7,3] + arrMpcErr[7,4] * Q_MPC[4,4] * arrMpcErr[7,4] + arrMpcErr[7,5] * Q_MPC[5,5] * arrMpcErr[7,5] + arrMpcErr[7,6] * Q_MPC[6,6] * arrMpcErr[7,6] + arrMpcErr[7,7] * Q_MPC[7,7] * arrMpcErr[7,7] + 2.0 * arrMpcErr[7,4] * Q_MPC[4,5] * arrMpcErr[7,5] + u_Horiz[7,0] * R_MPC[0,0] * u_Horiz[7,0] + u_Horiz[7,1] * R_MPC[1,1] * u_Horiz[7,1] + u_Horiz[7,2] * R_MPC[2,2] * u_Horiz[7,2] + u_Horiz[7,3] * R_MPC[3,3] * u_Horiz[7,3] + u_Horiz[7,4] * R_MPC[4,4] * u_Horiz[7,4] + u_Horiz[7,5] * R_MPC[5,5] * u_Horiz[7,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Terminal Riccati Cost Step k=8 --- *)
arrMpcErr[8,0] := x_Pred[8,0] - x_Ref[0];
arrMpcErr[8,1] := x_Pred[8,1] - x_Ref[1];
arrMpcErr[8,2] := x_Pred[8,2] - x_Ref[2];
arrMpcErr[8,3] := x_Pred[8,3] - x_Ref[3];
arrMpcErr[8,4] := x_Pred[8,4] - x_Ref[4];
arrMpcErr[8,5] := x_Pred[8,5] - x_Ref[5];
arrMpcErr[8,6] := x_Pred[8,6] - x_Ref[6];
arrMpcErr[8,7] := x_Pred[8,7] - x_Ref[7];
rMpcTermCost := arrMpcErr[8,0] * P_MPC[0,0] * arrMpcErr[8,0] + arrMpcErr[8,1] * P_MPC[1,1] * arrMpcErr[8,1] + arrMpcErr[8,2] * P_MPC[2,2] * arrMpcErr[8,2] + arrMpcErr[8,3] * P_MPC[3,3] * arrMpcErr[8,3] + arrMpcErr[8,4] * P_MPC[4,4] * arrMpcErr[8,4] + arrMpcErr[8,5] * P_MPC[5,5] * arrMpcErr[8,5] + arrMpcErr[8,6] * P_MPC[6,6] * arrMpcErr[8,6] + arrMpcErr[8,7] * P_MPC[7,7] * arrMpcErr[8,7] + 2.0 * arrMpcErr[8,4] * P_MPC[4,5] * arrMpcErr[8,5];
rMpcCostCurr := rMpcCostCurr + rMpcTermCost;

(* --- Pass 1 Backward Adjoint Costate & Gradient Evaluation --- *)
lambda_Costate[8,0] := P_MPC[0,0] * arrMpcErr[8,0] + P_MPC[0,1] * arrMpcErr[8,1] + P_MPC[0,2] * arrMpcErr[8,2] + P_MPC[0,3] * arrMpcErr[8,3] + P_MPC[0,4] * arrMpcErr[8,4] + P_MPC[0,5] * arrMpcErr[8,5] + P_MPC[0,6] * arrMpcErr[8,6] + P_MPC[0,7] * arrMpcErr[8,7];
lambda_Costate[8,1] := P_MPC[1,0] * arrMpcErr[8,0] + P_MPC[1,1] * arrMpcErr[8,1] + P_MPC[1,2] * arrMpcErr[8,2] + P_MPC[1,3] * arrMpcErr[8,3] + P_MPC[1,4] * arrMpcErr[8,4] + P_MPC[1,5] * arrMpcErr[8,5] + P_MPC[1,6] * arrMpcErr[8,6] + P_MPC[1,7] * arrMpcErr[8,7];
lambda_Costate[8,2] := P_MPC[2,0] * arrMpcErr[8,0] + P_MPC[2,1] * arrMpcErr[8,1] + P_MPC[2,2] * arrMpcErr[8,2] + P_MPC[2,3] * arrMpcErr[8,3] + P_MPC[2,4] * arrMpcErr[8,4] + P_MPC[2,5] * arrMpcErr[8,5] + P_MPC[2,6] * arrMpcErr[8,6] + P_MPC[2,7] * arrMpcErr[8,7];
lambda_Costate[8,3] := P_MPC[3,0] * arrMpcErr[8,0] + P_MPC[3,1] * arrMpcErr[8,1] + P_MPC[3,2] * arrMpcErr[8,2] + P_MPC[3,3] * arrMpcErr[8,3] + P_MPC[3,4] * arrMpcErr[8,4] + P_MPC[3,5] * arrMpcErr[8,5] + P_MPC[3,6] * arrMpcErr[8,6] + P_MPC[3,7] * arrMpcErr[8,7];
lambda_Costate[8,4] := P_MPC[4,0] * arrMpcErr[8,0] + P_MPC[4,1] * arrMpcErr[8,1] + P_MPC[4,2] * arrMpcErr[8,2] + P_MPC[4,3] * arrMpcErr[8,3] + P_MPC[4,4] * arrMpcErr[8,4] + P_MPC[4,5] * arrMpcErr[8,5] + P_MPC[4,6] * arrMpcErr[8,6] + P_MPC[4,7] * arrMpcErr[8,7];
lambda_Costate[8,5] := P_MPC[5,0] * arrMpcErr[8,0] + P_MPC[5,1] * arrMpcErr[8,1] + P_MPC[5,2] * arrMpcErr[8,2] + P_MPC[5,3] * arrMpcErr[8,3] + P_MPC[5,4] * arrMpcErr[8,4] + P_MPC[5,5] * arrMpcErr[8,5] + P_MPC[5,6] * arrMpcErr[8,6] + P_MPC[5,7] * arrMpcErr[8,7];
lambda_Costate[8,6] := P_MPC[6,0] * arrMpcErr[8,0] + P_MPC[6,1] * arrMpcErr[8,1] + P_MPC[6,2] * arrMpcErr[8,2] + P_MPC[6,3] * arrMpcErr[8,3] + P_MPC[6,4] * arrMpcErr[8,4] + P_MPC[6,5] * arrMpcErr[8,5] + P_MPC[6,6] * arrMpcErr[8,6] + P_MPC[6,7] * arrMpcErr[8,7];
lambda_Costate[8,7] := P_MPC[7,0] * arrMpcErr[8,0] + P_MPC[7,1] * arrMpcErr[8,1] + P_MPC[7,2] * arrMpcErr[8,2] + P_MPC[7,3] * arrMpcErr[8,3] + P_MPC[7,4] * arrMpcErr[8,4] + P_MPC[7,5] * arrMpcErr[8,5] + P_MPC[7,6] * arrMpcErr[8,6] + P_MPC[7,7] * arrMpcErr[8,7];

(* Pass 1 Backward Costate & Control Gradient at k=7 *)
lambda_Costate[7,0] := Q_MPC[0,0] * arrMpcErr[7,0] + Q_MPC[0,1] * arrMpcErr[7,1] + Q_MPC[0,2] * arrMpcErr[7,2] + Q_MPC[0,3] * arrMpcErr[7,3] + Q_MPC[0,4] * arrMpcErr[7,4] + Q_MPC[0,5] * arrMpcErr[7,5] + Q_MPC[0,6] * arrMpcErr[7,6] + Q_MPC[0,7] * arrMpcErr[7,7] + A_Sys[0,0] * lambda_Costate[8,0] + A_Sys[1,0] * lambda_Costate[8,1] + A_Sys[2,0] * lambda_Costate[8,2] + A_Sys[3,0] * lambda_Costate[8,3] + A_Sys[4,0] * lambda_Costate[8,4] + A_Sys[5,0] * lambda_Costate[8,5] + A_Sys[6,0] * lambda_Costate[8,6] + A_Sys[7,0] * lambda_Costate[8,7];
lambda_Costate[7,1] := Q_MPC[1,0] * arrMpcErr[7,0] + Q_MPC[1,1] * arrMpcErr[7,1] + Q_MPC[1,2] * arrMpcErr[7,2] + Q_MPC[1,3] * arrMpcErr[7,3] + Q_MPC[1,4] * arrMpcErr[7,4] + Q_MPC[1,5] * arrMpcErr[7,5] + Q_MPC[1,6] * arrMpcErr[7,6] + Q_MPC[1,7] * arrMpcErr[7,7] + A_Sys[0,1] * lambda_Costate[8,0] + A_Sys[1,1] * lambda_Costate[8,1] + A_Sys[2,1] * lambda_Costate[8,2] + A_Sys[3,1] * lambda_Costate[8,3] + A_Sys[4,1] * lambda_Costate[8,4] + A_Sys[5,1] * lambda_Costate[8,5] + A_Sys[6,1] * lambda_Costate[8,6] + A_Sys[7,1] * lambda_Costate[8,7];
lambda_Costate[7,2] := Q_MPC[2,0] * arrMpcErr[7,0] + Q_MPC[2,1] * arrMpcErr[7,1] + Q_MPC[2,2] * arrMpcErr[7,2] + Q_MPC[2,3] * arrMpcErr[7,3] + Q_MPC[2,4] * arrMpcErr[7,4] + Q_MPC[2,5] * arrMpcErr[7,5] + Q_MPC[2,6] * arrMpcErr[7,6] + Q_MPC[2,7] * arrMpcErr[7,7] + A_Sys[0,2] * lambda_Costate[8,0] + A_Sys[1,2] * lambda_Costate[8,1] + A_Sys[2,2] * lambda_Costate[8,2] + A_Sys[3,2] * lambda_Costate[8,3] + A_Sys[4,2] * lambda_Costate[8,4] + A_Sys[5,2] * lambda_Costate[8,5] + A_Sys[6,2] * lambda_Costate[8,6] + A_Sys[7,2] * lambda_Costate[8,7];
lambda_Costate[7,3] := Q_MPC[3,0] * arrMpcErr[7,0] + Q_MPC[3,1] * arrMpcErr[7,1] + Q_MPC[3,2] * arrMpcErr[7,2] + Q_MPC[3,3] * arrMpcErr[7,3] + Q_MPC[3,4] * arrMpcErr[7,4] + Q_MPC[3,5] * arrMpcErr[7,5] + Q_MPC[3,6] * arrMpcErr[7,6] + Q_MPC[3,7] * arrMpcErr[7,7] + A_Sys[0,3] * lambda_Costate[8,0] + A_Sys[1,3] * lambda_Costate[8,1] + A_Sys[2,3] * lambda_Costate[8,2] + A_Sys[3,3] * lambda_Costate[8,3] + A_Sys[4,3] * lambda_Costate[8,4] + A_Sys[5,3] * lambda_Costate[8,5] + A_Sys[6,3] * lambda_Costate[8,6] + A_Sys[7,3] * lambda_Costate[8,7];
lambda_Costate[7,4] := Q_MPC[4,0] * arrMpcErr[7,0] + Q_MPC[4,1] * arrMpcErr[7,1] + Q_MPC[4,2] * arrMpcErr[7,2] + Q_MPC[4,3] * arrMpcErr[7,3] + Q_MPC[4,4] * arrMpcErr[7,4] + Q_MPC[4,5] * arrMpcErr[7,5] + Q_MPC[4,6] * arrMpcErr[7,6] + Q_MPC[4,7] * arrMpcErr[7,7] + A_Sys[0,4] * lambda_Costate[8,0] + A_Sys[1,4] * lambda_Costate[8,1] + A_Sys[2,4] * lambda_Costate[8,2] + A_Sys[3,4] * lambda_Costate[8,3] + A_Sys[4,4] * lambda_Costate[8,4] + A_Sys[5,4] * lambda_Costate[8,5] + A_Sys[6,4] * lambda_Costate[8,6] + A_Sys[7,4] * lambda_Costate[8,7];
lambda_Costate[7,5] := Q_MPC[5,0] * arrMpcErr[7,0] + Q_MPC[5,1] * arrMpcErr[7,1] + Q_MPC[5,2] * arrMpcErr[7,2] + Q_MPC[5,3] * arrMpcErr[7,3] + Q_MPC[5,4] * arrMpcErr[7,4] + Q_MPC[5,5] * arrMpcErr[7,5] + Q_MPC[5,6] * arrMpcErr[7,6] + Q_MPC[5,7] * arrMpcErr[7,7] + A_Sys[0,5] * lambda_Costate[8,0] + A_Sys[1,5] * lambda_Costate[8,1] + A_Sys[2,5] * lambda_Costate[8,2] + A_Sys[3,5] * lambda_Costate[8,3] + A_Sys[4,5] * lambda_Costate[8,4] + A_Sys[5,5] * lambda_Costate[8,5] + A_Sys[6,5] * lambda_Costate[8,6] + A_Sys[7,5] * lambda_Costate[8,7];
lambda_Costate[7,6] := Q_MPC[6,0] * arrMpcErr[7,0] + Q_MPC[6,1] * arrMpcErr[7,1] + Q_MPC[6,2] * arrMpcErr[7,2] + Q_MPC[6,3] * arrMpcErr[7,3] + Q_MPC[6,4] * arrMpcErr[7,4] + Q_MPC[6,5] * arrMpcErr[7,5] + Q_MPC[6,6] * arrMpcErr[7,6] + Q_MPC[6,7] * arrMpcErr[7,7] + A_Sys[0,6] * lambda_Costate[8,0] + A_Sys[1,6] * lambda_Costate[8,1] + A_Sys[2,6] * lambda_Costate[8,2] + A_Sys[3,6] * lambda_Costate[8,3] + A_Sys[4,6] * lambda_Costate[8,4] + A_Sys[5,6] * lambda_Costate[8,5] + A_Sys[6,6] * lambda_Costate[8,6] + A_Sys[7,6] * lambda_Costate[8,7];
lambda_Costate[7,7] := Q_MPC[7,0] * arrMpcErr[7,0] + Q_MPC[7,1] * arrMpcErr[7,1] + Q_MPC[7,2] * arrMpcErr[7,2] + Q_MPC[7,3] * arrMpcErr[7,3] + Q_MPC[7,4] * arrMpcErr[7,4] + Q_MPC[7,5] * arrMpcErr[7,5] + Q_MPC[7,6] * arrMpcErr[7,6] + Q_MPC[7,7] * arrMpcErr[7,7] + A_Sys[0,7] * lambda_Costate[8,0] + A_Sys[1,7] * lambda_Costate[8,1] + A_Sys[2,7] * lambda_Costate[8,2] + A_Sys[3,7] * lambda_Costate[8,3] + A_Sys[4,7] * lambda_Costate[8,4] + A_Sys[5,7] * lambda_Costate[8,5] + A_Sys[6,7] * lambda_Costate[8,6] + A_Sys[7,7] * lambda_Costate[8,7];
arrMpcGrad[7,0] := R_MPC[0,0] * u_Horiz[7,0] + B_Sys[0,0] * lambda_Costate[8,0] + B_Sys[1,0] * lambda_Costate[8,1] + B_Sys[2,0] * lambda_Costate[8,2] + B_Sys[3,0] * lambda_Costate[8,3] + B_Sys[4,0] * lambda_Costate[8,4] + B_Sys[5,0] * lambda_Costate[8,5] + B_Sys[6,0] * lambda_Costate[8,6] + B_Sys[7,0] * lambda_Costate[8,7];
arrMpcGrad[7,1] := R_MPC[1,1] * u_Horiz[7,1] + B_Sys[0,1] * lambda_Costate[8,0] + B_Sys[1,1] * lambda_Costate[8,1] + B_Sys[2,1] * lambda_Costate[8,2] + B_Sys[3,1] * lambda_Costate[8,3] + B_Sys[4,1] * lambda_Costate[8,4] + B_Sys[5,1] * lambda_Costate[8,5] + B_Sys[6,1] * lambda_Costate[8,6] + B_Sys[7,1] * lambda_Costate[8,7];
arrMpcGrad[7,2] := R_MPC[2,2] * u_Horiz[7,2] + B_Sys[0,2] * lambda_Costate[8,0] + B_Sys[1,2] * lambda_Costate[8,1] + B_Sys[2,2] * lambda_Costate[8,2] + B_Sys[3,2] * lambda_Costate[8,3] + B_Sys[4,2] * lambda_Costate[8,4] + B_Sys[5,2] * lambda_Costate[8,5] + B_Sys[6,2] * lambda_Costate[8,6] + B_Sys[7,2] * lambda_Costate[8,7];
arrMpcGrad[7,3] := R_MPC[3,3] * u_Horiz[7,3] + B_Sys[0,3] * lambda_Costate[8,0] + B_Sys[1,3] * lambda_Costate[8,1] + B_Sys[2,3] * lambda_Costate[8,2] + B_Sys[3,3] * lambda_Costate[8,3] + B_Sys[4,3] * lambda_Costate[8,4] + B_Sys[5,3] * lambda_Costate[8,5] + B_Sys[6,3] * lambda_Costate[8,6] + B_Sys[7,3] * lambda_Costate[8,7];
arrMpcGrad[7,4] := R_MPC[4,4] * u_Horiz[7,4] + B_Sys[0,4] * lambda_Costate[8,0] + B_Sys[1,4] * lambda_Costate[8,1] + B_Sys[2,4] * lambda_Costate[8,2] + B_Sys[3,4] * lambda_Costate[8,3] + B_Sys[4,4] * lambda_Costate[8,4] + B_Sys[5,4] * lambda_Costate[8,5] + B_Sys[6,4] * lambda_Costate[8,6] + B_Sys[7,4] * lambda_Costate[8,7];
arrMpcGrad[7,5] := R_MPC[5,5] * u_Horiz[7,5] + B_Sys[0,5] * lambda_Costate[8,0] + B_Sys[1,5] * lambda_Costate[8,1] + B_Sys[2,5] * lambda_Costate[8,2] + B_Sys[3,5] * lambda_Costate[8,3] + B_Sys[4,5] * lambda_Costate[8,4] + B_Sys[5,5] * lambda_Costate[8,5] + B_Sys[6,5] * lambda_Costate[8,6] + B_Sys[7,5] * lambda_Costate[8,7];

(* Pass 1 Backward Costate & Control Gradient at k=6 *)
lambda_Costate[6,0] := Q_MPC[0,0] * arrMpcErr[6,0] + Q_MPC[0,1] * arrMpcErr[6,1] + Q_MPC[0,2] * arrMpcErr[6,2] + Q_MPC[0,3] * arrMpcErr[6,3] + Q_MPC[0,4] * arrMpcErr[6,4] + Q_MPC[0,5] * arrMpcErr[6,5] + Q_MPC[0,6] * arrMpcErr[6,6] + Q_MPC[0,7] * arrMpcErr[6,7] + A_Sys[0,0] * lambda_Costate[7,0] + A_Sys[1,0] * lambda_Costate[7,1] + A_Sys[2,0] * lambda_Costate[7,2] + A_Sys[3,0] * lambda_Costate[7,3] + A_Sys[4,0] * lambda_Costate[7,4] + A_Sys[5,0] * lambda_Costate[7,5] + A_Sys[6,0] * lambda_Costate[7,6] + A_Sys[7,0] * lambda_Costate[7,7];
lambda_Costate[6,1] := Q_MPC[1,0] * arrMpcErr[6,0] + Q_MPC[1,1] * arrMpcErr[6,1] + Q_MPC[1,2] * arrMpcErr[6,2] + Q_MPC[1,3] * arrMpcErr[6,3] + Q_MPC[1,4] * arrMpcErr[6,4] + Q_MPC[1,5] * arrMpcErr[6,5] + Q_MPC[1,6] * arrMpcErr[6,6] + Q_MPC[1,7] * arrMpcErr[6,7] + A_Sys[0,1] * lambda_Costate[7,0] + A_Sys[1,1] * lambda_Costate[7,1] + A_Sys[2,1] * lambda_Costate[7,2] + A_Sys[3,1] * lambda_Costate[7,3] + A_Sys[4,1] * lambda_Costate[7,4] + A_Sys[5,1] * lambda_Costate[7,5] + A_Sys[6,1] * lambda_Costate[7,6] + A_Sys[7,1] * lambda_Costate[7,7];
lambda_Costate[6,2] := Q_MPC[2,0] * arrMpcErr[6,0] + Q_MPC[2,1] * arrMpcErr[6,1] + Q_MPC[2,2] * arrMpcErr[6,2] + Q_MPC[2,3] * arrMpcErr[6,3] + Q_MPC[2,4] * arrMpcErr[6,4] + Q_MPC[2,5] * arrMpcErr[6,5] + Q_MPC[2,6] * arrMpcErr[6,6] + Q_MPC[2,7] * arrMpcErr[6,7] + A_Sys[0,2] * lambda_Costate[7,0] + A_Sys[1,2] * lambda_Costate[7,1] + A_Sys[2,2] * lambda_Costate[7,2] + A_Sys[3,2] * lambda_Costate[7,3] + A_Sys[4,2] * lambda_Costate[7,4] + A_Sys[5,2] * lambda_Costate[7,5] + A_Sys[6,2] * lambda_Costate[7,6] + A_Sys[7,2] * lambda_Costate[7,7];
lambda_Costate[6,3] := Q_MPC[3,0] * arrMpcErr[6,0] + Q_MPC[3,1] * arrMpcErr[6,1] + Q_MPC[3,2] * arrMpcErr[6,2] + Q_MPC[3,3] * arrMpcErr[6,3] + Q_MPC[3,4] * arrMpcErr[6,4] + Q_MPC[3,5] * arrMpcErr[6,5] + Q_MPC[3,6] * arrMpcErr[6,6] + Q_MPC[3,7] * arrMpcErr[6,7] + A_Sys[0,3] * lambda_Costate[7,0] + A_Sys[1,3] * lambda_Costate[7,1] + A_Sys[2,3] * lambda_Costate[7,2] + A_Sys[3,3] * lambda_Costate[7,3] + A_Sys[4,3] * lambda_Costate[7,4] + A_Sys[5,3] * lambda_Costate[7,5] + A_Sys[6,3] * lambda_Costate[7,6] + A_Sys[7,3] * lambda_Costate[7,7];
lambda_Costate[6,4] := Q_MPC[4,0] * arrMpcErr[6,0] + Q_MPC[4,1] * arrMpcErr[6,1] + Q_MPC[4,2] * arrMpcErr[6,2] + Q_MPC[4,3] * arrMpcErr[6,3] + Q_MPC[4,4] * arrMpcErr[6,4] + Q_MPC[4,5] * arrMpcErr[6,5] + Q_MPC[4,6] * arrMpcErr[6,6] + Q_MPC[4,7] * arrMpcErr[6,7] + A_Sys[0,4] * lambda_Costate[7,0] + A_Sys[1,4] * lambda_Costate[7,1] + A_Sys[2,4] * lambda_Costate[7,2] + A_Sys[3,4] * lambda_Costate[7,3] + A_Sys[4,4] * lambda_Costate[7,4] + A_Sys[5,4] * lambda_Costate[7,5] + A_Sys[6,4] * lambda_Costate[7,6] + A_Sys[7,4] * lambda_Costate[7,7];
lambda_Costate[6,5] := Q_MPC[5,0] * arrMpcErr[6,0] + Q_MPC[5,1] * arrMpcErr[6,1] + Q_MPC[5,2] * arrMpcErr[6,2] + Q_MPC[5,3] * arrMpcErr[6,3] + Q_MPC[5,4] * arrMpcErr[6,4] + Q_MPC[5,5] * arrMpcErr[6,5] + Q_MPC[5,6] * arrMpcErr[6,6] + Q_MPC[5,7] * arrMpcErr[6,7] + A_Sys[0,5] * lambda_Costate[7,0] + A_Sys[1,5] * lambda_Costate[7,1] + A_Sys[2,5] * lambda_Costate[7,2] + A_Sys[3,5] * lambda_Costate[7,3] + A_Sys[4,5] * lambda_Costate[7,4] + A_Sys[5,5] * lambda_Costate[7,5] + A_Sys[6,5] * lambda_Costate[7,6] + A_Sys[7,5] * lambda_Costate[7,7];
lambda_Costate[6,6] := Q_MPC[6,0] * arrMpcErr[6,0] + Q_MPC[6,1] * arrMpcErr[6,1] + Q_MPC[6,2] * arrMpcErr[6,2] + Q_MPC[6,3] * arrMpcErr[6,3] + Q_MPC[6,4] * arrMpcErr[6,4] + Q_MPC[6,5] * arrMpcErr[6,5] + Q_MPC[6,6] * arrMpcErr[6,6] + Q_MPC[6,7] * arrMpcErr[6,7] + A_Sys[0,6] * lambda_Costate[7,0] + A_Sys[1,6] * lambda_Costate[7,1] + A_Sys[2,6] * lambda_Costate[7,2] + A_Sys[3,6] * lambda_Costate[7,3] + A_Sys[4,6] * lambda_Costate[7,4] + A_Sys[5,6] * lambda_Costate[7,5] + A_Sys[6,6] * lambda_Costate[7,6] + A_Sys[7,6] * lambda_Costate[7,7];
lambda_Costate[6,7] := Q_MPC[7,0] * arrMpcErr[6,0] + Q_MPC[7,1] * arrMpcErr[6,1] + Q_MPC[7,2] * arrMpcErr[6,2] + Q_MPC[7,3] * arrMpcErr[6,3] + Q_MPC[7,4] * arrMpcErr[6,4] + Q_MPC[7,5] * arrMpcErr[6,5] + Q_MPC[7,6] * arrMpcErr[6,6] + Q_MPC[7,7] * arrMpcErr[6,7] + A_Sys[0,7] * lambda_Costate[7,0] + A_Sys[1,7] * lambda_Costate[7,1] + A_Sys[2,7] * lambda_Costate[7,2] + A_Sys[3,7] * lambda_Costate[7,3] + A_Sys[4,7] * lambda_Costate[7,4] + A_Sys[5,7] * lambda_Costate[7,5] + A_Sys[6,7] * lambda_Costate[7,6] + A_Sys[7,7] * lambda_Costate[7,7];
arrMpcGrad[6,0] := R_MPC[0,0] * u_Horiz[6,0] + B_Sys[0,0] * lambda_Costate[7,0] + B_Sys[1,0] * lambda_Costate[7,1] + B_Sys[2,0] * lambda_Costate[7,2] + B_Sys[3,0] * lambda_Costate[7,3] + B_Sys[4,0] * lambda_Costate[7,4] + B_Sys[5,0] * lambda_Costate[7,5] + B_Sys[6,0] * lambda_Costate[7,6] + B_Sys[7,0] * lambda_Costate[7,7];
arrMpcGrad[6,1] := R_MPC[1,1] * u_Horiz[6,1] + B_Sys[0,1] * lambda_Costate[7,0] + B_Sys[1,1] * lambda_Costate[7,1] + B_Sys[2,1] * lambda_Costate[7,2] + B_Sys[3,1] * lambda_Costate[7,3] + B_Sys[4,1] * lambda_Costate[7,4] + B_Sys[5,1] * lambda_Costate[7,5] + B_Sys[6,1] * lambda_Costate[7,6] + B_Sys[7,1] * lambda_Costate[7,7];
arrMpcGrad[6,2] := R_MPC[2,2] * u_Horiz[6,2] + B_Sys[0,2] * lambda_Costate[7,0] + B_Sys[1,2] * lambda_Costate[7,1] + B_Sys[2,2] * lambda_Costate[7,2] + B_Sys[3,2] * lambda_Costate[7,3] + B_Sys[4,2] * lambda_Costate[7,4] + B_Sys[5,2] * lambda_Costate[7,5] + B_Sys[6,2] * lambda_Costate[7,6] + B_Sys[7,2] * lambda_Costate[7,7];
arrMpcGrad[6,3] := R_MPC[3,3] * u_Horiz[6,3] + B_Sys[0,3] * lambda_Costate[7,0] + B_Sys[1,3] * lambda_Costate[7,1] + B_Sys[2,3] * lambda_Costate[7,2] + B_Sys[3,3] * lambda_Costate[7,3] + B_Sys[4,3] * lambda_Costate[7,4] + B_Sys[5,3] * lambda_Costate[7,5] + B_Sys[6,3] * lambda_Costate[7,6] + B_Sys[7,3] * lambda_Costate[7,7];
arrMpcGrad[6,4] := R_MPC[4,4] * u_Horiz[6,4] + B_Sys[0,4] * lambda_Costate[7,0] + B_Sys[1,4] * lambda_Costate[7,1] + B_Sys[2,4] * lambda_Costate[7,2] + B_Sys[3,4] * lambda_Costate[7,3] + B_Sys[4,4] * lambda_Costate[7,4] + B_Sys[5,4] * lambda_Costate[7,5] + B_Sys[6,4] * lambda_Costate[7,6] + B_Sys[7,4] * lambda_Costate[7,7];
arrMpcGrad[6,5] := R_MPC[5,5] * u_Horiz[6,5] + B_Sys[0,5] * lambda_Costate[7,0] + B_Sys[1,5] * lambda_Costate[7,1] + B_Sys[2,5] * lambda_Costate[7,2] + B_Sys[3,5] * lambda_Costate[7,3] + B_Sys[4,5] * lambda_Costate[7,4] + B_Sys[5,5] * lambda_Costate[7,5] + B_Sys[6,5] * lambda_Costate[7,6] + B_Sys[7,5] * lambda_Costate[7,7];

(* Pass 1 Backward Costate & Control Gradient at k=5 *)
lambda_Costate[5,0] := Q_MPC[0,0] * arrMpcErr[5,0] + Q_MPC[0,1] * arrMpcErr[5,1] + Q_MPC[0,2] * arrMpcErr[5,2] + Q_MPC[0,3] * arrMpcErr[5,3] + Q_MPC[0,4] * arrMpcErr[5,4] + Q_MPC[0,5] * arrMpcErr[5,5] + Q_MPC[0,6] * arrMpcErr[5,6] + Q_MPC[0,7] * arrMpcErr[5,7] + A_Sys[0,0] * lambda_Costate[6,0] + A_Sys[1,0] * lambda_Costate[6,1] + A_Sys[2,0] * lambda_Costate[6,2] + A_Sys[3,0] * lambda_Costate[6,3] + A_Sys[4,0] * lambda_Costate[6,4] + A_Sys[5,0] * lambda_Costate[6,5] + A_Sys[6,0] * lambda_Costate[6,6] + A_Sys[7,0] * lambda_Costate[6,7];
lambda_Costate[5,1] := Q_MPC[1,0] * arrMpcErr[5,0] + Q_MPC[1,1] * arrMpcErr[5,1] + Q_MPC[1,2] * arrMpcErr[5,2] + Q_MPC[1,3] * arrMpcErr[5,3] + Q_MPC[1,4] * arrMpcErr[5,4] + Q_MPC[1,5] * arrMpcErr[5,5] + Q_MPC[1,6] * arrMpcErr[5,6] + Q_MPC[1,7] * arrMpcErr[5,7] + A_Sys[0,1] * lambda_Costate[6,0] + A_Sys[1,1] * lambda_Costate[6,1] + A_Sys[2,1] * lambda_Costate[6,2] + A_Sys[3,1] * lambda_Costate[6,3] + A_Sys[4,1] * lambda_Costate[6,4] + A_Sys[5,1] * lambda_Costate[6,5] + A_Sys[6,1] * lambda_Costate[6,6] + A_Sys[7,1] * lambda_Costate[6,7];
lambda_Costate[5,2] := Q_MPC[2,0] * arrMpcErr[5,0] + Q_MPC[2,1] * arrMpcErr[5,1] + Q_MPC[2,2] * arrMpcErr[5,2] + Q_MPC[2,3] * arrMpcErr[5,3] + Q_MPC[2,4] * arrMpcErr[5,4] + Q_MPC[2,5] * arrMpcErr[5,5] + Q_MPC[2,6] * arrMpcErr[5,6] + Q_MPC[2,7] * arrMpcErr[5,7] + A_Sys[0,2] * lambda_Costate[6,0] + A_Sys[1,2] * lambda_Costate[6,1] + A_Sys[2,2] * lambda_Costate[6,2] + A_Sys[3,2] * lambda_Costate[6,3] + A_Sys[4,2] * lambda_Costate[6,4] + A_Sys[5,2] * lambda_Costate[6,5] + A_Sys[6,2] * lambda_Costate[6,6] + A_Sys[7,2] * lambda_Costate[6,7];
lambda_Costate[5,3] := Q_MPC[3,0] * arrMpcErr[5,0] + Q_MPC[3,1] * arrMpcErr[5,1] + Q_MPC[3,2] * arrMpcErr[5,2] + Q_MPC[3,3] * arrMpcErr[5,3] + Q_MPC[3,4] * arrMpcErr[5,4] + Q_MPC[3,5] * arrMpcErr[5,5] + Q_MPC[3,6] * arrMpcErr[5,6] + Q_MPC[3,7] * arrMpcErr[5,7] + A_Sys[0,3] * lambda_Costate[6,0] + A_Sys[1,3] * lambda_Costate[6,1] + A_Sys[2,3] * lambda_Costate[6,2] + A_Sys[3,3] * lambda_Costate[6,3] + A_Sys[4,3] * lambda_Costate[6,4] + A_Sys[5,3] * lambda_Costate[6,5] + A_Sys[6,3] * lambda_Costate[6,6] + A_Sys[7,3] * lambda_Costate[6,7];
lambda_Costate[5,4] := Q_MPC[4,0] * arrMpcErr[5,0] + Q_MPC[4,1] * arrMpcErr[5,1] + Q_MPC[4,2] * arrMpcErr[5,2] + Q_MPC[4,3] * arrMpcErr[5,3] + Q_MPC[4,4] * arrMpcErr[5,4] + Q_MPC[4,5] * arrMpcErr[5,5] + Q_MPC[4,6] * arrMpcErr[5,6] + Q_MPC[4,7] * arrMpcErr[5,7] + A_Sys[0,4] * lambda_Costate[6,0] + A_Sys[1,4] * lambda_Costate[6,1] + A_Sys[2,4] * lambda_Costate[6,2] + A_Sys[3,4] * lambda_Costate[6,3] + A_Sys[4,4] * lambda_Costate[6,4] + A_Sys[5,4] * lambda_Costate[6,5] + A_Sys[6,4] * lambda_Costate[6,6] + A_Sys[7,4] * lambda_Costate[6,7];
lambda_Costate[5,5] := Q_MPC[5,0] * arrMpcErr[5,0] + Q_MPC[5,1] * arrMpcErr[5,1] + Q_MPC[5,2] * arrMpcErr[5,2] + Q_MPC[5,3] * arrMpcErr[5,3] + Q_MPC[5,4] * arrMpcErr[5,4] + Q_MPC[5,5] * arrMpcErr[5,5] + Q_MPC[5,6] * arrMpcErr[5,6] + Q_MPC[5,7] * arrMpcErr[5,7] + A_Sys[0,5] * lambda_Costate[6,0] + A_Sys[1,5] * lambda_Costate[6,1] + A_Sys[2,5] * lambda_Costate[6,2] + A_Sys[3,5] * lambda_Costate[6,3] + A_Sys[4,5] * lambda_Costate[6,4] + A_Sys[5,5] * lambda_Costate[6,5] + A_Sys[6,5] * lambda_Costate[6,6] + A_Sys[7,5] * lambda_Costate[6,7];
lambda_Costate[5,6] := Q_MPC[6,0] * arrMpcErr[5,0] + Q_MPC[6,1] * arrMpcErr[5,1] + Q_MPC[6,2] * arrMpcErr[5,2] + Q_MPC[6,3] * arrMpcErr[5,3] + Q_MPC[6,4] * arrMpcErr[5,4] + Q_MPC[6,5] * arrMpcErr[5,5] + Q_MPC[6,6] * arrMpcErr[5,6] + Q_MPC[6,7] * arrMpcErr[5,7] + A_Sys[0,6] * lambda_Costate[6,0] + A_Sys[1,6] * lambda_Costate[6,1] + A_Sys[2,6] * lambda_Costate[6,2] + A_Sys[3,6] * lambda_Costate[6,3] + A_Sys[4,6] * lambda_Costate[6,4] + A_Sys[5,6] * lambda_Costate[6,5] + A_Sys[6,6] * lambda_Costate[6,6] + A_Sys[7,6] * lambda_Costate[6,7];
lambda_Costate[5,7] := Q_MPC[7,0] * arrMpcErr[5,0] + Q_MPC[7,1] * arrMpcErr[5,1] + Q_MPC[7,2] * arrMpcErr[5,2] + Q_MPC[7,3] * arrMpcErr[5,3] + Q_MPC[7,4] * arrMpcErr[5,4] + Q_MPC[7,5] * arrMpcErr[5,5] + Q_MPC[7,6] * arrMpcErr[5,6] + Q_MPC[7,7] * arrMpcErr[5,7] + A_Sys[0,7] * lambda_Costate[6,0] + A_Sys[1,7] * lambda_Costate[6,1] + A_Sys[2,7] * lambda_Costate[6,2] + A_Sys[3,7] * lambda_Costate[6,3] + A_Sys[4,7] * lambda_Costate[6,4] + A_Sys[5,7] * lambda_Costate[6,5] + A_Sys[6,7] * lambda_Costate[6,6] + A_Sys[7,7] * lambda_Costate[6,7];
arrMpcGrad[5,0] := R_MPC[0,0] * u_Horiz[5,0] + B_Sys[0,0] * lambda_Costate[6,0] + B_Sys[1,0] * lambda_Costate[6,1] + B_Sys[2,0] * lambda_Costate[6,2] + B_Sys[3,0] * lambda_Costate[6,3] + B_Sys[4,0] * lambda_Costate[6,4] + B_Sys[5,0] * lambda_Costate[6,5] + B_Sys[6,0] * lambda_Costate[6,6] + B_Sys[7,0] * lambda_Costate[6,7];
arrMpcGrad[5,1] := R_MPC[1,1] * u_Horiz[5,1] + B_Sys[0,1] * lambda_Costate[6,0] + B_Sys[1,1] * lambda_Costate[6,1] + B_Sys[2,1] * lambda_Costate[6,2] + B_Sys[3,1] * lambda_Costate[6,3] + B_Sys[4,1] * lambda_Costate[6,4] + B_Sys[5,1] * lambda_Costate[6,5] + B_Sys[6,1] * lambda_Costate[6,6] + B_Sys[7,1] * lambda_Costate[6,7];
arrMpcGrad[5,2] := R_MPC[2,2] * u_Horiz[5,2] + B_Sys[0,2] * lambda_Costate[6,0] + B_Sys[1,2] * lambda_Costate[6,1] + B_Sys[2,2] * lambda_Costate[6,2] + B_Sys[3,2] * lambda_Costate[6,3] + B_Sys[4,2] * lambda_Costate[6,4] + B_Sys[5,2] * lambda_Costate[6,5] + B_Sys[6,2] * lambda_Costate[6,6] + B_Sys[7,2] * lambda_Costate[6,7];
arrMpcGrad[5,3] := R_MPC[3,3] * u_Horiz[5,3] + B_Sys[0,3] * lambda_Costate[6,0] + B_Sys[1,3] * lambda_Costate[6,1] + B_Sys[2,3] * lambda_Costate[6,2] + B_Sys[3,3] * lambda_Costate[6,3] + B_Sys[4,3] * lambda_Costate[6,4] + B_Sys[5,3] * lambda_Costate[6,5] + B_Sys[6,3] * lambda_Costate[6,6] + B_Sys[7,3] * lambda_Costate[6,7];
arrMpcGrad[5,4] := R_MPC[4,4] * u_Horiz[5,4] + B_Sys[0,4] * lambda_Costate[6,0] + B_Sys[1,4] * lambda_Costate[6,1] + B_Sys[2,4] * lambda_Costate[6,2] + B_Sys[3,4] * lambda_Costate[6,3] + B_Sys[4,4] * lambda_Costate[6,4] + B_Sys[5,4] * lambda_Costate[6,5] + B_Sys[6,4] * lambda_Costate[6,6] + B_Sys[7,4] * lambda_Costate[6,7];
arrMpcGrad[5,5] := R_MPC[5,5] * u_Horiz[5,5] + B_Sys[0,5] * lambda_Costate[6,0] + B_Sys[1,5] * lambda_Costate[6,1] + B_Sys[2,5] * lambda_Costate[6,2] + B_Sys[3,5] * lambda_Costate[6,3] + B_Sys[4,5] * lambda_Costate[6,4] + B_Sys[5,5] * lambda_Costate[6,5] + B_Sys[6,5] * lambda_Costate[6,6] + B_Sys[7,5] * lambda_Costate[6,7];

(* Pass 1 Backward Costate & Control Gradient at k=4 *)
lambda_Costate[4,0] := Q_MPC[0,0] * arrMpcErr[4,0] + Q_MPC[0,1] * arrMpcErr[4,1] + Q_MPC[0,2] * arrMpcErr[4,2] + Q_MPC[0,3] * arrMpcErr[4,3] + Q_MPC[0,4] * arrMpcErr[4,4] + Q_MPC[0,5] * arrMpcErr[4,5] + Q_MPC[0,6] * arrMpcErr[4,6] + Q_MPC[0,7] * arrMpcErr[4,7] + A_Sys[0,0] * lambda_Costate[5,0] + A_Sys[1,0] * lambda_Costate[5,1] + A_Sys[2,0] * lambda_Costate[5,2] + A_Sys[3,0] * lambda_Costate[5,3] + A_Sys[4,0] * lambda_Costate[5,4] + A_Sys[5,0] * lambda_Costate[5,5] + A_Sys[6,0] * lambda_Costate[5,6] + A_Sys[7,0] * lambda_Costate[5,7];
lambda_Costate[4,1] := Q_MPC[1,0] * arrMpcErr[4,0] + Q_MPC[1,1] * arrMpcErr[4,1] + Q_MPC[1,2] * arrMpcErr[4,2] + Q_MPC[1,3] * arrMpcErr[4,3] + Q_MPC[1,4] * arrMpcErr[4,4] + Q_MPC[1,5] * arrMpcErr[4,5] + Q_MPC[1,6] * arrMpcErr[4,6] + Q_MPC[1,7] * arrMpcErr[4,7] + A_Sys[0,1] * lambda_Costate[5,0] + A_Sys[1,1] * lambda_Costate[5,1] + A_Sys[2,1] * lambda_Costate[5,2] + A_Sys[3,1] * lambda_Costate[5,3] + A_Sys[4,1] * lambda_Costate[5,4] + A_Sys[5,1] * lambda_Costate[5,5] + A_Sys[6,1] * lambda_Costate[5,6] + A_Sys[7,1] * lambda_Costate[5,7];
lambda_Costate[4,2] := Q_MPC[2,0] * arrMpcErr[4,0] + Q_MPC[2,1] * arrMpcErr[4,1] + Q_MPC[2,2] * arrMpcErr[4,2] + Q_MPC[2,3] * arrMpcErr[4,3] + Q_MPC[2,4] * arrMpcErr[4,4] + Q_MPC[2,5] * arrMpcErr[4,5] + Q_MPC[2,6] * arrMpcErr[4,6] + Q_MPC[2,7] * arrMpcErr[4,7] + A_Sys[0,2] * lambda_Costate[5,0] + A_Sys[1,2] * lambda_Costate[5,1] + A_Sys[2,2] * lambda_Costate[5,2] + A_Sys[3,2] * lambda_Costate[5,3] + A_Sys[4,2] * lambda_Costate[5,4] + A_Sys[5,2] * lambda_Costate[5,5] + A_Sys[6,2] * lambda_Costate[5,6] + A_Sys[7,2] * lambda_Costate[5,7];
lambda_Costate[4,3] := Q_MPC[3,0] * arrMpcErr[4,0] + Q_MPC[3,1] * arrMpcErr[4,1] + Q_MPC[3,2] * arrMpcErr[4,2] + Q_MPC[3,3] * arrMpcErr[4,3] + Q_MPC[3,4] * arrMpcErr[4,4] + Q_MPC[3,5] * arrMpcErr[4,5] + Q_MPC[3,6] * arrMpcErr[4,6] + Q_MPC[3,7] * arrMpcErr[4,7] + A_Sys[0,3] * lambda_Costate[5,0] + A_Sys[1,3] * lambda_Costate[5,1] + A_Sys[2,3] * lambda_Costate[5,2] + A_Sys[3,3] * lambda_Costate[5,3] + A_Sys[4,3] * lambda_Costate[5,4] + A_Sys[5,3] * lambda_Costate[5,5] + A_Sys[6,3] * lambda_Costate[5,6] + A_Sys[7,3] * lambda_Costate[5,7];
lambda_Costate[4,4] := Q_MPC[4,0] * arrMpcErr[4,0] + Q_MPC[4,1] * arrMpcErr[4,1] + Q_MPC[4,2] * arrMpcErr[4,2] + Q_MPC[4,3] * arrMpcErr[4,3] + Q_MPC[4,4] * arrMpcErr[4,4] + Q_MPC[4,5] * arrMpcErr[4,5] + Q_MPC[4,6] * arrMpcErr[4,6] + Q_MPC[4,7] * arrMpcErr[4,7] + A_Sys[0,4] * lambda_Costate[5,0] + A_Sys[1,4] * lambda_Costate[5,1] + A_Sys[2,4] * lambda_Costate[5,2] + A_Sys[3,4] * lambda_Costate[5,3] + A_Sys[4,4] * lambda_Costate[5,4] + A_Sys[5,4] * lambda_Costate[5,5] + A_Sys[6,4] * lambda_Costate[5,6] + A_Sys[7,4] * lambda_Costate[5,7];
lambda_Costate[4,5] := Q_MPC[5,0] * arrMpcErr[4,0] + Q_MPC[5,1] * arrMpcErr[4,1] + Q_MPC[5,2] * arrMpcErr[4,2] + Q_MPC[5,3] * arrMpcErr[4,3] + Q_MPC[5,4] * arrMpcErr[4,4] + Q_MPC[5,5] * arrMpcErr[4,5] + Q_MPC[5,6] * arrMpcErr[4,6] + Q_MPC[5,7] * arrMpcErr[4,7] + A_Sys[0,5] * lambda_Costate[5,0] + A_Sys[1,5] * lambda_Costate[5,1] + A_Sys[2,5] * lambda_Costate[5,2] + A_Sys[3,5] * lambda_Costate[5,3] + A_Sys[4,5] * lambda_Costate[5,4] + A_Sys[5,5] * lambda_Costate[5,5] + A_Sys[6,5] * lambda_Costate[5,6] + A_Sys[7,5] * lambda_Costate[5,7];
lambda_Costate[4,6] := Q_MPC[6,0] * arrMpcErr[4,0] + Q_MPC[6,1] * arrMpcErr[4,1] + Q_MPC[6,2] * arrMpcErr[4,2] + Q_MPC[6,3] * arrMpcErr[4,3] + Q_MPC[6,4] * arrMpcErr[4,4] + Q_MPC[6,5] * arrMpcErr[4,5] + Q_MPC[6,6] * arrMpcErr[4,6] + Q_MPC[6,7] * arrMpcErr[4,7] + A_Sys[0,6] * lambda_Costate[5,0] + A_Sys[1,6] * lambda_Costate[5,1] + A_Sys[2,6] * lambda_Costate[5,2] + A_Sys[3,6] * lambda_Costate[5,3] + A_Sys[4,6] * lambda_Costate[5,4] + A_Sys[5,6] * lambda_Costate[5,5] + A_Sys[6,6] * lambda_Costate[5,6] + A_Sys[7,6] * lambda_Costate[5,7];
lambda_Costate[4,7] := Q_MPC[7,0] * arrMpcErr[4,0] + Q_MPC[7,1] * arrMpcErr[4,1] + Q_MPC[7,2] * arrMpcErr[4,2] + Q_MPC[7,3] * arrMpcErr[4,3] + Q_MPC[7,4] * arrMpcErr[4,4] + Q_MPC[7,5] * arrMpcErr[4,5] + Q_MPC[7,6] * arrMpcErr[4,6] + Q_MPC[7,7] * arrMpcErr[4,7] + A_Sys[0,7] * lambda_Costate[5,0] + A_Sys[1,7] * lambda_Costate[5,1] + A_Sys[2,7] * lambda_Costate[5,2] + A_Sys[3,7] * lambda_Costate[5,3] + A_Sys[4,7] * lambda_Costate[5,4] + A_Sys[5,7] * lambda_Costate[5,5] + A_Sys[6,7] * lambda_Costate[5,6] + A_Sys[7,7] * lambda_Costate[5,7];
arrMpcGrad[4,0] := R_MPC[0,0] * u_Horiz[4,0] + B_Sys[0,0] * lambda_Costate[5,0] + B_Sys[1,0] * lambda_Costate[5,1] + B_Sys[2,0] * lambda_Costate[5,2] + B_Sys[3,0] * lambda_Costate[5,3] + B_Sys[4,0] * lambda_Costate[5,4] + B_Sys[5,0] * lambda_Costate[5,5] + B_Sys[6,0] * lambda_Costate[5,6] + B_Sys[7,0] * lambda_Costate[5,7];
arrMpcGrad[4,1] := R_MPC[1,1] * u_Horiz[4,1] + B_Sys[0,1] * lambda_Costate[5,0] + B_Sys[1,1] * lambda_Costate[5,1] + B_Sys[2,1] * lambda_Costate[5,2] + B_Sys[3,1] * lambda_Costate[5,3] + B_Sys[4,1] * lambda_Costate[5,4] + B_Sys[5,1] * lambda_Costate[5,5] + B_Sys[6,1] * lambda_Costate[5,6] + B_Sys[7,1] * lambda_Costate[5,7];
arrMpcGrad[4,2] := R_MPC[2,2] * u_Horiz[4,2] + B_Sys[0,2] * lambda_Costate[5,0] + B_Sys[1,2] * lambda_Costate[5,1] + B_Sys[2,2] * lambda_Costate[5,2] + B_Sys[3,2] * lambda_Costate[5,3] + B_Sys[4,2] * lambda_Costate[5,4] + B_Sys[5,2] * lambda_Costate[5,5] + B_Sys[6,2] * lambda_Costate[5,6] + B_Sys[7,2] * lambda_Costate[5,7];
arrMpcGrad[4,3] := R_MPC[3,3] * u_Horiz[4,3] + B_Sys[0,3] * lambda_Costate[5,0] + B_Sys[1,3] * lambda_Costate[5,1] + B_Sys[2,3] * lambda_Costate[5,2] + B_Sys[3,3] * lambda_Costate[5,3] + B_Sys[4,3] * lambda_Costate[5,4] + B_Sys[5,3] * lambda_Costate[5,5] + B_Sys[6,3] * lambda_Costate[5,6] + B_Sys[7,3] * lambda_Costate[5,7];
arrMpcGrad[4,4] := R_MPC[4,4] * u_Horiz[4,4] + B_Sys[0,4] * lambda_Costate[5,0] + B_Sys[1,4] * lambda_Costate[5,1] + B_Sys[2,4] * lambda_Costate[5,2] + B_Sys[3,4] * lambda_Costate[5,3] + B_Sys[4,4] * lambda_Costate[5,4] + B_Sys[5,4] * lambda_Costate[5,5] + B_Sys[6,4] * lambda_Costate[5,6] + B_Sys[7,4] * lambda_Costate[5,7];
arrMpcGrad[4,5] := R_MPC[5,5] * u_Horiz[4,5] + B_Sys[0,5] * lambda_Costate[5,0] + B_Sys[1,5] * lambda_Costate[5,1] + B_Sys[2,5] * lambda_Costate[5,2] + B_Sys[3,5] * lambda_Costate[5,3] + B_Sys[4,5] * lambda_Costate[5,4] + B_Sys[5,5] * lambda_Costate[5,5] + B_Sys[6,5] * lambda_Costate[5,6] + B_Sys[7,5] * lambda_Costate[5,7];

(* Pass 1 Backward Costate & Control Gradient at k=3 *)
lambda_Costate[3,0] := Q_MPC[0,0] * arrMpcErr[3,0] + Q_MPC[0,1] * arrMpcErr[3,1] + Q_MPC[0,2] * arrMpcErr[3,2] + Q_MPC[0,3] * arrMpcErr[3,3] + Q_MPC[0,4] * arrMpcErr[3,4] + Q_MPC[0,5] * arrMpcErr[3,5] + Q_MPC[0,6] * arrMpcErr[3,6] + Q_MPC[0,7] * arrMpcErr[3,7] + A_Sys[0,0] * lambda_Costate[4,0] + A_Sys[1,0] * lambda_Costate[4,1] + A_Sys[2,0] * lambda_Costate[4,2] + A_Sys[3,0] * lambda_Costate[4,3] + A_Sys[4,0] * lambda_Costate[4,4] + A_Sys[5,0] * lambda_Costate[4,5] + A_Sys[6,0] * lambda_Costate[4,6] + A_Sys[7,0] * lambda_Costate[4,7];
lambda_Costate[3,1] := Q_MPC[1,0] * arrMpcErr[3,0] + Q_MPC[1,1] * arrMpcErr[3,1] + Q_MPC[1,2] * arrMpcErr[3,2] + Q_MPC[1,3] * arrMpcErr[3,3] + Q_MPC[1,4] * arrMpcErr[3,4] + Q_MPC[1,5] * arrMpcErr[3,5] + Q_MPC[1,6] * arrMpcErr[3,6] + Q_MPC[1,7] * arrMpcErr[3,7] + A_Sys[0,1] * lambda_Costate[4,0] + A_Sys[1,1] * lambda_Costate[4,1] + A_Sys[2,1] * lambda_Costate[4,2] + A_Sys[3,1] * lambda_Costate[4,3] + A_Sys[4,1] * lambda_Costate[4,4] + A_Sys[5,1] * lambda_Costate[4,5] + A_Sys[6,1] * lambda_Costate[4,6] + A_Sys[7,1] * lambda_Costate[4,7];
lambda_Costate[3,2] := Q_MPC[2,0] * arrMpcErr[3,0] + Q_MPC[2,1] * arrMpcErr[3,1] + Q_MPC[2,2] * arrMpcErr[3,2] + Q_MPC[2,3] * arrMpcErr[3,3] + Q_MPC[2,4] * arrMpcErr[3,4] + Q_MPC[2,5] * arrMpcErr[3,5] + Q_MPC[2,6] * arrMpcErr[3,6] + Q_MPC[2,7] * arrMpcErr[3,7] + A_Sys[0,2] * lambda_Costate[4,0] + A_Sys[1,2] * lambda_Costate[4,1] + A_Sys[2,2] * lambda_Costate[4,2] + A_Sys[3,2] * lambda_Costate[4,3] + A_Sys[4,2] * lambda_Costate[4,4] + A_Sys[5,2] * lambda_Costate[4,5] + A_Sys[6,2] * lambda_Costate[4,6] + A_Sys[7,2] * lambda_Costate[4,7];
lambda_Costate[3,3] := Q_MPC[3,0] * arrMpcErr[3,0] + Q_MPC[3,1] * arrMpcErr[3,1] + Q_MPC[3,2] * arrMpcErr[3,2] + Q_MPC[3,3] * arrMpcErr[3,3] + Q_MPC[3,4] * arrMpcErr[3,4] + Q_MPC[3,5] * arrMpcErr[3,5] + Q_MPC[3,6] * arrMpcErr[3,6] + Q_MPC[3,7] * arrMpcErr[3,7] + A_Sys[0,3] * lambda_Costate[4,0] + A_Sys[1,3] * lambda_Costate[4,1] + A_Sys[2,3] * lambda_Costate[4,2] + A_Sys[3,3] * lambda_Costate[4,3] + A_Sys[4,3] * lambda_Costate[4,4] + A_Sys[5,3] * lambda_Costate[4,5] + A_Sys[6,3] * lambda_Costate[4,6] + A_Sys[7,3] * lambda_Costate[4,7];
lambda_Costate[3,4] := Q_MPC[4,0] * arrMpcErr[3,0] + Q_MPC[4,1] * arrMpcErr[3,1] + Q_MPC[4,2] * arrMpcErr[3,2] + Q_MPC[4,3] * arrMpcErr[3,3] + Q_MPC[4,4] * arrMpcErr[3,4] + Q_MPC[4,5] * arrMpcErr[3,5] + Q_MPC[4,6] * arrMpcErr[3,6] + Q_MPC[4,7] * arrMpcErr[3,7] + A_Sys[0,4] * lambda_Costate[4,0] + A_Sys[1,4] * lambda_Costate[4,1] + A_Sys[2,4] * lambda_Costate[4,2] + A_Sys[3,4] * lambda_Costate[4,3] + A_Sys[4,4] * lambda_Costate[4,4] + A_Sys[5,4] * lambda_Costate[4,5] + A_Sys[6,4] * lambda_Costate[4,6] + A_Sys[7,4] * lambda_Costate[4,7];
lambda_Costate[3,5] := Q_MPC[5,0] * arrMpcErr[3,0] + Q_MPC[5,1] * arrMpcErr[3,1] + Q_MPC[5,2] * arrMpcErr[3,2] + Q_MPC[5,3] * arrMpcErr[3,3] + Q_MPC[5,4] * arrMpcErr[3,4] + Q_MPC[5,5] * arrMpcErr[3,5] + Q_MPC[5,6] * arrMpcErr[3,6] + Q_MPC[5,7] * arrMpcErr[3,7] + A_Sys[0,5] * lambda_Costate[4,0] + A_Sys[1,5] * lambda_Costate[4,1] + A_Sys[2,5] * lambda_Costate[4,2] + A_Sys[3,5] * lambda_Costate[4,3] + A_Sys[4,5] * lambda_Costate[4,4] + A_Sys[5,5] * lambda_Costate[4,5] + A_Sys[6,5] * lambda_Costate[4,6] + A_Sys[7,5] * lambda_Costate[4,7];
lambda_Costate[3,6] := Q_MPC[6,0] * arrMpcErr[3,0] + Q_MPC[6,1] * arrMpcErr[3,1] + Q_MPC[6,2] * arrMpcErr[3,2] + Q_MPC[6,3] * arrMpcErr[3,3] + Q_MPC[6,4] * arrMpcErr[3,4] + Q_MPC[6,5] * arrMpcErr[3,5] + Q_MPC[6,6] * arrMpcErr[3,6] + Q_MPC[6,7] * arrMpcErr[3,7] + A_Sys[0,6] * lambda_Costate[4,0] + A_Sys[1,6] * lambda_Costate[4,1] + A_Sys[2,6] * lambda_Costate[4,2] + A_Sys[3,6] * lambda_Costate[4,3] + A_Sys[4,6] * lambda_Costate[4,4] + A_Sys[5,6] * lambda_Costate[4,5] + A_Sys[6,6] * lambda_Costate[4,6] + A_Sys[7,6] * lambda_Costate[4,7];
lambda_Costate[3,7] := Q_MPC[7,0] * arrMpcErr[3,0] + Q_MPC[7,1] * arrMpcErr[3,1] + Q_MPC[7,2] * arrMpcErr[3,2] + Q_MPC[7,3] * arrMpcErr[3,3] + Q_MPC[7,4] * arrMpcErr[3,4] + Q_MPC[7,5] * arrMpcErr[3,5] + Q_MPC[7,6] * arrMpcErr[3,6] + Q_MPC[7,7] * arrMpcErr[3,7] + A_Sys[0,7] * lambda_Costate[4,0] + A_Sys[1,7] * lambda_Costate[4,1] + A_Sys[2,7] * lambda_Costate[4,2] + A_Sys[3,7] * lambda_Costate[4,3] + A_Sys[4,7] * lambda_Costate[4,4] + A_Sys[5,7] * lambda_Costate[4,5] + A_Sys[6,7] * lambda_Costate[4,6] + A_Sys[7,7] * lambda_Costate[4,7];
arrMpcGrad[3,0] := R_MPC[0,0] * u_Horiz[3,0] + B_Sys[0,0] * lambda_Costate[4,0] + B_Sys[1,0] * lambda_Costate[4,1] + B_Sys[2,0] * lambda_Costate[4,2] + B_Sys[3,0] * lambda_Costate[4,3] + B_Sys[4,0] * lambda_Costate[4,4] + B_Sys[5,0] * lambda_Costate[4,5] + B_Sys[6,0] * lambda_Costate[4,6] + B_Sys[7,0] * lambda_Costate[4,7];
arrMpcGrad[3,1] := R_MPC[1,1] * u_Horiz[3,1] + B_Sys[0,1] * lambda_Costate[4,0] + B_Sys[1,1] * lambda_Costate[4,1] + B_Sys[2,1] * lambda_Costate[4,2] + B_Sys[3,1] * lambda_Costate[4,3] + B_Sys[4,1] * lambda_Costate[4,4] + B_Sys[5,1] * lambda_Costate[4,5] + B_Sys[6,1] * lambda_Costate[4,6] + B_Sys[7,1] * lambda_Costate[4,7];
arrMpcGrad[3,2] := R_MPC[2,2] * u_Horiz[3,2] + B_Sys[0,2] * lambda_Costate[4,0] + B_Sys[1,2] * lambda_Costate[4,1] + B_Sys[2,2] * lambda_Costate[4,2] + B_Sys[3,2] * lambda_Costate[4,3] + B_Sys[4,2] * lambda_Costate[4,4] + B_Sys[5,2] * lambda_Costate[4,5] + B_Sys[6,2] * lambda_Costate[4,6] + B_Sys[7,2] * lambda_Costate[4,7];
arrMpcGrad[3,3] := R_MPC[3,3] * u_Horiz[3,3] + B_Sys[0,3] * lambda_Costate[4,0] + B_Sys[1,3] * lambda_Costate[4,1] + B_Sys[2,3] * lambda_Costate[4,2] + B_Sys[3,3] * lambda_Costate[4,3] + B_Sys[4,3] * lambda_Costate[4,4] + B_Sys[5,3] * lambda_Costate[4,5] + B_Sys[6,3] * lambda_Costate[4,6] + B_Sys[7,3] * lambda_Costate[4,7];
arrMpcGrad[3,4] := R_MPC[4,4] * u_Horiz[3,4] + B_Sys[0,4] * lambda_Costate[4,0] + B_Sys[1,4] * lambda_Costate[4,1] + B_Sys[2,4] * lambda_Costate[4,2] + B_Sys[3,4] * lambda_Costate[4,3] + B_Sys[4,4] * lambda_Costate[4,4] + B_Sys[5,4] * lambda_Costate[4,5] + B_Sys[6,4] * lambda_Costate[4,6] + B_Sys[7,4] * lambda_Costate[4,7];
arrMpcGrad[3,5] := R_MPC[5,5] * u_Horiz[3,5] + B_Sys[0,5] * lambda_Costate[4,0] + B_Sys[1,5] * lambda_Costate[4,1] + B_Sys[2,5] * lambda_Costate[4,2] + B_Sys[3,5] * lambda_Costate[4,3] + B_Sys[4,5] * lambda_Costate[4,4] + B_Sys[5,5] * lambda_Costate[4,5] + B_Sys[6,5] * lambda_Costate[4,6] + B_Sys[7,5] * lambda_Costate[4,7];

(* Pass 1 Backward Costate & Control Gradient at k=2 *)
lambda_Costate[2,0] := Q_MPC[0,0] * arrMpcErr[2,0] + Q_MPC[0,1] * arrMpcErr[2,1] + Q_MPC[0,2] * arrMpcErr[2,2] + Q_MPC[0,3] * arrMpcErr[2,3] + Q_MPC[0,4] * arrMpcErr[2,4] + Q_MPC[0,5] * arrMpcErr[2,5] + Q_MPC[0,6] * arrMpcErr[2,6] + Q_MPC[0,7] * arrMpcErr[2,7] + A_Sys[0,0] * lambda_Costate[3,0] + A_Sys[1,0] * lambda_Costate[3,1] + A_Sys[2,0] * lambda_Costate[3,2] + A_Sys[3,0] * lambda_Costate[3,3] + A_Sys[4,0] * lambda_Costate[3,4] + A_Sys[5,0] * lambda_Costate[3,5] + A_Sys[6,0] * lambda_Costate[3,6] + A_Sys[7,0] * lambda_Costate[3,7];
lambda_Costate[2,1] := Q_MPC[1,0] * arrMpcErr[2,0] + Q_MPC[1,1] * arrMpcErr[2,1] + Q_MPC[1,2] * arrMpcErr[2,2] + Q_MPC[1,3] * arrMpcErr[2,3] + Q_MPC[1,4] * arrMpcErr[2,4] + Q_MPC[1,5] * arrMpcErr[2,5] + Q_MPC[1,6] * arrMpcErr[2,6] + Q_MPC[1,7] * arrMpcErr[2,7] + A_Sys[0,1] * lambda_Costate[3,0] + A_Sys[1,1] * lambda_Costate[3,1] + A_Sys[2,1] * lambda_Costate[3,2] + A_Sys[3,1] * lambda_Costate[3,3] + A_Sys[4,1] * lambda_Costate[3,4] + A_Sys[5,1] * lambda_Costate[3,5] + A_Sys[6,1] * lambda_Costate[3,6] + A_Sys[7,1] * lambda_Costate[3,7];
lambda_Costate[2,2] := Q_MPC[2,0] * arrMpcErr[2,0] + Q_MPC[2,1] * arrMpcErr[2,1] + Q_MPC[2,2] * arrMpcErr[2,2] + Q_MPC[2,3] * arrMpcErr[2,3] + Q_MPC[2,4] * arrMpcErr[2,4] + Q_MPC[2,5] * arrMpcErr[2,5] + Q_MPC[2,6] * arrMpcErr[2,6] + Q_MPC[2,7] * arrMpcErr[2,7] + A_Sys[0,2] * lambda_Costate[3,0] + A_Sys[1,2] * lambda_Costate[3,1] + A_Sys[2,2] * lambda_Costate[3,2] + A_Sys[3,2] * lambda_Costate[3,3] + A_Sys[4,2] * lambda_Costate[3,4] + A_Sys[5,2] * lambda_Costate[3,5] + A_Sys[6,2] * lambda_Costate[3,6] + A_Sys[7,2] * lambda_Costate[3,7];
lambda_Costate[2,3] := Q_MPC[3,0] * arrMpcErr[2,0] + Q_MPC[3,1] * arrMpcErr[2,1] + Q_MPC[3,2] * arrMpcErr[2,2] + Q_MPC[3,3] * arrMpcErr[2,3] + Q_MPC[3,4] * arrMpcErr[2,4] + Q_MPC[3,5] * arrMpcErr[2,5] + Q_MPC[3,6] * arrMpcErr[2,6] + Q_MPC[3,7] * arrMpcErr[2,7] + A_Sys[0,3] * lambda_Costate[3,0] + A_Sys[1,3] * lambda_Costate[3,1] + A_Sys[2,3] * lambda_Costate[3,2] + A_Sys[3,3] * lambda_Costate[3,3] + A_Sys[4,3] * lambda_Costate[3,4] + A_Sys[5,3] * lambda_Costate[3,5] + A_Sys[6,3] * lambda_Costate[3,6] + A_Sys[7,3] * lambda_Costate[3,7];
lambda_Costate[2,4] := Q_MPC[4,0] * arrMpcErr[2,0] + Q_MPC[4,1] * arrMpcErr[2,1] + Q_MPC[4,2] * arrMpcErr[2,2] + Q_MPC[4,3] * arrMpcErr[2,3] + Q_MPC[4,4] * arrMpcErr[2,4] + Q_MPC[4,5] * arrMpcErr[2,5] + Q_MPC[4,6] * arrMpcErr[2,6] + Q_MPC[4,7] * arrMpcErr[2,7] + A_Sys[0,4] * lambda_Costate[3,0] + A_Sys[1,4] * lambda_Costate[3,1] + A_Sys[2,4] * lambda_Costate[3,2] + A_Sys[3,4] * lambda_Costate[3,3] + A_Sys[4,4] * lambda_Costate[3,4] + A_Sys[5,4] * lambda_Costate[3,5] + A_Sys[6,4] * lambda_Costate[3,6] + A_Sys[7,4] * lambda_Costate[3,7];
lambda_Costate[2,5] := Q_MPC[5,0] * arrMpcErr[2,0] + Q_MPC[5,1] * arrMpcErr[2,1] + Q_MPC[5,2] * arrMpcErr[2,2] + Q_MPC[5,3] * arrMpcErr[2,3] + Q_MPC[5,4] * arrMpcErr[2,4] + Q_MPC[5,5] * arrMpcErr[2,5] + Q_MPC[5,6] * arrMpcErr[2,6] + Q_MPC[5,7] * arrMpcErr[2,7] + A_Sys[0,5] * lambda_Costate[3,0] + A_Sys[1,5] * lambda_Costate[3,1] + A_Sys[2,5] * lambda_Costate[3,2] + A_Sys[3,5] * lambda_Costate[3,3] + A_Sys[4,5] * lambda_Costate[3,4] + A_Sys[5,5] * lambda_Costate[3,5] + A_Sys[6,5] * lambda_Costate[3,6] + A_Sys[7,5] * lambda_Costate[3,7];
lambda_Costate[2,6] := Q_MPC[6,0] * arrMpcErr[2,0] + Q_MPC[6,1] * arrMpcErr[2,1] + Q_MPC[6,2] * arrMpcErr[2,2] + Q_MPC[6,3] * arrMpcErr[2,3] + Q_MPC[6,4] * arrMpcErr[2,4] + Q_MPC[6,5] * arrMpcErr[2,5] + Q_MPC[6,6] * arrMpcErr[2,6] + Q_MPC[6,7] * arrMpcErr[2,7] + A_Sys[0,6] * lambda_Costate[3,0] + A_Sys[1,6] * lambda_Costate[3,1] + A_Sys[2,6] * lambda_Costate[3,2] + A_Sys[3,6] * lambda_Costate[3,3] + A_Sys[4,6] * lambda_Costate[3,4] + A_Sys[5,6] * lambda_Costate[3,5] + A_Sys[6,6] * lambda_Costate[3,6] + A_Sys[7,6] * lambda_Costate[3,7];
lambda_Costate[2,7] := Q_MPC[7,0] * arrMpcErr[2,0] + Q_MPC[7,1] * arrMpcErr[2,1] + Q_MPC[7,2] * arrMpcErr[2,2] + Q_MPC[7,3] * arrMpcErr[2,3] + Q_MPC[7,4] * arrMpcErr[2,4] + Q_MPC[7,5] * arrMpcErr[2,5] + Q_MPC[7,6] * arrMpcErr[2,6] + Q_MPC[7,7] * arrMpcErr[2,7] + A_Sys[0,7] * lambda_Costate[3,0] + A_Sys[1,7] * lambda_Costate[3,1] + A_Sys[2,7] * lambda_Costate[3,2] + A_Sys[3,7] * lambda_Costate[3,3] + A_Sys[4,7] * lambda_Costate[3,4] + A_Sys[5,7] * lambda_Costate[3,5] + A_Sys[6,7] * lambda_Costate[3,6] + A_Sys[7,7] * lambda_Costate[3,7];
arrMpcGrad[2,0] := R_MPC[0,0] * u_Horiz[2,0] + B_Sys[0,0] * lambda_Costate[3,0] + B_Sys[1,0] * lambda_Costate[3,1] + B_Sys[2,0] * lambda_Costate[3,2] + B_Sys[3,0] * lambda_Costate[3,3] + B_Sys[4,0] * lambda_Costate[3,4] + B_Sys[5,0] * lambda_Costate[3,5] + B_Sys[6,0] * lambda_Costate[3,6] + B_Sys[7,0] * lambda_Costate[3,7];
arrMpcGrad[2,1] := R_MPC[1,1] * u_Horiz[2,1] + B_Sys[0,1] * lambda_Costate[3,0] + B_Sys[1,1] * lambda_Costate[3,1] + B_Sys[2,1] * lambda_Costate[3,2] + B_Sys[3,1] * lambda_Costate[3,3] + B_Sys[4,1] * lambda_Costate[3,4] + B_Sys[5,1] * lambda_Costate[3,5] + B_Sys[6,1] * lambda_Costate[3,6] + B_Sys[7,1] * lambda_Costate[3,7];
arrMpcGrad[2,2] := R_MPC[2,2] * u_Horiz[2,2] + B_Sys[0,2] * lambda_Costate[3,0] + B_Sys[1,2] * lambda_Costate[3,1] + B_Sys[2,2] * lambda_Costate[3,2] + B_Sys[3,2] * lambda_Costate[3,3] + B_Sys[4,2] * lambda_Costate[3,4] + B_Sys[5,2] * lambda_Costate[3,5] + B_Sys[6,2] * lambda_Costate[3,6] + B_Sys[7,2] * lambda_Costate[3,7];
arrMpcGrad[2,3] := R_MPC[3,3] * u_Horiz[2,3] + B_Sys[0,3] * lambda_Costate[3,0] + B_Sys[1,3] * lambda_Costate[3,1] + B_Sys[2,3] * lambda_Costate[3,2] + B_Sys[3,3] * lambda_Costate[3,3] + B_Sys[4,3] * lambda_Costate[3,4] + B_Sys[5,3] * lambda_Costate[3,5] + B_Sys[6,3] * lambda_Costate[3,6] + B_Sys[7,3] * lambda_Costate[3,7];
arrMpcGrad[2,4] := R_MPC[4,4] * u_Horiz[2,4] + B_Sys[0,4] * lambda_Costate[3,0] + B_Sys[1,4] * lambda_Costate[3,1] + B_Sys[2,4] * lambda_Costate[3,2] + B_Sys[3,4] * lambda_Costate[3,3] + B_Sys[4,4] * lambda_Costate[3,4] + B_Sys[5,4] * lambda_Costate[3,5] + B_Sys[6,4] * lambda_Costate[3,6] + B_Sys[7,4] * lambda_Costate[3,7];
arrMpcGrad[2,5] := R_MPC[5,5] * u_Horiz[2,5] + B_Sys[0,5] * lambda_Costate[3,0] + B_Sys[1,5] * lambda_Costate[3,1] + B_Sys[2,5] * lambda_Costate[3,2] + B_Sys[3,5] * lambda_Costate[3,3] + B_Sys[4,5] * lambda_Costate[3,4] + B_Sys[5,5] * lambda_Costate[3,5] + B_Sys[6,5] * lambda_Costate[3,6] + B_Sys[7,5] * lambda_Costate[3,7];

(* Pass 1 Backward Costate & Control Gradient at k=1 *)
lambda_Costate[1,0] := Q_MPC[0,0] * arrMpcErr[1,0] + Q_MPC[0,1] * arrMpcErr[1,1] + Q_MPC[0,2] * arrMpcErr[1,2] + Q_MPC[0,3] * arrMpcErr[1,3] + Q_MPC[0,4] * arrMpcErr[1,4] + Q_MPC[0,5] * arrMpcErr[1,5] + Q_MPC[0,6] * arrMpcErr[1,6] + Q_MPC[0,7] * arrMpcErr[1,7] + A_Sys[0,0] * lambda_Costate[2,0] + A_Sys[1,0] * lambda_Costate[2,1] + A_Sys[2,0] * lambda_Costate[2,2] + A_Sys[3,0] * lambda_Costate[2,3] + A_Sys[4,0] * lambda_Costate[2,4] + A_Sys[5,0] * lambda_Costate[2,5] + A_Sys[6,0] * lambda_Costate[2,6] + A_Sys[7,0] * lambda_Costate[2,7];
lambda_Costate[1,1] := Q_MPC[1,0] * arrMpcErr[1,0] + Q_MPC[1,1] * arrMpcErr[1,1] + Q_MPC[1,2] * arrMpcErr[1,2] + Q_MPC[1,3] * arrMpcErr[1,3] + Q_MPC[1,4] * arrMpcErr[1,4] + Q_MPC[1,5] * arrMpcErr[1,5] + Q_MPC[1,6] * arrMpcErr[1,6] + Q_MPC[1,7] * arrMpcErr[1,7] + A_Sys[0,1] * lambda_Costate[2,0] + A_Sys[1,1] * lambda_Costate[2,1] + A_Sys[2,1] * lambda_Costate[2,2] + A_Sys[3,1] * lambda_Costate[2,3] + A_Sys[4,1] * lambda_Costate[2,4] + A_Sys[5,1] * lambda_Costate[2,5] + A_Sys[6,1] * lambda_Costate[2,6] + A_Sys[7,1] * lambda_Costate[2,7];
lambda_Costate[1,2] := Q_MPC[2,0] * arrMpcErr[1,0] + Q_MPC[2,1] * arrMpcErr[1,1] + Q_MPC[2,2] * arrMpcErr[1,2] + Q_MPC[2,3] * arrMpcErr[1,3] + Q_MPC[2,4] * arrMpcErr[1,4] + Q_MPC[2,5] * arrMpcErr[1,5] + Q_MPC[2,6] * arrMpcErr[1,6] + Q_MPC[2,7] * arrMpcErr[1,7] + A_Sys[0,2] * lambda_Costate[2,0] + A_Sys[1,2] * lambda_Costate[2,1] + A_Sys[2,2] * lambda_Costate[2,2] + A_Sys[3,2] * lambda_Costate[2,3] + A_Sys[4,2] * lambda_Costate[2,4] + A_Sys[5,2] * lambda_Costate[2,5] + A_Sys[6,2] * lambda_Costate[2,6] + A_Sys[7,2] * lambda_Costate[2,7];
lambda_Costate[1,3] := Q_MPC[3,0] * arrMpcErr[1,0] + Q_MPC[3,1] * arrMpcErr[1,1] + Q_MPC[3,2] * arrMpcErr[1,2] + Q_MPC[3,3] * arrMpcErr[1,3] + Q_MPC[3,4] * arrMpcErr[1,4] + Q_MPC[3,5] * arrMpcErr[1,5] + Q_MPC[3,6] * arrMpcErr[1,6] + Q_MPC[3,7] * arrMpcErr[1,7] + A_Sys[0,3] * lambda_Costate[2,0] + A_Sys[1,3] * lambda_Costate[2,1] + A_Sys[2,3] * lambda_Costate[2,2] + A_Sys[3,3] * lambda_Costate[2,3] + A_Sys[4,3] * lambda_Costate[2,4] + A_Sys[5,3] * lambda_Costate[2,5] + A_Sys[6,3] * lambda_Costate[2,6] + A_Sys[7,3] * lambda_Costate[2,7];
lambda_Costate[1,4] := Q_MPC[4,0] * arrMpcErr[1,0] + Q_MPC[4,1] * arrMpcErr[1,1] + Q_MPC[4,2] * arrMpcErr[1,2] + Q_MPC[4,3] * arrMpcErr[1,3] + Q_MPC[4,4] * arrMpcErr[1,4] + Q_MPC[4,5] * arrMpcErr[1,5] + Q_MPC[4,6] * arrMpcErr[1,6] + Q_MPC[4,7] * arrMpcErr[1,7] + A_Sys[0,4] * lambda_Costate[2,0] + A_Sys[1,4] * lambda_Costate[2,1] + A_Sys[2,4] * lambda_Costate[2,2] + A_Sys[3,4] * lambda_Costate[2,3] + A_Sys[4,4] * lambda_Costate[2,4] + A_Sys[5,4] * lambda_Costate[2,5] + A_Sys[6,4] * lambda_Costate[2,6] + A_Sys[7,4] * lambda_Costate[2,7];
lambda_Costate[1,5] := Q_MPC[5,0] * arrMpcErr[1,0] + Q_MPC[5,1] * arrMpcErr[1,1] + Q_MPC[5,2] * arrMpcErr[1,2] + Q_MPC[5,3] * arrMpcErr[1,3] + Q_MPC[5,4] * arrMpcErr[1,4] + Q_MPC[5,5] * arrMpcErr[1,5] + Q_MPC[5,6] * arrMpcErr[1,6] + Q_MPC[5,7] * arrMpcErr[1,7] + A_Sys[0,5] * lambda_Costate[2,0] + A_Sys[1,5] * lambda_Costate[2,1] + A_Sys[2,5] * lambda_Costate[2,2] + A_Sys[3,5] * lambda_Costate[2,3] + A_Sys[4,5] * lambda_Costate[2,4] + A_Sys[5,5] * lambda_Costate[2,5] + A_Sys[6,5] * lambda_Costate[2,6] + A_Sys[7,5] * lambda_Costate[2,7];
lambda_Costate[1,6] := Q_MPC[6,0] * arrMpcErr[1,0] + Q_MPC[6,1] * arrMpcErr[1,1] + Q_MPC[6,2] * arrMpcErr[1,2] + Q_MPC[6,3] * arrMpcErr[1,3] + Q_MPC[6,4] * arrMpcErr[1,4] + Q_MPC[6,5] * arrMpcErr[1,5] + Q_MPC[6,6] * arrMpcErr[1,6] + Q_MPC[6,7] * arrMpcErr[1,7] + A_Sys[0,6] * lambda_Costate[2,0] + A_Sys[1,6] * lambda_Costate[2,1] + A_Sys[2,6] * lambda_Costate[2,2] + A_Sys[3,6] * lambda_Costate[2,3] + A_Sys[4,6] * lambda_Costate[2,4] + A_Sys[5,6] * lambda_Costate[2,5] + A_Sys[6,6] * lambda_Costate[2,6] + A_Sys[7,6] * lambda_Costate[2,7];
lambda_Costate[1,7] := Q_MPC[7,0] * arrMpcErr[1,0] + Q_MPC[7,1] * arrMpcErr[1,1] + Q_MPC[7,2] * arrMpcErr[1,2] + Q_MPC[7,3] * arrMpcErr[1,3] + Q_MPC[7,4] * arrMpcErr[1,4] + Q_MPC[7,5] * arrMpcErr[1,5] + Q_MPC[7,6] * arrMpcErr[1,6] + Q_MPC[7,7] * arrMpcErr[1,7] + A_Sys[0,7] * lambda_Costate[2,0] + A_Sys[1,7] * lambda_Costate[2,1] + A_Sys[2,7] * lambda_Costate[2,2] + A_Sys[3,7] * lambda_Costate[2,3] + A_Sys[4,7] * lambda_Costate[2,4] + A_Sys[5,7] * lambda_Costate[2,5] + A_Sys[6,7] * lambda_Costate[2,6] + A_Sys[7,7] * lambda_Costate[2,7];
arrMpcGrad[1,0] := R_MPC[0,0] * u_Horiz[1,0] + B_Sys[0,0] * lambda_Costate[2,0] + B_Sys[1,0] * lambda_Costate[2,1] + B_Sys[2,0] * lambda_Costate[2,2] + B_Sys[3,0] * lambda_Costate[2,3] + B_Sys[4,0] * lambda_Costate[2,4] + B_Sys[5,0] * lambda_Costate[2,5] + B_Sys[6,0] * lambda_Costate[2,6] + B_Sys[7,0] * lambda_Costate[2,7];
arrMpcGrad[1,1] := R_MPC[1,1] * u_Horiz[1,1] + B_Sys[0,1] * lambda_Costate[2,0] + B_Sys[1,1] * lambda_Costate[2,1] + B_Sys[2,1] * lambda_Costate[2,2] + B_Sys[3,1] * lambda_Costate[2,3] + B_Sys[4,1] * lambda_Costate[2,4] + B_Sys[5,1] * lambda_Costate[2,5] + B_Sys[6,1] * lambda_Costate[2,6] + B_Sys[7,1] * lambda_Costate[2,7];
arrMpcGrad[1,2] := R_MPC[2,2] * u_Horiz[1,2] + B_Sys[0,2] * lambda_Costate[2,0] + B_Sys[1,2] * lambda_Costate[2,1] + B_Sys[2,2] * lambda_Costate[2,2] + B_Sys[3,2] * lambda_Costate[2,3] + B_Sys[4,2] * lambda_Costate[2,4] + B_Sys[5,2] * lambda_Costate[2,5] + B_Sys[6,2] * lambda_Costate[2,6] + B_Sys[7,2] * lambda_Costate[2,7];
arrMpcGrad[1,3] := R_MPC[3,3] * u_Horiz[1,3] + B_Sys[0,3] * lambda_Costate[2,0] + B_Sys[1,3] * lambda_Costate[2,1] + B_Sys[2,3] * lambda_Costate[2,2] + B_Sys[3,3] * lambda_Costate[2,3] + B_Sys[4,3] * lambda_Costate[2,4] + B_Sys[5,3] * lambda_Costate[2,5] + B_Sys[6,3] * lambda_Costate[2,6] + B_Sys[7,3] * lambda_Costate[2,7];
arrMpcGrad[1,4] := R_MPC[4,4] * u_Horiz[1,4] + B_Sys[0,4] * lambda_Costate[2,0] + B_Sys[1,4] * lambda_Costate[2,1] + B_Sys[2,4] * lambda_Costate[2,2] + B_Sys[3,4] * lambda_Costate[2,3] + B_Sys[4,4] * lambda_Costate[2,4] + B_Sys[5,4] * lambda_Costate[2,5] + B_Sys[6,4] * lambda_Costate[2,6] + B_Sys[7,4] * lambda_Costate[2,7];
arrMpcGrad[1,5] := R_MPC[5,5] * u_Horiz[1,5] + B_Sys[0,5] * lambda_Costate[2,0] + B_Sys[1,5] * lambda_Costate[2,1] + B_Sys[2,5] * lambda_Costate[2,2] + B_Sys[3,5] * lambda_Costate[2,3] + B_Sys[4,5] * lambda_Costate[2,4] + B_Sys[5,5] * lambda_Costate[2,5] + B_Sys[6,5] * lambda_Costate[2,6] + B_Sys[7,5] * lambda_Costate[2,7];

(* Pass 1 Backward Costate & Control Gradient at k=0 *)
lambda_Costate[0,0] := Q_MPC[0,0] * arrMpcErr[0,0] + Q_MPC[0,1] * arrMpcErr[0,1] + Q_MPC[0,2] * arrMpcErr[0,2] + Q_MPC[0,3] * arrMpcErr[0,3] + Q_MPC[0,4] * arrMpcErr[0,4] + Q_MPC[0,5] * arrMpcErr[0,5] + Q_MPC[0,6] * arrMpcErr[0,6] + Q_MPC[0,7] * arrMpcErr[0,7] + A_Sys[0,0] * lambda_Costate[1,0] + A_Sys[1,0] * lambda_Costate[1,1] + A_Sys[2,0] * lambda_Costate[1,2] + A_Sys[3,0] * lambda_Costate[1,3] + A_Sys[4,0] * lambda_Costate[1,4] + A_Sys[5,0] * lambda_Costate[1,5] + A_Sys[6,0] * lambda_Costate[1,6] + A_Sys[7,0] * lambda_Costate[1,7];
lambda_Costate[0,1] := Q_MPC[1,0] * arrMpcErr[0,0] + Q_MPC[1,1] * arrMpcErr[0,1] + Q_MPC[1,2] * arrMpcErr[0,2] + Q_MPC[1,3] * arrMpcErr[0,3] + Q_MPC[1,4] * arrMpcErr[0,4] + Q_MPC[1,5] * arrMpcErr[0,5] + Q_MPC[1,6] * arrMpcErr[0,6] + Q_MPC[1,7] * arrMpcErr[0,7] + A_Sys[0,1] * lambda_Costate[1,0] + A_Sys[1,1] * lambda_Costate[1,1] + A_Sys[2,1] * lambda_Costate[1,2] + A_Sys[3,1] * lambda_Costate[1,3] + A_Sys[4,1] * lambda_Costate[1,4] + A_Sys[5,1] * lambda_Costate[1,5] + A_Sys[6,1] * lambda_Costate[1,6] + A_Sys[7,1] * lambda_Costate[1,7];
lambda_Costate[0,2] := Q_MPC[2,0] * arrMpcErr[0,0] + Q_MPC[2,1] * arrMpcErr[0,1] + Q_MPC[2,2] * arrMpcErr[0,2] + Q_MPC[2,3] * arrMpcErr[0,3] + Q_MPC[2,4] * arrMpcErr[0,4] + Q_MPC[2,5] * arrMpcErr[0,5] + Q_MPC[2,6] * arrMpcErr[0,6] + Q_MPC[2,7] * arrMpcErr[0,7] + A_Sys[0,2] * lambda_Costate[1,0] + A_Sys[1,2] * lambda_Costate[1,1] + A_Sys[2,2] * lambda_Costate[1,2] + A_Sys[3,2] * lambda_Costate[1,3] + A_Sys[4,2] * lambda_Costate[1,4] + A_Sys[5,2] * lambda_Costate[1,5] + A_Sys[6,2] * lambda_Costate[1,6] + A_Sys[7,2] * lambda_Costate[1,7];
lambda_Costate[0,3] := Q_MPC[3,0] * arrMpcErr[0,0] + Q_MPC[3,1] * arrMpcErr[0,1] + Q_MPC[3,2] * arrMpcErr[0,2] + Q_MPC[3,3] * arrMpcErr[0,3] + Q_MPC[3,4] * arrMpcErr[0,4] + Q_MPC[3,5] * arrMpcErr[0,5] + Q_MPC[3,6] * arrMpcErr[0,6] + Q_MPC[3,7] * arrMpcErr[0,7] + A_Sys[0,3] * lambda_Costate[1,0] + A_Sys[1,3] * lambda_Costate[1,1] + A_Sys[2,3] * lambda_Costate[1,2] + A_Sys[3,3] * lambda_Costate[1,3] + A_Sys[4,3] * lambda_Costate[1,4] + A_Sys[5,3] * lambda_Costate[1,5] + A_Sys[6,3] * lambda_Costate[1,6] + A_Sys[7,3] * lambda_Costate[1,7];
lambda_Costate[0,4] := Q_MPC[4,0] * arrMpcErr[0,0] + Q_MPC[4,1] * arrMpcErr[0,1] + Q_MPC[4,2] * arrMpcErr[0,2] + Q_MPC[4,3] * arrMpcErr[0,3] + Q_MPC[4,4] * arrMpcErr[0,4] + Q_MPC[4,5] * arrMpcErr[0,5] + Q_MPC[4,6] * arrMpcErr[0,6] + Q_MPC[4,7] * arrMpcErr[0,7] + A_Sys[0,4] * lambda_Costate[1,0] + A_Sys[1,4] * lambda_Costate[1,1] + A_Sys[2,4] * lambda_Costate[1,2] + A_Sys[3,4] * lambda_Costate[1,3] + A_Sys[4,4] * lambda_Costate[1,4] + A_Sys[5,4] * lambda_Costate[1,5] + A_Sys[6,4] * lambda_Costate[1,6] + A_Sys[7,4] * lambda_Costate[1,7];
lambda_Costate[0,5] := Q_MPC[5,0] * arrMpcErr[0,0] + Q_MPC[5,1] * arrMpcErr[0,1] + Q_MPC[5,2] * arrMpcErr[0,2] + Q_MPC[5,3] * arrMpcErr[0,3] + Q_MPC[5,4] * arrMpcErr[0,4] + Q_MPC[5,5] * arrMpcErr[0,5] + Q_MPC[5,6] * arrMpcErr[0,6] + Q_MPC[5,7] * arrMpcErr[0,7] + A_Sys[0,5] * lambda_Costate[1,0] + A_Sys[1,5] * lambda_Costate[1,1] + A_Sys[2,5] * lambda_Costate[1,2] + A_Sys[3,5] * lambda_Costate[1,3] + A_Sys[4,5] * lambda_Costate[1,4] + A_Sys[5,5] * lambda_Costate[1,5] + A_Sys[6,5] * lambda_Costate[1,6] + A_Sys[7,5] * lambda_Costate[1,7];
lambda_Costate[0,6] := Q_MPC[6,0] * arrMpcErr[0,0] + Q_MPC[6,1] * arrMpcErr[0,1] + Q_MPC[6,2] * arrMpcErr[0,2] + Q_MPC[6,3] * arrMpcErr[0,3] + Q_MPC[6,4] * arrMpcErr[0,4] + Q_MPC[6,5] * arrMpcErr[0,5] + Q_MPC[6,6] * arrMpcErr[0,6] + Q_MPC[6,7] * arrMpcErr[0,7] + A_Sys[0,6] * lambda_Costate[1,0] + A_Sys[1,6] * lambda_Costate[1,1] + A_Sys[2,6] * lambda_Costate[1,2] + A_Sys[3,6] * lambda_Costate[1,3] + A_Sys[4,6] * lambda_Costate[1,4] + A_Sys[5,6] * lambda_Costate[1,5] + A_Sys[6,6] * lambda_Costate[1,6] + A_Sys[7,6] * lambda_Costate[1,7];
lambda_Costate[0,7] := Q_MPC[7,0] * arrMpcErr[0,0] + Q_MPC[7,1] * arrMpcErr[0,1] + Q_MPC[7,2] * arrMpcErr[0,2] + Q_MPC[7,3] * arrMpcErr[0,3] + Q_MPC[7,4] * arrMpcErr[0,4] + Q_MPC[7,5] * arrMpcErr[0,5] + Q_MPC[7,6] * arrMpcErr[0,6] + Q_MPC[7,7] * arrMpcErr[0,7] + A_Sys[0,7] * lambda_Costate[1,0] + A_Sys[1,7] * lambda_Costate[1,1] + A_Sys[2,7] * lambda_Costate[1,2] + A_Sys[3,7] * lambda_Costate[1,3] + A_Sys[4,7] * lambda_Costate[1,4] + A_Sys[5,7] * lambda_Costate[1,5] + A_Sys[6,7] * lambda_Costate[1,6] + A_Sys[7,7] * lambda_Costate[1,7];
arrMpcGrad[0,0] := R_MPC[0,0] * u_Horiz[0,0] + B_Sys[0,0] * lambda_Costate[1,0] + B_Sys[1,0] * lambda_Costate[1,1] + B_Sys[2,0] * lambda_Costate[1,2] + B_Sys[3,0] * lambda_Costate[1,3] + B_Sys[4,0] * lambda_Costate[1,4] + B_Sys[5,0] * lambda_Costate[1,5] + B_Sys[6,0] * lambda_Costate[1,6] + B_Sys[7,0] * lambda_Costate[1,7];
arrMpcGrad[0,1] := R_MPC[1,1] * u_Horiz[0,1] + B_Sys[0,1] * lambda_Costate[1,0] + B_Sys[1,1] * lambda_Costate[1,1] + B_Sys[2,1] * lambda_Costate[1,2] + B_Sys[3,1] * lambda_Costate[1,3] + B_Sys[4,1] * lambda_Costate[1,4] + B_Sys[5,1] * lambda_Costate[1,5] + B_Sys[6,1] * lambda_Costate[1,6] + B_Sys[7,1] * lambda_Costate[1,7];
arrMpcGrad[0,2] := R_MPC[2,2] * u_Horiz[0,2] + B_Sys[0,2] * lambda_Costate[1,0] + B_Sys[1,2] * lambda_Costate[1,1] + B_Sys[2,2] * lambda_Costate[1,2] + B_Sys[3,2] * lambda_Costate[1,3] + B_Sys[4,2] * lambda_Costate[1,4] + B_Sys[5,2] * lambda_Costate[1,5] + B_Sys[6,2] * lambda_Costate[1,6] + B_Sys[7,2] * lambda_Costate[1,7];
arrMpcGrad[0,3] := R_MPC[3,3] * u_Horiz[0,3] + B_Sys[0,3] * lambda_Costate[1,0] + B_Sys[1,3] * lambda_Costate[1,1] + B_Sys[2,3] * lambda_Costate[1,2] + B_Sys[3,3] * lambda_Costate[1,3] + B_Sys[4,3] * lambda_Costate[1,4] + B_Sys[5,3] * lambda_Costate[1,5] + B_Sys[6,3] * lambda_Costate[1,6] + B_Sys[7,3] * lambda_Costate[1,7];
arrMpcGrad[0,4] := R_MPC[4,4] * u_Horiz[0,4] + B_Sys[0,4] * lambda_Costate[1,0] + B_Sys[1,4] * lambda_Costate[1,1] + B_Sys[2,4] * lambda_Costate[1,2] + B_Sys[3,4] * lambda_Costate[1,3] + B_Sys[4,4] * lambda_Costate[1,4] + B_Sys[5,4] * lambda_Costate[1,5] + B_Sys[6,4] * lambda_Costate[1,6] + B_Sys[7,4] * lambda_Costate[1,7];
arrMpcGrad[0,5] := R_MPC[5,5] * u_Horiz[0,5] + B_Sys[0,5] * lambda_Costate[1,0] + B_Sys[1,5] * lambda_Costate[1,1] + B_Sys[2,5] * lambda_Costate[1,2] + B_Sys[3,5] * lambda_Costate[1,3] + B_Sys[4,5] * lambda_Costate[1,4] + B_Sys[5,5] * lambda_Costate[1,5] + B_Sys[6,5] * lambda_Costate[1,6] + B_Sys[7,5] * lambda_Costate[1,7];

(* --- Pass 1 Projected Gradient Step with Box & Slew Rate Clamping --- *)
rMpcStepCmd := u_Horiz[0,0] - rMpcAlphaEff * arrMpcGrad[0,0];
rMpcDeltaU := rMpcStepCmd - u_Prev[0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Prev[0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Prev[0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[0,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,1] - rMpcAlphaEff * arrMpcGrad[0,1];
rMpcDeltaU := rMpcStepCmd - u_Prev[1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Prev[1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Prev[1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[0,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,2] - rMpcAlphaEff * arrMpcGrad[0,2];
rMpcDeltaU := rMpcStepCmd - u_Prev[2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Prev[2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Prev[2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[0,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,3] - rMpcAlphaEff * arrMpcGrad[0,3];
rMpcDeltaU := rMpcStepCmd - u_Prev[3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Prev[3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Prev[3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[0,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,4] - rMpcAlphaEff * arrMpcGrad[0,4];
rMpcDeltaU := rMpcStepCmd - u_Prev[4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Prev[4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Prev[4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[0,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,5] - rMpcAlphaEff * arrMpcGrad[0,5];
rMpcDeltaU := rMpcStepCmd - u_Prev[5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Prev[5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Prev[5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[0,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,0] - rMpcAlphaEff * arrMpcGrad[1,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[0,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[0,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[1,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,1] - rMpcAlphaEff * arrMpcGrad[1,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[0,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[0,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[1,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,2] - rMpcAlphaEff * arrMpcGrad[1,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[0,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[0,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[1,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,3] - rMpcAlphaEff * arrMpcGrad[1,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[0,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[0,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[1,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,4] - rMpcAlphaEff * arrMpcGrad[1,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[0,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[0,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[1,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,5] - rMpcAlphaEff * arrMpcGrad[1,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[0,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[0,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[1,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,0] - rMpcAlphaEff * arrMpcGrad[2,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[1,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[1,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[2,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,1] - rMpcAlphaEff * arrMpcGrad[2,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[1,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[1,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[2,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,2] - rMpcAlphaEff * arrMpcGrad[2,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[1,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[1,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[2,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,3] - rMpcAlphaEff * arrMpcGrad[2,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[1,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[1,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[2,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,4] - rMpcAlphaEff * arrMpcGrad[2,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[1,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[1,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[2,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,5] - rMpcAlphaEff * arrMpcGrad[2,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[1,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[1,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[2,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,0] - rMpcAlphaEff * arrMpcGrad[3,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[2,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[2,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[3,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,1] - rMpcAlphaEff * arrMpcGrad[3,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[2,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[2,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[3,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,2] - rMpcAlphaEff * arrMpcGrad[3,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[2,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[2,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[3,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,3] - rMpcAlphaEff * arrMpcGrad[3,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[2,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[2,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[3,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,4] - rMpcAlphaEff * arrMpcGrad[3,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[2,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[2,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[3,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,5] - rMpcAlphaEff * arrMpcGrad[3,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[2,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[2,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[3,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,0] - rMpcAlphaEff * arrMpcGrad[4,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[3,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[3,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[4,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,1] - rMpcAlphaEff * arrMpcGrad[4,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[3,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[3,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[4,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,2] - rMpcAlphaEff * arrMpcGrad[4,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[3,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[3,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[4,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,3] - rMpcAlphaEff * arrMpcGrad[4,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[3,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[3,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[4,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,4] - rMpcAlphaEff * arrMpcGrad[4,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[3,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[3,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[4,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,5] - rMpcAlphaEff * arrMpcGrad[4,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[3,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[3,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[4,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,0] - rMpcAlphaEff * arrMpcGrad[5,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[4,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[4,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[5,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,1] - rMpcAlphaEff * arrMpcGrad[5,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[4,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[4,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[5,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,2] - rMpcAlphaEff * arrMpcGrad[5,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[4,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[4,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[5,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,3] - rMpcAlphaEff * arrMpcGrad[5,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[4,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[4,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[5,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,4] - rMpcAlphaEff * arrMpcGrad[5,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[4,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[4,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[5,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,5] - rMpcAlphaEff * arrMpcGrad[5,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[4,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[4,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[5,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,0] - rMpcAlphaEff * arrMpcGrad[6,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[5,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[5,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[6,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,1] - rMpcAlphaEff * arrMpcGrad[6,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[5,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[5,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[6,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,2] - rMpcAlphaEff * arrMpcGrad[6,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[5,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[5,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[6,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,3] - rMpcAlphaEff * arrMpcGrad[6,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[5,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[5,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[6,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,4] - rMpcAlphaEff * arrMpcGrad[6,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[5,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[5,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[6,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,5] - rMpcAlphaEff * arrMpcGrad[6,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[5,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[5,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[6,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,0] - rMpcAlphaEff * arrMpcGrad[7,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[6,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[6,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[7,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,1] - rMpcAlphaEff * arrMpcGrad[7,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[6,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[6,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[7,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,2] - rMpcAlphaEff * arrMpcGrad[7,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[6,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[6,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[7,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,3] - rMpcAlphaEff * arrMpcGrad[7,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[6,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[6,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[7,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,4] - rMpcAlphaEff * arrMpcGrad[7,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[6,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[6,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[7,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,5] - rMpcAlphaEff * arrMpcGrad[7,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[6,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[6,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[7,5] := rMpcStepCmd;
rMpcCostPrev := rMpcCostCurr;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS 2 OF 2 (UNROLLED N=8 HORIZON)        *)
(* ======================================================================== *)
rMpcCostCurr := 0.0;

(* --- Pass 2 Forward Prediction Step k=0 -> k=1 --- *)
x_Pred[1,0] := A_Sys[0,0] * x_Pred[0,0] + A_Sys[0,1] * x_Pred[0,1] + A_Sys[0,2] * x_Pred[0,2] + A_Sys[0,3] * x_Pred[0,3] + A_Sys[0,4] * x_Pred[0,4] + A_Sys[0,5] * x_Pred[0,5] + A_Sys[0,6] * x_Pred[0,6] + A_Sys[0,7] * x_Pred[0,7] + B_Sys[0,0] * u_Horiz[0,0] + B_Sys[0,1] * u_Horiz[0,1] + B_Sys[0,2] * u_Horiz[0,2] + B_Sys[0,3] * u_Horiz[0,3] + B_Sys[0,4] * u_Horiz[0,4] + B_Sys[0,5] * u_Horiz[0,5];
x_Pred[1,1] := A_Sys[1,0] * x_Pred[0,0] + A_Sys[1,1] * x_Pred[0,1] + A_Sys[1,2] * x_Pred[0,2] + A_Sys[1,3] * x_Pred[0,3] + A_Sys[1,4] * x_Pred[0,4] + A_Sys[1,5] * x_Pred[0,5] + A_Sys[1,6] * x_Pred[0,6] + A_Sys[1,7] * x_Pred[0,7] + B_Sys[1,0] * u_Horiz[0,0] + B_Sys[1,1] * u_Horiz[0,1] + B_Sys[1,2] * u_Horiz[0,2] + B_Sys[1,3] * u_Horiz[0,3] + B_Sys[1,4] * u_Horiz[0,4] + B_Sys[1,5] * u_Horiz[0,5];
x_Pred[1,2] := A_Sys[2,0] * x_Pred[0,0] + A_Sys[2,1] * x_Pred[0,1] + A_Sys[2,2] * x_Pred[0,2] + A_Sys[2,3] * x_Pred[0,3] + A_Sys[2,4] * x_Pred[0,4] + A_Sys[2,5] * x_Pred[0,5] + A_Sys[2,6] * x_Pred[0,6] + A_Sys[2,7] * x_Pred[0,7] + B_Sys[2,0] * u_Horiz[0,0] + B_Sys[2,1] * u_Horiz[0,1] + B_Sys[2,2] * u_Horiz[0,2] + B_Sys[2,3] * u_Horiz[0,3] + B_Sys[2,4] * u_Horiz[0,4] + B_Sys[2,5] * u_Horiz[0,5];
x_Pred[1,3] := A_Sys[3,0] * x_Pred[0,0] + A_Sys[3,1] * x_Pred[0,1] + A_Sys[3,2] * x_Pred[0,2] + A_Sys[3,3] * x_Pred[0,3] + A_Sys[3,4] * x_Pred[0,4] + A_Sys[3,5] * x_Pred[0,5] + A_Sys[3,6] * x_Pred[0,6] + A_Sys[3,7] * x_Pred[0,7] + B_Sys[3,0] * u_Horiz[0,0] + B_Sys[3,1] * u_Horiz[0,1] + B_Sys[3,2] * u_Horiz[0,2] + B_Sys[3,3] * u_Horiz[0,3] + B_Sys[3,4] * u_Horiz[0,4] + B_Sys[3,5] * u_Horiz[0,5];
x_Pred[1,4] := A_Sys[4,0] * x_Pred[0,0] + A_Sys[4,1] * x_Pred[0,1] + A_Sys[4,2] * x_Pred[0,2] + A_Sys[4,3] * x_Pred[0,3] + A_Sys[4,4] * x_Pred[0,4] + A_Sys[4,5] * x_Pred[0,5] + A_Sys[4,6] * x_Pred[0,6] + A_Sys[4,7] * x_Pred[0,7] + B_Sys[4,0] * u_Horiz[0,0] + B_Sys[4,1] * u_Horiz[0,1] + B_Sys[4,2] * u_Horiz[0,2] + B_Sys[4,3] * u_Horiz[0,3] + B_Sys[4,4] * u_Horiz[0,4] + B_Sys[4,5] * u_Horiz[0,5];
x_Pred[1,5] := A_Sys[5,0] * x_Pred[0,0] + A_Sys[5,1] * x_Pred[0,1] + A_Sys[5,2] * x_Pred[0,2] + A_Sys[5,3] * x_Pred[0,3] + A_Sys[5,4] * x_Pred[0,4] + A_Sys[5,5] * x_Pred[0,5] + A_Sys[5,6] * x_Pred[0,6] + A_Sys[5,7] * x_Pred[0,7] + B_Sys[5,0] * u_Horiz[0,0] + B_Sys[5,1] * u_Horiz[0,1] + B_Sys[5,2] * u_Horiz[0,2] + B_Sys[5,3] * u_Horiz[0,3] + B_Sys[5,4] * u_Horiz[0,4] + B_Sys[5,5] * u_Horiz[0,5];
x_Pred[1,6] := A_Sys[6,0] * x_Pred[0,0] + A_Sys[6,1] * x_Pred[0,1] + A_Sys[6,2] * x_Pred[0,2] + A_Sys[6,3] * x_Pred[0,3] + A_Sys[6,4] * x_Pred[0,4] + A_Sys[6,5] * x_Pred[0,5] + A_Sys[6,6] * x_Pred[0,6] + A_Sys[6,7] * x_Pred[0,7] + B_Sys[6,0] * u_Horiz[0,0] + B_Sys[6,1] * u_Horiz[0,1] + B_Sys[6,2] * u_Horiz[0,2] + B_Sys[6,3] * u_Horiz[0,3] + B_Sys[6,4] * u_Horiz[0,4] + B_Sys[6,5] * u_Horiz[0,5];
x_Pred[1,7] := A_Sys[7,0] * x_Pred[0,0] + A_Sys[7,1] * x_Pred[0,1] + A_Sys[7,2] * x_Pred[0,2] + A_Sys[7,3] * x_Pred[0,3] + A_Sys[7,4] * x_Pred[0,4] + A_Sys[7,5] * x_Pred[0,5] + A_Sys[7,6] * x_Pred[0,6] + A_Sys[7,7] * x_Pred[0,7] + B_Sys[7,0] * u_Horiz[0,0] + B_Sys[7,1] * u_Horiz[0,1] + B_Sys[7,2] * u_Horiz[0,2] + B_Sys[7,3] * u_Horiz[0,3] + B_Sys[7,4] * u_Horiz[0,4] + B_Sys[7,5] * u_Horiz[0,5];
arrMpcErr[0,0] := x_Pred[0,0] - x_Ref[0];
arrMpcErr[0,1] := x_Pred[0,1] - x_Ref[1];
arrMpcErr[0,2] := x_Pred[0,2] - x_Ref[2];
arrMpcErr[0,3] := x_Pred[0,3] - x_Ref[3];
arrMpcErr[0,4] := x_Pred[0,4] - x_Ref[4];
arrMpcErr[0,5] := x_Pred[0,5] - x_Ref[5];
arrMpcErr[0,6] := x_Pred[0,6] - x_Ref[6];
arrMpcErr[0,7] := x_Pred[0,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[0,0] * Q_MPC[0,0] * arrMpcErr[0,0] + arrMpcErr[0,1] * Q_MPC[1,1] * arrMpcErr[0,1] + arrMpcErr[0,2] * Q_MPC[2,2] * arrMpcErr[0,2] + arrMpcErr[0,3] * Q_MPC[3,3] * arrMpcErr[0,3] + arrMpcErr[0,4] * Q_MPC[4,4] * arrMpcErr[0,4] + arrMpcErr[0,5] * Q_MPC[5,5] * arrMpcErr[0,5] + arrMpcErr[0,6] * Q_MPC[6,6] * arrMpcErr[0,6] + arrMpcErr[0,7] * Q_MPC[7,7] * arrMpcErr[0,7] + 2.0 * arrMpcErr[0,4] * Q_MPC[4,5] * arrMpcErr[0,5] + u_Horiz[0,0] * R_MPC[0,0] * u_Horiz[0,0] + u_Horiz[0,1] * R_MPC[1,1] * u_Horiz[0,1] + u_Horiz[0,2] * R_MPC[2,2] * u_Horiz[0,2] + u_Horiz[0,3] * R_MPC[3,3] * u_Horiz[0,3] + u_Horiz[0,4] * R_MPC[4,4] * u_Horiz[0,4] + u_Horiz[0,5] * R_MPC[5,5] * u_Horiz[0,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=1 -> k=2 --- *)
x_Pred[2,0] := A_Sys[0,0] * x_Pred[1,0] + A_Sys[0,1] * x_Pred[1,1] + A_Sys[0,2] * x_Pred[1,2] + A_Sys[0,3] * x_Pred[1,3] + A_Sys[0,4] * x_Pred[1,4] + A_Sys[0,5] * x_Pred[1,5] + A_Sys[0,6] * x_Pred[1,6] + A_Sys[0,7] * x_Pred[1,7] + B_Sys[0,0] * u_Horiz[1,0] + B_Sys[0,1] * u_Horiz[1,1] + B_Sys[0,2] * u_Horiz[1,2] + B_Sys[0,3] * u_Horiz[1,3] + B_Sys[0,4] * u_Horiz[1,4] + B_Sys[0,5] * u_Horiz[1,5];
x_Pred[2,1] := A_Sys[1,0] * x_Pred[1,0] + A_Sys[1,1] * x_Pred[1,1] + A_Sys[1,2] * x_Pred[1,2] + A_Sys[1,3] * x_Pred[1,3] + A_Sys[1,4] * x_Pred[1,4] + A_Sys[1,5] * x_Pred[1,5] + A_Sys[1,6] * x_Pred[1,6] + A_Sys[1,7] * x_Pred[1,7] + B_Sys[1,0] * u_Horiz[1,0] + B_Sys[1,1] * u_Horiz[1,1] + B_Sys[1,2] * u_Horiz[1,2] + B_Sys[1,3] * u_Horiz[1,3] + B_Sys[1,4] * u_Horiz[1,4] + B_Sys[1,5] * u_Horiz[1,5];
x_Pred[2,2] := A_Sys[2,0] * x_Pred[1,0] + A_Sys[2,1] * x_Pred[1,1] + A_Sys[2,2] * x_Pred[1,2] + A_Sys[2,3] * x_Pred[1,3] + A_Sys[2,4] * x_Pred[1,4] + A_Sys[2,5] * x_Pred[1,5] + A_Sys[2,6] * x_Pred[1,6] + A_Sys[2,7] * x_Pred[1,7] + B_Sys[2,0] * u_Horiz[1,0] + B_Sys[2,1] * u_Horiz[1,1] + B_Sys[2,2] * u_Horiz[1,2] + B_Sys[2,3] * u_Horiz[1,3] + B_Sys[2,4] * u_Horiz[1,4] + B_Sys[2,5] * u_Horiz[1,5];
x_Pred[2,3] := A_Sys[3,0] * x_Pred[1,0] + A_Sys[3,1] * x_Pred[1,1] + A_Sys[3,2] * x_Pred[1,2] + A_Sys[3,3] * x_Pred[1,3] + A_Sys[3,4] * x_Pred[1,4] + A_Sys[3,5] * x_Pred[1,5] + A_Sys[3,6] * x_Pred[1,6] + A_Sys[3,7] * x_Pred[1,7] + B_Sys[3,0] * u_Horiz[1,0] + B_Sys[3,1] * u_Horiz[1,1] + B_Sys[3,2] * u_Horiz[1,2] + B_Sys[3,3] * u_Horiz[1,3] + B_Sys[3,4] * u_Horiz[1,4] + B_Sys[3,5] * u_Horiz[1,5];
x_Pred[2,4] := A_Sys[4,0] * x_Pred[1,0] + A_Sys[4,1] * x_Pred[1,1] + A_Sys[4,2] * x_Pred[1,2] + A_Sys[4,3] * x_Pred[1,3] + A_Sys[4,4] * x_Pred[1,4] + A_Sys[4,5] * x_Pred[1,5] + A_Sys[4,6] * x_Pred[1,6] + A_Sys[4,7] * x_Pred[1,7] + B_Sys[4,0] * u_Horiz[1,0] + B_Sys[4,1] * u_Horiz[1,1] + B_Sys[4,2] * u_Horiz[1,2] + B_Sys[4,3] * u_Horiz[1,3] + B_Sys[4,4] * u_Horiz[1,4] + B_Sys[4,5] * u_Horiz[1,5];
x_Pred[2,5] := A_Sys[5,0] * x_Pred[1,0] + A_Sys[5,1] * x_Pred[1,1] + A_Sys[5,2] * x_Pred[1,2] + A_Sys[5,3] * x_Pred[1,3] + A_Sys[5,4] * x_Pred[1,4] + A_Sys[5,5] * x_Pred[1,5] + A_Sys[5,6] * x_Pred[1,6] + A_Sys[5,7] * x_Pred[1,7] + B_Sys[5,0] * u_Horiz[1,0] + B_Sys[5,1] * u_Horiz[1,1] + B_Sys[5,2] * u_Horiz[1,2] + B_Sys[5,3] * u_Horiz[1,3] + B_Sys[5,4] * u_Horiz[1,4] + B_Sys[5,5] * u_Horiz[1,5];
x_Pred[2,6] := A_Sys[6,0] * x_Pred[1,0] + A_Sys[6,1] * x_Pred[1,1] + A_Sys[6,2] * x_Pred[1,2] + A_Sys[6,3] * x_Pred[1,3] + A_Sys[6,4] * x_Pred[1,4] + A_Sys[6,5] * x_Pred[1,5] + A_Sys[6,6] * x_Pred[1,6] + A_Sys[6,7] * x_Pred[1,7] + B_Sys[6,0] * u_Horiz[1,0] + B_Sys[6,1] * u_Horiz[1,1] + B_Sys[6,2] * u_Horiz[1,2] + B_Sys[6,3] * u_Horiz[1,3] + B_Sys[6,4] * u_Horiz[1,4] + B_Sys[6,5] * u_Horiz[1,5];
x_Pred[2,7] := A_Sys[7,0] * x_Pred[1,0] + A_Sys[7,1] * x_Pred[1,1] + A_Sys[7,2] * x_Pred[1,2] + A_Sys[7,3] * x_Pred[1,3] + A_Sys[7,4] * x_Pred[1,4] + A_Sys[7,5] * x_Pred[1,5] + A_Sys[7,6] * x_Pred[1,6] + A_Sys[7,7] * x_Pred[1,7] + B_Sys[7,0] * u_Horiz[1,0] + B_Sys[7,1] * u_Horiz[1,1] + B_Sys[7,2] * u_Horiz[1,2] + B_Sys[7,3] * u_Horiz[1,3] + B_Sys[7,4] * u_Horiz[1,4] + B_Sys[7,5] * u_Horiz[1,5];
arrMpcErr[1,0] := x_Pred[1,0] - x_Ref[0];
arrMpcErr[1,1] := x_Pred[1,1] - x_Ref[1];
arrMpcErr[1,2] := x_Pred[1,2] - x_Ref[2];
arrMpcErr[1,3] := x_Pred[1,3] - x_Ref[3];
arrMpcErr[1,4] := x_Pred[1,4] - x_Ref[4];
arrMpcErr[1,5] := x_Pred[1,5] - x_Ref[5];
arrMpcErr[1,6] := x_Pred[1,6] - x_Ref[6];
arrMpcErr[1,7] := x_Pred[1,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[1,0] * Q_MPC[0,0] * arrMpcErr[1,0] + arrMpcErr[1,1] * Q_MPC[1,1] * arrMpcErr[1,1] + arrMpcErr[1,2] * Q_MPC[2,2] * arrMpcErr[1,2] + arrMpcErr[1,3] * Q_MPC[3,3] * arrMpcErr[1,3] + arrMpcErr[1,4] * Q_MPC[4,4] * arrMpcErr[1,4] + arrMpcErr[1,5] * Q_MPC[5,5] * arrMpcErr[1,5] + arrMpcErr[1,6] * Q_MPC[6,6] * arrMpcErr[1,6] + arrMpcErr[1,7] * Q_MPC[7,7] * arrMpcErr[1,7] + 2.0 * arrMpcErr[1,4] * Q_MPC[4,5] * arrMpcErr[1,5] + u_Horiz[1,0] * R_MPC[0,0] * u_Horiz[1,0] + u_Horiz[1,1] * R_MPC[1,1] * u_Horiz[1,1] + u_Horiz[1,2] * R_MPC[2,2] * u_Horiz[1,2] + u_Horiz[1,3] * R_MPC[3,3] * u_Horiz[1,3] + u_Horiz[1,4] * R_MPC[4,4] * u_Horiz[1,4] + u_Horiz[1,5] * R_MPC[5,5] * u_Horiz[1,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=2 -> k=3 --- *)
x_Pred[3,0] := A_Sys[0,0] * x_Pred[2,0] + A_Sys[0,1] * x_Pred[2,1] + A_Sys[0,2] * x_Pred[2,2] + A_Sys[0,3] * x_Pred[2,3] + A_Sys[0,4] * x_Pred[2,4] + A_Sys[0,5] * x_Pred[2,5] + A_Sys[0,6] * x_Pred[2,6] + A_Sys[0,7] * x_Pred[2,7] + B_Sys[0,0] * u_Horiz[2,0] + B_Sys[0,1] * u_Horiz[2,1] + B_Sys[0,2] * u_Horiz[2,2] + B_Sys[0,3] * u_Horiz[2,3] + B_Sys[0,4] * u_Horiz[2,4] + B_Sys[0,5] * u_Horiz[2,5];
x_Pred[3,1] := A_Sys[1,0] * x_Pred[2,0] + A_Sys[1,1] * x_Pred[2,1] + A_Sys[1,2] * x_Pred[2,2] + A_Sys[1,3] * x_Pred[2,3] + A_Sys[1,4] * x_Pred[2,4] + A_Sys[1,5] * x_Pred[2,5] + A_Sys[1,6] * x_Pred[2,6] + A_Sys[1,7] * x_Pred[2,7] + B_Sys[1,0] * u_Horiz[2,0] + B_Sys[1,1] * u_Horiz[2,1] + B_Sys[1,2] * u_Horiz[2,2] + B_Sys[1,3] * u_Horiz[2,3] + B_Sys[1,4] * u_Horiz[2,4] + B_Sys[1,5] * u_Horiz[2,5];
x_Pred[3,2] := A_Sys[2,0] * x_Pred[2,0] + A_Sys[2,1] * x_Pred[2,1] + A_Sys[2,2] * x_Pred[2,2] + A_Sys[2,3] * x_Pred[2,3] + A_Sys[2,4] * x_Pred[2,4] + A_Sys[2,5] * x_Pred[2,5] + A_Sys[2,6] * x_Pred[2,6] + A_Sys[2,7] * x_Pred[2,7] + B_Sys[2,0] * u_Horiz[2,0] + B_Sys[2,1] * u_Horiz[2,1] + B_Sys[2,2] * u_Horiz[2,2] + B_Sys[2,3] * u_Horiz[2,3] + B_Sys[2,4] * u_Horiz[2,4] + B_Sys[2,5] * u_Horiz[2,5];
x_Pred[3,3] := A_Sys[3,0] * x_Pred[2,0] + A_Sys[3,1] * x_Pred[2,1] + A_Sys[3,2] * x_Pred[2,2] + A_Sys[3,3] * x_Pred[2,3] + A_Sys[3,4] * x_Pred[2,4] + A_Sys[3,5] * x_Pred[2,5] + A_Sys[3,6] * x_Pred[2,6] + A_Sys[3,7] * x_Pred[2,7] + B_Sys[3,0] * u_Horiz[2,0] + B_Sys[3,1] * u_Horiz[2,1] + B_Sys[3,2] * u_Horiz[2,2] + B_Sys[3,3] * u_Horiz[2,3] + B_Sys[3,4] * u_Horiz[2,4] + B_Sys[3,5] * u_Horiz[2,5];
x_Pred[3,4] := A_Sys[4,0] * x_Pred[2,0] + A_Sys[4,1] * x_Pred[2,1] + A_Sys[4,2] * x_Pred[2,2] + A_Sys[4,3] * x_Pred[2,3] + A_Sys[4,4] * x_Pred[2,4] + A_Sys[4,5] * x_Pred[2,5] + A_Sys[4,6] * x_Pred[2,6] + A_Sys[4,7] * x_Pred[2,7] + B_Sys[4,0] * u_Horiz[2,0] + B_Sys[4,1] * u_Horiz[2,1] + B_Sys[4,2] * u_Horiz[2,2] + B_Sys[4,3] * u_Horiz[2,3] + B_Sys[4,4] * u_Horiz[2,4] + B_Sys[4,5] * u_Horiz[2,5];
x_Pred[3,5] := A_Sys[5,0] * x_Pred[2,0] + A_Sys[5,1] * x_Pred[2,1] + A_Sys[5,2] * x_Pred[2,2] + A_Sys[5,3] * x_Pred[2,3] + A_Sys[5,4] * x_Pred[2,4] + A_Sys[5,5] * x_Pred[2,5] + A_Sys[5,6] * x_Pred[2,6] + A_Sys[5,7] * x_Pred[2,7] + B_Sys[5,0] * u_Horiz[2,0] + B_Sys[5,1] * u_Horiz[2,1] + B_Sys[5,2] * u_Horiz[2,2] + B_Sys[5,3] * u_Horiz[2,3] + B_Sys[5,4] * u_Horiz[2,4] + B_Sys[5,5] * u_Horiz[2,5];
x_Pred[3,6] := A_Sys[6,0] * x_Pred[2,0] + A_Sys[6,1] * x_Pred[2,1] + A_Sys[6,2] * x_Pred[2,2] + A_Sys[6,3] * x_Pred[2,3] + A_Sys[6,4] * x_Pred[2,4] + A_Sys[6,5] * x_Pred[2,5] + A_Sys[6,6] * x_Pred[2,6] + A_Sys[6,7] * x_Pred[2,7] + B_Sys[6,0] * u_Horiz[2,0] + B_Sys[6,1] * u_Horiz[2,1] + B_Sys[6,2] * u_Horiz[2,2] + B_Sys[6,3] * u_Horiz[2,3] + B_Sys[6,4] * u_Horiz[2,4] + B_Sys[6,5] * u_Horiz[2,5];
x_Pred[3,7] := A_Sys[7,0] * x_Pred[2,0] + A_Sys[7,1] * x_Pred[2,1] + A_Sys[7,2] * x_Pred[2,2] + A_Sys[7,3] * x_Pred[2,3] + A_Sys[7,4] * x_Pred[2,4] + A_Sys[7,5] * x_Pred[2,5] + A_Sys[7,6] * x_Pred[2,6] + A_Sys[7,7] * x_Pred[2,7] + B_Sys[7,0] * u_Horiz[2,0] + B_Sys[7,1] * u_Horiz[2,1] + B_Sys[7,2] * u_Horiz[2,2] + B_Sys[7,3] * u_Horiz[2,3] + B_Sys[7,4] * u_Horiz[2,4] + B_Sys[7,5] * u_Horiz[2,5];
arrMpcErr[2,0] := x_Pred[2,0] - x_Ref[0];
arrMpcErr[2,1] := x_Pred[2,1] - x_Ref[1];
arrMpcErr[2,2] := x_Pred[2,2] - x_Ref[2];
arrMpcErr[2,3] := x_Pred[2,3] - x_Ref[3];
arrMpcErr[2,4] := x_Pred[2,4] - x_Ref[4];
arrMpcErr[2,5] := x_Pred[2,5] - x_Ref[5];
arrMpcErr[2,6] := x_Pred[2,6] - x_Ref[6];
arrMpcErr[2,7] := x_Pred[2,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[2,0] * Q_MPC[0,0] * arrMpcErr[2,0] + arrMpcErr[2,1] * Q_MPC[1,1] * arrMpcErr[2,1] + arrMpcErr[2,2] * Q_MPC[2,2] * arrMpcErr[2,2] + arrMpcErr[2,3] * Q_MPC[3,3] * arrMpcErr[2,3] + arrMpcErr[2,4] * Q_MPC[4,4] * arrMpcErr[2,4] + arrMpcErr[2,5] * Q_MPC[5,5] * arrMpcErr[2,5] + arrMpcErr[2,6] * Q_MPC[6,6] * arrMpcErr[2,6] + arrMpcErr[2,7] * Q_MPC[7,7] * arrMpcErr[2,7] + 2.0 * arrMpcErr[2,4] * Q_MPC[4,5] * arrMpcErr[2,5] + u_Horiz[2,0] * R_MPC[0,0] * u_Horiz[2,0] + u_Horiz[2,1] * R_MPC[1,1] * u_Horiz[2,1] + u_Horiz[2,2] * R_MPC[2,2] * u_Horiz[2,2] + u_Horiz[2,3] * R_MPC[3,3] * u_Horiz[2,3] + u_Horiz[2,4] * R_MPC[4,4] * u_Horiz[2,4] + u_Horiz[2,5] * R_MPC[5,5] * u_Horiz[2,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=3 -> k=4 --- *)
x_Pred[4,0] := A_Sys[0,0] * x_Pred[3,0] + A_Sys[0,1] * x_Pred[3,1] + A_Sys[0,2] * x_Pred[3,2] + A_Sys[0,3] * x_Pred[3,3] + A_Sys[0,4] * x_Pred[3,4] + A_Sys[0,5] * x_Pred[3,5] + A_Sys[0,6] * x_Pred[3,6] + A_Sys[0,7] * x_Pred[3,7] + B_Sys[0,0] * u_Horiz[3,0] + B_Sys[0,1] * u_Horiz[3,1] + B_Sys[0,2] * u_Horiz[3,2] + B_Sys[0,3] * u_Horiz[3,3] + B_Sys[0,4] * u_Horiz[3,4] + B_Sys[0,5] * u_Horiz[3,5];
x_Pred[4,1] := A_Sys[1,0] * x_Pred[3,0] + A_Sys[1,1] * x_Pred[3,1] + A_Sys[1,2] * x_Pred[3,2] + A_Sys[1,3] * x_Pred[3,3] + A_Sys[1,4] * x_Pred[3,4] + A_Sys[1,5] * x_Pred[3,5] + A_Sys[1,6] * x_Pred[3,6] + A_Sys[1,7] * x_Pred[3,7] + B_Sys[1,0] * u_Horiz[3,0] + B_Sys[1,1] * u_Horiz[3,1] + B_Sys[1,2] * u_Horiz[3,2] + B_Sys[1,3] * u_Horiz[3,3] + B_Sys[1,4] * u_Horiz[3,4] + B_Sys[1,5] * u_Horiz[3,5];
x_Pred[4,2] := A_Sys[2,0] * x_Pred[3,0] + A_Sys[2,1] * x_Pred[3,1] + A_Sys[2,2] * x_Pred[3,2] + A_Sys[2,3] * x_Pred[3,3] + A_Sys[2,4] * x_Pred[3,4] + A_Sys[2,5] * x_Pred[3,5] + A_Sys[2,6] * x_Pred[3,6] + A_Sys[2,7] * x_Pred[3,7] + B_Sys[2,0] * u_Horiz[3,0] + B_Sys[2,1] * u_Horiz[3,1] + B_Sys[2,2] * u_Horiz[3,2] + B_Sys[2,3] * u_Horiz[3,3] + B_Sys[2,4] * u_Horiz[3,4] + B_Sys[2,5] * u_Horiz[3,5];
x_Pred[4,3] := A_Sys[3,0] * x_Pred[3,0] + A_Sys[3,1] * x_Pred[3,1] + A_Sys[3,2] * x_Pred[3,2] + A_Sys[3,3] * x_Pred[3,3] + A_Sys[3,4] * x_Pred[3,4] + A_Sys[3,5] * x_Pred[3,5] + A_Sys[3,6] * x_Pred[3,6] + A_Sys[3,7] * x_Pred[3,7] + B_Sys[3,0] * u_Horiz[3,0] + B_Sys[3,1] * u_Horiz[3,1] + B_Sys[3,2] * u_Horiz[3,2] + B_Sys[3,3] * u_Horiz[3,3] + B_Sys[3,4] * u_Horiz[3,4] + B_Sys[3,5] * u_Horiz[3,5];
x_Pred[4,4] := A_Sys[4,0] * x_Pred[3,0] + A_Sys[4,1] * x_Pred[3,1] + A_Sys[4,2] * x_Pred[3,2] + A_Sys[4,3] * x_Pred[3,3] + A_Sys[4,4] * x_Pred[3,4] + A_Sys[4,5] * x_Pred[3,5] + A_Sys[4,6] * x_Pred[3,6] + A_Sys[4,7] * x_Pred[3,7] + B_Sys[4,0] * u_Horiz[3,0] + B_Sys[4,1] * u_Horiz[3,1] + B_Sys[4,2] * u_Horiz[3,2] + B_Sys[4,3] * u_Horiz[3,3] + B_Sys[4,4] * u_Horiz[3,4] + B_Sys[4,5] * u_Horiz[3,5];
x_Pred[4,5] := A_Sys[5,0] * x_Pred[3,0] + A_Sys[5,1] * x_Pred[3,1] + A_Sys[5,2] * x_Pred[3,2] + A_Sys[5,3] * x_Pred[3,3] + A_Sys[5,4] * x_Pred[3,4] + A_Sys[5,5] * x_Pred[3,5] + A_Sys[5,6] * x_Pred[3,6] + A_Sys[5,7] * x_Pred[3,7] + B_Sys[5,0] * u_Horiz[3,0] + B_Sys[5,1] * u_Horiz[3,1] + B_Sys[5,2] * u_Horiz[3,2] + B_Sys[5,3] * u_Horiz[3,3] + B_Sys[5,4] * u_Horiz[3,4] + B_Sys[5,5] * u_Horiz[3,5];
x_Pred[4,6] := A_Sys[6,0] * x_Pred[3,0] + A_Sys[6,1] * x_Pred[3,1] + A_Sys[6,2] * x_Pred[3,2] + A_Sys[6,3] * x_Pred[3,3] + A_Sys[6,4] * x_Pred[3,4] + A_Sys[6,5] * x_Pred[3,5] + A_Sys[6,6] * x_Pred[3,6] + A_Sys[6,7] * x_Pred[3,7] + B_Sys[6,0] * u_Horiz[3,0] + B_Sys[6,1] * u_Horiz[3,1] + B_Sys[6,2] * u_Horiz[3,2] + B_Sys[6,3] * u_Horiz[3,3] + B_Sys[6,4] * u_Horiz[3,4] + B_Sys[6,5] * u_Horiz[3,5];
x_Pred[4,7] := A_Sys[7,0] * x_Pred[3,0] + A_Sys[7,1] * x_Pred[3,1] + A_Sys[7,2] * x_Pred[3,2] + A_Sys[7,3] * x_Pred[3,3] + A_Sys[7,4] * x_Pred[3,4] + A_Sys[7,5] * x_Pred[3,5] + A_Sys[7,6] * x_Pred[3,6] + A_Sys[7,7] * x_Pred[3,7] + B_Sys[7,0] * u_Horiz[3,0] + B_Sys[7,1] * u_Horiz[3,1] + B_Sys[7,2] * u_Horiz[3,2] + B_Sys[7,3] * u_Horiz[3,3] + B_Sys[7,4] * u_Horiz[3,4] + B_Sys[7,5] * u_Horiz[3,5];
arrMpcErr[3,0] := x_Pred[3,0] - x_Ref[0];
arrMpcErr[3,1] := x_Pred[3,1] - x_Ref[1];
arrMpcErr[3,2] := x_Pred[3,2] - x_Ref[2];
arrMpcErr[3,3] := x_Pred[3,3] - x_Ref[3];
arrMpcErr[3,4] := x_Pred[3,4] - x_Ref[4];
arrMpcErr[3,5] := x_Pred[3,5] - x_Ref[5];
arrMpcErr[3,6] := x_Pred[3,6] - x_Ref[6];
arrMpcErr[3,7] := x_Pred[3,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[3,0] * Q_MPC[0,0] * arrMpcErr[3,0] + arrMpcErr[3,1] * Q_MPC[1,1] * arrMpcErr[3,1] + arrMpcErr[3,2] * Q_MPC[2,2] * arrMpcErr[3,2] + arrMpcErr[3,3] * Q_MPC[3,3] * arrMpcErr[3,3] + arrMpcErr[3,4] * Q_MPC[4,4] * arrMpcErr[3,4] + arrMpcErr[3,5] * Q_MPC[5,5] * arrMpcErr[3,5] + arrMpcErr[3,6] * Q_MPC[6,6] * arrMpcErr[3,6] + arrMpcErr[3,7] * Q_MPC[7,7] * arrMpcErr[3,7] + 2.0 * arrMpcErr[3,4] * Q_MPC[4,5] * arrMpcErr[3,5] + u_Horiz[3,0] * R_MPC[0,0] * u_Horiz[3,0] + u_Horiz[3,1] * R_MPC[1,1] * u_Horiz[3,1] + u_Horiz[3,2] * R_MPC[2,2] * u_Horiz[3,2] + u_Horiz[3,3] * R_MPC[3,3] * u_Horiz[3,3] + u_Horiz[3,4] * R_MPC[4,4] * u_Horiz[3,4] + u_Horiz[3,5] * R_MPC[5,5] * u_Horiz[3,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=4 -> k=5 --- *)
x_Pred[5,0] := A_Sys[0,0] * x_Pred[4,0] + A_Sys[0,1] * x_Pred[4,1] + A_Sys[0,2] * x_Pred[4,2] + A_Sys[0,3] * x_Pred[4,3] + A_Sys[0,4] * x_Pred[4,4] + A_Sys[0,5] * x_Pred[4,5] + A_Sys[0,6] * x_Pred[4,6] + A_Sys[0,7] * x_Pred[4,7] + B_Sys[0,0] * u_Horiz[4,0] + B_Sys[0,1] * u_Horiz[4,1] + B_Sys[0,2] * u_Horiz[4,2] + B_Sys[0,3] * u_Horiz[4,3] + B_Sys[0,4] * u_Horiz[4,4] + B_Sys[0,5] * u_Horiz[4,5];
x_Pred[5,1] := A_Sys[1,0] * x_Pred[4,0] + A_Sys[1,1] * x_Pred[4,1] + A_Sys[1,2] * x_Pred[4,2] + A_Sys[1,3] * x_Pred[4,3] + A_Sys[1,4] * x_Pred[4,4] + A_Sys[1,5] * x_Pred[4,5] + A_Sys[1,6] * x_Pred[4,6] + A_Sys[1,7] * x_Pred[4,7] + B_Sys[1,0] * u_Horiz[4,0] + B_Sys[1,1] * u_Horiz[4,1] + B_Sys[1,2] * u_Horiz[4,2] + B_Sys[1,3] * u_Horiz[4,3] + B_Sys[1,4] * u_Horiz[4,4] + B_Sys[1,5] * u_Horiz[4,5];
x_Pred[5,2] := A_Sys[2,0] * x_Pred[4,0] + A_Sys[2,1] * x_Pred[4,1] + A_Sys[2,2] * x_Pred[4,2] + A_Sys[2,3] * x_Pred[4,3] + A_Sys[2,4] * x_Pred[4,4] + A_Sys[2,5] * x_Pred[4,5] + A_Sys[2,6] * x_Pred[4,6] + A_Sys[2,7] * x_Pred[4,7] + B_Sys[2,0] * u_Horiz[4,0] + B_Sys[2,1] * u_Horiz[4,1] + B_Sys[2,2] * u_Horiz[4,2] + B_Sys[2,3] * u_Horiz[4,3] + B_Sys[2,4] * u_Horiz[4,4] + B_Sys[2,5] * u_Horiz[4,5];
x_Pred[5,3] := A_Sys[3,0] * x_Pred[4,0] + A_Sys[3,1] * x_Pred[4,1] + A_Sys[3,2] * x_Pred[4,2] + A_Sys[3,3] * x_Pred[4,3] + A_Sys[3,4] * x_Pred[4,4] + A_Sys[3,5] * x_Pred[4,5] + A_Sys[3,6] * x_Pred[4,6] + A_Sys[3,7] * x_Pred[4,7] + B_Sys[3,0] * u_Horiz[4,0] + B_Sys[3,1] * u_Horiz[4,1] + B_Sys[3,2] * u_Horiz[4,2] + B_Sys[3,3] * u_Horiz[4,3] + B_Sys[3,4] * u_Horiz[4,4] + B_Sys[3,5] * u_Horiz[4,5];
x_Pred[5,4] := A_Sys[4,0] * x_Pred[4,0] + A_Sys[4,1] * x_Pred[4,1] + A_Sys[4,2] * x_Pred[4,2] + A_Sys[4,3] * x_Pred[4,3] + A_Sys[4,4] * x_Pred[4,4] + A_Sys[4,5] * x_Pred[4,5] + A_Sys[4,6] * x_Pred[4,6] + A_Sys[4,7] * x_Pred[4,7] + B_Sys[4,0] * u_Horiz[4,0] + B_Sys[4,1] * u_Horiz[4,1] + B_Sys[4,2] * u_Horiz[4,2] + B_Sys[4,3] * u_Horiz[4,3] + B_Sys[4,4] * u_Horiz[4,4] + B_Sys[4,5] * u_Horiz[4,5];
x_Pred[5,5] := A_Sys[5,0] * x_Pred[4,0] + A_Sys[5,1] * x_Pred[4,1] + A_Sys[5,2] * x_Pred[4,2] + A_Sys[5,3] * x_Pred[4,3] + A_Sys[5,4] * x_Pred[4,4] + A_Sys[5,5] * x_Pred[4,5] + A_Sys[5,6] * x_Pred[4,6] + A_Sys[5,7] * x_Pred[4,7] + B_Sys[5,0] * u_Horiz[4,0] + B_Sys[5,1] * u_Horiz[4,1] + B_Sys[5,2] * u_Horiz[4,2] + B_Sys[5,3] * u_Horiz[4,3] + B_Sys[5,4] * u_Horiz[4,4] + B_Sys[5,5] * u_Horiz[4,5];
x_Pred[5,6] := A_Sys[6,0] * x_Pred[4,0] + A_Sys[6,1] * x_Pred[4,1] + A_Sys[6,2] * x_Pred[4,2] + A_Sys[6,3] * x_Pred[4,3] + A_Sys[6,4] * x_Pred[4,4] + A_Sys[6,5] * x_Pred[4,5] + A_Sys[6,6] * x_Pred[4,6] + A_Sys[6,7] * x_Pred[4,7] + B_Sys[6,0] * u_Horiz[4,0] + B_Sys[6,1] * u_Horiz[4,1] + B_Sys[6,2] * u_Horiz[4,2] + B_Sys[6,3] * u_Horiz[4,3] + B_Sys[6,4] * u_Horiz[4,4] + B_Sys[6,5] * u_Horiz[4,5];
x_Pred[5,7] := A_Sys[7,0] * x_Pred[4,0] + A_Sys[7,1] * x_Pred[4,1] + A_Sys[7,2] * x_Pred[4,2] + A_Sys[7,3] * x_Pred[4,3] + A_Sys[7,4] * x_Pred[4,4] + A_Sys[7,5] * x_Pred[4,5] + A_Sys[7,6] * x_Pred[4,6] + A_Sys[7,7] * x_Pred[4,7] + B_Sys[7,0] * u_Horiz[4,0] + B_Sys[7,1] * u_Horiz[4,1] + B_Sys[7,2] * u_Horiz[4,2] + B_Sys[7,3] * u_Horiz[4,3] + B_Sys[7,4] * u_Horiz[4,4] + B_Sys[7,5] * u_Horiz[4,5];
arrMpcErr[4,0] := x_Pred[4,0] - x_Ref[0];
arrMpcErr[4,1] := x_Pred[4,1] - x_Ref[1];
arrMpcErr[4,2] := x_Pred[4,2] - x_Ref[2];
arrMpcErr[4,3] := x_Pred[4,3] - x_Ref[3];
arrMpcErr[4,4] := x_Pred[4,4] - x_Ref[4];
arrMpcErr[4,5] := x_Pred[4,5] - x_Ref[5];
arrMpcErr[4,6] := x_Pred[4,6] - x_Ref[6];
arrMpcErr[4,7] := x_Pred[4,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[4,0] * Q_MPC[0,0] * arrMpcErr[4,0] + arrMpcErr[4,1] * Q_MPC[1,1] * arrMpcErr[4,1] + arrMpcErr[4,2] * Q_MPC[2,2] * arrMpcErr[4,2] + arrMpcErr[4,3] * Q_MPC[3,3] * arrMpcErr[4,3] + arrMpcErr[4,4] * Q_MPC[4,4] * arrMpcErr[4,4] + arrMpcErr[4,5] * Q_MPC[5,5] * arrMpcErr[4,5] + arrMpcErr[4,6] * Q_MPC[6,6] * arrMpcErr[4,6] + arrMpcErr[4,7] * Q_MPC[7,7] * arrMpcErr[4,7] + 2.0 * arrMpcErr[4,4] * Q_MPC[4,5] * arrMpcErr[4,5] + u_Horiz[4,0] * R_MPC[0,0] * u_Horiz[4,0] + u_Horiz[4,1] * R_MPC[1,1] * u_Horiz[4,1] + u_Horiz[4,2] * R_MPC[2,2] * u_Horiz[4,2] + u_Horiz[4,3] * R_MPC[3,3] * u_Horiz[4,3] + u_Horiz[4,4] * R_MPC[4,4] * u_Horiz[4,4] + u_Horiz[4,5] * R_MPC[5,5] * u_Horiz[4,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=5 -> k=6 --- *)
x_Pred[6,0] := A_Sys[0,0] * x_Pred[5,0] + A_Sys[0,1] * x_Pred[5,1] + A_Sys[0,2] * x_Pred[5,2] + A_Sys[0,3] * x_Pred[5,3] + A_Sys[0,4] * x_Pred[5,4] + A_Sys[0,5] * x_Pred[5,5] + A_Sys[0,6] * x_Pred[5,6] + A_Sys[0,7] * x_Pred[5,7] + B_Sys[0,0] * u_Horiz[5,0] + B_Sys[0,1] * u_Horiz[5,1] + B_Sys[0,2] * u_Horiz[5,2] + B_Sys[0,3] * u_Horiz[5,3] + B_Sys[0,4] * u_Horiz[5,4] + B_Sys[0,5] * u_Horiz[5,5];
x_Pred[6,1] := A_Sys[1,0] * x_Pred[5,0] + A_Sys[1,1] * x_Pred[5,1] + A_Sys[1,2] * x_Pred[5,2] + A_Sys[1,3] * x_Pred[5,3] + A_Sys[1,4] * x_Pred[5,4] + A_Sys[1,5] * x_Pred[5,5] + A_Sys[1,6] * x_Pred[5,6] + A_Sys[1,7] * x_Pred[5,7] + B_Sys[1,0] * u_Horiz[5,0] + B_Sys[1,1] * u_Horiz[5,1] + B_Sys[1,2] * u_Horiz[5,2] + B_Sys[1,3] * u_Horiz[5,3] + B_Sys[1,4] * u_Horiz[5,4] + B_Sys[1,5] * u_Horiz[5,5];
x_Pred[6,2] := A_Sys[2,0] * x_Pred[5,0] + A_Sys[2,1] * x_Pred[5,1] + A_Sys[2,2] * x_Pred[5,2] + A_Sys[2,3] * x_Pred[5,3] + A_Sys[2,4] * x_Pred[5,4] + A_Sys[2,5] * x_Pred[5,5] + A_Sys[2,6] * x_Pred[5,6] + A_Sys[2,7] * x_Pred[5,7] + B_Sys[2,0] * u_Horiz[5,0] + B_Sys[2,1] * u_Horiz[5,1] + B_Sys[2,2] * u_Horiz[5,2] + B_Sys[2,3] * u_Horiz[5,3] + B_Sys[2,4] * u_Horiz[5,4] + B_Sys[2,5] * u_Horiz[5,5];
x_Pred[6,3] := A_Sys[3,0] * x_Pred[5,0] + A_Sys[3,1] * x_Pred[5,1] + A_Sys[3,2] * x_Pred[5,2] + A_Sys[3,3] * x_Pred[5,3] + A_Sys[3,4] * x_Pred[5,4] + A_Sys[3,5] * x_Pred[5,5] + A_Sys[3,6] * x_Pred[5,6] + A_Sys[3,7] * x_Pred[5,7] + B_Sys[3,0] * u_Horiz[5,0] + B_Sys[3,1] * u_Horiz[5,1] + B_Sys[3,2] * u_Horiz[5,2] + B_Sys[3,3] * u_Horiz[5,3] + B_Sys[3,4] * u_Horiz[5,4] + B_Sys[3,5] * u_Horiz[5,5];
x_Pred[6,4] := A_Sys[4,0] * x_Pred[5,0] + A_Sys[4,1] * x_Pred[5,1] + A_Sys[4,2] * x_Pred[5,2] + A_Sys[4,3] * x_Pred[5,3] + A_Sys[4,4] * x_Pred[5,4] + A_Sys[4,5] * x_Pred[5,5] + A_Sys[4,6] * x_Pred[5,6] + A_Sys[4,7] * x_Pred[5,7] + B_Sys[4,0] * u_Horiz[5,0] + B_Sys[4,1] * u_Horiz[5,1] + B_Sys[4,2] * u_Horiz[5,2] + B_Sys[4,3] * u_Horiz[5,3] + B_Sys[4,4] * u_Horiz[5,4] + B_Sys[4,5] * u_Horiz[5,5];
x_Pred[6,5] := A_Sys[5,0] * x_Pred[5,0] + A_Sys[5,1] * x_Pred[5,1] + A_Sys[5,2] * x_Pred[5,2] + A_Sys[5,3] * x_Pred[5,3] + A_Sys[5,4] * x_Pred[5,4] + A_Sys[5,5] * x_Pred[5,5] + A_Sys[5,6] * x_Pred[5,6] + A_Sys[5,7] * x_Pred[5,7] + B_Sys[5,0] * u_Horiz[5,0] + B_Sys[5,1] * u_Horiz[5,1] + B_Sys[5,2] * u_Horiz[5,2] + B_Sys[5,3] * u_Horiz[5,3] + B_Sys[5,4] * u_Horiz[5,4] + B_Sys[5,5] * u_Horiz[5,5];
x_Pred[6,6] := A_Sys[6,0] * x_Pred[5,0] + A_Sys[6,1] * x_Pred[5,1] + A_Sys[6,2] * x_Pred[5,2] + A_Sys[6,3] * x_Pred[5,3] + A_Sys[6,4] * x_Pred[5,4] + A_Sys[6,5] * x_Pred[5,5] + A_Sys[6,6] * x_Pred[5,6] + A_Sys[6,7] * x_Pred[5,7] + B_Sys[6,0] * u_Horiz[5,0] + B_Sys[6,1] * u_Horiz[5,1] + B_Sys[6,2] * u_Horiz[5,2] + B_Sys[6,3] * u_Horiz[5,3] + B_Sys[6,4] * u_Horiz[5,4] + B_Sys[6,5] * u_Horiz[5,5];
x_Pred[6,7] := A_Sys[7,0] * x_Pred[5,0] + A_Sys[7,1] * x_Pred[5,1] + A_Sys[7,2] * x_Pred[5,2] + A_Sys[7,3] * x_Pred[5,3] + A_Sys[7,4] * x_Pred[5,4] + A_Sys[7,5] * x_Pred[5,5] + A_Sys[7,6] * x_Pred[5,6] + A_Sys[7,7] * x_Pred[5,7] + B_Sys[7,0] * u_Horiz[5,0] + B_Sys[7,1] * u_Horiz[5,1] + B_Sys[7,2] * u_Horiz[5,2] + B_Sys[7,3] * u_Horiz[5,3] + B_Sys[7,4] * u_Horiz[5,4] + B_Sys[7,5] * u_Horiz[5,5];
arrMpcErr[5,0] := x_Pred[5,0] - x_Ref[0];
arrMpcErr[5,1] := x_Pred[5,1] - x_Ref[1];
arrMpcErr[5,2] := x_Pred[5,2] - x_Ref[2];
arrMpcErr[5,3] := x_Pred[5,3] - x_Ref[3];
arrMpcErr[5,4] := x_Pred[5,4] - x_Ref[4];
arrMpcErr[5,5] := x_Pred[5,5] - x_Ref[5];
arrMpcErr[5,6] := x_Pred[5,6] - x_Ref[6];
arrMpcErr[5,7] := x_Pred[5,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[5,0] * Q_MPC[0,0] * arrMpcErr[5,0] + arrMpcErr[5,1] * Q_MPC[1,1] * arrMpcErr[5,1] + arrMpcErr[5,2] * Q_MPC[2,2] * arrMpcErr[5,2] + arrMpcErr[5,3] * Q_MPC[3,3] * arrMpcErr[5,3] + arrMpcErr[5,4] * Q_MPC[4,4] * arrMpcErr[5,4] + arrMpcErr[5,5] * Q_MPC[5,5] * arrMpcErr[5,5] + arrMpcErr[5,6] * Q_MPC[6,6] * arrMpcErr[5,6] + arrMpcErr[5,7] * Q_MPC[7,7] * arrMpcErr[5,7] + 2.0 * arrMpcErr[5,4] * Q_MPC[4,5] * arrMpcErr[5,5] + u_Horiz[5,0] * R_MPC[0,0] * u_Horiz[5,0] + u_Horiz[5,1] * R_MPC[1,1] * u_Horiz[5,1] + u_Horiz[5,2] * R_MPC[2,2] * u_Horiz[5,2] + u_Horiz[5,3] * R_MPC[3,3] * u_Horiz[5,3] + u_Horiz[5,4] * R_MPC[4,4] * u_Horiz[5,4] + u_Horiz[5,5] * R_MPC[5,5] * u_Horiz[5,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=6 -> k=7 --- *)
x_Pred[7,0] := A_Sys[0,0] * x_Pred[6,0] + A_Sys[0,1] * x_Pred[6,1] + A_Sys[0,2] * x_Pred[6,2] + A_Sys[0,3] * x_Pred[6,3] + A_Sys[0,4] * x_Pred[6,4] + A_Sys[0,5] * x_Pred[6,5] + A_Sys[0,6] * x_Pred[6,6] + A_Sys[0,7] * x_Pred[6,7] + B_Sys[0,0] * u_Horiz[6,0] + B_Sys[0,1] * u_Horiz[6,1] + B_Sys[0,2] * u_Horiz[6,2] + B_Sys[0,3] * u_Horiz[6,3] + B_Sys[0,4] * u_Horiz[6,4] + B_Sys[0,5] * u_Horiz[6,5];
x_Pred[7,1] := A_Sys[1,0] * x_Pred[6,0] + A_Sys[1,1] * x_Pred[6,1] + A_Sys[1,2] * x_Pred[6,2] + A_Sys[1,3] * x_Pred[6,3] + A_Sys[1,4] * x_Pred[6,4] + A_Sys[1,5] * x_Pred[6,5] + A_Sys[1,6] * x_Pred[6,6] + A_Sys[1,7] * x_Pred[6,7] + B_Sys[1,0] * u_Horiz[6,0] + B_Sys[1,1] * u_Horiz[6,1] + B_Sys[1,2] * u_Horiz[6,2] + B_Sys[1,3] * u_Horiz[6,3] + B_Sys[1,4] * u_Horiz[6,4] + B_Sys[1,5] * u_Horiz[6,5];
x_Pred[7,2] := A_Sys[2,0] * x_Pred[6,0] + A_Sys[2,1] * x_Pred[6,1] + A_Sys[2,2] * x_Pred[6,2] + A_Sys[2,3] * x_Pred[6,3] + A_Sys[2,4] * x_Pred[6,4] + A_Sys[2,5] * x_Pred[6,5] + A_Sys[2,6] * x_Pred[6,6] + A_Sys[2,7] * x_Pred[6,7] + B_Sys[2,0] * u_Horiz[6,0] + B_Sys[2,1] * u_Horiz[6,1] + B_Sys[2,2] * u_Horiz[6,2] + B_Sys[2,3] * u_Horiz[6,3] + B_Sys[2,4] * u_Horiz[6,4] + B_Sys[2,5] * u_Horiz[6,5];
x_Pred[7,3] := A_Sys[3,0] * x_Pred[6,0] + A_Sys[3,1] * x_Pred[6,1] + A_Sys[3,2] * x_Pred[6,2] + A_Sys[3,3] * x_Pred[6,3] + A_Sys[3,4] * x_Pred[6,4] + A_Sys[3,5] * x_Pred[6,5] + A_Sys[3,6] * x_Pred[6,6] + A_Sys[3,7] * x_Pred[6,7] + B_Sys[3,0] * u_Horiz[6,0] + B_Sys[3,1] * u_Horiz[6,1] + B_Sys[3,2] * u_Horiz[6,2] + B_Sys[3,3] * u_Horiz[6,3] + B_Sys[3,4] * u_Horiz[6,4] + B_Sys[3,5] * u_Horiz[6,5];
x_Pred[7,4] := A_Sys[4,0] * x_Pred[6,0] + A_Sys[4,1] * x_Pred[6,1] + A_Sys[4,2] * x_Pred[6,2] + A_Sys[4,3] * x_Pred[6,3] + A_Sys[4,4] * x_Pred[6,4] + A_Sys[4,5] * x_Pred[6,5] + A_Sys[4,6] * x_Pred[6,6] + A_Sys[4,7] * x_Pred[6,7] + B_Sys[4,0] * u_Horiz[6,0] + B_Sys[4,1] * u_Horiz[6,1] + B_Sys[4,2] * u_Horiz[6,2] + B_Sys[4,3] * u_Horiz[6,3] + B_Sys[4,4] * u_Horiz[6,4] + B_Sys[4,5] * u_Horiz[6,5];
x_Pred[7,5] := A_Sys[5,0] * x_Pred[6,0] + A_Sys[5,1] * x_Pred[6,1] + A_Sys[5,2] * x_Pred[6,2] + A_Sys[5,3] * x_Pred[6,3] + A_Sys[5,4] * x_Pred[6,4] + A_Sys[5,5] * x_Pred[6,5] + A_Sys[5,6] * x_Pred[6,6] + A_Sys[5,7] * x_Pred[6,7] + B_Sys[5,0] * u_Horiz[6,0] + B_Sys[5,1] * u_Horiz[6,1] + B_Sys[5,2] * u_Horiz[6,2] + B_Sys[5,3] * u_Horiz[6,3] + B_Sys[5,4] * u_Horiz[6,4] + B_Sys[5,5] * u_Horiz[6,5];
x_Pred[7,6] := A_Sys[6,0] * x_Pred[6,0] + A_Sys[6,1] * x_Pred[6,1] + A_Sys[6,2] * x_Pred[6,2] + A_Sys[6,3] * x_Pred[6,3] + A_Sys[6,4] * x_Pred[6,4] + A_Sys[6,5] * x_Pred[6,5] + A_Sys[6,6] * x_Pred[6,6] + A_Sys[6,7] * x_Pred[6,7] + B_Sys[6,0] * u_Horiz[6,0] + B_Sys[6,1] * u_Horiz[6,1] + B_Sys[6,2] * u_Horiz[6,2] + B_Sys[6,3] * u_Horiz[6,3] + B_Sys[6,4] * u_Horiz[6,4] + B_Sys[6,5] * u_Horiz[6,5];
x_Pred[7,7] := A_Sys[7,0] * x_Pred[6,0] + A_Sys[7,1] * x_Pred[6,1] + A_Sys[7,2] * x_Pred[6,2] + A_Sys[7,3] * x_Pred[6,3] + A_Sys[7,4] * x_Pred[6,4] + A_Sys[7,5] * x_Pred[6,5] + A_Sys[7,6] * x_Pred[6,6] + A_Sys[7,7] * x_Pred[6,7] + B_Sys[7,0] * u_Horiz[6,0] + B_Sys[7,1] * u_Horiz[6,1] + B_Sys[7,2] * u_Horiz[6,2] + B_Sys[7,3] * u_Horiz[6,3] + B_Sys[7,4] * u_Horiz[6,4] + B_Sys[7,5] * u_Horiz[6,5];
arrMpcErr[6,0] := x_Pred[6,0] - x_Ref[0];
arrMpcErr[6,1] := x_Pred[6,1] - x_Ref[1];
arrMpcErr[6,2] := x_Pred[6,2] - x_Ref[2];
arrMpcErr[6,3] := x_Pred[6,3] - x_Ref[3];
arrMpcErr[6,4] := x_Pred[6,4] - x_Ref[4];
arrMpcErr[6,5] := x_Pred[6,5] - x_Ref[5];
arrMpcErr[6,6] := x_Pred[6,6] - x_Ref[6];
arrMpcErr[6,7] := x_Pred[6,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[6,0] * Q_MPC[0,0] * arrMpcErr[6,0] + arrMpcErr[6,1] * Q_MPC[1,1] * arrMpcErr[6,1] + arrMpcErr[6,2] * Q_MPC[2,2] * arrMpcErr[6,2] + arrMpcErr[6,3] * Q_MPC[3,3] * arrMpcErr[6,3] + arrMpcErr[6,4] * Q_MPC[4,4] * arrMpcErr[6,4] + arrMpcErr[6,5] * Q_MPC[5,5] * arrMpcErr[6,5] + arrMpcErr[6,6] * Q_MPC[6,6] * arrMpcErr[6,6] + arrMpcErr[6,7] * Q_MPC[7,7] * arrMpcErr[6,7] + 2.0 * arrMpcErr[6,4] * Q_MPC[4,5] * arrMpcErr[6,5] + u_Horiz[6,0] * R_MPC[0,0] * u_Horiz[6,0] + u_Horiz[6,1] * R_MPC[1,1] * u_Horiz[6,1] + u_Horiz[6,2] * R_MPC[2,2] * u_Horiz[6,2] + u_Horiz[6,3] * R_MPC[3,3] * u_Horiz[6,3] + u_Horiz[6,4] * R_MPC[4,4] * u_Horiz[6,4] + u_Horiz[6,5] * R_MPC[5,5] * u_Horiz[6,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=7 -> k=8 --- *)
x_Pred[8,0] := A_Sys[0,0] * x_Pred[7,0] + A_Sys[0,1] * x_Pred[7,1] + A_Sys[0,2] * x_Pred[7,2] + A_Sys[0,3] * x_Pred[7,3] + A_Sys[0,4] * x_Pred[7,4] + A_Sys[0,5] * x_Pred[7,5] + A_Sys[0,6] * x_Pred[7,6] + A_Sys[0,7] * x_Pred[7,7] + B_Sys[0,0] * u_Horiz[7,0] + B_Sys[0,1] * u_Horiz[7,1] + B_Sys[0,2] * u_Horiz[7,2] + B_Sys[0,3] * u_Horiz[7,3] + B_Sys[0,4] * u_Horiz[7,4] + B_Sys[0,5] * u_Horiz[7,5];
x_Pred[8,1] := A_Sys[1,0] * x_Pred[7,0] + A_Sys[1,1] * x_Pred[7,1] + A_Sys[1,2] * x_Pred[7,2] + A_Sys[1,3] * x_Pred[7,3] + A_Sys[1,4] * x_Pred[7,4] + A_Sys[1,5] * x_Pred[7,5] + A_Sys[1,6] * x_Pred[7,6] + A_Sys[1,7] * x_Pred[7,7] + B_Sys[1,0] * u_Horiz[7,0] + B_Sys[1,1] * u_Horiz[7,1] + B_Sys[1,2] * u_Horiz[7,2] + B_Sys[1,3] * u_Horiz[7,3] + B_Sys[1,4] * u_Horiz[7,4] + B_Sys[1,5] * u_Horiz[7,5];
x_Pred[8,2] := A_Sys[2,0] * x_Pred[7,0] + A_Sys[2,1] * x_Pred[7,1] + A_Sys[2,2] * x_Pred[7,2] + A_Sys[2,3] * x_Pred[7,3] + A_Sys[2,4] * x_Pred[7,4] + A_Sys[2,5] * x_Pred[7,5] + A_Sys[2,6] * x_Pred[7,6] + A_Sys[2,7] * x_Pred[7,7] + B_Sys[2,0] * u_Horiz[7,0] + B_Sys[2,1] * u_Horiz[7,1] + B_Sys[2,2] * u_Horiz[7,2] + B_Sys[2,3] * u_Horiz[7,3] + B_Sys[2,4] * u_Horiz[7,4] + B_Sys[2,5] * u_Horiz[7,5];
x_Pred[8,3] := A_Sys[3,0] * x_Pred[7,0] + A_Sys[3,1] * x_Pred[7,1] + A_Sys[3,2] * x_Pred[7,2] + A_Sys[3,3] * x_Pred[7,3] + A_Sys[3,4] * x_Pred[7,4] + A_Sys[3,5] * x_Pred[7,5] + A_Sys[3,6] * x_Pred[7,6] + A_Sys[3,7] * x_Pred[7,7] + B_Sys[3,0] * u_Horiz[7,0] + B_Sys[3,1] * u_Horiz[7,1] + B_Sys[3,2] * u_Horiz[7,2] + B_Sys[3,3] * u_Horiz[7,3] + B_Sys[3,4] * u_Horiz[7,4] + B_Sys[3,5] * u_Horiz[7,5];
x_Pred[8,4] := A_Sys[4,0] * x_Pred[7,0] + A_Sys[4,1] * x_Pred[7,1] + A_Sys[4,2] * x_Pred[7,2] + A_Sys[4,3] * x_Pred[7,3] + A_Sys[4,4] * x_Pred[7,4] + A_Sys[4,5] * x_Pred[7,5] + A_Sys[4,6] * x_Pred[7,6] + A_Sys[4,7] * x_Pred[7,7] + B_Sys[4,0] * u_Horiz[7,0] + B_Sys[4,1] * u_Horiz[7,1] + B_Sys[4,2] * u_Horiz[7,2] + B_Sys[4,3] * u_Horiz[7,3] + B_Sys[4,4] * u_Horiz[7,4] + B_Sys[4,5] * u_Horiz[7,5];
x_Pred[8,5] := A_Sys[5,0] * x_Pred[7,0] + A_Sys[5,1] * x_Pred[7,1] + A_Sys[5,2] * x_Pred[7,2] + A_Sys[5,3] * x_Pred[7,3] + A_Sys[5,4] * x_Pred[7,4] + A_Sys[5,5] * x_Pred[7,5] + A_Sys[5,6] * x_Pred[7,6] + A_Sys[5,7] * x_Pred[7,7] + B_Sys[5,0] * u_Horiz[7,0] + B_Sys[5,1] * u_Horiz[7,1] + B_Sys[5,2] * u_Horiz[7,2] + B_Sys[5,3] * u_Horiz[7,3] + B_Sys[5,4] * u_Horiz[7,4] + B_Sys[5,5] * u_Horiz[7,5];
x_Pred[8,6] := A_Sys[6,0] * x_Pred[7,0] + A_Sys[6,1] * x_Pred[7,1] + A_Sys[6,2] * x_Pred[7,2] + A_Sys[6,3] * x_Pred[7,3] + A_Sys[6,4] * x_Pred[7,4] + A_Sys[6,5] * x_Pred[7,5] + A_Sys[6,6] * x_Pred[7,6] + A_Sys[6,7] * x_Pred[7,7] + B_Sys[6,0] * u_Horiz[7,0] + B_Sys[6,1] * u_Horiz[7,1] + B_Sys[6,2] * u_Horiz[7,2] + B_Sys[6,3] * u_Horiz[7,3] + B_Sys[6,4] * u_Horiz[7,4] + B_Sys[6,5] * u_Horiz[7,5];
x_Pred[8,7] := A_Sys[7,0] * x_Pred[7,0] + A_Sys[7,1] * x_Pred[7,1] + A_Sys[7,2] * x_Pred[7,2] + A_Sys[7,3] * x_Pred[7,3] + A_Sys[7,4] * x_Pred[7,4] + A_Sys[7,5] * x_Pred[7,5] + A_Sys[7,6] * x_Pred[7,6] + A_Sys[7,7] * x_Pred[7,7] + B_Sys[7,0] * u_Horiz[7,0] + B_Sys[7,1] * u_Horiz[7,1] + B_Sys[7,2] * u_Horiz[7,2] + B_Sys[7,3] * u_Horiz[7,3] + B_Sys[7,4] * u_Horiz[7,4] + B_Sys[7,5] * u_Horiz[7,5];
arrMpcErr[7,0] := x_Pred[7,0] - x_Ref[0];
arrMpcErr[7,1] := x_Pred[7,1] - x_Ref[1];
arrMpcErr[7,2] := x_Pred[7,2] - x_Ref[2];
arrMpcErr[7,3] := x_Pred[7,3] - x_Ref[3];
arrMpcErr[7,4] := x_Pred[7,4] - x_Ref[4];
arrMpcErr[7,5] := x_Pred[7,5] - x_Ref[5];
arrMpcErr[7,6] := x_Pred[7,6] - x_Ref[6];
arrMpcErr[7,7] := x_Pred[7,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[7,0] * Q_MPC[0,0] * arrMpcErr[7,0] + arrMpcErr[7,1] * Q_MPC[1,1] * arrMpcErr[7,1] + arrMpcErr[7,2] * Q_MPC[2,2] * arrMpcErr[7,2] + arrMpcErr[7,3] * Q_MPC[3,3] * arrMpcErr[7,3] + arrMpcErr[7,4] * Q_MPC[4,4] * arrMpcErr[7,4] + arrMpcErr[7,5] * Q_MPC[5,5] * arrMpcErr[7,5] + arrMpcErr[7,6] * Q_MPC[6,6] * arrMpcErr[7,6] + arrMpcErr[7,7] * Q_MPC[7,7] * arrMpcErr[7,7] + 2.0 * arrMpcErr[7,4] * Q_MPC[4,5] * arrMpcErr[7,5] + u_Horiz[7,0] * R_MPC[0,0] * u_Horiz[7,0] + u_Horiz[7,1] * R_MPC[1,1] * u_Horiz[7,1] + u_Horiz[7,2] * R_MPC[2,2] * u_Horiz[7,2] + u_Horiz[7,3] * R_MPC[3,3] * u_Horiz[7,3] + u_Horiz[7,4] * R_MPC[4,4] * u_Horiz[7,4] + u_Horiz[7,5] * R_MPC[5,5] * u_Horiz[7,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Terminal Riccati Cost Step k=8 --- *)
arrMpcErr[8,0] := x_Pred[8,0] - x_Ref[0];
arrMpcErr[8,1] := x_Pred[8,1] - x_Ref[1];
arrMpcErr[8,2] := x_Pred[8,2] - x_Ref[2];
arrMpcErr[8,3] := x_Pred[8,3] - x_Ref[3];
arrMpcErr[8,4] := x_Pred[8,4] - x_Ref[4];
arrMpcErr[8,5] := x_Pred[8,5] - x_Ref[5];
arrMpcErr[8,6] := x_Pred[8,6] - x_Ref[6];
arrMpcErr[8,7] := x_Pred[8,7] - x_Ref[7];
rMpcTermCost := arrMpcErr[8,0] * P_MPC[0,0] * arrMpcErr[8,0] + arrMpcErr[8,1] * P_MPC[1,1] * arrMpcErr[8,1] + arrMpcErr[8,2] * P_MPC[2,2] * arrMpcErr[8,2] + arrMpcErr[8,3] * P_MPC[3,3] * arrMpcErr[8,3] + arrMpcErr[8,4] * P_MPC[4,4] * arrMpcErr[8,4] + arrMpcErr[8,5] * P_MPC[5,5] * arrMpcErr[8,5] + arrMpcErr[8,6] * P_MPC[6,6] * arrMpcErr[8,6] + arrMpcErr[8,7] * P_MPC[7,7] * arrMpcErr[8,7] + 2.0 * arrMpcErr[8,4] * P_MPC[4,5] * arrMpcErr[8,5];
rMpcCostCurr := rMpcCostCurr + rMpcTermCost;

(* --- Pass 2 Backward Adjoint Costate & Gradient Evaluation --- *)
lambda_Costate[8,0] := P_MPC[0,0] * arrMpcErr[8,0] + P_MPC[0,1] * arrMpcErr[8,1] + P_MPC[0,2] * arrMpcErr[8,2] + P_MPC[0,3] * arrMpcErr[8,3] + P_MPC[0,4] * arrMpcErr[8,4] + P_MPC[0,5] * arrMpcErr[8,5] + P_MPC[0,6] * arrMpcErr[8,6] + P_MPC[0,7] * arrMpcErr[8,7];
lambda_Costate[8,1] := P_MPC[1,0] * arrMpcErr[8,0] + P_MPC[1,1] * arrMpcErr[8,1] + P_MPC[1,2] * arrMpcErr[8,2] + P_MPC[1,3] * arrMpcErr[8,3] + P_MPC[1,4] * arrMpcErr[8,4] + P_MPC[1,5] * arrMpcErr[8,5] + P_MPC[1,6] * arrMpcErr[8,6] + P_MPC[1,7] * arrMpcErr[8,7];
lambda_Costate[8,2] := P_MPC[2,0] * arrMpcErr[8,0] + P_MPC[2,1] * arrMpcErr[8,1] + P_MPC[2,2] * arrMpcErr[8,2] + P_MPC[2,3] * arrMpcErr[8,3] + P_MPC[2,4] * arrMpcErr[8,4] + P_MPC[2,5] * arrMpcErr[8,5] + P_MPC[2,6] * arrMpcErr[8,6] + P_MPC[2,7] * arrMpcErr[8,7];
lambda_Costate[8,3] := P_MPC[3,0] * arrMpcErr[8,0] + P_MPC[3,1] * arrMpcErr[8,1] + P_MPC[3,2] * arrMpcErr[8,2] + P_MPC[3,3] * arrMpcErr[8,3] + P_MPC[3,4] * arrMpcErr[8,4] + P_MPC[3,5] * arrMpcErr[8,5] + P_MPC[3,6] * arrMpcErr[8,6] + P_MPC[3,7] * arrMpcErr[8,7];
lambda_Costate[8,4] := P_MPC[4,0] * arrMpcErr[8,0] + P_MPC[4,1] * arrMpcErr[8,1] + P_MPC[4,2] * arrMpcErr[8,2] + P_MPC[4,3] * arrMpcErr[8,3] + P_MPC[4,4] * arrMpcErr[8,4] + P_MPC[4,5] * arrMpcErr[8,5] + P_MPC[4,6] * arrMpcErr[8,6] + P_MPC[4,7] * arrMpcErr[8,7];
lambda_Costate[8,5] := P_MPC[5,0] * arrMpcErr[8,0] + P_MPC[5,1] * arrMpcErr[8,1] + P_MPC[5,2] * arrMpcErr[8,2] + P_MPC[5,3] * arrMpcErr[8,3] + P_MPC[5,4] * arrMpcErr[8,4] + P_MPC[5,5] * arrMpcErr[8,5] + P_MPC[5,6] * arrMpcErr[8,6] + P_MPC[5,7] * arrMpcErr[8,7];
lambda_Costate[8,6] := P_MPC[6,0] * arrMpcErr[8,0] + P_MPC[6,1] * arrMpcErr[8,1] + P_MPC[6,2] * arrMpcErr[8,2] + P_MPC[6,3] * arrMpcErr[8,3] + P_MPC[6,4] * arrMpcErr[8,4] + P_MPC[6,5] * arrMpcErr[8,5] + P_MPC[6,6] * arrMpcErr[8,6] + P_MPC[6,7] * arrMpcErr[8,7];
lambda_Costate[8,7] := P_MPC[7,0] * arrMpcErr[8,0] + P_MPC[7,1] * arrMpcErr[8,1] + P_MPC[7,2] * arrMpcErr[8,2] + P_MPC[7,3] * arrMpcErr[8,3] + P_MPC[7,4] * arrMpcErr[8,4] + P_MPC[7,5] * arrMpcErr[8,5] + P_MPC[7,6] * arrMpcErr[8,6] + P_MPC[7,7] * arrMpcErr[8,7];

(* Pass 2 Backward Costate & Control Gradient at k=7 *)
lambda_Costate[7,0] := Q_MPC[0,0] * arrMpcErr[7,0] + Q_MPC[0,1] * arrMpcErr[7,1] + Q_MPC[0,2] * arrMpcErr[7,2] + Q_MPC[0,3] * arrMpcErr[7,3] + Q_MPC[0,4] * arrMpcErr[7,4] + Q_MPC[0,5] * arrMpcErr[7,5] + Q_MPC[0,6] * arrMpcErr[7,6] + Q_MPC[0,7] * arrMpcErr[7,7] + A_Sys[0,0] * lambda_Costate[8,0] + A_Sys[1,0] * lambda_Costate[8,1] + A_Sys[2,0] * lambda_Costate[8,2] + A_Sys[3,0] * lambda_Costate[8,3] + A_Sys[4,0] * lambda_Costate[8,4] + A_Sys[5,0] * lambda_Costate[8,5] + A_Sys[6,0] * lambda_Costate[8,6] + A_Sys[7,0] * lambda_Costate[8,7];
lambda_Costate[7,1] := Q_MPC[1,0] * arrMpcErr[7,0] + Q_MPC[1,1] * arrMpcErr[7,1] + Q_MPC[1,2] * arrMpcErr[7,2] + Q_MPC[1,3] * arrMpcErr[7,3] + Q_MPC[1,4] * arrMpcErr[7,4] + Q_MPC[1,5] * arrMpcErr[7,5] + Q_MPC[1,6] * arrMpcErr[7,6] + Q_MPC[1,7] * arrMpcErr[7,7] + A_Sys[0,1] * lambda_Costate[8,0] + A_Sys[1,1] * lambda_Costate[8,1] + A_Sys[2,1] * lambda_Costate[8,2] + A_Sys[3,1] * lambda_Costate[8,3] + A_Sys[4,1] * lambda_Costate[8,4] + A_Sys[5,1] * lambda_Costate[8,5] + A_Sys[6,1] * lambda_Costate[8,6] + A_Sys[7,1] * lambda_Costate[8,7];
lambda_Costate[7,2] := Q_MPC[2,0] * arrMpcErr[7,0] + Q_MPC[2,1] * arrMpcErr[7,1] + Q_MPC[2,2] * arrMpcErr[7,2] + Q_MPC[2,3] * arrMpcErr[7,3] + Q_MPC[2,4] * arrMpcErr[7,4] + Q_MPC[2,5] * arrMpcErr[7,5] + Q_MPC[2,6] * arrMpcErr[7,6] + Q_MPC[2,7] * arrMpcErr[7,7] + A_Sys[0,2] * lambda_Costate[8,0] + A_Sys[1,2] * lambda_Costate[8,1] + A_Sys[2,2] * lambda_Costate[8,2] + A_Sys[3,2] * lambda_Costate[8,3] + A_Sys[4,2] * lambda_Costate[8,4] + A_Sys[5,2] * lambda_Costate[8,5] + A_Sys[6,2] * lambda_Costate[8,6] + A_Sys[7,2] * lambda_Costate[8,7];
lambda_Costate[7,3] := Q_MPC[3,0] * arrMpcErr[7,0] + Q_MPC[3,1] * arrMpcErr[7,1] + Q_MPC[3,2] * arrMpcErr[7,2] + Q_MPC[3,3] * arrMpcErr[7,3] + Q_MPC[3,4] * arrMpcErr[7,4] + Q_MPC[3,5] * arrMpcErr[7,5] + Q_MPC[3,6] * arrMpcErr[7,6] + Q_MPC[3,7] * arrMpcErr[7,7] + A_Sys[0,3] * lambda_Costate[8,0] + A_Sys[1,3] * lambda_Costate[8,1] + A_Sys[2,3] * lambda_Costate[8,2] + A_Sys[3,3] * lambda_Costate[8,3] + A_Sys[4,3] * lambda_Costate[8,4] + A_Sys[5,3] * lambda_Costate[8,5] + A_Sys[6,3] * lambda_Costate[8,6] + A_Sys[7,3] * lambda_Costate[8,7];
lambda_Costate[7,4] := Q_MPC[4,0] * arrMpcErr[7,0] + Q_MPC[4,1] * arrMpcErr[7,1] + Q_MPC[4,2] * arrMpcErr[7,2] + Q_MPC[4,3] * arrMpcErr[7,3] + Q_MPC[4,4] * arrMpcErr[7,4] + Q_MPC[4,5] * arrMpcErr[7,5] + Q_MPC[4,6] * arrMpcErr[7,6] + Q_MPC[4,7] * arrMpcErr[7,7] + A_Sys[0,4] * lambda_Costate[8,0] + A_Sys[1,4] * lambda_Costate[8,1] + A_Sys[2,4] * lambda_Costate[8,2] + A_Sys[3,4] * lambda_Costate[8,3] + A_Sys[4,4] * lambda_Costate[8,4] + A_Sys[5,4] * lambda_Costate[8,5] + A_Sys[6,4] * lambda_Costate[8,6] + A_Sys[7,4] * lambda_Costate[8,7];
lambda_Costate[7,5] := Q_MPC[5,0] * arrMpcErr[7,0] + Q_MPC[5,1] * arrMpcErr[7,1] + Q_MPC[5,2] * arrMpcErr[7,2] + Q_MPC[5,3] * arrMpcErr[7,3] + Q_MPC[5,4] * arrMpcErr[7,4] + Q_MPC[5,5] * arrMpcErr[7,5] + Q_MPC[5,6] * arrMpcErr[7,6] + Q_MPC[5,7] * arrMpcErr[7,7] + A_Sys[0,5] * lambda_Costate[8,0] + A_Sys[1,5] * lambda_Costate[8,1] + A_Sys[2,5] * lambda_Costate[8,2] + A_Sys[3,5] * lambda_Costate[8,3] + A_Sys[4,5] * lambda_Costate[8,4] + A_Sys[5,5] * lambda_Costate[8,5] + A_Sys[6,5] * lambda_Costate[8,6] + A_Sys[7,5] * lambda_Costate[8,7];
lambda_Costate[7,6] := Q_MPC[6,0] * arrMpcErr[7,0] + Q_MPC[6,1] * arrMpcErr[7,1] + Q_MPC[6,2] * arrMpcErr[7,2] + Q_MPC[6,3] * arrMpcErr[7,3] + Q_MPC[6,4] * arrMpcErr[7,4] + Q_MPC[6,5] * arrMpcErr[7,5] + Q_MPC[6,6] * arrMpcErr[7,6] + Q_MPC[6,7] * arrMpcErr[7,7] + A_Sys[0,6] * lambda_Costate[8,0] + A_Sys[1,6] * lambda_Costate[8,1] + A_Sys[2,6] * lambda_Costate[8,2] + A_Sys[3,6] * lambda_Costate[8,3] + A_Sys[4,6] * lambda_Costate[8,4] + A_Sys[5,6] * lambda_Costate[8,5] + A_Sys[6,6] * lambda_Costate[8,6] + A_Sys[7,6] * lambda_Costate[8,7];
lambda_Costate[7,7] := Q_MPC[7,0] * arrMpcErr[7,0] + Q_MPC[7,1] * arrMpcErr[7,1] + Q_MPC[7,2] * arrMpcErr[7,2] + Q_MPC[7,3] * arrMpcErr[7,3] + Q_MPC[7,4] * arrMpcErr[7,4] + Q_MPC[7,5] * arrMpcErr[7,5] + Q_MPC[7,6] * arrMpcErr[7,6] + Q_MPC[7,7] * arrMpcErr[7,7] + A_Sys[0,7] * lambda_Costate[8,0] + A_Sys[1,7] * lambda_Costate[8,1] + A_Sys[2,7] * lambda_Costate[8,2] + A_Sys[3,7] * lambda_Costate[8,3] + A_Sys[4,7] * lambda_Costate[8,4] + A_Sys[5,7] * lambda_Costate[8,5] + A_Sys[6,7] * lambda_Costate[8,6] + A_Sys[7,7] * lambda_Costate[8,7];
arrMpcGrad[7,0] := R_MPC[0,0] * u_Horiz[7,0] + B_Sys[0,0] * lambda_Costate[8,0] + B_Sys[1,0] * lambda_Costate[8,1] + B_Sys[2,0] * lambda_Costate[8,2] + B_Sys[3,0] * lambda_Costate[8,3] + B_Sys[4,0] * lambda_Costate[8,4] + B_Sys[5,0] * lambda_Costate[8,5] + B_Sys[6,0] * lambda_Costate[8,6] + B_Sys[7,0] * lambda_Costate[8,7];
arrMpcGrad[7,1] := R_MPC[1,1] * u_Horiz[7,1] + B_Sys[0,1] * lambda_Costate[8,0] + B_Sys[1,1] * lambda_Costate[8,1] + B_Sys[2,1] * lambda_Costate[8,2] + B_Sys[3,1] * lambda_Costate[8,3] + B_Sys[4,1] * lambda_Costate[8,4] + B_Sys[5,1] * lambda_Costate[8,5] + B_Sys[6,1] * lambda_Costate[8,6] + B_Sys[7,1] * lambda_Costate[8,7];
arrMpcGrad[7,2] := R_MPC[2,2] * u_Horiz[7,2] + B_Sys[0,2] * lambda_Costate[8,0] + B_Sys[1,2] * lambda_Costate[8,1] + B_Sys[2,2] * lambda_Costate[8,2] + B_Sys[3,2] * lambda_Costate[8,3] + B_Sys[4,2] * lambda_Costate[8,4] + B_Sys[5,2] * lambda_Costate[8,5] + B_Sys[6,2] * lambda_Costate[8,6] + B_Sys[7,2] * lambda_Costate[8,7];
arrMpcGrad[7,3] := R_MPC[3,3] * u_Horiz[7,3] + B_Sys[0,3] * lambda_Costate[8,0] + B_Sys[1,3] * lambda_Costate[8,1] + B_Sys[2,3] * lambda_Costate[8,2] + B_Sys[3,3] * lambda_Costate[8,3] + B_Sys[4,3] * lambda_Costate[8,4] + B_Sys[5,3] * lambda_Costate[8,5] + B_Sys[6,3] * lambda_Costate[8,6] + B_Sys[7,3] * lambda_Costate[8,7];
arrMpcGrad[7,4] := R_MPC[4,4] * u_Horiz[7,4] + B_Sys[0,4] * lambda_Costate[8,0] + B_Sys[1,4] * lambda_Costate[8,1] + B_Sys[2,4] * lambda_Costate[8,2] + B_Sys[3,4] * lambda_Costate[8,3] + B_Sys[4,4] * lambda_Costate[8,4] + B_Sys[5,4] * lambda_Costate[8,5] + B_Sys[6,4] * lambda_Costate[8,6] + B_Sys[7,4] * lambda_Costate[8,7];
arrMpcGrad[7,5] := R_MPC[5,5] * u_Horiz[7,5] + B_Sys[0,5] * lambda_Costate[8,0] + B_Sys[1,5] * lambda_Costate[8,1] + B_Sys[2,5] * lambda_Costate[8,2] + B_Sys[3,5] * lambda_Costate[8,3] + B_Sys[4,5] * lambda_Costate[8,4] + B_Sys[5,5] * lambda_Costate[8,5] + B_Sys[6,5] * lambda_Costate[8,6] + B_Sys[7,5] * lambda_Costate[8,7];

(* Pass 2 Backward Costate & Control Gradient at k=6 *)
lambda_Costate[6,0] := Q_MPC[0,0] * arrMpcErr[6,0] + Q_MPC[0,1] * arrMpcErr[6,1] + Q_MPC[0,2] * arrMpcErr[6,2] + Q_MPC[0,3] * arrMpcErr[6,3] + Q_MPC[0,4] * arrMpcErr[6,4] + Q_MPC[0,5] * arrMpcErr[6,5] + Q_MPC[0,6] * arrMpcErr[6,6] + Q_MPC[0,7] * arrMpcErr[6,7] + A_Sys[0,0] * lambda_Costate[7,0] + A_Sys[1,0] * lambda_Costate[7,1] + A_Sys[2,0] * lambda_Costate[7,2] + A_Sys[3,0] * lambda_Costate[7,3] + A_Sys[4,0] * lambda_Costate[7,4] + A_Sys[5,0] * lambda_Costate[7,5] + A_Sys[6,0] * lambda_Costate[7,6] + A_Sys[7,0] * lambda_Costate[7,7];
lambda_Costate[6,1] := Q_MPC[1,0] * arrMpcErr[6,0] + Q_MPC[1,1] * arrMpcErr[6,1] + Q_MPC[1,2] * arrMpcErr[6,2] + Q_MPC[1,3] * arrMpcErr[6,3] + Q_MPC[1,4] * arrMpcErr[6,4] + Q_MPC[1,5] * arrMpcErr[6,5] + Q_MPC[1,6] * arrMpcErr[6,6] + Q_MPC[1,7] * arrMpcErr[6,7] + A_Sys[0,1] * lambda_Costate[7,0] + A_Sys[1,1] * lambda_Costate[7,1] + A_Sys[2,1] * lambda_Costate[7,2] + A_Sys[3,1] * lambda_Costate[7,3] + A_Sys[4,1] * lambda_Costate[7,4] + A_Sys[5,1] * lambda_Costate[7,5] + A_Sys[6,1] * lambda_Costate[7,6] + A_Sys[7,1] * lambda_Costate[7,7];
lambda_Costate[6,2] := Q_MPC[2,0] * arrMpcErr[6,0] + Q_MPC[2,1] * arrMpcErr[6,1] + Q_MPC[2,2] * arrMpcErr[6,2] + Q_MPC[2,3] * arrMpcErr[6,3] + Q_MPC[2,4] * arrMpcErr[6,4] + Q_MPC[2,5] * arrMpcErr[6,5] + Q_MPC[2,6] * arrMpcErr[6,6] + Q_MPC[2,7] * arrMpcErr[6,7] + A_Sys[0,2] * lambda_Costate[7,0] + A_Sys[1,2] * lambda_Costate[7,1] + A_Sys[2,2] * lambda_Costate[7,2] + A_Sys[3,2] * lambda_Costate[7,3] + A_Sys[4,2] * lambda_Costate[7,4] + A_Sys[5,2] * lambda_Costate[7,5] + A_Sys[6,2] * lambda_Costate[7,6] + A_Sys[7,2] * lambda_Costate[7,7];
lambda_Costate[6,3] := Q_MPC[3,0] * arrMpcErr[6,0] + Q_MPC[3,1] * arrMpcErr[6,1] + Q_MPC[3,2] * arrMpcErr[6,2] + Q_MPC[3,3] * arrMpcErr[6,3] + Q_MPC[3,4] * arrMpcErr[6,4] + Q_MPC[3,5] * arrMpcErr[6,5] + Q_MPC[3,6] * arrMpcErr[6,6] + Q_MPC[3,7] * arrMpcErr[6,7] + A_Sys[0,3] * lambda_Costate[7,0] + A_Sys[1,3] * lambda_Costate[7,1] + A_Sys[2,3] * lambda_Costate[7,2] + A_Sys[3,3] * lambda_Costate[7,3] + A_Sys[4,3] * lambda_Costate[7,4] + A_Sys[5,3] * lambda_Costate[7,5] + A_Sys[6,3] * lambda_Costate[7,6] + A_Sys[7,3] * lambda_Costate[7,7];
lambda_Costate[6,4] := Q_MPC[4,0] * arrMpcErr[6,0] + Q_MPC[4,1] * arrMpcErr[6,1] + Q_MPC[4,2] * arrMpcErr[6,2] + Q_MPC[4,3] * arrMpcErr[6,3] + Q_MPC[4,4] * arrMpcErr[6,4] + Q_MPC[4,5] * arrMpcErr[6,5] + Q_MPC[4,6] * arrMpcErr[6,6] + Q_MPC[4,7] * arrMpcErr[6,7] + A_Sys[0,4] * lambda_Costate[7,0] + A_Sys[1,4] * lambda_Costate[7,1] + A_Sys[2,4] * lambda_Costate[7,2] + A_Sys[3,4] * lambda_Costate[7,3] + A_Sys[4,4] * lambda_Costate[7,4] + A_Sys[5,4] * lambda_Costate[7,5] + A_Sys[6,4] * lambda_Costate[7,6] + A_Sys[7,4] * lambda_Costate[7,7];
lambda_Costate[6,5] := Q_MPC[5,0] * arrMpcErr[6,0] + Q_MPC[5,1] * arrMpcErr[6,1] + Q_MPC[5,2] * arrMpcErr[6,2] + Q_MPC[5,3] * arrMpcErr[6,3] + Q_MPC[5,4] * arrMpcErr[6,4] + Q_MPC[5,5] * arrMpcErr[6,5] + Q_MPC[5,6] * arrMpcErr[6,6] + Q_MPC[5,7] * arrMpcErr[6,7] + A_Sys[0,5] * lambda_Costate[7,0] + A_Sys[1,5] * lambda_Costate[7,1] + A_Sys[2,5] * lambda_Costate[7,2] + A_Sys[3,5] * lambda_Costate[7,3] + A_Sys[4,5] * lambda_Costate[7,4] + A_Sys[5,5] * lambda_Costate[7,5] + A_Sys[6,5] * lambda_Costate[7,6] + A_Sys[7,5] * lambda_Costate[7,7];
lambda_Costate[6,6] := Q_MPC[6,0] * arrMpcErr[6,0] + Q_MPC[6,1] * arrMpcErr[6,1] + Q_MPC[6,2] * arrMpcErr[6,2] + Q_MPC[6,3] * arrMpcErr[6,3] + Q_MPC[6,4] * arrMpcErr[6,4] + Q_MPC[6,5] * arrMpcErr[6,5] + Q_MPC[6,6] * arrMpcErr[6,6] + Q_MPC[6,7] * arrMpcErr[6,7] + A_Sys[0,6] * lambda_Costate[7,0] + A_Sys[1,6] * lambda_Costate[7,1] + A_Sys[2,6] * lambda_Costate[7,2] + A_Sys[3,6] * lambda_Costate[7,3] + A_Sys[4,6] * lambda_Costate[7,4] + A_Sys[5,6] * lambda_Costate[7,5] + A_Sys[6,6] * lambda_Costate[7,6] + A_Sys[7,6] * lambda_Costate[7,7];
lambda_Costate[6,7] := Q_MPC[7,0] * arrMpcErr[6,0] + Q_MPC[7,1] * arrMpcErr[6,1] + Q_MPC[7,2] * arrMpcErr[6,2] + Q_MPC[7,3] * arrMpcErr[6,3] + Q_MPC[7,4] * arrMpcErr[6,4] + Q_MPC[7,5] * arrMpcErr[6,5] + Q_MPC[7,6] * arrMpcErr[6,6] + Q_MPC[7,7] * arrMpcErr[6,7] + A_Sys[0,7] * lambda_Costate[7,0] + A_Sys[1,7] * lambda_Costate[7,1] + A_Sys[2,7] * lambda_Costate[7,2] + A_Sys[3,7] * lambda_Costate[7,3] + A_Sys[4,7] * lambda_Costate[7,4] + A_Sys[5,7] * lambda_Costate[7,5] + A_Sys[6,7] * lambda_Costate[7,6] + A_Sys[7,7] * lambda_Costate[7,7];
arrMpcGrad[6,0] := R_MPC[0,0] * u_Horiz[6,0] + B_Sys[0,0] * lambda_Costate[7,0] + B_Sys[1,0] * lambda_Costate[7,1] + B_Sys[2,0] * lambda_Costate[7,2] + B_Sys[3,0] * lambda_Costate[7,3] + B_Sys[4,0] * lambda_Costate[7,4] + B_Sys[5,0] * lambda_Costate[7,5] + B_Sys[6,0] * lambda_Costate[7,6] + B_Sys[7,0] * lambda_Costate[7,7];
arrMpcGrad[6,1] := R_MPC[1,1] * u_Horiz[6,1] + B_Sys[0,1] * lambda_Costate[7,0] + B_Sys[1,1] * lambda_Costate[7,1] + B_Sys[2,1] * lambda_Costate[7,2] + B_Sys[3,1] * lambda_Costate[7,3] + B_Sys[4,1] * lambda_Costate[7,4] + B_Sys[5,1] * lambda_Costate[7,5] + B_Sys[6,1] * lambda_Costate[7,6] + B_Sys[7,1] * lambda_Costate[7,7];
arrMpcGrad[6,2] := R_MPC[2,2] * u_Horiz[6,2] + B_Sys[0,2] * lambda_Costate[7,0] + B_Sys[1,2] * lambda_Costate[7,1] + B_Sys[2,2] * lambda_Costate[7,2] + B_Sys[3,2] * lambda_Costate[7,3] + B_Sys[4,2] * lambda_Costate[7,4] + B_Sys[5,2] * lambda_Costate[7,5] + B_Sys[6,2] * lambda_Costate[7,6] + B_Sys[7,2] * lambda_Costate[7,7];
arrMpcGrad[6,3] := R_MPC[3,3] * u_Horiz[6,3] + B_Sys[0,3] * lambda_Costate[7,0] + B_Sys[1,3] * lambda_Costate[7,1] + B_Sys[2,3] * lambda_Costate[7,2] + B_Sys[3,3] * lambda_Costate[7,3] + B_Sys[4,3] * lambda_Costate[7,4] + B_Sys[5,3] * lambda_Costate[7,5] + B_Sys[6,3] * lambda_Costate[7,6] + B_Sys[7,3] * lambda_Costate[7,7];
arrMpcGrad[6,4] := R_MPC[4,4] * u_Horiz[6,4] + B_Sys[0,4] * lambda_Costate[7,0] + B_Sys[1,4] * lambda_Costate[7,1] + B_Sys[2,4] * lambda_Costate[7,2] + B_Sys[3,4] * lambda_Costate[7,3] + B_Sys[4,4] * lambda_Costate[7,4] + B_Sys[5,4] * lambda_Costate[7,5] + B_Sys[6,4] * lambda_Costate[7,6] + B_Sys[7,4] * lambda_Costate[7,7];
arrMpcGrad[6,5] := R_MPC[5,5] * u_Horiz[6,5] + B_Sys[0,5] * lambda_Costate[7,0] + B_Sys[1,5] * lambda_Costate[7,1] + B_Sys[2,5] * lambda_Costate[7,2] + B_Sys[3,5] * lambda_Costate[7,3] + B_Sys[4,5] * lambda_Costate[7,4] + B_Sys[5,5] * lambda_Costate[7,5] + B_Sys[6,5] * lambda_Costate[7,6] + B_Sys[7,5] * lambda_Costate[7,7];

(* Pass 2 Backward Costate & Control Gradient at k=5 *)
lambda_Costate[5,0] := Q_MPC[0,0] * arrMpcErr[5,0] + Q_MPC[0,1] * arrMpcErr[5,1] + Q_MPC[0,2] * arrMpcErr[5,2] + Q_MPC[0,3] * arrMpcErr[5,3] + Q_MPC[0,4] * arrMpcErr[5,4] + Q_MPC[0,5] * arrMpcErr[5,5] + Q_MPC[0,6] * arrMpcErr[5,6] + Q_MPC[0,7] * arrMpcErr[5,7] + A_Sys[0,0] * lambda_Costate[6,0] + A_Sys[1,0] * lambda_Costate[6,1] + A_Sys[2,0] * lambda_Costate[6,2] + A_Sys[3,0] * lambda_Costate[6,3] + A_Sys[4,0] * lambda_Costate[6,4] + A_Sys[5,0] * lambda_Costate[6,5] + A_Sys[6,0] * lambda_Costate[6,6] + A_Sys[7,0] * lambda_Costate[6,7];
lambda_Costate[5,1] := Q_MPC[1,0] * arrMpcErr[5,0] + Q_MPC[1,1] * arrMpcErr[5,1] + Q_MPC[1,2] * arrMpcErr[5,2] + Q_MPC[1,3] * arrMpcErr[5,3] + Q_MPC[1,4] * arrMpcErr[5,4] + Q_MPC[1,5] * arrMpcErr[5,5] + Q_MPC[1,6] * arrMpcErr[5,6] + Q_MPC[1,7] * arrMpcErr[5,7] + A_Sys[0,1] * lambda_Costate[6,0] + A_Sys[1,1] * lambda_Costate[6,1] + A_Sys[2,1] * lambda_Costate[6,2] + A_Sys[3,1] * lambda_Costate[6,3] + A_Sys[4,1] * lambda_Costate[6,4] + A_Sys[5,1] * lambda_Costate[6,5] + A_Sys[6,1] * lambda_Costate[6,6] + A_Sys[7,1] * lambda_Costate[6,7];
lambda_Costate[5,2] := Q_MPC[2,0] * arrMpcErr[5,0] + Q_MPC[2,1] * arrMpcErr[5,1] + Q_MPC[2,2] * arrMpcErr[5,2] + Q_MPC[2,3] * arrMpcErr[5,3] + Q_MPC[2,4] * arrMpcErr[5,4] + Q_MPC[2,5] * arrMpcErr[5,5] + Q_MPC[2,6] * arrMpcErr[5,6] + Q_MPC[2,7] * arrMpcErr[5,7] + A_Sys[0,2] * lambda_Costate[6,0] + A_Sys[1,2] * lambda_Costate[6,1] + A_Sys[2,2] * lambda_Costate[6,2] + A_Sys[3,2] * lambda_Costate[6,3] + A_Sys[4,2] * lambda_Costate[6,4] + A_Sys[5,2] * lambda_Costate[6,5] + A_Sys[6,2] * lambda_Costate[6,6] + A_Sys[7,2] * lambda_Costate[6,7];
lambda_Costate[5,3] := Q_MPC[3,0] * arrMpcErr[5,0] + Q_MPC[3,1] * arrMpcErr[5,1] + Q_MPC[3,2] * arrMpcErr[5,2] + Q_MPC[3,3] * arrMpcErr[5,3] + Q_MPC[3,4] * arrMpcErr[5,4] + Q_MPC[3,5] * arrMpcErr[5,5] + Q_MPC[3,6] * arrMpcErr[5,6] + Q_MPC[3,7] * arrMpcErr[5,7] + A_Sys[0,3] * lambda_Costate[6,0] + A_Sys[1,3] * lambda_Costate[6,1] + A_Sys[2,3] * lambda_Costate[6,2] + A_Sys[3,3] * lambda_Costate[6,3] + A_Sys[4,3] * lambda_Costate[6,4] + A_Sys[5,3] * lambda_Costate[6,5] + A_Sys[6,3] * lambda_Costate[6,6] + A_Sys[7,3] * lambda_Costate[6,7];
lambda_Costate[5,4] := Q_MPC[4,0] * arrMpcErr[5,0] + Q_MPC[4,1] * arrMpcErr[5,1] + Q_MPC[4,2] * arrMpcErr[5,2] + Q_MPC[4,3] * arrMpcErr[5,3] + Q_MPC[4,4] * arrMpcErr[5,4] + Q_MPC[4,5] * arrMpcErr[5,5] + Q_MPC[4,6] * arrMpcErr[5,6] + Q_MPC[4,7] * arrMpcErr[5,7] + A_Sys[0,4] * lambda_Costate[6,0] + A_Sys[1,4] * lambda_Costate[6,1] + A_Sys[2,4] * lambda_Costate[6,2] + A_Sys[3,4] * lambda_Costate[6,3] + A_Sys[4,4] * lambda_Costate[6,4] + A_Sys[5,4] * lambda_Costate[6,5] + A_Sys[6,4] * lambda_Costate[6,6] + A_Sys[7,4] * lambda_Costate[6,7];
lambda_Costate[5,5] := Q_MPC[5,0] * arrMpcErr[5,0] + Q_MPC[5,1] * arrMpcErr[5,1] + Q_MPC[5,2] * arrMpcErr[5,2] + Q_MPC[5,3] * arrMpcErr[5,3] + Q_MPC[5,4] * arrMpcErr[5,4] + Q_MPC[5,5] * arrMpcErr[5,5] + Q_MPC[5,6] * arrMpcErr[5,6] + Q_MPC[5,7] * arrMpcErr[5,7] + A_Sys[0,5] * lambda_Costate[6,0] + A_Sys[1,5] * lambda_Costate[6,1] + A_Sys[2,5] * lambda_Costate[6,2] + A_Sys[3,5] * lambda_Costate[6,3] + A_Sys[4,5] * lambda_Costate[6,4] + A_Sys[5,5] * lambda_Costate[6,5] + A_Sys[6,5] * lambda_Costate[6,6] + A_Sys[7,5] * lambda_Costate[6,7];
lambda_Costate[5,6] := Q_MPC[6,0] * arrMpcErr[5,0] + Q_MPC[6,1] * arrMpcErr[5,1] + Q_MPC[6,2] * arrMpcErr[5,2] + Q_MPC[6,3] * arrMpcErr[5,3] + Q_MPC[6,4] * arrMpcErr[5,4] + Q_MPC[6,5] * arrMpcErr[5,5] + Q_MPC[6,6] * arrMpcErr[5,6] + Q_MPC[6,7] * arrMpcErr[5,7] + A_Sys[0,6] * lambda_Costate[6,0] + A_Sys[1,6] * lambda_Costate[6,1] + A_Sys[2,6] * lambda_Costate[6,2] + A_Sys[3,6] * lambda_Costate[6,3] + A_Sys[4,6] * lambda_Costate[6,4] + A_Sys[5,6] * lambda_Costate[6,5] + A_Sys[6,6] * lambda_Costate[6,6] + A_Sys[7,6] * lambda_Costate[6,7];
lambda_Costate[5,7] := Q_MPC[7,0] * arrMpcErr[5,0] + Q_MPC[7,1] * arrMpcErr[5,1] + Q_MPC[7,2] * arrMpcErr[5,2] + Q_MPC[7,3] * arrMpcErr[5,3] + Q_MPC[7,4] * arrMpcErr[5,4] + Q_MPC[7,5] * arrMpcErr[5,5] + Q_MPC[7,6] * arrMpcErr[5,6] + Q_MPC[7,7] * arrMpcErr[5,7] + A_Sys[0,7] * lambda_Costate[6,0] + A_Sys[1,7] * lambda_Costate[6,1] + A_Sys[2,7] * lambda_Costate[6,2] + A_Sys[3,7] * lambda_Costate[6,3] + A_Sys[4,7] * lambda_Costate[6,4] + A_Sys[5,7] * lambda_Costate[6,5] + A_Sys[6,7] * lambda_Costate[6,6] + A_Sys[7,7] * lambda_Costate[6,7];
arrMpcGrad[5,0] := R_MPC[0,0] * u_Horiz[5,0] + B_Sys[0,0] * lambda_Costate[6,0] + B_Sys[1,0] * lambda_Costate[6,1] + B_Sys[2,0] * lambda_Costate[6,2] + B_Sys[3,0] * lambda_Costate[6,3] + B_Sys[4,0] * lambda_Costate[6,4] + B_Sys[5,0] * lambda_Costate[6,5] + B_Sys[6,0] * lambda_Costate[6,6] + B_Sys[7,0] * lambda_Costate[6,7];
arrMpcGrad[5,1] := R_MPC[1,1] * u_Horiz[5,1] + B_Sys[0,1] * lambda_Costate[6,0] + B_Sys[1,1] * lambda_Costate[6,1] + B_Sys[2,1] * lambda_Costate[6,2] + B_Sys[3,1] * lambda_Costate[6,3] + B_Sys[4,1] * lambda_Costate[6,4] + B_Sys[5,1] * lambda_Costate[6,5] + B_Sys[6,1] * lambda_Costate[6,6] + B_Sys[7,1] * lambda_Costate[6,7];
arrMpcGrad[5,2] := R_MPC[2,2] * u_Horiz[5,2] + B_Sys[0,2] * lambda_Costate[6,0] + B_Sys[1,2] * lambda_Costate[6,1] + B_Sys[2,2] * lambda_Costate[6,2] + B_Sys[3,2] * lambda_Costate[6,3] + B_Sys[4,2] * lambda_Costate[6,4] + B_Sys[5,2] * lambda_Costate[6,5] + B_Sys[6,2] * lambda_Costate[6,6] + B_Sys[7,2] * lambda_Costate[6,7];
arrMpcGrad[5,3] := R_MPC[3,3] * u_Horiz[5,3] + B_Sys[0,3] * lambda_Costate[6,0] + B_Sys[1,3] * lambda_Costate[6,1] + B_Sys[2,3] * lambda_Costate[6,2] + B_Sys[3,3] * lambda_Costate[6,3] + B_Sys[4,3] * lambda_Costate[6,4] + B_Sys[5,3] * lambda_Costate[6,5] + B_Sys[6,3] * lambda_Costate[6,6] + B_Sys[7,3] * lambda_Costate[6,7];
arrMpcGrad[5,4] := R_MPC[4,4] * u_Horiz[5,4] + B_Sys[0,4] * lambda_Costate[6,0] + B_Sys[1,4] * lambda_Costate[6,1] + B_Sys[2,4] * lambda_Costate[6,2] + B_Sys[3,4] * lambda_Costate[6,3] + B_Sys[4,4] * lambda_Costate[6,4] + B_Sys[5,4] * lambda_Costate[6,5] + B_Sys[6,4] * lambda_Costate[6,6] + B_Sys[7,4] * lambda_Costate[6,7];
arrMpcGrad[5,5] := R_MPC[5,5] * u_Horiz[5,5] + B_Sys[0,5] * lambda_Costate[6,0] + B_Sys[1,5] * lambda_Costate[6,1] + B_Sys[2,5] * lambda_Costate[6,2] + B_Sys[3,5] * lambda_Costate[6,3] + B_Sys[4,5] * lambda_Costate[6,4] + B_Sys[5,5] * lambda_Costate[6,5] + B_Sys[6,5] * lambda_Costate[6,6] + B_Sys[7,5] * lambda_Costate[6,7];

(* Pass 2 Backward Costate & Control Gradient at k=4 *)
lambda_Costate[4,0] := Q_MPC[0,0] * arrMpcErr[4,0] + Q_MPC[0,1] * arrMpcErr[4,1] + Q_MPC[0,2] * arrMpcErr[4,2] + Q_MPC[0,3] * arrMpcErr[4,3] + Q_MPC[0,4] * arrMpcErr[4,4] + Q_MPC[0,5] * arrMpcErr[4,5] + Q_MPC[0,6] * arrMpcErr[4,6] + Q_MPC[0,7] * arrMpcErr[4,7] + A_Sys[0,0] * lambda_Costate[5,0] + A_Sys[1,0] * lambda_Costate[5,1] + A_Sys[2,0] * lambda_Costate[5,2] + A_Sys[3,0] * lambda_Costate[5,3] + A_Sys[4,0] * lambda_Costate[5,4] + A_Sys[5,0] * lambda_Costate[5,5] + A_Sys[6,0] * lambda_Costate[5,6] + A_Sys[7,0] * lambda_Costate[5,7];
lambda_Costate[4,1] := Q_MPC[1,0] * arrMpcErr[4,0] + Q_MPC[1,1] * arrMpcErr[4,1] + Q_MPC[1,2] * arrMpcErr[4,2] + Q_MPC[1,3] * arrMpcErr[4,3] + Q_MPC[1,4] * arrMpcErr[4,4] + Q_MPC[1,5] * arrMpcErr[4,5] + Q_MPC[1,6] * arrMpcErr[4,6] + Q_MPC[1,7] * arrMpcErr[4,7] + A_Sys[0,1] * lambda_Costate[5,0] + A_Sys[1,1] * lambda_Costate[5,1] + A_Sys[2,1] * lambda_Costate[5,2] + A_Sys[3,1] * lambda_Costate[5,3] + A_Sys[4,1] * lambda_Costate[5,4] + A_Sys[5,1] * lambda_Costate[5,5] + A_Sys[6,1] * lambda_Costate[5,6] + A_Sys[7,1] * lambda_Costate[5,7];
lambda_Costate[4,2] := Q_MPC[2,0] * arrMpcErr[4,0] + Q_MPC[2,1] * arrMpcErr[4,1] + Q_MPC[2,2] * arrMpcErr[4,2] + Q_MPC[2,3] * arrMpcErr[4,3] + Q_MPC[2,4] * arrMpcErr[4,4] + Q_MPC[2,5] * arrMpcErr[4,5] + Q_MPC[2,6] * arrMpcErr[4,6] + Q_MPC[2,7] * arrMpcErr[4,7] + A_Sys[0,2] * lambda_Costate[5,0] + A_Sys[1,2] * lambda_Costate[5,1] + A_Sys[2,2] * lambda_Costate[5,2] + A_Sys[3,2] * lambda_Costate[5,3] + A_Sys[4,2] * lambda_Costate[5,4] + A_Sys[5,2] * lambda_Costate[5,5] + A_Sys[6,2] * lambda_Costate[5,6] + A_Sys[7,2] * lambda_Costate[5,7];
lambda_Costate[4,3] := Q_MPC[3,0] * arrMpcErr[4,0] + Q_MPC[3,1] * arrMpcErr[4,1] + Q_MPC[3,2] * arrMpcErr[4,2] + Q_MPC[3,3] * arrMpcErr[4,3] + Q_MPC[3,4] * arrMpcErr[4,4] + Q_MPC[3,5] * arrMpcErr[4,5] + Q_MPC[3,6] * arrMpcErr[4,6] + Q_MPC[3,7] * arrMpcErr[4,7] + A_Sys[0,3] * lambda_Costate[5,0] + A_Sys[1,3] * lambda_Costate[5,1] + A_Sys[2,3] * lambda_Costate[5,2] + A_Sys[3,3] * lambda_Costate[5,3] + A_Sys[4,3] * lambda_Costate[5,4] + A_Sys[5,3] * lambda_Costate[5,5] + A_Sys[6,3] * lambda_Costate[5,6] + A_Sys[7,3] * lambda_Costate[5,7];
lambda_Costate[4,4] := Q_MPC[4,0] * arrMpcErr[4,0] + Q_MPC[4,1] * arrMpcErr[4,1] + Q_MPC[4,2] * arrMpcErr[4,2] + Q_MPC[4,3] * arrMpcErr[4,3] + Q_MPC[4,4] * arrMpcErr[4,4] + Q_MPC[4,5] * arrMpcErr[4,5] + Q_MPC[4,6] * arrMpcErr[4,6] + Q_MPC[4,7] * arrMpcErr[4,7] + A_Sys[0,4] * lambda_Costate[5,0] + A_Sys[1,4] * lambda_Costate[5,1] + A_Sys[2,4] * lambda_Costate[5,2] + A_Sys[3,4] * lambda_Costate[5,3] + A_Sys[4,4] * lambda_Costate[5,4] + A_Sys[5,4] * lambda_Costate[5,5] + A_Sys[6,4] * lambda_Costate[5,6] + A_Sys[7,4] * lambda_Costate[5,7];
lambda_Costate[4,5] := Q_MPC[5,0] * arrMpcErr[4,0] + Q_MPC[5,1] * arrMpcErr[4,1] + Q_MPC[5,2] * arrMpcErr[4,2] + Q_MPC[5,3] * arrMpcErr[4,3] + Q_MPC[5,4] * arrMpcErr[4,4] + Q_MPC[5,5] * arrMpcErr[4,5] + Q_MPC[5,6] * arrMpcErr[4,6] + Q_MPC[5,7] * arrMpcErr[4,7] + A_Sys[0,5] * lambda_Costate[5,0] + A_Sys[1,5] * lambda_Costate[5,1] + A_Sys[2,5] * lambda_Costate[5,2] + A_Sys[3,5] * lambda_Costate[5,3] + A_Sys[4,5] * lambda_Costate[5,4] + A_Sys[5,5] * lambda_Costate[5,5] + A_Sys[6,5] * lambda_Costate[5,6] + A_Sys[7,5] * lambda_Costate[5,7];
lambda_Costate[4,6] := Q_MPC[6,0] * arrMpcErr[4,0] + Q_MPC[6,1] * arrMpcErr[4,1] + Q_MPC[6,2] * arrMpcErr[4,2] + Q_MPC[6,3] * arrMpcErr[4,3] + Q_MPC[6,4] * arrMpcErr[4,4] + Q_MPC[6,5] * arrMpcErr[4,5] + Q_MPC[6,6] * arrMpcErr[4,6] + Q_MPC[6,7] * arrMpcErr[4,7] + A_Sys[0,6] * lambda_Costate[5,0] + A_Sys[1,6] * lambda_Costate[5,1] + A_Sys[2,6] * lambda_Costate[5,2] + A_Sys[3,6] * lambda_Costate[5,3] + A_Sys[4,6] * lambda_Costate[5,4] + A_Sys[5,6] * lambda_Costate[5,5] + A_Sys[6,6] * lambda_Costate[5,6] + A_Sys[7,6] * lambda_Costate[5,7];
lambda_Costate[4,7] := Q_MPC[7,0] * arrMpcErr[4,0] + Q_MPC[7,1] * arrMpcErr[4,1] + Q_MPC[7,2] * arrMpcErr[4,2] + Q_MPC[7,3] * arrMpcErr[4,3] + Q_MPC[7,4] * arrMpcErr[4,4] + Q_MPC[7,5] * arrMpcErr[4,5] + Q_MPC[7,6] * arrMpcErr[4,6] + Q_MPC[7,7] * arrMpcErr[4,7] + A_Sys[0,7] * lambda_Costate[5,0] + A_Sys[1,7] * lambda_Costate[5,1] + A_Sys[2,7] * lambda_Costate[5,2] + A_Sys[3,7] * lambda_Costate[5,3] + A_Sys[4,7] * lambda_Costate[5,4] + A_Sys[5,7] * lambda_Costate[5,5] + A_Sys[6,7] * lambda_Costate[5,6] + A_Sys[7,7] * lambda_Costate[5,7];
arrMpcGrad[4,0] := R_MPC[0,0] * u_Horiz[4,0] + B_Sys[0,0] * lambda_Costate[5,0] + B_Sys[1,0] * lambda_Costate[5,1] + B_Sys[2,0] * lambda_Costate[5,2] + B_Sys[3,0] * lambda_Costate[5,3] + B_Sys[4,0] * lambda_Costate[5,4] + B_Sys[5,0] * lambda_Costate[5,5] + B_Sys[6,0] * lambda_Costate[5,6] + B_Sys[7,0] * lambda_Costate[5,7];
arrMpcGrad[4,1] := R_MPC[1,1] * u_Horiz[4,1] + B_Sys[0,1] * lambda_Costate[5,0] + B_Sys[1,1] * lambda_Costate[5,1] + B_Sys[2,1] * lambda_Costate[5,2] + B_Sys[3,1] * lambda_Costate[5,3] + B_Sys[4,1] * lambda_Costate[5,4] + B_Sys[5,1] * lambda_Costate[5,5] + B_Sys[6,1] * lambda_Costate[5,6] + B_Sys[7,1] * lambda_Costate[5,7];
arrMpcGrad[4,2] := R_MPC[2,2] * u_Horiz[4,2] + B_Sys[0,2] * lambda_Costate[5,0] + B_Sys[1,2] * lambda_Costate[5,1] + B_Sys[2,2] * lambda_Costate[5,2] + B_Sys[3,2] * lambda_Costate[5,3] + B_Sys[4,2] * lambda_Costate[5,4] + B_Sys[5,2] * lambda_Costate[5,5] + B_Sys[6,2] * lambda_Costate[5,6] + B_Sys[7,2] * lambda_Costate[5,7];
arrMpcGrad[4,3] := R_MPC[3,3] * u_Horiz[4,3] + B_Sys[0,3] * lambda_Costate[5,0] + B_Sys[1,3] * lambda_Costate[5,1] + B_Sys[2,3] * lambda_Costate[5,2] + B_Sys[3,3] * lambda_Costate[5,3] + B_Sys[4,3] * lambda_Costate[5,4] + B_Sys[5,3] * lambda_Costate[5,5] + B_Sys[6,3] * lambda_Costate[5,6] + B_Sys[7,3] * lambda_Costate[5,7];
arrMpcGrad[4,4] := R_MPC[4,4] * u_Horiz[4,4] + B_Sys[0,4] * lambda_Costate[5,0] + B_Sys[1,4] * lambda_Costate[5,1] + B_Sys[2,4] * lambda_Costate[5,2] + B_Sys[3,4] * lambda_Costate[5,3] + B_Sys[4,4] * lambda_Costate[5,4] + B_Sys[5,4] * lambda_Costate[5,5] + B_Sys[6,4] * lambda_Costate[5,6] + B_Sys[7,4] * lambda_Costate[5,7];
arrMpcGrad[4,5] := R_MPC[5,5] * u_Horiz[4,5] + B_Sys[0,5] * lambda_Costate[5,0] + B_Sys[1,5] * lambda_Costate[5,1] + B_Sys[2,5] * lambda_Costate[5,2] + B_Sys[3,5] * lambda_Costate[5,3] + B_Sys[4,5] * lambda_Costate[5,4] + B_Sys[5,5] * lambda_Costate[5,5] + B_Sys[6,5] * lambda_Costate[5,6] + B_Sys[7,5] * lambda_Costate[5,7];

(* Pass 2 Backward Costate & Control Gradient at k=3 *)
lambda_Costate[3,0] := Q_MPC[0,0] * arrMpcErr[3,0] + Q_MPC[0,1] * arrMpcErr[3,1] + Q_MPC[0,2] * arrMpcErr[3,2] + Q_MPC[0,3] * arrMpcErr[3,3] + Q_MPC[0,4] * arrMpcErr[3,4] + Q_MPC[0,5] * arrMpcErr[3,5] + Q_MPC[0,6] * arrMpcErr[3,6] + Q_MPC[0,7] * arrMpcErr[3,7] + A_Sys[0,0] * lambda_Costate[4,0] + A_Sys[1,0] * lambda_Costate[4,1] + A_Sys[2,0] * lambda_Costate[4,2] + A_Sys[3,0] * lambda_Costate[4,3] + A_Sys[4,0] * lambda_Costate[4,4] + A_Sys[5,0] * lambda_Costate[4,5] + A_Sys[6,0] * lambda_Costate[4,6] + A_Sys[7,0] * lambda_Costate[4,7];
lambda_Costate[3,1] := Q_MPC[1,0] * arrMpcErr[3,0] + Q_MPC[1,1] * arrMpcErr[3,1] + Q_MPC[1,2] * arrMpcErr[3,2] + Q_MPC[1,3] * arrMpcErr[3,3] + Q_MPC[1,4] * arrMpcErr[3,4] + Q_MPC[1,5] * arrMpcErr[3,5] + Q_MPC[1,6] * arrMpcErr[3,6] + Q_MPC[1,7] * arrMpcErr[3,7] + A_Sys[0,1] * lambda_Costate[4,0] + A_Sys[1,1] * lambda_Costate[4,1] + A_Sys[2,1] * lambda_Costate[4,2] + A_Sys[3,1] * lambda_Costate[4,3] + A_Sys[4,1] * lambda_Costate[4,4] + A_Sys[5,1] * lambda_Costate[4,5] + A_Sys[6,1] * lambda_Costate[4,6] + A_Sys[7,1] * lambda_Costate[4,7];
lambda_Costate[3,2] := Q_MPC[2,0] * arrMpcErr[3,0] + Q_MPC[2,1] * arrMpcErr[3,1] + Q_MPC[2,2] * arrMpcErr[3,2] + Q_MPC[2,3] * arrMpcErr[3,3] + Q_MPC[2,4] * arrMpcErr[3,4] + Q_MPC[2,5] * arrMpcErr[3,5] + Q_MPC[2,6] * arrMpcErr[3,6] + Q_MPC[2,7] * arrMpcErr[3,7] + A_Sys[0,2] * lambda_Costate[4,0] + A_Sys[1,2] * lambda_Costate[4,1] + A_Sys[2,2] * lambda_Costate[4,2] + A_Sys[3,2] * lambda_Costate[4,3] + A_Sys[4,2] * lambda_Costate[4,4] + A_Sys[5,2] * lambda_Costate[4,5] + A_Sys[6,2] * lambda_Costate[4,6] + A_Sys[7,2] * lambda_Costate[4,7];
lambda_Costate[3,3] := Q_MPC[3,0] * arrMpcErr[3,0] + Q_MPC[3,1] * arrMpcErr[3,1] + Q_MPC[3,2] * arrMpcErr[3,2] + Q_MPC[3,3] * arrMpcErr[3,3] + Q_MPC[3,4] * arrMpcErr[3,4] + Q_MPC[3,5] * arrMpcErr[3,5] + Q_MPC[3,6] * arrMpcErr[3,6] + Q_MPC[3,7] * arrMpcErr[3,7] + A_Sys[0,3] * lambda_Costate[4,0] + A_Sys[1,3] * lambda_Costate[4,1] + A_Sys[2,3] * lambda_Costate[4,2] + A_Sys[3,3] * lambda_Costate[4,3] + A_Sys[4,3] * lambda_Costate[4,4] + A_Sys[5,3] * lambda_Costate[4,5] + A_Sys[6,3] * lambda_Costate[4,6] + A_Sys[7,3] * lambda_Costate[4,7];
lambda_Costate[3,4] := Q_MPC[4,0] * arrMpcErr[3,0] + Q_MPC[4,1] * arrMpcErr[3,1] + Q_MPC[4,2] * arrMpcErr[3,2] + Q_MPC[4,3] * arrMpcErr[3,3] + Q_MPC[4,4] * arrMpcErr[3,4] + Q_MPC[4,5] * arrMpcErr[3,5] + Q_MPC[4,6] * arrMpcErr[3,6] + Q_MPC[4,7] * arrMpcErr[3,7] + A_Sys[0,4] * lambda_Costate[4,0] + A_Sys[1,4] * lambda_Costate[4,1] + A_Sys[2,4] * lambda_Costate[4,2] + A_Sys[3,4] * lambda_Costate[4,3] + A_Sys[4,4] * lambda_Costate[4,4] + A_Sys[5,4] * lambda_Costate[4,5] + A_Sys[6,4] * lambda_Costate[4,6] + A_Sys[7,4] * lambda_Costate[4,7];
lambda_Costate[3,5] := Q_MPC[5,0] * arrMpcErr[3,0] + Q_MPC[5,1] * arrMpcErr[3,1] + Q_MPC[5,2] * arrMpcErr[3,2] + Q_MPC[5,3] * arrMpcErr[3,3] + Q_MPC[5,4] * arrMpcErr[3,4] + Q_MPC[5,5] * arrMpcErr[3,5] + Q_MPC[5,6] * arrMpcErr[3,6] + Q_MPC[5,7] * arrMpcErr[3,7] + A_Sys[0,5] * lambda_Costate[4,0] + A_Sys[1,5] * lambda_Costate[4,1] + A_Sys[2,5] * lambda_Costate[4,2] + A_Sys[3,5] * lambda_Costate[4,3] + A_Sys[4,5] * lambda_Costate[4,4] + A_Sys[5,5] * lambda_Costate[4,5] + A_Sys[6,5] * lambda_Costate[4,6] + A_Sys[7,5] * lambda_Costate[4,7];
lambda_Costate[3,6] := Q_MPC[6,0] * arrMpcErr[3,0] + Q_MPC[6,1] * arrMpcErr[3,1] + Q_MPC[6,2] * arrMpcErr[3,2] + Q_MPC[6,3] * arrMpcErr[3,3] + Q_MPC[6,4] * arrMpcErr[3,4] + Q_MPC[6,5] * arrMpcErr[3,5] + Q_MPC[6,6] * arrMpcErr[3,6] + Q_MPC[6,7] * arrMpcErr[3,7] + A_Sys[0,6] * lambda_Costate[4,0] + A_Sys[1,6] * lambda_Costate[4,1] + A_Sys[2,6] * lambda_Costate[4,2] + A_Sys[3,6] * lambda_Costate[4,3] + A_Sys[4,6] * lambda_Costate[4,4] + A_Sys[5,6] * lambda_Costate[4,5] + A_Sys[6,6] * lambda_Costate[4,6] + A_Sys[7,6] * lambda_Costate[4,7];
lambda_Costate[3,7] := Q_MPC[7,0] * arrMpcErr[3,0] + Q_MPC[7,1] * arrMpcErr[3,1] + Q_MPC[7,2] * arrMpcErr[3,2] + Q_MPC[7,3] * arrMpcErr[3,3] + Q_MPC[7,4] * arrMpcErr[3,4] + Q_MPC[7,5] * arrMpcErr[3,5] + Q_MPC[7,6] * arrMpcErr[3,6] + Q_MPC[7,7] * arrMpcErr[3,7] + A_Sys[0,7] * lambda_Costate[4,0] + A_Sys[1,7] * lambda_Costate[4,1] + A_Sys[2,7] * lambda_Costate[4,2] + A_Sys[3,7] * lambda_Costate[4,3] + A_Sys[4,7] * lambda_Costate[4,4] + A_Sys[5,7] * lambda_Costate[4,5] + A_Sys[6,7] * lambda_Costate[4,6] + A_Sys[7,7] * lambda_Costate[4,7];
arrMpcGrad[3,0] := R_MPC[0,0] * u_Horiz[3,0] + B_Sys[0,0] * lambda_Costate[4,0] + B_Sys[1,0] * lambda_Costate[4,1] + B_Sys[2,0] * lambda_Costate[4,2] + B_Sys[3,0] * lambda_Costate[4,3] + B_Sys[4,0] * lambda_Costate[4,4] + B_Sys[5,0] * lambda_Costate[4,5] + B_Sys[6,0] * lambda_Costate[4,6] + B_Sys[7,0] * lambda_Costate[4,7];
arrMpcGrad[3,1] := R_MPC[1,1] * u_Horiz[3,1] + B_Sys[0,1] * lambda_Costate[4,0] + B_Sys[1,1] * lambda_Costate[4,1] + B_Sys[2,1] * lambda_Costate[4,2] + B_Sys[3,1] * lambda_Costate[4,3] + B_Sys[4,1] * lambda_Costate[4,4] + B_Sys[5,1] * lambda_Costate[4,5] + B_Sys[6,1] * lambda_Costate[4,6] + B_Sys[7,1] * lambda_Costate[4,7];
arrMpcGrad[3,2] := R_MPC[2,2] * u_Horiz[3,2] + B_Sys[0,2] * lambda_Costate[4,0] + B_Sys[1,2] * lambda_Costate[4,1] + B_Sys[2,2] * lambda_Costate[4,2] + B_Sys[3,2] * lambda_Costate[4,3] + B_Sys[4,2] * lambda_Costate[4,4] + B_Sys[5,2] * lambda_Costate[4,5] + B_Sys[6,2] * lambda_Costate[4,6] + B_Sys[7,2] * lambda_Costate[4,7];
arrMpcGrad[3,3] := R_MPC[3,3] * u_Horiz[3,3] + B_Sys[0,3] * lambda_Costate[4,0] + B_Sys[1,3] * lambda_Costate[4,1] + B_Sys[2,3] * lambda_Costate[4,2] + B_Sys[3,3] * lambda_Costate[4,3] + B_Sys[4,3] * lambda_Costate[4,4] + B_Sys[5,3] * lambda_Costate[4,5] + B_Sys[6,3] * lambda_Costate[4,6] + B_Sys[7,3] * lambda_Costate[4,7];
arrMpcGrad[3,4] := R_MPC[4,4] * u_Horiz[3,4] + B_Sys[0,4] * lambda_Costate[4,0] + B_Sys[1,4] * lambda_Costate[4,1] + B_Sys[2,4] * lambda_Costate[4,2] + B_Sys[3,4] * lambda_Costate[4,3] + B_Sys[4,4] * lambda_Costate[4,4] + B_Sys[5,4] * lambda_Costate[4,5] + B_Sys[6,4] * lambda_Costate[4,6] + B_Sys[7,4] * lambda_Costate[4,7];
arrMpcGrad[3,5] := R_MPC[5,5] * u_Horiz[3,5] + B_Sys[0,5] * lambda_Costate[4,0] + B_Sys[1,5] * lambda_Costate[4,1] + B_Sys[2,5] * lambda_Costate[4,2] + B_Sys[3,5] * lambda_Costate[4,3] + B_Sys[4,5] * lambda_Costate[4,4] + B_Sys[5,5] * lambda_Costate[4,5] + B_Sys[6,5] * lambda_Costate[4,6] + B_Sys[7,5] * lambda_Costate[4,7];

(* Pass 2 Backward Costate & Control Gradient at k=2 *)
lambda_Costate[2,0] := Q_MPC[0,0] * arrMpcErr[2,0] + Q_MPC[0,1] * arrMpcErr[2,1] + Q_MPC[0,2] * arrMpcErr[2,2] + Q_MPC[0,3] * arrMpcErr[2,3] + Q_MPC[0,4] * arrMpcErr[2,4] + Q_MPC[0,5] * arrMpcErr[2,5] + Q_MPC[0,6] * arrMpcErr[2,6] + Q_MPC[0,7] * arrMpcErr[2,7] + A_Sys[0,0] * lambda_Costate[3,0] + A_Sys[1,0] * lambda_Costate[3,1] + A_Sys[2,0] * lambda_Costate[3,2] + A_Sys[3,0] * lambda_Costate[3,3] + A_Sys[4,0] * lambda_Costate[3,4] + A_Sys[5,0] * lambda_Costate[3,5] + A_Sys[6,0] * lambda_Costate[3,6] + A_Sys[7,0] * lambda_Costate[3,7];
lambda_Costate[2,1] := Q_MPC[1,0] * arrMpcErr[2,0] + Q_MPC[1,1] * arrMpcErr[2,1] + Q_MPC[1,2] * arrMpcErr[2,2] + Q_MPC[1,3] * arrMpcErr[2,3] + Q_MPC[1,4] * arrMpcErr[2,4] + Q_MPC[1,5] * arrMpcErr[2,5] + Q_MPC[1,6] * arrMpcErr[2,6] + Q_MPC[1,7] * arrMpcErr[2,7] + A_Sys[0,1] * lambda_Costate[3,0] + A_Sys[1,1] * lambda_Costate[3,1] + A_Sys[2,1] * lambda_Costate[3,2] + A_Sys[3,1] * lambda_Costate[3,3] + A_Sys[4,1] * lambda_Costate[3,4] + A_Sys[5,1] * lambda_Costate[3,5] + A_Sys[6,1] * lambda_Costate[3,6] + A_Sys[7,1] * lambda_Costate[3,7];
lambda_Costate[2,2] := Q_MPC[2,0] * arrMpcErr[2,0] + Q_MPC[2,1] * arrMpcErr[2,1] + Q_MPC[2,2] * arrMpcErr[2,2] + Q_MPC[2,3] * arrMpcErr[2,3] + Q_MPC[2,4] * arrMpcErr[2,4] + Q_MPC[2,5] * arrMpcErr[2,5] + Q_MPC[2,6] * arrMpcErr[2,6] + Q_MPC[2,7] * arrMpcErr[2,7] + A_Sys[0,2] * lambda_Costate[3,0] + A_Sys[1,2] * lambda_Costate[3,1] + A_Sys[2,2] * lambda_Costate[3,2] + A_Sys[3,2] * lambda_Costate[3,3] + A_Sys[4,2] * lambda_Costate[3,4] + A_Sys[5,2] * lambda_Costate[3,5] + A_Sys[6,2] * lambda_Costate[3,6] + A_Sys[7,2] * lambda_Costate[3,7];
lambda_Costate[2,3] := Q_MPC[3,0] * arrMpcErr[2,0] + Q_MPC[3,1] * arrMpcErr[2,1] + Q_MPC[3,2] * arrMpcErr[2,2] + Q_MPC[3,3] * arrMpcErr[2,3] + Q_MPC[3,4] * arrMpcErr[2,4] + Q_MPC[3,5] * arrMpcErr[2,5] + Q_MPC[3,6] * arrMpcErr[2,6] + Q_MPC[3,7] * arrMpcErr[2,7] + A_Sys[0,3] * lambda_Costate[3,0] + A_Sys[1,3] * lambda_Costate[3,1] + A_Sys[2,3] * lambda_Costate[3,2] + A_Sys[3,3] * lambda_Costate[3,3] + A_Sys[4,3] * lambda_Costate[3,4] + A_Sys[5,3] * lambda_Costate[3,5] + A_Sys[6,3] * lambda_Costate[3,6] + A_Sys[7,3] * lambda_Costate[3,7];
lambda_Costate[2,4] := Q_MPC[4,0] * arrMpcErr[2,0] + Q_MPC[4,1] * arrMpcErr[2,1] + Q_MPC[4,2] * arrMpcErr[2,2] + Q_MPC[4,3] * arrMpcErr[2,3] + Q_MPC[4,4] * arrMpcErr[2,4] + Q_MPC[4,5] * arrMpcErr[2,5] + Q_MPC[4,6] * arrMpcErr[2,6] + Q_MPC[4,7] * arrMpcErr[2,7] + A_Sys[0,4] * lambda_Costate[3,0] + A_Sys[1,4] * lambda_Costate[3,1] + A_Sys[2,4] * lambda_Costate[3,2] + A_Sys[3,4] * lambda_Costate[3,3] + A_Sys[4,4] * lambda_Costate[3,4] + A_Sys[5,4] * lambda_Costate[3,5] + A_Sys[6,4] * lambda_Costate[3,6] + A_Sys[7,4] * lambda_Costate[3,7];
lambda_Costate[2,5] := Q_MPC[5,0] * arrMpcErr[2,0] + Q_MPC[5,1] * arrMpcErr[2,1] + Q_MPC[5,2] * arrMpcErr[2,2] + Q_MPC[5,3] * arrMpcErr[2,3] + Q_MPC[5,4] * arrMpcErr[2,4] + Q_MPC[5,5] * arrMpcErr[2,5] + Q_MPC[5,6] * arrMpcErr[2,6] + Q_MPC[5,7] * arrMpcErr[2,7] + A_Sys[0,5] * lambda_Costate[3,0] + A_Sys[1,5] * lambda_Costate[3,1] + A_Sys[2,5] * lambda_Costate[3,2] + A_Sys[3,5] * lambda_Costate[3,3] + A_Sys[4,5] * lambda_Costate[3,4] + A_Sys[5,5] * lambda_Costate[3,5] + A_Sys[6,5] * lambda_Costate[3,6] + A_Sys[7,5] * lambda_Costate[3,7];
lambda_Costate[2,6] := Q_MPC[6,0] * arrMpcErr[2,0] + Q_MPC[6,1] * arrMpcErr[2,1] + Q_MPC[6,2] * arrMpcErr[2,2] + Q_MPC[6,3] * arrMpcErr[2,3] + Q_MPC[6,4] * arrMpcErr[2,4] + Q_MPC[6,5] * arrMpcErr[2,5] + Q_MPC[6,6] * arrMpcErr[2,6] + Q_MPC[6,7] * arrMpcErr[2,7] + A_Sys[0,6] * lambda_Costate[3,0] + A_Sys[1,6] * lambda_Costate[3,1] + A_Sys[2,6] * lambda_Costate[3,2] + A_Sys[3,6] * lambda_Costate[3,3] + A_Sys[4,6] * lambda_Costate[3,4] + A_Sys[5,6] * lambda_Costate[3,5] + A_Sys[6,6] * lambda_Costate[3,6] + A_Sys[7,6] * lambda_Costate[3,7];
lambda_Costate[2,7] := Q_MPC[7,0] * arrMpcErr[2,0] + Q_MPC[7,1] * arrMpcErr[2,1] + Q_MPC[7,2] * arrMpcErr[2,2] + Q_MPC[7,3] * arrMpcErr[2,3] + Q_MPC[7,4] * arrMpcErr[2,4] + Q_MPC[7,5] * arrMpcErr[2,5] + Q_MPC[7,6] * arrMpcErr[2,6] + Q_MPC[7,7] * arrMpcErr[2,7] + A_Sys[0,7] * lambda_Costate[3,0] + A_Sys[1,7] * lambda_Costate[3,1] + A_Sys[2,7] * lambda_Costate[3,2] + A_Sys[3,7] * lambda_Costate[3,3] + A_Sys[4,7] * lambda_Costate[3,4] + A_Sys[5,7] * lambda_Costate[3,5] + A_Sys[6,7] * lambda_Costate[3,6] + A_Sys[7,7] * lambda_Costate[3,7];
arrMpcGrad[2,0] := R_MPC[0,0] * u_Horiz[2,0] + B_Sys[0,0] * lambda_Costate[3,0] + B_Sys[1,0] * lambda_Costate[3,1] + B_Sys[2,0] * lambda_Costate[3,2] + B_Sys[3,0] * lambda_Costate[3,3] + B_Sys[4,0] * lambda_Costate[3,4] + B_Sys[5,0] * lambda_Costate[3,5] + B_Sys[6,0] * lambda_Costate[3,6] + B_Sys[7,0] * lambda_Costate[3,7];
arrMpcGrad[2,1] := R_MPC[1,1] * u_Horiz[2,1] + B_Sys[0,1] * lambda_Costate[3,0] + B_Sys[1,1] * lambda_Costate[3,1] + B_Sys[2,1] * lambda_Costate[3,2] + B_Sys[3,1] * lambda_Costate[3,3] + B_Sys[4,1] * lambda_Costate[3,4] + B_Sys[5,1] * lambda_Costate[3,5] + B_Sys[6,1] * lambda_Costate[3,6] + B_Sys[7,1] * lambda_Costate[3,7];
arrMpcGrad[2,2] := R_MPC[2,2] * u_Horiz[2,2] + B_Sys[0,2] * lambda_Costate[3,0] + B_Sys[1,2] * lambda_Costate[3,1] + B_Sys[2,2] * lambda_Costate[3,2] + B_Sys[3,2] * lambda_Costate[3,3] + B_Sys[4,2] * lambda_Costate[3,4] + B_Sys[5,2] * lambda_Costate[3,5] + B_Sys[6,2] * lambda_Costate[3,6] + B_Sys[7,2] * lambda_Costate[3,7];
arrMpcGrad[2,3] := R_MPC[3,3] * u_Horiz[2,3] + B_Sys[0,3] * lambda_Costate[3,0] + B_Sys[1,3] * lambda_Costate[3,1] + B_Sys[2,3] * lambda_Costate[3,2] + B_Sys[3,3] * lambda_Costate[3,3] + B_Sys[4,3] * lambda_Costate[3,4] + B_Sys[5,3] * lambda_Costate[3,5] + B_Sys[6,3] * lambda_Costate[3,6] + B_Sys[7,3] * lambda_Costate[3,7];
arrMpcGrad[2,4] := R_MPC[4,4] * u_Horiz[2,4] + B_Sys[0,4] * lambda_Costate[3,0] + B_Sys[1,4] * lambda_Costate[3,1] + B_Sys[2,4] * lambda_Costate[3,2] + B_Sys[3,4] * lambda_Costate[3,3] + B_Sys[4,4] * lambda_Costate[3,4] + B_Sys[5,4] * lambda_Costate[3,5] + B_Sys[6,4] * lambda_Costate[3,6] + B_Sys[7,4] * lambda_Costate[3,7];
arrMpcGrad[2,5] := R_MPC[5,5] * u_Horiz[2,5] + B_Sys[0,5] * lambda_Costate[3,0] + B_Sys[1,5] * lambda_Costate[3,1] + B_Sys[2,5] * lambda_Costate[3,2] + B_Sys[3,5] * lambda_Costate[3,3] + B_Sys[4,5] * lambda_Costate[3,4] + B_Sys[5,5] * lambda_Costate[3,5] + B_Sys[6,5] * lambda_Costate[3,6] + B_Sys[7,5] * lambda_Costate[3,7];

(* Pass 2 Backward Costate & Control Gradient at k=1 *)
lambda_Costate[1,0] := Q_MPC[0,0] * arrMpcErr[1,0] + Q_MPC[0,1] * arrMpcErr[1,1] + Q_MPC[0,2] * arrMpcErr[1,2] + Q_MPC[0,3] * arrMpcErr[1,3] + Q_MPC[0,4] * arrMpcErr[1,4] + Q_MPC[0,5] * arrMpcErr[1,5] + Q_MPC[0,6] * arrMpcErr[1,6] + Q_MPC[0,7] * arrMpcErr[1,7] + A_Sys[0,0] * lambda_Costate[2,0] + A_Sys[1,0] * lambda_Costate[2,1] + A_Sys[2,0] * lambda_Costate[2,2] + A_Sys[3,0] * lambda_Costate[2,3] + A_Sys[4,0] * lambda_Costate[2,4] + A_Sys[5,0] * lambda_Costate[2,5] + A_Sys[6,0] * lambda_Costate[2,6] + A_Sys[7,0] * lambda_Costate[2,7];
lambda_Costate[1,1] := Q_MPC[1,0] * arrMpcErr[1,0] + Q_MPC[1,1] * arrMpcErr[1,1] + Q_MPC[1,2] * arrMpcErr[1,2] + Q_MPC[1,3] * arrMpcErr[1,3] + Q_MPC[1,4] * arrMpcErr[1,4] + Q_MPC[1,5] * arrMpcErr[1,5] + Q_MPC[1,6] * arrMpcErr[1,6] + Q_MPC[1,7] * arrMpcErr[1,7] + A_Sys[0,1] * lambda_Costate[2,0] + A_Sys[1,1] * lambda_Costate[2,1] + A_Sys[2,1] * lambda_Costate[2,2] + A_Sys[3,1] * lambda_Costate[2,3] + A_Sys[4,1] * lambda_Costate[2,4] + A_Sys[5,1] * lambda_Costate[2,5] + A_Sys[6,1] * lambda_Costate[2,6] + A_Sys[7,1] * lambda_Costate[2,7];
lambda_Costate[1,2] := Q_MPC[2,0] * arrMpcErr[1,0] + Q_MPC[2,1] * arrMpcErr[1,1] + Q_MPC[2,2] * arrMpcErr[1,2] + Q_MPC[2,3] * arrMpcErr[1,3] + Q_MPC[2,4] * arrMpcErr[1,4] + Q_MPC[2,5] * arrMpcErr[1,5] + Q_MPC[2,6] * arrMpcErr[1,6] + Q_MPC[2,7] * arrMpcErr[1,7] + A_Sys[0,2] * lambda_Costate[2,0] + A_Sys[1,2] * lambda_Costate[2,1] + A_Sys[2,2] * lambda_Costate[2,2] + A_Sys[3,2] * lambda_Costate[2,3] + A_Sys[4,2] * lambda_Costate[2,4] + A_Sys[5,2] * lambda_Costate[2,5] + A_Sys[6,2] * lambda_Costate[2,6] + A_Sys[7,2] * lambda_Costate[2,7];
lambda_Costate[1,3] := Q_MPC[3,0] * arrMpcErr[1,0] + Q_MPC[3,1] * arrMpcErr[1,1] + Q_MPC[3,2] * arrMpcErr[1,2] + Q_MPC[3,3] * arrMpcErr[1,3] + Q_MPC[3,4] * arrMpcErr[1,4] + Q_MPC[3,5] * arrMpcErr[1,5] + Q_MPC[3,6] * arrMpcErr[1,6] + Q_MPC[3,7] * arrMpcErr[1,7] + A_Sys[0,3] * lambda_Costate[2,0] + A_Sys[1,3] * lambda_Costate[2,1] + A_Sys[2,3] * lambda_Costate[2,2] + A_Sys[3,3] * lambda_Costate[2,3] + A_Sys[4,3] * lambda_Costate[2,4] + A_Sys[5,3] * lambda_Costate[2,5] + A_Sys[6,3] * lambda_Costate[2,6] + A_Sys[7,3] * lambda_Costate[2,7];
lambda_Costate[1,4] := Q_MPC[4,0] * arrMpcErr[1,0] + Q_MPC[4,1] * arrMpcErr[1,1] + Q_MPC[4,2] * arrMpcErr[1,2] + Q_MPC[4,3] * arrMpcErr[1,3] + Q_MPC[4,4] * arrMpcErr[1,4] + Q_MPC[4,5] * arrMpcErr[1,5] + Q_MPC[4,6] * arrMpcErr[1,6] + Q_MPC[4,7] * arrMpcErr[1,7] + A_Sys[0,4] * lambda_Costate[2,0] + A_Sys[1,4] * lambda_Costate[2,1] + A_Sys[2,4] * lambda_Costate[2,2] + A_Sys[3,4] * lambda_Costate[2,3] + A_Sys[4,4] * lambda_Costate[2,4] + A_Sys[5,4] * lambda_Costate[2,5] + A_Sys[6,4] * lambda_Costate[2,6] + A_Sys[7,4] * lambda_Costate[2,7];
lambda_Costate[1,5] := Q_MPC[5,0] * arrMpcErr[1,0] + Q_MPC[5,1] * arrMpcErr[1,1] + Q_MPC[5,2] * arrMpcErr[1,2] + Q_MPC[5,3] * arrMpcErr[1,3] + Q_MPC[5,4] * arrMpcErr[1,4] + Q_MPC[5,5] * arrMpcErr[1,5] + Q_MPC[5,6] * arrMpcErr[1,6] + Q_MPC[5,7] * arrMpcErr[1,7] + A_Sys[0,5] * lambda_Costate[2,0] + A_Sys[1,5] * lambda_Costate[2,1] + A_Sys[2,5] * lambda_Costate[2,2] + A_Sys[3,5] * lambda_Costate[2,3] + A_Sys[4,5] * lambda_Costate[2,4] + A_Sys[5,5] * lambda_Costate[2,5] + A_Sys[6,5] * lambda_Costate[2,6] + A_Sys[7,5] * lambda_Costate[2,7];
lambda_Costate[1,6] := Q_MPC[6,0] * arrMpcErr[1,0] + Q_MPC[6,1] * arrMpcErr[1,1] + Q_MPC[6,2] * arrMpcErr[1,2] + Q_MPC[6,3] * arrMpcErr[1,3] + Q_MPC[6,4] * arrMpcErr[1,4] + Q_MPC[6,5] * arrMpcErr[1,5] + Q_MPC[6,6] * arrMpcErr[1,6] + Q_MPC[6,7] * arrMpcErr[1,7] + A_Sys[0,6] * lambda_Costate[2,0] + A_Sys[1,6] * lambda_Costate[2,1] + A_Sys[2,6] * lambda_Costate[2,2] + A_Sys[3,6] * lambda_Costate[2,3] + A_Sys[4,6] * lambda_Costate[2,4] + A_Sys[5,6] * lambda_Costate[2,5] + A_Sys[6,6] * lambda_Costate[2,6] + A_Sys[7,6] * lambda_Costate[2,7];
lambda_Costate[1,7] := Q_MPC[7,0] * arrMpcErr[1,0] + Q_MPC[7,1] * arrMpcErr[1,1] + Q_MPC[7,2] * arrMpcErr[1,2] + Q_MPC[7,3] * arrMpcErr[1,3] + Q_MPC[7,4] * arrMpcErr[1,4] + Q_MPC[7,5] * arrMpcErr[1,5] + Q_MPC[7,6] * arrMpcErr[1,6] + Q_MPC[7,7] * arrMpcErr[1,7] + A_Sys[0,7] * lambda_Costate[2,0] + A_Sys[1,7] * lambda_Costate[2,1] + A_Sys[2,7] * lambda_Costate[2,2] + A_Sys[3,7] * lambda_Costate[2,3] + A_Sys[4,7] * lambda_Costate[2,4] + A_Sys[5,7] * lambda_Costate[2,5] + A_Sys[6,7] * lambda_Costate[2,6] + A_Sys[7,7] * lambda_Costate[2,7];
arrMpcGrad[1,0] := R_MPC[0,0] * u_Horiz[1,0] + B_Sys[0,0] * lambda_Costate[2,0] + B_Sys[1,0] * lambda_Costate[2,1] + B_Sys[2,0] * lambda_Costate[2,2] + B_Sys[3,0] * lambda_Costate[2,3] + B_Sys[4,0] * lambda_Costate[2,4] + B_Sys[5,0] * lambda_Costate[2,5] + B_Sys[6,0] * lambda_Costate[2,6] + B_Sys[7,0] * lambda_Costate[2,7];
arrMpcGrad[1,1] := R_MPC[1,1] * u_Horiz[1,1] + B_Sys[0,1] * lambda_Costate[2,0] + B_Sys[1,1] * lambda_Costate[2,1] + B_Sys[2,1] * lambda_Costate[2,2] + B_Sys[3,1] * lambda_Costate[2,3] + B_Sys[4,1] * lambda_Costate[2,4] + B_Sys[5,1] * lambda_Costate[2,5] + B_Sys[6,1] * lambda_Costate[2,6] + B_Sys[7,1] * lambda_Costate[2,7];
arrMpcGrad[1,2] := R_MPC[2,2] * u_Horiz[1,2] + B_Sys[0,2] * lambda_Costate[2,0] + B_Sys[1,2] * lambda_Costate[2,1] + B_Sys[2,2] * lambda_Costate[2,2] + B_Sys[3,2] * lambda_Costate[2,3] + B_Sys[4,2] * lambda_Costate[2,4] + B_Sys[5,2] * lambda_Costate[2,5] + B_Sys[6,2] * lambda_Costate[2,6] + B_Sys[7,2] * lambda_Costate[2,7];
arrMpcGrad[1,3] := R_MPC[3,3] * u_Horiz[1,3] + B_Sys[0,3] * lambda_Costate[2,0] + B_Sys[1,3] * lambda_Costate[2,1] + B_Sys[2,3] * lambda_Costate[2,2] + B_Sys[3,3] * lambda_Costate[2,3] + B_Sys[4,3] * lambda_Costate[2,4] + B_Sys[5,3] * lambda_Costate[2,5] + B_Sys[6,3] * lambda_Costate[2,6] + B_Sys[7,3] * lambda_Costate[2,7];
arrMpcGrad[1,4] := R_MPC[4,4] * u_Horiz[1,4] + B_Sys[0,4] * lambda_Costate[2,0] + B_Sys[1,4] * lambda_Costate[2,1] + B_Sys[2,4] * lambda_Costate[2,2] + B_Sys[3,4] * lambda_Costate[2,3] + B_Sys[4,4] * lambda_Costate[2,4] + B_Sys[5,4] * lambda_Costate[2,5] + B_Sys[6,4] * lambda_Costate[2,6] + B_Sys[7,4] * lambda_Costate[2,7];
arrMpcGrad[1,5] := R_MPC[5,5] * u_Horiz[1,5] + B_Sys[0,5] * lambda_Costate[2,0] + B_Sys[1,5] * lambda_Costate[2,1] + B_Sys[2,5] * lambda_Costate[2,2] + B_Sys[3,5] * lambda_Costate[2,3] + B_Sys[4,5] * lambda_Costate[2,4] + B_Sys[5,5] * lambda_Costate[2,5] + B_Sys[6,5] * lambda_Costate[2,6] + B_Sys[7,5] * lambda_Costate[2,7];

(* Pass 2 Backward Costate & Control Gradient at k=0 *)
lambda_Costate[0,0] := Q_MPC[0,0] * arrMpcErr[0,0] + Q_MPC[0,1] * arrMpcErr[0,1] + Q_MPC[0,2] * arrMpcErr[0,2] + Q_MPC[0,3] * arrMpcErr[0,3] + Q_MPC[0,4] * arrMpcErr[0,4] + Q_MPC[0,5] * arrMpcErr[0,5] + Q_MPC[0,6] * arrMpcErr[0,6] + Q_MPC[0,7] * arrMpcErr[0,7] + A_Sys[0,0] * lambda_Costate[1,0] + A_Sys[1,0] * lambda_Costate[1,1] + A_Sys[2,0] * lambda_Costate[1,2] + A_Sys[3,0] * lambda_Costate[1,3] + A_Sys[4,0] * lambda_Costate[1,4] + A_Sys[5,0] * lambda_Costate[1,5] + A_Sys[6,0] * lambda_Costate[1,6] + A_Sys[7,0] * lambda_Costate[1,7];
lambda_Costate[0,1] := Q_MPC[1,0] * arrMpcErr[0,0] + Q_MPC[1,1] * arrMpcErr[0,1] + Q_MPC[1,2] * arrMpcErr[0,2] + Q_MPC[1,3] * arrMpcErr[0,3] + Q_MPC[1,4] * arrMpcErr[0,4] + Q_MPC[1,5] * arrMpcErr[0,5] + Q_MPC[1,6] * arrMpcErr[0,6] + Q_MPC[1,7] * arrMpcErr[0,7] + A_Sys[0,1] * lambda_Costate[1,0] + A_Sys[1,1] * lambda_Costate[1,1] + A_Sys[2,1] * lambda_Costate[1,2] + A_Sys[3,1] * lambda_Costate[1,3] + A_Sys[4,1] * lambda_Costate[1,4] + A_Sys[5,1] * lambda_Costate[1,5] + A_Sys[6,1] * lambda_Costate[1,6] + A_Sys[7,1] * lambda_Costate[1,7];
lambda_Costate[0,2] := Q_MPC[2,0] * arrMpcErr[0,0] + Q_MPC[2,1] * arrMpcErr[0,1] + Q_MPC[2,2] * arrMpcErr[0,2] + Q_MPC[2,3] * arrMpcErr[0,3] + Q_MPC[2,4] * arrMpcErr[0,4] + Q_MPC[2,5] * arrMpcErr[0,5] + Q_MPC[2,6] * arrMpcErr[0,6] + Q_MPC[2,7] * arrMpcErr[0,7] + A_Sys[0,2] * lambda_Costate[1,0] + A_Sys[1,2] * lambda_Costate[1,1] + A_Sys[2,2] * lambda_Costate[1,2] + A_Sys[3,2] * lambda_Costate[1,3] + A_Sys[4,2] * lambda_Costate[1,4] + A_Sys[5,2] * lambda_Costate[1,5] + A_Sys[6,2] * lambda_Costate[1,6] + A_Sys[7,2] * lambda_Costate[1,7];
lambda_Costate[0,3] := Q_MPC[3,0] * arrMpcErr[0,0] + Q_MPC[3,1] * arrMpcErr[0,1] + Q_MPC[3,2] * arrMpcErr[0,2] + Q_MPC[3,3] * arrMpcErr[0,3] + Q_MPC[3,4] * arrMpcErr[0,4] + Q_MPC[3,5] * arrMpcErr[0,5] + Q_MPC[3,6] * arrMpcErr[0,6] + Q_MPC[3,7] * arrMpcErr[0,7] + A_Sys[0,3] * lambda_Costate[1,0] + A_Sys[1,3] * lambda_Costate[1,1] + A_Sys[2,3] * lambda_Costate[1,2] + A_Sys[3,3] * lambda_Costate[1,3] + A_Sys[4,3] * lambda_Costate[1,4] + A_Sys[5,3] * lambda_Costate[1,5] + A_Sys[6,3] * lambda_Costate[1,6] + A_Sys[7,3] * lambda_Costate[1,7];
lambda_Costate[0,4] := Q_MPC[4,0] * arrMpcErr[0,0] + Q_MPC[4,1] * arrMpcErr[0,1] + Q_MPC[4,2] * arrMpcErr[0,2] + Q_MPC[4,3] * arrMpcErr[0,3] + Q_MPC[4,4] * arrMpcErr[0,4] + Q_MPC[4,5] * arrMpcErr[0,5] + Q_MPC[4,6] * arrMpcErr[0,6] + Q_MPC[4,7] * arrMpcErr[0,7] + A_Sys[0,4] * lambda_Costate[1,0] + A_Sys[1,4] * lambda_Costate[1,1] + A_Sys[2,4] * lambda_Costate[1,2] + A_Sys[3,4] * lambda_Costate[1,3] + A_Sys[4,4] * lambda_Costate[1,4] + A_Sys[5,4] * lambda_Costate[1,5] + A_Sys[6,4] * lambda_Costate[1,6] + A_Sys[7,4] * lambda_Costate[1,7];
lambda_Costate[0,5] := Q_MPC[5,0] * arrMpcErr[0,0] + Q_MPC[5,1] * arrMpcErr[0,1] + Q_MPC[5,2] * arrMpcErr[0,2] + Q_MPC[5,3] * arrMpcErr[0,3] + Q_MPC[5,4] * arrMpcErr[0,4] + Q_MPC[5,5] * arrMpcErr[0,5] + Q_MPC[5,6] * arrMpcErr[0,6] + Q_MPC[5,7] * arrMpcErr[0,7] + A_Sys[0,5] * lambda_Costate[1,0] + A_Sys[1,5] * lambda_Costate[1,1] + A_Sys[2,5] * lambda_Costate[1,2] + A_Sys[3,5] * lambda_Costate[1,3] + A_Sys[4,5] * lambda_Costate[1,4] + A_Sys[5,5] * lambda_Costate[1,5] + A_Sys[6,5] * lambda_Costate[1,6] + A_Sys[7,5] * lambda_Costate[1,7];
lambda_Costate[0,6] := Q_MPC[6,0] * arrMpcErr[0,0] + Q_MPC[6,1] * arrMpcErr[0,1] + Q_MPC[6,2] * arrMpcErr[0,2] + Q_MPC[6,3] * arrMpcErr[0,3] + Q_MPC[6,4] * arrMpcErr[0,4] + Q_MPC[6,5] * arrMpcErr[0,5] + Q_MPC[6,6] * arrMpcErr[0,6] + Q_MPC[6,7] * arrMpcErr[0,7] + A_Sys[0,6] * lambda_Costate[1,0] + A_Sys[1,6] * lambda_Costate[1,1] + A_Sys[2,6] * lambda_Costate[1,2] + A_Sys[3,6] * lambda_Costate[1,3] + A_Sys[4,6] * lambda_Costate[1,4] + A_Sys[5,6] * lambda_Costate[1,5] + A_Sys[6,6] * lambda_Costate[1,6] + A_Sys[7,6] * lambda_Costate[1,7];
lambda_Costate[0,7] := Q_MPC[7,0] * arrMpcErr[0,0] + Q_MPC[7,1] * arrMpcErr[0,1] + Q_MPC[7,2] * arrMpcErr[0,2] + Q_MPC[7,3] * arrMpcErr[0,3] + Q_MPC[7,4] * arrMpcErr[0,4] + Q_MPC[7,5] * arrMpcErr[0,5] + Q_MPC[7,6] * arrMpcErr[0,6] + Q_MPC[7,7] * arrMpcErr[0,7] + A_Sys[0,7] * lambda_Costate[1,0] + A_Sys[1,7] * lambda_Costate[1,1] + A_Sys[2,7] * lambda_Costate[1,2] + A_Sys[3,7] * lambda_Costate[1,3] + A_Sys[4,7] * lambda_Costate[1,4] + A_Sys[5,7] * lambda_Costate[1,5] + A_Sys[6,7] * lambda_Costate[1,6] + A_Sys[7,7] * lambda_Costate[1,7];
arrMpcGrad[0,0] := R_MPC[0,0] * u_Horiz[0,0] + B_Sys[0,0] * lambda_Costate[1,0] + B_Sys[1,0] * lambda_Costate[1,1] + B_Sys[2,0] * lambda_Costate[1,2] + B_Sys[3,0] * lambda_Costate[1,3] + B_Sys[4,0] * lambda_Costate[1,4] + B_Sys[5,0] * lambda_Costate[1,5] + B_Sys[6,0] * lambda_Costate[1,6] + B_Sys[7,0] * lambda_Costate[1,7];
arrMpcGrad[0,1] := R_MPC[1,1] * u_Horiz[0,1] + B_Sys[0,1] * lambda_Costate[1,0] + B_Sys[1,1] * lambda_Costate[1,1] + B_Sys[2,1] * lambda_Costate[1,2] + B_Sys[3,1] * lambda_Costate[1,3] + B_Sys[4,1] * lambda_Costate[1,4] + B_Sys[5,1] * lambda_Costate[1,5] + B_Sys[6,1] * lambda_Costate[1,6] + B_Sys[7,1] * lambda_Costate[1,7];
arrMpcGrad[0,2] := R_MPC[2,2] * u_Horiz[0,2] + B_Sys[0,2] * lambda_Costate[1,0] + B_Sys[1,2] * lambda_Costate[1,1] + B_Sys[2,2] * lambda_Costate[1,2] + B_Sys[3,2] * lambda_Costate[1,3] + B_Sys[4,2] * lambda_Costate[1,4] + B_Sys[5,2] * lambda_Costate[1,5] + B_Sys[6,2] * lambda_Costate[1,6] + B_Sys[7,2] * lambda_Costate[1,7];
arrMpcGrad[0,3] := R_MPC[3,3] * u_Horiz[0,3] + B_Sys[0,3] * lambda_Costate[1,0] + B_Sys[1,3] * lambda_Costate[1,1] + B_Sys[2,3] * lambda_Costate[1,2] + B_Sys[3,3] * lambda_Costate[1,3] + B_Sys[4,3] * lambda_Costate[1,4] + B_Sys[5,3] * lambda_Costate[1,5] + B_Sys[6,3] * lambda_Costate[1,6] + B_Sys[7,3] * lambda_Costate[1,7];
arrMpcGrad[0,4] := R_MPC[4,4] * u_Horiz[0,4] + B_Sys[0,4] * lambda_Costate[1,0] + B_Sys[1,4] * lambda_Costate[1,1] + B_Sys[2,4] * lambda_Costate[1,2] + B_Sys[3,4] * lambda_Costate[1,3] + B_Sys[4,4] * lambda_Costate[1,4] + B_Sys[5,4] * lambda_Costate[1,5] + B_Sys[6,4] * lambda_Costate[1,6] + B_Sys[7,4] * lambda_Costate[1,7];
arrMpcGrad[0,5] := R_MPC[5,5] * u_Horiz[0,5] + B_Sys[0,5] * lambda_Costate[1,0] + B_Sys[1,5] * lambda_Costate[1,1] + B_Sys[2,5] * lambda_Costate[1,2] + B_Sys[3,5] * lambda_Costate[1,3] + B_Sys[4,5] * lambda_Costate[1,4] + B_Sys[5,5] * lambda_Costate[1,5] + B_Sys[6,5] * lambda_Costate[1,6] + B_Sys[7,5] * lambda_Costate[1,7];

(* --- Pass 2 Projected Gradient Step with Box & Slew Rate Clamping --- *)
rMpcStepCmd := u_Horiz[0,0] - rMpcAlphaEff * arrMpcGrad[0,0];
rMpcDeltaU := rMpcStepCmd - u_Prev[0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Prev[0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Prev[0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[0,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,1] - rMpcAlphaEff * arrMpcGrad[0,1];
rMpcDeltaU := rMpcStepCmd - u_Prev[1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Prev[1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Prev[1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[0,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,2] - rMpcAlphaEff * arrMpcGrad[0,2];
rMpcDeltaU := rMpcStepCmd - u_Prev[2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Prev[2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Prev[2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[0,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,3] - rMpcAlphaEff * arrMpcGrad[0,3];
rMpcDeltaU := rMpcStepCmd - u_Prev[3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Prev[3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Prev[3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[0,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,4] - rMpcAlphaEff * arrMpcGrad[0,4];
rMpcDeltaU := rMpcStepCmd - u_Prev[4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Prev[4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Prev[4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[0,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,5] - rMpcAlphaEff * arrMpcGrad[0,5];
rMpcDeltaU := rMpcStepCmd - u_Prev[5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Prev[5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Prev[5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[0,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,0] - rMpcAlphaEff * arrMpcGrad[1,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[0,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[0,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[1,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,1] - rMpcAlphaEff * arrMpcGrad[1,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[0,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[0,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[1,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,2] - rMpcAlphaEff * arrMpcGrad[1,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[0,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[0,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[1,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,3] - rMpcAlphaEff * arrMpcGrad[1,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[0,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[0,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[1,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,4] - rMpcAlphaEff * arrMpcGrad[1,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[0,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[0,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[1,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,5] - rMpcAlphaEff * arrMpcGrad[1,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[0,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[0,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[1,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,0] - rMpcAlphaEff * arrMpcGrad[2,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[1,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[1,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[2,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,1] - rMpcAlphaEff * arrMpcGrad[2,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[1,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[1,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[2,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,2] - rMpcAlphaEff * arrMpcGrad[2,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[1,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[1,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[2,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,3] - rMpcAlphaEff * arrMpcGrad[2,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[1,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[1,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[2,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,4] - rMpcAlphaEff * arrMpcGrad[2,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[1,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[1,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[2,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,5] - rMpcAlphaEff * arrMpcGrad[2,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[1,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[1,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[2,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,0] - rMpcAlphaEff * arrMpcGrad[3,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[2,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[2,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[3,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,1] - rMpcAlphaEff * arrMpcGrad[3,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[2,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[2,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[3,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,2] - rMpcAlphaEff * arrMpcGrad[3,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[2,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[2,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[3,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,3] - rMpcAlphaEff * arrMpcGrad[3,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[2,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[2,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[3,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,4] - rMpcAlphaEff * arrMpcGrad[3,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[2,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[2,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[3,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,5] - rMpcAlphaEff * arrMpcGrad[3,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[2,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[2,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[3,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,0] - rMpcAlphaEff * arrMpcGrad[4,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[3,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[3,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[4,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,1] - rMpcAlphaEff * arrMpcGrad[4,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[3,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[3,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[4,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,2] - rMpcAlphaEff * arrMpcGrad[4,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[3,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[3,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[4,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,3] - rMpcAlphaEff * arrMpcGrad[4,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[3,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[3,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[4,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,4] - rMpcAlphaEff * arrMpcGrad[4,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[3,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[3,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[4,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,5] - rMpcAlphaEff * arrMpcGrad[4,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[3,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[3,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[4,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,0] - rMpcAlphaEff * arrMpcGrad[5,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[4,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[4,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[5,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,1] - rMpcAlphaEff * arrMpcGrad[5,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[4,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[4,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[5,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,2] - rMpcAlphaEff * arrMpcGrad[5,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[4,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[4,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[5,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,3] - rMpcAlphaEff * arrMpcGrad[5,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[4,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[4,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[5,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,4] - rMpcAlphaEff * arrMpcGrad[5,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[4,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[4,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[5,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,5] - rMpcAlphaEff * arrMpcGrad[5,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[4,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[4,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[5,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,0] - rMpcAlphaEff * arrMpcGrad[6,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[5,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[5,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[6,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,1] - rMpcAlphaEff * arrMpcGrad[6,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[5,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[5,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[6,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,2] - rMpcAlphaEff * arrMpcGrad[6,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[5,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[5,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[6,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,3] - rMpcAlphaEff * arrMpcGrad[6,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[5,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[5,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[6,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,4] - rMpcAlphaEff * arrMpcGrad[6,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[5,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[5,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[6,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,5] - rMpcAlphaEff * arrMpcGrad[6,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[5,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[5,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[6,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,0] - rMpcAlphaEff * arrMpcGrad[7,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,0];
IF rMpcDeltaU > deltaU_Max[0] THEN
    rMpcStepCmd := u_Horiz[6,0] + deltaU_Max[0];
ELSIF rMpcDeltaU < (-deltaU_Max[0]) THEN
    rMpcStepCmd := u_Horiz[6,0] - deltaU_Max[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[7,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,1] - rMpcAlphaEff * arrMpcGrad[7,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,1];
IF rMpcDeltaU > deltaU_Max[1] THEN
    rMpcStepCmd := u_Horiz[6,1] + deltaU_Max[1];
ELSIF rMpcDeltaU < (-deltaU_Max[1]) THEN
    rMpcStepCmd := u_Horiz[6,1] - deltaU_Max[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[7,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,2] - rMpcAlphaEff * arrMpcGrad[7,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,2];
IF rMpcDeltaU > deltaU_Max[2] THEN
    rMpcStepCmd := u_Horiz[6,2] + deltaU_Max[2];
ELSIF rMpcDeltaU < (-deltaU_Max[2]) THEN
    rMpcStepCmd := u_Horiz[6,2] - deltaU_Max[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[7,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,3] - rMpcAlphaEff * arrMpcGrad[7,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,3];
IF rMpcDeltaU > deltaU_Max[3] THEN
    rMpcStepCmd := u_Horiz[6,3] + deltaU_Max[3];
ELSIF rMpcDeltaU < (-deltaU_Max[3]) THEN
    rMpcStepCmd := u_Horiz[6,3] - deltaU_Max[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[7,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,4] - rMpcAlphaEff * arrMpcGrad[7,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,4];
IF rMpcDeltaU > deltaU_Max[4] THEN
    rMpcStepCmd := u_Horiz[6,4] + deltaU_Max[4];
ELSIF rMpcDeltaU < (-deltaU_Max[4]) THEN
    rMpcStepCmd := u_Horiz[6,4] - deltaU_Max[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[7,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,5] - rMpcAlphaEff * arrMpcGrad[7,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,5];
IF rMpcDeltaU > deltaU_Max[5] THEN
    rMpcStepCmd := u_Horiz[6,5] + deltaU_Max[5];
ELSIF rMpcDeltaU < (-deltaU_Max[5]) THEN
    rMpcStepCmd := u_Horiz[6,5] - deltaU_Max[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[7,5] := rMpcStepCmd;
rMpcCostPrev := rMpcCostCurr;

(* ============================================================================ *)
(* 3.3 SQUEEGEE HYDRODYNAMIC DRAG FEEDFORWARD & BUMPLESS HANDOFF                *)
(* ============================================================================ *)
rSqueegeeDownforceFeedfwd_N := rEstPasteRollingDrag_N * SIN(rSpPrintAngle_deg * 3.14159265 / 180.0);

IF bAutoMode AND bEnable AND (NOT bSifGlobalLatched) THEN
    u_Control[0] := u_Horiz[0,0] + (rSqueegeeDownforceFeedfwd_N * 0.50);
    u_Control[1] := u_Horiz[0,1] + (rSqueegeeDownforceFeedfwd_N * 0.50);
    u_Control[2] := u_Horiz[0,2];
    u_Control[3] := u_Horiz[0,3];
    u_Control[4] := u_Horiz[0,4];
    u_Control[5] := u_Horiz[0,5];
ELSE
    (* Manual mode trim: Direct feedthrough of recipe setpoints *)
    u_Control[0] := rSpSqueegeeDownforce_N * 0.50;
    u_Control[1] := rSpSqueegeeDownforce_N * 0.50;
    u_Control[2] := 0.0;
    u_Control[3] := 0.0;
    u_Control[4] := 0.0;
    u_Control[5] := 0.0;
    (* Bumpless warm-start tracking in manual mode *)
    u_Horiz[0,0] := u_Control[0];
    u_Horiz[0,1] := u_Control[1];
    u_Horiz[0,2] := u_Control[2];
    u_Horiz[0,3] := u_Control[3];
    u_Horiz[0,4] := u_Control[4];
    u_Horiz[0,5] := u_Control[5];
    u_Horiz[1,0] := u_Control[0];
    u_Horiz[1,1] := u_Control[1];
    u_Horiz[1,2] := u_Control[2];
    u_Horiz[1,3] := u_Control[3];
    u_Horiz[1,4] := u_Control[4];
    u_Horiz[1,5] := u_Control[5];
    u_Horiz[2,0] := u_Control[0];
    u_Horiz[2,1] := u_Control[1];
    u_Horiz[2,2] := u_Control[2];
    u_Horiz[2,3] := u_Control[3];
    u_Horiz[2,4] := u_Control[4];
    u_Horiz[2,5] := u_Control[5];
    u_Horiz[3,0] := u_Control[0];
    u_Horiz[3,1] := u_Control[1];
    u_Horiz[3,2] := u_Control[2];
    u_Horiz[3,3] := u_Control[3];
    u_Horiz[3,4] := u_Control[4];
    u_Horiz[3,5] := u_Control[5];
    u_Horiz[4,0] := u_Control[0];
    u_Horiz[4,1] := u_Control[1];
    u_Horiz[4,2] := u_Control[2];
    u_Horiz[4,3] := u_Control[3];
    u_Horiz[4,4] := u_Control[4];
    u_Horiz[4,5] := u_Control[5];
    u_Horiz[5,0] := u_Control[0];
    u_Horiz[5,1] := u_Control[1];
    u_Horiz[5,2] := u_Control[2];
    u_Horiz[5,3] := u_Control[3];
    u_Horiz[5,4] := u_Control[4];
    u_Horiz[5,5] := u_Control[5];
    u_Horiz[6,0] := u_Control[0];
    u_Horiz[6,1] := u_Control[1];
    u_Horiz[6,2] := u_Control[2];
    u_Horiz[6,3] := u_Control[3];
    u_Horiz[6,4] := u_Control[4];
    u_Horiz[6,5] := u_Control[5];
    u_Horiz[7,0] := u_Control[0];
    u_Horiz[7,1] := u_Control[1];
    u_Horiz[7,2] := u_Control[2];
    u_Horiz[7,3] := u_Control[3];
    u_Horiz[7,4] := u_Control[4];
    u_Horiz[7,5] := u_Control[5];
END_IF;

(* Final Actuator Box Saturation & Storage for Next Cycle *)
IF u_Control[0] > u_Max[0] THEN u_Control[0] := u_Max[0]; END_IF;
IF u_Control[0] < u_Min[0] THEN u_Control[0] := u_Min[0]; END_IF;
u_Prev[0] := u_Control[0];
IF u_Control[1] > u_Max[1] THEN u_Control[1] := u_Max[1]; END_IF;
IF u_Control[1] < u_Min[1] THEN u_Control[1] := u_Min[1]; END_IF;
u_Prev[1] := u_Control[1];
IF u_Control[2] > u_Max[2] THEN u_Control[2] := u_Max[2]; END_IF;
IF u_Control[2] < u_Min[2] THEN u_Control[2] := u_Min[2]; END_IF;
u_Prev[2] := u_Control[2];
IF u_Control[3] > u_Max[3] THEN u_Control[3] := u_Max[3]; END_IF;
IF u_Control[3] < u_Min[3] THEN u_Control[3] := u_Min[3]; END_IF;
u_Prev[3] := u_Control[3];
IF u_Control[4] > u_Max[4] THEN u_Control[4] := u_Max[4]; END_IF;
IF u_Control[4] < u_Min[4] THEN u_Control[4] := u_Min[4]; END_IF;
u_Prev[4] := u_Control[4];
IF u_Control[5] > u_Max[5] THEN u_Control[5] := u_Max[5]; END_IF;
IF u_Control[5] < u_Min[5] THEN u_Control[5] := u_Min[5]; END_IF;
u_Prev[5] := u_Control[5];

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(* ============================================================================ *)
(* PackML States: 0=UNDEFINED, 1=CLEARING, 2=STOPPED, 3=STARTING, 4=IDLE,       *)
(* 5=SUSPENDING, 6=SUSPENDED, 7=UNSUSPENDING, 8=HOLDING, 9=HELD, 10=UNHOLDING,   *)
(* 11=EXECUTE, 12=COMPLETING, 13=COMPLETE, 14=ABORTING, 15=ABORTED,             *)
(* 16=RESETTING, 17=STOPPING                                                   *)
(* ============================================================================ *)

IF eState <> ePrevState THEN
    rStateDwell_ms := 0.0;
    ePrevState := eState;
ELSE
    rStateDwell_ms := rStateDwell_ms + rCycleTime_ms;
END_IF;

(* Highest-Priority Safety & Operator Abort Pre-emption *)
IF (bSifGlobalLatched OR bCmdAbort) AND (eState <> 14) AND (eState <> 15) THEN
    eState := 14; (* Transition to ABORTING *)
END_IF;

(* Default Motion and Actuator Commands before State-Specific Execution *)
bReadyToPrint := FALSE;
bPrintingActive := FALSE;
bCycleCompleted := FALSE;
bCmdLane1ConveyorRun := FALSE;
bCmdLane2ConveyorRun := FALSE;
bCmdSolventPumpEnable := FALSE;
bCmdWiperPaperAdvance := FALSE;
bCmdPasteDispenserRun := FALSE;

CASE eState OF

    0: (* ---------------- UNDEFINED ---------------- *)
        sPackMLState := 'UNDEFINED';
        rDynamicRefFrontForce_N := 0.0;
        rDynamicRefRearForce_N := 0.0;
        rDynamicRefSpeed_mms := 0.0;
        rDynamicRefSepSpeed_ums := 0.0;
        rDynamicRefVac_mbar := 0.0;
        IF bSifGlobalLatched THEN
            eState := 14;
        ELSE
            eState := 2;
        END_IF;

    1: (* ---------------- CLEARING ----------------- *)
        sPackMLState := 'CLEARING';
        rDynamicRefFrontForce_N := 0.0;
        rDynamicRefRearForce_N := 0.0;
        rDynamicRefSpeed_mms := 0.0;
        rDynamicRefSepSpeed_ums := 0.0;
        rDynamicRefVac_mbar := 0.0;
        bCmdLane1ClampClose := FALSE;
        bCmdLane2ClampClose := FALSE;
        bCmdLane1NestVacuumOn := FALSE;
        bCmdLane2NestVacuumOn := FALSE;
        iSubStep := 0;
        IF (NOT bSifGlobalLatched) AND (rStateDwell_ms >= 500.0) THEN
            eState := 2; (* Transition to STOPPED *)
        END_IF;

    2: (* ---------------- STOPPED ------------------ *)
        sPackMLState := 'STOPPED';
        rDynamicRefFrontForce_N := 0.0;
        rDynamicRefRearForce_N := 0.0;
        rDynamicRefSpeed_mms := 0.0;
        rDynamicRefSepSpeed_ums := 0.0;
        rDynamicRefVac_mbar := 0.0;
        iSubStep := 0;
        IF bCmdReset AND bEnable AND (NOT bSifGlobalLatched) THEN
            eState := 16; (* Transition to RESETTING *)
        END_IF;

    3: (* ---------------- STARTING ----------------- *)
        sPackMLState := 'STARTING';
        rDynamicRefFrontForce_N := 0.0;
        rDynamicRefRearForce_N := 0.0;
        rDynamicRefSpeed_mms := 0.0;
        rDynamicRefSepSpeed_ums := 0.0;
        rDynamicRefVac_mbar := 0.0;
        IF bCmdStop THEN
            eState := 17; (* Transition to STOPPING *)
        ELSIF (rStateDwell_ms >= 600.0) AND (NOT bSifGlobalLatched) THEN
            eState := 4; (* Transition to IDLE *)
        END_IF;

    4: (* ---------------- IDLE --------------------- *)
        sPackMLState := 'IDLE';
        rDynamicRefFrontForce_N := 0.0;
        rDynamicRefRearForce_N := 0.0;
        rDynamicRefSpeed_mms := 0.0;
        rDynamicRefSepSpeed_ums := 0.0;
        rDynamicRefVac_mbar := 0.0;
        bReadyToPrint := TRUE;
        IF bCmdStop THEN
            eState := 17;
        ELSIF bCmdStart AND bEnable AND (NOT bSifGlobalLatched) THEN
            iSubStep := 0;
            rSubStepTimer_ms := 0.0;
            rCycleTimer_s := 0.0;
            eState := 11; (* Transition to EXECUTE *)
        END_IF;

    5: (* ---------------- SUSPENDING --------------- *)
        sPackMLState := 'SUSPENDING';
        rDynamicRefSpeed_mms := 0.0;
        IF rStateDwell_ms >= 200.0 THEN eState := 6; END_IF;

    6: (* ---------------- SUSPENDED ---------------- *)
        sPackMLState := 'SUSPENDED';
        IF bCmdUnsuspend THEN eState := 7; END_IF;

    7: (* ---------------- UNSUSPENDING ------------- *)
        sPackMLState := 'UNSUSPENDING';
        IF rStateDwell_ms >= 200.0 THEN eState := 11; END_IF;

    8: (* ---------------- HOLDING ------------------ *)
        sPackMLState := 'HOLDING';
        rDynamicRefSpeed_mms := 0.0;
        IF rStateDwell_ms >= 250.0 THEN eState := 9; END_IF;

    9: (* ---------------- HELD --------------------- *)
        sPackMLState := 'HELD';
        IF bCmdUnhold THEN eState := 10; END_IF;

    10: (* --------------- UNHOLDING ---------------- *)
        sPackMLState := 'UNHOLDING';
        IF rStateDwell_ms >= 250.0 THEN eState := 11; END_IF;

    11: (* =============== EXECUTE =================== *)
        sPackMLState := 'EXECUTE';
        rCycleTimer_s := rCycleTimer_s + rDt_s;
        rSubStepTimer_ms := rSubStepTimer_ms + rCycleTime_ms;

        IF bCmdStop THEN
            eState := 17;
        ELSIF bCmdHold THEN
            eState := 8;
        ELSIF bCmdSuspend THEN
            eState := 5;
        ELSE
            (* 16-Step SMT Stencil Printing Execute Sub-Sequencer *)
            CASE iSubStep OF
                0: (* Step 0: Ready & Verify Board Presence *)
                    bReadyToPrint := TRUE;
                    rDynamicRefFrontForce_N := 0.0;
                    rDynamicRefRearForce_N := 0.0;
                    rDynamicRefSpeed_mms := 0.0;
                    rDynamicRefSepSpeed_ums := 0.0;
                    rDynamicRefVac_mbar := 0.0;
                    IF bActiveLaneIsLane1 THEN
                        IF rLane1BoardInPosSensor OR (rSubStepTimer_ms >= 100.0) THEN
                            iSubStep := 1;
                            rSubStepTimer_ms := 0.0;
                        END_IF;
                    ELSE
                        IF rLane2BoardInPosSensor OR (rSubStepTimer_ms >= 100.0) THEN
                            iSubStep := 1;
                            rSubStepTimer_ms := 0.0;
                        END_IF;
                    END_IF;

                1: (* Step 1: Conveyor Infeed & Stop Pin Clamping *)
                    IF bActiveLaneIsLane1 THEN
                        bCmdLane1ConveyorRun := TRUE;
                        rCmdLane1ConveyorSpeed_mms := 300.0;
                    ELSE
                        bCmdLane2ConveyorRun := TRUE;
                        rCmdLane2ConveyorSpeed_mms := 300.0;
                    END_IF;
                    IF rSubStepTimer_ms >= 600.0 THEN
                        bCmdLane1ConveyorRun := FALSE;
                        bCmdLane2ConveyorRun := FALSE;
                        iSubStep := 2;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                2: (* Step 2: Edge Snugger Clamp & Vacuum Table Lift to Contact *)
                    IF bActiveLaneIsLane1 THEN
                        bCmdLane1ClampClose := TRUE;
                        bCmdLane1NestVacuumOn := TRUE;
                    ELSE
                        bCmdLane2ClampClose := TRUE;
                        bCmdLane2NestVacuumOn := TRUE;
                    END_IF;
                    rCmdZLiftTargetPos_mm := 12.0; (* Elevate to contact height *)
                    rDynamicRefSepSpeed_ums := 2500.0;
                    IF rSubStepTimer_ms >= 450.0 THEN
                        iSubStep := 3;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                3: (* Step 3: Vision Dual-Camera Scan PCB Fiducials *)
                    IF bPcbFidCaptured OR (rSubStepTimer_ms >= 350.0) THEN
                        iSubStep := 4;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                4: (* Step 4: Vision Scan Stencil Fiducials & Calculate Delta *)
                    IF bStencilFidCaptured OR (rSubStepTimer_ms >= 350.0) THEN
                        iSubStep := 5;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                5: (* Step 5: Downstream 3D SPI Closed-Loop Auto-Offset & UVW Stage Motion *)
                    rCmdUvwStageX_um := rVisionAlignErrX_um + rEstSpiCorrOffsetX_um;
                    rCmdUvwStageY_um := rVisionAlignErrY_um + rEstSpiCorrOffsetY_um;
                    rCmdUvwStageTheta_urad := rVisionAlignErrTheta_urad + rEstSpiCorrOffsetTheta_urad;
                    IF rSubStepTimer_ms >= 200.0 THEN
                        iSubStep := 6;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                6: (* Step 6: Solder Paste Roll Triangulation & Thixotropy Check *)
                    IF bNeedKneadingCycle AND (iKneadingStrokesDone < 2) THEN
                        (* Execute dummy kneading stroke to restore shear fluidity *)
                        rDynamicRefFrontForce_N := 50.0;
                        rDynamicRefSpeed_mms := 100.0;
                        IF rSubStepTimer_ms >= 1200.0 THEN
                            iKneadingStrokesDone := iKneadingStrokesDone + 1;
                            rSubStepTimer_ms := 0.0;
                        END_IF;
                    ELSE
                        bNeedKneadingCycle := FALSE;
                        iKneadingStrokesDone := 0;
                        iSubStep := 7;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                7: (* Step 7: Auto Paste Dispenser Replenishment Check *)
                    IF rPasteRollDia_mm < 10.0 THEN
                        bCmdPasteDispenserRun := TRUE;
                        rCmdPasteDoseVolume_mg := 1500.0;
                    END_IF;
                    IF rSubStepTimer_ms >= 250.0 THEN
                        bCmdPasteDispenserRun := FALSE;
                        iSubStep := 8;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                8: (* Step 8: Squeegee Land & Pre-Pressurization *)
                    bPrintingActive := TRUE;
                    IF bStrokeIsForward THEN
                        rDynamicRefFrontForce_N := rSpSqueegeeDownforce_N;
                        rDynamicRefRearForce_N := 0.0;
                    ELSE
                        rDynamicRefFrontForce_N := 0.0;
                        rDynamicRefRearForce_N := rSpSqueegeeDownforce_N;
                    END_IF;
                    rDynamicRefSpeed_mms := 0.0;
                    IF rSubStepTimer_ms >= 200.0 THEN
                        iSubStep := 9;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                9: (* Step 9: Closed-Loop Squeegee Traverse Print Stroke *)
                    bPrintingActive := TRUE;
                    IF bStrokeIsForward THEN
                        rDynamicRefFrontForce_N := rSpSqueegeeDownforce_N;
                        rDynamicRefSpeed_mms := rSpPrintSpeed_mms;
                    ELSE
                        rDynamicRefRearForce_N := rSpSqueegeeDownforce_N;
                        rDynamicRefSpeed_mms := -rSpPrintSpeed_mms;
                    END_IF;
                    IF rSubStepTimer_ms >= 2200.0 THEN
                        bPrintingActive := FALSE;
                        bStrokeIsForward := NOT bStrokeIsForward; (* Toggle direction *)
                        rDynamicRefFrontForce_N := 0.0;
                        rDynamicRefRearForce_N := 0.0;
                        rDynamicRefSpeed_mms := 0.0;
                        iSubStep := 10;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                10: (* Step 10: Multi-Stage Stencil Peeling Separation *)
                    IF rSubStepTimer_ms < 600.0 THEN
                        (* Phase A: Slow peeling separation speed [um/s] *)
                        rDynamicRefSepSpeed_ums := rSpSeparationSpeed_ums;
                        rCmdZLiftVelocity_ums := rSpSeparationSpeed_ums;
                    ELSE
                        (* Phase B: Fast descent to transfer plane *)
                        rDynamicRefSepSpeed_ums := rSpFastSeparationSpeed_mms * 1000.0;
                        rCmdZLiftVelocity_ums := rSpFastSeparationSpeed_mms * 1000.0;
                    END_IF;
                    IF rSubStepTimer_ms >= 1000.0 THEN
                        rCmdZLiftTargetPos_mm := 0.0;
                        rDynamicRefSepSpeed_ums := 0.0;
                        iSubStep := 11;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                11: (* Step 11: 2D Post-Print Optical Inspection *)
                    IF rSubStepTimer_ms >= 250.0 THEN
                        iSubStep := 12;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                12: (* Step 12: Tooling Nest Vacuum Release & Vent Blow-off *)
                    bCmdLane1NestVacuumOn := FALSE;
                    bCmdLane2NestVacuumOn := FALSE;
                    IF rSubStepTimer_ms >= 200.0 THEN
                        iSubStep := 13;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                13: (* Step 13: Edge Snugger Unclamp & Outfeed Conveyor Run *)
                    bCmdLane1ClampClose := FALSE;
                    bCmdLane2ClampClose := FALSE;
                    IF bActiveLaneIsLane1 THEN
                        bCmdLane1ConveyorRun := TRUE;
                        rCmdLane1ConveyorSpeed_mms := 350.0;
                    ELSE
                        bCmdLane2ConveyorRun := TRUE;
                        rCmdLane2ConveyorSpeed_mms := 350.0;
                    END_IF;
                    IF rSubStepTimer_ms >= 600.0 THEN
                        bCmdLane1ConveyorRun := FALSE;
                        bCmdLane2ConveyorRun := FALSE;
                        iSubStep := 14;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                14: (* Step 14: Under-Stencil Wiper (USW) Multi-Stage Wash Cycle *)
                    IF (iBoardsSinceLastWipe >= iSpWiperFrequency_boards) OR bWipeCycleRequested OR bSpiApertureClogDetected THEN
                        CASE iWiperSubStep OF
                            0: (* Advance Wiper Trolley *)
                                rCmdWiperTrolleyVel_mms := rSpWiperStrokeSpeed_mms;
                                IF rSubStepTimer_ms >= 400.0 THEN iWiperSubStep := 1; rSubStepTimer_ms := 0.0; END_IF;
                            1: (* Wet Stage: Solvent injection *)
                                bCmdSolventPumpEnable := TRUE;
                                rCmdSolventFlow_mlmin := 15.0;
                                IF rSubStepTimer_ms >= 500.0 THEN bCmdSolventPumpEnable := FALSE; iWiperSubStep := 2; rSubStepTimer_ms := 0.0; END_IF;
                            2: (* Vacuum Stage: Solvent extraction *)
                                rCmdWiperVacuumVfd_pct := 85.0;
                                rDynamicRefVac_mbar := rSpWiperVacuum_mbar;
                                IF rSubStepTimer_ms >= 800.0 THEN iWiperSubStep := 3; rSubStepTimer_ms := 0.0; END_IF;
                            3: (* Dry Stage: Paper advance *)
                                bCmdWiperPaperAdvance := TRUE;
                                rCmdWiperVacuumVfd_pct := 0.0;
                                rDynamicRefVac_mbar := 0.0;
                                IF rSubStepTimer_ms >= 400.0 THEN bCmdWiperPaperAdvance := FALSE; iWiperSubStep := 4; rSubStepTimer_ms := 0.0; END_IF;
                            4: (* Retract Wiper Trolley to Home *)
                                rCmdWiperTrolleyVel_mms := -rSpWiperStrokeSpeed_mms;
                                IF rSubStepTimer_ms >= 500.0 THEN
                                    rCmdWiperTrolleyVel_mms := 0.0;
                                    iBoardsSinceLastWipe := 0;
                                    bWipeCycleRequested := FALSE;
                                    iWiperSubStep := 0;
                                    iSubStep := 15;
                                    rSubStepTimer_ms := 0.0;
                                END_IF;
                        END_CASE;
                    ELSE
                        iSubStep := 15;
                        rSubStepTimer_ms := 0.0;
                    END_IF;

                15: (* Step 15: Production Metrics, SPC Push & Lane Toggle *)
                    diTotalBoardsPrinted := diTotalBoardsPrinted + 1;
                    iBoardsSinceLastWipe := iBoardsSinceLastWipe + 1;
                    bCycleCompleted := TRUE;
                    rCurrentCycleTime_s := rCycleTimer_s;
                    (* Toggle production conveyor lane *)
                    IF bLane1Active AND bLane2Active THEN
                        bActiveLaneIsLane1 := NOT bActiveLaneIsLane1;
                    ELSIF bLane1Active THEN
                        bActiveLaneIsLane1 := TRUE;
                    ELSE
                        bActiveLaneIsLane1 := FALSE;
                    END_IF;
                    eState := 12; (* Transition to COMPLETING *)
            END_CASE;
        END_IF;

    12: (* --------------- COMPLETING --------------- *)
        sPackMLState := 'COMPLETING';
        IF rStateDwell_ms >= 100.0 THEN eState := 13; END_IF;

    13: (* ---------------- COMPLETE ----------------- *)
        sPackMLState := 'COMPLETE';
        IF bCmdReset OR (rStateDwell_ms >= 200.0) THEN eState := 16; END_IF;

    14: (* ---------------- ABORTING ----------------- *)
        sPackMLState := 'ABORTING';
        rDynamicRefFrontForce_N := 0.0;
        rDynamicRefRearForce_N := 0.0;
        rDynamicRefSpeed_mms := 0.0;
        rDynamicRefSepSpeed_ums := 0.0;
        rDynamicRefVac_mbar := 0.0;
        bCmdLane1ConveyorRun := FALSE;
        bCmdLane2ConveyorRun := FALSE;
        bCmdSolventPumpEnable := FALSE;
        IF rStateDwell_ms >= 400.0 THEN eState := 15; END_IF;

    15: (* ---------------- ABORTED ------------------ *)
        sPackMLState := 'ABORTED';
        IF bCmdClear AND (NOT bSifGlobalLatched) THEN eState := 1; END_IF;

    16: (* ---------------- RESETTING ---------------- *)
        sPackMLState := 'RESETTING';
        IF rStateDwell_ms >= 400.0 THEN eState := 4; END_IF;

    17: (* ---------------- STOPPING ----------------- *)
        sPackMLState := 'STOPPING';
        rDynamicRefSpeed_mms := 0.0;
        IF rStateDwell_ms >= 300.0 THEN eState := 2; END_IF;

END_CASE;

iPackMLState := eState;
iPrintSequenceStep := iSubStep;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS & 50-BOARD SPC ENGINE       *)
(* ============================================================================ *)
iHighestAlarmPriority := 0;
iActiveAlarmCount := 0;

(* --- ISA-18.2 Alarm Channel 00: Squeegee_Front_Force [N] --- *)
arrAlmPV[0] := rVotedSqueegeeForceFront_N;
arrAlmHH_Lim[0] := 240.0000;
arrAlmH_Lim[0] := 150.0000;
arrAlmL_Lim[0] := 30.0000;
arrAlmLL_Lim[0] := 10.0000;
arrAlmDeadband[0] := 2.0000;
arrAlmOnDelay_ms[0] := 10.00;
arrAlmOffDelay_ms[0] := 25.00;

bAlmRawTrip := (arrAlmPV[0] >= arrAlmHH_Lim[0]) OR (arrAlmPV[0] >= arrAlmH_Lim[0]) OR
               (arrAlmPV[0] <= arrAlmL_Lim[0]) OR (arrAlmPV[0] <= arrAlmLL_Lim[0]);
bAlmRawClear := (arrAlmPV[0] <= (arrAlmH_Lim[0] - arrAlmDeadband[0])) AND
                (arrAlmPV[0] >= (arrAlmL_Lim[0] + arrAlmDeadband[0]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[0] := arrAlmTimerOn_ms[0] + rCycleTime_ms;
    arrAlmTimerOff_ms[0] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[0] := 0.0;
    arrAlmTimerOff_ms[0] := arrAlmTimerOff_ms[0] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[0] >= arrAlmHH_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateHH[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateHH[0] := TRUE;
ELSIF (arrAlmPV[0] <= (arrAlmHH_Lim[0] - arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateHH[0] := FALSE;
END_IF;

IF (arrAlmPV[0] >= arrAlmH_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateH[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateH[0] := TRUE;
ELSIF (arrAlmPV[0] <= (arrAlmH_Lim[0] - arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateH[0] := FALSE;
END_IF;

IF (arrAlmPV[0] <= arrAlmL_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateL[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateL[0] := TRUE;
ELSIF (arrAlmPV[0] >= (arrAlmL_Lim[0] + arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateL[0] := FALSE;
END_IF;

IF (arrAlmPV[0] <= arrAlmLL_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateLL[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateLL[0] := TRUE;
ELSIF (arrAlmPV[0] >= (arrAlmLL_Lim[0] + arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateLL[0] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[0] := FALSE;
END_IF;

IF arrAlmShelved[0] THEN
    arrAlmPriority[0] := 0;
ELSIF arrAlmStateHH[0] OR arrAlmStateLL[0] THEN
    arrAlmPriority[0] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[0] OR arrAlmStateL[0] THEN
    arrAlmPriority[0] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[0] := 0;
END_IF;

IF arrAlmPriority[0] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[0] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[0];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 01: Squeegee_Rear_Force [N] --- *)
arrAlmPV[1] := rVotedSqueegeeForceRear_N;
arrAlmHH_Lim[1] := 240.0000;
arrAlmH_Lim[1] := 150.0000;
arrAlmL_Lim[1] := 30.0000;
arrAlmLL_Lim[1] := 10.0000;
arrAlmDeadband[1] := 2.0000;
arrAlmOnDelay_ms[1] := 10.00;
arrAlmOffDelay_ms[1] := 25.00;

bAlmRawTrip := (arrAlmPV[1] >= arrAlmHH_Lim[1]) OR (arrAlmPV[1] >= arrAlmH_Lim[1]) OR
               (arrAlmPV[1] <= arrAlmL_Lim[1]) OR (arrAlmPV[1] <= arrAlmLL_Lim[1]);
bAlmRawClear := (arrAlmPV[1] <= (arrAlmH_Lim[1] - arrAlmDeadband[1])) AND
                (arrAlmPV[1] >= (arrAlmL_Lim[1] + arrAlmDeadband[1]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[1] := arrAlmTimerOn_ms[1] + rCycleTime_ms;
    arrAlmTimerOff_ms[1] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[1] := 0.0;
    arrAlmTimerOff_ms[1] := arrAlmTimerOff_ms[1] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[1] >= arrAlmHH_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateHH[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateHH[1] := TRUE;
ELSIF (arrAlmPV[1] <= (arrAlmHH_Lim[1] - arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateHH[1] := FALSE;
END_IF;

IF (arrAlmPV[1] >= arrAlmH_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateH[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateH[1] := TRUE;
ELSIF (arrAlmPV[1] <= (arrAlmH_Lim[1] - arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateH[1] := FALSE;
END_IF;

IF (arrAlmPV[1] <= arrAlmL_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateL[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateL[1] := TRUE;
ELSIF (arrAlmPV[1] >= (arrAlmL_Lim[1] + arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateL[1] := FALSE;
END_IF;

IF (arrAlmPV[1] <= arrAlmLL_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateLL[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateLL[1] := TRUE;
ELSIF (arrAlmPV[1] >= (arrAlmLL_Lim[1] + arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateLL[1] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[1] := FALSE;
END_IF;

IF arrAlmShelved[1] THEN
    arrAlmPriority[1] := 0;
ELSIF arrAlmStateHH[1] OR arrAlmStateLL[1] THEN
    arrAlmPriority[1] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[1] OR arrAlmStateL[1] THEN
    arrAlmPriority[1] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[1] := 0;
END_IF;

IF arrAlmPriority[1] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[1] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[1];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 02: Squeegee_Print_Speed [mm/s] --- *)
arrAlmPV[2] := u_Control[2];
arrAlmHH_Lim[2] := 260.0000;
arrAlmH_Lim[2] := 220.0000;
arrAlmL_Lim[2] := -220.0000;
arrAlmLL_Lim[2] := -260.0000;
arrAlmDeadband[2] := 2.5000;
arrAlmOnDelay_ms[2] := 20.00;
arrAlmOffDelay_ms[2] := 50.00;

bAlmRawTrip := (arrAlmPV[2] >= arrAlmHH_Lim[2]) OR (arrAlmPV[2] >= arrAlmH_Lim[2]) OR
               (arrAlmPV[2] <= arrAlmL_Lim[2]) OR (arrAlmPV[2] <= arrAlmLL_Lim[2]);
bAlmRawClear := (arrAlmPV[2] <= (arrAlmH_Lim[2] - arrAlmDeadband[2])) AND
                (arrAlmPV[2] >= (arrAlmL_Lim[2] + arrAlmDeadband[2]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[2] := arrAlmTimerOn_ms[2] + rCycleTime_ms;
    arrAlmTimerOff_ms[2] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[2] := 0.0;
    arrAlmTimerOff_ms[2] := arrAlmTimerOff_ms[2] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[2] >= arrAlmHH_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateHH[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateHH[2] := TRUE;
ELSIF (arrAlmPV[2] <= (arrAlmHH_Lim[2] - arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateHH[2] := FALSE;
END_IF;

IF (arrAlmPV[2] >= arrAlmH_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateH[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateH[2] := TRUE;
ELSIF (arrAlmPV[2] <= (arrAlmH_Lim[2] - arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateH[2] := FALSE;
END_IF;

IF (arrAlmPV[2] <= arrAlmL_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateL[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateL[2] := TRUE;
ELSIF (arrAlmPV[2] >= (arrAlmL_Lim[2] + arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateL[2] := FALSE;
END_IF;

IF (arrAlmPV[2] <= arrAlmLL_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateLL[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateLL[2] := TRUE;
ELSIF (arrAlmPV[2] >= (arrAlmLL_Lim[2] + arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateLL[2] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[2] := FALSE;
END_IF;

IF arrAlmShelved[2] THEN
    arrAlmPriority[2] := 0;
ELSIF arrAlmStateHH[2] OR arrAlmStateLL[2] THEN
    arrAlmPriority[2] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[2] OR arrAlmStateL[2] THEN
    arrAlmPriority[2] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[2] := 0;
END_IF;

IF arrAlmPriority[2] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[2] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[2];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 03: Peel_Separation_Speed [um/s] --- *)
arrAlmPV[3] := u_Control[3];
arrAlmHH_Lim[3] := 6000.0000;
arrAlmH_Lim[3] := 5200.0000;
arrAlmL_Lim[3] := 20.0000;
arrAlmLL_Lim[3] := 0.0000;
arrAlmDeadband[3] := 10.0000;
arrAlmOnDelay_ms[3] := 15.00;
arrAlmOffDelay_ms[3] := 30.00;

bAlmRawTrip := (arrAlmPV[3] >= arrAlmHH_Lim[3]) OR (arrAlmPV[3] >= arrAlmH_Lim[3]) OR
               (arrAlmPV[3] <= arrAlmL_Lim[3]) OR (arrAlmPV[3] <= arrAlmLL_Lim[3]);
bAlmRawClear := (arrAlmPV[3] <= (arrAlmH_Lim[3] - arrAlmDeadband[3])) AND
                (arrAlmPV[3] >= (arrAlmL_Lim[3] + arrAlmDeadband[3]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[3] := arrAlmTimerOn_ms[3] + rCycleTime_ms;
    arrAlmTimerOff_ms[3] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[3] := 0.0;
    arrAlmTimerOff_ms[3] := arrAlmTimerOff_ms[3] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[3] >= arrAlmHH_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateHH[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateHH[3] := TRUE;
ELSIF (arrAlmPV[3] <= (arrAlmHH_Lim[3] - arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateHH[3] := FALSE;
END_IF;

IF (arrAlmPV[3] >= arrAlmH_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateH[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateH[3] := TRUE;
ELSIF (arrAlmPV[3] <= (arrAlmH_Lim[3] - arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateH[3] := FALSE;
END_IF;

IF (arrAlmPV[3] <= arrAlmL_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateL[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateL[3] := TRUE;
ELSIF (arrAlmPV[3] >= (arrAlmL_Lim[3] + arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateL[3] := FALSE;
END_IF;

IF (arrAlmPV[3] <= arrAlmLL_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateLL[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateLL[3] := TRUE;
ELSIF (arrAlmPV[3] >= (arrAlmLL_Lim[3] + arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateLL[3] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[3] := FALSE;
END_IF;

IF arrAlmShelved[3] THEN
    arrAlmPriority[3] := 0;
ELSIF arrAlmStateHH[3] OR arrAlmStateLL[3] THEN
    arrAlmPriority[3] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[3] OR arrAlmStateL[3] THEN
    arrAlmPriority[3] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[3] := 0;
END_IF;

IF arrAlmPriority[3] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[3] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[3];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 04: Wiper_Vacuum_Level [mbar] --- *)
arrAlmPV[4] := rVotedWiperVac_mbar;
arrAlmHH_Lim[4] := -50.0000;
arrAlmH_Lim[4] := -150.0000;
arrAlmL_Lim[4] := -550.0000;
arrAlmLL_Lim[4] := -750.0000;
arrAlmDeadband[4] := 15.0000;
arrAlmOnDelay_ms[4] := 25.00;
arrAlmOffDelay_ms[4] := 50.00;

bAlmRawTrip := (arrAlmPV[4] >= arrAlmHH_Lim[4]) OR (arrAlmPV[4] >= arrAlmH_Lim[4]) OR
               (arrAlmPV[4] <= arrAlmL_Lim[4]) OR (arrAlmPV[4] <= arrAlmLL_Lim[4]);
bAlmRawClear := (arrAlmPV[4] <= (arrAlmH_Lim[4] - arrAlmDeadband[4])) AND
                (arrAlmPV[4] >= (arrAlmL_Lim[4] + arrAlmDeadband[4]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[4] := arrAlmTimerOn_ms[4] + rCycleTime_ms;
    arrAlmTimerOff_ms[4] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[4] := 0.0;
    arrAlmTimerOff_ms[4] := arrAlmTimerOff_ms[4] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[4] >= arrAlmHH_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateHH[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateHH[4] := TRUE;
ELSIF (arrAlmPV[4] <= (arrAlmHH_Lim[4] - arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateHH[4] := FALSE;
END_IF;

IF (arrAlmPV[4] >= arrAlmH_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateH[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateH[4] := TRUE;
ELSIF (arrAlmPV[4] <= (arrAlmH_Lim[4] - arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateH[4] := FALSE;
END_IF;

IF (arrAlmPV[4] <= arrAlmL_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateL[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateL[4] := TRUE;
ELSIF (arrAlmPV[4] >= (arrAlmL_Lim[4] + arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateL[4] := FALSE;
END_IF;

IF (arrAlmPV[4] <= arrAlmLL_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateLL[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateLL[4] := TRUE;
ELSIF (arrAlmPV[4] >= (arrAlmLL_Lim[4] + arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateLL[4] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[4] := FALSE;
END_IF;

IF arrAlmShelved[4] THEN
    arrAlmPriority[4] := 0;
ELSIF arrAlmStateHH[4] OR arrAlmStateLL[4] THEN
    arrAlmPriority[4] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[4] OR arrAlmStateL[4] THEN
    arrAlmPriority[4] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[4] := 0;
END_IF;

IF arrAlmPriority[4] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[4] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[4];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 05: Solvent_Line_Pressure [bar] --- *)
arrAlmPV[5] := rVotedSolventPress_bar;
arrAlmHH_Lim[5] := 5.5000;
arrAlmH_Lim[5] := 4.0000;
arrAlmL_Lim[5] := 1.2000;
arrAlmLL_Lim[5] := 0.5000;
arrAlmDeadband[5] := 0.1500;
arrAlmOnDelay_ms[5] := 20.00;
arrAlmOffDelay_ms[5] := 40.00;

bAlmRawTrip := (arrAlmPV[5] >= arrAlmHH_Lim[5]) OR (arrAlmPV[5] >= arrAlmH_Lim[5]) OR
               (arrAlmPV[5] <= arrAlmL_Lim[5]) OR (arrAlmPV[5] <= arrAlmLL_Lim[5]);
bAlmRawClear := (arrAlmPV[5] <= (arrAlmH_Lim[5] - arrAlmDeadband[5])) AND
                (arrAlmPV[5] >= (arrAlmL_Lim[5] + arrAlmDeadband[5]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[5] := arrAlmTimerOn_ms[5] + rCycleTime_ms;
    arrAlmTimerOff_ms[5] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[5] := 0.0;
    arrAlmTimerOff_ms[5] := arrAlmTimerOff_ms[5] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[5] >= arrAlmHH_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateHH[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateHH[5] := TRUE;
ELSIF (arrAlmPV[5] <= (arrAlmHH_Lim[5] - arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateHH[5] := FALSE;
END_IF;

IF (arrAlmPV[5] >= arrAlmH_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateH[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateH[5] := TRUE;
ELSIF (arrAlmPV[5] <= (arrAlmH_Lim[5] - arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateH[5] := FALSE;
END_IF;

IF (arrAlmPV[5] <= arrAlmL_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateL[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateL[5] := TRUE;
ELSIF (arrAlmPV[5] >= (arrAlmL_Lim[5] + arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateL[5] := FALSE;
END_IF;

IF (arrAlmPV[5] <= arrAlmLL_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateLL[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateLL[5] := TRUE;
ELSIF (arrAlmPV[5] >= (arrAlmLL_Lim[5] + arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateLL[5] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[5] := FALSE;
END_IF;

IF arrAlmShelved[5] THEN
    arrAlmPriority[5] := 0;
ELSIF arrAlmStateHH[5] OR arrAlmStateLL[5] THEN
    arrAlmPriority[5] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[5] OR arrAlmStateL[5] THEN
    arrAlmPriority[5] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[5] := 0;
END_IF;

IF arrAlmPriority[5] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[5] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[5];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 06: PCB_Nest_Vacuum_Hold [mbar] --- *)
arrAlmPV[6] := rSpNestVacuum_mbar;
arrAlmHH_Lim[6] := -200.0000;
arrAlmH_Lim[6] := -450.0000;
arrAlmL_Lim[6] := -850.0000;
arrAlmLL_Lim[6] := -950.0000;
arrAlmDeadband[6] := 20.0000;
arrAlmOnDelay_ms[6] := 30.00;
arrAlmOffDelay_ms[6] := 60.00;

bAlmRawTrip := (arrAlmPV[6] >= arrAlmHH_Lim[6]) OR (arrAlmPV[6] >= arrAlmH_Lim[6]) OR
               (arrAlmPV[6] <= arrAlmL_Lim[6]) OR (arrAlmPV[6] <= arrAlmLL_Lim[6]);
bAlmRawClear := (arrAlmPV[6] <= (arrAlmH_Lim[6] - arrAlmDeadband[6])) AND
                (arrAlmPV[6] >= (arrAlmL_Lim[6] + arrAlmDeadband[6]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[6] := arrAlmTimerOn_ms[6] + rCycleTime_ms;
    arrAlmTimerOff_ms[6] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[6] := 0.0;
    arrAlmTimerOff_ms[6] := arrAlmTimerOff_ms[6] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[6] >= arrAlmHH_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateHH[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateHH[6] := TRUE;
ELSIF (arrAlmPV[6] <= (arrAlmHH_Lim[6] - arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateHH[6] := FALSE;
END_IF;

IF (arrAlmPV[6] >= arrAlmH_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateH[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateH[6] := TRUE;
ELSIF (arrAlmPV[6] <= (arrAlmH_Lim[6] - arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateH[6] := FALSE;
END_IF;

IF (arrAlmPV[6] <= arrAlmL_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateL[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateL[6] := TRUE;
ELSIF (arrAlmPV[6] >= (arrAlmL_Lim[6] + arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateL[6] := FALSE;
END_IF;

IF (arrAlmPV[6] <= arrAlmLL_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateLL[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateLL[6] := TRUE;
ELSIF (arrAlmPV[6] >= (arrAlmLL_Lim[6] + arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateLL[6] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[6] := FALSE;
END_IF;

IF arrAlmShelved[6] THEN
    arrAlmPriority[6] := 0;
ELSIF arrAlmStateHH[6] OR arrAlmStateLL[6] THEN
    arrAlmPriority[6] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[6] OR arrAlmStateL[6] THEN
    arrAlmPriority[6] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[6] := 0;
END_IF;

IF arrAlmPriority[6] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[6] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[6];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 07: Pneumatic_Snugger_Clamp [bar] --- *)
arrAlmPV[7] := rSpBoardClampPress_bar;
arrAlmHH_Lim[7] := 6.8000;
arrAlmH_Lim[7] := 5.8000;
arrAlmL_Lim[7] := 3.2000;
arrAlmLL_Lim[7] := 2.5000;
arrAlmDeadband[7] := 0.2000;
arrAlmOnDelay_ms[7] := 25.00;
arrAlmOffDelay_ms[7] := 50.00;

bAlmRawTrip := (arrAlmPV[7] >= arrAlmHH_Lim[7]) OR (arrAlmPV[7] >= arrAlmH_Lim[7]) OR
               (arrAlmPV[7] <= arrAlmL_Lim[7]) OR (arrAlmPV[7] <= arrAlmLL_Lim[7]);
bAlmRawClear := (arrAlmPV[7] <= (arrAlmH_Lim[7] - arrAlmDeadband[7])) AND
                (arrAlmPV[7] >= (arrAlmL_Lim[7] + arrAlmDeadband[7]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[7] := arrAlmTimerOn_ms[7] + rCycleTime_ms;
    arrAlmTimerOff_ms[7] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[7] := 0.0;
    arrAlmTimerOff_ms[7] := arrAlmTimerOff_ms[7] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[7] >= arrAlmHH_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateHH[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateHH[7] := TRUE;
ELSIF (arrAlmPV[7] <= (arrAlmHH_Lim[7] - arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateHH[7] := FALSE;
END_IF;

IF (arrAlmPV[7] >= arrAlmH_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateH[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateH[7] := TRUE;
ELSIF (arrAlmPV[7] <= (arrAlmH_Lim[7] - arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateH[7] := FALSE;
END_IF;

IF (arrAlmPV[7] <= arrAlmL_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateL[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateL[7] := TRUE;
ELSIF (arrAlmPV[7] >= (arrAlmL_Lim[7] + arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateL[7] := FALSE;
END_IF;

IF (arrAlmPV[7] <= arrAlmLL_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateLL[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateLL[7] := TRUE;
ELSIF (arrAlmPV[7] >= (arrAlmLL_Lim[7] + arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateLL[7] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[7] := FALSE;
END_IF;

IF arrAlmShelved[7] THEN
    arrAlmPriority[7] := 0;
ELSIF arrAlmStateHH[7] OR arrAlmStateLL[7] THEN
    arrAlmPriority[7] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[7] OR arrAlmStateL[7] THEN
    arrAlmPriority[7] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[7] := 0;
END_IF;

IF arrAlmPriority[7] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[7] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[7];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 08: Align_Offset_X_Residual [um] --- *)
arrAlmPV[8] := rVisionAlignErrX_um;
arrAlmHH_Lim[8] := 25.0000;
arrAlmH_Lim[8] := 10.0000;
arrAlmL_Lim[8] := -10.0000;
arrAlmLL_Lim[8] := -25.0000;
arrAlmDeadband[8] := 0.5000;
arrAlmOnDelay_ms[8] := 5.00;
arrAlmOffDelay_ms[8] := 15.00;

bAlmRawTrip := (arrAlmPV[8] >= arrAlmHH_Lim[8]) OR (arrAlmPV[8] >= arrAlmH_Lim[8]) OR
               (arrAlmPV[8] <= arrAlmL_Lim[8]) OR (arrAlmPV[8] <= arrAlmLL_Lim[8]);
bAlmRawClear := (arrAlmPV[8] <= (arrAlmH_Lim[8] - arrAlmDeadband[8])) AND
                (arrAlmPV[8] >= (arrAlmL_Lim[8] + arrAlmDeadband[8]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[8] := arrAlmTimerOn_ms[8] + rCycleTime_ms;
    arrAlmTimerOff_ms[8] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[8] := 0.0;
    arrAlmTimerOff_ms[8] := arrAlmTimerOff_ms[8] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[8] >= arrAlmHH_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateHH[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateHH[8] := TRUE;
ELSIF (arrAlmPV[8] <= (arrAlmHH_Lim[8] - arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateHH[8] := FALSE;
END_IF;

IF (arrAlmPV[8] >= arrAlmH_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateH[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateH[8] := TRUE;
ELSIF (arrAlmPV[8] <= (arrAlmH_Lim[8] - arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateH[8] := FALSE;
END_IF;

IF (arrAlmPV[8] <= arrAlmL_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateL[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateL[8] := TRUE;
ELSIF (arrAlmPV[8] >= (arrAlmL_Lim[8] + arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateL[8] := FALSE;
END_IF;

IF (arrAlmPV[8] <= arrAlmLL_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateLL[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateLL[8] := TRUE;
ELSIF (arrAlmPV[8] >= (arrAlmLL_Lim[8] + arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateLL[8] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[8] := FALSE;
END_IF;

IF arrAlmShelved[8] THEN
    arrAlmPriority[8] := 0;
ELSIF arrAlmStateHH[8] OR arrAlmStateLL[8] THEN
    arrAlmPriority[8] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[8] OR arrAlmStateL[8] THEN
    arrAlmPriority[8] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[8] := 0;
END_IF;

IF arrAlmPriority[8] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[8] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[8];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 09: Align_Offset_Y_Residual [um] --- *)
arrAlmPV[9] := rVisionAlignErrY_um;
arrAlmHH_Lim[9] := 25.0000;
arrAlmH_Lim[9] := 10.0000;
arrAlmL_Lim[9] := -10.0000;
arrAlmLL_Lim[9] := -25.0000;
arrAlmDeadband[9] := 0.5000;
arrAlmOnDelay_ms[9] := 5.00;
arrAlmOffDelay_ms[9] := 15.00;

bAlmRawTrip := (arrAlmPV[9] >= arrAlmHH_Lim[9]) OR (arrAlmPV[9] >= arrAlmH_Lim[9]) OR
               (arrAlmPV[9] <= arrAlmL_Lim[9]) OR (arrAlmPV[9] <= arrAlmLL_Lim[9]);
bAlmRawClear := (arrAlmPV[9] <= (arrAlmH_Lim[9] - arrAlmDeadband[9])) AND
                (arrAlmPV[9] >= (arrAlmL_Lim[9] + arrAlmDeadband[9]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[9] := arrAlmTimerOn_ms[9] + rCycleTime_ms;
    arrAlmTimerOff_ms[9] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[9] := 0.0;
    arrAlmTimerOff_ms[9] := arrAlmTimerOff_ms[9] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[9] >= arrAlmHH_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateHH[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateHH[9] := TRUE;
ELSIF (arrAlmPV[9] <= (arrAlmHH_Lim[9] - arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateHH[9] := FALSE;
END_IF;

IF (arrAlmPV[9] >= arrAlmH_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateH[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateH[9] := TRUE;
ELSIF (arrAlmPV[9] <= (arrAlmH_Lim[9] - arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateH[9] := FALSE;
END_IF;

IF (arrAlmPV[9] <= arrAlmL_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateL[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateL[9] := TRUE;
ELSIF (arrAlmPV[9] >= (arrAlmL_Lim[9] + arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateL[9] := FALSE;
END_IF;

IF (arrAlmPV[9] <= arrAlmLL_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateLL[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateLL[9] := TRUE;
ELSIF (arrAlmPV[9] >= (arrAlmLL_Lim[9] + arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateLL[9] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[9] := FALSE;
END_IF;

IF arrAlmShelved[9] THEN
    arrAlmPriority[9] := 0;
ELSIF arrAlmStateHH[9] OR arrAlmStateLL[9] THEN
    arrAlmPriority[9] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[9] OR arrAlmStateL[9] THEN
    arrAlmPriority[9] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[9] := 0;
END_IF;

IF arrAlmPriority[9] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[9] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[9];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 10: Align_Yaw_Theta_Residual [urad] --- *)
arrAlmPV[10] := rVisionAlignErrTheta_urad;
arrAlmHH_Lim[10] := 120.0000;
arrAlmH_Lim[10] := 50.0000;
arrAlmL_Lim[10] := -50.0000;
arrAlmLL_Lim[10] := -120.0000;
arrAlmDeadband[10] := 2.5000;
arrAlmOnDelay_ms[10] := 5.00;
arrAlmOffDelay_ms[10] := 15.00;

bAlmRawTrip := (arrAlmPV[10] >= arrAlmHH_Lim[10]) OR (arrAlmPV[10] >= arrAlmH_Lim[10]) OR
               (arrAlmPV[10] <= arrAlmL_Lim[10]) OR (arrAlmPV[10] <= arrAlmLL_Lim[10]);
bAlmRawClear := (arrAlmPV[10] <= (arrAlmH_Lim[10] - arrAlmDeadband[10])) AND
                (arrAlmPV[10] >= (arrAlmL_Lim[10] + arrAlmDeadband[10]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[10] := arrAlmTimerOn_ms[10] + rCycleTime_ms;
    arrAlmTimerOff_ms[10] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[10] := 0.0;
    arrAlmTimerOff_ms[10] := arrAlmTimerOff_ms[10] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[10] >= arrAlmHH_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateHH[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateHH[10] := TRUE;
ELSIF (arrAlmPV[10] <= (arrAlmHH_Lim[10] - arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateHH[10] := FALSE;
END_IF;

IF (arrAlmPV[10] >= arrAlmH_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateH[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateH[10] := TRUE;
ELSIF (arrAlmPV[10] <= (arrAlmH_Lim[10] - arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateH[10] := FALSE;
END_IF;

IF (arrAlmPV[10] <= arrAlmL_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateL[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateL[10] := TRUE;
ELSIF (arrAlmPV[10] >= (arrAlmL_Lim[10] + arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateL[10] := FALSE;
END_IF;

IF (arrAlmPV[10] <= arrAlmLL_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateLL[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateLL[10] := TRUE;
ELSIF (arrAlmPV[10] >= (arrAlmLL_Lim[10] + arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateLL[10] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[10] := FALSE;
END_IF;

IF arrAlmShelved[10] THEN
    arrAlmPriority[10] := 0;
ELSIF arrAlmStateHH[10] OR arrAlmStateLL[10] THEN
    arrAlmPriority[10] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[10] OR arrAlmStateL[10] THEN
    arrAlmPriority[10] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[10] := 0;
END_IF;

IF arrAlmPriority[10] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[10] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[10];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 11: SPI_Paste_Deposit_Volume [%] --- *)
arrAlmPV[11] := rSpiVolumePercent;
arrAlmHH_Lim[11] := 145.0000;
arrAlmH_Lim[11] := 130.0000;
arrAlmL_Lim[11] := 70.0000;
arrAlmLL_Lim[11] := 55.0000;
arrAlmDeadband[11] := 2.0000;
arrAlmOnDelay_ms[11] := 10.00;
arrAlmOffDelay_ms[11] := 25.00;

bAlmRawTrip := (arrAlmPV[11] >= arrAlmHH_Lim[11]) OR (arrAlmPV[11] >= arrAlmH_Lim[11]) OR
               (arrAlmPV[11] <= arrAlmL_Lim[11]) OR (arrAlmPV[11] <= arrAlmLL_Lim[11]);
bAlmRawClear := (arrAlmPV[11] <= (arrAlmH_Lim[11] - arrAlmDeadband[11])) AND
                (arrAlmPV[11] >= (arrAlmL_Lim[11] + arrAlmDeadband[11]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[11] := arrAlmTimerOn_ms[11] + rCycleTime_ms;
    arrAlmTimerOff_ms[11] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[11] := 0.0;
    arrAlmTimerOff_ms[11] := arrAlmTimerOff_ms[11] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[11] >= arrAlmHH_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateHH[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateHH[11] := TRUE;
ELSIF (arrAlmPV[11] <= (arrAlmHH_Lim[11] - arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateHH[11] := FALSE;
END_IF;

IF (arrAlmPV[11] >= arrAlmH_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateH[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateH[11] := TRUE;
ELSIF (arrAlmPV[11] <= (arrAlmH_Lim[11] - arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateH[11] := FALSE;
END_IF;

IF (arrAlmPV[11] <= arrAlmL_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateL[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateL[11] := TRUE;
ELSIF (arrAlmPV[11] >= (arrAlmL_Lim[11] + arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateL[11] := FALSE;
END_IF;

IF (arrAlmPV[11] <= arrAlmLL_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateLL[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateLL[11] := TRUE;
ELSIF (arrAlmPV[11] >= (arrAlmLL_Lim[11] + arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateLL[11] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[11] := FALSE;
END_IF;

IF arrAlmShelved[11] THEN
    arrAlmPriority[11] := 0;
ELSIF arrAlmStateHH[11] OR arrAlmStateLL[11] THEN
    arrAlmPriority[11] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[11] OR arrAlmStateL[11] THEN
    arrAlmPriority[11] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[11] := 0;
END_IF;

IF arrAlmPriority[11] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[11] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[11];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 12: SPI_Paste_Deposit_Height [um] --- *)
arrAlmPV[12] := rSpiHeight_um;
arrAlmHH_Lim[12] := 165.0000;
arrAlmH_Lim[12] := 150.0000;
arrAlmL_Lim[12] := 90.0000;
arrAlmLL_Lim[12] := 75.0000;
arrAlmDeadband[12] := 2.5000;
arrAlmOnDelay_ms[12] := 10.00;
arrAlmOffDelay_ms[12] := 25.00;

bAlmRawTrip := (arrAlmPV[12] >= arrAlmHH_Lim[12]) OR (arrAlmPV[12] >= arrAlmH_Lim[12]) OR
               (arrAlmPV[12] <= arrAlmL_Lim[12]) OR (arrAlmPV[12] <= arrAlmLL_Lim[12]);
bAlmRawClear := (arrAlmPV[12] <= (arrAlmH_Lim[12] - arrAlmDeadband[12])) AND
                (arrAlmPV[12] >= (arrAlmL_Lim[12] + arrAlmDeadband[12]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[12] := arrAlmTimerOn_ms[12] + rCycleTime_ms;
    arrAlmTimerOff_ms[12] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[12] := 0.0;
    arrAlmTimerOff_ms[12] := arrAlmTimerOff_ms[12] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[12] >= arrAlmHH_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateHH[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateHH[12] := TRUE;
ELSIF (arrAlmPV[12] <= (arrAlmHH_Lim[12] - arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateHH[12] := FALSE;
END_IF;

IF (arrAlmPV[12] >= arrAlmH_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateH[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateH[12] := TRUE;
ELSIF (arrAlmPV[12] <= (arrAlmH_Lim[12] - arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateH[12] := FALSE;
END_IF;

IF (arrAlmPV[12] <= arrAlmL_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateL[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateL[12] := TRUE;
ELSIF (arrAlmPV[12] >= (arrAlmL_Lim[12] + arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateL[12] := FALSE;
END_IF;

IF (arrAlmPV[12] <= arrAlmLL_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateLL[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateLL[12] := TRUE;
ELSIF (arrAlmPV[12] >= (arrAlmLL_Lim[12] + arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateLL[12] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[12] := FALSE;
END_IF;

IF arrAlmShelved[12] THEN
    arrAlmPriority[12] := 0;
ELSIF arrAlmStateHH[12] OR arrAlmStateLL[12] THEN
    arrAlmPriority[12] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[12] OR arrAlmStateL[12] THEN
    arrAlmPriority[12] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[12] := 0;
END_IF;

IF arrAlmPriority[12] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[12] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[12];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 13: SPI_Paste_Coverage_Area [%] --- *)
arrAlmPV[13] := rSpiAreaPercent;
arrAlmHH_Lim[13] := 150.0000;
arrAlmH_Lim[13] := 135.0000;
arrAlmL_Lim[13] := 65.0000;
arrAlmLL_Lim[13] := 50.0000;
arrAlmDeadband[13] := 2.0000;
arrAlmOnDelay_ms[13] := 10.00;
arrAlmOffDelay_ms[13] := 25.00;

bAlmRawTrip := (arrAlmPV[13] >= arrAlmHH_Lim[13]) OR (arrAlmPV[13] >= arrAlmH_Lim[13]) OR
               (arrAlmPV[13] <= arrAlmL_Lim[13]) OR (arrAlmPV[13] <= arrAlmLL_Lim[13]);
bAlmRawClear := (arrAlmPV[13] <= (arrAlmH_Lim[13] - arrAlmDeadband[13])) AND
                (arrAlmPV[13] >= (arrAlmL_Lim[13] + arrAlmDeadband[13]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[13] := arrAlmTimerOn_ms[13] + rCycleTime_ms;
    arrAlmTimerOff_ms[13] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[13] := 0.0;
    arrAlmTimerOff_ms[13] := arrAlmTimerOff_ms[13] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[13] >= arrAlmHH_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateHH[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateHH[13] := TRUE;
ELSIF (arrAlmPV[13] <= (arrAlmHH_Lim[13] - arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateHH[13] := FALSE;
END_IF;

IF (arrAlmPV[13] >= arrAlmH_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateH[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateH[13] := TRUE;
ELSIF (arrAlmPV[13] <= (arrAlmH_Lim[13] - arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateH[13] := FALSE;
END_IF;

IF (arrAlmPV[13] <= arrAlmL_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateL[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateL[13] := TRUE;
ELSIF (arrAlmPV[13] >= (arrAlmL_Lim[13] + arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateL[13] := FALSE;
END_IF;

IF (arrAlmPV[13] <= arrAlmLL_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateLL[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateLL[13] := TRUE;
ELSIF (arrAlmPV[13] >= (arrAlmLL_Lim[13] + arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateLL[13] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[13] := FALSE;
END_IF;

IF arrAlmShelved[13] THEN
    arrAlmPriority[13] := 0;
ELSIF arrAlmStateHH[13] OR arrAlmStateLL[13] THEN
    arrAlmPriority[13] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[13] OR arrAlmStateL[13] THEN
    arrAlmPriority[13] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[13] := 0;
END_IF;

IF arrAlmPriority[13] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[13] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[13];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 14: Paste_Roll_Diameter_Low [mm] --- *)
arrAlmPV[14] := rPasteRollDia_mm;
arrAlmHH_Lim[14] := 40.0000;
arrAlmH_Lim[14] := 30.0000;
arrAlmL_Lim[14] := 8.0000;
arrAlmLL_Lim[14] := 5.0000;
arrAlmDeadband[14] := 0.5000;
arrAlmOnDelay_ms[14] := 50.00;
arrAlmOffDelay_ms[14] := 100.00;

bAlmRawTrip := (arrAlmPV[14] >= arrAlmHH_Lim[14]) OR (arrAlmPV[14] >= arrAlmH_Lim[14]) OR
               (arrAlmPV[14] <= arrAlmL_Lim[14]) OR (arrAlmPV[14] <= arrAlmLL_Lim[14]);
bAlmRawClear := (arrAlmPV[14] <= (arrAlmH_Lim[14] - arrAlmDeadband[14])) AND
                (arrAlmPV[14] >= (arrAlmL_Lim[14] + arrAlmDeadband[14]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[14] := arrAlmTimerOn_ms[14] + rCycleTime_ms;
    arrAlmTimerOff_ms[14] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[14] := 0.0;
    arrAlmTimerOff_ms[14] := arrAlmTimerOff_ms[14] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[14] >= arrAlmHH_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateHH[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateHH[14] := TRUE;
ELSIF (arrAlmPV[14] <= (arrAlmHH_Lim[14] - arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateHH[14] := FALSE;
END_IF;

IF (arrAlmPV[14] >= arrAlmH_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateH[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateH[14] := TRUE;
ELSIF (arrAlmPV[14] <= (arrAlmH_Lim[14] - arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateH[14] := FALSE;
END_IF;

IF (arrAlmPV[14] <= arrAlmL_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateL[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateL[14] := TRUE;
ELSIF (arrAlmPV[14] >= (arrAlmL_Lim[14] + arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateL[14] := FALSE;
END_IF;

IF (arrAlmPV[14] <= arrAlmLL_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateLL[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateLL[14] := TRUE;
ELSIF (arrAlmPV[14] >= (arrAlmLL_Lim[14] + arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateLL[14] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[14] := FALSE;
END_IF;

IF arrAlmShelved[14] THEN
    arrAlmPriority[14] := 0;
ELSIF arrAlmStateHH[14] OR arrAlmStateLL[14] THEN
    arrAlmPriority[14] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[14] OR arrAlmStateL[14] THEN
    arrAlmPriority[14] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[14] := 0;
END_IF;

IF arrAlmPriority[14] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[14] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[14];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 15: Paste_Roll_Diameter_High [mm] --- *)
arrAlmPV[15] := rPasteRollDia_mm;
arrAlmHH_Lim[15] := 35.0000;
arrAlmH_Lim[15] := 28.0000;
arrAlmL_Lim[15] := 6.0000;
arrAlmLL_Lim[15] := 3.0000;
arrAlmDeadband[15] := 0.5000;
arrAlmOnDelay_ms[15] := 50.00;
arrAlmOffDelay_ms[15] := 100.00;

bAlmRawTrip := (arrAlmPV[15] >= arrAlmHH_Lim[15]) OR (arrAlmPV[15] >= arrAlmH_Lim[15]) OR
               (arrAlmPV[15] <= arrAlmL_Lim[15]) OR (arrAlmPV[15] <= arrAlmLL_Lim[15]);
bAlmRawClear := (arrAlmPV[15] <= (arrAlmH_Lim[15] - arrAlmDeadband[15])) AND
                (arrAlmPV[15] >= (arrAlmL_Lim[15] + arrAlmDeadband[15]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[15] := arrAlmTimerOn_ms[15] + rCycleTime_ms;
    arrAlmTimerOff_ms[15] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[15] := 0.0;
    arrAlmTimerOff_ms[15] := arrAlmTimerOff_ms[15] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[15] >= arrAlmHH_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateHH[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateHH[15] := TRUE;
ELSIF (arrAlmPV[15] <= (arrAlmHH_Lim[15] - arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateHH[15] := FALSE;
END_IF;

IF (arrAlmPV[15] >= arrAlmH_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateH[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateH[15] := TRUE;
ELSIF (arrAlmPV[15] <= (arrAlmH_Lim[15] - arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateH[15] := FALSE;
END_IF;

IF (arrAlmPV[15] <= arrAlmL_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateL[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateL[15] := TRUE;
ELSIF (arrAlmPV[15] >= (arrAlmL_Lim[15] + arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateL[15] := FALSE;
END_IF;

IF (arrAlmPV[15] <= arrAlmLL_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateLL[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateLL[15] := TRUE;
ELSIF (arrAlmPV[15] >= (arrAlmLL_Lim[15] + arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateLL[15] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[15] := FALSE;
END_IF;

IF arrAlmShelved[15] THEN
    arrAlmPriority[15] := 0;
ELSIF arrAlmStateHH[15] OR arrAlmStateLL[15] THEN
    arrAlmPriority[15] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[15] OR arrAlmStateL[15] THEN
    arrAlmPriority[15] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[15] := 0;
END_IF;

IF arrAlmPriority[15] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[15] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[15];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 16: Estimated_Paste_Viscosity [Pa.s] --- *)
arrAlmPV[16] := rEstPasteViscosity_Pas;
arrAlmHH_Lim[16] := 380.0000;
arrAlmH_Lim[16] := 310.0000;
arrAlmL_Lim[16] := 110.0000;
arrAlmLL_Lim[16] := 70.0000;
arrAlmDeadband[16] := 5.0000;
arrAlmOnDelay_ms[16] := 20.00;
arrAlmOffDelay_ms[16] := 50.00;

bAlmRawTrip := (arrAlmPV[16] >= arrAlmHH_Lim[16]) OR (arrAlmPV[16] >= arrAlmH_Lim[16]) OR
               (arrAlmPV[16] <= arrAlmL_Lim[16]) OR (arrAlmPV[16] <= arrAlmLL_Lim[16]);
bAlmRawClear := (arrAlmPV[16] <= (arrAlmH_Lim[16] - arrAlmDeadband[16])) AND
                (arrAlmPV[16] >= (arrAlmL_Lim[16] + arrAlmDeadband[16]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[16] := arrAlmTimerOn_ms[16] + rCycleTime_ms;
    arrAlmTimerOff_ms[16] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[16] := 0.0;
    arrAlmTimerOff_ms[16] := arrAlmTimerOff_ms[16] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[16] >= arrAlmHH_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateHH[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateHH[16] := TRUE;
ELSIF (arrAlmPV[16] <= (arrAlmHH_Lim[16] - arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateHH[16] := FALSE;
END_IF;

IF (arrAlmPV[16] >= arrAlmH_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateH[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateH[16] := TRUE;
ELSIF (arrAlmPV[16] <= (arrAlmH_Lim[16] - arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateH[16] := FALSE;
END_IF;

IF (arrAlmPV[16] <= arrAlmL_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateL[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateL[16] := TRUE;
ELSIF (arrAlmPV[16] >= (arrAlmL_Lim[16] + arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateL[16] := FALSE;
END_IF;

IF (arrAlmPV[16] <= arrAlmLL_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateLL[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateLL[16] := TRUE;
ELSIF (arrAlmPV[16] >= (arrAlmLL_Lim[16] + arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateLL[16] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[16] := FALSE;
END_IF;

IF arrAlmShelved[16] THEN
    arrAlmPriority[16] := 0;
ELSIF arrAlmStateHH[16] OR arrAlmStateLL[16] THEN
    arrAlmPriority[16] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[16] OR arrAlmStateL[16] THEN
    arrAlmPriority[16] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[16] := 0;
END_IF;

IF arrAlmPriority[16] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[16] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[16];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 17: Enclosure_Ambient_Temp [deg C] --- *)
arrAlmPV[17] := rAmbientTemp_degC;
arrAlmHH_Lim[17] := 32.0000;
arrAlmH_Lim[17] := 27.5000;
arrAlmL_Lim[17] := 18.5000;
arrAlmLL_Lim[17] := 15.0000;
arrAlmDeadband[17] := 0.5000;
arrAlmOnDelay_ms[17] := 100.00;
arrAlmOffDelay_ms[17] := 200.00;

bAlmRawTrip := (arrAlmPV[17] >= arrAlmHH_Lim[17]) OR (arrAlmPV[17] >= arrAlmH_Lim[17]) OR
               (arrAlmPV[17] <= arrAlmL_Lim[17]) OR (arrAlmPV[17] <= arrAlmLL_Lim[17]);
bAlmRawClear := (arrAlmPV[17] <= (arrAlmH_Lim[17] - arrAlmDeadband[17])) AND
                (arrAlmPV[17] >= (arrAlmL_Lim[17] + arrAlmDeadband[17]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[17] := arrAlmTimerOn_ms[17] + rCycleTime_ms;
    arrAlmTimerOff_ms[17] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[17] := 0.0;
    arrAlmTimerOff_ms[17] := arrAlmTimerOff_ms[17] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[17] >= arrAlmHH_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateHH[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateHH[17] := TRUE;
ELSIF (arrAlmPV[17] <= (arrAlmHH_Lim[17] - arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateHH[17] := FALSE;
END_IF;

IF (arrAlmPV[17] >= arrAlmH_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateH[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateH[17] := TRUE;
ELSIF (arrAlmPV[17] <= (arrAlmH_Lim[17] - arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateH[17] := FALSE;
END_IF;

IF (arrAlmPV[17] <= arrAlmL_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateL[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateL[17] := TRUE;
ELSIF (arrAlmPV[17] >= (arrAlmL_Lim[17] + arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateL[17] := FALSE;
END_IF;

IF (arrAlmPV[17] <= arrAlmLL_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateLL[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateLL[17] := TRUE;
ELSIF (arrAlmPV[17] >= (arrAlmLL_Lim[17] + arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateLL[17] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[17] := FALSE;
END_IF;

IF arrAlmShelved[17] THEN
    arrAlmPriority[17] := 0;
ELSIF arrAlmStateHH[17] OR arrAlmStateLL[17] THEN
    arrAlmPriority[17] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[17] OR arrAlmStateL[17] THEN
    arrAlmPriority[17] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[17] := 0;
END_IF;

IF arrAlmPriority[17] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[17] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[17];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 18: Enclosure_Ambient_Humidity [%] --- *)
arrAlmPV[18] := rAmbientHumidity_pct;
arrAlmHH_Lim[18] := 75.0000;
arrAlmH_Lim[18] := 65.0000;
arrAlmL_Lim[18] := 30.0000;
arrAlmLL_Lim[18] := 20.0000;
arrAlmDeadband[18] := 2.0000;
arrAlmOnDelay_ms[18] := 100.00;
arrAlmOffDelay_ms[18] := 200.00;

bAlmRawTrip := (arrAlmPV[18] >= arrAlmHH_Lim[18]) OR (arrAlmPV[18] >= arrAlmH_Lim[18]) OR
               (arrAlmPV[18] <= arrAlmL_Lim[18]) OR (arrAlmPV[18] <= arrAlmLL_Lim[18]);
bAlmRawClear := (arrAlmPV[18] <= (arrAlmH_Lim[18] - arrAlmDeadband[18])) AND
                (arrAlmPV[18] >= (arrAlmL_Lim[18] + arrAlmDeadband[18]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[18] := arrAlmTimerOn_ms[18] + rCycleTime_ms;
    arrAlmTimerOff_ms[18] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[18] := 0.0;
    arrAlmTimerOff_ms[18] := arrAlmTimerOff_ms[18] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[18] >= arrAlmHH_Lim[18]) AND (arrAlmTimerOn_ms[18] >= arrAlmOnDelay_ms[18]) THEN
    IF NOT arrAlmStateHH[18] THEN arrAlmUnacked[18] := TRUE; END_IF;
    arrAlmStateHH[18] := TRUE;
ELSIF (arrAlmPV[18] <= (arrAlmHH_Lim[18] - arrAlmDeadband[18])) AND (arrAlmTimerOff_ms[18] >= arrAlmOffDelay_ms[18]) THEN
    arrAlmStateHH[18] := FALSE;
END_IF;

IF (arrAlmPV[18] >= arrAlmH_Lim[18]) AND (arrAlmTimerOn_ms[18] >= arrAlmOnDelay_ms[18]) THEN
    IF NOT arrAlmStateH[18] THEN arrAlmUnacked[18] := TRUE; END_IF;
    arrAlmStateH[18] := TRUE;
ELSIF (arrAlmPV[18] <= (arrAlmH_Lim[18] - arrAlmDeadband[18])) AND (arrAlmTimerOff_ms[18] >= arrAlmOffDelay_ms[18]) THEN
    arrAlmStateH[18] := FALSE;
END_IF;

IF (arrAlmPV[18] <= arrAlmL_Lim[18]) AND (arrAlmTimerOn_ms[18] >= arrAlmOnDelay_ms[18]) THEN
    IF NOT arrAlmStateL[18] THEN arrAlmUnacked[18] := TRUE; END_IF;
    arrAlmStateL[18] := TRUE;
ELSIF (arrAlmPV[18] >= (arrAlmL_Lim[18] + arrAlmDeadband[18])) AND (arrAlmTimerOff_ms[18] >= arrAlmOffDelay_ms[18]) THEN
    arrAlmStateL[18] := FALSE;
END_IF;

IF (arrAlmPV[18] <= arrAlmLL_Lim[18]) AND (arrAlmTimerOn_ms[18] >= arrAlmOnDelay_ms[18]) THEN
    IF NOT arrAlmStateLL[18] THEN arrAlmUnacked[18] := TRUE; END_IF;
    arrAlmStateLL[18] := TRUE;
ELSIF (arrAlmPV[18] >= (arrAlmLL_Lim[18] + arrAlmDeadband[18])) AND (arrAlmTimerOff_ms[18] >= arrAlmOffDelay_ms[18]) THEN
    arrAlmStateLL[18] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[18] := FALSE;
END_IF;

IF arrAlmShelved[18] THEN
    arrAlmPriority[18] := 0;
ELSIF arrAlmStateHH[18] OR arrAlmStateLL[18] THEN
    arrAlmPriority[18] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[18] OR arrAlmStateL[18] THEN
    arrAlmPriority[18] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[18] := 0;
END_IF;

IF arrAlmPriority[18] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[18] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[18];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 19: Wiper_Paper_Roll_Remaining [%] --- *)
arrAlmPV[19] := rWiperPaperRollRemain_pct;
arrAlmHH_Lim[19] := 100.0000;
arrAlmH_Lim[19] := 90.0000;
arrAlmL_Lim[19] := 15.0000;
arrAlmLL_Lim[19] := 5.0000;
arrAlmDeadband[19] := 1.0000;
arrAlmOnDelay_ms[19] := 50.00;
arrAlmOffDelay_ms[19] := 100.00;

bAlmRawTrip := (arrAlmPV[19] >= arrAlmHH_Lim[19]) OR (arrAlmPV[19] >= arrAlmH_Lim[19]) OR
               (arrAlmPV[19] <= arrAlmL_Lim[19]) OR (arrAlmPV[19] <= arrAlmLL_Lim[19]);
bAlmRawClear := (arrAlmPV[19] <= (arrAlmH_Lim[19] - arrAlmDeadband[19])) AND
                (arrAlmPV[19] >= (arrAlmL_Lim[19] + arrAlmDeadband[19]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[19] := arrAlmTimerOn_ms[19] + rCycleTime_ms;
    arrAlmTimerOff_ms[19] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[19] := 0.0;
    arrAlmTimerOff_ms[19] := arrAlmTimerOff_ms[19] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[19] >= arrAlmHH_Lim[19]) AND (arrAlmTimerOn_ms[19] >= arrAlmOnDelay_ms[19]) THEN
    IF NOT arrAlmStateHH[19] THEN arrAlmUnacked[19] := TRUE; END_IF;
    arrAlmStateHH[19] := TRUE;
ELSIF (arrAlmPV[19] <= (arrAlmHH_Lim[19] - arrAlmDeadband[19])) AND (arrAlmTimerOff_ms[19] >= arrAlmOffDelay_ms[19]) THEN
    arrAlmStateHH[19] := FALSE;
END_IF;

IF (arrAlmPV[19] >= arrAlmH_Lim[19]) AND (arrAlmTimerOn_ms[19] >= arrAlmOnDelay_ms[19]) THEN
    IF NOT arrAlmStateH[19] THEN arrAlmUnacked[19] := TRUE; END_IF;
    arrAlmStateH[19] := TRUE;
ELSIF (arrAlmPV[19] <= (arrAlmH_Lim[19] - arrAlmDeadband[19])) AND (arrAlmTimerOff_ms[19] >= arrAlmOffDelay_ms[19]) THEN
    arrAlmStateH[19] := FALSE;
END_IF;

IF (arrAlmPV[19] <= arrAlmL_Lim[19]) AND (arrAlmTimerOn_ms[19] >= arrAlmOnDelay_ms[19]) THEN
    IF NOT arrAlmStateL[19] THEN arrAlmUnacked[19] := TRUE; END_IF;
    arrAlmStateL[19] := TRUE;
ELSIF (arrAlmPV[19] >= (arrAlmL_Lim[19] + arrAlmDeadband[19])) AND (arrAlmTimerOff_ms[19] >= arrAlmOffDelay_ms[19]) THEN
    arrAlmStateL[19] := FALSE;
END_IF;

IF (arrAlmPV[19] <= arrAlmLL_Lim[19]) AND (arrAlmTimerOn_ms[19] >= arrAlmOnDelay_ms[19]) THEN
    IF NOT arrAlmStateLL[19] THEN arrAlmUnacked[19] := TRUE; END_IF;
    arrAlmStateLL[19] := TRUE;
ELSIF (arrAlmPV[19] >= (arrAlmLL_Lim[19] + arrAlmDeadband[19])) AND (arrAlmTimerOff_ms[19] >= arrAlmOffDelay_ms[19]) THEN
    arrAlmStateLL[19] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[19] := FALSE;
END_IF;

IF arrAlmShelved[19] THEN
    arrAlmPriority[19] := 0;
ELSIF arrAlmStateHH[19] OR arrAlmStateLL[19] THEN
    arrAlmPriority[19] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[19] OR arrAlmStateL[19] THEN
    arrAlmPriority[19] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[19] := 0;
END_IF;

IF arrAlmPriority[19] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[19] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[19];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 20: Wiper_Solvent_Tank_Level [%] --- *)
arrAlmPV[20] := rSolventLevel_pct;
arrAlmHH_Lim[20] := 100.0000;
arrAlmH_Lim[20] := 90.0000;
arrAlmL_Lim[20] := 20.0000;
arrAlmLL_Lim[20] := 8.0000;
arrAlmDeadband[20] := 1.0000;
arrAlmOnDelay_ms[20] := 50.00;
arrAlmOffDelay_ms[20] := 100.00;

bAlmRawTrip := (arrAlmPV[20] >= arrAlmHH_Lim[20]) OR (arrAlmPV[20] >= arrAlmH_Lim[20]) OR
               (arrAlmPV[20] <= arrAlmL_Lim[20]) OR (arrAlmPV[20] <= arrAlmLL_Lim[20]);
bAlmRawClear := (arrAlmPV[20] <= (arrAlmH_Lim[20] - arrAlmDeadband[20])) AND
                (arrAlmPV[20] >= (arrAlmL_Lim[20] + arrAlmDeadband[20]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[20] := arrAlmTimerOn_ms[20] + rCycleTime_ms;
    arrAlmTimerOff_ms[20] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[20] := 0.0;
    arrAlmTimerOff_ms[20] := arrAlmTimerOff_ms[20] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[20] >= arrAlmHH_Lim[20]) AND (arrAlmTimerOn_ms[20] >= arrAlmOnDelay_ms[20]) THEN
    IF NOT arrAlmStateHH[20] THEN arrAlmUnacked[20] := TRUE; END_IF;
    arrAlmStateHH[20] := TRUE;
ELSIF (arrAlmPV[20] <= (arrAlmHH_Lim[20] - arrAlmDeadband[20])) AND (arrAlmTimerOff_ms[20] >= arrAlmOffDelay_ms[20]) THEN
    arrAlmStateHH[20] := FALSE;
END_IF;

IF (arrAlmPV[20] >= arrAlmH_Lim[20]) AND (arrAlmTimerOn_ms[20] >= arrAlmOnDelay_ms[20]) THEN
    IF NOT arrAlmStateH[20] THEN arrAlmUnacked[20] := TRUE; END_IF;
    arrAlmStateH[20] := TRUE;
ELSIF (arrAlmPV[20] <= (arrAlmH_Lim[20] - arrAlmDeadband[20])) AND (arrAlmTimerOff_ms[20] >= arrAlmOffDelay_ms[20]) THEN
    arrAlmStateH[20] := FALSE;
END_IF;

IF (arrAlmPV[20] <= arrAlmL_Lim[20]) AND (arrAlmTimerOn_ms[20] >= arrAlmOnDelay_ms[20]) THEN
    IF NOT arrAlmStateL[20] THEN arrAlmUnacked[20] := TRUE; END_IF;
    arrAlmStateL[20] := TRUE;
ELSIF (arrAlmPV[20] >= (arrAlmL_Lim[20] + arrAlmDeadband[20])) AND (arrAlmTimerOff_ms[20] >= arrAlmOffDelay_ms[20]) THEN
    arrAlmStateL[20] := FALSE;
END_IF;

IF (arrAlmPV[20] <= arrAlmLL_Lim[20]) AND (arrAlmTimerOn_ms[20] >= arrAlmOnDelay_ms[20]) THEN
    IF NOT arrAlmStateLL[20] THEN arrAlmUnacked[20] := TRUE; END_IF;
    arrAlmStateLL[20] := TRUE;
ELSIF (arrAlmPV[20] >= (arrAlmLL_Lim[20] + arrAlmDeadband[20])) AND (arrAlmTimerOff_ms[20] >= arrAlmOffDelay_ms[20]) THEN
    arrAlmStateLL[20] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[20] := FALSE;
END_IF;

IF arrAlmShelved[20] THEN
    arrAlmPriority[20] := 0;
ELSIF arrAlmStateHH[20] OR arrAlmStateLL[20] THEN
    arrAlmPriority[20] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[20] OR arrAlmStateL[20] THEN
    arrAlmPriority[20] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[20] := 0;
END_IF;

IF arrAlmPriority[20] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[20] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[20];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 21: SPI_Consecutive_Bridging [%] --- *)
arrAlmPV[21] := rSpiVolumePercent;
arrAlmHH_Lim[21] := 180.0000;
arrAlmH_Lim[21] := 155.0000;
arrAlmL_Lim[21] := 20.0000;
arrAlmLL_Lim[21] := 0.0000;
arrAlmDeadband[21] := 1.0000;
arrAlmOnDelay_ms[21] := 5.00;
arrAlmOffDelay_ms[21] := 10.00;

bAlmRawTrip := (arrAlmPV[21] >= arrAlmHH_Lim[21]) OR (arrAlmPV[21] >= arrAlmH_Lim[21]) OR
               (arrAlmPV[21] <= arrAlmL_Lim[21]) OR (arrAlmPV[21] <= arrAlmLL_Lim[21]);
bAlmRawClear := (arrAlmPV[21] <= (arrAlmH_Lim[21] - arrAlmDeadband[21])) AND
                (arrAlmPV[21] >= (arrAlmL_Lim[21] + arrAlmDeadband[21]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[21] := arrAlmTimerOn_ms[21] + rCycleTime_ms;
    arrAlmTimerOff_ms[21] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[21] := 0.0;
    arrAlmTimerOff_ms[21] := arrAlmTimerOff_ms[21] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[21] >= arrAlmHH_Lim[21]) AND (arrAlmTimerOn_ms[21] >= arrAlmOnDelay_ms[21]) THEN
    IF NOT arrAlmStateHH[21] THEN arrAlmUnacked[21] := TRUE; END_IF;
    arrAlmStateHH[21] := TRUE;
ELSIF (arrAlmPV[21] <= (arrAlmHH_Lim[21] - arrAlmDeadband[21])) AND (arrAlmTimerOff_ms[21] >= arrAlmOffDelay_ms[21]) THEN
    arrAlmStateHH[21] := FALSE;
END_IF;

IF (arrAlmPV[21] >= arrAlmH_Lim[21]) AND (arrAlmTimerOn_ms[21] >= arrAlmOnDelay_ms[21]) THEN
    IF NOT arrAlmStateH[21] THEN arrAlmUnacked[21] := TRUE; END_IF;
    arrAlmStateH[21] := TRUE;
ELSIF (arrAlmPV[21] <= (arrAlmH_Lim[21] - arrAlmDeadband[21])) AND (arrAlmTimerOff_ms[21] >= arrAlmOffDelay_ms[21]) THEN
    arrAlmStateH[21] := FALSE;
END_IF;

IF (arrAlmPV[21] <= arrAlmL_Lim[21]) AND (arrAlmTimerOn_ms[21] >= arrAlmOnDelay_ms[21]) THEN
    IF NOT arrAlmStateL[21] THEN arrAlmUnacked[21] := TRUE; END_IF;
    arrAlmStateL[21] := TRUE;
ELSIF (arrAlmPV[21] >= (arrAlmL_Lim[21] + arrAlmDeadband[21])) AND (arrAlmTimerOff_ms[21] >= arrAlmOffDelay_ms[21]) THEN
    arrAlmStateL[21] := FALSE;
END_IF;

IF (arrAlmPV[21] <= arrAlmLL_Lim[21]) AND (arrAlmTimerOn_ms[21] >= arrAlmOnDelay_ms[21]) THEN
    IF NOT arrAlmStateLL[21] THEN arrAlmUnacked[21] := TRUE; END_IF;
    arrAlmStateLL[21] := TRUE;
ELSIF (arrAlmPV[21] >= (arrAlmLL_Lim[21] + arrAlmDeadband[21])) AND (arrAlmTimerOff_ms[21] >= arrAlmOffDelay_ms[21]) THEN
    arrAlmStateLL[21] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[21] := FALSE;
END_IF;

IF arrAlmShelved[21] THEN
    arrAlmPriority[21] := 0;
ELSIF arrAlmStateHH[21] OR arrAlmStateLL[21] THEN
    arrAlmPriority[21] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[21] OR arrAlmStateL[21] THEN
    arrAlmPriority[21] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[21] := 0;
END_IF;

IF arrAlmPriority[21] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[21] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[21];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 22: SPI_Consecutive_Aperture_Clog [%] --- *)
arrAlmPV[22] := rSpiAreaPercent;
arrAlmHH_Lim[22] := 200.0000;
arrAlmH_Lim[22] := 175.0000;
arrAlmL_Lim[22] := 40.0000;
arrAlmLL_Lim[22] := 25.0000;
arrAlmDeadband[22] := 1.0000;
arrAlmOnDelay_ms[22] := 5.00;
arrAlmOffDelay_ms[22] := 10.00;

bAlmRawTrip := (arrAlmPV[22] >= arrAlmHH_Lim[22]) OR (arrAlmPV[22] >= arrAlmH_Lim[22]) OR
               (arrAlmPV[22] <= arrAlmL_Lim[22]) OR (arrAlmPV[22] <= arrAlmLL_Lim[22]);
bAlmRawClear := (arrAlmPV[22] <= (arrAlmH_Lim[22] - arrAlmDeadband[22])) AND
                (arrAlmPV[22] >= (arrAlmL_Lim[22] + arrAlmDeadband[22]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[22] := arrAlmTimerOn_ms[22] + rCycleTime_ms;
    arrAlmTimerOff_ms[22] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[22] := 0.0;
    arrAlmTimerOff_ms[22] := arrAlmTimerOff_ms[22] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[22] >= arrAlmHH_Lim[22]) AND (arrAlmTimerOn_ms[22] >= arrAlmOnDelay_ms[22]) THEN
    IF NOT arrAlmStateHH[22] THEN arrAlmUnacked[22] := TRUE; END_IF;
    arrAlmStateHH[22] := TRUE;
ELSIF (arrAlmPV[22] <= (arrAlmHH_Lim[22] - arrAlmDeadband[22])) AND (arrAlmTimerOff_ms[22] >= arrAlmOffDelay_ms[22]) THEN
    arrAlmStateHH[22] := FALSE;
END_IF;

IF (arrAlmPV[22] >= arrAlmH_Lim[22]) AND (arrAlmTimerOn_ms[22] >= arrAlmOnDelay_ms[22]) THEN
    IF NOT arrAlmStateH[22] THEN arrAlmUnacked[22] := TRUE; END_IF;
    arrAlmStateH[22] := TRUE;
ELSIF (arrAlmPV[22] <= (arrAlmH_Lim[22] - arrAlmDeadband[22])) AND (arrAlmTimerOff_ms[22] >= arrAlmOffDelay_ms[22]) THEN
    arrAlmStateH[22] := FALSE;
END_IF;

IF (arrAlmPV[22] <= arrAlmL_Lim[22]) AND (arrAlmTimerOn_ms[22] >= arrAlmOnDelay_ms[22]) THEN
    IF NOT arrAlmStateL[22] THEN arrAlmUnacked[22] := TRUE; END_IF;
    arrAlmStateL[22] := TRUE;
ELSIF (arrAlmPV[22] >= (arrAlmL_Lim[22] + arrAlmDeadband[22])) AND (arrAlmTimerOff_ms[22] >= arrAlmOffDelay_ms[22]) THEN
    arrAlmStateL[22] := FALSE;
END_IF;

IF (arrAlmPV[22] <= arrAlmLL_Lim[22]) AND (arrAlmTimerOn_ms[22] >= arrAlmOnDelay_ms[22]) THEN
    IF NOT arrAlmStateLL[22] THEN arrAlmUnacked[22] := TRUE; END_IF;
    arrAlmStateLL[22] := TRUE;
ELSIF (arrAlmPV[22] >= (arrAlmLL_Lim[22] + arrAlmDeadband[22])) AND (arrAlmTimerOff_ms[22] >= arrAlmOffDelay_ms[22]) THEN
    arrAlmStateLL[22] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[22] := FALSE;
END_IF;

IF arrAlmShelved[22] THEN
    arrAlmPriority[22] := 0;
ELSIF arrAlmStateHH[22] OR arrAlmStateLL[22] THEN
    arrAlmPriority[22] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[22] OR arrAlmStateL[22] THEN
    arrAlmPriority[22] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[22] := 0;
END_IF;

IF arrAlmPriority[22] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[22] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[22];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 23: TMR_Sensor_Discrepancy_Trip [N] --- *)
arrAlmPV[23] := rTmrDiffAB;
arrAlmHH_Lim[23] := 50.0000;
arrAlmH_Lim[23] := 30.0000;
arrAlmL_Lim[23] := -10.0000;
arrAlmLL_Lim[23] := -20.0000;
arrAlmDeadband[23] := 1.0000;
arrAlmOnDelay_ms[23] := 10.00;
arrAlmOffDelay_ms[23] := 20.00;

bAlmRawTrip := (arrAlmPV[23] >= arrAlmHH_Lim[23]) OR (arrAlmPV[23] >= arrAlmH_Lim[23]) OR
               (arrAlmPV[23] <= arrAlmL_Lim[23]) OR (arrAlmPV[23] <= arrAlmLL_Lim[23]);
bAlmRawClear := (arrAlmPV[23] <= (arrAlmH_Lim[23] - arrAlmDeadband[23])) AND
                (arrAlmPV[23] >= (arrAlmL_Lim[23] + arrAlmDeadband[23]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[23] := arrAlmTimerOn_ms[23] + rCycleTime_ms;
    arrAlmTimerOff_ms[23] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[23] := 0.0;
    arrAlmTimerOff_ms[23] := arrAlmTimerOff_ms[23] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[23] >= arrAlmHH_Lim[23]) AND (arrAlmTimerOn_ms[23] >= arrAlmOnDelay_ms[23]) THEN
    IF NOT arrAlmStateHH[23] THEN arrAlmUnacked[23] := TRUE; END_IF;
    arrAlmStateHH[23] := TRUE;
ELSIF (arrAlmPV[23] <= (arrAlmHH_Lim[23] - arrAlmDeadband[23])) AND (arrAlmTimerOff_ms[23] >= arrAlmOffDelay_ms[23]) THEN
    arrAlmStateHH[23] := FALSE;
END_IF;

IF (arrAlmPV[23] >= arrAlmH_Lim[23]) AND (arrAlmTimerOn_ms[23] >= arrAlmOnDelay_ms[23]) THEN
    IF NOT arrAlmStateH[23] THEN arrAlmUnacked[23] := TRUE; END_IF;
    arrAlmStateH[23] := TRUE;
ELSIF (arrAlmPV[23] <= (arrAlmH_Lim[23] - arrAlmDeadband[23])) AND (arrAlmTimerOff_ms[23] >= arrAlmOffDelay_ms[23]) THEN
    arrAlmStateH[23] := FALSE;
END_IF;

IF (arrAlmPV[23] <= arrAlmL_Lim[23]) AND (arrAlmTimerOn_ms[23] >= arrAlmOnDelay_ms[23]) THEN
    IF NOT arrAlmStateL[23] THEN arrAlmUnacked[23] := TRUE; END_IF;
    arrAlmStateL[23] := TRUE;
ELSIF (arrAlmPV[23] >= (arrAlmL_Lim[23] + arrAlmDeadband[23])) AND (arrAlmTimerOff_ms[23] >= arrAlmOffDelay_ms[23]) THEN
    arrAlmStateL[23] := FALSE;
END_IF;

IF (arrAlmPV[23] <= arrAlmLL_Lim[23]) AND (arrAlmTimerOn_ms[23] >= arrAlmOnDelay_ms[23]) THEN
    IF NOT arrAlmStateLL[23] THEN arrAlmUnacked[23] := TRUE; END_IF;
    arrAlmStateLL[23] := TRUE;
ELSIF (arrAlmPV[23] >= (arrAlmLL_Lim[23] + arrAlmDeadband[23])) AND (arrAlmTimerOff_ms[23] >= arrAlmOffDelay_ms[23]) THEN
    arrAlmStateLL[23] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[23] := FALSE;
END_IF;

IF arrAlmShelved[23] THEN
    arrAlmPriority[23] := 0;
ELSIF arrAlmStateHH[23] OR arrAlmStateLL[23] THEN
    arrAlmPriority[23] := 4; (* High Critical Priority *)
ELSIF arrAlmStateH[23] OR arrAlmStateL[23] THEN
    arrAlmPriority[23] := 2; (* Low Warning Priority *)
ELSE
    arrAlmPriority[23] := 0;
END_IF;

IF arrAlmPriority[23] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[23] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[23];
    END_IF;
END_IF;

bAlarmActive := (iActiveAlarmCount > 0);
bAlarmTripEmergency := (iHighestAlarmPriority >= 4);

(* ============================================================================ *)
(* 5.2 ROLLING 50-BOARD STATISTICAL PROCESS CONTROL (SPC) ENGINE                *)
(* ============================================================================ *)
IF bSpcResetStats THEN
    iSpcIndex := 0;
    iSpcSampleCount := 0;
    FOR iLoopIdx := 0 TO 49 DO
        arrSpcVol[iLoopIdx] := 100.0;
        arrSpcHeight[iLoopIdx] := 120.0;
        arrSpcForce[iLoopIdx] := 85.0;
        arrSpcAlignX[iLoopIdx] := 0.0;
        arrSpcAlignY[iLoopIdx] := 0.0;
    END_FOR;
ELSIF bCycleCompleted THEN
    (* Push new substrate inspection metrics into rolling circular buffer *)
    arrSpcVol[iSpcIndex] := rSpiVolumePercent;
    arrSpcHeight[iSpcIndex] := rSpiHeight_um;
    arrSpcForce[iSpcIndex] := rVotedSqueegeeForceFront_N;
    arrSpcAlignX[iSpcIndex] := rVisionAlignErrX_um + rEstSpiCorrOffsetX_um;
    arrSpcAlignY[iSpcIndex] := rVisionAlignErrY_um + rEstSpiCorrOffsetY_um;
    iSpcIndex := (iSpcIndex + 1) MOD 50;
    IF iSpcSampleCount < 50 THEN
        iSpcSampleCount := iSpcSampleCount + 1;
    END_IF;
END_IF;

(* Statistical Accumulator and Mean Calculation over valid samples *)
IF iSpcSampleCount >= 5 THEN
    rSpcVolSum := 0.0;
    rSpcHeightSum := 0.0;
    rSpcForceSum := 0.0;
    rSpcAlignXSum := 0.0;
    rSpcAlignYSum := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        IF iLoopIdx < iSpcSampleCount THEN
            rSpcVolSum := rSpcVolSum + arrSpcVol[iLoopIdx];
            rSpcHeightSum := rSpcHeightSum + arrSpcHeight[iLoopIdx];
            rSpcForceSum := rSpcForceSum + arrSpcForce[iLoopIdx];
            rSpcAlignXSum := rSpcAlignXSum + arrSpcAlignX[iLoopIdx];
            rSpcAlignYSum := rSpcAlignYSum + arrSpcAlignY[iLoopIdx];
        END_IF;
    END_FOR;
    rSpcMeanVolume_pct := rSpcVolSum / REAL_TO_LREAL(iSpcSampleCount);
    rSpcHeightSum := rSpcHeightSum / REAL_TO_LREAL(iSpcSampleCount);
    rSpcForceSum := rSpcForceSum / REAL_TO_LREAL(iSpcSampleCount);
    rSpcAlignXSum := rSpcAlignXSum / REAL_TO_LREAL(iSpcSampleCount);
    rSpcAlignYSum := rSpcAlignYSum / REAL_TO_LREAL(iSpcSampleCount);

    (* Variance and Standard Deviation Summation *)
    rSpcVolSqDiff := 0.0;
    rSpcHeightSqDiff := 0.0;
    rSpcForceSqDiff := 0.0;
    rSpcAlignXSqDiff := 0.0;
    rSpcAlignYSqDiff := 0.0;
    FOR iLoopIdx := 0 TO 49 DO
        IF iLoopIdx < iSpcSampleCount THEN
            rSpcVolSqDiff := rSpcVolSqDiff + (arrSpcVol[iLoopIdx] - rSpcMeanVolume_pct) * (arrSpcVol[iLoopIdx] - rSpcMeanVolume_pct);
            rSpcHeightSqDiff := rSpcHeightSqDiff + (arrSpcHeight[iLoopIdx] - rSpcHeightSum) * (arrSpcHeight[iLoopIdx] - rSpcHeightSum);
            rSpcForceSqDiff := rSpcForceSqDiff + (arrSpcForce[iLoopIdx] - rSpcForceSum) * (arrSpcForce[iLoopIdx] - rSpcForceSum);
            rSpcAlignXSqDiff := rSpcAlignXSqDiff + (arrSpcAlignX[iLoopIdx] - rSpcAlignXSum) * (arrSpcAlignX[iLoopIdx] - rSpcAlignXSum);
            rSpcAlignYSqDiff := rSpcAlignYSqDiff + (arrSpcAlignY[iLoopIdx] - rSpcAlignYSum) * (arrSpcAlignY[iLoopIdx] - rSpcAlignYSum);
        END_IF;
    END_FOR;
    rSpcStdDevVolume_pct := SQRT(MAX(rSpcVolSqDiff / REAL_TO_LREAL(iSpcSampleCount - 1), 0.0001));
    rSpcHeightSqDiff := SQRT(MAX(rSpcHeightSqDiff / REAL_TO_LREAL(iSpcSampleCount - 1), 0.0001));
    rSpcForceSqDiff := SQRT(MAX(rSpcForceSqDiff / REAL_TO_LREAL(iSpcSampleCount - 1), 0.0001));
    rSpcAlignXSqDiff := SQRT(MAX(rSpcAlignXSqDiff / REAL_TO_LREAL(iSpcSampleCount - 1), 0.0001));
    rSpcAlignYSqDiff := SQRT(MAX(rSpcAlignYSqDiff / REAL_TO_LREAL(iSpcSampleCount - 1), 0.0001));

    (* Process Capability Cpk Indices Calculation *)
    (* Volume: USL=130.0%, LSL=70.0% *)
    rSpcCpkVolume := MIN((130.0 - rSpcMeanVolume_pct) / (3.0 * rSpcStdDevVolume_pct),
                         (rSpcMeanVolume_pct - 70.0) / (3.0 * rSpcStdDevVolume_pct));
    (* Height: USL=150.0 um, LSL=90.0 um *)
    rSpcCpkHeight := MIN((150.0 - rSpcHeightSum) / (3.0 * rSpcHeightSqDiff),
                         (rSpcHeightSum - 90.0) / (3.0 * rSpcHeightSqDiff));
    (* Force: USL=110.0 N, LSL=60.0 N *)
    rSpcCpkDownforce := MIN((110.0 - rSpcForceSum) / (3.0 * rSpcForceSqDiff),
                            (rSpcForceSum - 60.0) / (3.0 * rSpcForceSqDiff));
    (* Align X: USL=15.0 um, LSL=-15.0 um *)
    rSpcCpkAlignX := MIN((15.0 - rSpcAlignXSum) / (3.0 * rSpcAlignXSqDiff),
                          (rSpcAlignXSum - (-15.0)) / (3.0 * rSpcAlignXSqDiff));
    (* Align Y: USL=15.0 um, LSL=-15.0 um *)
    rSpcCpkAlignY := MIN((15.0 - rSpcAlignYSum) / (3.0 * rSpcAlignYSqDiff),
                          (rSpcAlignYSum - (-15.0)) / (3.0 * rSpcAlignYSqDiff));

    (* Nelson Rules Verification for Paste Volume *)
    bSpcNelsonRule1_Vol := (ABS(rSpiVolumePercent - rSpcMeanVolume_pct) > (3.0 * rSpcStdDevVolume_pct));
END_IF;

(* ============================================================================ *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCKS & EDM MONITORING      *)
(* ============================================================================ *)
(* SIF-01: Dual-Channel Emergency Stop Cross-Monitoring *)
IF bSafetyEStop_ChA <> bSafetyEStop_ChB THEN
    rSafetyDiscrepancyTimer := rSafetyDiscrepancyTimer + rCycleTime_ms;
    IF rSafetyDiscrepancyTimer >= 100.0 THEN
        bSafetyEStopTripped := TRUE;
        bSifGlobalLatched := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepancyTimer := 0.0;
    IF (NOT bSafetyEStop_ChA) AND (NOT bSafetyEStop_ChB) THEN
        bSafetyEStopTripped := TRUE;
        bSifGlobalLatched := TRUE;
    END_IF;
END_IF;

(* SIF-02: Conveyor Safety Light Curtain Penetration *)
IF (NOT bSafetyLightCurtainLane1_ChA) OR (NOT bSafetyLightCurtainLane1_ChB) OR
   (NOT bSafetyLightCurtainLane2_ChA) OR (NOT bSafetyLightCurtainLane2_ChB) THEN
    bSafetyCurtainTripped := TRUE;
    bSifGlobalLatched := TRUE;
END_IF;

(* SIF-03: Top Hood Guard Enclosure Interlocks *)
IF (NOT bSafetyHoodGuard_ChA) OR (NOT bSafetyHoodGuard_ChB) THEN
    bSafetyHoodTripped := TRUE;
    bSifGlobalLatched := TRUE;
END_IF;

(* SIF-04: External Device Monitoring (EDM) Contactor Readback Plausibility *)
IF (NOT bSifGlobalLatched) AND (NOT bSafetyEdm_Feedback) THEN
    bSafetyEdmFault := TRUE;
    bSifGlobalLatched := TRUE;
END_IF;

(* Manual Operator Reset for Latched Category 4 Safety Fault *)
IF bCmdClear AND bSafetyEStop_ChA AND bSafetyEStop_ChB AND
   bSafetyLightCurtainLane1_ChA AND bSafetyLightCurtainLane1_ChB AND
   bSafetyLightCurtainLane2_ChA AND bSafetyLightCurtainLane2_ChB AND
   bSafetyHoodGuard_ChA AND bSafetyHoodGuard_ChB AND bSafetyEdm_Feedback THEN
    bSifGlobalLatched := FALSE;
    bSafetyEStopTripped := FALSE;
    bSafetyCurtainTripped := FALSE;
    bSafetyHoodTripped := FALSE;
    bSafetyEdmFault := FALSE;
END_IF;

(* Master Safety Outputs *)
bSafetyZoneHealthy := NOT bSifGlobalLatched;
bSafetyStoRelease := NOT bSifGlobalLatched;
bSafetyContactorRelease := (NOT bSifGlobalLatched) AND bSafetyEdm_Feedback;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS       *)
(* ============================================================================ *)
(* --- 7.1 Device Operational Status Word (dwDeviceStatus) --- *)
dwDeviceStatus := 16#00000000;
IF bEnable THEN dwDeviceStatus := dwDeviceStatus OR 16#00000001; END_IF;
IF bAutoMode THEN dwDeviceStatus := dwDeviceStatus OR 16#00000002; END_IF;
IF bReadyToPrint THEN dwDeviceStatus := dwDeviceStatus OR 16#00000004; END_IF;
IF bPrintingActive THEN dwDeviceStatus := dwDeviceStatus OR 16#00000008; END_IF;
IF bCycleCompleted THEN dwDeviceStatus := dwDeviceStatus OR 16#00000010; END_IF;
IF bActiveLaneIsLane1 THEN dwDeviceStatus := dwDeviceStatus OR 16#00000020; END_IF;
IF bStrokeIsForward THEN dwDeviceStatus := dwDeviceStatus OR 16#00000040; END_IF;
IF bNeedKneadingCycle THEN dwDeviceStatus := dwDeviceStatus OR 16#00000080; END_IF;
IF bVisionAligned THEN dwDeviceStatus := dwDeviceStatus OR 16#00000100; END_IF;
IF bSpiDataValid THEN dwDeviceStatus := dwDeviceStatus OR 16#00000200; END_IF;
IF bAlarmActive THEN dwDeviceStatus := dwDeviceStatus OR 16#00000400; END_IF;
IF bAlarmTripEmergency THEN dwDeviceStatus := dwDeviceStatus OR 16#00000800; END_IF;
IF bSifGlobalLatched THEN dwDeviceStatus := dwDeviceStatus OR 16#00001000; END_IF;

(* --- 7.2 ISA-18.2 Process Alarms Summary Word 1 (Active States) --- *)
dwAlarmSummaryWord1 := 16#00000000;
IF arrAlmStateHH[0] OR arrAlmStateLL[0] OR arrAlmStateH[0] OR arrAlmStateL[0] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000001;
END_IF;
IF arrAlmStateHH[1] OR arrAlmStateLL[1] OR arrAlmStateH[1] OR arrAlmStateL[1] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000002;
END_IF;
IF arrAlmStateHH[2] OR arrAlmStateLL[2] OR arrAlmStateH[2] OR arrAlmStateL[2] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000004;
END_IF;
IF arrAlmStateHH[3] OR arrAlmStateLL[3] OR arrAlmStateH[3] OR arrAlmStateL[3] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000008;
END_IF;
IF arrAlmStateHH[4] OR arrAlmStateLL[4] OR arrAlmStateH[4] OR arrAlmStateL[4] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000010;
END_IF;
IF arrAlmStateHH[5] OR arrAlmStateLL[5] OR arrAlmStateH[5] OR arrAlmStateL[5] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000020;
END_IF;
IF arrAlmStateHH[6] OR arrAlmStateLL[6] OR arrAlmStateH[6] OR arrAlmStateL[6] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000040;
END_IF;
IF arrAlmStateHH[7] OR arrAlmStateLL[7] OR arrAlmStateH[7] OR arrAlmStateL[7] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000080;
END_IF;
IF arrAlmStateHH[8] OR arrAlmStateLL[8] OR arrAlmStateH[8] OR arrAlmStateL[8] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000100;
END_IF;
IF arrAlmStateHH[9] OR arrAlmStateLL[9] OR arrAlmStateH[9] OR arrAlmStateL[9] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000200;
END_IF;
IF arrAlmStateHH[10] OR arrAlmStateLL[10] OR arrAlmStateH[10] OR arrAlmStateL[10] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000400;
END_IF;
IF arrAlmStateHH[11] OR arrAlmStateLL[11] OR arrAlmStateH[11] OR arrAlmStateL[11] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00000800;
END_IF;
IF arrAlmStateHH[12] OR arrAlmStateLL[12] OR arrAlmStateH[12] OR arrAlmStateL[12] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00001000;
END_IF;
IF arrAlmStateHH[13] OR arrAlmStateLL[13] OR arrAlmStateH[13] OR arrAlmStateL[13] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00002000;
END_IF;
IF arrAlmStateHH[14] OR arrAlmStateLL[14] OR arrAlmStateH[14] OR arrAlmStateL[14] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00004000;
END_IF;
IF arrAlmStateHH[15] OR arrAlmStateLL[15] OR arrAlmStateH[15] OR arrAlmStateL[15] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00008000;
END_IF;
IF arrAlmStateHH[16] OR arrAlmStateLL[16] OR arrAlmStateH[16] OR arrAlmStateL[16] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00010000;
END_IF;
IF arrAlmStateHH[17] OR arrAlmStateLL[17] OR arrAlmStateH[17] OR arrAlmStateL[17] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00020000;
END_IF;
IF arrAlmStateHH[18] OR arrAlmStateLL[18] OR arrAlmStateH[18] OR arrAlmStateL[18] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00040000;
END_IF;
IF arrAlmStateHH[19] OR arrAlmStateLL[19] OR arrAlmStateH[19] OR arrAlmStateL[19] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00080000;
END_IF;
IF arrAlmStateHH[20] OR arrAlmStateLL[20] OR arrAlmStateH[20] OR arrAlmStateL[20] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00100000;
END_IF;
IF arrAlmStateHH[21] OR arrAlmStateLL[21] OR arrAlmStateH[21] OR arrAlmStateL[21] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00200000;
END_IF;
IF arrAlmStateHH[22] OR arrAlmStateLL[22] OR arrAlmStateH[22] OR arrAlmStateL[22] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00400000;
END_IF;
IF arrAlmStateHH[23] OR arrAlmStateLL[23] OR arrAlmStateH[23] OR arrAlmStateL[23] THEN
    dwAlarmSummaryWord1 := dwAlarmSummaryWord1 OR 16#00800000;
END_IF;

(* --- 7.3 ISA-18.2 Process Alarms Summary Word 2 (Unacknowledged States) --- *)
dwAlarmSummaryWord2 := 16#00000000;
IF arrAlmUnacked[0] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000001;
END_IF;
IF arrAlmUnacked[1] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000002;
END_IF;
IF arrAlmUnacked[2] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000004;
END_IF;
IF arrAlmUnacked[3] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000008;
END_IF;
IF arrAlmUnacked[4] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000010;
END_IF;
IF arrAlmUnacked[5] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000020;
END_IF;
IF arrAlmUnacked[6] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000040;
END_IF;
IF arrAlmUnacked[7] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000080;
END_IF;
IF arrAlmUnacked[8] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000100;
END_IF;
IF arrAlmUnacked[9] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000200;
END_IF;
IF arrAlmUnacked[10] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000400;
END_IF;
IF arrAlmUnacked[11] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00000800;
END_IF;
IF arrAlmUnacked[12] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00001000;
END_IF;
IF arrAlmUnacked[13] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00002000;
END_IF;
IF arrAlmUnacked[14] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00004000;
END_IF;
IF arrAlmUnacked[15] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00008000;
END_IF;
IF arrAlmUnacked[16] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00010000;
END_IF;
IF arrAlmUnacked[17] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00020000;
END_IF;
IF arrAlmUnacked[18] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00040000;
END_IF;
IF arrAlmUnacked[19] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00080000;
END_IF;
IF arrAlmUnacked[20] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00100000;
END_IF;
IF arrAlmUnacked[21] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00200000;
END_IF;
IF arrAlmUnacked[22] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00400000;
END_IF;
IF arrAlmUnacked[23] THEN
    dwAlarmSummaryWord2 := dwAlarmSummaryWord2 OR 16#00800000;
END_IF;

(* --- 7.4 ISO 13849-1 Safety Diagnostics Word (dwSafetyStatusWord) --- *)
dwSafetyStatusWord := 16#00000000;
IF bSafetyEStopTripped THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000001; END_IF;
IF bSafetyCurtainTripped THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000002; END_IF;
IF bSafetyHoodTripped THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000004; END_IF;
IF bSafetyEdmFault THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000008; END_IF;
IF bSifGlobalLatched THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000010; END_IF;
IF bSafetyZoneHealthy THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000020; END_IF;
IF bSafetyStoRelease THEN dwSafetyStatusWord := dwSafetyStatusWord OR 16#00000040; END_IF;

(* --- 7.5 Statistical Process Control Diagnostics Word (dwSpcStatusWord) --- *)
dwSpcStatusWord := 16#00000000;
IF rSpcCpkVolume >= 1.67 THEN dwSpcStatusWord := dwSpcStatusWord OR 16#00000001; END_IF;
IF rSpcCpkVolume >= 1.33 THEN dwSpcStatusWord := dwSpcStatusWord OR 16#00000002; END_IF;
IF rSpcCpkHeight >= 1.33 THEN dwSpcStatusWord := dwSpcStatusWord OR 16#00000004; END_IF;
IF rSpcCpkDownforce >= 1.33 THEN dwSpcStatusWord := dwSpcStatusWord OR 16#00000008; END_IF;
IF bSpcNelsonRule1_Vol THEN dwSpcStatusWord := dwSpcStatusWord OR 16#00000010; END_IF;
IF iSpcSampleCount >= 50 THEN dwSpcStatusWord := dwSpcStatusWord OR 16#00000020; END_IF;

(* --- 7.6 Lane 1 & Lane 2 Conveyor Telemetry Words --- *)
dwLane1Status := 16#00000000;
IF bCmdLane1ConveyorRun THEN dwLane1Status := dwLane1Status OR 16#00000001; END_IF;
IF bCmdLane1ClampClose THEN dwLane1Status := dwLane1Status OR 16#00000002; END_IF;
IF bCmdLane1NestVacuumOn THEN dwLane1Status := dwLane1Status OR 16#00000004; END_IF;
IF rLane1BoardInPosSensor THEN dwLane1Status := dwLane1Status OR 16#00000008; END_IF;

dwLane2Status := 16#00000000;
IF bCmdLane2ConveyorRun THEN dwLane2Status := dwLane2Status OR 16#00000001; END_IF;
IF bCmdLane2ClampClose THEN dwLane2Status := dwLane2Status OR 16#00000002; END_IF;
IF bCmdLane2NestVacuumOn THEN dwLane2Status := dwLane2Status OR 16#00000004; END_IF;
IF rLane2BoardInPosSensor THEN dwLane2Status := dwLane2Status OR 16#00000008; END_IF;

(* --- 7.7 MPC Solver Diagnostics Word (dwMpcDiagStatus) --- *)
dwMpcDiagStatus := 16#00000000;
IF rMpcCostCurr < 50.0 THEN dwMpcDiagStatus := dwMpcDiagStatus OR 16#00000001; END_IF;
IF u_Control[0] >= u_Max[0] THEN dwMpcDiagStatus := dwMpcDiagStatus OR 16#00000002; END_IF;
IF u_Control[1] >= u_Max[1] THEN dwMpcDiagStatus := dwMpcDiagStatus OR 16#00000004; END_IF;
IF u_Control[2] >= u_Max[2] THEN dwMpcDiagStatus := dwMpcDiagStatus OR 16#00000008; END_IF;
IF u_Control[3] >= u_Max[3] THEN dwMpcDiagStatus := dwMpcDiagStatus OR 16#00000010; END_IF;

(* --- 7.8 Final Actuator Commands Output Mapping --- *)
rCmdSqueegeeFrontForce_N := u_Control[0];
rCmdSqueegeeRearForce_N := u_Control[1];
rCmdSqueegeeVelocity_mms := u_Control[2];
rCmdZLiftVelocity_ums := u_Control[3];
rCmdSqueegeeAngle_deg := rSpPrintAngle_deg;

END_FUNCTION_BLOCK
