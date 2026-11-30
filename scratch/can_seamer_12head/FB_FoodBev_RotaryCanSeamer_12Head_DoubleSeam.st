FUNCTION_BLOCK FB_FoodBev_RotaryCanSeamer_12Head_DoubleSeam
(* ============================================================================ *)
(* V7 CYBER-PHYSICAL ARCHITECTURE: 12-HEAD HIGH-SPEED ROTARY BEVERAGE CAN SEAMER*)
(* Asset Rating : 2,000 cans/min (166.67 rpm Turret), 12 Seaming Spindles      *)
(* Operations   : 1st-Op Curled Edge Forming + 2nd-Op High-Pressure Ironing     *)
(* Observer     : <1 ms Piezo Dynamic Radial/Axial Force & Seam Geometry Est.   *)
(* Atmosphere   : Under-Cover CO2 / N2 / Steam-Vac Gassing Barrier Control      *)
(* Safety       : ISO 13849-1 Category 4 PL e Dual-Channel Transparent Guarding *)
(* Standards    : IEC 61131-3 ST, OMAC PackML (17 States), ANSI/ISA-18.2, SPC   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Task & System Timing --- *)
    rScanTime_ms                 : REAL := 1.0;        (* PLC deterministic cyclic task period [ms] *)
    rSubCyclePiezo_ms            : REAL := 0.2;        (* High-speed piezo force oversampling period [ms] *)
    bSysFirstScan                : BOOL := FALSE;      (* First PLC scan initialization pulse *)
    bSystemClock1Hz              : BOOL := FALSE;      (* Heartbeat diagnostic clock [Hz] *)

    (* --- PackML & Operator HMI Commands --- *)
    iCmdUnitMode                 : INT := 1;           (* 1=Production, 2=Maintenance, 3=Manual, 4=CIP_SIP, 5=DryCal *)
    bCmdStart                    : BOOL := FALSE;      (* PackML Start command *)
    bCmdStop                     : BOOL := FALSE;      (* PackML Stop command *)
    bCmdHold                     : BOOL := FALSE;      (* PackML Hold command *)
    bCmdUnhold                   : BOOL := FALSE;      (* PackML Unhold command *)
    bCmdSuspend                  : BOOL := FALSE;      (* PackML Suspend (starved/blocked) command *)
    bCmdUnsuspend                : BOOL := FALSE;      (* PackML Unsuspend command *)
    bCmdAbort                    : BOOL := FALSE;      (* PackML Abort command *)
    bCmdClear                    : BOOL := FALSE;      (* PackML Clear fault command *)
    bCmdReset                    : BOOL := FALSE;      (* PackML Reset command *)
    bCmdComplete                 : BOOL := FALSE;      (* PackML Batch Complete / Tail-out command *)
    bCmdAlarmAckAll              : BOOL := FALSE;      (* ISA-18.2 Global alarm acknowledge *)
    bCmdAlarmShelveEn            : BOOL := FALSE;      (* ISA-18.2 Maintenance alarm shelve enable *)
    bCmdMPCEnable                : BOOL := TRUE;       (* Enable N=8 Receding Horizon MPC active trim *)
    bCmdManualJog                : BOOL := FALSE;      (* Safe Limited Speed (SLS) jog request *)
    bCmdCIPWashStart             : BOOL := FALSE;      (* Initiate hot caustic CIP/SIP sanitation cycle *)
    bCmdResetSPCBuffers          : BOOL := FALSE;      (* Clear rolling 50-can SPC Cpk ring buffers *)

    (* --- Production Setpoints & Can/Lid Recipe Parameters --- *)
    rSpLineSpeed_cpm             : REAL := 2000.0;     (* Target line throughput [cans/min] *)
    rSpFillerSyncPhaseOffset_deg : REAL := 0.0;        (* Electronic cam phase offset to rotary filler [deg] *)
    rSpOp1RadialForce_kN         : REAL := 1.45;       (* Target 1st-Op curl forming peak radial force [kN] *)
    rSpOp2RadialForce_kN         : REAL := 2.35;       (* Target 2nd-Op ironing peak radial force [kN] *)
    rSpChuckAxialLoad_kN         : REAL := 1.85;       (* Target chuck-to-lifter axial clamping force [kN] *)
    rSpUnderCoverPressure_bar    : REAL := 0.65;       (* Target CO2/N2/Steam-Vac under-cover pressure [bar] *)
    rSpHeadspaceO2Target_pct     : REAL := 0.35;       (* Target residual headspace O2 concentration [%] *)
    rSpSteamVacTemp_degC         : REAL := 118.0;      (* Target under-cover steam injection temp [deg C] *)
    rSpLifterPreload_N           : REAL := 1150.0;     (* Target lifter cam in-feed spring preload [N] *)
    rSpCanHeight_mm              : REAL := 115.2;      (* Nominal beverage can body height (211x413/Sleek) [mm] *)
    rSpEndDiameter_mm            : REAL := 52.4;       (* Nominal 202 B64 / CDL lid diameter [mm] *)
    rSpSeamThicknessNom_um       : REAL := 1120.0;     (* Target finished double seam thickness [um] *)
    rSpBodyHookNom_um            : REAL := 1650.0;     (* Target body hook length [um] *)
    rSpCoverHookNom_um           : REAL := 1680.0;     (* Target cover hook length [um] *)
    rSpOverlapMin_um             : REAL := 1050.0;     (* Minimum acceptable seam overlap [um] *)

    (* --- TMR 2oo3 Sensor Triad 1: Main Rotary Turret Speed & Master Encoder --- *)
    rTurretSpeed_ChA_rpm         : REAL := 0.0;        (* Turret speed Channel A [rpm] *)
    rTurretSpeed_ChB_rpm         : REAL := 0.0;        (* Turret speed Channel B [rpm] *)
    rTurretSpeed_ChC_rpm         : REAL := 0.0;        (* Turret speed Channel C [rpm] *)
    bTurretSpeed_ChA_OK          : BOOL := TRUE;       (* Turret speed ChA hardware healthy *)
    bTurretSpeed_ChB_OK          : BOOL := TRUE;       (* Turret speed ChB hardware healthy *)
    bTurretSpeed_ChC_OK          : BOOL := TRUE;       (* Turret speed ChC hardware healthy *)
    rTurretAngle_deg             : REAL := 0.0;        (* High-res 24-bit absolute turret angle [deg] *)

    (* --- TMR 2oo3 Sensor Triad 2: Filler-to-Seamer Electronic Sync Phase --- *)
    rFillerPhase_ChA_deg         : REAL := 0.0;        (* Filler transfer starwheel phase ChA [deg] *)
    rFillerPhase_ChB_deg         : REAL := 0.0;        (* Filler transfer starwheel phase ChB [deg] *)
    rFillerPhase_ChC_deg         : REAL := 0.0;        (* Filler transfer starwheel phase ChC [deg] *)
    bFillerPhase_ChA_OK          : BOOL := TRUE;       (* Filler phase ChA healthy *)
    bFillerPhase_ChB_OK          : BOOL := TRUE;       (* Filler phase ChB healthy *)
    bFillerPhase_ChC_OK          : BOOL := TRUE;       (* Filler phase ChC healthy *)
    rFillerLineSpeed_cpm         : REAL := 0.0;        (* Master rotary can filler speed [cans/min] *)
    bFillerSyncReady             : BOOL := FALSE;      (* Upstream rotary filler ready for electronic lock *)

    (* --- TMR 2oo3 Sensor Triad 3: Main Chuck Axial Clamping Load --- *)
    rChuckAxial_ChA_kN           : REAL := 0.0;        (* Chuck axial load ChA [kN] *)
    rChuckAxial_ChB_kN           : REAL := 0.0;        (* Chuck axial load ChB [kN] *)
    rChuckAxial_ChC_kN           : REAL := 0.0;        (* Chuck axial load ChC [kN] *)
    bChuckAxial_ChA_OK           : BOOL := TRUE;       (* Chuck axial ChA healthy *)
    bChuckAxial_ChB_OK           : BOOL := TRUE;       (* Chuck axial ChB healthy *)
    bChuckAxial_ChC_OK           : BOOL := TRUE;       (* Chuck axial ChC healthy *)

    (* --- TMR 2oo3 Sensor Triad 4: Under-Cover CO2/N2/Steam-Vac Pressure --- *)
    rGassingPress_ChA_bar        : REAL := 0.0;        (* Under-cover gassing manifold pressure ChA [bar] *)
    rGassingPress_ChB_bar        : REAL := 0.0;        (* Under-cover gassing manifold pressure ChB [bar] *)
    rGassingPress_ChC_bar        : REAL := 0.0;        (* Under-cover gassing manifold pressure ChC [bar] *)
    bGassingPress_ChA_OK         : BOOL := TRUE;       (* Gassing pressure ChA healthy *)
    bGassingPress_ChB_OK         : BOOL := TRUE;       (* Gassing pressure ChB healthy *)
    bGassingPress_ChC_OK         : BOOL := TRUE;       (* Gassing pressure ChC healthy *)

    (* --- TMR 2oo3 Sensor Triad 5: Lifter Cam In-Feed Spring Preload --- *)
    rLifterForce_ChA_N           : REAL := 0.0;        (* Lifter cam in-feed spring load ChA [N] *)
    rLifterForce_ChB_N           : REAL := 0.0;        (* Lifter cam in-feed spring load ChB [N] *)
    rLifterForce_ChC_N           : REAL := 0.0;        (* Lifter cam in-feed spring load ChC [N] *)
    bLifterForce_ChA_OK          : BOOL := TRUE;       (* Lifter force ChA healthy *)
    bLifterForce_ChB_OK          : BOOL := TRUE;       (* Lifter force ChB healthy *)
    bLifterForce_ChC_OK          : BOOL := TRUE;       (* Lifter force ChC healthy *)

    (* --- TMR 2oo3 Sensor Triad 6: Main Turret Gearbox & Spindle Oil Temp --- *)
    rOilTemp_ChA_degC            : REAL := 35.0;       (* Turret oil temperature ChA [deg C] *)
    rOilTemp_ChB_degC            : REAL := 35.0;       (* Turret oil temperature ChB [deg C] *)
    rOilTemp_ChC_degC            : REAL := 35.0;       (* Turret oil temperature ChC [deg C] *)
    bOilTemp_ChA_OK              : BOOL := TRUE;       (* Oil temp ChA healthy *)
    bOilTemp_ChB_OK              : BOOL := TRUE;       (* Oil temp ChB healthy *)
    bOilTemp_ChC_OK              : BOOL := TRUE;       (* Oil temp ChC healthy *)

    (* --- Auxiliary Utilities, Gassing, Vacuum, and Drive Telemetry --- *)
    rCO2SupplyPress_bar          : REAL := 6.5;        (* CO2 / N2 bulk header supply pressure [bar] *)
    rSteamSupplyTemp_degC        : REAL := 125.0;      (* Culinary steam header temperature [deg C] *)
    rSteamSupplyPress_bar        : REAL := 2.4;        (* Culinary steam header pressure [bar] *)
    rHeadspaceO2Sensor_pct       : REAL := 0.35;       (* Inline optical/paramagnetic O2 analyzer [%] *)
    rMainDriveTorque_Nm          : REAL := 0.0;        (* Turret servo actual shaft torque [Nm] *)
    rServoDCBusVolt_V            : REAL := 640.0;      (* Common servo DC bus voltage [V] *)
    rHydClampPress_bar           : REAL := 120.0;      (* Hydraulic upper turret height lock pressure [bar] *)
    rPlantAirPress_bar           : REAL := 6.2;        (* Pneumatic instrument & reject air pressure [bar] *)
    rInfeedStarTorque_Nm         : REAL := 12.0;       (* Infeed can transfer starwheel torque [Nm] *)
    rDischargeBackPress_pct      : REAL := 15.0;       (* Discharge mass-conveyor accumulation [%] *)
    rPiezoNoiseFloor_mV          : REAL := 1.2;        (* Piezo charge amplifier baseline noise [mV] *)
    rSpindleCoolantFlow_m3h      : REAL := 3.8;        (* Turret heat-exchanger coolant flow [m3/h] *)
    rAmbientEnclosureO2_pct      : REAL := 20.9;       (* Enclosure interior ambient O2 safety monitor [%] *)
    rAmbientTemp_degC            : REAL := 24.0;       (* Packaging hall ambient temperature [deg C] *)
    bInfeedCanPresent            : BOOL := FALSE;      (* Optical can-in-pocket sensor at infeed *)
    bLidStackReady               : BOOL := TRUE;       (* Downstacker lid magazine present *)
    bDownstreamConveyorReady     : BOOL := TRUE;       (* Pasteurizer / discharge conveyor ready *)

    (* --- 12-Head High-Frequency Piezo Dynamic Seam Force & Displacement Inputs --- *)
    rH01_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 01 1st-Op curl radial piezo force [kN] *)
    rH01_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 01 2nd-Op iron radial piezo force [kN] *)
    rH01_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 01 chuck dynamic axial piezo load [kN] *)
    rH01_LifterSpring_N        : REAL := 1150.0;     (* Head 01 lifter spring compression force [N] *)
    rH01_RollCamPos_um         : REAL := 0.0;        (* Head 01 LVDT/encoder roll radial pos [um] *)
    rH01_SpindleVib_mms        : REAL := 0.4;        (* Head 01 spindle bearing vibration RMS [mm/s] *)
    bH01_CanDetected           : BOOL := FALSE;      (* Head 01 synchronous can-on-lifter flag *)
    rH02_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 02 1st-Op curl radial piezo force [kN] *)
    rH02_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 02 2nd-Op iron radial piezo force [kN] *)
    rH02_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 02 chuck dynamic axial piezo load [kN] *)
    rH02_LifterSpring_N        : REAL := 1150.0;     (* Head 02 lifter spring compression force [N] *)
    rH02_RollCamPos_um         : REAL := 0.0;        (* Head 02 LVDT/encoder roll radial pos [um] *)
    rH02_SpindleVib_mms        : REAL := 0.4;        (* Head 02 spindle bearing vibration RMS [mm/s] *)
    bH02_CanDetected           : BOOL := FALSE;      (* Head 02 synchronous can-on-lifter flag *)
    rH03_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 03 1st-Op curl radial piezo force [kN] *)
    rH03_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 03 2nd-Op iron radial piezo force [kN] *)
    rH03_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 03 chuck dynamic axial piezo load [kN] *)
    rH03_LifterSpring_N        : REAL := 1150.0;     (* Head 03 lifter spring compression force [N] *)
    rH03_RollCamPos_um         : REAL := 0.0;        (* Head 03 LVDT/encoder roll radial pos [um] *)
    rH03_SpindleVib_mms        : REAL := 0.4;        (* Head 03 spindle bearing vibration RMS [mm/s] *)
    bH03_CanDetected           : BOOL := FALSE;      (* Head 03 synchronous can-on-lifter flag *)
    rH04_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 04 1st-Op curl radial piezo force [kN] *)
    rH04_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 04 2nd-Op iron radial piezo force [kN] *)
    rH04_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 04 chuck dynamic axial piezo load [kN] *)
    rH04_LifterSpring_N        : REAL := 1150.0;     (* Head 04 lifter spring compression force [N] *)
    rH04_RollCamPos_um         : REAL := 0.0;        (* Head 04 LVDT/encoder roll radial pos [um] *)
    rH04_SpindleVib_mms        : REAL := 0.4;        (* Head 04 spindle bearing vibration RMS [mm/s] *)
    bH04_CanDetected           : BOOL := FALSE;      (* Head 04 synchronous can-on-lifter flag *)
    rH05_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 05 1st-Op curl radial piezo force [kN] *)
    rH05_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 05 2nd-Op iron radial piezo force [kN] *)
    rH05_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 05 chuck dynamic axial piezo load [kN] *)
    rH05_LifterSpring_N        : REAL := 1150.0;     (* Head 05 lifter spring compression force [N] *)
    rH05_RollCamPos_um         : REAL := 0.0;        (* Head 05 LVDT/encoder roll radial pos [um] *)
    rH05_SpindleVib_mms        : REAL := 0.4;        (* Head 05 spindle bearing vibration RMS [mm/s] *)
    bH05_CanDetected           : BOOL := FALSE;      (* Head 05 synchronous can-on-lifter flag *)
    rH06_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 06 1st-Op curl radial piezo force [kN] *)
    rH06_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 06 2nd-Op iron radial piezo force [kN] *)
    rH06_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 06 chuck dynamic axial piezo load [kN] *)
    rH06_LifterSpring_N        : REAL := 1150.0;     (* Head 06 lifter spring compression force [N] *)
    rH06_RollCamPos_um         : REAL := 0.0;        (* Head 06 LVDT/encoder roll radial pos [um] *)
    rH06_SpindleVib_mms        : REAL := 0.4;        (* Head 06 spindle bearing vibration RMS [mm/s] *)
    bH06_CanDetected           : BOOL := FALSE;      (* Head 06 synchronous can-on-lifter flag *)
    rH07_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 07 1st-Op curl radial piezo force [kN] *)
    rH07_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 07 2nd-Op iron radial piezo force [kN] *)
    rH07_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 07 chuck dynamic axial piezo load [kN] *)
    rH07_LifterSpring_N        : REAL := 1150.0;     (* Head 07 lifter spring compression force [N] *)
    rH07_RollCamPos_um         : REAL := 0.0;        (* Head 07 LVDT/encoder roll radial pos [um] *)
    rH07_SpindleVib_mms        : REAL := 0.4;        (* Head 07 spindle bearing vibration RMS [mm/s] *)
    bH07_CanDetected           : BOOL := FALSE;      (* Head 07 synchronous can-on-lifter flag *)
    rH08_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 08 1st-Op curl radial piezo force [kN] *)
    rH08_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 08 2nd-Op iron radial piezo force [kN] *)
    rH08_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 08 chuck dynamic axial piezo load [kN] *)
    rH08_LifterSpring_N        : REAL := 1150.0;     (* Head 08 lifter spring compression force [N] *)
    rH08_RollCamPos_um         : REAL := 0.0;        (* Head 08 LVDT/encoder roll radial pos [um] *)
    rH08_SpindleVib_mms        : REAL := 0.4;        (* Head 08 spindle bearing vibration RMS [mm/s] *)
    bH08_CanDetected           : BOOL := FALSE;      (* Head 08 synchronous can-on-lifter flag *)
    rH09_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 09 1st-Op curl radial piezo force [kN] *)
    rH09_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 09 2nd-Op iron radial piezo force [kN] *)
    rH09_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 09 chuck dynamic axial piezo load [kN] *)
    rH09_LifterSpring_N        : REAL := 1150.0;     (* Head 09 lifter spring compression force [N] *)
    rH09_RollCamPos_um         : REAL := 0.0;        (* Head 09 LVDT/encoder roll radial pos [um] *)
    rH09_SpindleVib_mms        : REAL := 0.4;        (* Head 09 spindle bearing vibration RMS [mm/s] *)
    bH09_CanDetected           : BOOL := FALSE;      (* Head 09 synchronous can-on-lifter flag *)
    rH10_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 10 1st-Op curl radial piezo force [kN] *)
    rH10_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 10 2nd-Op iron radial piezo force [kN] *)
    rH10_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 10 chuck dynamic axial piezo load [kN] *)
    rH10_LifterSpring_N        : REAL := 1150.0;     (* Head 10 lifter spring compression force [N] *)
    rH10_RollCamPos_um         : REAL := 0.0;        (* Head 10 LVDT/encoder roll radial pos [um] *)
    rH10_SpindleVib_mms        : REAL := 0.4;        (* Head 10 spindle bearing vibration RMS [mm/s] *)
    bH10_CanDetected           : BOOL := FALSE;      (* Head 10 synchronous can-on-lifter flag *)
    rH11_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 11 1st-Op curl radial piezo force [kN] *)
    rH11_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 11 2nd-Op iron radial piezo force [kN] *)
    rH11_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 11 chuck dynamic axial piezo load [kN] *)
    rH11_LifterSpring_N        : REAL := 1150.0;     (* Head 11 lifter spring compression force [N] *)
    rH11_RollCamPos_um         : REAL := 0.0;        (* Head 11 LVDT/encoder roll radial pos [um] *)
    rH11_SpindleVib_mms        : REAL := 0.4;        (* Head 11 spindle bearing vibration RMS [mm/s] *)
    bH11_CanDetected           : BOOL := FALSE;      (* Head 11 synchronous can-on-lifter flag *)
    rH12_PiezoOp1Force_kN      : REAL := 0.0;        (* Head 12 1st-Op curl radial piezo force [kN] *)
    rH12_PiezoOp2Force_kN      : REAL := 0.0;        (* Head 12 2nd-Op iron radial piezo force [kN] *)
    rH12_PiezoAxialLoad_kN     : REAL := 0.0;        (* Head 12 chuck dynamic axial piezo load [kN] *)
    rH12_LifterSpring_N        : REAL := 1150.0;     (* Head 12 lifter spring compression force [N] *)
    rH12_RollCamPos_um         : REAL := 0.0;        (* Head 12 LVDT/encoder roll radial pos [um] *)
    rH12_SpindleVib_mms        : REAL := 0.4;        (* Head 12 spindle bearing vibration RMS [mm/s] *)
    bH12_CanDetected           : BOOL := FALSE;      (* Head 12 synchronous can-on-lifter flag *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Interlock Inputs --- *)
    bSIF_EStop_ChA               : BOOL := TRUE;       (* E-Stop dual-channel loop A (TRUE=Healthy) *)
    bSIF_EStop_ChB               : BOOL := TRUE;       (* E-Stop dual-channel loop B (TRUE=Healthy) *)
    bSIF_DoorFront_ChA           : BOOL := TRUE;       (* Transparent front enclosure guard door ChA *)
    bSIF_DoorFront_ChB           : BOOL := TRUE;       (* Transparent front enclosure guard door ChB *)
    bSIF_DoorRear_ChA            : BOOL := TRUE;       (* Transparent rear drive guard door ChA *)
    bSIF_DoorRear_ChB            : BOOL := TRUE;       (* Transparent rear drive guard door ChB *)
    bSIF_DoorInfeed_ChA          : BOOL := TRUE;       (* Transparent infeed starwheel guard door ChA *)
    bSIF_DoorInfeed_ChB          : BOOL := TRUE;       (* Transparent infeed starwheel guard door ChB *)
    bSIF_DoorDisch_ChA           : BOOL := TRUE;       (* Transparent discharge turret guard door ChA *)
    bSIF_DoorDisch_ChB           : BOOL := TRUE;       (* Transparent discharge turret guard door ChB *)
    bSIF_CanJamChute_ChA         : BOOL := TRUE;       (* Infeed/discharge jam safety gate ChA *)
    bSIF_CanJamChute_ChB         : BOOL := TRUE;       (* Infeed/discharge jam safety gate ChB *)
    bSIF_EDM_ContactorA          : BOOL := TRUE;       (* External Device Monitoring feedback contactor A *)
    bSIF_EDM_ContactorB          : BOOL := TRUE;       (* External Device Monitoring feedback contactor B *)
    bSIF_JogEnablePendant_ChA    : BOOL := FALSE;      (* 3-pos enabling pendant ChA for SLS maintenance *)
    bSIF_JogEnablePendant_ChB    : BOOL := FALSE;      (* 3-pos enabling pendant ChB for SLS maintenance *)
    bSIF_SafeResetPulse          : BOOL := FALSE;      (* Falling/rising edge safe safety-relay reset *)
END_VAR

VAR_OUTPUT
    (* --- Primary Servo, Cam & Process Actuator Commands --- *)
    rOutTurretSpeedCmd_rpm       : REAL := 0.0;        (* Master turret servo speed reference [rpm] *)
    rOutTurretTorqueFF_Nm        : REAL := 0.0;        (* MPC + dynamic inertia torque feedforward [Nm] *)
    rOutFillerSyncTrim_deg       : REAL := 0.0;        (* Electronic cam phase trim to filler [deg] *)
    rOutOp1RollRadialTrim_um     : REAL := 0.0;        (* Global 1st-Op roll radial micro-trim [um] *)
    rOutOp2RollRadialTrim_um     : REAL := 0.0;        (* Global 2nd-Op roll radial micro-trim [um] *)
    rOutCO2ValveCmd_pct          : REAL := 0.0;        (* Under-cover CO2/N2 proportional valve [%] *)
    rOutSteamVacValveCmd_pct     : REAL := 0.0;        (* Under-cover culinary steam-vac valve [%] *)
    rOutLifterAirReg_bar         : REAL := 0.0;        (* Lifter pneumatic cushion/preload trim [bar] *)
    bOutLidDropSolenoidEn        : BOOL := FALSE;      (* Synchronized lid downstacker feed enable *)
    bOutInfeedCanGateOpen        : BOOL := FALSE;      (* Pneumatic can-stop gate solenoid *)
    bOutRejectDiverterPulse      : BOOL := FALSE;      (* High-speed air-knife bad-seam can reject *)
    bOutCIPSprayValvesOpen       : BOOL := FALSE;      (* CIP/SIP washdown spray manifold enable *)

    (* --- Per-Head 12-Head Individual Servo Roll Micro-Adjustments & Rejects --- *)
    rOutH01_MicroTrim_um        : REAL := 0.0;        (* Head 01 piezo-hydraulic radial compensation [um] *)
    bOutH01_RejectFlag          : BOOL := FALSE;      (* Head 01 cycle seam integrity reject *)
    rOutH02_MicroTrim_um        : REAL := 0.0;        (* Head 02 piezo-hydraulic radial compensation [um] *)
    bOutH02_RejectFlag          : BOOL := FALSE;      (* Head 02 cycle seam integrity reject *)
    rOutH03_MicroTrim_um        : REAL := 0.0;        (* Head 03 piezo-hydraulic radial compensation [um] *)
    bOutH03_RejectFlag          : BOOL := FALSE;      (* Head 03 cycle seam integrity reject *)
    rOutH04_MicroTrim_um        : REAL := 0.0;        (* Head 04 piezo-hydraulic radial compensation [um] *)
    bOutH04_RejectFlag          : BOOL := FALSE;      (* Head 04 cycle seam integrity reject *)
    rOutH05_MicroTrim_um        : REAL := 0.0;        (* Head 05 piezo-hydraulic radial compensation [um] *)
    bOutH05_RejectFlag          : BOOL := FALSE;      (* Head 05 cycle seam integrity reject *)
    rOutH06_MicroTrim_um        : REAL := 0.0;        (* Head 06 piezo-hydraulic radial compensation [um] *)
    bOutH06_RejectFlag          : BOOL := FALSE;      (* Head 06 cycle seam integrity reject *)
    rOutH07_MicroTrim_um        : REAL := 0.0;        (* Head 07 piezo-hydraulic radial compensation [um] *)
    bOutH07_RejectFlag          : BOOL := FALSE;      (* Head 07 cycle seam integrity reject *)
    rOutH08_MicroTrim_um        : REAL := 0.0;        (* Head 08 piezo-hydraulic radial compensation [um] *)
    bOutH08_RejectFlag          : BOOL := FALSE;      (* Head 08 cycle seam integrity reject *)
    rOutH09_MicroTrim_um        : REAL := 0.0;        (* Head 09 piezo-hydraulic radial compensation [um] *)
    bOutH09_RejectFlag          : BOOL := FALSE;      (* Head 09 cycle seam integrity reject *)
    rOutH10_MicroTrim_um        : REAL := 0.0;        (* Head 10 piezo-hydraulic radial compensation [um] *)
    bOutH10_RejectFlag          : BOOL := FALSE;      (* Head 10 cycle seam integrity reject *)
    rOutH11_MicroTrim_um        : REAL := 0.0;        (* Head 11 piezo-hydraulic radial compensation [um] *)
    bOutH11_RejectFlag          : BOOL := FALSE;      (* Head 11 cycle seam integrity reject *)
    rOutH12_MicroTrim_um        : REAL := 0.0;        (* Head 12 piezo-hydraulic radial compensation [um] *)
    bOutH12_RejectFlag          : BOOL := FALSE;      (* Head 12 cycle seam integrity reject *)

    (* --- PackML State, Mode & Electronic Sync Telemetry --- *)
    iOutPackMLState              : INT := 2;           (* 1..17 OMAC PackML state code *)
    iOutPackMLMode               : INT := 1;           (* Active unit mode *)
    rOutActualThroughput_cpm     : REAL := 0.0;        (* Measured cans/min throughput [cans/min] *)
    bOutFillerCamLocked          : BOOL := FALSE;      (* Electronic cam phase-lock established *)
    rOutVotedTurretSpeed_rpm     : REAL := 0.0;        (* 2oo3 voted turret speed [rpm] *)
    rOutVotedGassingPress_bar    : REAL := 0.0;        (* 2oo3 voted under-cover gassing press [bar] *)
    rOutVotedChuckAxial_kN       : REAL := 0.0;        (* 2oo3 voted chuck axial load [kN] *)
    rOutEstSeamThickness_um      : REAL := 1120.0;     (* Observer estimated fleet seam thickness [um] *)
    rOutEstHeadspaceO2_pct       : REAL := 0.35;       (* Observer estimated residual O2 [%] *)

    (* --- Safety Instrumented System (Cat 4 PL e) Outputs --- *)
    bOutSIF_STO_Healthy          : BOOL := FALSE;      (* Safe Torque Off (STO) dual-channel permit *)
    bOutSIF_SS1_Active           : BOOL := FALSE;      (* Safe Stop 1 controlled deceleration active *)
    bOutSIF_SLS_Permitted        : BOOL := FALSE;      (* Safe Limited Speed (<60 cpm) jog permitted *)
    bOutSIF_GuardLockRelease     : BOOL := FALSE;      (* Transparent enclosure solenoid unlock permit *)
    bOutSIF_SafetyFault          : BOOL := FALSE;      (* Cat 4 discrepancy/EDM fault latch *)

    (* --- ISA-18.2 Alarm Summary & Rolling 50-Can SPC Metrics --- *)
    bOutAnyCriticalHHLLAlarm     : BOOL := FALSE;      (* Priority 1 Critical Trip Active *)
    bOutAnyWarningHLAlarm        : BOOL := FALSE;      (* Priority 2/3 Process Warning Active *)
    iOutHighestAlarmPriority     : INT := 0;           (* 0=None, 1=Emergency, 2=High, 3=Medium, 4=Diag *)
    rOutSPC_SeamThickMean_um     : REAL := 1120.0;     (* 50-can rolling mean seam thickness [um] *)
    rOutSPC_SeamThickStd_um      : REAL := 0.0;        (* 50-can rolling std dev [um] *)
    rOutSPC_SeamThickCpk         : REAL := 2.0;        (* 50-can rolling process capability index Cpk *)
    rOutSPC_OverlapCpk           : REAL := 2.0;        (* 50-can rolling seam overlap Cpk *)
    rOutSPC_Op2ForceCpk          : REAL := 2.0;        (* 50-can rolling 2nd-op force Cpk *)
    udiOutTotalCansSeamed        : UDINT := 0;         (* Cumulative seamed cans counter [cans] *)
    udiOutTotalCansRejected      : UDINT := 0;         (* Cumulative bad-seam rejected cans [cans] *)

    (* --- 32-Bit Bit-Packed Industrial Telemetry & Diagnostic Registers --- *)
    dwOutStatusWord0             : DWORD := 16#00000000; (* Bit-packed PackML, Sync & Actuator Status *)
    dwOutStatusWord1             : DWORD := 16#00000000; (* Bit-packed TMR 2oo3 Triad Health Status *)
    dwOutStatusWord2             : DWORD := 16#00000000; (* Bit-packed 12-Head Mechanical Readiness *)
    dwOutStatusWord3             : DWORD := 16#00000000; (* Bit-packed MPC & State Observer Diagnostics *)
    dwOutAlarmWord0              : DWORD := 16#00000000; (* Bit-packed Global Process ISA-18.2 Alarms *)
    dwOutAlarmWord1              : DWORD := 16#00000000; (* Bit-packed 12-Head Individual Seam Alarms *)
    dwOutSafetyWord0             : DWORD := 16#00000000; (* Bit-packed Cat 4 PL e SIF & Guard Status *)
    dwOutDiagSPCWord0            : DWORD := 16#00000000; (* Bit-packed SPC Western Electric & Cpk Flags *)
END_VAR

VAR
    (* === 1. 8x8 DISCRETE STATE-SPACE MATRICES & LUENBERGER OBSERVER === *)
    (* x = [w_turret[rad/s], phi_sync[deg], d_op1[um], p_op2[MPa], P_gas[bar], O2[%], F_lift[N], T_th[degC]] *)
    (* u = [Tau_drv[Nm], Trim_roll[um], Cmd_gas[%], Trim_lift[bar]] *)
    (* y = [w_turret[rad/s], phi_sync[deg], F_op1_avg[kN], F_op2_avg[kN], P_gas[bar], O2[%]] *)
    A_mat                        : ARRAY[1..8, 1..8] OF REAL;
    B_mat                        : ARRAY[1..8, 1..4] OF REAL;
    C_mat                        : ARRAY[1..6, 1..8] OF REAL;
    D_mat                        : ARRAY[1..6, 1..4] OF REAL;
    L_obs                        : ARRAY[1..8, 1..6] OF REAL;
    x_state                      : ARRAY[1..8] OF REAL;
    x_pred                       : ARRAY[1..8] OF REAL;
    x_ref_ss                     : ARRAY[1..8] OF REAL;
    u_curr                       : ARRAY[1..4] OF REAL;
    u_prev                       : ARRAY[1..4] OF REAL;
    y_hat                        : ARRAY[1..6] OF REAL;
    y_meas                       : ARRAY[1..6] OF REAL;
    e_innov                      : ARRAY[1..6] OF REAL;
    rObsResidualNorm             : REAL := 0.0;        (* L2 norm of observer innovation vector *)
    bObsInitialized              : BOOL := FALSE;      (* State-space matrices loaded flag *)

    (* === 2. UNROLLED RECEDING-HORIZON MPC (N = 8) MATRICES & TRAJECTORIES === *)
    Q_mpc                        : ARRAY[1..8, 1..8] OF REAL;
    R_mpc                        : ARRAY[1..4, 1..4] OF REAL;
    P_term                       : ARRAY[1..8, 1..8] OF REAL;
    x_horizon                    : ARRAY[0..8, 1..8] OF REAL;
    x_ref_hor                    : ARRAY[0..8, 1..8] OF REAL;
    u_seq                        : ARRAY[0..7, 1..4] OF REAL;
    u_ref_hor                    : ARRAY[0..7, 1..4] OF REAL;
    lambda_adj                   : ARRAY[0..8, 1..8] OF REAL;
    grad_u                       : ARRAY[0..7, 1..4] OF REAL;
    u_min_lim                    : ARRAY[1..4] OF REAL;
    u_max_lim                    : ARRAY[1..4] OF REAL;
    du_slew_lim                  : ARRAY[1..4] OF REAL;
    rMPC_StepSize                : REAL := 0.018;      (* Projected Gradient Descent alpha step *)
    rMPC_CostTotal               : REAL := 0.0;        (* Evaluated N=8 quadratic objective J *)
    rMPC_GradNorm                : REAL := 0.0;        (* Convergence gradient L2 norm *)

    (* === 3. 12-HEAD HIGH-FREQUENCY PIEZO FORCE & SEAM GEOMETRY OBSERVERS (<1 ms) === *)
    rH01_Op1Filt_kN            : REAL := 0.0;        (* Head 01 1st-Op filtered force [kN] *)
    rH01_Op2Filt_kN            : REAL := 0.0;        (* Head 01 2nd-Op filtered force [kN] *)
    rH01_Op1PeakHold_kN        : REAL := 0.0;        (* Head 01 cycle peak 1st-Op force [kN] *)
    rH01_Op2PeakHold_kN        : REAL := 0.0;        (* Head 01 cycle peak 2nd-Op force [kN] *)
    rH01_AxialFilt_kN          : REAL := 0.0;        (* Head 01 axial chuck load filtered [kN] *)
    rH01_EstSeamThick_um       : REAL := 1120.0;     (* Head 01 estimated seam thickness [um] *)
    rH01_EstBodyHook_um        : REAL := 1650.0;     (* Head 01 estimated body hook [um] *)
    rH01_EstCoverHook_um       : REAL := 1680.0;     (* Head 01 estimated cover hook [um] *)
    rH01_EstOverlap_um         : REAL := 1180.0;     (* Head 01 estimated seam overlap [um] *)
    rH01_EstFreeSpace_pct      : REAL := 18.5;       (* Head 01 estimated seam free space [%] *)
    rH01_WrinkleIndex          : REAL := 0.0;        (* Head 01 cover hook wrinkle risk [0..10] *)
    rH01_ThermalDrift_um       : REAL := 0.0;        (* Head 01 spindle thermal growth est [um] *)
    rH01_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 01 instantaneous cam angle [deg] *)
    bH01_InOp1Zone             : BOOL := FALSE;      (* Head 01 active in 1st-Op zone (15..145 deg) *)
    bH01_InOp2Zone             : BOOL := FALSE;      (* Head 01 active in 2nd-Op zone (155..290 deg) *)
    bH01_CycleCaptured         : BOOL := FALSE;      (* Head 01 seam cycle complete trigger *)
    rH01_IntegTrim_um          : REAL := 0.0;        (* Head 01 slow PI trim integrator [um] *)
    rH02_Op1Filt_kN            : REAL := 0.0;        (* Head 02 1st-Op filtered force [kN] *)
    rH02_Op2Filt_kN            : REAL := 0.0;        (* Head 02 2nd-Op filtered force [kN] *)
    rH02_Op1PeakHold_kN        : REAL := 0.0;        (* Head 02 cycle peak 1st-Op force [kN] *)
    rH02_Op2PeakHold_kN        : REAL := 0.0;        (* Head 02 cycle peak 2nd-Op force [kN] *)
    rH02_AxialFilt_kN          : REAL := 0.0;        (* Head 02 axial chuck load filtered [kN] *)
    rH02_EstSeamThick_um       : REAL := 1120.0;     (* Head 02 estimated seam thickness [um] *)
    rH02_EstBodyHook_um        : REAL := 1650.0;     (* Head 02 estimated body hook [um] *)
    rH02_EstCoverHook_um       : REAL := 1680.0;     (* Head 02 estimated cover hook [um] *)
    rH02_EstOverlap_um         : REAL := 1180.0;     (* Head 02 estimated seam overlap [um] *)
    rH02_EstFreeSpace_pct      : REAL := 18.5;       (* Head 02 estimated seam free space [%] *)
    rH02_WrinkleIndex          : REAL := 0.0;        (* Head 02 cover hook wrinkle risk [0..10] *)
    rH02_ThermalDrift_um       : REAL := 0.0;        (* Head 02 spindle thermal growth est [um] *)
    rH02_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 02 instantaneous cam angle [deg] *)
    bH02_InOp1Zone             : BOOL := FALSE;      (* Head 02 active in 1st-Op zone (15..145 deg) *)
    bH02_InOp2Zone             : BOOL := FALSE;      (* Head 02 active in 2nd-Op zone (155..290 deg) *)
    bH02_CycleCaptured         : BOOL := FALSE;      (* Head 02 seam cycle complete trigger *)
    rH02_IntegTrim_um          : REAL := 0.0;        (* Head 02 slow PI trim integrator [um] *)
    rH03_Op1Filt_kN            : REAL := 0.0;        (* Head 03 1st-Op filtered force [kN] *)
    rH03_Op2Filt_kN            : REAL := 0.0;        (* Head 03 2nd-Op filtered force [kN] *)
    rH03_Op1PeakHold_kN        : REAL := 0.0;        (* Head 03 cycle peak 1st-Op force [kN] *)
    rH03_Op2PeakHold_kN        : REAL := 0.0;        (* Head 03 cycle peak 2nd-Op force [kN] *)
    rH03_AxialFilt_kN          : REAL := 0.0;        (* Head 03 axial chuck load filtered [kN] *)
    rH03_EstSeamThick_um       : REAL := 1120.0;     (* Head 03 estimated seam thickness [um] *)
    rH03_EstBodyHook_um        : REAL := 1650.0;     (* Head 03 estimated body hook [um] *)
    rH03_EstCoverHook_um       : REAL := 1680.0;     (* Head 03 estimated cover hook [um] *)
    rH03_EstOverlap_um         : REAL := 1180.0;     (* Head 03 estimated seam overlap [um] *)
    rH03_EstFreeSpace_pct      : REAL := 18.5;       (* Head 03 estimated seam free space [%] *)
    rH03_WrinkleIndex          : REAL := 0.0;        (* Head 03 cover hook wrinkle risk [0..10] *)
    rH03_ThermalDrift_um       : REAL := 0.0;        (* Head 03 spindle thermal growth est [um] *)
    rH03_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 03 instantaneous cam angle [deg] *)
    bH03_InOp1Zone             : BOOL := FALSE;      (* Head 03 active in 1st-Op zone (15..145 deg) *)
    bH03_InOp2Zone             : BOOL := FALSE;      (* Head 03 active in 2nd-Op zone (155..290 deg) *)
    bH03_CycleCaptured         : BOOL := FALSE;      (* Head 03 seam cycle complete trigger *)
    rH03_IntegTrim_um          : REAL := 0.0;        (* Head 03 slow PI trim integrator [um] *)
    rH04_Op1Filt_kN            : REAL := 0.0;        (* Head 04 1st-Op filtered force [kN] *)
    rH04_Op2Filt_kN            : REAL := 0.0;        (* Head 04 2nd-Op filtered force [kN] *)
    rH04_Op1PeakHold_kN        : REAL := 0.0;        (* Head 04 cycle peak 1st-Op force [kN] *)
    rH04_Op2PeakHold_kN        : REAL := 0.0;        (* Head 04 cycle peak 2nd-Op force [kN] *)
    rH04_AxialFilt_kN          : REAL := 0.0;        (* Head 04 axial chuck load filtered [kN] *)
    rH04_EstSeamThick_um       : REAL := 1120.0;     (* Head 04 estimated seam thickness [um] *)
    rH04_EstBodyHook_um        : REAL := 1650.0;     (* Head 04 estimated body hook [um] *)
    rH04_EstCoverHook_um       : REAL := 1680.0;     (* Head 04 estimated cover hook [um] *)
    rH04_EstOverlap_um         : REAL := 1180.0;     (* Head 04 estimated seam overlap [um] *)
    rH04_EstFreeSpace_pct      : REAL := 18.5;       (* Head 04 estimated seam free space [%] *)
    rH04_WrinkleIndex          : REAL := 0.0;        (* Head 04 cover hook wrinkle risk [0..10] *)
    rH04_ThermalDrift_um       : REAL := 0.0;        (* Head 04 spindle thermal growth est [um] *)
    rH04_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 04 instantaneous cam angle [deg] *)
    bH04_InOp1Zone             : BOOL := FALSE;      (* Head 04 active in 1st-Op zone (15..145 deg) *)
    bH04_InOp2Zone             : BOOL := FALSE;      (* Head 04 active in 2nd-Op zone (155..290 deg) *)
    bH04_CycleCaptured         : BOOL := FALSE;      (* Head 04 seam cycle complete trigger *)
    rH04_IntegTrim_um          : REAL := 0.0;        (* Head 04 slow PI trim integrator [um] *)
    rH05_Op1Filt_kN            : REAL := 0.0;        (* Head 05 1st-Op filtered force [kN] *)
    rH05_Op2Filt_kN            : REAL := 0.0;        (* Head 05 2nd-Op filtered force [kN] *)
    rH05_Op1PeakHold_kN        : REAL := 0.0;        (* Head 05 cycle peak 1st-Op force [kN] *)
    rH05_Op2PeakHold_kN        : REAL := 0.0;        (* Head 05 cycle peak 2nd-Op force [kN] *)
    rH05_AxialFilt_kN          : REAL := 0.0;        (* Head 05 axial chuck load filtered [kN] *)
    rH05_EstSeamThick_um       : REAL := 1120.0;     (* Head 05 estimated seam thickness [um] *)
    rH05_EstBodyHook_um        : REAL := 1650.0;     (* Head 05 estimated body hook [um] *)
    rH05_EstCoverHook_um       : REAL := 1680.0;     (* Head 05 estimated cover hook [um] *)
    rH05_EstOverlap_um         : REAL := 1180.0;     (* Head 05 estimated seam overlap [um] *)
    rH05_EstFreeSpace_pct      : REAL := 18.5;       (* Head 05 estimated seam free space [%] *)
    rH05_WrinkleIndex          : REAL := 0.0;        (* Head 05 cover hook wrinkle risk [0..10] *)
    rH05_ThermalDrift_um       : REAL := 0.0;        (* Head 05 spindle thermal growth est [um] *)
    rH05_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 05 instantaneous cam angle [deg] *)
    bH05_InOp1Zone             : BOOL := FALSE;      (* Head 05 active in 1st-Op zone (15..145 deg) *)
    bH05_InOp2Zone             : BOOL := FALSE;      (* Head 05 active in 2nd-Op zone (155..290 deg) *)
    bH05_CycleCaptured         : BOOL := FALSE;      (* Head 05 seam cycle complete trigger *)
    rH05_IntegTrim_um          : REAL := 0.0;        (* Head 05 slow PI trim integrator [um] *)
    rH06_Op1Filt_kN            : REAL := 0.0;        (* Head 06 1st-Op filtered force [kN] *)
    rH06_Op2Filt_kN            : REAL := 0.0;        (* Head 06 2nd-Op filtered force [kN] *)
    rH06_Op1PeakHold_kN        : REAL := 0.0;        (* Head 06 cycle peak 1st-Op force [kN] *)
    rH06_Op2PeakHold_kN        : REAL := 0.0;        (* Head 06 cycle peak 2nd-Op force [kN] *)
    rH06_AxialFilt_kN          : REAL := 0.0;        (* Head 06 axial chuck load filtered [kN] *)
    rH06_EstSeamThick_um       : REAL := 1120.0;     (* Head 06 estimated seam thickness [um] *)
    rH06_EstBodyHook_um        : REAL := 1650.0;     (* Head 06 estimated body hook [um] *)
    rH06_EstCoverHook_um       : REAL := 1680.0;     (* Head 06 estimated cover hook [um] *)
    rH06_EstOverlap_um         : REAL := 1180.0;     (* Head 06 estimated seam overlap [um] *)
    rH06_EstFreeSpace_pct      : REAL := 18.5;       (* Head 06 estimated seam free space [%] *)
    rH06_WrinkleIndex          : REAL := 0.0;        (* Head 06 cover hook wrinkle risk [0..10] *)
    rH06_ThermalDrift_um       : REAL := 0.0;        (* Head 06 spindle thermal growth est [um] *)
    rH06_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 06 instantaneous cam angle [deg] *)
    bH06_InOp1Zone             : BOOL := FALSE;      (* Head 06 active in 1st-Op zone (15..145 deg) *)
    bH06_InOp2Zone             : BOOL := FALSE;      (* Head 06 active in 2nd-Op zone (155..290 deg) *)
    bH06_CycleCaptured         : BOOL := FALSE;      (* Head 06 seam cycle complete trigger *)
    rH06_IntegTrim_um          : REAL := 0.0;        (* Head 06 slow PI trim integrator [um] *)
    rH07_Op1Filt_kN            : REAL := 0.0;        (* Head 07 1st-Op filtered force [kN] *)
    rH07_Op2Filt_kN            : REAL := 0.0;        (* Head 07 2nd-Op filtered force [kN] *)
    rH07_Op1PeakHold_kN        : REAL := 0.0;        (* Head 07 cycle peak 1st-Op force [kN] *)
    rH07_Op2PeakHold_kN        : REAL := 0.0;        (* Head 07 cycle peak 2nd-Op force [kN] *)
    rH07_AxialFilt_kN          : REAL := 0.0;        (* Head 07 axial chuck load filtered [kN] *)
    rH07_EstSeamThick_um       : REAL := 1120.0;     (* Head 07 estimated seam thickness [um] *)
    rH07_EstBodyHook_um        : REAL := 1650.0;     (* Head 07 estimated body hook [um] *)
    rH07_EstCoverHook_um       : REAL := 1680.0;     (* Head 07 estimated cover hook [um] *)
    rH07_EstOverlap_um         : REAL := 1180.0;     (* Head 07 estimated seam overlap [um] *)
    rH07_EstFreeSpace_pct      : REAL := 18.5;       (* Head 07 estimated seam free space [%] *)
    rH07_WrinkleIndex          : REAL := 0.0;        (* Head 07 cover hook wrinkle risk [0..10] *)
    rH07_ThermalDrift_um       : REAL := 0.0;        (* Head 07 spindle thermal growth est [um] *)
    rH07_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 07 instantaneous cam angle [deg] *)
    bH07_InOp1Zone             : BOOL := FALSE;      (* Head 07 active in 1st-Op zone (15..145 deg) *)
    bH07_InOp2Zone             : BOOL := FALSE;      (* Head 07 active in 2nd-Op zone (155..290 deg) *)
    bH07_CycleCaptured         : BOOL := FALSE;      (* Head 07 seam cycle complete trigger *)
    rH07_IntegTrim_um          : REAL := 0.0;        (* Head 07 slow PI trim integrator [um] *)
    rH08_Op1Filt_kN            : REAL := 0.0;        (* Head 08 1st-Op filtered force [kN] *)
    rH08_Op2Filt_kN            : REAL := 0.0;        (* Head 08 2nd-Op filtered force [kN] *)
    rH08_Op1PeakHold_kN        : REAL := 0.0;        (* Head 08 cycle peak 1st-Op force [kN] *)
    rH08_Op2PeakHold_kN        : REAL := 0.0;        (* Head 08 cycle peak 2nd-Op force [kN] *)
    rH08_AxialFilt_kN          : REAL := 0.0;        (* Head 08 axial chuck load filtered [kN] *)
    rH08_EstSeamThick_um       : REAL := 1120.0;     (* Head 08 estimated seam thickness [um] *)
    rH08_EstBodyHook_um        : REAL := 1650.0;     (* Head 08 estimated body hook [um] *)
    rH08_EstCoverHook_um       : REAL := 1680.0;     (* Head 08 estimated cover hook [um] *)
    rH08_EstOverlap_um         : REAL := 1180.0;     (* Head 08 estimated seam overlap [um] *)
    rH08_EstFreeSpace_pct      : REAL := 18.5;       (* Head 08 estimated seam free space [%] *)
    rH08_WrinkleIndex          : REAL := 0.0;        (* Head 08 cover hook wrinkle risk [0..10] *)
    rH08_ThermalDrift_um       : REAL := 0.0;        (* Head 08 spindle thermal growth est [um] *)
    rH08_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 08 instantaneous cam angle [deg] *)
    bH08_InOp1Zone             : BOOL := FALSE;      (* Head 08 active in 1st-Op zone (15..145 deg) *)
    bH08_InOp2Zone             : BOOL := FALSE;      (* Head 08 active in 2nd-Op zone (155..290 deg) *)
    bH08_CycleCaptured         : BOOL := FALSE;      (* Head 08 seam cycle complete trigger *)
    rH08_IntegTrim_um          : REAL := 0.0;        (* Head 08 slow PI trim integrator [um] *)
    rH09_Op1Filt_kN            : REAL := 0.0;        (* Head 09 1st-Op filtered force [kN] *)
    rH09_Op2Filt_kN            : REAL := 0.0;        (* Head 09 2nd-Op filtered force [kN] *)
    rH09_Op1PeakHold_kN        : REAL := 0.0;        (* Head 09 cycle peak 1st-Op force [kN] *)
    rH09_Op2PeakHold_kN        : REAL := 0.0;        (* Head 09 cycle peak 2nd-Op force [kN] *)
    rH09_AxialFilt_kN          : REAL := 0.0;        (* Head 09 axial chuck load filtered [kN] *)
    rH09_EstSeamThick_um       : REAL := 1120.0;     (* Head 09 estimated seam thickness [um] *)
    rH09_EstBodyHook_um        : REAL := 1650.0;     (* Head 09 estimated body hook [um] *)
    rH09_EstCoverHook_um       : REAL := 1680.0;     (* Head 09 estimated cover hook [um] *)
    rH09_EstOverlap_um         : REAL := 1180.0;     (* Head 09 estimated seam overlap [um] *)
    rH09_EstFreeSpace_pct      : REAL := 18.5;       (* Head 09 estimated seam free space [%] *)
    rH09_WrinkleIndex          : REAL := 0.0;        (* Head 09 cover hook wrinkle risk [0..10] *)
    rH09_ThermalDrift_um       : REAL := 0.0;        (* Head 09 spindle thermal growth est [um] *)
    rH09_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 09 instantaneous cam angle [deg] *)
    bH09_InOp1Zone             : BOOL := FALSE;      (* Head 09 active in 1st-Op zone (15..145 deg) *)
    bH09_InOp2Zone             : BOOL := FALSE;      (* Head 09 active in 2nd-Op zone (155..290 deg) *)
    bH09_CycleCaptured         : BOOL := FALSE;      (* Head 09 seam cycle complete trigger *)
    rH09_IntegTrim_um          : REAL := 0.0;        (* Head 09 slow PI trim integrator [um] *)
    rH10_Op1Filt_kN            : REAL := 0.0;        (* Head 10 1st-Op filtered force [kN] *)
    rH10_Op2Filt_kN            : REAL := 0.0;        (* Head 10 2nd-Op filtered force [kN] *)
    rH10_Op1PeakHold_kN        : REAL := 0.0;        (* Head 10 cycle peak 1st-Op force [kN] *)
    rH10_Op2PeakHold_kN        : REAL := 0.0;        (* Head 10 cycle peak 2nd-Op force [kN] *)
    rH10_AxialFilt_kN          : REAL := 0.0;        (* Head 10 axial chuck load filtered [kN] *)
    rH10_EstSeamThick_um       : REAL := 1120.0;     (* Head 10 estimated seam thickness [um] *)
    rH10_EstBodyHook_um        : REAL := 1650.0;     (* Head 10 estimated body hook [um] *)
    rH10_EstCoverHook_um       : REAL := 1680.0;     (* Head 10 estimated cover hook [um] *)
    rH10_EstOverlap_um         : REAL := 1180.0;     (* Head 10 estimated seam overlap [um] *)
    rH10_EstFreeSpace_pct      : REAL := 18.5;       (* Head 10 estimated seam free space [%] *)
    rH10_WrinkleIndex          : REAL := 0.0;        (* Head 10 cover hook wrinkle risk [0..10] *)
    rH10_ThermalDrift_um       : REAL := 0.0;        (* Head 10 spindle thermal growth est [um] *)
    rH10_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 10 instantaneous cam angle [deg] *)
    bH10_InOp1Zone             : BOOL := FALSE;      (* Head 10 active in 1st-Op zone (15..145 deg) *)
    bH10_InOp2Zone             : BOOL := FALSE;      (* Head 10 active in 2nd-Op zone (155..290 deg) *)
    bH10_CycleCaptured         : BOOL := FALSE;      (* Head 10 seam cycle complete trigger *)
    rH10_IntegTrim_um          : REAL := 0.0;        (* Head 10 slow PI trim integrator [um] *)
    rH11_Op1Filt_kN            : REAL := 0.0;        (* Head 11 1st-Op filtered force [kN] *)
    rH11_Op2Filt_kN            : REAL := 0.0;        (* Head 11 2nd-Op filtered force [kN] *)
    rH11_Op1PeakHold_kN        : REAL := 0.0;        (* Head 11 cycle peak 1st-Op force [kN] *)
    rH11_Op2PeakHold_kN        : REAL := 0.0;        (* Head 11 cycle peak 2nd-Op force [kN] *)
    rH11_AxialFilt_kN          : REAL := 0.0;        (* Head 11 axial chuck load filtered [kN] *)
    rH11_EstSeamThick_um       : REAL := 1120.0;     (* Head 11 estimated seam thickness [um] *)
    rH11_EstBodyHook_um        : REAL := 1650.0;     (* Head 11 estimated body hook [um] *)
    rH11_EstCoverHook_um       : REAL := 1680.0;     (* Head 11 estimated cover hook [um] *)
    rH11_EstOverlap_um         : REAL := 1180.0;     (* Head 11 estimated seam overlap [um] *)
    rH11_EstFreeSpace_pct      : REAL := 18.5;       (* Head 11 estimated seam free space [%] *)
    rH11_WrinkleIndex          : REAL := 0.0;        (* Head 11 cover hook wrinkle risk [0..10] *)
    rH11_ThermalDrift_um       : REAL := 0.0;        (* Head 11 spindle thermal growth est [um] *)
    rH11_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 11 instantaneous cam angle [deg] *)
    bH11_InOp1Zone             : BOOL := FALSE;      (* Head 11 active in 1st-Op zone (15..145 deg) *)
    bH11_InOp2Zone             : BOOL := FALSE;      (* Head 11 active in 2nd-Op zone (155..290 deg) *)
    bH11_CycleCaptured         : BOOL := FALSE;      (* Head 11 seam cycle complete trigger *)
    rH11_IntegTrim_um          : REAL := 0.0;        (* Head 11 slow PI trim integrator [um] *)
    rH12_Op1Filt_kN            : REAL := 0.0;        (* Head 12 1st-Op filtered force [kN] *)
    rH12_Op2Filt_kN            : REAL := 0.0;        (* Head 12 2nd-Op filtered force [kN] *)
    rH12_Op1PeakHold_kN        : REAL := 0.0;        (* Head 12 cycle peak 1st-Op force [kN] *)
    rH12_Op2PeakHold_kN        : REAL := 0.0;        (* Head 12 cycle peak 2nd-Op force [kN] *)
    rH12_AxialFilt_kN          : REAL := 0.0;        (* Head 12 axial chuck load filtered [kN] *)
    rH12_EstSeamThick_um       : REAL := 1120.0;     (* Head 12 estimated seam thickness [um] *)
    rH12_EstBodyHook_um        : REAL := 1650.0;     (* Head 12 estimated body hook [um] *)
    rH12_EstCoverHook_um       : REAL := 1680.0;     (* Head 12 estimated cover hook [um] *)
    rH12_EstOverlap_um         : REAL := 1180.0;     (* Head 12 estimated seam overlap [um] *)
    rH12_EstFreeSpace_pct      : REAL := 18.5;       (* Head 12 estimated seam free space [%] *)
    rH12_WrinkleIndex          : REAL := 0.0;        (* Head 12 cover hook wrinkle risk [0..10] *)
    rH12_ThermalDrift_um       : REAL := 0.0;        (* Head 12 spindle thermal growth est [um] *)
    rH12_CamPhaseLocal_deg     : REAL := 0.0;        (* Head 12 instantaneous cam angle [deg] *)
    bH12_InOp1Zone             : BOOL := FALSE;      (* Head 12 active in 1st-Op zone (15..145 deg) *)
    bH12_InOp2Zone             : BOOL := FALSE;      (* Head 12 active in 2nd-Op zone (155..290 deg) *)
    bH12_CycleCaptured         : BOOL := FALSE;      (* Head 12 seam cycle complete trigger *)
    rH12_IntegTrim_um          : REAL := 0.0;        (* Head 12 slow PI trim integrator [um] *)

    (* === 4. TMR 2oo3 VOTING STRUCTURES (6 CRITICAL SENSOR TRIADS) === *)
    rTMR_TurretSpd_Voted           : REAL := 0.0;        (* 2oo3 voted value [rpm] *)
    rTMR_TurretSpd_Prev            : REAL := 0.0;        (* Previous scan voted value for bumpless hold [rpm] *)
    rTMR_TurretSpd_Tol             : REAL := 0.0;        (* Max channel discrepancy band [rpm] *)
    rTMR_TurretSpd_TimerAB_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChB [ms] *)
    rTMR_TurretSpd_TimerBC_ms      : REAL := 0.0;        (* Discrepancy timer ChB-ChC [ms] *)
    rTMR_TurretSpd_TimerAC_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChC [ms] *)
    bTMR_TurretSpd_FltA            : BOOL := FALSE;      (* Latched fault ChA *)
    bTMR_TurretSpd_FltB            : BOOL := FALSE;      (* Latched fault ChB *)
    bTMR_TurretSpd_FltC            : BOOL := FALSE;      (* Latched fault ChC *)
    iTMR_TurretSpd_Mode            : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Last, 0=Hold/Safe *)
    bTMR_TurretSpd_Degraded        : BOOL := FALSE;      (* Triad running degraded (<3 channels) *)
    bTMR_TurretSpd_AllLost         : BOOL := FALSE;      (* Total triad loss alarm *)
    rTMR_FillerPhs_Voted           : REAL := 0.0;        (* 2oo3 voted value [deg] *)
    rTMR_FillerPhs_Prev            : REAL := 0.0;        (* Previous scan voted value for bumpless hold [deg] *)
    rTMR_FillerPhs_Tol             : REAL := 0.0;        (* Max channel discrepancy band [deg] *)
    rTMR_FillerPhs_TimerAB_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChB [ms] *)
    rTMR_FillerPhs_TimerBC_ms      : REAL := 0.0;        (* Discrepancy timer ChB-ChC [ms] *)
    rTMR_FillerPhs_TimerAC_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChC [ms] *)
    bTMR_FillerPhs_FltA            : BOOL := FALSE;      (* Latched fault ChA *)
    bTMR_FillerPhs_FltB            : BOOL := FALSE;      (* Latched fault ChB *)
    bTMR_FillerPhs_FltC            : BOOL := FALSE;      (* Latched fault ChC *)
    iTMR_FillerPhs_Mode            : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Last, 0=Hold/Safe *)
    bTMR_FillerPhs_Degraded        : BOOL := FALSE;      (* Triad running degraded (<3 channels) *)
    bTMR_FillerPhs_AllLost         : BOOL := FALSE;      (* Total triad loss alarm *)
    rTMR_ChuckAx_Voted           : REAL := 0.0;        (* 2oo3 voted value [kN] *)
    rTMR_ChuckAx_Prev            : REAL := 0.0;        (* Previous scan voted value for bumpless hold [kN] *)
    rTMR_ChuckAx_Tol             : REAL := 0.0;        (* Max channel discrepancy band [kN] *)
    rTMR_ChuckAx_TimerAB_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChB [ms] *)
    rTMR_ChuckAx_TimerBC_ms      : REAL := 0.0;        (* Discrepancy timer ChB-ChC [ms] *)
    rTMR_ChuckAx_TimerAC_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChC [ms] *)
    bTMR_ChuckAx_FltA            : BOOL := FALSE;      (* Latched fault ChA *)
    bTMR_ChuckAx_FltB            : BOOL := FALSE;      (* Latched fault ChB *)
    bTMR_ChuckAx_FltC            : BOOL := FALSE;      (* Latched fault ChC *)
    iTMR_ChuckAx_Mode            : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Last, 0=Hold/Safe *)
    bTMR_ChuckAx_Degraded        : BOOL := FALSE;      (* Triad running degraded (<3 channels) *)
    bTMR_ChuckAx_AllLost         : BOOL := FALSE;      (* Total triad loss alarm *)
    rTMR_GasPress_Voted           : REAL := 0.0;        (* 2oo3 voted value [bar] *)
    rTMR_GasPress_Prev            : REAL := 0.0;        (* Previous scan voted value for bumpless hold [bar] *)
    rTMR_GasPress_Tol             : REAL := 0.0;        (* Max channel discrepancy band [bar] *)
    rTMR_GasPress_TimerAB_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChB [ms] *)
    rTMR_GasPress_TimerBC_ms      : REAL := 0.0;        (* Discrepancy timer ChB-ChC [ms] *)
    rTMR_GasPress_TimerAC_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChC [ms] *)
    bTMR_GasPress_FltA            : BOOL := FALSE;      (* Latched fault ChA *)
    bTMR_GasPress_FltB            : BOOL := FALSE;      (* Latched fault ChB *)
    bTMR_GasPress_FltC            : BOOL := FALSE;      (* Latched fault ChC *)
    iTMR_GasPress_Mode            : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Last, 0=Hold/Safe *)
    bTMR_GasPress_Degraded        : BOOL := FALSE;      (* Triad running degraded (<3 channels) *)
    bTMR_GasPress_AllLost         : BOOL := FALSE;      (* Total triad loss alarm *)
    rTMR_LiftFrc_Voted           : REAL := 0.0;        (* 2oo3 voted value [N] *)
    rTMR_LiftFrc_Prev            : REAL := 0.0;        (* Previous scan voted value for bumpless hold [N] *)
    rTMR_LiftFrc_Tol             : REAL := 0.0;        (* Max channel discrepancy band [N] *)
    rTMR_LiftFrc_TimerAB_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChB [ms] *)
    rTMR_LiftFrc_TimerBC_ms      : REAL := 0.0;        (* Discrepancy timer ChB-ChC [ms] *)
    rTMR_LiftFrc_TimerAC_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChC [ms] *)
    bTMR_LiftFrc_FltA            : BOOL := FALSE;      (* Latched fault ChA *)
    bTMR_LiftFrc_FltB            : BOOL := FALSE;      (* Latched fault ChB *)
    bTMR_LiftFrc_FltC            : BOOL := FALSE;      (* Latched fault ChC *)
    iTMR_LiftFrc_Mode            : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Last, 0=Hold/Safe *)
    bTMR_LiftFrc_Degraded        : BOOL := FALSE;      (* Triad running degraded (<3 channels) *)
    bTMR_LiftFrc_AllLost         : BOOL := FALSE;      (* Total triad loss alarm *)
    rTMR_OilTemp_Voted           : REAL := 0.0;        (* 2oo3 voted value [degC] *)
    rTMR_OilTemp_Prev            : REAL := 0.0;        (* Previous scan voted value for bumpless hold [degC] *)
    rTMR_OilTemp_Tol             : REAL := 0.0;        (* Max channel discrepancy band [degC] *)
    rTMR_OilTemp_TimerAB_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChB [ms] *)
    rTMR_OilTemp_TimerBC_ms      : REAL := 0.0;        (* Discrepancy timer ChB-ChC [ms] *)
    rTMR_OilTemp_TimerAC_ms      : REAL := 0.0;        (* Discrepancy timer ChA-ChC [ms] *)
    bTMR_OilTemp_FltA            : BOOL := FALSE;      (* Latched fault ChA *)
    bTMR_OilTemp_FltB            : BOOL := FALSE;      (* Latched fault ChB *)
    bTMR_OilTemp_FltC            : BOOL := FALSE;      (* Latched fault ChC *)
    iTMR_OilTemp_Mode            : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=1oo1 Last, 0=Hold/Safe *)
    bTMR_OilTemp_Degraded        : BOOL := FALSE;      (* Triad running degraded (<3 channels) *)
    bTMR_OilTemp_AllLost         : BOOL := FALSE;      (* Total triad loss alarm *)

    (* === 5. 17-STATE PACKML FINITE STATE MACHINE VARIABLES === *)
    ePackMLState                 : INT := 2;           (* 1=Undefined/Clearing..17: 2=Stopped,3=Resetting,4=Idle,5=Starting,6=Execute... *)
    ePackMLPrevState             : INT := 2;           (* Previous PackML state for entry actions *)
    ePackMLMode                  : INT := 1;           (* Active mode 1..5 *)
    rStateDwellTimer_ms          : REAL := 0.0;        (* Current state elapsed dwell time [ms] *)
    rPurgeTimer_ms               : REAL := 0.0;        (* Under-cover CO2/Steam-Vac pre-purge timer [ms] *)
    rSyncLockTimer_ms            : REAL := 0.0;        (* Electronic cam lock stability timer [ms] *)
    rTailOutTimer_ms             : REAL := 0.0;        (* Empty turret tail-out clearing timer [ms] *)
    rCIPCycleTimer_ms            : REAL := 0.0;        (* CIP/SIP hot caustic sanitation timer [ms] *)
    iCIPSubStep                  : INT := 0;           (* CIP sub-step: 0=Idle,1=PreRinse,2=Caustic,3=Acid,4=FinalRinse,5=Dry *)
    rRampSpeedTarget_rpm         : REAL := 0.0;        (* S-curve ramped turret speed setpoint [rpm] *)
    rRampSpeedRate_rpm_s         : REAL := 45.0;       (* Maximum turret angular accel/decel [rpm/s] *)
    bPermissiveStartOK           : BOOL := FALSE;      (* All pre-start mechanical/utility permissives met *)
    bFillerCamSyncError          : BOOL := FALSE;      (* Sync phase deviation exceeds 1.5 deg *)
    rPrevTurretAngle_deg         : REAL := 0.0;        (* Wrap-around detector for revolution counting *)
    udiRevolutionCount           : UDINT := 0;         (* Total turret revolutions *)

    (* === 6. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRICES === *)
    bAlm_TurretSpd_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_TurretSpd_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_TurretSpd_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_TurretSpd_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_TurretSpd_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_TurretSpd_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_TurretSpd_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_TurretSpd_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_TurretSpd_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_TurretSpd_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_SyncErr_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_SyncErr_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_SyncErr_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_SyncErr_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_SyncErr_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_SyncErr_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_SyncErr_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_SyncErr_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_SyncErr_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_SyncErr_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_ChuckAx_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_ChuckAx_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_ChuckAx_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_ChuckAx_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_ChuckAx_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_ChuckAx_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_ChuckAx_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_ChuckAx_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_ChuckAx_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_ChuckAx_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_GasPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_GasPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_GasPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_GasPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_GasPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_GasPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_GasPress_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_GasPress_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_GasPress_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_GasPress_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_SteamTemp_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_SteamTemp_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_SteamTemp_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_SteamTemp_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_SteamTemp_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_SteamTemp_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_SteamTemp_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_SteamTemp_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_SteamTemp_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_SteamTemp_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_HeadO2_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_HeadO2_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_HeadO2_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_HeadO2_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_HeadO2_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_HeadO2_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_HeadO2_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_HeadO2_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_HeadO2_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_HeadO2_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_LiftFrc_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_LiftFrc_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_LiftFrc_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_LiftFrc_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_LiftFrc_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_LiftFrc_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_LiftFrc_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_LiftFrc_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_LiftFrc_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_LiftFrc_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_DrvTrq_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_DrvTrq_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_DrvTrq_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_DrvTrq_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_DrvTrq_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_DrvTrq_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_DrvTrq_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_DrvTrq_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_DrvTrq_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_DrvTrq_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_OilTemp_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_OilTemp_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_OilTemp_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_OilTemp_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_OilTemp_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_OilTemp_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_OilTemp_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_OilTemp_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_OilTemp_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_OilTemp_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_DCBus_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_DCBus_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_DCBus_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_DCBus_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_DCBus_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_DCBus_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_DCBus_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_DCBus_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_DCBus_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_DCBus_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_HydPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_HydPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_HydPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_HydPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_HydPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_HydPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_HydPress_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_HydPress_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_HydPress_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_HydPress_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_AirPress_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_AirPress_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_AirPress_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_AirPress_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_AirPress_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_AirPress_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_AirPress_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_AirPress_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_AirPress_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_AirPress_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_InfeedTrq_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_InfeedTrq_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_InfeedTrq_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_InfeedTrq_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_InfeedTrq_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_InfeedTrq_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_InfeedTrq_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_InfeedTrq_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_InfeedTrq_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_InfeedTrq_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_DischBack_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_DischBack_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_DischBack_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_DischBack_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_DischBack_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_DischBack_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_DischBack_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_DischBack_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_DischBack_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_DischBack_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_PiezoNoise_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_PiezoNoise_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_PiezoNoise_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_PiezoNoise_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_PiezoNoise_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_PiezoNoise_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_PiezoNoise_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_PiezoNoise_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_PiezoNoise_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_PiezoNoise_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_CoolFlow_HH              : BOOL := FALSE;      (* ISA-18.2 Priority 1 High-High Trip *)
    bAlm_CoolFlow_H               : BOOL := FALSE;      (* ISA-18.2 Priority 2 High Warning *)
    bAlm_CoolFlow_L               : BOOL := FALSE;      (* ISA-18.2 Priority 2 Low Warning *)
    bAlm_CoolFlow_LL              : BOOL := FALSE;      (* ISA-18.2 Priority 1 Low-Low Trip *)
    bAlm_CoolFlow_Ack             : BOOL := TRUE;       (* Operator acknowledge status *)
    bAlm_CoolFlow_Shelved         : BOOL := FALSE;      (* Maintenance shelved flag *)
    rAlm_CoolFlow_DebHH_ms        : REAL := 0.0;        (* HH debounce accumulator [ms] *)
    rAlm_CoolFlow_DebH_ms         : REAL := 0.0;        (* H debounce accumulator [ms] *)
    rAlm_CoolFlow_DebL_ms         : REAL := 0.0;        (* L debounce accumulator [ms] *)
    rAlm_CoolFlow_DebLL_ms        : REAL := 0.0;        (* LL debounce accumulator [ms] *)
    bAlm_H01_Op1HH             : BOOL := FALSE;      (* Head 01 1st-Op force HH alarm *)
    bAlm_H01_Op1LL             : BOOL := FALSE;      (* Head 01 1st-Op force LL alarm *)
    bAlm_H01_Op2HH             : BOOL := FALSE;      (* Head 01 2nd-Op force HH alarm *)
    bAlm_H01_Op2LL             : BOOL := FALSE;      (* Head 01 2nd-Op force LL alarm *)
    bAlm_H01_ThickOut          : BOOL := FALSE;      (* Head 01 seam thickness out-of-spec *)
    bAlm_H01_WrinkleHH         : BOOL := FALSE;      (* Head 01 critical cover hook wrinkle *)
    bAlm_H01_SpringLL          : BOOL := FALSE;      (* Head 01 lifter spring fatigue *)
    rAlm_H01_Deb_ms            : REAL := 0.0;        (* Head 01 alarm debounce timer [ms] *)
    iAlm_H01_ConsecBad         : INT := 0;           (* Head 01 consecutive bad seams counter *)
    bAlm_H02_Op1HH             : BOOL := FALSE;      (* Head 02 1st-Op force HH alarm *)
    bAlm_H02_Op1LL             : BOOL := FALSE;      (* Head 02 1st-Op force LL alarm *)
    bAlm_H02_Op2HH             : BOOL := FALSE;      (* Head 02 2nd-Op force HH alarm *)
    bAlm_H02_Op2LL             : BOOL := FALSE;      (* Head 02 2nd-Op force LL alarm *)
    bAlm_H02_ThickOut          : BOOL := FALSE;      (* Head 02 seam thickness out-of-spec *)
    bAlm_H02_WrinkleHH         : BOOL := FALSE;      (* Head 02 critical cover hook wrinkle *)
    bAlm_H02_SpringLL          : BOOL := FALSE;      (* Head 02 lifter spring fatigue *)
    rAlm_H02_Deb_ms            : REAL := 0.0;        (* Head 02 alarm debounce timer [ms] *)
    iAlm_H02_ConsecBad         : INT := 0;           (* Head 02 consecutive bad seams counter *)
    bAlm_H03_Op1HH             : BOOL := FALSE;      (* Head 03 1st-Op force HH alarm *)
    bAlm_H03_Op1LL             : BOOL := FALSE;      (* Head 03 1st-Op force LL alarm *)
    bAlm_H03_Op2HH             : BOOL := FALSE;      (* Head 03 2nd-Op force HH alarm *)
    bAlm_H03_Op2LL             : BOOL := FALSE;      (* Head 03 2nd-Op force LL alarm *)
    bAlm_H03_ThickOut          : BOOL := FALSE;      (* Head 03 seam thickness out-of-spec *)
    bAlm_H03_WrinkleHH         : BOOL := FALSE;      (* Head 03 critical cover hook wrinkle *)
    bAlm_H03_SpringLL          : BOOL := FALSE;      (* Head 03 lifter spring fatigue *)
    rAlm_H03_Deb_ms            : REAL := 0.0;        (* Head 03 alarm debounce timer [ms] *)
    iAlm_H03_ConsecBad         : INT := 0;           (* Head 03 consecutive bad seams counter *)
    bAlm_H04_Op1HH             : BOOL := FALSE;      (* Head 04 1st-Op force HH alarm *)
    bAlm_H04_Op1LL             : BOOL := FALSE;      (* Head 04 1st-Op force LL alarm *)
    bAlm_H04_Op2HH             : BOOL := FALSE;      (* Head 04 2nd-Op force HH alarm *)
    bAlm_H04_Op2LL             : BOOL := FALSE;      (* Head 04 2nd-Op force LL alarm *)
    bAlm_H04_ThickOut          : BOOL := FALSE;      (* Head 04 seam thickness out-of-spec *)
    bAlm_H04_WrinkleHH         : BOOL := FALSE;      (* Head 04 critical cover hook wrinkle *)
    bAlm_H04_SpringLL          : BOOL := FALSE;      (* Head 04 lifter spring fatigue *)
    rAlm_H04_Deb_ms            : REAL := 0.0;        (* Head 04 alarm debounce timer [ms] *)
    iAlm_H04_ConsecBad         : INT := 0;           (* Head 04 consecutive bad seams counter *)
    bAlm_H05_Op1HH             : BOOL := FALSE;      (* Head 05 1st-Op force HH alarm *)
    bAlm_H05_Op1LL             : BOOL := FALSE;      (* Head 05 1st-Op force LL alarm *)
    bAlm_H05_Op2HH             : BOOL := FALSE;      (* Head 05 2nd-Op force HH alarm *)
    bAlm_H05_Op2LL             : BOOL := FALSE;      (* Head 05 2nd-Op force LL alarm *)
    bAlm_H05_ThickOut          : BOOL := FALSE;      (* Head 05 seam thickness out-of-spec *)
    bAlm_H05_WrinkleHH         : BOOL := FALSE;      (* Head 05 critical cover hook wrinkle *)
    bAlm_H05_SpringLL          : BOOL := FALSE;      (* Head 05 lifter spring fatigue *)
    rAlm_H05_Deb_ms            : REAL := 0.0;        (* Head 05 alarm debounce timer [ms] *)
    iAlm_H05_ConsecBad         : INT := 0;           (* Head 05 consecutive bad seams counter *)
    bAlm_H06_Op1HH             : BOOL := FALSE;      (* Head 06 1st-Op force HH alarm *)
    bAlm_H06_Op1LL             : BOOL := FALSE;      (* Head 06 1st-Op force LL alarm *)
    bAlm_H06_Op2HH             : BOOL := FALSE;      (* Head 06 2nd-Op force HH alarm *)
    bAlm_H06_Op2LL             : BOOL := FALSE;      (* Head 06 2nd-Op force LL alarm *)
    bAlm_H06_ThickOut          : BOOL := FALSE;      (* Head 06 seam thickness out-of-spec *)
    bAlm_H06_WrinkleHH         : BOOL := FALSE;      (* Head 06 critical cover hook wrinkle *)
    bAlm_H06_SpringLL          : BOOL := FALSE;      (* Head 06 lifter spring fatigue *)
    rAlm_H06_Deb_ms            : REAL := 0.0;        (* Head 06 alarm debounce timer [ms] *)
    iAlm_H06_ConsecBad         : INT := 0;           (* Head 06 consecutive bad seams counter *)
    bAlm_H07_Op1HH             : BOOL := FALSE;      (* Head 07 1st-Op force HH alarm *)
    bAlm_H07_Op1LL             : BOOL := FALSE;      (* Head 07 1st-Op force LL alarm *)
    bAlm_H07_Op2HH             : BOOL := FALSE;      (* Head 07 2nd-Op force HH alarm *)
    bAlm_H07_Op2LL             : BOOL := FALSE;      (* Head 07 2nd-Op force LL alarm *)
    bAlm_H07_ThickOut          : BOOL := FALSE;      (* Head 07 seam thickness out-of-spec *)
    bAlm_H07_WrinkleHH         : BOOL := FALSE;      (* Head 07 critical cover hook wrinkle *)
    bAlm_H07_SpringLL          : BOOL := FALSE;      (* Head 07 lifter spring fatigue *)
    rAlm_H07_Deb_ms            : REAL := 0.0;        (* Head 07 alarm debounce timer [ms] *)
    iAlm_H07_ConsecBad         : INT := 0;           (* Head 07 consecutive bad seams counter *)
    bAlm_H08_Op1HH             : BOOL := FALSE;      (* Head 08 1st-Op force HH alarm *)
    bAlm_H08_Op1LL             : BOOL := FALSE;      (* Head 08 1st-Op force LL alarm *)
    bAlm_H08_Op2HH             : BOOL := FALSE;      (* Head 08 2nd-Op force HH alarm *)
    bAlm_H08_Op2LL             : BOOL := FALSE;      (* Head 08 2nd-Op force LL alarm *)
    bAlm_H08_ThickOut          : BOOL := FALSE;      (* Head 08 seam thickness out-of-spec *)
    bAlm_H08_WrinkleHH         : BOOL := FALSE;      (* Head 08 critical cover hook wrinkle *)
    bAlm_H08_SpringLL          : BOOL := FALSE;      (* Head 08 lifter spring fatigue *)
    rAlm_H08_Deb_ms            : REAL := 0.0;        (* Head 08 alarm debounce timer [ms] *)
    iAlm_H08_ConsecBad         : INT := 0;           (* Head 08 consecutive bad seams counter *)
    bAlm_H09_Op1HH             : BOOL := FALSE;      (* Head 09 1st-Op force HH alarm *)
    bAlm_H09_Op1LL             : BOOL := FALSE;      (* Head 09 1st-Op force LL alarm *)
    bAlm_H09_Op2HH             : BOOL := FALSE;      (* Head 09 2nd-Op force HH alarm *)
    bAlm_H09_Op2LL             : BOOL := FALSE;      (* Head 09 2nd-Op force LL alarm *)
    bAlm_H09_ThickOut          : BOOL := FALSE;      (* Head 09 seam thickness out-of-spec *)
    bAlm_H09_WrinkleHH         : BOOL := FALSE;      (* Head 09 critical cover hook wrinkle *)
    bAlm_H09_SpringLL          : BOOL := FALSE;      (* Head 09 lifter spring fatigue *)
    rAlm_H09_Deb_ms            : REAL := 0.0;        (* Head 09 alarm debounce timer [ms] *)
    iAlm_H09_ConsecBad         : INT := 0;           (* Head 09 consecutive bad seams counter *)
    bAlm_H10_Op1HH             : BOOL := FALSE;      (* Head 10 1st-Op force HH alarm *)
    bAlm_H10_Op1LL             : BOOL := FALSE;      (* Head 10 1st-Op force LL alarm *)
    bAlm_H10_Op2HH             : BOOL := FALSE;      (* Head 10 2nd-Op force HH alarm *)
    bAlm_H10_Op2LL             : BOOL := FALSE;      (* Head 10 2nd-Op force LL alarm *)
    bAlm_H10_ThickOut          : BOOL := FALSE;      (* Head 10 seam thickness out-of-spec *)
    bAlm_H10_WrinkleHH         : BOOL := FALSE;      (* Head 10 critical cover hook wrinkle *)
    bAlm_H10_SpringLL          : BOOL := FALSE;      (* Head 10 lifter spring fatigue *)
    rAlm_H10_Deb_ms            : REAL := 0.0;        (* Head 10 alarm debounce timer [ms] *)
    iAlm_H10_ConsecBad         : INT := 0;           (* Head 10 consecutive bad seams counter *)
    bAlm_H11_Op1HH             : BOOL := FALSE;      (* Head 11 1st-Op force HH alarm *)
    bAlm_H11_Op1LL             : BOOL := FALSE;      (* Head 11 1st-Op force LL alarm *)
    bAlm_H11_Op2HH             : BOOL := FALSE;      (* Head 11 2nd-Op force HH alarm *)
    bAlm_H11_Op2LL             : BOOL := FALSE;      (* Head 11 2nd-Op force LL alarm *)
    bAlm_H11_ThickOut          : BOOL := FALSE;      (* Head 11 seam thickness out-of-spec *)
    bAlm_H11_WrinkleHH         : BOOL := FALSE;      (* Head 11 critical cover hook wrinkle *)
    bAlm_H11_SpringLL          : BOOL := FALSE;      (* Head 11 lifter spring fatigue *)
    rAlm_H11_Deb_ms            : REAL := 0.0;        (* Head 11 alarm debounce timer [ms] *)
    iAlm_H11_ConsecBad         : INT := 0;           (* Head 11 consecutive bad seams counter *)
    bAlm_H12_Op1HH             : BOOL := FALSE;      (* Head 12 1st-Op force HH alarm *)
    bAlm_H12_Op1LL             : BOOL := FALSE;      (* Head 12 1st-Op force LL alarm *)
    bAlm_H12_Op2HH             : BOOL := FALSE;      (* Head 12 2nd-Op force HH alarm *)
    bAlm_H12_Op2LL             : BOOL := FALSE;      (* Head 12 2nd-Op force LL alarm *)
    bAlm_H12_ThickOut          : BOOL := FALSE;      (* Head 12 seam thickness out-of-spec *)
    bAlm_H12_WrinkleHH         : BOOL := FALSE;      (* Head 12 critical cover hook wrinkle *)
    bAlm_H12_SpringLL          : BOOL := FALSE;      (* Head 12 lifter spring fatigue *)
    rAlm_H12_Deb_ms            : REAL := 0.0;        (* Head 12 alarm debounce timer [ms] *)
    iAlm_H12_ConsecBad         : INT := 0;           (* Head 12 consecutive bad seams counter *)

    (* === 7. ISO 13849-1 CAT 4 PL e SAFETY INSTRUMENTED VARIABLES === *)
    rSIF_EStopDisc_ms            : REAL := 0.0;        (* E-Stop dual-channel discrepancy timer [ms] *)
    rSIF_DoorFrontDisc_ms        : REAL := 0.0;        (* Front door OSSD discrepancy timer [ms] *)
    rSIF_DoorRearDisc_ms         : REAL := 0.0;        (* Rear door OSSD discrepancy timer [ms] *)
    rSIF_DoorInfeedDisc_ms       : REAL := 0.0;        (* Infeed door OSSD discrepancy timer [ms] *)
    rSIF_DoorDischDisc_ms        : REAL := 0.0;        (* Discharge door OSSD discrepancy timer [ms] *)
    rSIF_JamChuteDisc_ms         : REAL := 0.0;        (* Can-jam chute dual-channel timer [ms] *)
    rSIF_EDM_Timer_ms            : REAL := 0.0;        (* Contactor EDM supervision timer [ms] *)
    rSIF_ZeroSpeedTimer_ms       : REAL := 0.0;        (* Turret standstill confirmation timer [ms] *)
    rSIF_SS1RampTimer_ms         : REAL := 0.0;        (* Safe Stop 1 ramp supervision timer [ms] *)
    rSIF_JogPendDisc_ms          : REAL := 0.0;        (* 3-pos enabling pendant discrepancy [ms] *)
    bSIF_EStopOK                 : BOOL := FALSE;      (* Dual-channel E-Stop validated *)
    bSIF_AllDoorsClosedOK        : BOOL := FALSE;      (* All 4 transparent guard doors validated *)
    bSIF_JamChuteOK              : BOOL := FALSE;      (* Can jam safety gate validated *)
    bSIF_EDM_OK                  : BOOL := FALSE;      (* Contactors EDM feedback validated *)
    bSIF_O2EnclosureOK           : BOOL := FALSE;      (* Enclosure O2 >= 19.5% personnel safe *)
    bSIF_ZeroSpeedConfirmed      : BOOL := FALSE;      (* Turret speed < 2.0 rpm for 2,000 ms *)
    bSIF_FaultLatch              : BOOL := FALSE;      (* Latched Cat 4 hardware fault *)
    bSIF_PrevResetPulse          : BOOL := FALSE;      (* Edge detector for safety reset *)

    (* === 8. ROLLING 50-CAN SPC BUFFERS & STATISTIC ACCUMULATORS === *)
    arrSPC_SeamThick_um          : ARRAY[1..50] OF REAL;
    arrSPC_Overlap_um            : ARRAY[1..50] OF REAL;
    arrSPC_Op2Force_kN           : ARRAY[1..50] OF REAL;
    iSPC_WriteIdx                : INT := 1;           (* Circular buffer pointer 1..50 *)
    iSPC_SampleCount             : INT := 0;           (* Valid sample count up to 50 *)
    bSPC_BufferInit              : BOOL := FALSE;      (* Buffer pre-seed completed *)
    rSPC_ThickSum                : REAL := 0.0;
    rSPC_ThickSumSq              : REAL := 0.0;
    rSPC_OverlapSum              : REAL := 0.0;
    rSPC_OverlapSumSq            : REAL := 0.0;
    rSPC_Op2Sum                  : REAL := 0.0;
    rSPC_Op2SumSq                : REAL := 0.0;
    rSPC_ThickVar                : REAL := 0.0;
    rSPC_OverlapVar              : REAL := 0.0;
    rSPC_Op2Var                  : REAL := 0.0;
    rSPC_ThickStd                : REAL := 0.0;
    rSPC_OverlapStd              : REAL := 0.0;
    rSPC_Op2Std                  : REAL := 0.0;
    rSPC_Cp_Thick                : REAL := 2.0;
    rSPC_Cpu_Thick               : REAL := 2.0;
    rSPC_Cpl_Thick               : REAL := 2.0;
    iSPC_ConsecAboveMean         : INT := 0;
    iSPC_ConsecBelowMean         : INT := 0;
    iSPC_TrendUpCount            : INT := 0;
    iSPC_TrendDnCount            : INT := 0;
    rSPC_PrevThickSample         : REAL := 1120.0;
    bSPC_Rule1_Out3Sigma         : BOOL := FALSE;
    bSPC_Rule2_9OneSide          : BOOL := FALSE;
    bSPC_Rule3_6Trending         : BOOL := FALSE;

    (* === 9. LOOP INDICES & TEMPORARY MATH REGISTERS === *)
    iIdx                         : INT := 0;
    jIdx                         : INT := 0;
    kIdx                         : INT := 0;
    rTempA                       : REAL := 0.0;
    rTempB                       : REAL := 0.0;
    rTempC                       : REAL := 0.0;
    rTempNorm                    : REAL := 0.0;
    rDeltaT_s                    : REAL := 0.001;      (* Scan delta time [s] *)
    rEffectiveSpeed_cpm          : REAL := 0.0;
    rPiezoFilterAlpha            : REAL := 0.35;
    bAnyHeadCapturedThisScan     : BOOL := FALSE;
    rLastCapturedThick_um        : REAL := 1120.0;
    rLastCapturedOverlap_um      : REAL := 1180.0;
    rLastCapturedOp2_kN          : REAL := 2.35;
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(* ============================================================================ *)
(* Normalize PLC scan delta time [s] with safety bounds [0.2 ms .. 20.0 ms] *)
IF rScanTime_ms < 0.2 THEN
    rDeltaT_s := 0.0002;
ELSIF rScanTime_ms > 20.0 THEN
    rDeltaT_s := 0.020;
ELSE
    rDeltaT_s := rScanTime_ms * 0.001;
END_IF;

(* --- TMR 2oo3 Triad: Main 12-Head Rotary Turret Angular Velocity [rpm] --- *)
rTMR_TurretSpd_Tol := 2.5000; (* Discrepancy threshold [rpm] *)
(* Step 1: Hardware health + physical range plausibility gating [0.00 .. 220.00 rpm] *)
IF (NOT bTurretSpeed_ChA_OK) OR (rTurretSpeed_ChA_rpm < 0.0000) OR (rTurretSpeed_ChA_rpm > 220.0000) THEN
    bTMR_TurretSpd_FltA := TRUE;
ELSE
    bTMR_TurretSpd_FltA := FALSE;
END_IF;
IF (NOT bTurretSpeed_ChB_OK) OR (rTurretSpeed_ChB_rpm < 0.0000) OR (rTurretSpeed_ChB_rpm > 220.0000) THEN
    bTMR_TurretSpd_FltB := TRUE;
ELSE
    bTMR_TurretSpd_FltB := FALSE;
END_IF;
IF (NOT bTurretSpeed_ChC_OK) OR (rTurretSpeed_ChC_rpm < 0.0000) OR (rTurretSpeed_ChC_rpm > 220.0000) THEN
    bTMR_TurretSpd_FltC := TRUE;
ELSE
    bTMR_TurretSpd_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 25.0 [ms] persistency *)
IF (NOT bTMR_TurretSpd_FltA) AND (NOT bTMR_TurretSpd_FltB) THEN
    IF ABS(rTurretSpeed_ChA_rpm - rTurretSpeed_ChB_rpm) > rTMR_TurretSpd_Tol THEN
        rTMR_TurretSpd_TimerAB_ms := rTMR_TurretSpd_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_TurretSpd_TimerAB_ms > 0.0 THEN
            rTMR_TurretSpd_TimerAB_ms := MAX(0.0, rTMR_TurretSpd_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TurretSpd_TimerAB_ms := 25.0;
END_IF;

IF (NOT bTMR_TurretSpd_FltB) AND (NOT bTMR_TurretSpd_FltC) THEN
    IF ABS(rTurretSpeed_ChB_rpm - rTurretSpeed_ChC_rpm) > rTMR_TurretSpd_Tol THEN
        rTMR_TurretSpd_TimerBC_ms := rTMR_TurretSpd_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_TurretSpd_TimerBC_ms > 0.0 THEN
            rTMR_TurretSpd_TimerBC_ms := MAX(0.0, rTMR_TurretSpd_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TurretSpd_TimerBC_ms := 25.0;
END_IF;

IF (NOT bTMR_TurretSpd_FltA) AND (NOT bTMR_TurretSpd_FltC) THEN
    IF ABS(rTurretSpeed_ChA_rpm - rTurretSpeed_ChC_rpm) > rTMR_TurretSpd_Tol THEN
        rTMR_TurretSpd_TimerAC_ms := rTMR_TurretSpd_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_TurretSpd_TimerAC_ms > 0.0 THEN
            rTMR_TurretSpd_TimerAC_ms := MAX(0.0, rTMR_TurretSpd_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_TurretSpd_TimerAC_ms := 25.0;
END_IF;

(* Step 3: Isolate single-channel drift fault via cross-pair agreement *)
IF (rTMR_TurretSpd_TimerAB_ms >= 25.0) AND (rTMR_TurretSpd_TimerAC_ms >= 25.0) AND (rTMR_TurretSpd_TimerBC_ms < 25.0) THEN
    bTMR_TurretSpd_FltA := TRUE;
END_IF;
IF (rTMR_TurretSpd_TimerAB_ms >= 25.0) AND (rTMR_TurretSpd_TimerBC_ms >= 25.0) AND (rTMR_TurretSpd_TimerAC_ms < 25.0) THEN
    bTMR_TurretSpd_FltB := TRUE;
END_IF;
IF (rTMR_TurretSpd_TimerAC_ms >= 25.0) AND (rTMR_TurretSpd_TimerBC_ms >= 25.0) AND (rTMR_TurretSpd_TimerAB_ms < 25.0) THEN
    bTMR_TurretSpd_FltC := TRUE;
END_IF;

(* Step 4: 2oo3 Median Selection & Bumpless Degradation (2oo3 -> 1oo2 -> 1oo1 -> Safe Hold) *)
rTMR_TurretSpd_Prev := rTMR_TurretSpd_Voted;
IF (NOT bTMR_TurretSpd_FltA) AND (NOT bTMR_TurretSpd_FltB) AND (NOT bTMR_TurretSpd_FltC) THEN
    iTMR_TurretSpd_Mode := 3; (* Full 2oo3 TMR Active *)
    bTMR_TurretSpd_Degraded := FALSE;
    bTMR_TurretSpd_AllLost := FALSE;
    (* Exact 3-input median filter for outlier rejection *)
    IF ((rTurretSpeed_ChA_rpm >= rTurretSpeed_ChB_rpm) AND (rTurretSpeed_ChA_rpm <= rTurretSpeed_ChC_rpm)) OR ((rTurretSpeed_ChA_rpm <= rTurretSpeed_ChB_rpm) AND (rTurretSpeed_ChA_rpm >= rTurretSpeed_ChC_rpm)) THEN
        rTempA := rTurretSpeed_ChA_rpm;
    ELSIF ((rTurretSpeed_ChB_rpm >= rTurretSpeed_ChA_rpm) AND (rTurretSpeed_ChB_rpm <= rTurretSpeed_ChC_rpm)) OR ((rTurretSpeed_ChB_rpm <= rTurretSpeed_ChA_rpm) AND (rTurretSpeed_ChB_rpm >= rTurretSpeed_ChC_rpm)) THEN
        rTempA := rTurretSpeed_ChB_rpm;
    ELSE
        rTempA := rTurretSpeed_ChC_rpm;
    END_IF;
    rTMR_TurretSpd_Voted := (0.60 * rTempA) + (0.20 * ((rTurretSpeed_ChA_rpm + rTurretSpeed_ChB_rpm + rTurretSpeed_ChC_rpm - rTempA) / 2.0)) + (0.20 * rTMR_TurretSpd_Prev);
ELSIF (NOT bTMR_TurretSpd_FltA) AND (NOT bTMR_TurretSpd_FltB) THEN
    iTMR_TurretSpd_Mode := 2; (* Degraded 1oo2: ChA & ChB *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := FALSE;
    IF rTMR_TurretSpd_TimerAB_ms < 25.0 THEN
        rTempA := 0.5 * (rTurretSpeed_ChA_rpm + rTurretSpeed_ChB_rpm);
        rTMR_TurretSpd_Voted := (0.75 * rTempA) + (0.25 * rTMR_TurretSpd_Prev);
    ELSE
        IF ABS(rTurretSpeed_ChA_rpm - rTMR_TurretSpd_Prev) <= ABS(rTurretSpeed_ChB_rpm - rTMR_TurretSpd_Prev) THEN
            rTMR_TurretSpd_Voted := (0.70 * rTurretSpeed_ChA_rpm) + (0.30 * rTMR_TurretSpd_Prev);
        ELSE
            rTMR_TurretSpd_Voted := (0.70 * rTurretSpeed_ChB_rpm) + (0.30 * rTMR_TurretSpd_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_TurretSpd_FltB) AND (NOT bTMR_TurretSpd_FltC) THEN
    iTMR_TurretSpd_Mode := 2; (* Degraded 1oo2: ChB & ChC *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := FALSE;
    IF rTMR_TurretSpd_TimerBC_ms < 25.0 THEN
        rTempA := 0.5 * (rTurretSpeed_ChB_rpm + rTurretSpeed_ChC_rpm);
        rTMR_TurretSpd_Voted := (0.75 * rTempA) + (0.25 * rTMR_TurretSpd_Prev);
    ELSE
        IF ABS(rTurretSpeed_ChB_rpm - rTMR_TurretSpd_Prev) <= ABS(rTurretSpeed_ChC_rpm - rTMR_TurretSpd_Prev) THEN
            rTMR_TurretSpd_Voted := (0.70 * rTurretSpeed_ChB_rpm) + (0.30 * rTMR_TurretSpd_Prev);
        ELSE
            rTMR_TurretSpd_Voted := (0.70 * rTurretSpeed_ChC_rpm) + (0.30 * rTMR_TurretSpd_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_TurretSpd_FltA) AND (NOT bTMR_TurretSpd_FltC) THEN
    iTMR_TurretSpd_Mode := 2; (* Degraded 1oo2: ChA & ChC *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := FALSE;
    IF rTMR_TurretSpd_TimerAC_ms < 25.0 THEN
        rTempA := 0.5 * (rTurretSpeed_ChA_rpm + rTurretSpeed_ChC_rpm);
        rTMR_TurretSpd_Voted := (0.75 * rTempA) + (0.25 * rTMR_TurretSpd_Prev);
    ELSE
        IF ABS(rTurretSpeed_ChA_rpm - rTMR_TurretSpd_Prev) <= ABS(rTurretSpeed_ChC_rpm - rTMR_TurretSpd_Prev) THEN
            rTMR_TurretSpd_Voted := (0.70 * rTurretSpeed_ChA_rpm) + (0.30 * rTMR_TurretSpd_Prev);
        ELSE
            rTMR_TurretSpd_Voted := (0.70 * rTurretSpeed_ChC_rpm) + (0.30 * rTMR_TurretSpd_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_TurretSpd_FltA) THEN
    iTMR_TurretSpd_Mode := 1; (* Critical 1oo1: ChA Only *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := FALSE;
    rTMR_TurretSpd_Voted := (0.50 * rTurretSpeed_ChA_rpm) + (0.50 * rTMR_TurretSpd_Prev);
ELSIF (NOT bTMR_TurretSpd_FltB) THEN
    iTMR_TurretSpd_Mode := 1; (* Critical 1oo1: ChB Only *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := FALSE;
    rTMR_TurretSpd_Voted := (0.50 * rTurretSpeed_ChB_rpm) + (0.50 * rTMR_TurretSpd_Prev);
ELSIF (NOT bTMR_TurretSpd_FltC) THEN
    iTMR_TurretSpd_Mode := 1; (* Critical 1oo1: ChC Only *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := FALSE;
    rTMR_TurretSpd_Voted := (0.50 * rTurretSpeed_ChC_rpm) + (0.50 * rTMR_TurretSpd_Prev);
ELSE
    iTMR_TurretSpd_Mode := 0; (* 0oo3 Total Triad Loss: Safe Fallback Hold *)
    bTMR_TurretSpd_Degraded := TRUE;
    bTMR_TurretSpd_AllLost := TRUE;
    rTMR_TurretSpd_Voted := 0.0000;
END_IF;

(* --- TMR 2oo3 Triad: Filler-to-Seamer Electronic Cam Transfer Phase [deg] --- *)
rTMR_FillerPhs_Tol := 0.8500; (* Discrepancy threshold [deg] *)
(* Step 1: Hardware health + physical range plausibility gating [-180.00 .. 180.00 deg] *)
IF (NOT bFillerPhase_ChA_OK) OR (rFillerPhase_ChA_deg < -180.0000) OR (rFillerPhase_ChA_deg > 180.0000) THEN
    bTMR_FillerPhs_FltA := TRUE;
ELSE
    bTMR_FillerPhs_FltA := FALSE;
END_IF;
IF (NOT bFillerPhase_ChB_OK) OR (rFillerPhase_ChB_deg < -180.0000) OR (rFillerPhase_ChB_deg > 180.0000) THEN
    bTMR_FillerPhs_FltB := TRUE;
ELSE
    bTMR_FillerPhs_FltB := FALSE;
END_IF;
IF (NOT bFillerPhase_ChC_OK) OR (rFillerPhase_ChC_deg < -180.0000) OR (rFillerPhase_ChC_deg > 180.0000) THEN
    bTMR_FillerPhs_FltC := TRUE;
ELSE
    bTMR_FillerPhs_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 15.0 [ms] persistency *)
IF (NOT bTMR_FillerPhs_FltA) AND (NOT bTMR_FillerPhs_FltB) THEN
    IF ABS(rFillerPhase_ChA_deg - rFillerPhase_ChB_deg) > rTMR_FillerPhs_Tol THEN
        rTMR_FillerPhs_TimerAB_ms := rTMR_FillerPhs_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_FillerPhs_TimerAB_ms > 0.0 THEN
            rTMR_FillerPhs_TimerAB_ms := MAX(0.0, rTMR_FillerPhs_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_FillerPhs_TimerAB_ms := 15.0;
END_IF;

IF (NOT bTMR_FillerPhs_FltB) AND (NOT bTMR_FillerPhs_FltC) THEN
    IF ABS(rFillerPhase_ChB_deg - rFillerPhase_ChC_deg) > rTMR_FillerPhs_Tol THEN
        rTMR_FillerPhs_TimerBC_ms := rTMR_FillerPhs_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_FillerPhs_TimerBC_ms > 0.0 THEN
            rTMR_FillerPhs_TimerBC_ms := MAX(0.0, rTMR_FillerPhs_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_FillerPhs_TimerBC_ms := 15.0;
END_IF;

IF (NOT bTMR_FillerPhs_FltA) AND (NOT bTMR_FillerPhs_FltC) THEN
    IF ABS(rFillerPhase_ChA_deg - rFillerPhase_ChC_deg) > rTMR_FillerPhs_Tol THEN
        rTMR_FillerPhs_TimerAC_ms := rTMR_FillerPhs_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_FillerPhs_TimerAC_ms > 0.0 THEN
            rTMR_FillerPhs_TimerAC_ms := MAX(0.0, rTMR_FillerPhs_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_FillerPhs_TimerAC_ms := 15.0;
END_IF;

(* Step 3: Isolate single-channel drift fault via cross-pair agreement *)
IF (rTMR_FillerPhs_TimerAB_ms >= 15.0) AND (rTMR_FillerPhs_TimerAC_ms >= 15.0) AND (rTMR_FillerPhs_TimerBC_ms < 15.0) THEN
    bTMR_FillerPhs_FltA := TRUE;
END_IF;
IF (rTMR_FillerPhs_TimerAB_ms >= 15.0) AND (rTMR_FillerPhs_TimerBC_ms >= 15.0) AND (rTMR_FillerPhs_TimerAC_ms < 15.0) THEN
    bTMR_FillerPhs_FltB := TRUE;
END_IF;
IF (rTMR_FillerPhs_TimerAC_ms >= 15.0) AND (rTMR_FillerPhs_TimerBC_ms >= 15.0) AND (rTMR_FillerPhs_TimerAB_ms < 15.0) THEN
    bTMR_FillerPhs_FltC := TRUE;
END_IF;

(* Step 4: 2oo3 Median Selection & Bumpless Degradation (2oo3 -> 1oo2 -> 1oo1 -> Safe Hold) *)
rTMR_FillerPhs_Prev := rTMR_FillerPhs_Voted;
IF (NOT bTMR_FillerPhs_FltA) AND (NOT bTMR_FillerPhs_FltB) AND (NOT bTMR_FillerPhs_FltC) THEN
    iTMR_FillerPhs_Mode := 3; (* Full 2oo3 TMR Active *)
    bTMR_FillerPhs_Degraded := FALSE;
    bTMR_FillerPhs_AllLost := FALSE;
    (* Exact 3-input median filter for outlier rejection *)
    IF ((rFillerPhase_ChA_deg >= rFillerPhase_ChB_deg) AND (rFillerPhase_ChA_deg <= rFillerPhase_ChC_deg)) OR ((rFillerPhase_ChA_deg <= rFillerPhase_ChB_deg) AND (rFillerPhase_ChA_deg >= rFillerPhase_ChC_deg)) THEN
        rTempA := rFillerPhase_ChA_deg;
    ELSIF ((rFillerPhase_ChB_deg >= rFillerPhase_ChA_deg) AND (rFillerPhase_ChB_deg <= rFillerPhase_ChC_deg)) OR ((rFillerPhase_ChB_deg <= rFillerPhase_ChA_deg) AND (rFillerPhase_ChB_deg >= rFillerPhase_ChC_deg)) THEN
        rTempA := rFillerPhase_ChB_deg;
    ELSE
        rTempA := rFillerPhase_ChC_deg;
    END_IF;
    rTMR_FillerPhs_Voted := (0.60 * rTempA) + (0.20 * ((rFillerPhase_ChA_deg + rFillerPhase_ChB_deg + rFillerPhase_ChC_deg - rTempA) / 2.0)) + (0.20 * rTMR_FillerPhs_Prev);
ELSIF (NOT bTMR_FillerPhs_FltA) AND (NOT bTMR_FillerPhs_FltB) THEN
    iTMR_FillerPhs_Mode := 2; (* Degraded 1oo2: ChA & ChB *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := FALSE;
    IF rTMR_FillerPhs_TimerAB_ms < 15.0 THEN
        rTempA := 0.5 * (rFillerPhase_ChA_deg + rFillerPhase_ChB_deg);
        rTMR_FillerPhs_Voted := (0.75 * rTempA) + (0.25 * rTMR_FillerPhs_Prev);
    ELSE
        IF ABS(rFillerPhase_ChA_deg - rTMR_FillerPhs_Prev) <= ABS(rFillerPhase_ChB_deg - rTMR_FillerPhs_Prev) THEN
            rTMR_FillerPhs_Voted := (0.70 * rFillerPhase_ChA_deg) + (0.30 * rTMR_FillerPhs_Prev);
        ELSE
            rTMR_FillerPhs_Voted := (0.70 * rFillerPhase_ChB_deg) + (0.30 * rTMR_FillerPhs_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_FillerPhs_FltB) AND (NOT bTMR_FillerPhs_FltC) THEN
    iTMR_FillerPhs_Mode := 2; (* Degraded 1oo2: ChB & ChC *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := FALSE;
    IF rTMR_FillerPhs_TimerBC_ms < 15.0 THEN
        rTempA := 0.5 * (rFillerPhase_ChB_deg + rFillerPhase_ChC_deg);
        rTMR_FillerPhs_Voted := (0.75 * rTempA) + (0.25 * rTMR_FillerPhs_Prev);
    ELSE
        IF ABS(rFillerPhase_ChB_deg - rTMR_FillerPhs_Prev) <= ABS(rFillerPhase_ChC_deg - rTMR_FillerPhs_Prev) THEN
            rTMR_FillerPhs_Voted := (0.70 * rFillerPhase_ChB_deg) + (0.30 * rTMR_FillerPhs_Prev);
        ELSE
            rTMR_FillerPhs_Voted := (0.70 * rFillerPhase_ChC_deg) + (0.30 * rTMR_FillerPhs_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_FillerPhs_FltA) AND (NOT bTMR_FillerPhs_FltC) THEN
    iTMR_FillerPhs_Mode := 2; (* Degraded 1oo2: ChA & ChC *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := FALSE;
    IF rTMR_FillerPhs_TimerAC_ms < 15.0 THEN
        rTempA := 0.5 * (rFillerPhase_ChA_deg + rFillerPhase_ChC_deg);
        rTMR_FillerPhs_Voted := (0.75 * rTempA) + (0.25 * rTMR_FillerPhs_Prev);
    ELSE
        IF ABS(rFillerPhase_ChA_deg - rTMR_FillerPhs_Prev) <= ABS(rFillerPhase_ChC_deg - rTMR_FillerPhs_Prev) THEN
            rTMR_FillerPhs_Voted := (0.70 * rFillerPhase_ChA_deg) + (0.30 * rTMR_FillerPhs_Prev);
        ELSE
            rTMR_FillerPhs_Voted := (0.70 * rFillerPhase_ChC_deg) + (0.30 * rTMR_FillerPhs_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_FillerPhs_FltA) THEN
    iTMR_FillerPhs_Mode := 1; (* Critical 1oo1: ChA Only *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := FALSE;
    rTMR_FillerPhs_Voted := (0.50 * rFillerPhase_ChA_deg) + (0.50 * rTMR_FillerPhs_Prev);
ELSIF (NOT bTMR_FillerPhs_FltB) THEN
    iTMR_FillerPhs_Mode := 1; (* Critical 1oo1: ChB Only *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := FALSE;
    rTMR_FillerPhs_Voted := (0.50 * rFillerPhase_ChB_deg) + (0.50 * rTMR_FillerPhs_Prev);
ELSIF (NOT bTMR_FillerPhs_FltC) THEN
    iTMR_FillerPhs_Mode := 1; (* Critical 1oo1: ChC Only *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := FALSE;
    rTMR_FillerPhs_Voted := (0.50 * rFillerPhase_ChC_deg) + (0.50 * rTMR_FillerPhs_Prev);
ELSE
    iTMR_FillerPhs_Mode := 0; (* 0oo3 Total Triad Loss: Safe Fallback Hold *)
    bTMR_FillerPhs_Degraded := TRUE;
    bTMR_FillerPhs_AllLost := TRUE;
    rTMR_FillerPhs_Voted := 0.0000;
END_IF;

(* --- TMR 2oo3 Triad: Main Chuck Axial Clamping Load [kN] --- *)
rTMR_ChuckAx_Tol := 0.1200; (* Discrepancy threshold [kN] *)
(* Step 1: Hardware health + physical range plausibility gating [0.00 .. 6.00 kN] *)
IF (NOT bChuckAxial_ChA_OK) OR (rChuckAxial_ChA_kN < 0.0000) OR (rChuckAxial_ChA_kN > 6.0000) THEN
    bTMR_ChuckAx_FltA := TRUE;
ELSE
    bTMR_ChuckAx_FltA := FALSE;
END_IF;
IF (NOT bChuckAxial_ChB_OK) OR (rChuckAxial_ChB_kN < 0.0000) OR (rChuckAxial_ChB_kN > 6.0000) THEN
    bTMR_ChuckAx_FltB := TRUE;
ELSE
    bTMR_ChuckAx_FltB := FALSE;
END_IF;
IF (NOT bChuckAxial_ChC_OK) OR (rChuckAxial_ChC_kN < 0.0000) OR (rChuckAxial_ChC_kN > 6.0000) THEN
    bTMR_ChuckAx_FltC := TRUE;
ELSE
    bTMR_ChuckAx_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 20.0 [ms] persistency *)
IF (NOT bTMR_ChuckAx_FltA) AND (NOT bTMR_ChuckAx_FltB) THEN
    IF ABS(rChuckAxial_ChA_kN - rChuckAxial_ChB_kN) > rTMR_ChuckAx_Tol THEN
        rTMR_ChuckAx_TimerAB_ms := rTMR_ChuckAx_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_ChuckAx_TimerAB_ms > 0.0 THEN
            rTMR_ChuckAx_TimerAB_ms := MAX(0.0, rTMR_ChuckAx_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_ChuckAx_TimerAB_ms := 20.0;
END_IF;

IF (NOT bTMR_ChuckAx_FltB) AND (NOT bTMR_ChuckAx_FltC) THEN
    IF ABS(rChuckAxial_ChB_kN - rChuckAxial_ChC_kN) > rTMR_ChuckAx_Tol THEN
        rTMR_ChuckAx_TimerBC_ms := rTMR_ChuckAx_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_ChuckAx_TimerBC_ms > 0.0 THEN
            rTMR_ChuckAx_TimerBC_ms := MAX(0.0, rTMR_ChuckAx_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_ChuckAx_TimerBC_ms := 20.0;
END_IF;

IF (NOT bTMR_ChuckAx_FltA) AND (NOT bTMR_ChuckAx_FltC) THEN
    IF ABS(rChuckAxial_ChA_kN - rChuckAxial_ChC_kN) > rTMR_ChuckAx_Tol THEN
        rTMR_ChuckAx_TimerAC_ms := rTMR_ChuckAx_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_ChuckAx_TimerAC_ms > 0.0 THEN
            rTMR_ChuckAx_TimerAC_ms := MAX(0.0, rTMR_ChuckAx_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_ChuckAx_TimerAC_ms := 20.0;
END_IF;

(* Step 3: Isolate single-channel drift fault via cross-pair agreement *)
IF (rTMR_ChuckAx_TimerAB_ms >= 20.0) AND (rTMR_ChuckAx_TimerAC_ms >= 20.0) AND (rTMR_ChuckAx_TimerBC_ms < 20.0) THEN
    bTMR_ChuckAx_FltA := TRUE;
END_IF;
IF (rTMR_ChuckAx_TimerAB_ms >= 20.0) AND (rTMR_ChuckAx_TimerBC_ms >= 20.0) AND (rTMR_ChuckAx_TimerAC_ms < 20.0) THEN
    bTMR_ChuckAx_FltB := TRUE;
END_IF;
IF (rTMR_ChuckAx_TimerAC_ms >= 20.0) AND (rTMR_ChuckAx_TimerBC_ms >= 20.0) AND (rTMR_ChuckAx_TimerAB_ms < 20.0) THEN
    bTMR_ChuckAx_FltC := TRUE;
END_IF;

(* Step 4: 2oo3 Median Selection & Bumpless Degradation (2oo3 -> 1oo2 -> 1oo1 -> Safe Hold) *)
rTMR_ChuckAx_Prev := rTMR_ChuckAx_Voted;
IF (NOT bTMR_ChuckAx_FltA) AND (NOT bTMR_ChuckAx_FltB) AND (NOT bTMR_ChuckAx_FltC) THEN
    iTMR_ChuckAx_Mode := 3; (* Full 2oo3 TMR Active *)
    bTMR_ChuckAx_Degraded := FALSE;
    bTMR_ChuckAx_AllLost := FALSE;
    (* Exact 3-input median filter for outlier rejection *)
    IF ((rChuckAxial_ChA_kN >= rChuckAxial_ChB_kN) AND (rChuckAxial_ChA_kN <= rChuckAxial_ChC_kN)) OR ((rChuckAxial_ChA_kN <= rChuckAxial_ChB_kN) AND (rChuckAxial_ChA_kN >= rChuckAxial_ChC_kN)) THEN
        rTempA := rChuckAxial_ChA_kN;
    ELSIF ((rChuckAxial_ChB_kN >= rChuckAxial_ChA_kN) AND (rChuckAxial_ChB_kN <= rChuckAxial_ChC_kN)) OR ((rChuckAxial_ChB_kN <= rChuckAxial_ChA_kN) AND (rChuckAxial_ChB_kN >= rChuckAxial_ChC_kN)) THEN
        rTempA := rChuckAxial_ChB_kN;
    ELSE
        rTempA := rChuckAxial_ChC_kN;
    END_IF;
    rTMR_ChuckAx_Voted := (0.60 * rTempA) + (0.20 * ((rChuckAxial_ChA_kN + rChuckAxial_ChB_kN + rChuckAxial_ChC_kN - rTempA) / 2.0)) + (0.20 * rTMR_ChuckAx_Prev);
ELSIF (NOT bTMR_ChuckAx_FltA) AND (NOT bTMR_ChuckAx_FltB) THEN
    iTMR_ChuckAx_Mode := 2; (* Degraded 1oo2: ChA & ChB *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := FALSE;
    IF rTMR_ChuckAx_TimerAB_ms < 20.0 THEN
        rTempA := 0.5 * (rChuckAxial_ChA_kN + rChuckAxial_ChB_kN);
        rTMR_ChuckAx_Voted := (0.75 * rTempA) + (0.25 * rTMR_ChuckAx_Prev);
    ELSE
        IF ABS(rChuckAxial_ChA_kN - rTMR_ChuckAx_Prev) <= ABS(rChuckAxial_ChB_kN - rTMR_ChuckAx_Prev) THEN
            rTMR_ChuckAx_Voted := (0.70 * rChuckAxial_ChA_kN) + (0.30 * rTMR_ChuckAx_Prev);
        ELSE
            rTMR_ChuckAx_Voted := (0.70 * rChuckAxial_ChB_kN) + (0.30 * rTMR_ChuckAx_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_ChuckAx_FltB) AND (NOT bTMR_ChuckAx_FltC) THEN
    iTMR_ChuckAx_Mode := 2; (* Degraded 1oo2: ChB & ChC *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := FALSE;
    IF rTMR_ChuckAx_TimerBC_ms < 20.0 THEN
        rTempA := 0.5 * (rChuckAxial_ChB_kN + rChuckAxial_ChC_kN);
        rTMR_ChuckAx_Voted := (0.75 * rTempA) + (0.25 * rTMR_ChuckAx_Prev);
    ELSE
        IF ABS(rChuckAxial_ChB_kN - rTMR_ChuckAx_Prev) <= ABS(rChuckAxial_ChC_kN - rTMR_ChuckAx_Prev) THEN
            rTMR_ChuckAx_Voted := (0.70 * rChuckAxial_ChB_kN) + (0.30 * rTMR_ChuckAx_Prev);
        ELSE
            rTMR_ChuckAx_Voted := (0.70 * rChuckAxial_ChC_kN) + (0.30 * rTMR_ChuckAx_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_ChuckAx_FltA) AND (NOT bTMR_ChuckAx_FltC) THEN
    iTMR_ChuckAx_Mode := 2; (* Degraded 1oo2: ChA & ChC *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := FALSE;
    IF rTMR_ChuckAx_TimerAC_ms < 20.0 THEN
        rTempA := 0.5 * (rChuckAxial_ChA_kN + rChuckAxial_ChC_kN);
        rTMR_ChuckAx_Voted := (0.75 * rTempA) + (0.25 * rTMR_ChuckAx_Prev);
    ELSE
        IF ABS(rChuckAxial_ChA_kN - rTMR_ChuckAx_Prev) <= ABS(rChuckAxial_ChC_kN - rTMR_ChuckAx_Prev) THEN
            rTMR_ChuckAx_Voted := (0.70 * rChuckAxial_ChA_kN) + (0.30 * rTMR_ChuckAx_Prev);
        ELSE
            rTMR_ChuckAx_Voted := (0.70 * rChuckAxial_ChC_kN) + (0.30 * rTMR_ChuckAx_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_ChuckAx_FltA) THEN
    iTMR_ChuckAx_Mode := 1; (* Critical 1oo1: ChA Only *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := FALSE;
    rTMR_ChuckAx_Voted := (0.50 * rChuckAxial_ChA_kN) + (0.50 * rTMR_ChuckAx_Prev);
ELSIF (NOT bTMR_ChuckAx_FltB) THEN
    iTMR_ChuckAx_Mode := 1; (* Critical 1oo1: ChB Only *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := FALSE;
    rTMR_ChuckAx_Voted := (0.50 * rChuckAxial_ChB_kN) + (0.50 * rTMR_ChuckAx_Prev);
ELSIF (NOT bTMR_ChuckAx_FltC) THEN
    iTMR_ChuckAx_Mode := 1; (* Critical 1oo1: ChC Only *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := FALSE;
    rTMR_ChuckAx_Voted := (0.50 * rChuckAxial_ChC_kN) + (0.50 * rTMR_ChuckAx_Prev);
ELSE
    iTMR_ChuckAx_Mode := 0; (* 0oo3 Total Triad Loss: Safe Fallback Hold *)
    bTMR_ChuckAx_Degraded := TRUE;
    bTMR_ChuckAx_AllLost := TRUE;
    rTMR_ChuckAx_Voted := 1.8500;
END_IF;

(* --- TMR 2oo3 Triad: Under-Cover CO2 / N2 / Steam-Vac Manifold Pressure [bar] --- *)
rTMR_GasPress_Tol := 0.0600; (* Discrepancy threshold [bar] *)
(* Step 1: Hardware health + physical range plausibility gating [0.00 .. 4.00 bar] *)
IF (NOT bGassingPress_ChA_OK) OR (rGassingPress_ChA_bar < 0.0000) OR (rGassingPress_ChA_bar > 4.0000) THEN
    bTMR_GasPress_FltA := TRUE;
ELSE
    bTMR_GasPress_FltA := FALSE;
END_IF;
IF (NOT bGassingPress_ChB_OK) OR (rGassingPress_ChB_bar < 0.0000) OR (rGassingPress_ChB_bar > 4.0000) THEN
    bTMR_GasPress_FltB := TRUE;
ELSE
    bTMR_GasPress_FltB := FALSE;
END_IF;
IF (NOT bGassingPress_ChC_OK) OR (rGassingPress_ChC_bar < 0.0000) OR (rGassingPress_ChC_bar > 4.0000) THEN
    bTMR_GasPress_FltC := TRUE;
ELSE
    bTMR_GasPress_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 40.0 [ms] persistency *)
IF (NOT bTMR_GasPress_FltA) AND (NOT bTMR_GasPress_FltB) THEN
    IF ABS(rGassingPress_ChA_bar - rGassingPress_ChB_bar) > rTMR_GasPress_Tol THEN
        rTMR_GasPress_TimerAB_ms := rTMR_GasPress_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_GasPress_TimerAB_ms > 0.0 THEN
            rTMR_GasPress_TimerAB_ms := MAX(0.0, rTMR_GasPress_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_GasPress_TimerAB_ms := 40.0;
END_IF;

IF (NOT bTMR_GasPress_FltB) AND (NOT bTMR_GasPress_FltC) THEN
    IF ABS(rGassingPress_ChB_bar - rGassingPress_ChC_bar) > rTMR_GasPress_Tol THEN
        rTMR_GasPress_TimerBC_ms := rTMR_GasPress_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_GasPress_TimerBC_ms > 0.0 THEN
            rTMR_GasPress_TimerBC_ms := MAX(0.0, rTMR_GasPress_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_GasPress_TimerBC_ms := 40.0;
END_IF;

IF (NOT bTMR_GasPress_FltA) AND (NOT bTMR_GasPress_FltC) THEN
    IF ABS(rGassingPress_ChA_bar - rGassingPress_ChC_bar) > rTMR_GasPress_Tol THEN
        rTMR_GasPress_TimerAC_ms := rTMR_GasPress_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_GasPress_TimerAC_ms > 0.0 THEN
            rTMR_GasPress_TimerAC_ms := MAX(0.0, rTMR_GasPress_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_GasPress_TimerAC_ms := 40.0;
END_IF;

(* Step 3: Isolate single-channel drift fault via cross-pair agreement *)
IF (rTMR_GasPress_TimerAB_ms >= 40.0) AND (rTMR_GasPress_TimerAC_ms >= 40.0) AND (rTMR_GasPress_TimerBC_ms < 40.0) THEN
    bTMR_GasPress_FltA := TRUE;
END_IF;
IF (rTMR_GasPress_TimerAB_ms >= 40.0) AND (rTMR_GasPress_TimerBC_ms >= 40.0) AND (rTMR_GasPress_TimerAC_ms < 40.0) THEN
    bTMR_GasPress_FltB := TRUE;
END_IF;
IF (rTMR_GasPress_TimerAC_ms >= 40.0) AND (rTMR_GasPress_TimerBC_ms >= 40.0) AND (rTMR_GasPress_TimerAB_ms < 40.0) THEN
    bTMR_GasPress_FltC := TRUE;
END_IF;

(* Step 4: 2oo3 Median Selection & Bumpless Degradation (2oo3 -> 1oo2 -> 1oo1 -> Safe Hold) *)
rTMR_GasPress_Prev := rTMR_GasPress_Voted;
IF (NOT bTMR_GasPress_FltA) AND (NOT bTMR_GasPress_FltB) AND (NOT bTMR_GasPress_FltC) THEN
    iTMR_GasPress_Mode := 3; (* Full 2oo3 TMR Active *)
    bTMR_GasPress_Degraded := FALSE;
    bTMR_GasPress_AllLost := FALSE;
    (* Exact 3-input median filter for outlier rejection *)
    IF ((rGassingPress_ChA_bar >= rGassingPress_ChB_bar) AND (rGassingPress_ChA_bar <= rGassingPress_ChC_bar)) OR ((rGassingPress_ChA_bar <= rGassingPress_ChB_bar) AND (rGassingPress_ChA_bar >= rGassingPress_ChC_bar)) THEN
        rTempA := rGassingPress_ChA_bar;
    ELSIF ((rGassingPress_ChB_bar >= rGassingPress_ChA_bar) AND (rGassingPress_ChB_bar <= rGassingPress_ChC_bar)) OR ((rGassingPress_ChB_bar <= rGassingPress_ChA_bar) AND (rGassingPress_ChB_bar >= rGassingPress_ChC_bar)) THEN
        rTempA := rGassingPress_ChB_bar;
    ELSE
        rTempA := rGassingPress_ChC_bar;
    END_IF;
    rTMR_GasPress_Voted := (0.60 * rTempA) + (0.20 * ((rGassingPress_ChA_bar + rGassingPress_ChB_bar + rGassingPress_ChC_bar - rTempA) / 2.0)) + (0.20 * rTMR_GasPress_Prev);
ELSIF (NOT bTMR_GasPress_FltA) AND (NOT bTMR_GasPress_FltB) THEN
    iTMR_GasPress_Mode := 2; (* Degraded 1oo2: ChA & ChB *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := FALSE;
    IF rTMR_GasPress_TimerAB_ms < 40.0 THEN
        rTempA := 0.5 * (rGassingPress_ChA_bar + rGassingPress_ChB_bar);
        rTMR_GasPress_Voted := (0.75 * rTempA) + (0.25 * rTMR_GasPress_Prev);
    ELSE
        IF ABS(rGassingPress_ChA_bar - rTMR_GasPress_Prev) <= ABS(rGassingPress_ChB_bar - rTMR_GasPress_Prev) THEN
            rTMR_GasPress_Voted := (0.70 * rGassingPress_ChA_bar) + (0.30 * rTMR_GasPress_Prev);
        ELSE
            rTMR_GasPress_Voted := (0.70 * rGassingPress_ChB_bar) + (0.30 * rTMR_GasPress_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_GasPress_FltB) AND (NOT bTMR_GasPress_FltC) THEN
    iTMR_GasPress_Mode := 2; (* Degraded 1oo2: ChB & ChC *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := FALSE;
    IF rTMR_GasPress_TimerBC_ms < 40.0 THEN
        rTempA := 0.5 * (rGassingPress_ChB_bar + rGassingPress_ChC_bar);
        rTMR_GasPress_Voted := (0.75 * rTempA) + (0.25 * rTMR_GasPress_Prev);
    ELSE
        IF ABS(rGassingPress_ChB_bar - rTMR_GasPress_Prev) <= ABS(rGassingPress_ChC_bar - rTMR_GasPress_Prev) THEN
            rTMR_GasPress_Voted := (0.70 * rGassingPress_ChB_bar) + (0.30 * rTMR_GasPress_Prev);
        ELSE
            rTMR_GasPress_Voted := (0.70 * rGassingPress_ChC_bar) + (0.30 * rTMR_GasPress_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_GasPress_FltA) AND (NOT bTMR_GasPress_FltC) THEN
    iTMR_GasPress_Mode := 2; (* Degraded 1oo2: ChA & ChC *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := FALSE;
    IF rTMR_GasPress_TimerAC_ms < 40.0 THEN
        rTempA := 0.5 * (rGassingPress_ChA_bar + rGassingPress_ChC_bar);
        rTMR_GasPress_Voted := (0.75 * rTempA) + (0.25 * rTMR_GasPress_Prev);
    ELSE
        IF ABS(rGassingPress_ChA_bar - rTMR_GasPress_Prev) <= ABS(rGassingPress_ChC_bar - rTMR_GasPress_Prev) THEN
            rTMR_GasPress_Voted := (0.70 * rGassingPress_ChA_bar) + (0.30 * rTMR_GasPress_Prev);
        ELSE
            rTMR_GasPress_Voted := (0.70 * rGassingPress_ChC_bar) + (0.30 * rTMR_GasPress_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_GasPress_FltA) THEN
    iTMR_GasPress_Mode := 1; (* Critical 1oo1: ChA Only *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := FALSE;
    rTMR_GasPress_Voted := (0.50 * rGassingPress_ChA_bar) + (0.50 * rTMR_GasPress_Prev);
ELSIF (NOT bTMR_GasPress_FltB) THEN
    iTMR_GasPress_Mode := 1; (* Critical 1oo1: ChB Only *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := FALSE;
    rTMR_GasPress_Voted := (0.50 * rGassingPress_ChB_bar) + (0.50 * rTMR_GasPress_Prev);
ELSIF (NOT bTMR_GasPress_FltC) THEN
    iTMR_GasPress_Mode := 1; (* Critical 1oo1: ChC Only *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := FALSE;
    rTMR_GasPress_Voted := (0.50 * rGassingPress_ChC_bar) + (0.50 * rTMR_GasPress_Prev);
ELSE
    iTMR_GasPress_Mode := 0; (* 0oo3 Total Triad Loss: Safe Fallback Hold *)
    bTMR_GasPress_Degraded := TRUE;
    bTMR_GasPress_AllLost := TRUE;
    rTMR_GasPress_Voted := 0.6500;
END_IF;

(* --- TMR 2oo3 Triad: Lifter Cam In-Feed Spring Preload Force [N] --- *)
rTMR_LiftFrc_Tol := 45.0000; (* Discrepancy threshold [N] *)
(* Step 1: Hardware health + physical range plausibility gating [0.00 .. 3500.00 N] *)
IF (NOT bLifterForce_ChA_OK) OR (rLifterForce_ChA_N < 0.0000) OR (rLifterForce_ChA_N > 3500.0000) THEN
    bTMR_LiftFrc_FltA := TRUE;
ELSE
    bTMR_LiftFrc_FltA := FALSE;
END_IF;
IF (NOT bLifterForce_ChB_OK) OR (rLifterForce_ChB_N < 0.0000) OR (rLifterForce_ChB_N > 3500.0000) THEN
    bTMR_LiftFrc_FltB := TRUE;
ELSE
    bTMR_LiftFrc_FltB := FALSE;
END_IF;
IF (NOT bLifterForce_ChC_OK) OR (rLifterForce_ChC_N < 0.0000) OR (rLifterForce_ChC_N > 3500.0000) THEN
    bTMR_LiftFrc_FltC := TRUE;
ELSE
    bTMR_LiftFrc_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 30.0 [ms] persistency *)
IF (NOT bTMR_LiftFrc_FltA) AND (NOT bTMR_LiftFrc_FltB) THEN
    IF ABS(rLifterForce_ChA_N - rLifterForce_ChB_N) > rTMR_LiftFrc_Tol THEN
        rTMR_LiftFrc_TimerAB_ms := rTMR_LiftFrc_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_LiftFrc_TimerAB_ms > 0.0 THEN
            rTMR_LiftFrc_TimerAB_ms := MAX(0.0, rTMR_LiftFrc_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_LiftFrc_TimerAB_ms := 30.0;
END_IF;

IF (NOT bTMR_LiftFrc_FltB) AND (NOT bTMR_LiftFrc_FltC) THEN
    IF ABS(rLifterForce_ChB_N - rLifterForce_ChC_N) > rTMR_LiftFrc_Tol THEN
        rTMR_LiftFrc_TimerBC_ms := rTMR_LiftFrc_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_LiftFrc_TimerBC_ms > 0.0 THEN
            rTMR_LiftFrc_TimerBC_ms := MAX(0.0, rTMR_LiftFrc_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_LiftFrc_TimerBC_ms := 30.0;
END_IF;

IF (NOT bTMR_LiftFrc_FltA) AND (NOT bTMR_LiftFrc_FltC) THEN
    IF ABS(rLifterForce_ChA_N - rLifterForce_ChC_N) > rTMR_LiftFrc_Tol THEN
        rTMR_LiftFrc_TimerAC_ms := rTMR_LiftFrc_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_LiftFrc_TimerAC_ms > 0.0 THEN
            rTMR_LiftFrc_TimerAC_ms := MAX(0.0, rTMR_LiftFrc_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_LiftFrc_TimerAC_ms := 30.0;
END_IF;

(* Step 3: Isolate single-channel drift fault via cross-pair agreement *)
IF (rTMR_LiftFrc_TimerAB_ms >= 30.0) AND (rTMR_LiftFrc_TimerAC_ms >= 30.0) AND (rTMR_LiftFrc_TimerBC_ms < 30.0) THEN
    bTMR_LiftFrc_FltA := TRUE;
END_IF;
IF (rTMR_LiftFrc_TimerAB_ms >= 30.0) AND (rTMR_LiftFrc_TimerBC_ms >= 30.0) AND (rTMR_LiftFrc_TimerAC_ms < 30.0) THEN
    bTMR_LiftFrc_FltB := TRUE;
END_IF;
IF (rTMR_LiftFrc_TimerAC_ms >= 30.0) AND (rTMR_LiftFrc_TimerBC_ms >= 30.0) AND (rTMR_LiftFrc_TimerAB_ms < 30.0) THEN
    bTMR_LiftFrc_FltC := TRUE;
END_IF;

(* Step 4: 2oo3 Median Selection & Bumpless Degradation (2oo3 -> 1oo2 -> 1oo1 -> Safe Hold) *)
rTMR_LiftFrc_Prev := rTMR_LiftFrc_Voted;
IF (NOT bTMR_LiftFrc_FltA) AND (NOT bTMR_LiftFrc_FltB) AND (NOT bTMR_LiftFrc_FltC) THEN
    iTMR_LiftFrc_Mode := 3; (* Full 2oo3 TMR Active *)
    bTMR_LiftFrc_Degraded := FALSE;
    bTMR_LiftFrc_AllLost := FALSE;
    (* Exact 3-input median filter for outlier rejection *)
    IF ((rLifterForce_ChA_N >= rLifterForce_ChB_N) AND (rLifterForce_ChA_N <= rLifterForce_ChC_N)) OR ((rLifterForce_ChA_N <= rLifterForce_ChB_N) AND (rLifterForce_ChA_N >= rLifterForce_ChC_N)) THEN
        rTempA := rLifterForce_ChA_N;
    ELSIF ((rLifterForce_ChB_N >= rLifterForce_ChA_N) AND (rLifterForce_ChB_N <= rLifterForce_ChC_N)) OR ((rLifterForce_ChB_N <= rLifterForce_ChA_N) AND (rLifterForce_ChB_N >= rLifterForce_ChC_N)) THEN
        rTempA := rLifterForce_ChB_N;
    ELSE
        rTempA := rLifterForce_ChC_N;
    END_IF;
    rTMR_LiftFrc_Voted := (0.60 * rTempA) + (0.20 * ((rLifterForce_ChA_N + rLifterForce_ChB_N + rLifterForce_ChC_N - rTempA) / 2.0)) + (0.20 * rTMR_LiftFrc_Prev);
ELSIF (NOT bTMR_LiftFrc_FltA) AND (NOT bTMR_LiftFrc_FltB) THEN
    iTMR_LiftFrc_Mode := 2; (* Degraded 1oo2: ChA & ChB *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := FALSE;
    IF rTMR_LiftFrc_TimerAB_ms < 30.0 THEN
        rTempA := 0.5 * (rLifterForce_ChA_N + rLifterForce_ChB_N);
        rTMR_LiftFrc_Voted := (0.75 * rTempA) + (0.25 * rTMR_LiftFrc_Prev);
    ELSE
        IF ABS(rLifterForce_ChA_N - rTMR_LiftFrc_Prev) <= ABS(rLifterForce_ChB_N - rTMR_LiftFrc_Prev) THEN
            rTMR_LiftFrc_Voted := (0.70 * rLifterForce_ChA_N) + (0.30 * rTMR_LiftFrc_Prev);
        ELSE
            rTMR_LiftFrc_Voted := (0.70 * rLifterForce_ChB_N) + (0.30 * rTMR_LiftFrc_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_LiftFrc_FltB) AND (NOT bTMR_LiftFrc_FltC) THEN
    iTMR_LiftFrc_Mode := 2; (* Degraded 1oo2: ChB & ChC *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := FALSE;
    IF rTMR_LiftFrc_TimerBC_ms < 30.0 THEN
        rTempA := 0.5 * (rLifterForce_ChB_N + rLifterForce_ChC_N);
        rTMR_LiftFrc_Voted := (0.75 * rTempA) + (0.25 * rTMR_LiftFrc_Prev);
    ELSE
        IF ABS(rLifterForce_ChB_N - rTMR_LiftFrc_Prev) <= ABS(rLifterForce_ChC_N - rTMR_LiftFrc_Prev) THEN
            rTMR_LiftFrc_Voted := (0.70 * rLifterForce_ChB_N) + (0.30 * rTMR_LiftFrc_Prev);
        ELSE
            rTMR_LiftFrc_Voted := (0.70 * rLifterForce_ChC_N) + (0.30 * rTMR_LiftFrc_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_LiftFrc_FltA) AND (NOT bTMR_LiftFrc_FltC) THEN
    iTMR_LiftFrc_Mode := 2; (* Degraded 1oo2: ChA & ChC *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := FALSE;
    IF rTMR_LiftFrc_TimerAC_ms < 30.0 THEN
        rTempA := 0.5 * (rLifterForce_ChA_N + rLifterForce_ChC_N);
        rTMR_LiftFrc_Voted := (0.75 * rTempA) + (0.25 * rTMR_LiftFrc_Prev);
    ELSE
        IF ABS(rLifterForce_ChA_N - rTMR_LiftFrc_Prev) <= ABS(rLifterForce_ChC_N - rTMR_LiftFrc_Prev) THEN
            rTMR_LiftFrc_Voted := (0.70 * rLifterForce_ChA_N) + (0.30 * rTMR_LiftFrc_Prev);
        ELSE
            rTMR_LiftFrc_Voted := (0.70 * rLifterForce_ChC_N) + (0.30 * rTMR_LiftFrc_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_LiftFrc_FltA) THEN
    iTMR_LiftFrc_Mode := 1; (* Critical 1oo1: ChA Only *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := FALSE;
    rTMR_LiftFrc_Voted := (0.50 * rLifterForce_ChA_N) + (0.50 * rTMR_LiftFrc_Prev);
ELSIF (NOT bTMR_LiftFrc_FltB) THEN
    iTMR_LiftFrc_Mode := 1; (* Critical 1oo1: ChB Only *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := FALSE;
    rTMR_LiftFrc_Voted := (0.50 * rLifterForce_ChB_N) + (0.50 * rTMR_LiftFrc_Prev);
ELSIF (NOT bTMR_LiftFrc_FltC) THEN
    iTMR_LiftFrc_Mode := 1; (* Critical 1oo1: ChC Only *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := FALSE;
    rTMR_LiftFrc_Voted := (0.50 * rLifterForce_ChC_N) + (0.50 * rTMR_LiftFrc_Prev);
ELSE
    iTMR_LiftFrc_Mode := 0; (* 0oo3 Total Triad Loss: Safe Fallback Hold *)
    bTMR_LiftFrc_Degraded := TRUE;
    bTMR_LiftFrc_AllLost := TRUE;
    rTMR_LiftFrc_Voted := 1150.0000;
END_IF;

(* --- TMR 2oo3 Triad: Turret Gearbox & Main Spindle Lubrication Oil Temp [degC] --- *)
rTMR_OilTemp_Tol := 3.0000; (* Discrepancy threshold [degC] *)
(* Step 1: Hardware health + physical range plausibility gating [-10.00 .. 130.00 degC] *)
IF (NOT bOilTemp_ChA_OK) OR (rOilTemp_ChA_degC < -10.0000) OR (rOilTemp_ChA_degC > 130.0000) THEN
    bTMR_OilTemp_FltA := TRUE;
ELSE
    bTMR_OilTemp_FltA := FALSE;
END_IF;
IF (NOT bOilTemp_ChB_OK) OR (rOilTemp_ChB_degC < -10.0000) OR (rOilTemp_ChB_degC > 130.0000) THEN
    bTMR_OilTemp_FltB := TRUE;
ELSE
    bTMR_OilTemp_FltB := FALSE;
END_IF;
IF (NOT bOilTemp_ChC_OK) OR (rOilTemp_ChC_degC < -10.0000) OR (rOilTemp_ChC_degC > 130.0000) THEN
    bTMR_OilTemp_FltC := TRUE;
ELSE
    bTMR_OilTemp_FltC := FALSE;
END_IF;

(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with 250.0 [ms] persistency *)
IF (NOT bTMR_OilTemp_FltA) AND (NOT bTMR_OilTemp_FltB) THEN
    IF ABS(rOilTemp_ChA_degC - rOilTemp_ChB_degC) > rTMR_OilTemp_Tol THEN
        rTMR_OilTemp_TimerAB_ms := rTMR_OilTemp_TimerAB_ms + rScanTime_ms;
    ELSE
        IF rTMR_OilTemp_TimerAB_ms > 0.0 THEN
            rTMR_OilTemp_TimerAB_ms := MAX(0.0, rTMR_OilTemp_TimerAB_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_OilTemp_TimerAB_ms := 250.0;
END_IF;

IF (NOT bTMR_OilTemp_FltB) AND (NOT bTMR_OilTemp_FltC) THEN
    IF ABS(rOilTemp_ChB_degC - rOilTemp_ChC_degC) > rTMR_OilTemp_Tol THEN
        rTMR_OilTemp_TimerBC_ms := rTMR_OilTemp_TimerBC_ms + rScanTime_ms;
    ELSE
        IF rTMR_OilTemp_TimerBC_ms > 0.0 THEN
            rTMR_OilTemp_TimerBC_ms := MAX(0.0, rTMR_OilTemp_TimerBC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_OilTemp_TimerBC_ms := 250.0;
END_IF;

IF (NOT bTMR_OilTemp_FltA) AND (NOT bTMR_OilTemp_FltC) THEN
    IF ABS(rOilTemp_ChA_degC - rOilTemp_ChC_degC) > rTMR_OilTemp_Tol THEN
        rTMR_OilTemp_TimerAC_ms := rTMR_OilTemp_TimerAC_ms + rScanTime_ms;
    ELSE
        IF rTMR_OilTemp_TimerAC_ms > 0.0 THEN
            rTMR_OilTemp_TimerAC_ms := MAX(0.0, rTMR_OilTemp_TimerAC_ms - (2.0 * rScanTime_ms));
        END_IF;
    END_IF;
ELSE
    rTMR_OilTemp_TimerAC_ms := 250.0;
END_IF;

(* Step 3: Isolate single-channel drift fault via cross-pair agreement *)
IF (rTMR_OilTemp_TimerAB_ms >= 250.0) AND (rTMR_OilTemp_TimerAC_ms >= 250.0) AND (rTMR_OilTemp_TimerBC_ms < 250.0) THEN
    bTMR_OilTemp_FltA := TRUE;
END_IF;
IF (rTMR_OilTemp_TimerAB_ms >= 250.0) AND (rTMR_OilTemp_TimerBC_ms >= 250.0) AND (rTMR_OilTemp_TimerAC_ms < 250.0) THEN
    bTMR_OilTemp_FltB := TRUE;
END_IF;
IF (rTMR_OilTemp_TimerAC_ms >= 250.0) AND (rTMR_OilTemp_TimerBC_ms >= 250.0) AND (rTMR_OilTemp_TimerAB_ms < 250.0) THEN
    bTMR_OilTemp_FltC := TRUE;
END_IF;

(* Step 4: 2oo3 Median Selection & Bumpless Degradation (2oo3 -> 1oo2 -> 1oo1 -> Safe Hold) *)
rTMR_OilTemp_Prev := rTMR_OilTemp_Voted;
IF (NOT bTMR_OilTemp_FltA) AND (NOT bTMR_OilTemp_FltB) AND (NOT bTMR_OilTemp_FltC) THEN
    iTMR_OilTemp_Mode := 3; (* Full 2oo3 TMR Active *)
    bTMR_OilTemp_Degraded := FALSE;
    bTMR_OilTemp_AllLost := FALSE;
    (* Exact 3-input median filter for outlier rejection *)
    IF ((rOilTemp_ChA_degC >= rOilTemp_ChB_degC) AND (rOilTemp_ChA_degC <= rOilTemp_ChC_degC)) OR ((rOilTemp_ChA_degC <= rOilTemp_ChB_degC) AND (rOilTemp_ChA_degC >= rOilTemp_ChC_degC)) THEN
        rTempA := rOilTemp_ChA_degC;
    ELSIF ((rOilTemp_ChB_degC >= rOilTemp_ChA_degC) AND (rOilTemp_ChB_degC <= rOilTemp_ChC_degC)) OR ((rOilTemp_ChB_degC <= rOilTemp_ChA_degC) AND (rOilTemp_ChB_degC >= rOilTemp_ChC_degC)) THEN
        rTempA := rOilTemp_ChB_degC;
    ELSE
        rTempA := rOilTemp_ChC_degC;
    END_IF;
    rTMR_OilTemp_Voted := (0.60 * rTempA) + (0.20 * ((rOilTemp_ChA_degC + rOilTemp_ChB_degC + rOilTemp_ChC_degC - rTempA) / 2.0)) + (0.20 * rTMR_OilTemp_Prev);
ELSIF (NOT bTMR_OilTemp_FltA) AND (NOT bTMR_OilTemp_FltB) THEN
    iTMR_OilTemp_Mode := 2; (* Degraded 1oo2: ChA & ChB *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := FALSE;
    IF rTMR_OilTemp_TimerAB_ms < 250.0 THEN
        rTempA := 0.5 * (rOilTemp_ChA_degC + rOilTemp_ChB_degC);
        rTMR_OilTemp_Voted := (0.75 * rTempA) + (0.25 * rTMR_OilTemp_Prev);
    ELSE
        IF ABS(rOilTemp_ChA_degC - rTMR_OilTemp_Prev) <= ABS(rOilTemp_ChB_degC - rTMR_OilTemp_Prev) THEN
            rTMR_OilTemp_Voted := (0.70 * rOilTemp_ChA_degC) + (0.30 * rTMR_OilTemp_Prev);
        ELSE
            rTMR_OilTemp_Voted := (0.70 * rOilTemp_ChB_degC) + (0.30 * rTMR_OilTemp_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_OilTemp_FltB) AND (NOT bTMR_OilTemp_FltC) THEN
    iTMR_OilTemp_Mode := 2; (* Degraded 1oo2: ChB & ChC *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := FALSE;
    IF rTMR_OilTemp_TimerBC_ms < 250.0 THEN
        rTempA := 0.5 * (rOilTemp_ChB_degC + rOilTemp_ChC_degC);
        rTMR_OilTemp_Voted := (0.75 * rTempA) + (0.25 * rTMR_OilTemp_Prev);
    ELSE
        IF ABS(rOilTemp_ChB_degC - rTMR_OilTemp_Prev) <= ABS(rOilTemp_ChC_degC - rTMR_OilTemp_Prev) THEN
            rTMR_OilTemp_Voted := (0.70 * rOilTemp_ChB_degC) + (0.30 * rTMR_OilTemp_Prev);
        ELSE
            rTMR_OilTemp_Voted := (0.70 * rOilTemp_ChC_degC) + (0.30 * rTMR_OilTemp_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_OilTemp_FltA) AND (NOT bTMR_OilTemp_FltC) THEN
    iTMR_OilTemp_Mode := 2; (* Degraded 1oo2: ChA & ChC *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := FALSE;
    IF rTMR_OilTemp_TimerAC_ms < 250.0 THEN
        rTempA := 0.5 * (rOilTemp_ChA_degC + rOilTemp_ChC_degC);
        rTMR_OilTemp_Voted := (0.75 * rTempA) + (0.25 * rTMR_OilTemp_Prev);
    ELSE
        IF ABS(rOilTemp_ChA_degC - rTMR_OilTemp_Prev) <= ABS(rOilTemp_ChC_degC - rTMR_OilTemp_Prev) THEN
            rTMR_OilTemp_Voted := (0.70 * rOilTemp_ChA_degC) + (0.30 * rTMR_OilTemp_Prev);
        ELSE
            rTMR_OilTemp_Voted := (0.70 * rOilTemp_ChC_degC) + (0.30 * rTMR_OilTemp_Prev);
        END_IF;
    END_IF;
ELSIF (NOT bTMR_OilTemp_FltA) THEN
    iTMR_OilTemp_Mode := 1; (* Critical 1oo1: ChA Only *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := FALSE;
    rTMR_OilTemp_Voted := (0.50 * rOilTemp_ChA_degC) + (0.50 * rTMR_OilTemp_Prev);
ELSIF (NOT bTMR_OilTemp_FltB) THEN
    iTMR_OilTemp_Mode := 1; (* Critical 1oo1: ChB Only *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := FALSE;
    rTMR_OilTemp_Voted := (0.50 * rOilTemp_ChB_degC) + (0.50 * rTMR_OilTemp_Prev);
ELSIF (NOT bTMR_OilTemp_FltC) THEN
    iTMR_OilTemp_Mode := 1; (* Critical 1oo1: ChC Only *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := FALSE;
    rTMR_OilTemp_Voted := (0.50 * rOilTemp_ChC_degC) + (0.50 * rTMR_OilTemp_Prev);
ELSE
    iTMR_OilTemp_Mode := 0; (* 0oo3 Total Triad Loss: Safe Fallback Hold *)
    bTMR_OilTemp_Degraded := TRUE;
    bTMR_OilTemp_AllLost := TRUE;
    rTMR_OilTemp_Voted := 45.0000;
END_IF;

(* --- Derived Turret Throughput [cans/min] & Revolution Wrap Counter --- *)
rOutVotedTurretSpeed_rpm  := rTMR_TurretSpd_Voted;
rOutVotedGassingPress_bar := rTMR_GasPress_Voted;
rOutVotedChuckAxial_kN    := rTMR_ChuckAx_Voted;
rEffectiveSpeed_cpm       := rTMR_TurretSpd_Voted * 12.0; (* 12 heads/rev -> 166.67 rpm = 2,000 cans/min *)
rOutActualThroughput_cpm  := rEffectiveSpeed_cpm;

IF (rPrevTurretAngle_deg > 300.0) AND (rTurretAngle_deg < 60.0) THEN
    udiRevolutionCount := udiRevolutionCount + 1;
END_IF;
rPrevTurretAngle_deg := rTurretAngle_deg;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES 8x8 STATE-SPACE & <1 ms 12-HEAD PIEZO OBSERVER     *)
(* ============================================================================ *)
(* --- 2.1 One-Time Discrete State-Space Matrices Initialization (Ts = 1 ms) --- *)
IF bSysFirstScan OR (NOT bObsInitialized) THEN
    (* Initialize A_mat [8x8], B_mat [8x4], C_mat [6x8], D_mat [6x4], L_obs [8x6] *)
    A_mat[1, 1] := 0.99650;
    A_mat[1, 2] := 0.00000;
    A_mat[1, 3] := -0.00040;
    A_mat[1, 4] := -0.00030;
    A_mat[1, 5] := 0.00000;
    A_mat[1, 6] := 0.00000;
    A_mat[1, 7] := -0.00010;
    A_mat[1, 8] := -0.00020;
    A_mat[2, 1] := 0.05730;
    A_mat[2, 2] := 0.98800;
    A_mat[2, 3] := 0.00000;
    A_mat[2, 4] := 0.00000;
    A_mat[2, 5] := 0.00000;
    A_mat[2, 6] := 0.00000;
    A_mat[2, 7] := 0.00000;
    A_mat[2, 8] := 0.00010;
    A_mat[3, 1] := 0.00120;
    A_mat[3, 2] := 0.00000;
    A_mat[3, 3] := 0.94200;
    A_mat[3, 4] := -0.01400;
    A_mat[3, 5] := 0.00000;
    A_mat[3, 6] := 0.00000;
    A_mat[3, 7] := 0.00180;
    A_mat[3, 8] := 0.00250;
    A_mat[4, 1] := 0.00080;
    A_mat[4, 2] := 0.00000;
    A_mat[4, 3] := 0.03200;
    A_mat[4, 4] := 0.93500;
    A_mat[4, 5] := 0.00000;
    A_mat[4, 6] := 0.00000;
    A_mat[4, 7] := 0.00240;
    A_mat[4, 8] := 0.00310;
    A_mat[5, 1] := -0.00030;
    A_mat[5, 2] := 0.00000;
    A_mat[5, 3] := 0.00000;
    A_mat[5, 4] := 0.00000;
    A_mat[5, 5] := 0.96800;
    A_mat[5, 6] := 0.00000;
    A_mat[5, 7] := 0.00000;
    A_mat[5, 8] := 0.00040;
    A_mat[6, 1] := 0.00050;
    A_mat[6, 2] := 0.00000;
    A_mat[6, 3] := 0.00000;
    A_mat[6, 4] := 0.00000;
    A_mat[6, 5] := -0.02850;
    A_mat[6, 6] := 0.97400;
    A_mat[6, 7] := 0.00000;
    A_mat[6, 8] := 0.00000;
    A_mat[7, 1] := 0.00400;
    A_mat[7, 2] := 0.00000;
    A_mat[7, 3] := -0.01100;
    A_mat[7, 4] := -0.01500;
    A_mat[7, 5] := 0.00800;
    A_mat[7, 6] := 0.00000;
    A_mat[7, 7] := 0.96100;
    A_mat[7, 8] := -0.00150;
    A_mat[8, 1] := 0.00040;
    A_mat[8, 2] := 0.00000;
    A_mat[8, 3] := 0.00010;
    A_mat[8, 4] := 0.00020;
    A_mat[8, 5] := 0.00000;
    A_mat[8, 6] := 0.00000;
    A_mat[8, 7] := 0.00000;
    A_mat[8, 8] := 0.99920;
    B_mat[1, 1] := 0.00380;
    B_mat[1, 2] := 0.00000;
    B_mat[1, 3] := 0.00000;
    B_mat[1, 4] := 0.00000;
    B_mat[2, 1] := 0.00020;
    B_mat[2, 2] := 0.00000;
    B_mat[2, 3] := 0.00000;
    B_mat[2, 4] := 0.00000;
    B_mat[3, 1] := 0.00000;
    B_mat[3, 2] := 0.05400;
    B_mat[3, 3] := 0.00000;
    B_mat[3, 4] := 0.00120;
    B_mat[4, 1] := 0.00000;
    B_mat[4, 2] := 0.06800;
    B_mat[4, 3] := 0.00000;
    B_mat[4, 4] := 0.00350;
    B_mat[5, 1] := 0.00000;
    B_mat[5, 2] := 0.00000;
    B_mat[5, 3] := 0.01950;
    B_mat[5, 4] := 0.00000;
    B_mat[6, 1] := 0.00000;
    B_mat[6, 2] := 0.00000;
    B_mat[6, 3] := -0.01450;
    B_mat[6, 4] := 0.00000;
    B_mat[7, 1] := 0.00000;
    B_mat[7, 2] := -0.00200;
    B_mat[7, 3] := 0.00000;
    B_mat[7, 4] := 0.04800;
    B_mat[8, 1] := 0.00010;
    B_mat[8, 2] := 0.00000;
    B_mat[8, 3] := -0.00020;
    B_mat[8, 4] := 0.00000;
    C_mat[1, 1] := 1.00000;
    C_mat[1, 2] := 0.00000;
    C_mat[1, 3] := 0.00000;
    C_mat[1, 4] := 0.00000;
    C_mat[1, 5] := 0.00000;
    C_mat[1, 6] := 0.00000;
    C_mat[1, 7] := 0.00000;
    C_mat[1, 8] := 0.00000;
    C_mat[2, 1] := 0.00000;
    C_mat[2, 2] := 1.00000;
    C_mat[2, 3] := 0.00000;
    C_mat[2, 4] := 0.00000;
    C_mat[2, 5] := 0.00000;
    C_mat[2, 6] := 0.00000;
    C_mat[2, 7] := 0.00000;
    C_mat[2, 8] := 0.00000;
    C_mat[3, 1] := 0.00000;
    C_mat[3, 2] := 0.00000;
    C_mat[3, 3] := 0.02900;
    C_mat[3, 4] := 0.00150;
    C_mat[3, 5] := 0.00000;
    C_mat[3, 6] := 0.00000;
    C_mat[3, 7] := 0.00040;
    C_mat[3, 8] := 0.00000;
    C_mat[4, 1] := 0.00000;
    C_mat[4, 2] := 0.00000;
    C_mat[4, 3] := 0.00350;
    C_mat[4, 4] := 0.04100;
    C_mat[4, 5] := 0.00000;
    C_mat[4, 6] := 0.00000;
    C_mat[4, 7] := 0.00060;
    C_mat[4, 8] := 0.00000;
    C_mat[5, 1] := 0.00000;
    C_mat[5, 2] := 0.00000;
    C_mat[5, 3] := 0.00000;
    C_mat[5, 4] := 0.00000;
    C_mat[5, 5] := 1.00000;
    C_mat[5, 6] := 0.00000;
    C_mat[5, 7] := 0.00000;
    C_mat[5, 8] := 0.00000;
    C_mat[6, 1] := 0.00000;
    C_mat[6, 2] := 0.00000;
    C_mat[6, 3] := 0.00000;
    C_mat[6, 4] := 0.00000;
    C_mat[6, 5] := 0.00000;
    C_mat[6, 6] := 1.00000;
    C_mat[6, 7] := 0.00000;
    C_mat[6, 8] := 0.00000;
    D_mat[1, 1] := 0.00000;
    D_mat[1, 2] := 0.00000;
    D_mat[1, 3] := 0.00000;
    D_mat[1, 4] := 0.00000;
    D_mat[2, 1] := 0.00000;
    D_mat[2, 2] := 0.00000;
    D_mat[2, 3] := 0.00000;
    D_mat[2, 4] := 0.00000;
    D_mat[3, 1] := 0.00000;
    D_mat[3, 2] := 0.00150;
    D_mat[3, 3] := 0.00000;
    D_mat[3, 4] := 0.00020;
    D_mat[4, 1] := 0.00000;
    D_mat[4, 2] := 0.00220;
    D_mat[4, 3] := 0.00000;
    D_mat[4, 4] := 0.00040;
    D_mat[5, 1] := 0.00000;
    D_mat[5, 2] := 0.00000;
    D_mat[5, 3] := 0.00400;
    D_mat[5, 4] := 0.00000;
    D_mat[6, 1] := 0.00000;
    D_mat[6, 2] := 0.00000;
    D_mat[6, 3] := 0.00000;
    D_mat[6, 4] := 0.00000;
    L_obs[1, 1] := 0.28000;
    L_obs[1, 2] := 0.01200;
    L_obs[1, 3] := -0.00400;
    L_obs[1, 4] := -0.00300;
    L_obs[1, 5] := 0.00000;
    L_obs[1, 6] := 0.00000;
    L_obs[2, 1] := 0.01500;
    L_obs[2, 2] := 0.34000;
    L_obs[2, 3] := 0.00000;
    L_obs[2, 4] := 0.00000;
    L_obs[2, 5] := 0.00000;
    L_obs[2, 6] := 0.00000;
    L_obs[3, 1] := 0.00200;
    L_obs[3, 2] := 0.00000;
    L_obs[3, 3] := 0.42000;
    L_obs[3, 4] := 0.04500;
    L_obs[3, 5] := 0.00000;
    L_obs[3, 6] := 0.00000;
    L_obs[4, 1] := 0.00150;
    L_obs[4, 2] := 0.00000;
    L_obs[4, 3] := 0.03500;
    L_obs[4, 4] := 0.46000;
    L_obs[4, 5] := 0.00000;
    L_obs[4, 6] := 0.00000;
    L_obs[5, 1] := 0.00000;
    L_obs[5, 2] := 0.00000;
    L_obs[5, 3] := 0.00000;
    L_obs[5, 4] := 0.00000;
    L_obs[5, 5] := 0.38000;
    L_obs[5, 6] := -0.01800;
    L_obs[6, 1] := 0.00000;
    L_obs[6, 2] := 0.00000;
    L_obs[6, 3] := 0.00000;
    L_obs[6, 4] := 0.00000;
    L_obs[6, 5] := -0.02400;
    L_obs[6, 6] := 0.32000;
    L_obs[7, 1] := 0.00500;
    L_obs[7, 2] := 0.00000;
    L_obs[7, 3] := 0.08500;
    L_obs[7, 4] := 0.11000;
    L_obs[7, 5] := 0.01200;
    L_obs[7, 6] := 0.00000;
    L_obs[8, 1] := 0.00120;
    L_obs[8, 2] := 0.00000;
    L_obs[8, 3] := 0.00400;
    L_obs[8, 4] := 0.00600;
    L_obs[8, 5] := 0.00000;
    L_obs[8, 6] := 0.00000;
    (* Initialize state vector x_state[1..8] at safe nominal equilibrium *)
    x_state[1] := rTMR_TurretSpd_Voted * 0.104719755; (* [rad/s] *)
    x_state[2] := 0.0; (* Sync phase error [deg] *)
    x_state[3] := 45.0; (* 1st-Op radial deflection [um] *)
    x_state[4] := 55.0; (* 2nd-Op contact pressure [MPa] *)
    x_state[5] := rTMR_GasPress_Voted; (* Under-cover gassing [bar] *)
    x_state[6] := rHeadspaceO2Sensor_pct; (* Headspace O2 [%] *)
    x_state[7] := rTMR_LiftFrc_Voted; (* Lifter spring load [N] *)
    x_state[8] := rTMR_OilTemp_Voted; (* Thermal state [deg C] *)
    bObsInitialized := TRUE;
END_IF;

(* --- 2.2 Speed-Dependent Gain Scheduling of State Transition Matrix A_mat --- *)
(* Viscous shear damping and centrifugal chuck roll stiffness scale with turret speed *)
rTempA := LIMIT(0.0, rTMR_TurretSpd_Voted / 166.6667, 1.25); (* Normalized speed ratio [0..1.25] *)
A_mat[1, 1] := 0.9945 + (0.0025 * rTempA);
A_mat[2, 1] := 0.0573 * (0.5 + 0.5 * rTempA);
A_mat[3, 3] := 0.9380 + (0.0080 * rTempA);
A_mat[4, 4] := 0.9310 + (0.0090 * rTempA);
A_mat[8, 1] := 0.0002 + (0.0003 * rTempA);

(* --- 2.3 High-Frequency (<1 ms) 12-Head Piezo Dynamic Force & Seam Geometry Observer --- *)
(* Compute instantaneous cam phase for each of the 12 seaming heads separated by 30.0 deg *)
(* Adjust IIR low-pass piezo filter alpha dynamically with sub-cycle oversampling ratio *)
rPiezoFilterAlpha := LIMIT(0.15, rSubCyclePiezo_ms / (rSubCyclePiezo_ms + 0.35), 0.85);
bAnyHeadCapturedThisScan := FALSE;

(* Head 01: Cam Angular Offset = 0.0 [deg] *)
rH01_CamPhaseLocal_deg := rTurretAngle_deg + 0.0;
IF rH01_CamPhaseLocal_deg >= 360.0 THEN
    rH01_CamPhaseLocal_deg := rH01_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 01: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH01_Op1Filt_kN := (rPiezoFilterAlpha * rH01_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH01_Op1Filt_kN);
rH01_Op2Filt_kN := (rPiezoFilterAlpha * rH01_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH01_Op2Filt_kN);
rH01_AxialFilt_kN := (0.25 * rH01_PiezoAxialLoad_kN) + (0.75 * rH01_AxialFilt_kN);

(* Head 01: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH01_CamPhaseLocal_deg >= 15.0) AND (rH01_CamPhaseLocal_deg <= 145.0) AND bH01_CanDetected THEN
    bH01_InOp1Zone := TRUE;
    bH01_CycleCaptured := FALSE;
    IF rH01_Op1Filt_kN > rH01_Op1PeakHold_kN THEN
        rH01_Op1PeakHold_kN := rH01_Op1Filt_kN;
    END_IF;
ELSE
    bH01_InOp1Zone := FALSE;
END_IF;

IF (rH01_CamPhaseLocal_deg >= 155.0) AND (rH01_CamPhaseLocal_deg <= 290.0) AND bH01_CanDetected THEN
    bH01_InOp2Zone := TRUE;
    IF rH01_Op2Filt_kN > rH01_Op2PeakHold_kN THEN
        rH01_Op2PeakHold_kN := rH01_Op2Filt_kN;
    END_IF;
ELSE
    IF bH01_InOp2Zone AND (rH01_CamPhaseLocal_deg > 290.0) THEN
        (* Head 01 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH01_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH01_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH01_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH01_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH01_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH01_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH01_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH01_RollCamPos_um) - rH01_ThermalDrift_um;
        rH01_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH01_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH01_EstOverlap_um   := (rH01_EstBodyHook_um + rH01_EstCoverHook_um + 220.0) - (rH01_EstSeamThick_um * 1.92);
        rH01_EstFreeSpace_pct := LIMIT(2.0, ((rH01_EstSeamThick_um - 910.0) / MAX(100.0, rH01_EstSeamThick_um)) * 100.0, 45.0);
        rH01_WrinkleIndex := LIMIT(0.0, (2.35 - rH01_Op2PeakHold_kN) * 4.5 + (rH01_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH01_EstSeamThick_um;
        rLastCapturedOverlap_um := rH01_EstOverlap_um;
        rLastCapturedOp2_kN := rH01_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH01_IntegTrim_um := LIMIT(-35.0, rH01_IntegTrim_um + (0.045 * (rH01_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH01_InOp2Zone := FALSE;
END_IF;

IF (rH01_CamPhaseLocal_deg < 10.0) THEN
    rH01_Op1PeakHold_kN := 0.0;
    rH01_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 02: Cam Angular Offset = 30.0 [deg] *)
rH02_CamPhaseLocal_deg := rTurretAngle_deg + 30.0;
IF rH02_CamPhaseLocal_deg >= 360.0 THEN
    rH02_CamPhaseLocal_deg := rH02_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 02: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH02_Op1Filt_kN := (rPiezoFilterAlpha * rH02_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH02_Op1Filt_kN);
rH02_Op2Filt_kN := (rPiezoFilterAlpha * rH02_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH02_Op2Filt_kN);
rH02_AxialFilt_kN := (0.25 * rH02_PiezoAxialLoad_kN) + (0.75 * rH02_AxialFilt_kN);

(* Head 02: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH02_CamPhaseLocal_deg >= 15.0) AND (rH02_CamPhaseLocal_deg <= 145.0) AND bH02_CanDetected THEN
    bH02_InOp1Zone := TRUE;
    bH02_CycleCaptured := FALSE;
    IF rH02_Op1Filt_kN > rH02_Op1PeakHold_kN THEN
        rH02_Op1PeakHold_kN := rH02_Op1Filt_kN;
    END_IF;
ELSE
    bH02_InOp1Zone := FALSE;
END_IF;

IF (rH02_CamPhaseLocal_deg >= 155.0) AND (rH02_CamPhaseLocal_deg <= 290.0) AND bH02_CanDetected THEN
    bH02_InOp2Zone := TRUE;
    IF rH02_Op2Filt_kN > rH02_Op2PeakHold_kN THEN
        rH02_Op2PeakHold_kN := rH02_Op2Filt_kN;
    END_IF;
ELSE
    IF bH02_InOp2Zone AND (rH02_CamPhaseLocal_deg > 290.0) THEN
        (* Head 02 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH02_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH02_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH02_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH02_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH02_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH02_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH02_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH02_RollCamPos_um) - rH02_ThermalDrift_um;
        rH02_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH02_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH02_EstOverlap_um   := (rH02_EstBodyHook_um + rH02_EstCoverHook_um + 220.0) - (rH02_EstSeamThick_um * 1.92);
        rH02_EstFreeSpace_pct := LIMIT(2.0, ((rH02_EstSeamThick_um - 910.0) / MAX(100.0, rH02_EstSeamThick_um)) * 100.0, 45.0);
        rH02_WrinkleIndex := LIMIT(0.0, (2.35 - rH02_Op2PeakHold_kN) * 4.5 + (rH02_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH02_EstSeamThick_um;
        rLastCapturedOverlap_um := rH02_EstOverlap_um;
        rLastCapturedOp2_kN := rH02_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH02_IntegTrim_um := LIMIT(-35.0, rH02_IntegTrim_um + (0.045 * (rH02_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH02_InOp2Zone := FALSE;
END_IF;

IF (rH02_CamPhaseLocal_deg < 10.0) THEN
    rH02_Op1PeakHold_kN := 0.0;
    rH02_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 03: Cam Angular Offset = 60.0 [deg] *)
rH03_CamPhaseLocal_deg := rTurretAngle_deg + 60.0;
IF rH03_CamPhaseLocal_deg >= 360.0 THEN
    rH03_CamPhaseLocal_deg := rH03_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 03: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH03_Op1Filt_kN := (rPiezoFilterAlpha * rH03_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH03_Op1Filt_kN);
rH03_Op2Filt_kN := (rPiezoFilterAlpha * rH03_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH03_Op2Filt_kN);
rH03_AxialFilt_kN := (0.25 * rH03_PiezoAxialLoad_kN) + (0.75 * rH03_AxialFilt_kN);

(* Head 03: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH03_CamPhaseLocal_deg >= 15.0) AND (rH03_CamPhaseLocal_deg <= 145.0) AND bH03_CanDetected THEN
    bH03_InOp1Zone := TRUE;
    bH03_CycleCaptured := FALSE;
    IF rH03_Op1Filt_kN > rH03_Op1PeakHold_kN THEN
        rH03_Op1PeakHold_kN := rH03_Op1Filt_kN;
    END_IF;
ELSE
    bH03_InOp1Zone := FALSE;
END_IF;

IF (rH03_CamPhaseLocal_deg >= 155.0) AND (rH03_CamPhaseLocal_deg <= 290.0) AND bH03_CanDetected THEN
    bH03_InOp2Zone := TRUE;
    IF rH03_Op2Filt_kN > rH03_Op2PeakHold_kN THEN
        rH03_Op2PeakHold_kN := rH03_Op2Filt_kN;
    END_IF;
ELSE
    IF bH03_InOp2Zone AND (rH03_CamPhaseLocal_deg > 290.0) THEN
        (* Head 03 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH03_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH03_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH03_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH03_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH03_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH03_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH03_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH03_RollCamPos_um) - rH03_ThermalDrift_um;
        rH03_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH03_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH03_EstOverlap_um   := (rH03_EstBodyHook_um + rH03_EstCoverHook_um + 220.0) - (rH03_EstSeamThick_um * 1.92);
        rH03_EstFreeSpace_pct := LIMIT(2.0, ((rH03_EstSeamThick_um - 910.0) / MAX(100.0, rH03_EstSeamThick_um)) * 100.0, 45.0);
        rH03_WrinkleIndex := LIMIT(0.0, (2.35 - rH03_Op2PeakHold_kN) * 4.5 + (rH03_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH03_EstSeamThick_um;
        rLastCapturedOverlap_um := rH03_EstOverlap_um;
        rLastCapturedOp2_kN := rH03_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH03_IntegTrim_um := LIMIT(-35.0, rH03_IntegTrim_um + (0.045 * (rH03_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH03_InOp2Zone := FALSE;
END_IF;

IF (rH03_CamPhaseLocal_deg < 10.0) THEN
    rH03_Op1PeakHold_kN := 0.0;
    rH03_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 04: Cam Angular Offset = 90.0 [deg] *)
rH04_CamPhaseLocal_deg := rTurretAngle_deg + 90.0;
IF rH04_CamPhaseLocal_deg >= 360.0 THEN
    rH04_CamPhaseLocal_deg := rH04_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 04: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH04_Op1Filt_kN := (rPiezoFilterAlpha * rH04_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH04_Op1Filt_kN);
rH04_Op2Filt_kN := (rPiezoFilterAlpha * rH04_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH04_Op2Filt_kN);
rH04_AxialFilt_kN := (0.25 * rH04_PiezoAxialLoad_kN) + (0.75 * rH04_AxialFilt_kN);

(* Head 04: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH04_CamPhaseLocal_deg >= 15.0) AND (rH04_CamPhaseLocal_deg <= 145.0) AND bH04_CanDetected THEN
    bH04_InOp1Zone := TRUE;
    bH04_CycleCaptured := FALSE;
    IF rH04_Op1Filt_kN > rH04_Op1PeakHold_kN THEN
        rH04_Op1PeakHold_kN := rH04_Op1Filt_kN;
    END_IF;
ELSE
    bH04_InOp1Zone := FALSE;
END_IF;

IF (rH04_CamPhaseLocal_deg >= 155.0) AND (rH04_CamPhaseLocal_deg <= 290.0) AND bH04_CanDetected THEN
    bH04_InOp2Zone := TRUE;
    IF rH04_Op2Filt_kN > rH04_Op2PeakHold_kN THEN
        rH04_Op2PeakHold_kN := rH04_Op2Filt_kN;
    END_IF;
ELSE
    IF bH04_InOp2Zone AND (rH04_CamPhaseLocal_deg > 290.0) THEN
        (* Head 04 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH04_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH04_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH04_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH04_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH04_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH04_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH04_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH04_RollCamPos_um) - rH04_ThermalDrift_um;
        rH04_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH04_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH04_EstOverlap_um   := (rH04_EstBodyHook_um + rH04_EstCoverHook_um + 220.0) - (rH04_EstSeamThick_um * 1.92);
        rH04_EstFreeSpace_pct := LIMIT(2.0, ((rH04_EstSeamThick_um - 910.0) / MAX(100.0, rH04_EstSeamThick_um)) * 100.0, 45.0);
        rH04_WrinkleIndex := LIMIT(0.0, (2.35 - rH04_Op2PeakHold_kN) * 4.5 + (rH04_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH04_EstSeamThick_um;
        rLastCapturedOverlap_um := rH04_EstOverlap_um;
        rLastCapturedOp2_kN := rH04_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH04_IntegTrim_um := LIMIT(-35.0, rH04_IntegTrim_um + (0.045 * (rH04_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH04_InOp2Zone := FALSE;
END_IF;

IF (rH04_CamPhaseLocal_deg < 10.0) THEN
    rH04_Op1PeakHold_kN := 0.0;
    rH04_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 05: Cam Angular Offset = 120.0 [deg] *)
rH05_CamPhaseLocal_deg := rTurretAngle_deg + 120.0;
IF rH05_CamPhaseLocal_deg >= 360.0 THEN
    rH05_CamPhaseLocal_deg := rH05_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 05: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH05_Op1Filt_kN := (rPiezoFilterAlpha * rH05_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH05_Op1Filt_kN);
rH05_Op2Filt_kN := (rPiezoFilterAlpha * rH05_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH05_Op2Filt_kN);
rH05_AxialFilt_kN := (0.25 * rH05_PiezoAxialLoad_kN) + (0.75 * rH05_AxialFilt_kN);

(* Head 05: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH05_CamPhaseLocal_deg >= 15.0) AND (rH05_CamPhaseLocal_deg <= 145.0) AND bH05_CanDetected THEN
    bH05_InOp1Zone := TRUE;
    bH05_CycleCaptured := FALSE;
    IF rH05_Op1Filt_kN > rH05_Op1PeakHold_kN THEN
        rH05_Op1PeakHold_kN := rH05_Op1Filt_kN;
    END_IF;
ELSE
    bH05_InOp1Zone := FALSE;
END_IF;

IF (rH05_CamPhaseLocal_deg >= 155.0) AND (rH05_CamPhaseLocal_deg <= 290.0) AND bH05_CanDetected THEN
    bH05_InOp2Zone := TRUE;
    IF rH05_Op2Filt_kN > rH05_Op2PeakHold_kN THEN
        rH05_Op2PeakHold_kN := rH05_Op2Filt_kN;
    END_IF;
ELSE
    IF bH05_InOp2Zone AND (rH05_CamPhaseLocal_deg > 290.0) THEN
        (* Head 05 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH05_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH05_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH05_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH05_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH05_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH05_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH05_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH05_RollCamPos_um) - rH05_ThermalDrift_um;
        rH05_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH05_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH05_EstOverlap_um   := (rH05_EstBodyHook_um + rH05_EstCoverHook_um + 220.0) - (rH05_EstSeamThick_um * 1.92);
        rH05_EstFreeSpace_pct := LIMIT(2.0, ((rH05_EstSeamThick_um - 910.0) / MAX(100.0, rH05_EstSeamThick_um)) * 100.0, 45.0);
        rH05_WrinkleIndex := LIMIT(0.0, (2.35 - rH05_Op2PeakHold_kN) * 4.5 + (rH05_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH05_EstSeamThick_um;
        rLastCapturedOverlap_um := rH05_EstOverlap_um;
        rLastCapturedOp2_kN := rH05_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH05_IntegTrim_um := LIMIT(-35.0, rH05_IntegTrim_um + (0.045 * (rH05_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH05_InOp2Zone := FALSE;
END_IF;

IF (rH05_CamPhaseLocal_deg < 10.0) THEN
    rH05_Op1PeakHold_kN := 0.0;
    rH05_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 06: Cam Angular Offset = 150.0 [deg] *)
rH06_CamPhaseLocal_deg := rTurretAngle_deg + 150.0;
IF rH06_CamPhaseLocal_deg >= 360.0 THEN
    rH06_CamPhaseLocal_deg := rH06_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 06: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH06_Op1Filt_kN := (rPiezoFilterAlpha * rH06_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH06_Op1Filt_kN);
rH06_Op2Filt_kN := (rPiezoFilterAlpha * rH06_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH06_Op2Filt_kN);
rH06_AxialFilt_kN := (0.25 * rH06_PiezoAxialLoad_kN) + (0.75 * rH06_AxialFilt_kN);

(* Head 06: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH06_CamPhaseLocal_deg >= 15.0) AND (rH06_CamPhaseLocal_deg <= 145.0) AND bH06_CanDetected THEN
    bH06_InOp1Zone := TRUE;
    bH06_CycleCaptured := FALSE;
    IF rH06_Op1Filt_kN > rH06_Op1PeakHold_kN THEN
        rH06_Op1PeakHold_kN := rH06_Op1Filt_kN;
    END_IF;
ELSE
    bH06_InOp1Zone := FALSE;
END_IF;

IF (rH06_CamPhaseLocal_deg >= 155.0) AND (rH06_CamPhaseLocal_deg <= 290.0) AND bH06_CanDetected THEN
    bH06_InOp2Zone := TRUE;
    IF rH06_Op2Filt_kN > rH06_Op2PeakHold_kN THEN
        rH06_Op2PeakHold_kN := rH06_Op2Filt_kN;
    END_IF;
ELSE
    IF bH06_InOp2Zone AND (rH06_CamPhaseLocal_deg > 290.0) THEN
        (* Head 06 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH06_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH06_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH06_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH06_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH06_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH06_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH06_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH06_RollCamPos_um) - rH06_ThermalDrift_um;
        rH06_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH06_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH06_EstOverlap_um   := (rH06_EstBodyHook_um + rH06_EstCoverHook_um + 220.0) - (rH06_EstSeamThick_um * 1.92);
        rH06_EstFreeSpace_pct := LIMIT(2.0, ((rH06_EstSeamThick_um - 910.0) / MAX(100.0, rH06_EstSeamThick_um)) * 100.0, 45.0);
        rH06_WrinkleIndex := LIMIT(0.0, (2.35 - rH06_Op2PeakHold_kN) * 4.5 + (rH06_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH06_EstSeamThick_um;
        rLastCapturedOverlap_um := rH06_EstOverlap_um;
        rLastCapturedOp2_kN := rH06_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH06_IntegTrim_um := LIMIT(-35.0, rH06_IntegTrim_um + (0.045 * (rH06_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH06_InOp2Zone := FALSE;
END_IF;

IF (rH06_CamPhaseLocal_deg < 10.0) THEN
    rH06_Op1PeakHold_kN := 0.0;
    rH06_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 07: Cam Angular Offset = 180.0 [deg] *)
rH07_CamPhaseLocal_deg := rTurretAngle_deg + 180.0;
IF rH07_CamPhaseLocal_deg >= 360.0 THEN
    rH07_CamPhaseLocal_deg := rH07_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 07: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH07_Op1Filt_kN := (rPiezoFilterAlpha * rH07_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH07_Op1Filt_kN);
rH07_Op2Filt_kN := (rPiezoFilterAlpha * rH07_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH07_Op2Filt_kN);
rH07_AxialFilt_kN := (0.25 * rH07_PiezoAxialLoad_kN) + (0.75 * rH07_AxialFilt_kN);

(* Head 07: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH07_CamPhaseLocal_deg >= 15.0) AND (rH07_CamPhaseLocal_deg <= 145.0) AND bH07_CanDetected THEN
    bH07_InOp1Zone := TRUE;
    bH07_CycleCaptured := FALSE;
    IF rH07_Op1Filt_kN > rH07_Op1PeakHold_kN THEN
        rH07_Op1PeakHold_kN := rH07_Op1Filt_kN;
    END_IF;
ELSE
    bH07_InOp1Zone := FALSE;
END_IF;

IF (rH07_CamPhaseLocal_deg >= 155.0) AND (rH07_CamPhaseLocal_deg <= 290.0) AND bH07_CanDetected THEN
    bH07_InOp2Zone := TRUE;
    IF rH07_Op2Filt_kN > rH07_Op2PeakHold_kN THEN
        rH07_Op2PeakHold_kN := rH07_Op2Filt_kN;
    END_IF;
ELSE
    IF bH07_InOp2Zone AND (rH07_CamPhaseLocal_deg > 290.0) THEN
        (* Head 07 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH07_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH07_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH07_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH07_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH07_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH07_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH07_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH07_RollCamPos_um) - rH07_ThermalDrift_um;
        rH07_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH07_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH07_EstOverlap_um   := (rH07_EstBodyHook_um + rH07_EstCoverHook_um + 220.0) - (rH07_EstSeamThick_um * 1.92);
        rH07_EstFreeSpace_pct := LIMIT(2.0, ((rH07_EstSeamThick_um - 910.0) / MAX(100.0, rH07_EstSeamThick_um)) * 100.0, 45.0);
        rH07_WrinkleIndex := LIMIT(0.0, (2.35 - rH07_Op2PeakHold_kN) * 4.5 + (rH07_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH07_EstSeamThick_um;
        rLastCapturedOverlap_um := rH07_EstOverlap_um;
        rLastCapturedOp2_kN := rH07_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH07_IntegTrim_um := LIMIT(-35.0, rH07_IntegTrim_um + (0.045 * (rH07_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH07_InOp2Zone := FALSE;
END_IF;

IF (rH07_CamPhaseLocal_deg < 10.0) THEN
    rH07_Op1PeakHold_kN := 0.0;
    rH07_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 08: Cam Angular Offset = 210.0 [deg] *)
rH08_CamPhaseLocal_deg := rTurretAngle_deg + 210.0;
IF rH08_CamPhaseLocal_deg >= 360.0 THEN
    rH08_CamPhaseLocal_deg := rH08_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 08: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH08_Op1Filt_kN := (rPiezoFilterAlpha * rH08_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH08_Op1Filt_kN);
rH08_Op2Filt_kN := (rPiezoFilterAlpha * rH08_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH08_Op2Filt_kN);
rH08_AxialFilt_kN := (0.25 * rH08_PiezoAxialLoad_kN) + (0.75 * rH08_AxialFilt_kN);

(* Head 08: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH08_CamPhaseLocal_deg >= 15.0) AND (rH08_CamPhaseLocal_deg <= 145.0) AND bH08_CanDetected THEN
    bH08_InOp1Zone := TRUE;
    bH08_CycleCaptured := FALSE;
    IF rH08_Op1Filt_kN > rH08_Op1PeakHold_kN THEN
        rH08_Op1PeakHold_kN := rH08_Op1Filt_kN;
    END_IF;
ELSE
    bH08_InOp1Zone := FALSE;
END_IF;

IF (rH08_CamPhaseLocal_deg >= 155.0) AND (rH08_CamPhaseLocal_deg <= 290.0) AND bH08_CanDetected THEN
    bH08_InOp2Zone := TRUE;
    IF rH08_Op2Filt_kN > rH08_Op2PeakHold_kN THEN
        rH08_Op2PeakHold_kN := rH08_Op2Filt_kN;
    END_IF;
ELSE
    IF bH08_InOp2Zone AND (rH08_CamPhaseLocal_deg > 290.0) THEN
        (* Head 08 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH08_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH08_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH08_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH08_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH08_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH08_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH08_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH08_RollCamPos_um) - rH08_ThermalDrift_um;
        rH08_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH08_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH08_EstOverlap_um   := (rH08_EstBodyHook_um + rH08_EstCoverHook_um + 220.0) - (rH08_EstSeamThick_um * 1.92);
        rH08_EstFreeSpace_pct := LIMIT(2.0, ((rH08_EstSeamThick_um - 910.0) / MAX(100.0, rH08_EstSeamThick_um)) * 100.0, 45.0);
        rH08_WrinkleIndex := LIMIT(0.0, (2.35 - rH08_Op2PeakHold_kN) * 4.5 + (rH08_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH08_EstSeamThick_um;
        rLastCapturedOverlap_um := rH08_EstOverlap_um;
        rLastCapturedOp2_kN := rH08_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH08_IntegTrim_um := LIMIT(-35.0, rH08_IntegTrim_um + (0.045 * (rH08_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH08_InOp2Zone := FALSE;
END_IF;

IF (rH08_CamPhaseLocal_deg < 10.0) THEN
    rH08_Op1PeakHold_kN := 0.0;
    rH08_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 09: Cam Angular Offset = 240.0 [deg] *)
rH09_CamPhaseLocal_deg := rTurretAngle_deg + 240.0;
IF rH09_CamPhaseLocal_deg >= 360.0 THEN
    rH09_CamPhaseLocal_deg := rH09_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 09: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH09_Op1Filt_kN := (rPiezoFilterAlpha * rH09_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH09_Op1Filt_kN);
rH09_Op2Filt_kN := (rPiezoFilterAlpha * rH09_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH09_Op2Filt_kN);
rH09_AxialFilt_kN := (0.25 * rH09_PiezoAxialLoad_kN) + (0.75 * rH09_AxialFilt_kN);

(* Head 09: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH09_CamPhaseLocal_deg >= 15.0) AND (rH09_CamPhaseLocal_deg <= 145.0) AND bH09_CanDetected THEN
    bH09_InOp1Zone := TRUE;
    bH09_CycleCaptured := FALSE;
    IF rH09_Op1Filt_kN > rH09_Op1PeakHold_kN THEN
        rH09_Op1PeakHold_kN := rH09_Op1Filt_kN;
    END_IF;
ELSE
    bH09_InOp1Zone := FALSE;
END_IF;

IF (rH09_CamPhaseLocal_deg >= 155.0) AND (rH09_CamPhaseLocal_deg <= 290.0) AND bH09_CanDetected THEN
    bH09_InOp2Zone := TRUE;
    IF rH09_Op2Filt_kN > rH09_Op2PeakHold_kN THEN
        rH09_Op2PeakHold_kN := rH09_Op2Filt_kN;
    END_IF;
ELSE
    IF bH09_InOp2Zone AND (rH09_CamPhaseLocal_deg > 290.0) THEN
        (* Head 09 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH09_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH09_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH09_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH09_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH09_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH09_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH09_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH09_RollCamPos_um) - rH09_ThermalDrift_um;
        rH09_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH09_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH09_EstOverlap_um   := (rH09_EstBodyHook_um + rH09_EstCoverHook_um + 220.0) - (rH09_EstSeamThick_um * 1.92);
        rH09_EstFreeSpace_pct := LIMIT(2.0, ((rH09_EstSeamThick_um - 910.0) / MAX(100.0, rH09_EstSeamThick_um)) * 100.0, 45.0);
        rH09_WrinkleIndex := LIMIT(0.0, (2.35 - rH09_Op2PeakHold_kN) * 4.5 + (rH09_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH09_EstSeamThick_um;
        rLastCapturedOverlap_um := rH09_EstOverlap_um;
        rLastCapturedOp2_kN := rH09_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH09_IntegTrim_um := LIMIT(-35.0, rH09_IntegTrim_um + (0.045 * (rH09_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH09_InOp2Zone := FALSE;
END_IF;

IF (rH09_CamPhaseLocal_deg < 10.0) THEN
    rH09_Op1PeakHold_kN := 0.0;
    rH09_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 10: Cam Angular Offset = 270.0 [deg] *)
rH10_CamPhaseLocal_deg := rTurretAngle_deg + 270.0;
IF rH10_CamPhaseLocal_deg >= 360.0 THEN
    rH10_CamPhaseLocal_deg := rH10_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 10: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH10_Op1Filt_kN := (rPiezoFilterAlpha * rH10_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH10_Op1Filt_kN);
rH10_Op2Filt_kN := (rPiezoFilterAlpha * rH10_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH10_Op2Filt_kN);
rH10_AxialFilt_kN := (0.25 * rH10_PiezoAxialLoad_kN) + (0.75 * rH10_AxialFilt_kN);

(* Head 10: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH10_CamPhaseLocal_deg >= 15.0) AND (rH10_CamPhaseLocal_deg <= 145.0) AND bH10_CanDetected THEN
    bH10_InOp1Zone := TRUE;
    bH10_CycleCaptured := FALSE;
    IF rH10_Op1Filt_kN > rH10_Op1PeakHold_kN THEN
        rH10_Op1PeakHold_kN := rH10_Op1Filt_kN;
    END_IF;
ELSE
    bH10_InOp1Zone := FALSE;
END_IF;

IF (rH10_CamPhaseLocal_deg >= 155.0) AND (rH10_CamPhaseLocal_deg <= 290.0) AND bH10_CanDetected THEN
    bH10_InOp2Zone := TRUE;
    IF rH10_Op2Filt_kN > rH10_Op2PeakHold_kN THEN
        rH10_Op2PeakHold_kN := rH10_Op2Filt_kN;
    END_IF;
ELSE
    IF bH10_InOp2Zone AND (rH10_CamPhaseLocal_deg > 290.0) THEN
        (* Head 10 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH10_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH10_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH10_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH10_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH10_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH10_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH10_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH10_RollCamPos_um) - rH10_ThermalDrift_um;
        rH10_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH10_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH10_EstOverlap_um   := (rH10_EstBodyHook_um + rH10_EstCoverHook_um + 220.0) - (rH10_EstSeamThick_um * 1.92);
        rH10_EstFreeSpace_pct := LIMIT(2.0, ((rH10_EstSeamThick_um - 910.0) / MAX(100.0, rH10_EstSeamThick_um)) * 100.0, 45.0);
        rH10_WrinkleIndex := LIMIT(0.0, (2.35 - rH10_Op2PeakHold_kN) * 4.5 + (rH10_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH10_EstSeamThick_um;
        rLastCapturedOverlap_um := rH10_EstOverlap_um;
        rLastCapturedOp2_kN := rH10_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH10_IntegTrim_um := LIMIT(-35.0, rH10_IntegTrim_um + (0.045 * (rH10_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH10_InOp2Zone := FALSE;
END_IF;

IF (rH10_CamPhaseLocal_deg < 10.0) THEN
    rH10_Op1PeakHold_kN := 0.0;
    rH10_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 11: Cam Angular Offset = 300.0 [deg] *)
rH11_CamPhaseLocal_deg := rTurretAngle_deg + 300.0;
IF rH11_CamPhaseLocal_deg >= 360.0 THEN
    rH11_CamPhaseLocal_deg := rH11_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 11: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH11_Op1Filt_kN := (rPiezoFilterAlpha * rH11_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH11_Op1Filt_kN);
rH11_Op2Filt_kN := (rPiezoFilterAlpha * rH11_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH11_Op2Filt_kN);
rH11_AxialFilt_kN := (0.25 * rH11_PiezoAxialLoad_kN) + (0.75 * rH11_AxialFilt_kN);

(* Head 11: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH11_CamPhaseLocal_deg >= 15.0) AND (rH11_CamPhaseLocal_deg <= 145.0) AND bH11_CanDetected THEN
    bH11_InOp1Zone := TRUE;
    bH11_CycleCaptured := FALSE;
    IF rH11_Op1Filt_kN > rH11_Op1PeakHold_kN THEN
        rH11_Op1PeakHold_kN := rH11_Op1Filt_kN;
    END_IF;
ELSE
    bH11_InOp1Zone := FALSE;
END_IF;

IF (rH11_CamPhaseLocal_deg >= 155.0) AND (rH11_CamPhaseLocal_deg <= 290.0) AND bH11_CanDetected THEN
    bH11_InOp2Zone := TRUE;
    IF rH11_Op2Filt_kN > rH11_Op2PeakHold_kN THEN
        rH11_Op2PeakHold_kN := rH11_Op2Filt_kN;
    END_IF;
ELSE
    IF bH11_InOp2Zone AND (rH11_CamPhaseLocal_deg > 290.0) THEN
        (* Head 11 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH11_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH11_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH11_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH11_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH11_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH11_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH11_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH11_RollCamPos_um) - rH11_ThermalDrift_um;
        rH11_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH11_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH11_EstOverlap_um   := (rH11_EstBodyHook_um + rH11_EstCoverHook_um + 220.0) - (rH11_EstSeamThick_um * 1.92);
        rH11_EstFreeSpace_pct := LIMIT(2.0, ((rH11_EstSeamThick_um - 910.0) / MAX(100.0, rH11_EstSeamThick_um)) * 100.0, 45.0);
        rH11_WrinkleIndex := LIMIT(0.0, (2.35 - rH11_Op2PeakHold_kN) * 4.5 + (rH11_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH11_EstSeamThick_um;
        rLastCapturedOverlap_um := rH11_EstOverlap_um;
        rLastCapturedOp2_kN := rH11_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH11_IntegTrim_um := LIMIT(-35.0, rH11_IntegTrim_um + (0.045 * (rH11_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH11_InOp2Zone := FALSE;
END_IF;

IF (rH11_CamPhaseLocal_deg < 10.0) THEN
    rH11_Op1PeakHold_kN := 0.0;
    rH11_Op2PeakHold_kN := 0.0;
END_IF;

(* Head 12: Cam Angular Offset = 330.0 [deg] *)
rH12_CamPhaseLocal_deg := rTurretAngle_deg + 330.0;
IF rH12_CamPhaseLocal_deg >= 360.0 THEN
    rH12_CamPhaseLocal_deg := rH12_CamPhaseLocal_deg - 360.0;
END_IF;

(* Head 12: Sub-millisecond piezo force filtering [kN] & lifter axial load *)
rH12_Op1Filt_kN := (rPiezoFilterAlpha * rH12_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH12_Op1Filt_kN);
rH12_Op2Filt_kN := (rPiezoFilterAlpha * rH12_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH12_Op2Filt_kN);
rH12_AxialFilt_kN := (0.25 * rH12_PiezoAxialLoad_kN) + (0.75 * rH12_AxialFilt_kN);

(* Head 12: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)
IF (rH12_CamPhaseLocal_deg >= 15.0) AND (rH12_CamPhaseLocal_deg <= 145.0) AND bH12_CanDetected THEN
    bH12_InOp1Zone := TRUE;
    bH12_CycleCaptured := FALSE;
    IF rH12_Op1Filt_kN > rH12_Op1PeakHold_kN THEN
        rH12_Op1PeakHold_kN := rH12_Op1Filt_kN;
    END_IF;
ELSE
    bH12_InOp1Zone := FALSE;
END_IF;

IF (rH12_CamPhaseLocal_deg >= 155.0) AND (rH12_CamPhaseLocal_deg <= 290.0) AND bH12_CanDetected THEN
    bH12_InOp2Zone := TRUE;
    IF rH12_Op2Filt_kN > rH12_Op2PeakHold_kN THEN
        rH12_Op2PeakHold_kN := rH12_Op2Filt_kN;
    END_IF;
ELSE
    IF bH12_InOp2Zone AND (rH12_CamPhaseLocal_deg > 290.0) THEN
        (* Head 12 exit of 2nd-Op zone: compute full double-seam geometry observer *)
        bH12_CycleCaptured := TRUE;
        bAnyHeadCapturedThisScan := TRUE;
        rH12_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH12_SpindleVib_mms);
        (* First-principles elastoplastic double-seam constitutive observer *)
        rTempA := rH12_Op1PeakHold_kN - rSpOp1RadialForce_kN;
        rTempB := rH12_Op2PeakHold_kN - rSpOp2RadialForce_kN;
        rTempC := (rH12_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)
        rH12_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH12_RollCamPos_um) - rH12_ThermalDrift_um;
        rH12_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));
        rH12_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);
        rH12_EstOverlap_um   := (rH12_EstBodyHook_um + rH12_EstCoverHook_um + 220.0) - (rH12_EstSeamThick_um * 1.92);
        rH12_EstFreeSpace_pct := LIMIT(2.0, ((rH12_EstSeamThick_um - 910.0) / MAX(100.0, rH12_EstSeamThick_um)) * 100.0, 45.0);
        rH12_WrinkleIndex := LIMIT(0.0, (2.35 - rH12_Op2PeakHold_kN) * 4.5 + (rH12_EstFreeSpace_pct - 18.0) * 0.25, 10.0);
        rLastCapturedThick_um := rH12_EstSeamThick_um;
        rLastCapturedOverlap_um := rH12_EstOverlap_um;
        rLastCapturedOp2_kN := rH12_Op2PeakHold_kN;
        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)
        IF (ePackMLState = 6) THEN
            rH12_IntegTrim_um := LIMIT(-35.0, rH12_IntegTrim_um + (0.045 * (rH12_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);
        END_IF;
    END_IF;
    bH12_InOp2Zone := FALSE;
END_IF;

IF (rH12_CamPhaseLocal_deg < 10.0) THEN
    rH12_Op1PeakHold_kN := 0.0;
    rH12_Op2PeakHold_kN := 0.0;
END_IF;

(* --- 2.4 Compute Fleet Mean 1st-Op & 2nd-Op Forces & Seam Thickness --- *)
rTempA := (rH01_Op1Filt_kN + rH02_Op1Filt_kN + rH03_Op1Filt_kN + rH04_Op1Filt_kN +
           rH05_Op1Filt_kN + rH06_Op1Filt_kN + rH07_Op1Filt_kN + rH08_Op1Filt_kN +
           rH09_Op1Filt_kN + rH10_Op1Filt_kN + rH11_Op1Filt_kN + rH12_Op1Filt_kN) / 12.0;
rTempB := (rH01_Op2Filt_kN + rH02_Op2Filt_kN + rH03_Op2Filt_kN + rH04_Op2Filt_kN +
           rH05_Op2Filt_kN + rH06_Op2Filt_kN + rH07_Op2Filt_kN + rH08_Op2Filt_kN +
           rH09_Op2Filt_kN + rH10_Op2Filt_kN + rH11_Op2Filt_kN + rH12_Op2Filt_kN) / 12.0;
rOutEstSeamThickness_um := (rH01_EstSeamThick_um + rH02_EstSeamThick_um + rH03_EstSeamThick_um + rH04_EstSeamThick_um +
                            rH05_EstSeamThick_um + rH06_EstSeamThick_um + rH07_EstSeamThick_um + rH08_EstSeamThick_um +
                            rH09_EstSeamThick_um + rH10_EstSeamThick_um + rH11_EstSeamThick_um + rH12_EstSeamThick_um) / 12.0;

(* --- 2.5 Assemble Measurement Vector y_meas[1..6] --- *)
y_meas[1] := rTMR_TurretSpd_Voted * 0.104719755; (* Turret angular velocity [rad/s] *)
y_meas[2] := rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg; (* Sync phase error [deg] *)
y_meas[3] := rTempA; (* Fleet mean 1st-Op force [kN] *)
y_meas[4] := rTempB; (* Fleet mean 2nd-Op force [kN] *)
y_meas[5] := rTMR_GasPress_Voted; (* Under-cover gassing pressure [bar] *)
y_meas[6] := rHeadspaceO2Sensor_pct; (* Residual headspace O2 [%] *)

(* --- 2.6 Explicit Unrolled State Propagation: x_pred = A_mat * x_state + B_mat * u_curr --- *)
x_pred[1] := (A_mat[1, 1] * x_state[1]) + (A_mat[1, 2] * x_state[2]) + (A_mat[1, 3] * x_state[3]) + (A_mat[1, 4] * x_state[4]) + (A_mat[1, 5] * x_state[5]) + (A_mat[1, 6] * x_state[6]) + (A_mat[1, 7] * x_state[7]) + (A_mat[1, 8] * x_state[8]) + (B_mat[1, 1] * u_curr[1]) + (B_mat[1, 2] * u_curr[2]) + (B_mat[1, 3] * u_curr[3]) + (B_mat[1, 4] * u_curr[4]);
x_pred[2] := (A_mat[2, 1] * x_state[1]) + (A_mat[2, 2] * x_state[2]) + (A_mat[2, 3] * x_state[3]) + (A_mat[2, 4] * x_state[4]) + (A_mat[2, 5] * x_state[5]) + (A_mat[2, 6] * x_state[6]) + (A_mat[2, 7] * x_state[7]) + (A_mat[2, 8] * x_state[8]) + (B_mat[2, 1] * u_curr[1]) + (B_mat[2, 2] * u_curr[2]) + (B_mat[2, 3] * u_curr[3]) + (B_mat[2, 4] * u_curr[4]);
x_pred[3] := (A_mat[3, 1] * x_state[1]) + (A_mat[3, 2] * x_state[2]) + (A_mat[3, 3] * x_state[3]) + (A_mat[3, 4] * x_state[4]) + (A_mat[3, 5] * x_state[5]) + (A_mat[3, 6] * x_state[6]) + (A_mat[3, 7] * x_state[7]) + (A_mat[3, 8] * x_state[8]) + (B_mat[3, 1] * u_curr[1]) + (B_mat[3, 2] * u_curr[2]) + (B_mat[3, 3] * u_curr[3]) + (B_mat[3, 4] * u_curr[4]);
x_pred[4] := (A_mat[4, 1] * x_state[1]) + (A_mat[4, 2] * x_state[2]) + (A_mat[4, 3] * x_state[3]) + (A_mat[4, 4] * x_state[4]) + (A_mat[4, 5] * x_state[5]) + (A_mat[4, 6] * x_state[6]) + (A_mat[4, 7] * x_state[7]) + (A_mat[4, 8] * x_state[8]) + (B_mat[4, 1] * u_curr[1]) + (B_mat[4, 2] * u_curr[2]) + (B_mat[4, 3] * u_curr[3]) + (B_mat[4, 4] * u_curr[4]);
x_pred[5] := (A_mat[5, 1] * x_state[1]) + (A_mat[5, 2] * x_state[2]) + (A_mat[5, 3] * x_state[3]) + (A_mat[5, 4] * x_state[4]) + (A_mat[5, 5] * x_state[5]) + (A_mat[5, 6] * x_state[6]) + (A_mat[5, 7] * x_state[7]) + (A_mat[5, 8] * x_state[8]) + (B_mat[5, 1] * u_curr[1]) + (B_mat[5, 2] * u_curr[2]) + (B_mat[5, 3] * u_curr[3]) + (B_mat[5, 4] * u_curr[4]);
x_pred[6] := (A_mat[6, 1] * x_state[1]) + (A_mat[6, 2] * x_state[2]) + (A_mat[6, 3] * x_state[3]) + (A_mat[6, 4] * x_state[4]) + (A_mat[6, 5] * x_state[5]) + (A_mat[6, 6] * x_state[6]) + (A_mat[6, 7] * x_state[7]) + (A_mat[6, 8] * x_state[8]) + (B_mat[6, 1] * u_curr[1]) + (B_mat[6, 2] * u_curr[2]) + (B_mat[6, 3] * u_curr[3]) + (B_mat[6, 4] * u_curr[4]);
x_pred[7] := (A_mat[7, 1] * x_state[1]) + (A_mat[7, 2] * x_state[2]) + (A_mat[7, 3] * x_state[3]) + (A_mat[7, 4] * x_state[4]) + (A_mat[7, 5] * x_state[5]) + (A_mat[7, 6] * x_state[6]) + (A_mat[7, 7] * x_state[7]) + (A_mat[7, 8] * x_state[8]) + (B_mat[7, 1] * u_curr[1]) + (B_mat[7, 2] * u_curr[2]) + (B_mat[7, 3] * u_curr[3]) + (B_mat[7, 4] * u_curr[4]);
x_pred[8] := (A_mat[8, 1] * x_state[1]) + (A_mat[8, 2] * x_state[2]) + (A_mat[8, 3] * x_state[3]) + (A_mat[8, 4] * x_state[4]) + (A_mat[8, 5] * x_state[5]) + (A_mat[8, 6] * x_state[6]) + (A_mat[8, 7] * x_state[7]) + (A_mat[8, 8] * x_state[8]) + (B_mat[8, 1] * u_curr[1]) + (B_mat[8, 2] * u_curr[2]) + (B_mat[8, 3] * u_curr[3]) + (B_mat[8, 4] * u_curr[4]);

(* --- 2.7 Explicit Unrolled Output Prediction: y_hat = C_mat * x_pred + D_mat * u_curr --- *)
y_hat[1] := (C_mat[1, 1] * x_pred[1]) + (C_mat[1, 2] * x_pred[2]) + (C_mat[1, 3] * x_pred[3]) + (C_mat[1, 4] * x_pred[4]) + (C_mat[1, 5] * x_pred[5]) + (C_mat[1, 6] * x_pred[6]) + (C_mat[1, 7] * x_pred[7]) + (C_mat[1, 8] * x_pred[8]) + (D_mat[1, 1] * u_curr[1]) + (D_mat[1, 2] * u_curr[2]) + (D_mat[1, 3] * u_curr[3]) + (D_mat[1, 4] * u_curr[4]);
y_hat[2] := (C_mat[2, 1] * x_pred[1]) + (C_mat[2, 2] * x_pred[2]) + (C_mat[2, 3] * x_pred[3]) + (C_mat[2, 4] * x_pred[4]) + (C_mat[2, 5] * x_pred[5]) + (C_mat[2, 6] * x_pred[6]) + (C_mat[2, 7] * x_pred[7]) + (C_mat[2, 8] * x_pred[8]) + (D_mat[2, 1] * u_curr[1]) + (D_mat[2, 2] * u_curr[2]) + (D_mat[2, 3] * u_curr[3]) + (D_mat[2, 4] * u_curr[4]);
y_hat[3] := (C_mat[3, 1] * x_pred[1]) + (C_mat[3, 2] * x_pred[2]) + (C_mat[3, 3] * x_pred[3]) + (C_mat[3, 4] * x_pred[4]) + (C_mat[3, 5] * x_pred[5]) + (C_mat[3, 6] * x_pred[6]) + (C_mat[3, 7] * x_pred[7]) + (C_mat[3, 8] * x_pred[8]) + (D_mat[3, 1] * u_curr[1]) + (D_mat[3, 2] * u_curr[2]) + (D_mat[3, 3] * u_curr[3]) + (D_mat[3, 4] * u_curr[4]);
y_hat[4] := (C_mat[4, 1] * x_pred[1]) + (C_mat[4, 2] * x_pred[2]) + (C_mat[4, 3] * x_pred[3]) + (C_mat[4, 4] * x_pred[4]) + (C_mat[4, 5] * x_pred[5]) + (C_mat[4, 6] * x_pred[6]) + (C_mat[4, 7] * x_pred[7]) + (C_mat[4, 8] * x_pred[8]) + (D_mat[4, 1] * u_curr[1]) + (D_mat[4, 2] * u_curr[2]) + (D_mat[4, 3] * u_curr[3]) + (D_mat[4, 4] * u_curr[4]);
y_hat[5] := (C_mat[5, 1] * x_pred[1]) + (C_mat[5, 2] * x_pred[2]) + (C_mat[5, 3] * x_pred[3]) + (C_mat[5, 4] * x_pred[4]) + (C_mat[5, 5] * x_pred[5]) + (C_mat[5, 6] * x_pred[6]) + (C_mat[5, 7] * x_pred[7]) + (C_mat[5, 8] * x_pred[8]) + (D_mat[5, 1] * u_curr[1]) + (D_mat[5, 2] * u_curr[2]) + (D_mat[5, 3] * u_curr[3]) + (D_mat[5, 4] * u_curr[4]);
y_hat[6] := (C_mat[6, 1] * x_pred[1]) + (C_mat[6, 2] * x_pred[2]) + (C_mat[6, 3] * x_pred[3]) + (C_mat[6, 4] * x_pred[4]) + (C_mat[6, 5] * x_pred[5]) + (C_mat[6, 6] * x_pred[6]) + (C_mat[6, 7] * x_pred[7]) + (C_mat[6, 8] * x_pred[8]) + (D_mat[6, 1] * u_curr[1]) + (D_mat[6, 2] * u_curr[2]) + (D_mat[6, 3] * u_curr[3]) + (D_mat[6, 4] * u_curr[4]);

(* --- 2.8 Innovation Vector & Luenberger State Correction: x_state = x_pred + L_obs * e_innov --- *)
e_innov[1] := y_meas[1] - y_hat[1];
e_innov[2] := y_meas[2] - y_hat[2];
e_innov[3] := y_meas[3] - y_hat[3];
e_innov[4] := y_meas[4] - y_hat[4];
e_innov[5] := y_meas[5] - y_hat[5];
e_innov[6] := y_meas[6] - y_hat[6];
rObsResidualNorm := SQRT((e_innov[1]*e_innov[1]) + (e_innov[2]*e_innov[2]) + (e_innov[3]*e_innov[3]) +
                         (e_innov[4]*e_innov[4]) + (e_innov[5]*e_innov[5]) + (e_innov[6]*e_innov[6]));

x_state[1] := x_pred[1] + (L_obs[1, 1] * e_innov[1]) + (L_obs[1, 2] * e_innov[2]) + (L_obs[1, 3] * e_innov[3]) + (L_obs[1, 4] * e_innov[4]) + (L_obs[1, 5] * e_innov[5]) + (L_obs[1, 6] * e_innov[6]);
x_state[2] := x_pred[2] + (L_obs[2, 1] * e_innov[1]) + (L_obs[2, 2] * e_innov[2]) + (L_obs[2, 3] * e_innov[3]) + (L_obs[2, 4] * e_innov[4]) + (L_obs[2, 5] * e_innov[5]) + (L_obs[2, 6] * e_innov[6]);
x_state[3] := x_pred[3] + (L_obs[3, 1] * e_innov[1]) + (L_obs[3, 2] * e_innov[2]) + (L_obs[3, 3] * e_innov[3]) + (L_obs[3, 4] * e_innov[4]) + (L_obs[3, 5] * e_innov[5]) + (L_obs[3, 6] * e_innov[6]);
x_state[4] := x_pred[4] + (L_obs[4, 1] * e_innov[1]) + (L_obs[4, 2] * e_innov[2]) + (L_obs[4, 3] * e_innov[3]) + (L_obs[4, 4] * e_innov[4]) + (L_obs[4, 5] * e_innov[5]) + (L_obs[4, 6] * e_innov[6]);
x_state[5] := x_pred[5] + (L_obs[5, 1] * e_innov[1]) + (L_obs[5, 2] * e_innov[2]) + (L_obs[5, 3] * e_innov[3]) + (L_obs[5, 4] * e_innov[4]) + (L_obs[5, 5] * e_innov[5]) + (L_obs[5, 6] * e_innov[6]);
x_state[6] := x_pred[6] + (L_obs[6, 1] * e_innov[1]) + (L_obs[6, 2] * e_innov[2]) + (L_obs[6, 3] * e_innov[3]) + (L_obs[6, 4] * e_innov[4]) + (L_obs[6, 5] * e_innov[5]) + (L_obs[6, 6] * e_innov[6]);
x_state[7] := x_pred[7] + (L_obs[7, 1] * e_innov[1]) + (L_obs[7, 2] * e_innov[2]) + (L_obs[7, 3] * e_innov[3]) + (L_obs[7, 4] * e_innov[4]) + (L_obs[7, 5] * e_innov[5]) + (L_obs[7, 6] * e_innov[6]);
x_state[8] := x_pred[8] + (L_obs[8, 1] * e_innov[1]) + (L_obs[8, 2] * e_innov[2]) + (L_obs[8, 3] * e_innov[3]) + (L_obs[8, 4] * e_innov[4]) + (L_obs[8, 5] * e_innov[5]) + (L_obs[8, 6] * e_innov[6]);

(* Enforce physical state bounds on observer estimates *)
x_state[1] := LIMIT(0.0, x_state[1], 25.0);
x_state[2] := LIMIT(-30.0, x_state[2], 30.0);
x_state[3] := LIMIT(0.0, x_state[3], 250.0);
x_state[4] := LIMIT(0.0, x_state[4], 250.0);
x_state[5] := LIMIT(0.0, x_state[5], 4.0);
x_state[6] := LIMIT(0.0, x_state[6], 21.0);
x_state[7] := LIMIT(0.0, x_state[7], 3500.0);
x_state[8] := LIMIT(-10.0, x_state[8], 130.0);
rOutEstHeadspaceO2_pct := x_state[6];

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS *)
(* ============================================================================ *)
(* --- 3.1 Initialize MPC Weighting Matrices Q [8x8], R [4x4], P_term [8x8] --- *)
IF bSysFirstScan THEN
    Q_mpc[1, 1] := 18.0000;
    Q_mpc[1, 2] := 0.0000;
    Q_mpc[1, 3] := 0.0000;
    Q_mpc[1, 4] := 0.0000;
    Q_mpc[1, 5] := 0.0000;
    Q_mpc[1, 6] := 0.0000;
    Q_mpc[1, 7] := 0.0000;
    Q_mpc[1, 8] := 0.0000;
    Q_mpc[2, 1] := 0.0000;
    Q_mpc[2, 2] := 45.0000;
    Q_mpc[2, 3] := 0.0000;
    Q_mpc[2, 4] := 0.0000;
    Q_mpc[2, 5] := 0.0000;
    Q_mpc[2, 6] := 0.0000;
    Q_mpc[2, 7] := 0.0000;
    Q_mpc[2, 8] := 0.0000;
    Q_mpc[3, 1] := 0.0000;
    Q_mpc[3, 2] := 0.0000;
    Q_mpc[3, 3] := 6.5000;
    Q_mpc[3, 4] := 0.0000;
    Q_mpc[3, 5] := 0.0000;
    Q_mpc[3, 6] := 0.0000;
    Q_mpc[3, 7] := 0.0000;
    Q_mpc[3, 8] := 0.0000;
    Q_mpc[4, 1] := 0.0000;
    Q_mpc[4, 2] := 0.0000;
    Q_mpc[4, 3] := 0.0000;
    Q_mpc[4, 4] := 8.0000;
    Q_mpc[4, 5] := 0.0000;
    Q_mpc[4, 6] := 0.0000;
    Q_mpc[4, 7] := 0.0000;
    Q_mpc[4, 8] := 0.0000;
    Q_mpc[5, 1] := 0.0000;
    Q_mpc[5, 2] := 0.0000;
    Q_mpc[5, 3] := 0.0000;
    Q_mpc[5, 4] := 0.0000;
    Q_mpc[5, 5] := 32.0000;
    Q_mpc[5, 6] := 0.0000;
    Q_mpc[5, 7] := 0.0000;
    Q_mpc[5, 8] := 0.0000;
    Q_mpc[6, 1] := 0.0000;
    Q_mpc[6, 2] := 0.0000;
    Q_mpc[6, 3] := 0.0000;
    Q_mpc[6, 4] := 0.0000;
    Q_mpc[6, 5] := 0.0000;
    Q_mpc[6, 6] := 28.0000;
    Q_mpc[6, 7] := 0.0000;
    Q_mpc[6, 8] := 0.0000;
    Q_mpc[7, 1] := 0.0000;
    Q_mpc[7, 2] := 0.0000;
    Q_mpc[7, 3] := 0.0000;
    Q_mpc[7, 4] := 0.0000;
    Q_mpc[7, 5] := 0.0000;
    Q_mpc[7, 6] := 0.0000;
    Q_mpc[7, 7] := 0.0500;
    Q_mpc[7, 8] := 0.0000;
    Q_mpc[8, 1] := 0.0000;
    Q_mpc[8, 2] := 0.0000;
    Q_mpc[8, 3] := 0.0000;
    Q_mpc[8, 4] := 0.0000;
    Q_mpc[8, 5] := 0.0000;
    Q_mpc[8, 6] := 0.0000;
    Q_mpc[8, 7] := 0.0000;
    Q_mpc[8, 8] := 0.1000;
    R_mpc[1, 1] := 0.0800;
    R_mpc[1, 2] := 0.0000;
    R_mpc[1, 3] := 0.0000;
    R_mpc[1, 4] := 0.0000;
    R_mpc[2, 1] := 0.0000;
    R_mpc[2, 2] := 0.2500;
    R_mpc[2, 3] := 0.0000;
    R_mpc[2, 4] := 0.0000;
    R_mpc[3, 1] := 0.0000;
    R_mpc[3, 2] := 0.0000;
    R_mpc[3, 3] := 0.1500;
    R_mpc[3, 4] := 0.0000;
    R_mpc[4, 1] := 0.0000;
    R_mpc[4, 2] := 0.0000;
    R_mpc[4, 3] := 0.0000;
    R_mpc[4, 4] := 0.4000;
    P_term[1, 1] := 28.0000;
    P_term[1, 2] := 0.0000;
    P_term[1, 3] := 0.0000;
    P_term[1, 4] := 0.0000;
    P_term[1, 5] := 0.0000;
    P_term[1, 6] := 0.0000;
    P_term[1, 7] := 0.0000;
    P_term[1, 8] := 0.0000;
    P_term[2, 1] := 0.0000;
    P_term[2, 2] := 68.0000;
    P_term[2, 3] := 0.0000;
    P_term[2, 4] := 0.0000;
    P_term[2, 5] := 0.0000;
    P_term[2, 6] := 0.0000;
    P_term[2, 7] := 0.0000;
    P_term[2, 8] := 0.0000;
    P_term[3, 1] := 0.0000;
    P_term[3, 2] := 0.0000;
    P_term[3, 3] := 10.0000;
    P_term[3, 4] := 0.0000;
    P_term[3, 5] := 0.0000;
    P_term[3, 6] := 0.0000;
    P_term[3, 7] := 0.0000;
    P_term[3, 8] := 0.0000;
    P_term[4, 1] := 0.0000;
    P_term[4, 2] := 0.0000;
    P_term[4, 3] := 0.0000;
    P_term[4, 4] := 12.5000;
    P_term[4, 5] := 0.0000;
    P_term[4, 6] := 0.0000;
    P_term[4, 7] := 0.0000;
    P_term[4, 8] := 0.0000;
    P_term[5, 1] := 0.0000;
    P_term[5, 2] := 0.0000;
    P_term[5, 3] := 0.0000;
    P_term[5, 4] := 0.0000;
    P_term[5, 5] := 48.0000;
    P_term[5, 6] := 0.0000;
    P_term[5, 7] := 0.0000;
    P_term[5, 8] := 0.0000;
    P_term[6, 1] := 0.0000;
    P_term[6, 2] := 0.0000;
    P_term[6, 3] := 0.0000;
    P_term[6, 4] := 0.0000;
    P_term[6, 5] := 0.0000;
    P_term[6, 6] := 42.0000;
    P_term[6, 7] := 0.0000;
    P_term[6, 8] := 0.0000;
    P_term[7, 1] := 0.0000;
    P_term[7, 2] := 0.0000;
    P_term[7, 3] := 0.0000;
    P_term[7, 4] := 0.0000;
    P_term[7, 5] := 0.0000;
    P_term[7, 6] := 0.0000;
    P_term[7, 7] := 0.0800;
    P_term[7, 8] := 0.0000;
    P_term[8, 1] := 0.0000;
    P_term[8, 2] := 0.0000;
    P_term[8, 3] := 0.0000;
    P_term[8, 4] := 0.0000;
    P_term[8, 5] := 0.0000;
    P_term[8, 6] := 0.0000;
    P_term[8, 7] := 0.0000;
    P_term[8, 8] := 0.1500;
    (* Off-diagonal cross-coupling penalties for seam quality & gassing synergy *)
    Q_mpc[3, 4] := 1.2000; Q_mpc[4, 3] := 1.2000;
    Q_mpc[5, 6] := -4.5000; Q_mpc[6, 5] := -4.5000;
    P_term[3, 4] := 1.8000; P_term[4, 3] := 1.8000;
    P_term[5, 6] := -6.0000; P_term[6, 5] := -6.0000;

    (* Actuator physical bounds & slew rate limits per 1 ms scan *)
    u_min_lim[1] := -450.0; u_max_lim[1] := 650.0; du_slew_lim[1] := 25.0; (* Torque [Nm] *)
    u_min_lim[2] := -60.0;  u_max_lim[2] := 60.0;  du_slew_lim[2] := 3.5;  (* Roll trim [um] *)
    u_min_lim[3] := 0.0;    u_max_lim[3] := 100.0; du_slew_lim[3] := 4.0;  (* Gas valve [%] *)
    u_min_lim[4] := -1.5;   u_max_lim[4] := 1.5;   du_slew_lim[4] := 0.08; (* Lifter trim [bar] *)
END_IF;

(* --- 3.2 Build Target Reference Trajectory x_ref_ss[1..8] & Horizon x_ref_hor[0..8, 1..8] --- *)
x_ref_ss[1] := rRampSpeedTarget_rpm * 0.104719755; (* Target angular velocity [rad/s] *)
x_ref_ss[2] := 0.0; (* Zero electronic cam sync phase error [deg] *)
x_ref_ss[3] := rSpOp1RadialForce_kN * 34.4827; (* Target 1st-Op curl deflection [um] *)
x_ref_ss[4] := rSpOp2RadialForce_kN * 24.3902; (* Target 2nd-Op ironing pressure [MPa] *)
x_ref_ss[5] := rSpUnderCoverPressure_bar; (* Target under-cover CO2/Steam-Vac pressure [bar] *)
x_ref_ss[6] := rSpHeadspaceO2Target_pct; (* Target residual headspace O2 [%] *)
x_ref_ss[7] := rSpLifterPreload_N; (* Target lifter cam spring force [N] *)
x_ref_ss[8] := 42.0; (* Nominal steady-state spindle oil temp [deg C] *)

x_ref_hor[0, 1] := x_ref_ss[1];
x_ref_hor[0, 2] := x_ref_ss[2];
x_ref_hor[0, 3] := x_ref_ss[3];
x_ref_hor[0, 4] := x_ref_ss[4];
x_ref_hor[0, 5] := x_ref_ss[5];
x_ref_hor[0, 6] := x_ref_ss[6];
x_ref_hor[0, 7] := x_ref_ss[7];
x_ref_hor[0, 8] := x_ref_ss[8];
x_ref_hor[1, 1] := x_ref_ss[1];
x_ref_hor[1, 2] := x_ref_ss[2];
x_ref_hor[1, 3] := x_ref_ss[3];
x_ref_hor[1, 4] := x_ref_ss[4];
x_ref_hor[1, 5] := x_ref_ss[5];
x_ref_hor[1, 6] := x_ref_ss[6];
x_ref_hor[1, 7] := x_ref_ss[7];
x_ref_hor[1, 8] := x_ref_ss[8];
x_ref_hor[2, 1] := x_ref_ss[1];
x_ref_hor[2, 2] := x_ref_ss[2];
x_ref_hor[2, 3] := x_ref_ss[3];
x_ref_hor[2, 4] := x_ref_ss[4];
x_ref_hor[2, 5] := x_ref_ss[5];
x_ref_hor[2, 6] := x_ref_ss[6];
x_ref_hor[2, 7] := x_ref_ss[7];
x_ref_hor[2, 8] := x_ref_ss[8];
x_ref_hor[3, 1] := x_ref_ss[1];
x_ref_hor[3, 2] := x_ref_ss[2];
x_ref_hor[3, 3] := x_ref_ss[3];
x_ref_hor[3, 4] := x_ref_ss[4];
x_ref_hor[3, 5] := x_ref_ss[5];
x_ref_hor[3, 6] := x_ref_ss[6];
x_ref_hor[3, 7] := x_ref_ss[7];
x_ref_hor[3, 8] := x_ref_ss[8];
x_ref_hor[4, 1] := x_ref_ss[1];
x_ref_hor[4, 2] := x_ref_ss[2];
x_ref_hor[4, 3] := x_ref_ss[3];
x_ref_hor[4, 4] := x_ref_ss[4];
x_ref_hor[4, 5] := x_ref_ss[5];
x_ref_hor[4, 6] := x_ref_ss[6];
x_ref_hor[4, 7] := x_ref_ss[7];
x_ref_hor[4, 8] := x_ref_ss[8];
x_ref_hor[5, 1] := x_ref_ss[1];
x_ref_hor[5, 2] := x_ref_ss[2];
x_ref_hor[5, 3] := x_ref_ss[3];
x_ref_hor[5, 4] := x_ref_ss[4];
x_ref_hor[5, 5] := x_ref_ss[5];
x_ref_hor[5, 6] := x_ref_ss[6];
x_ref_hor[5, 7] := x_ref_ss[7];
x_ref_hor[5, 8] := x_ref_ss[8];
x_ref_hor[6, 1] := x_ref_ss[1];
x_ref_hor[6, 2] := x_ref_ss[2];
x_ref_hor[6, 3] := x_ref_ss[3];
x_ref_hor[6, 4] := x_ref_ss[4];
x_ref_hor[6, 5] := x_ref_ss[5];
x_ref_hor[6, 6] := x_ref_ss[6];
x_ref_hor[6, 7] := x_ref_ss[7];
x_ref_hor[6, 8] := x_ref_ss[8];
x_ref_hor[7, 1] := x_ref_ss[1];
x_ref_hor[7, 2] := x_ref_ss[2];
x_ref_hor[7, 3] := x_ref_ss[3];
x_ref_hor[7, 4] := x_ref_ss[4];
x_ref_hor[7, 5] := x_ref_ss[5];
x_ref_hor[7, 6] := x_ref_ss[6];
x_ref_hor[7, 7] := x_ref_ss[7];
x_ref_hor[7, 8] := x_ref_ss[8];
x_ref_hor[8, 1] := x_ref_ss[1];
x_ref_hor[8, 2] := x_ref_ss[2];
x_ref_hor[8, 3] := x_ref_ss[3];
x_ref_hor[8, 4] := x_ref_ss[4];
x_ref_hor[8, 5] := x_ref_ss[5];
x_ref_hor[8, 6] := x_ref_ss[6];
x_ref_hor[8, 7] := x_ref_ss[7];
x_ref_hor[8, 8] := x_ref_ss[8];
u_ref_hor[0, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[0, 2] := 0.0;
u_ref_hor[0, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[0, 4] := 0.0;
u_ref_hor[1, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[1, 2] := 0.0;
u_ref_hor[1, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[1, 4] := 0.0;
u_ref_hor[2, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[2, 2] := 0.0;
u_ref_hor[2, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[2, 4] := 0.0;
u_ref_hor[3, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[3, 2] := 0.0;
u_ref_hor[3, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[3, 4] := 0.0;
u_ref_hor[4, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[4, 2] := 0.0;
u_ref_hor[4, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[4, 4] := 0.0;
u_ref_hor[5, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[5, 2] := 0.0;
u_ref_hor[5, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[5, 4] := 0.0;
u_ref_hor[6, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[6, 2] := 0.0;
u_ref_hor[6, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[6, 4] := 0.0;
u_ref_hor[7, 1] := 85.0 * (rRampSpeedTarget_rpm / 166.6667);
u_ref_hor[7, 2] := 0.0;
u_ref_hor[7, 3] := LIMIT(0.0, rSpUnderCoverPressure_bar * 62.0, 95.0);
u_ref_hor[7, 4] := 0.0;

(* --- 3.3 Execute Unrolled N=8 Receding-Horizon MPC Optimization --- *)
IF bCmdMPCEnable AND (NOT bSIF_SafetyFault) AND bOutSIF_STO_Healthy AND ((ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 7) OR (ePackMLState = 10)) THEN
    (* Warm-start shift control sequence u_seq[0..7] from previous horizon *)
    u_seq[0, 1] := u_seq[1, 1];
    u_seq[0, 2] := u_seq[1, 2];
    u_seq[0, 3] := u_seq[1, 3];
    u_seq[0, 4] := u_seq[1, 4];
    u_seq[1, 1] := u_seq[2, 1];
    u_seq[1, 2] := u_seq[2, 2];
    u_seq[1, 3] := u_seq[2, 3];
    u_seq[1, 4] := u_seq[2, 4];
    u_seq[2, 1] := u_seq[3, 1];
    u_seq[2, 2] := u_seq[3, 2];
    u_seq[2, 3] := u_seq[3, 3];
    u_seq[2, 4] := u_seq[3, 4];
    u_seq[3, 1] := u_seq[4, 1];
    u_seq[3, 2] := u_seq[4, 2];
    u_seq[3, 3] := u_seq[4, 3];
    u_seq[3, 4] := u_seq[4, 4];
    u_seq[4, 1] := u_seq[5, 1];
    u_seq[4, 2] := u_seq[5, 2];
    u_seq[4, 3] := u_seq[5, 3];
    u_seq[4, 4] := u_seq[5, 4];
    u_seq[5, 1] := u_seq[6, 1];
    u_seq[5, 2] := u_seq[6, 2];
    u_seq[5, 3] := u_seq[6, 3];
    u_seq[5, 4] := u_seq[6, 4];
    u_seq[6, 1] := u_seq[7, 1];
    u_seq[6, 2] := u_seq[7, 2];
    u_seq[6, 3] := u_seq[7, 3];
    u_seq[6, 4] := u_seq[7, 4];
    u_seq[7, 1] := u_seq[6, 1];
    u_seq[7, 2] := u_seq[6, 2];
    u_seq[7, 3] := u_seq[6, 3];
    u_seq[7, 4] := u_seq[6, 4];

    (* Load current observer state into horizon k=0 *)
    x_horizon[0, 1] := x_state[1];
    x_horizon[0, 2] := x_state[2];
    x_horizon[0, 3] := x_state[3];
    x_horizon[0, 4] := x_state[4];
    x_horizon[0, 5] := x_state[5];
    x_horizon[0, 6] := x_state[6];
    x_horizon[0, 7] := x_state[7];
    x_horizon[0, 8] := x_state[8];

    (* === Pass 1: Unrolled Forward Prediction Rollout (k=0..7) === *)
    x_horizon[1, 1] := (A_mat[1, 1] * x_horizon[0, 1]) + (A_mat[1, 2] * x_horizon[0, 2]) + (A_mat[1, 3] * x_horizon[0, 3]) + (A_mat[1, 4] * x_horizon[0, 4]) + (A_mat[1, 5] * x_horizon[0, 5]) + (A_mat[1, 6] * x_horizon[0, 6]) + (A_mat[1, 7] * x_horizon[0, 7]) + (A_mat[1, 8] * x_horizon[0, 8]) + (B_mat[1, 1] * u_seq[0, 1]) + (B_mat[1, 2] * u_seq[0, 2]) + (B_mat[1, 3] * u_seq[0, 3]) + (B_mat[1, 4] * u_seq[0, 4]);
    x_horizon[1, 2] := (A_mat[2, 1] * x_horizon[0, 1]) + (A_mat[2, 2] * x_horizon[0, 2]) + (A_mat[2, 3] * x_horizon[0, 3]) + (A_mat[2, 4] * x_horizon[0, 4]) + (A_mat[2, 5] * x_horizon[0, 5]) + (A_mat[2, 6] * x_horizon[0, 6]) + (A_mat[2, 7] * x_horizon[0, 7]) + (A_mat[2, 8] * x_horizon[0, 8]) + (B_mat[2, 1] * u_seq[0, 1]) + (B_mat[2, 2] * u_seq[0, 2]) + (B_mat[2, 3] * u_seq[0, 3]) + (B_mat[2, 4] * u_seq[0, 4]);
    x_horizon[1, 3] := (A_mat[3, 1] * x_horizon[0, 1]) + (A_mat[3, 2] * x_horizon[0, 2]) + (A_mat[3, 3] * x_horizon[0, 3]) + (A_mat[3, 4] * x_horizon[0, 4]) + (A_mat[3, 5] * x_horizon[0, 5]) + (A_mat[3, 6] * x_horizon[0, 6]) + (A_mat[3, 7] * x_horizon[0, 7]) + (A_mat[3, 8] * x_horizon[0, 8]) + (B_mat[3, 1] * u_seq[0, 1]) + (B_mat[3, 2] * u_seq[0, 2]) + (B_mat[3, 3] * u_seq[0, 3]) + (B_mat[3, 4] * u_seq[0, 4]);
    x_horizon[1, 4] := (A_mat[4, 1] * x_horizon[0, 1]) + (A_mat[4, 2] * x_horizon[0, 2]) + (A_mat[4, 3] * x_horizon[0, 3]) + (A_mat[4, 4] * x_horizon[0, 4]) + (A_mat[4, 5] * x_horizon[0, 5]) + (A_mat[4, 6] * x_horizon[0, 6]) + (A_mat[4, 7] * x_horizon[0, 7]) + (A_mat[4, 8] * x_horizon[0, 8]) + (B_mat[4, 1] * u_seq[0, 1]) + (B_mat[4, 2] * u_seq[0, 2]) + (B_mat[4, 3] * u_seq[0, 3]) + (B_mat[4, 4] * u_seq[0, 4]);
    x_horizon[1, 5] := (A_mat[5, 1] * x_horizon[0, 1]) + (A_mat[5, 2] * x_horizon[0, 2]) + (A_mat[5, 3] * x_horizon[0, 3]) + (A_mat[5, 4] * x_horizon[0, 4]) + (A_mat[5, 5] * x_horizon[0, 5]) + (A_mat[5, 6] * x_horizon[0, 6]) + (A_mat[5, 7] * x_horizon[0, 7]) + (A_mat[5, 8] * x_horizon[0, 8]) + (B_mat[5, 1] * u_seq[0, 1]) + (B_mat[5, 2] * u_seq[0, 2]) + (B_mat[5, 3] * u_seq[0, 3]) + (B_mat[5, 4] * u_seq[0, 4]);
    x_horizon[1, 6] := (A_mat[6, 1] * x_horizon[0, 1]) + (A_mat[6, 2] * x_horizon[0, 2]) + (A_mat[6, 3] * x_horizon[0, 3]) + (A_mat[6, 4] * x_horizon[0, 4]) + (A_mat[6, 5] * x_horizon[0, 5]) + (A_mat[6, 6] * x_horizon[0, 6]) + (A_mat[6, 7] * x_horizon[0, 7]) + (A_mat[6, 8] * x_horizon[0, 8]) + (B_mat[6, 1] * u_seq[0, 1]) + (B_mat[6, 2] * u_seq[0, 2]) + (B_mat[6, 3] * u_seq[0, 3]) + (B_mat[6, 4] * u_seq[0, 4]);
    x_horizon[1, 7] := (A_mat[7, 1] * x_horizon[0, 1]) + (A_mat[7, 2] * x_horizon[0, 2]) + (A_mat[7, 3] * x_horizon[0, 3]) + (A_mat[7, 4] * x_horizon[0, 4]) + (A_mat[7, 5] * x_horizon[0, 5]) + (A_mat[7, 6] * x_horizon[0, 6]) + (A_mat[7, 7] * x_horizon[0, 7]) + (A_mat[7, 8] * x_horizon[0, 8]) + (B_mat[7, 1] * u_seq[0, 1]) + (B_mat[7, 2] * u_seq[0, 2]) + (B_mat[7, 3] * u_seq[0, 3]) + (B_mat[7, 4] * u_seq[0, 4]);
    x_horizon[1, 8] := (A_mat[8, 1] * x_horizon[0, 1]) + (A_mat[8, 2] * x_horizon[0, 2]) + (A_mat[8, 3] * x_horizon[0, 3]) + (A_mat[8, 4] * x_horizon[0, 4]) + (A_mat[8, 5] * x_horizon[0, 5]) + (A_mat[8, 6] * x_horizon[0, 6]) + (A_mat[8, 7] * x_horizon[0, 7]) + (A_mat[8, 8] * x_horizon[0, 8]) + (B_mat[8, 1] * u_seq[0, 1]) + (B_mat[8, 2] * u_seq[0, 2]) + (B_mat[8, 3] * u_seq[0, 3]) + (B_mat[8, 4] * u_seq[0, 4]);
    x_horizon[2, 1] := (A_mat[1, 1] * x_horizon[1, 1]) + (A_mat[1, 2] * x_horizon[1, 2]) + (A_mat[1, 3] * x_horizon[1, 3]) + (A_mat[1, 4] * x_horizon[1, 4]) + (A_mat[1, 5] * x_horizon[1, 5]) + (A_mat[1, 6] * x_horizon[1, 6]) + (A_mat[1, 7] * x_horizon[1, 7]) + (A_mat[1, 8] * x_horizon[1, 8]) + (B_mat[1, 1] * u_seq[1, 1]) + (B_mat[1, 2] * u_seq[1, 2]) + (B_mat[1, 3] * u_seq[1, 3]) + (B_mat[1, 4] * u_seq[1, 4]);
    x_horizon[2, 2] := (A_mat[2, 1] * x_horizon[1, 1]) + (A_mat[2, 2] * x_horizon[1, 2]) + (A_mat[2, 3] * x_horizon[1, 3]) + (A_mat[2, 4] * x_horizon[1, 4]) + (A_mat[2, 5] * x_horizon[1, 5]) + (A_mat[2, 6] * x_horizon[1, 6]) + (A_mat[2, 7] * x_horizon[1, 7]) + (A_mat[2, 8] * x_horizon[1, 8]) + (B_mat[2, 1] * u_seq[1, 1]) + (B_mat[2, 2] * u_seq[1, 2]) + (B_mat[2, 3] * u_seq[1, 3]) + (B_mat[2, 4] * u_seq[1, 4]);
    x_horizon[2, 3] := (A_mat[3, 1] * x_horizon[1, 1]) + (A_mat[3, 2] * x_horizon[1, 2]) + (A_mat[3, 3] * x_horizon[1, 3]) + (A_mat[3, 4] * x_horizon[1, 4]) + (A_mat[3, 5] * x_horizon[1, 5]) + (A_mat[3, 6] * x_horizon[1, 6]) + (A_mat[3, 7] * x_horizon[1, 7]) + (A_mat[3, 8] * x_horizon[1, 8]) + (B_mat[3, 1] * u_seq[1, 1]) + (B_mat[3, 2] * u_seq[1, 2]) + (B_mat[3, 3] * u_seq[1, 3]) + (B_mat[3, 4] * u_seq[1, 4]);
    x_horizon[2, 4] := (A_mat[4, 1] * x_horizon[1, 1]) + (A_mat[4, 2] * x_horizon[1, 2]) + (A_mat[4, 3] * x_horizon[1, 3]) + (A_mat[4, 4] * x_horizon[1, 4]) + (A_mat[4, 5] * x_horizon[1, 5]) + (A_mat[4, 6] * x_horizon[1, 6]) + (A_mat[4, 7] * x_horizon[1, 7]) + (A_mat[4, 8] * x_horizon[1, 8]) + (B_mat[4, 1] * u_seq[1, 1]) + (B_mat[4, 2] * u_seq[1, 2]) + (B_mat[4, 3] * u_seq[1, 3]) + (B_mat[4, 4] * u_seq[1, 4]);
    x_horizon[2, 5] := (A_mat[5, 1] * x_horizon[1, 1]) + (A_mat[5, 2] * x_horizon[1, 2]) + (A_mat[5, 3] * x_horizon[1, 3]) + (A_mat[5, 4] * x_horizon[1, 4]) + (A_mat[5, 5] * x_horizon[1, 5]) + (A_mat[5, 6] * x_horizon[1, 6]) + (A_mat[5, 7] * x_horizon[1, 7]) + (A_mat[5, 8] * x_horizon[1, 8]) + (B_mat[5, 1] * u_seq[1, 1]) + (B_mat[5, 2] * u_seq[1, 2]) + (B_mat[5, 3] * u_seq[1, 3]) + (B_mat[5, 4] * u_seq[1, 4]);
    x_horizon[2, 6] := (A_mat[6, 1] * x_horizon[1, 1]) + (A_mat[6, 2] * x_horizon[1, 2]) + (A_mat[6, 3] * x_horizon[1, 3]) + (A_mat[6, 4] * x_horizon[1, 4]) + (A_mat[6, 5] * x_horizon[1, 5]) + (A_mat[6, 6] * x_horizon[1, 6]) + (A_mat[6, 7] * x_horizon[1, 7]) + (A_mat[6, 8] * x_horizon[1, 8]) + (B_mat[6, 1] * u_seq[1, 1]) + (B_mat[6, 2] * u_seq[1, 2]) + (B_mat[6, 3] * u_seq[1, 3]) + (B_mat[6, 4] * u_seq[1, 4]);
    x_horizon[2, 7] := (A_mat[7, 1] * x_horizon[1, 1]) + (A_mat[7, 2] * x_horizon[1, 2]) + (A_mat[7, 3] * x_horizon[1, 3]) + (A_mat[7, 4] * x_horizon[1, 4]) + (A_mat[7, 5] * x_horizon[1, 5]) + (A_mat[7, 6] * x_horizon[1, 6]) + (A_mat[7, 7] * x_horizon[1, 7]) + (A_mat[7, 8] * x_horizon[1, 8]) + (B_mat[7, 1] * u_seq[1, 1]) + (B_mat[7, 2] * u_seq[1, 2]) + (B_mat[7, 3] * u_seq[1, 3]) + (B_mat[7, 4] * u_seq[1, 4]);
    x_horizon[2, 8] := (A_mat[8, 1] * x_horizon[1, 1]) + (A_mat[8, 2] * x_horizon[1, 2]) + (A_mat[8, 3] * x_horizon[1, 3]) + (A_mat[8, 4] * x_horizon[1, 4]) + (A_mat[8, 5] * x_horizon[1, 5]) + (A_mat[8, 6] * x_horizon[1, 6]) + (A_mat[8, 7] * x_horizon[1, 7]) + (A_mat[8, 8] * x_horizon[1, 8]) + (B_mat[8, 1] * u_seq[1, 1]) + (B_mat[8, 2] * u_seq[1, 2]) + (B_mat[8, 3] * u_seq[1, 3]) + (B_mat[8, 4] * u_seq[1, 4]);
    x_horizon[3, 1] := (A_mat[1, 1] * x_horizon[2, 1]) + (A_mat[1, 2] * x_horizon[2, 2]) + (A_mat[1, 3] * x_horizon[2, 3]) + (A_mat[1, 4] * x_horizon[2, 4]) + (A_mat[1, 5] * x_horizon[2, 5]) + (A_mat[1, 6] * x_horizon[2, 6]) + (A_mat[1, 7] * x_horizon[2, 7]) + (A_mat[1, 8] * x_horizon[2, 8]) + (B_mat[1, 1] * u_seq[2, 1]) + (B_mat[1, 2] * u_seq[2, 2]) + (B_mat[1, 3] * u_seq[2, 3]) + (B_mat[1, 4] * u_seq[2, 4]);
    x_horizon[3, 2] := (A_mat[2, 1] * x_horizon[2, 1]) + (A_mat[2, 2] * x_horizon[2, 2]) + (A_mat[2, 3] * x_horizon[2, 3]) + (A_mat[2, 4] * x_horizon[2, 4]) + (A_mat[2, 5] * x_horizon[2, 5]) + (A_mat[2, 6] * x_horizon[2, 6]) + (A_mat[2, 7] * x_horizon[2, 7]) + (A_mat[2, 8] * x_horizon[2, 8]) + (B_mat[2, 1] * u_seq[2, 1]) + (B_mat[2, 2] * u_seq[2, 2]) + (B_mat[2, 3] * u_seq[2, 3]) + (B_mat[2, 4] * u_seq[2, 4]);
    x_horizon[3, 3] := (A_mat[3, 1] * x_horizon[2, 1]) + (A_mat[3, 2] * x_horizon[2, 2]) + (A_mat[3, 3] * x_horizon[2, 3]) + (A_mat[3, 4] * x_horizon[2, 4]) + (A_mat[3, 5] * x_horizon[2, 5]) + (A_mat[3, 6] * x_horizon[2, 6]) + (A_mat[3, 7] * x_horizon[2, 7]) + (A_mat[3, 8] * x_horizon[2, 8]) + (B_mat[3, 1] * u_seq[2, 1]) + (B_mat[3, 2] * u_seq[2, 2]) + (B_mat[3, 3] * u_seq[2, 3]) + (B_mat[3, 4] * u_seq[2, 4]);
    x_horizon[3, 4] := (A_mat[4, 1] * x_horizon[2, 1]) + (A_mat[4, 2] * x_horizon[2, 2]) + (A_mat[4, 3] * x_horizon[2, 3]) + (A_mat[4, 4] * x_horizon[2, 4]) + (A_mat[4, 5] * x_horizon[2, 5]) + (A_mat[4, 6] * x_horizon[2, 6]) + (A_mat[4, 7] * x_horizon[2, 7]) + (A_mat[4, 8] * x_horizon[2, 8]) + (B_mat[4, 1] * u_seq[2, 1]) + (B_mat[4, 2] * u_seq[2, 2]) + (B_mat[4, 3] * u_seq[2, 3]) + (B_mat[4, 4] * u_seq[2, 4]);
    x_horizon[3, 5] := (A_mat[5, 1] * x_horizon[2, 1]) + (A_mat[5, 2] * x_horizon[2, 2]) + (A_mat[5, 3] * x_horizon[2, 3]) + (A_mat[5, 4] * x_horizon[2, 4]) + (A_mat[5, 5] * x_horizon[2, 5]) + (A_mat[5, 6] * x_horizon[2, 6]) + (A_mat[5, 7] * x_horizon[2, 7]) + (A_mat[5, 8] * x_horizon[2, 8]) + (B_mat[5, 1] * u_seq[2, 1]) + (B_mat[5, 2] * u_seq[2, 2]) + (B_mat[5, 3] * u_seq[2, 3]) + (B_mat[5, 4] * u_seq[2, 4]);
    x_horizon[3, 6] := (A_mat[6, 1] * x_horizon[2, 1]) + (A_mat[6, 2] * x_horizon[2, 2]) + (A_mat[6, 3] * x_horizon[2, 3]) + (A_mat[6, 4] * x_horizon[2, 4]) + (A_mat[6, 5] * x_horizon[2, 5]) + (A_mat[6, 6] * x_horizon[2, 6]) + (A_mat[6, 7] * x_horizon[2, 7]) + (A_mat[6, 8] * x_horizon[2, 8]) + (B_mat[6, 1] * u_seq[2, 1]) + (B_mat[6, 2] * u_seq[2, 2]) + (B_mat[6, 3] * u_seq[2, 3]) + (B_mat[6, 4] * u_seq[2, 4]);
    x_horizon[3, 7] := (A_mat[7, 1] * x_horizon[2, 1]) + (A_mat[7, 2] * x_horizon[2, 2]) + (A_mat[7, 3] * x_horizon[2, 3]) + (A_mat[7, 4] * x_horizon[2, 4]) + (A_mat[7, 5] * x_horizon[2, 5]) + (A_mat[7, 6] * x_horizon[2, 6]) + (A_mat[7, 7] * x_horizon[2, 7]) + (A_mat[7, 8] * x_horizon[2, 8]) + (B_mat[7, 1] * u_seq[2, 1]) + (B_mat[7, 2] * u_seq[2, 2]) + (B_mat[7, 3] * u_seq[2, 3]) + (B_mat[7, 4] * u_seq[2, 4]);
    x_horizon[3, 8] := (A_mat[8, 1] * x_horizon[2, 1]) + (A_mat[8, 2] * x_horizon[2, 2]) + (A_mat[8, 3] * x_horizon[2, 3]) + (A_mat[8, 4] * x_horizon[2, 4]) + (A_mat[8, 5] * x_horizon[2, 5]) + (A_mat[8, 6] * x_horizon[2, 6]) + (A_mat[8, 7] * x_horizon[2, 7]) + (A_mat[8, 8] * x_horizon[2, 8]) + (B_mat[8, 1] * u_seq[2, 1]) + (B_mat[8, 2] * u_seq[2, 2]) + (B_mat[8, 3] * u_seq[2, 3]) + (B_mat[8, 4] * u_seq[2, 4]);
    x_horizon[4, 1] := (A_mat[1, 1] * x_horizon[3, 1]) + (A_mat[1, 2] * x_horizon[3, 2]) + (A_mat[1, 3] * x_horizon[3, 3]) + (A_mat[1, 4] * x_horizon[3, 4]) + (A_mat[1, 5] * x_horizon[3, 5]) + (A_mat[1, 6] * x_horizon[3, 6]) + (A_mat[1, 7] * x_horizon[3, 7]) + (A_mat[1, 8] * x_horizon[3, 8]) + (B_mat[1, 1] * u_seq[3, 1]) + (B_mat[1, 2] * u_seq[3, 2]) + (B_mat[1, 3] * u_seq[3, 3]) + (B_mat[1, 4] * u_seq[3, 4]);
    x_horizon[4, 2] := (A_mat[2, 1] * x_horizon[3, 1]) + (A_mat[2, 2] * x_horizon[3, 2]) + (A_mat[2, 3] * x_horizon[3, 3]) + (A_mat[2, 4] * x_horizon[3, 4]) + (A_mat[2, 5] * x_horizon[3, 5]) + (A_mat[2, 6] * x_horizon[3, 6]) + (A_mat[2, 7] * x_horizon[3, 7]) + (A_mat[2, 8] * x_horizon[3, 8]) + (B_mat[2, 1] * u_seq[3, 1]) + (B_mat[2, 2] * u_seq[3, 2]) + (B_mat[2, 3] * u_seq[3, 3]) + (B_mat[2, 4] * u_seq[3, 4]);
    x_horizon[4, 3] := (A_mat[3, 1] * x_horizon[3, 1]) + (A_mat[3, 2] * x_horizon[3, 2]) + (A_mat[3, 3] * x_horizon[3, 3]) + (A_mat[3, 4] * x_horizon[3, 4]) + (A_mat[3, 5] * x_horizon[3, 5]) + (A_mat[3, 6] * x_horizon[3, 6]) + (A_mat[3, 7] * x_horizon[3, 7]) + (A_mat[3, 8] * x_horizon[3, 8]) + (B_mat[3, 1] * u_seq[3, 1]) + (B_mat[3, 2] * u_seq[3, 2]) + (B_mat[3, 3] * u_seq[3, 3]) + (B_mat[3, 4] * u_seq[3, 4]);
    x_horizon[4, 4] := (A_mat[4, 1] * x_horizon[3, 1]) + (A_mat[4, 2] * x_horizon[3, 2]) + (A_mat[4, 3] * x_horizon[3, 3]) + (A_mat[4, 4] * x_horizon[3, 4]) + (A_mat[4, 5] * x_horizon[3, 5]) + (A_mat[4, 6] * x_horizon[3, 6]) + (A_mat[4, 7] * x_horizon[3, 7]) + (A_mat[4, 8] * x_horizon[3, 8]) + (B_mat[4, 1] * u_seq[3, 1]) + (B_mat[4, 2] * u_seq[3, 2]) + (B_mat[4, 3] * u_seq[3, 3]) + (B_mat[4, 4] * u_seq[3, 4]);
    x_horizon[4, 5] := (A_mat[5, 1] * x_horizon[3, 1]) + (A_mat[5, 2] * x_horizon[3, 2]) + (A_mat[5, 3] * x_horizon[3, 3]) + (A_mat[5, 4] * x_horizon[3, 4]) + (A_mat[5, 5] * x_horizon[3, 5]) + (A_mat[5, 6] * x_horizon[3, 6]) + (A_mat[5, 7] * x_horizon[3, 7]) + (A_mat[5, 8] * x_horizon[3, 8]) + (B_mat[5, 1] * u_seq[3, 1]) + (B_mat[5, 2] * u_seq[3, 2]) + (B_mat[5, 3] * u_seq[3, 3]) + (B_mat[5, 4] * u_seq[3, 4]);
    x_horizon[4, 6] := (A_mat[6, 1] * x_horizon[3, 1]) + (A_mat[6, 2] * x_horizon[3, 2]) + (A_mat[6, 3] * x_horizon[3, 3]) + (A_mat[6, 4] * x_horizon[3, 4]) + (A_mat[6, 5] * x_horizon[3, 5]) + (A_mat[6, 6] * x_horizon[3, 6]) + (A_mat[6, 7] * x_horizon[3, 7]) + (A_mat[6, 8] * x_horizon[3, 8]) + (B_mat[6, 1] * u_seq[3, 1]) + (B_mat[6, 2] * u_seq[3, 2]) + (B_mat[6, 3] * u_seq[3, 3]) + (B_mat[6, 4] * u_seq[3, 4]);
    x_horizon[4, 7] := (A_mat[7, 1] * x_horizon[3, 1]) + (A_mat[7, 2] * x_horizon[3, 2]) + (A_mat[7, 3] * x_horizon[3, 3]) + (A_mat[7, 4] * x_horizon[3, 4]) + (A_mat[7, 5] * x_horizon[3, 5]) + (A_mat[7, 6] * x_horizon[3, 6]) + (A_mat[7, 7] * x_horizon[3, 7]) + (A_mat[7, 8] * x_horizon[3, 8]) + (B_mat[7, 1] * u_seq[3, 1]) + (B_mat[7, 2] * u_seq[3, 2]) + (B_mat[7, 3] * u_seq[3, 3]) + (B_mat[7, 4] * u_seq[3, 4]);
    x_horizon[4, 8] := (A_mat[8, 1] * x_horizon[3, 1]) + (A_mat[8, 2] * x_horizon[3, 2]) + (A_mat[8, 3] * x_horizon[3, 3]) + (A_mat[8, 4] * x_horizon[3, 4]) + (A_mat[8, 5] * x_horizon[3, 5]) + (A_mat[8, 6] * x_horizon[3, 6]) + (A_mat[8, 7] * x_horizon[3, 7]) + (A_mat[8, 8] * x_horizon[3, 8]) + (B_mat[8, 1] * u_seq[3, 1]) + (B_mat[8, 2] * u_seq[3, 2]) + (B_mat[8, 3] * u_seq[3, 3]) + (B_mat[8, 4] * u_seq[3, 4]);
    x_horizon[5, 1] := (A_mat[1, 1] * x_horizon[4, 1]) + (A_mat[1, 2] * x_horizon[4, 2]) + (A_mat[1, 3] * x_horizon[4, 3]) + (A_mat[1, 4] * x_horizon[4, 4]) + (A_mat[1, 5] * x_horizon[4, 5]) + (A_mat[1, 6] * x_horizon[4, 6]) + (A_mat[1, 7] * x_horizon[4, 7]) + (A_mat[1, 8] * x_horizon[4, 8]) + (B_mat[1, 1] * u_seq[4, 1]) + (B_mat[1, 2] * u_seq[4, 2]) + (B_mat[1, 3] * u_seq[4, 3]) + (B_mat[1, 4] * u_seq[4, 4]);
    x_horizon[5, 2] := (A_mat[2, 1] * x_horizon[4, 1]) + (A_mat[2, 2] * x_horizon[4, 2]) + (A_mat[2, 3] * x_horizon[4, 3]) + (A_mat[2, 4] * x_horizon[4, 4]) + (A_mat[2, 5] * x_horizon[4, 5]) + (A_mat[2, 6] * x_horizon[4, 6]) + (A_mat[2, 7] * x_horizon[4, 7]) + (A_mat[2, 8] * x_horizon[4, 8]) + (B_mat[2, 1] * u_seq[4, 1]) + (B_mat[2, 2] * u_seq[4, 2]) + (B_mat[2, 3] * u_seq[4, 3]) + (B_mat[2, 4] * u_seq[4, 4]);
    x_horizon[5, 3] := (A_mat[3, 1] * x_horizon[4, 1]) + (A_mat[3, 2] * x_horizon[4, 2]) + (A_mat[3, 3] * x_horizon[4, 3]) + (A_mat[3, 4] * x_horizon[4, 4]) + (A_mat[3, 5] * x_horizon[4, 5]) + (A_mat[3, 6] * x_horizon[4, 6]) + (A_mat[3, 7] * x_horizon[4, 7]) + (A_mat[3, 8] * x_horizon[4, 8]) + (B_mat[3, 1] * u_seq[4, 1]) + (B_mat[3, 2] * u_seq[4, 2]) + (B_mat[3, 3] * u_seq[4, 3]) + (B_mat[3, 4] * u_seq[4, 4]);
    x_horizon[5, 4] := (A_mat[4, 1] * x_horizon[4, 1]) + (A_mat[4, 2] * x_horizon[4, 2]) + (A_mat[4, 3] * x_horizon[4, 3]) + (A_mat[4, 4] * x_horizon[4, 4]) + (A_mat[4, 5] * x_horizon[4, 5]) + (A_mat[4, 6] * x_horizon[4, 6]) + (A_mat[4, 7] * x_horizon[4, 7]) + (A_mat[4, 8] * x_horizon[4, 8]) + (B_mat[4, 1] * u_seq[4, 1]) + (B_mat[4, 2] * u_seq[4, 2]) + (B_mat[4, 3] * u_seq[4, 3]) + (B_mat[4, 4] * u_seq[4, 4]);
    x_horizon[5, 5] := (A_mat[5, 1] * x_horizon[4, 1]) + (A_mat[5, 2] * x_horizon[4, 2]) + (A_mat[5, 3] * x_horizon[4, 3]) + (A_mat[5, 4] * x_horizon[4, 4]) + (A_mat[5, 5] * x_horizon[4, 5]) + (A_mat[5, 6] * x_horizon[4, 6]) + (A_mat[5, 7] * x_horizon[4, 7]) + (A_mat[5, 8] * x_horizon[4, 8]) + (B_mat[5, 1] * u_seq[4, 1]) + (B_mat[5, 2] * u_seq[4, 2]) + (B_mat[5, 3] * u_seq[4, 3]) + (B_mat[5, 4] * u_seq[4, 4]);
    x_horizon[5, 6] := (A_mat[6, 1] * x_horizon[4, 1]) + (A_mat[6, 2] * x_horizon[4, 2]) + (A_mat[6, 3] * x_horizon[4, 3]) + (A_mat[6, 4] * x_horizon[4, 4]) + (A_mat[6, 5] * x_horizon[4, 5]) + (A_mat[6, 6] * x_horizon[4, 6]) + (A_mat[6, 7] * x_horizon[4, 7]) + (A_mat[6, 8] * x_horizon[4, 8]) + (B_mat[6, 1] * u_seq[4, 1]) + (B_mat[6, 2] * u_seq[4, 2]) + (B_mat[6, 3] * u_seq[4, 3]) + (B_mat[6, 4] * u_seq[4, 4]);
    x_horizon[5, 7] := (A_mat[7, 1] * x_horizon[4, 1]) + (A_mat[7, 2] * x_horizon[4, 2]) + (A_mat[7, 3] * x_horizon[4, 3]) + (A_mat[7, 4] * x_horizon[4, 4]) + (A_mat[7, 5] * x_horizon[4, 5]) + (A_mat[7, 6] * x_horizon[4, 6]) + (A_mat[7, 7] * x_horizon[4, 7]) + (A_mat[7, 8] * x_horizon[4, 8]) + (B_mat[7, 1] * u_seq[4, 1]) + (B_mat[7, 2] * u_seq[4, 2]) + (B_mat[7, 3] * u_seq[4, 3]) + (B_mat[7, 4] * u_seq[4, 4]);
    x_horizon[5, 8] := (A_mat[8, 1] * x_horizon[4, 1]) + (A_mat[8, 2] * x_horizon[4, 2]) + (A_mat[8, 3] * x_horizon[4, 3]) + (A_mat[8, 4] * x_horizon[4, 4]) + (A_mat[8, 5] * x_horizon[4, 5]) + (A_mat[8, 6] * x_horizon[4, 6]) + (A_mat[8, 7] * x_horizon[4, 7]) + (A_mat[8, 8] * x_horizon[4, 8]) + (B_mat[8, 1] * u_seq[4, 1]) + (B_mat[8, 2] * u_seq[4, 2]) + (B_mat[8, 3] * u_seq[4, 3]) + (B_mat[8, 4] * u_seq[4, 4]);
    x_horizon[6, 1] := (A_mat[1, 1] * x_horizon[5, 1]) + (A_mat[1, 2] * x_horizon[5, 2]) + (A_mat[1, 3] * x_horizon[5, 3]) + (A_mat[1, 4] * x_horizon[5, 4]) + (A_mat[1, 5] * x_horizon[5, 5]) + (A_mat[1, 6] * x_horizon[5, 6]) + (A_mat[1, 7] * x_horizon[5, 7]) + (A_mat[1, 8] * x_horizon[5, 8]) + (B_mat[1, 1] * u_seq[5, 1]) + (B_mat[1, 2] * u_seq[5, 2]) + (B_mat[1, 3] * u_seq[5, 3]) + (B_mat[1, 4] * u_seq[5, 4]);
    x_horizon[6, 2] := (A_mat[2, 1] * x_horizon[5, 1]) + (A_mat[2, 2] * x_horizon[5, 2]) + (A_mat[2, 3] * x_horizon[5, 3]) + (A_mat[2, 4] * x_horizon[5, 4]) + (A_mat[2, 5] * x_horizon[5, 5]) + (A_mat[2, 6] * x_horizon[5, 6]) + (A_mat[2, 7] * x_horizon[5, 7]) + (A_mat[2, 8] * x_horizon[5, 8]) + (B_mat[2, 1] * u_seq[5, 1]) + (B_mat[2, 2] * u_seq[5, 2]) + (B_mat[2, 3] * u_seq[5, 3]) + (B_mat[2, 4] * u_seq[5, 4]);
    x_horizon[6, 3] := (A_mat[3, 1] * x_horizon[5, 1]) + (A_mat[3, 2] * x_horizon[5, 2]) + (A_mat[3, 3] * x_horizon[5, 3]) + (A_mat[3, 4] * x_horizon[5, 4]) + (A_mat[3, 5] * x_horizon[5, 5]) + (A_mat[3, 6] * x_horizon[5, 6]) + (A_mat[3, 7] * x_horizon[5, 7]) + (A_mat[3, 8] * x_horizon[5, 8]) + (B_mat[3, 1] * u_seq[5, 1]) + (B_mat[3, 2] * u_seq[5, 2]) + (B_mat[3, 3] * u_seq[5, 3]) + (B_mat[3, 4] * u_seq[5, 4]);
    x_horizon[6, 4] := (A_mat[4, 1] * x_horizon[5, 1]) + (A_mat[4, 2] * x_horizon[5, 2]) + (A_mat[4, 3] * x_horizon[5, 3]) + (A_mat[4, 4] * x_horizon[5, 4]) + (A_mat[4, 5] * x_horizon[5, 5]) + (A_mat[4, 6] * x_horizon[5, 6]) + (A_mat[4, 7] * x_horizon[5, 7]) + (A_mat[4, 8] * x_horizon[5, 8]) + (B_mat[4, 1] * u_seq[5, 1]) + (B_mat[4, 2] * u_seq[5, 2]) + (B_mat[4, 3] * u_seq[5, 3]) + (B_mat[4, 4] * u_seq[5, 4]);
    x_horizon[6, 5] := (A_mat[5, 1] * x_horizon[5, 1]) + (A_mat[5, 2] * x_horizon[5, 2]) + (A_mat[5, 3] * x_horizon[5, 3]) + (A_mat[5, 4] * x_horizon[5, 4]) + (A_mat[5, 5] * x_horizon[5, 5]) + (A_mat[5, 6] * x_horizon[5, 6]) + (A_mat[5, 7] * x_horizon[5, 7]) + (A_mat[5, 8] * x_horizon[5, 8]) + (B_mat[5, 1] * u_seq[5, 1]) + (B_mat[5, 2] * u_seq[5, 2]) + (B_mat[5, 3] * u_seq[5, 3]) + (B_mat[5, 4] * u_seq[5, 4]);
    x_horizon[6, 6] := (A_mat[6, 1] * x_horizon[5, 1]) + (A_mat[6, 2] * x_horizon[5, 2]) + (A_mat[6, 3] * x_horizon[5, 3]) + (A_mat[6, 4] * x_horizon[5, 4]) + (A_mat[6, 5] * x_horizon[5, 5]) + (A_mat[6, 6] * x_horizon[5, 6]) + (A_mat[6, 7] * x_horizon[5, 7]) + (A_mat[6, 8] * x_horizon[5, 8]) + (B_mat[6, 1] * u_seq[5, 1]) + (B_mat[6, 2] * u_seq[5, 2]) + (B_mat[6, 3] * u_seq[5, 3]) + (B_mat[6, 4] * u_seq[5, 4]);
    x_horizon[6, 7] := (A_mat[7, 1] * x_horizon[5, 1]) + (A_mat[7, 2] * x_horizon[5, 2]) + (A_mat[7, 3] * x_horizon[5, 3]) + (A_mat[7, 4] * x_horizon[5, 4]) + (A_mat[7, 5] * x_horizon[5, 5]) + (A_mat[7, 6] * x_horizon[5, 6]) + (A_mat[7, 7] * x_horizon[5, 7]) + (A_mat[7, 8] * x_horizon[5, 8]) + (B_mat[7, 1] * u_seq[5, 1]) + (B_mat[7, 2] * u_seq[5, 2]) + (B_mat[7, 3] * u_seq[5, 3]) + (B_mat[7, 4] * u_seq[5, 4]);
    x_horizon[6, 8] := (A_mat[8, 1] * x_horizon[5, 1]) + (A_mat[8, 2] * x_horizon[5, 2]) + (A_mat[8, 3] * x_horizon[5, 3]) + (A_mat[8, 4] * x_horizon[5, 4]) + (A_mat[8, 5] * x_horizon[5, 5]) + (A_mat[8, 6] * x_horizon[5, 6]) + (A_mat[8, 7] * x_horizon[5, 7]) + (A_mat[8, 8] * x_horizon[5, 8]) + (B_mat[8, 1] * u_seq[5, 1]) + (B_mat[8, 2] * u_seq[5, 2]) + (B_mat[8, 3] * u_seq[5, 3]) + (B_mat[8, 4] * u_seq[5, 4]);
    x_horizon[7, 1] := (A_mat[1, 1] * x_horizon[6, 1]) + (A_mat[1, 2] * x_horizon[6, 2]) + (A_mat[1, 3] * x_horizon[6, 3]) + (A_mat[1, 4] * x_horizon[6, 4]) + (A_mat[1, 5] * x_horizon[6, 5]) + (A_mat[1, 6] * x_horizon[6, 6]) + (A_mat[1, 7] * x_horizon[6, 7]) + (A_mat[1, 8] * x_horizon[6, 8]) + (B_mat[1, 1] * u_seq[6, 1]) + (B_mat[1, 2] * u_seq[6, 2]) + (B_mat[1, 3] * u_seq[6, 3]) + (B_mat[1, 4] * u_seq[6, 4]);
    x_horizon[7, 2] := (A_mat[2, 1] * x_horizon[6, 1]) + (A_mat[2, 2] * x_horizon[6, 2]) + (A_mat[2, 3] * x_horizon[6, 3]) + (A_mat[2, 4] * x_horizon[6, 4]) + (A_mat[2, 5] * x_horizon[6, 5]) + (A_mat[2, 6] * x_horizon[6, 6]) + (A_mat[2, 7] * x_horizon[6, 7]) + (A_mat[2, 8] * x_horizon[6, 8]) + (B_mat[2, 1] * u_seq[6, 1]) + (B_mat[2, 2] * u_seq[6, 2]) + (B_mat[2, 3] * u_seq[6, 3]) + (B_mat[2, 4] * u_seq[6, 4]);
    x_horizon[7, 3] := (A_mat[3, 1] * x_horizon[6, 1]) + (A_mat[3, 2] * x_horizon[6, 2]) + (A_mat[3, 3] * x_horizon[6, 3]) + (A_mat[3, 4] * x_horizon[6, 4]) + (A_mat[3, 5] * x_horizon[6, 5]) + (A_mat[3, 6] * x_horizon[6, 6]) + (A_mat[3, 7] * x_horizon[6, 7]) + (A_mat[3, 8] * x_horizon[6, 8]) + (B_mat[3, 1] * u_seq[6, 1]) + (B_mat[3, 2] * u_seq[6, 2]) + (B_mat[3, 3] * u_seq[6, 3]) + (B_mat[3, 4] * u_seq[6, 4]);
    x_horizon[7, 4] := (A_mat[4, 1] * x_horizon[6, 1]) + (A_mat[4, 2] * x_horizon[6, 2]) + (A_mat[4, 3] * x_horizon[6, 3]) + (A_mat[4, 4] * x_horizon[6, 4]) + (A_mat[4, 5] * x_horizon[6, 5]) + (A_mat[4, 6] * x_horizon[6, 6]) + (A_mat[4, 7] * x_horizon[6, 7]) + (A_mat[4, 8] * x_horizon[6, 8]) + (B_mat[4, 1] * u_seq[6, 1]) + (B_mat[4, 2] * u_seq[6, 2]) + (B_mat[4, 3] * u_seq[6, 3]) + (B_mat[4, 4] * u_seq[6, 4]);
    x_horizon[7, 5] := (A_mat[5, 1] * x_horizon[6, 1]) + (A_mat[5, 2] * x_horizon[6, 2]) + (A_mat[5, 3] * x_horizon[6, 3]) + (A_mat[5, 4] * x_horizon[6, 4]) + (A_mat[5, 5] * x_horizon[6, 5]) + (A_mat[5, 6] * x_horizon[6, 6]) + (A_mat[5, 7] * x_horizon[6, 7]) + (A_mat[5, 8] * x_horizon[6, 8]) + (B_mat[5, 1] * u_seq[6, 1]) + (B_mat[5, 2] * u_seq[6, 2]) + (B_mat[5, 3] * u_seq[6, 3]) + (B_mat[5, 4] * u_seq[6, 4]);
    x_horizon[7, 6] := (A_mat[6, 1] * x_horizon[6, 1]) + (A_mat[6, 2] * x_horizon[6, 2]) + (A_mat[6, 3] * x_horizon[6, 3]) + (A_mat[6, 4] * x_horizon[6, 4]) + (A_mat[6, 5] * x_horizon[6, 5]) + (A_mat[6, 6] * x_horizon[6, 6]) + (A_mat[6, 7] * x_horizon[6, 7]) + (A_mat[6, 8] * x_horizon[6, 8]) + (B_mat[6, 1] * u_seq[6, 1]) + (B_mat[6, 2] * u_seq[6, 2]) + (B_mat[6, 3] * u_seq[6, 3]) + (B_mat[6, 4] * u_seq[6, 4]);
    x_horizon[7, 7] := (A_mat[7, 1] * x_horizon[6, 1]) + (A_mat[7, 2] * x_horizon[6, 2]) + (A_mat[7, 3] * x_horizon[6, 3]) + (A_mat[7, 4] * x_horizon[6, 4]) + (A_mat[7, 5] * x_horizon[6, 5]) + (A_mat[7, 6] * x_horizon[6, 6]) + (A_mat[7, 7] * x_horizon[6, 7]) + (A_mat[7, 8] * x_horizon[6, 8]) + (B_mat[7, 1] * u_seq[6, 1]) + (B_mat[7, 2] * u_seq[6, 2]) + (B_mat[7, 3] * u_seq[6, 3]) + (B_mat[7, 4] * u_seq[6, 4]);
    x_horizon[7, 8] := (A_mat[8, 1] * x_horizon[6, 1]) + (A_mat[8, 2] * x_horizon[6, 2]) + (A_mat[8, 3] * x_horizon[6, 3]) + (A_mat[8, 4] * x_horizon[6, 4]) + (A_mat[8, 5] * x_horizon[6, 5]) + (A_mat[8, 6] * x_horizon[6, 6]) + (A_mat[8, 7] * x_horizon[6, 7]) + (A_mat[8, 8] * x_horizon[6, 8]) + (B_mat[8, 1] * u_seq[6, 1]) + (B_mat[8, 2] * u_seq[6, 2]) + (B_mat[8, 3] * u_seq[6, 3]) + (B_mat[8, 4] * u_seq[6, 4]);
    x_horizon[8, 1] := (A_mat[1, 1] * x_horizon[7, 1]) + (A_mat[1, 2] * x_horizon[7, 2]) + (A_mat[1, 3] * x_horizon[7, 3]) + (A_mat[1, 4] * x_horizon[7, 4]) + (A_mat[1, 5] * x_horizon[7, 5]) + (A_mat[1, 6] * x_horizon[7, 6]) + (A_mat[1, 7] * x_horizon[7, 7]) + (A_mat[1, 8] * x_horizon[7, 8]) + (B_mat[1, 1] * u_seq[7, 1]) + (B_mat[1, 2] * u_seq[7, 2]) + (B_mat[1, 3] * u_seq[7, 3]) + (B_mat[1, 4] * u_seq[7, 4]);
    x_horizon[8, 2] := (A_mat[2, 1] * x_horizon[7, 1]) + (A_mat[2, 2] * x_horizon[7, 2]) + (A_mat[2, 3] * x_horizon[7, 3]) + (A_mat[2, 4] * x_horizon[7, 4]) + (A_mat[2, 5] * x_horizon[7, 5]) + (A_mat[2, 6] * x_horizon[7, 6]) + (A_mat[2, 7] * x_horizon[7, 7]) + (A_mat[2, 8] * x_horizon[7, 8]) + (B_mat[2, 1] * u_seq[7, 1]) + (B_mat[2, 2] * u_seq[7, 2]) + (B_mat[2, 3] * u_seq[7, 3]) + (B_mat[2, 4] * u_seq[7, 4]);
    x_horizon[8, 3] := (A_mat[3, 1] * x_horizon[7, 1]) + (A_mat[3, 2] * x_horizon[7, 2]) + (A_mat[3, 3] * x_horizon[7, 3]) + (A_mat[3, 4] * x_horizon[7, 4]) + (A_mat[3, 5] * x_horizon[7, 5]) + (A_mat[3, 6] * x_horizon[7, 6]) + (A_mat[3, 7] * x_horizon[7, 7]) + (A_mat[3, 8] * x_horizon[7, 8]) + (B_mat[3, 1] * u_seq[7, 1]) + (B_mat[3, 2] * u_seq[7, 2]) + (B_mat[3, 3] * u_seq[7, 3]) + (B_mat[3, 4] * u_seq[7, 4]);
    x_horizon[8, 4] := (A_mat[4, 1] * x_horizon[7, 1]) + (A_mat[4, 2] * x_horizon[7, 2]) + (A_mat[4, 3] * x_horizon[7, 3]) + (A_mat[4, 4] * x_horizon[7, 4]) + (A_mat[4, 5] * x_horizon[7, 5]) + (A_mat[4, 6] * x_horizon[7, 6]) + (A_mat[4, 7] * x_horizon[7, 7]) + (A_mat[4, 8] * x_horizon[7, 8]) + (B_mat[4, 1] * u_seq[7, 1]) + (B_mat[4, 2] * u_seq[7, 2]) + (B_mat[4, 3] * u_seq[7, 3]) + (B_mat[4, 4] * u_seq[7, 4]);
    x_horizon[8, 5] := (A_mat[5, 1] * x_horizon[7, 1]) + (A_mat[5, 2] * x_horizon[7, 2]) + (A_mat[5, 3] * x_horizon[7, 3]) + (A_mat[5, 4] * x_horizon[7, 4]) + (A_mat[5, 5] * x_horizon[7, 5]) + (A_mat[5, 6] * x_horizon[7, 6]) + (A_mat[5, 7] * x_horizon[7, 7]) + (A_mat[5, 8] * x_horizon[7, 8]) + (B_mat[5, 1] * u_seq[7, 1]) + (B_mat[5, 2] * u_seq[7, 2]) + (B_mat[5, 3] * u_seq[7, 3]) + (B_mat[5, 4] * u_seq[7, 4]);
    x_horizon[8, 6] := (A_mat[6, 1] * x_horizon[7, 1]) + (A_mat[6, 2] * x_horizon[7, 2]) + (A_mat[6, 3] * x_horizon[7, 3]) + (A_mat[6, 4] * x_horizon[7, 4]) + (A_mat[6, 5] * x_horizon[7, 5]) + (A_mat[6, 6] * x_horizon[7, 6]) + (A_mat[6, 7] * x_horizon[7, 7]) + (A_mat[6, 8] * x_horizon[7, 8]) + (B_mat[6, 1] * u_seq[7, 1]) + (B_mat[6, 2] * u_seq[7, 2]) + (B_mat[6, 3] * u_seq[7, 3]) + (B_mat[6, 4] * u_seq[7, 4]);
    x_horizon[8, 7] := (A_mat[7, 1] * x_horizon[7, 1]) + (A_mat[7, 2] * x_horizon[7, 2]) + (A_mat[7, 3] * x_horizon[7, 3]) + (A_mat[7, 4] * x_horizon[7, 4]) + (A_mat[7, 5] * x_horizon[7, 5]) + (A_mat[7, 6] * x_horizon[7, 6]) + (A_mat[7, 7] * x_horizon[7, 7]) + (A_mat[7, 8] * x_horizon[7, 8]) + (B_mat[7, 1] * u_seq[7, 1]) + (B_mat[7, 2] * u_seq[7, 2]) + (B_mat[7, 3] * u_seq[7, 3]) + (B_mat[7, 4] * u_seq[7, 4]);
    x_horizon[8, 8] := (A_mat[8, 1] * x_horizon[7, 1]) + (A_mat[8, 2] * x_horizon[7, 2]) + (A_mat[8, 3] * x_horizon[7, 3]) + (A_mat[8, 4] * x_horizon[7, 4]) + (A_mat[8, 5] * x_horizon[7, 5]) + (A_mat[8, 6] * x_horizon[7, 6]) + (A_mat[8, 7] * x_horizon[7, 7]) + (A_mat[8, 8] * x_horizon[7, 8]) + (B_mat[8, 1] * u_seq[7, 1]) + (B_mat[8, 2] * u_seq[7, 2]) + (B_mat[8, 3] * u_seq[7, 3]) + (B_mat[8, 4] * u_seq[7, 4]);

    (* === Terminal Adjoint Co-State lambda_adj[8, 1..8] = P_term * (x[8] - xref[8]) === *)
    lambda_adj[8, 1] := (P_term[1, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[1, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[1, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[1, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[1, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[1, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[1, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[1, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 2] := (P_term[2, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[2, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[2, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[2, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[2, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[2, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[2, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[2, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 3] := (P_term[3, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[3, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[3, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[3, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[3, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[3, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[3, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[3, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 4] := (P_term[4, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[4, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[4, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[4, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[4, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[4, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[4, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[4, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 5] := (P_term[5, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[5, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[5, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[5, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[5, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[5, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[5, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[5, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 6] := (P_term[6, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[6, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[6, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[6, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[6, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[6, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[6, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[6, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 7] := (P_term[7, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[7, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[7, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[7, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[7, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[7, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[7, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[7, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    lambda_adj[8, 8] := (P_term[8, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[8, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[8, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[8, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[8, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[8, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[8, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[8, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]));

    (* === Backward Co-State Propagation (k=7..0), Gradient & Preconditioned PGD Update === *)
    lambda_adj[7, 1] := (Q_mpc[1, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[1, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[1, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[1, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[1, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[1, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[1, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[1, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 1] * lambda_adj[8, 1]) + (A_mat[2, 1] * lambda_adj[8, 2]) + (A_mat[3, 1] * lambda_adj[8, 3]) + (A_mat[4, 1] * lambda_adj[8, 4]) + (A_mat[5, 1] * lambda_adj[8, 5]) + (A_mat[6, 1] * lambda_adj[8, 6]) + (A_mat[7, 1] * lambda_adj[8, 7]) + (A_mat[8, 1] * lambda_adj[8, 8]);
    lambda_adj[7, 2] := (Q_mpc[2, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[2, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[2, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[2, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[2, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[2, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[2, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[2, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 2] * lambda_adj[8, 1]) + (A_mat[2, 2] * lambda_adj[8, 2]) + (A_mat[3, 2] * lambda_adj[8, 3]) + (A_mat[4, 2] * lambda_adj[8, 4]) + (A_mat[5, 2] * lambda_adj[8, 5]) + (A_mat[6, 2] * lambda_adj[8, 6]) + (A_mat[7, 2] * lambda_adj[8, 7]) + (A_mat[8, 2] * lambda_adj[8, 8]);
    lambda_adj[7, 3] := (Q_mpc[3, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[3, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[3, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[3, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[3, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[3, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[3, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[3, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 3] * lambda_adj[8, 1]) + (A_mat[2, 3] * lambda_adj[8, 2]) + (A_mat[3, 3] * lambda_adj[8, 3]) + (A_mat[4, 3] * lambda_adj[8, 4]) + (A_mat[5, 3] * lambda_adj[8, 5]) + (A_mat[6, 3] * lambda_adj[8, 6]) + (A_mat[7, 3] * lambda_adj[8, 7]) + (A_mat[8, 3] * lambda_adj[8, 8]);
    lambda_adj[7, 4] := (Q_mpc[4, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[4, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[4, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[4, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[4, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[4, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[4, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[4, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 4] * lambda_adj[8, 1]) + (A_mat[2, 4] * lambda_adj[8, 2]) + (A_mat[3, 4] * lambda_adj[8, 3]) + (A_mat[4, 4] * lambda_adj[8, 4]) + (A_mat[5, 4] * lambda_adj[8, 5]) + (A_mat[6, 4] * lambda_adj[8, 6]) + (A_mat[7, 4] * lambda_adj[8, 7]) + (A_mat[8, 4] * lambda_adj[8, 8]);
    lambda_adj[7, 5] := (Q_mpc[5, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[5, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[5, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[5, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[5, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[5, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[5, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[5, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 5] * lambda_adj[8, 1]) + (A_mat[2, 5] * lambda_adj[8, 2]) + (A_mat[3, 5] * lambda_adj[8, 3]) + (A_mat[4, 5] * lambda_adj[8, 4]) + (A_mat[5, 5] * lambda_adj[8, 5]) + (A_mat[6, 5] * lambda_adj[8, 6]) + (A_mat[7, 5] * lambda_adj[8, 7]) + (A_mat[8, 5] * lambda_adj[8, 8]);
    lambda_adj[7, 6] := (Q_mpc[6, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[6, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[6, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[6, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[6, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[6, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[6, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[6, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 6] * lambda_adj[8, 1]) + (A_mat[2, 6] * lambda_adj[8, 2]) + (A_mat[3, 6] * lambda_adj[8, 3]) + (A_mat[4, 6] * lambda_adj[8, 4]) + (A_mat[5, 6] * lambda_adj[8, 5]) + (A_mat[6, 6] * lambda_adj[8, 6]) + (A_mat[7, 6] * lambda_adj[8, 7]) + (A_mat[8, 6] * lambda_adj[8, 8]);
    lambda_adj[7, 7] := (Q_mpc[7, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[7, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[7, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[7, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[7, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[7, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[7, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[7, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 7] * lambda_adj[8, 1]) + (A_mat[2, 7] * lambda_adj[8, 2]) + (A_mat[3, 7] * lambda_adj[8, 3]) + (A_mat[4, 7] * lambda_adj[8, 4]) + (A_mat[5, 7] * lambda_adj[8, 5]) + (A_mat[6, 7] * lambda_adj[8, 6]) + (A_mat[7, 7] * lambda_adj[8, 7]) + (A_mat[8, 7] * lambda_adj[8, 8]);
    lambda_adj[7, 8] := (Q_mpc[8, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[8, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[8, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[8, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[8, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[8, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[8, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[8, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (A_mat[1, 8] * lambda_adj[8, 1]) + (A_mat[2, 8] * lambda_adj[8, 2]) + (A_mat[3, 8] * lambda_adj[8, 3]) + (A_mat[4, 8] * lambda_adj[8, 4]) + (A_mat[5, 8] * lambda_adj[8, 5]) + (A_mat[6, 8] * lambda_adj[8, 6]) + (A_mat[7, 8] * lambda_adj[8, 7]) + (A_mat[8, 8] * lambda_adj[8, 8]);
    grad_u[7, 1] := (B_mat[1, 1] * lambda_adj[8, 1]) + (B_mat[2, 1] * lambda_adj[8, 2]) + (B_mat[3, 1] * lambda_adj[8, 3]) + (B_mat[4, 1] * lambda_adj[8, 4]) + (B_mat[5, 1] * lambda_adj[8, 5]) + (B_mat[6, 1] * lambda_adj[8, 6]) + (B_mat[7, 1] * lambda_adj[8, 7]) + (B_mat[8, 1] * lambda_adj[8, 8]) + (R_mpc[1, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[1, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[1, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[1, 4] * (u_seq[7, 4] - u_ref_hor[7, 4]));
    u_seq[7, 1] := LIMIT(u_min_lim[1], u_seq[7, 1] - (rMPC_StepSize * grad_u[7, 1]), u_max_lim[1]);
    grad_u[7, 2] := (B_mat[1, 2] * lambda_adj[8, 1]) + (B_mat[2, 2] * lambda_adj[8, 2]) + (B_mat[3, 2] * lambda_adj[8, 3]) + (B_mat[4, 2] * lambda_adj[8, 4]) + (B_mat[5, 2] * lambda_adj[8, 5]) + (B_mat[6, 2] * lambda_adj[8, 6]) + (B_mat[7, 2] * lambda_adj[8, 7]) + (B_mat[8, 2] * lambda_adj[8, 8]) + (R_mpc[2, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[2, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[2, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[2, 4] * (u_seq[7, 4] - u_ref_hor[7, 4]));
    u_seq[7, 2] := LIMIT(u_min_lim[2], u_seq[7, 2] - (rMPC_StepSize * grad_u[7, 2]), u_max_lim[2]);
    grad_u[7, 3] := (B_mat[1, 3] * lambda_adj[8, 1]) + (B_mat[2, 3] * lambda_adj[8, 2]) + (B_mat[3, 3] * lambda_adj[8, 3]) + (B_mat[4, 3] * lambda_adj[8, 4]) + (B_mat[5, 3] * lambda_adj[8, 5]) + (B_mat[6, 3] * lambda_adj[8, 6]) + (B_mat[7, 3] * lambda_adj[8, 7]) + (B_mat[8, 3] * lambda_adj[8, 8]) + (R_mpc[3, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[3, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[3, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[3, 4] * (u_seq[7, 4] - u_ref_hor[7, 4]));
    u_seq[7, 3] := LIMIT(u_min_lim[3], u_seq[7, 3] - (rMPC_StepSize * grad_u[7, 3]), u_max_lim[3]);
    grad_u[7, 4] := (B_mat[1, 4] * lambda_adj[8, 1]) + (B_mat[2, 4] * lambda_adj[8, 2]) + (B_mat[3, 4] * lambda_adj[8, 3]) + (B_mat[4, 4] * lambda_adj[8, 4]) + (B_mat[5, 4] * lambda_adj[8, 5]) + (B_mat[6, 4] * lambda_adj[8, 6]) + (B_mat[7, 4] * lambda_adj[8, 7]) + (B_mat[8, 4] * lambda_adj[8, 8]) + (R_mpc[4, 1] * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[4, 2] * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[4, 3] * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[4, 4] * (u_seq[7, 4] - u_ref_hor[7, 4]));
    u_seq[7, 4] := LIMIT(u_min_lim[4], u_seq[7, 4] - (rMPC_StepSize * grad_u[7, 4]), u_max_lim[4]);
    lambda_adj[6, 1] := (Q_mpc[1, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[1, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[1, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[1, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[1, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[1, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[1, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[1, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 1] * lambda_adj[7, 1]) + (A_mat[2, 1] * lambda_adj[7, 2]) + (A_mat[3, 1] * lambda_adj[7, 3]) + (A_mat[4, 1] * lambda_adj[7, 4]) + (A_mat[5, 1] * lambda_adj[7, 5]) + (A_mat[6, 1] * lambda_adj[7, 6]) + (A_mat[7, 1] * lambda_adj[7, 7]) + (A_mat[8, 1] * lambda_adj[7, 8]);
    lambda_adj[6, 2] := (Q_mpc[2, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[2, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[2, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[2, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[2, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[2, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[2, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[2, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 2] * lambda_adj[7, 1]) + (A_mat[2, 2] * lambda_adj[7, 2]) + (A_mat[3, 2] * lambda_adj[7, 3]) + (A_mat[4, 2] * lambda_adj[7, 4]) + (A_mat[5, 2] * lambda_adj[7, 5]) + (A_mat[6, 2] * lambda_adj[7, 6]) + (A_mat[7, 2] * lambda_adj[7, 7]) + (A_mat[8, 2] * lambda_adj[7, 8]);
    lambda_adj[6, 3] := (Q_mpc[3, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[3, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[3, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[3, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[3, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[3, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[3, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[3, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 3] * lambda_adj[7, 1]) + (A_mat[2, 3] * lambda_adj[7, 2]) + (A_mat[3, 3] * lambda_adj[7, 3]) + (A_mat[4, 3] * lambda_adj[7, 4]) + (A_mat[5, 3] * lambda_adj[7, 5]) + (A_mat[6, 3] * lambda_adj[7, 6]) + (A_mat[7, 3] * lambda_adj[7, 7]) + (A_mat[8, 3] * lambda_adj[7, 8]);
    lambda_adj[6, 4] := (Q_mpc[4, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[4, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[4, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[4, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[4, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[4, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[4, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[4, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 4] * lambda_adj[7, 1]) + (A_mat[2, 4] * lambda_adj[7, 2]) + (A_mat[3, 4] * lambda_adj[7, 3]) + (A_mat[4, 4] * lambda_adj[7, 4]) + (A_mat[5, 4] * lambda_adj[7, 5]) + (A_mat[6, 4] * lambda_adj[7, 6]) + (A_mat[7, 4] * lambda_adj[7, 7]) + (A_mat[8, 4] * lambda_adj[7, 8]);
    lambda_adj[6, 5] := (Q_mpc[5, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[5, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[5, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[5, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[5, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[5, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[5, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[5, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 5] * lambda_adj[7, 1]) + (A_mat[2, 5] * lambda_adj[7, 2]) + (A_mat[3, 5] * lambda_adj[7, 3]) + (A_mat[4, 5] * lambda_adj[7, 4]) + (A_mat[5, 5] * lambda_adj[7, 5]) + (A_mat[6, 5] * lambda_adj[7, 6]) + (A_mat[7, 5] * lambda_adj[7, 7]) + (A_mat[8, 5] * lambda_adj[7, 8]);
    lambda_adj[6, 6] := (Q_mpc[6, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[6, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[6, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[6, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[6, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[6, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[6, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[6, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 6] * lambda_adj[7, 1]) + (A_mat[2, 6] * lambda_adj[7, 2]) + (A_mat[3, 6] * lambda_adj[7, 3]) + (A_mat[4, 6] * lambda_adj[7, 4]) + (A_mat[5, 6] * lambda_adj[7, 5]) + (A_mat[6, 6] * lambda_adj[7, 6]) + (A_mat[7, 6] * lambda_adj[7, 7]) + (A_mat[8, 6] * lambda_adj[7, 8]);
    lambda_adj[6, 7] := (Q_mpc[7, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[7, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[7, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[7, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[7, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[7, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[7, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[7, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 7] * lambda_adj[7, 1]) + (A_mat[2, 7] * lambda_adj[7, 2]) + (A_mat[3, 7] * lambda_adj[7, 3]) + (A_mat[4, 7] * lambda_adj[7, 4]) + (A_mat[5, 7] * lambda_adj[7, 5]) + (A_mat[6, 7] * lambda_adj[7, 6]) + (A_mat[7, 7] * lambda_adj[7, 7]) + (A_mat[8, 7] * lambda_adj[7, 8]);
    lambda_adj[6, 8] := (Q_mpc[8, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[8, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[8, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[8, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[8, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[8, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[8, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[8, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (A_mat[1, 8] * lambda_adj[7, 1]) + (A_mat[2, 8] * lambda_adj[7, 2]) + (A_mat[3, 8] * lambda_adj[7, 3]) + (A_mat[4, 8] * lambda_adj[7, 4]) + (A_mat[5, 8] * lambda_adj[7, 5]) + (A_mat[6, 8] * lambda_adj[7, 6]) + (A_mat[7, 8] * lambda_adj[7, 7]) + (A_mat[8, 8] * lambda_adj[7, 8]);
    grad_u[6, 1] := (B_mat[1, 1] * lambda_adj[7, 1]) + (B_mat[2, 1] * lambda_adj[7, 2]) + (B_mat[3, 1] * lambda_adj[7, 3]) + (B_mat[4, 1] * lambda_adj[7, 4]) + (B_mat[5, 1] * lambda_adj[7, 5]) + (B_mat[6, 1] * lambda_adj[7, 6]) + (B_mat[7, 1] * lambda_adj[7, 7]) + (B_mat[8, 1] * lambda_adj[7, 8]) + (R_mpc[1, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[1, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[1, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[1, 4] * (u_seq[6, 4] - u_ref_hor[6, 4]));
    u_seq[6, 1] := LIMIT(u_min_lim[1], u_seq[6, 1] - (rMPC_StepSize * grad_u[6, 1]), u_max_lim[1]);
    grad_u[6, 2] := (B_mat[1, 2] * lambda_adj[7, 1]) + (B_mat[2, 2] * lambda_adj[7, 2]) + (B_mat[3, 2] * lambda_adj[7, 3]) + (B_mat[4, 2] * lambda_adj[7, 4]) + (B_mat[5, 2] * lambda_adj[7, 5]) + (B_mat[6, 2] * lambda_adj[7, 6]) + (B_mat[7, 2] * lambda_adj[7, 7]) + (B_mat[8, 2] * lambda_adj[7, 8]) + (R_mpc[2, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[2, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[2, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[2, 4] * (u_seq[6, 4] - u_ref_hor[6, 4]));
    u_seq[6, 2] := LIMIT(u_min_lim[2], u_seq[6, 2] - (rMPC_StepSize * grad_u[6, 2]), u_max_lim[2]);
    grad_u[6, 3] := (B_mat[1, 3] * lambda_adj[7, 1]) + (B_mat[2, 3] * lambda_adj[7, 2]) + (B_mat[3, 3] * lambda_adj[7, 3]) + (B_mat[4, 3] * lambda_adj[7, 4]) + (B_mat[5, 3] * lambda_adj[7, 5]) + (B_mat[6, 3] * lambda_adj[7, 6]) + (B_mat[7, 3] * lambda_adj[7, 7]) + (B_mat[8, 3] * lambda_adj[7, 8]) + (R_mpc[3, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[3, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[3, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[3, 4] * (u_seq[6, 4] - u_ref_hor[6, 4]));
    u_seq[6, 3] := LIMIT(u_min_lim[3], u_seq[6, 3] - (rMPC_StepSize * grad_u[6, 3]), u_max_lim[3]);
    grad_u[6, 4] := (B_mat[1, 4] * lambda_adj[7, 1]) + (B_mat[2, 4] * lambda_adj[7, 2]) + (B_mat[3, 4] * lambda_adj[7, 3]) + (B_mat[4, 4] * lambda_adj[7, 4]) + (B_mat[5, 4] * lambda_adj[7, 5]) + (B_mat[6, 4] * lambda_adj[7, 6]) + (B_mat[7, 4] * lambda_adj[7, 7]) + (B_mat[8, 4] * lambda_adj[7, 8]) + (R_mpc[4, 1] * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[4, 2] * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[4, 3] * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[4, 4] * (u_seq[6, 4] - u_ref_hor[6, 4]));
    u_seq[6, 4] := LIMIT(u_min_lim[4], u_seq[6, 4] - (rMPC_StepSize * grad_u[6, 4]), u_max_lim[4]);
    lambda_adj[5, 1] := (Q_mpc[1, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[1, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[1, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[1, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[1, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[1, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[1, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[1, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 1] * lambda_adj[6, 1]) + (A_mat[2, 1] * lambda_adj[6, 2]) + (A_mat[3, 1] * lambda_adj[6, 3]) + (A_mat[4, 1] * lambda_adj[6, 4]) + (A_mat[5, 1] * lambda_adj[6, 5]) + (A_mat[6, 1] * lambda_adj[6, 6]) + (A_mat[7, 1] * lambda_adj[6, 7]) + (A_mat[8, 1] * lambda_adj[6, 8]);
    lambda_adj[5, 2] := (Q_mpc[2, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[2, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[2, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[2, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[2, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[2, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[2, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[2, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 2] * lambda_adj[6, 1]) + (A_mat[2, 2] * lambda_adj[6, 2]) + (A_mat[3, 2] * lambda_adj[6, 3]) + (A_mat[4, 2] * lambda_adj[6, 4]) + (A_mat[5, 2] * lambda_adj[6, 5]) + (A_mat[6, 2] * lambda_adj[6, 6]) + (A_mat[7, 2] * lambda_adj[6, 7]) + (A_mat[8, 2] * lambda_adj[6, 8]);
    lambda_adj[5, 3] := (Q_mpc[3, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[3, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[3, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[3, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[3, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[3, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[3, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[3, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 3] * lambda_adj[6, 1]) + (A_mat[2, 3] * lambda_adj[6, 2]) + (A_mat[3, 3] * lambda_adj[6, 3]) + (A_mat[4, 3] * lambda_adj[6, 4]) + (A_mat[5, 3] * lambda_adj[6, 5]) + (A_mat[6, 3] * lambda_adj[6, 6]) + (A_mat[7, 3] * lambda_adj[6, 7]) + (A_mat[8, 3] * lambda_adj[6, 8]);
    lambda_adj[5, 4] := (Q_mpc[4, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[4, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[4, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[4, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[4, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[4, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[4, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[4, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 4] * lambda_adj[6, 1]) + (A_mat[2, 4] * lambda_adj[6, 2]) + (A_mat[3, 4] * lambda_adj[6, 3]) + (A_mat[4, 4] * lambda_adj[6, 4]) + (A_mat[5, 4] * lambda_adj[6, 5]) + (A_mat[6, 4] * lambda_adj[6, 6]) + (A_mat[7, 4] * lambda_adj[6, 7]) + (A_mat[8, 4] * lambda_adj[6, 8]);
    lambda_adj[5, 5] := (Q_mpc[5, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[5, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[5, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[5, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[5, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[5, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[5, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[5, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 5] * lambda_adj[6, 1]) + (A_mat[2, 5] * lambda_adj[6, 2]) + (A_mat[3, 5] * lambda_adj[6, 3]) + (A_mat[4, 5] * lambda_adj[6, 4]) + (A_mat[5, 5] * lambda_adj[6, 5]) + (A_mat[6, 5] * lambda_adj[6, 6]) + (A_mat[7, 5] * lambda_adj[6, 7]) + (A_mat[8, 5] * lambda_adj[6, 8]);
    lambda_adj[5, 6] := (Q_mpc[6, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[6, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[6, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[6, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[6, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[6, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[6, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[6, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 6] * lambda_adj[6, 1]) + (A_mat[2, 6] * lambda_adj[6, 2]) + (A_mat[3, 6] * lambda_adj[6, 3]) + (A_mat[4, 6] * lambda_adj[6, 4]) + (A_mat[5, 6] * lambda_adj[6, 5]) + (A_mat[6, 6] * lambda_adj[6, 6]) + (A_mat[7, 6] * lambda_adj[6, 7]) + (A_mat[8, 6] * lambda_adj[6, 8]);
    lambda_adj[5, 7] := (Q_mpc[7, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[7, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[7, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[7, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[7, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[7, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[7, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[7, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 7] * lambda_adj[6, 1]) + (A_mat[2, 7] * lambda_adj[6, 2]) + (A_mat[3, 7] * lambda_adj[6, 3]) + (A_mat[4, 7] * lambda_adj[6, 4]) + (A_mat[5, 7] * lambda_adj[6, 5]) + (A_mat[6, 7] * lambda_adj[6, 6]) + (A_mat[7, 7] * lambda_adj[6, 7]) + (A_mat[8, 7] * lambda_adj[6, 8]);
    lambda_adj[5, 8] := (Q_mpc[8, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[8, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[8, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[8, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[8, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[8, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[8, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[8, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (A_mat[1, 8] * lambda_adj[6, 1]) + (A_mat[2, 8] * lambda_adj[6, 2]) + (A_mat[3, 8] * lambda_adj[6, 3]) + (A_mat[4, 8] * lambda_adj[6, 4]) + (A_mat[5, 8] * lambda_adj[6, 5]) + (A_mat[6, 8] * lambda_adj[6, 6]) + (A_mat[7, 8] * lambda_adj[6, 7]) + (A_mat[8, 8] * lambda_adj[6, 8]);
    grad_u[5, 1] := (B_mat[1, 1] * lambda_adj[6, 1]) + (B_mat[2, 1] * lambda_adj[6, 2]) + (B_mat[3, 1] * lambda_adj[6, 3]) + (B_mat[4, 1] * lambda_adj[6, 4]) + (B_mat[5, 1] * lambda_adj[6, 5]) + (B_mat[6, 1] * lambda_adj[6, 6]) + (B_mat[7, 1] * lambda_adj[6, 7]) + (B_mat[8, 1] * lambda_adj[6, 8]) + (R_mpc[1, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[1, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[1, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[1, 4] * (u_seq[5, 4] - u_ref_hor[5, 4]));
    u_seq[5, 1] := LIMIT(u_min_lim[1], u_seq[5, 1] - (rMPC_StepSize * grad_u[5, 1]), u_max_lim[1]);
    grad_u[5, 2] := (B_mat[1, 2] * lambda_adj[6, 1]) + (B_mat[2, 2] * lambda_adj[6, 2]) + (B_mat[3, 2] * lambda_adj[6, 3]) + (B_mat[4, 2] * lambda_adj[6, 4]) + (B_mat[5, 2] * lambda_adj[6, 5]) + (B_mat[6, 2] * lambda_adj[6, 6]) + (B_mat[7, 2] * lambda_adj[6, 7]) + (B_mat[8, 2] * lambda_adj[6, 8]) + (R_mpc[2, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[2, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[2, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[2, 4] * (u_seq[5, 4] - u_ref_hor[5, 4]));
    u_seq[5, 2] := LIMIT(u_min_lim[2], u_seq[5, 2] - (rMPC_StepSize * grad_u[5, 2]), u_max_lim[2]);
    grad_u[5, 3] := (B_mat[1, 3] * lambda_adj[6, 1]) + (B_mat[2, 3] * lambda_adj[6, 2]) + (B_mat[3, 3] * lambda_adj[6, 3]) + (B_mat[4, 3] * lambda_adj[6, 4]) + (B_mat[5, 3] * lambda_adj[6, 5]) + (B_mat[6, 3] * lambda_adj[6, 6]) + (B_mat[7, 3] * lambda_adj[6, 7]) + (B_mat[8, 3] * lambda_adj[6, 8]) + (R_mpc[3, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[3, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[3, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[3, 4] * (u_seq[5, 4] - u_ref_hor[5, 4]));
    u_seq[5, 3] := LIMIT(u_min_lim[3], u_seq[5, 3] - (rMPC_StepSize * grad_u[5, 3]), u_max_lim[3]);
    grad_u[5, 4] := (B_mat[1, 4] * lambda_adj[6, 1]) + (B_mat[2, 4] * lambda_adj[6, 2]) + (B_mat[3, 4] * lambda_adj[6, 3]) + (B_mat[4, 4] * lambda_adj[6, 4]) + (B_mat[5, 4] * lambda_adj[6, 5]) + (B_mat[6, 4] * lambda_adj[6, 6]) + (B_mat[7, 4] * lambda_adj[6, 7]) + (B_mat[8, 4] * lambda_adj[6, 8]) + (R_mpc[4, 1] * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[4, 2] * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[4, 3] * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[4, 4] * (u_seq[5, 4] - u_ref_hor[5, 4]));
    u_seq[5, 4] := LIMIT(u_min_lim[4], u_seq[5, 4] - (rMPC_StepSize * grad_u[5, 4]), u_max_lim[4]);
    lambda_adj[4, 1] := (Q_mpc[1, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[1, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[1, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[1, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[1, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[1, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[1, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[1, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 1] * lambda_adj[5, 1]) + (A_mat[2, 1] * lambda_adj[5, 2]) + (A_mat[3, 1] * lambda_adj[5, 3]) + (A_mat[4, 1] * lambda_adj[5, 4]) + (A_mat[5, 1] * lambda_adj[5, 5]) + (A_mat[6, 1] * lambda_adj[5, 6]) + (A_mat[7, 1] * lambda_adj[5, 7]) + (A_mat[8, 1] * lambda_adj[5, 8]);
    lambda_adj[4, 2] := (Q_mpc[2, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[2, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[2, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[2, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[2, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[2, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[2, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[2, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 2] * lambda_adj[5, 1]) + (A_mat[2, 2] * lambda_adj[5, 2]) + (A_mat[3, 2] * lambda_adj[5, 3]) + (A_mat[4, 2] * lambda_adj[5, 4]) + (A_mat[5, 2] * lambda_adj[5, 5]) + (A_mat[6, 2] * lambda_adj[5, 6]) + (A_mat[7, 2] * lambda_adj[5, 7]) + (A_mat[8, 2] * lambda_adj[5, 8]);
    lambda_adj[4, 3] := (Q_mpc[3, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[3, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[3, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[3, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[3, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[3, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[3, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[3, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 3] * lambda_adj[5, 1]) + (A_mat[2, 3] * lambda_adj[5, 2]) + (A_mat[3, 3] * lambda_adj[5, 3]) + (A_mat[4, 3] * lambda_adj[5, 4]) + (A_mat[5, 3] * lambda_adj[5, 5]) + (A_mat[6, 3] * lambda_adj[5, 6]) + (A_mat[7, 3] * lambda_adj[5, 7]) + (A_mat[8, 3] * lambda_adj[5, 8]);
    lambda_adj[4, 4] := (Q_mpc[4, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[4, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[4, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[4, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[4, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[4, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[4, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[4, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 4] * lambda_adj[5, 1]) + (A_mat[2, 4] * lambda_adj[5, 2]) + (A_mat[3, 4] * lambda_adj[5, 3]) + (A_mat[4, 4] * lambda_adj[5, 4]) + (A_mat[5, 4] * lambda_adj[5, 5]) + (A_mat[6, 4] * lambda_adj[5, 6]) + (A_mat[7, 4] * lambda_adj[5, 7]) + (A_mat[8, 4] * lambda_adj[5, 8]);
    lambda_adj[4, 5] := (Q_mpc[5, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[5, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[5, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[5, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[5, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[5, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[5, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[5, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 5] * lambda_adj[5, 1]) + (A_mat[2, 5] * lambda_adj[5, 2]) + (A_mat[3, 5] * lambda_adj[5, 3]) + (A_mat[4, 5] * lambda_adj[5, 4]) + (A_mat[5, 5] * lambda_adj[5, 5]) + (A_mat[6, 5] * lambda_adj[5, 6]) + (A_mat[7, 5] * lambda_adj[5, 7]) + (A_mat[8, 5] * lambda_adj[5, 8]);
    lambda_adj[4, 6] := (Q_mpc[6, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[6, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[6, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[6, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[6, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[6, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[6, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[6, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 6] * lambda_adj[5, 1]) + (A_mat[2, 6] * lambda_adj[5, 2]) + (A_mat[3, 6] * lambda_adj[5, 3]) + (A_mat[4, 6] * lambda_adj[5, 4]) + (A_mat[5, 6] * lambda_adj[5, 5]) + (A_mat[6, 6] * lambda_adj[5, 6]) + (A_mat[7, 6] * lambda_adj[5, 7]) + (A_mat[8, 6] * lambda_adj[5, 8]);
    lambda_adj[4, 7] := (Q_mpc[7, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[7, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[7, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[7, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[7, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[7, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[7, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[7, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 7] * lambda_adj[5, 1]) + (A_mat[2, 7] * lambda_adj[5, 2]) + (A_mat[3, 7] * lambda_adj[5, 3]) + (A_mat[4, 7] * lambda_adj[5, 4]) + (A_mat[5, 7] * lambda_adj[5, 5]) + (A_mat[6, 7] * lambda_adj[5, 6]) + (A_mat[7, 7] * lambda_adj[5, 7]) + (A_mat[8, 7] * lambda_adj[5, 8]);
    lambda_adj[4, 8] := (Q_mpc[8, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[8, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[8, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[8, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[8, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[8, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[8, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[8, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (A_mat[1, 8] * lambda_adj[5, 1]) + (A_mat[2, 8] * lambda_adj[5, 2]) + (A_mat[3, 8] * lambda_adj[5, 3]) + (A_mat[4, 8] * lambda_adj[5, 4]) + (A_mat[5, 8] * lambda_adj[5, 5]) + (A_mat[6, 8] * lambda_adj[5, 6]) + (A_mat[7, 8] * lambda_adj[5, 7]) + (A_mat[8, 8] * lambda_adj[5, 8]);
    grad_u[4, 1] := (B_mat[1, 1] * lambda_adj[5, 1]) + (B_mat[2, 1] * lambda_adj[5, 2]) + (B_mat[3, 1] * lambda_adj[5, 3]) + (B_mat[4, 1] * lambda_adj[5, 4]) + (B_mat[5, 1] * lambda_adj[5, 5]) + (B_mat[6, 1] * lambda_adj[5, 6]) + (B_mat[7, 1] * lambda_adj[5, 7]) + (B_mat[8, 1] * lambda_adj[5, 8]) + (R_mpc[1, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[1, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[1, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[1, 4] * (u_seq[4, 4] - u_ref_hor[4, 4]));
    u_seq[4, 1] := LIMIT(u_min_lim[1], u_seq[4, 1] - (rMPC_StepSize * grad_u[4, 1]), u_max_lim[1]);
    grad_u[4, 2] := (B_mat[1, 2] * lambda_adj[5, 1]) + (B_mat[2, 2] * lambda_adj[5, 2]) + (B_mat[3, 2] * lambda_adj[5, 3]) + (B_mat[4, 2] * lambda_adj[5, 4]) + (B_mat[5, 2] * lambda_adj[5, 5]) + (B_mat[6, 2] * lambda_adj[5, 6]) + (B_mat[7, 2] * lambda_adj[5, 7]) + (B_mat[8, 2] * lambda_adj[5, 8]) + (R_mpc[2, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[2, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[2, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[2, 4] * (u_seq[4, 4] - u_ref_hor[4, 4]));
    u_seq[4, 2] := LIMIT(u_min_lim[2], u_seq[4, 2] - (rMPC_StepSize * grad_u[4, 2]), u_max_lim[2]);
    grad_u[4, 3] := (B_mat[1, 3] * lambda_adj[5, 1]) + (B_mat[2, 3] * lambda_adj[5, 2]) + (B_mat[3, 3] * lambda_adj[5, 3]) + (B_mat[4, 3] * lambda_adj[5, 4]) + (B_mat[5, 3] * lambda_adj[5, 5]) + (B_mat[6, 3] * lambda_adj[5, 6]) + (B_mat[7, 3] * lambda_adj[5, 7]) + (B_mat[8, 3] * lambda_adj[5, 8]) + (R_mpc[3, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[3, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[3, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[3, 4] * (u_seq[4, 4] - u_ref_hor[4, 4]));
    u_seq[4, 3] := LIMIT(u_min_lim[3], u_seq[4, 3] - (rMPC_StepSize * grad_u[4, 3]), u_max_lim[3]);
    grad_u[4, 4] := (B_mat[1, 4] * lambda_adj[5, 1]) + (B_mat[2, 4] * lambda_adj[5, 2]) + (B_mat[3, 4] * lambda_adj[5, 3]) + (B_mat[4, 4] * lambda_adj[5, 4]) + (B_mat[5, 4] * lambda_adj[5, 5]) + (B_mat[6, 4] * lambda_adj[5, 6]) + (B_mat[7, 4] * lambda_adj[5, 7]) + (B_mat[8, 4] * lambda_adj[5, 8]) + (R_mpc[4, 1] * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[4, 2] * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[4, 3] * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[4, 4] * (u_seq[4, 4] - u_ref_hor[4, 4]));
    u_seq[4, 4] := LIMIT(u_min_lim[4], u_seq[4, 4] - (rMPC_StepSize * grad_u[4, 4]), u_max_lim[4]);
    lambda_adj[3, 1] := (Q_mpc[1, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[1, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[1, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[1, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[1, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[1, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[1, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[1, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 1] * lambda_adj[4, 1]) + (A_mat[2, 1] * lambda_adj[4, 2]) + (A_mat[3, 1] * lambda_adj[4, 3]) + (A_mat[4, 1] * lambda_adj[4, 4]) + (A_mat[5, 1] * lambda_adj[4, 5]) + (A_mat[6, 1] * lambda_adj[4, 6]) + (A_mat[7, 1] * lambda_adj[4, 7]) + (A_mat[8, 1] * lambda_adj[4, 8]);
    lambda_adj[3, 2] := (Q_mpc[2, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[2, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[2, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[2, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[2, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[2, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[2, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[2, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 2] * lambda_adj[4, 1]) + (A_mat[2, 2] * lambda_adj[4, 2]) + (A_mat[3, 2] * lambda_adj[4, 3]) + (A_mat[4, 2] * lambda_adj[4, 4]) + (A_mat[5, 2] * lambda_adj[4, 5]) + (A_mat[6, 2] * lambda_adj[4, 6]) + (A_mat[7, 2] * lambda_adj[4, 7]) + (A_mat[8, 2] * lambda_adj[4, 8]);
    lambda_adj[3, 3] := (Q_mpc[3, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[3, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[3, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[3, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[3, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[3, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[3, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[3, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 3] * lambda_adj[4, 1]) + (A_mat[2, 3] * lambda_adj[4, 2]) + (A_mat[3, 3] * lambda_adj[4, 3]) + (A_mat[4, 3] * lambda_adj[4, 4]) + (A_mat[5, 3] * lambda_adj[4, 5]) + (A_mat[6, 3] * lambda_adj[4, 6]) + (A_mat[7, 3] * lambda_adj[4, 7]) + (A_mat[8, 3] * lambda_adj[4, 8]);
    lambda_adj[3, 4] := (Q_mpc[4, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[4, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[4, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[4, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[4, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[4, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[4, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[4, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 4] * lambda_adj[4, 1]) + (A_mat[2, 4] * lambda_adj[4, 2]) + (A_mat[3, 4] * lambda_adj[4, 3]) + (A_mat[4, 4] * lambda_adj[4, 4]) + (A_mat[5, 4] * lambda_adj[4, 5]) + (A_mat[6, 4] * lambda_adj[4, 6]) + (A_mat[7, 4] * lambda_adj[4, 7]) + (A_mat[8, 4] * lambda_adj[4, 8]);
    lambda_adj[3, 5] := (Q_mpc[5, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[5, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[5, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[5, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[5, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[5, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[5, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[5, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 5] * lambda_adj[4, 1]) + (A_mat[2, 5] * lambda_adj[4, 2]) + (A_mat[3, 5] * lambda_adj[4, 3]) + (A_mat[4, 5] * lambda_adj[4, 4]) + (A_mat[5, 5] * lambda_adj[4, 5]) + (A_mat[6, 5] * lambda_adj[4, 6]) + (A_mat[7, 5] * lambda_adj[4, 7]) + (A_mat[8, 5] * lambda_adj[4, 8]);
    lambda_adj[3, 6] := (Q_mpc[6, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[6, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[6, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[6, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[6, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[6, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[6, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[6, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 6] * lambda_adj[4, 1]) + (A_mat[2, 6] * lambda_adj[4, 2]) + (A_mat[3, 6] * lambda_adj[4, 3]) + (A_mat[4, 6] * lambda_adj[4, 4]) + (A_mat[5, 6] * lambda_adj[4, 5]) + (A_mat[6, 6] * lambda_adj[4, 6]) + (A_mat[7, 6] * lambda_adj[4, 7]) + (A_mat[8, 6] * lambda_adj[4, 8]);
    lambda_adj[3, 7] := (Q_mpc[7, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[7, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[7, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[7, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[7, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[7, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[7, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[7, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 7] * lambda_adj[4, 1]) + (A_mat[2, 7] * lambda_adj[4, 2]) + (A_mat[3, 7] * lambda_adj[4, 3]) + (A_mat[4, 7] * lambda_adj[4, 4]) + (A_mat[5, 7] * lambda_adj[4, 5]) + (A_mat[6, 7] * lambda_adj[4, 6]) + (A_mat[7, 7] * lambda_adj[4, 7]) + (A_mat[8, 7] * lambda_adj[4, 8]);
    lambda_adj[3, 8] := (Q_mpc[8, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[8, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[8, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[8, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[8, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[8, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[8, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[8, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (A_mat[1, 8] * lambda_adj[4, 1]) + (A_mat[2, 8] * lambda_adj[4, 2]) + (A_mat[3, 8] * lambda_adj[4, 3]) + (A_mat[4, 8] * lambda_adj[4, 4]) + (A_mat[5, 8] * lambda_adj[4, 5]) + (A_mat[6, 8] * lambda_adj[4, 6]) + (A_mat[7, 8] * lambda_adj[4, 7]) + (A_mat[8, 8] * lambda_adj[4, 8]);
    grad_u[3, 1] := (B_mat[1, 1] * lambda_adj[4, 1]) + (B_mat[2, 1] * lambda_adj[4, 2]) + (B_mat[3, 1] * lambda_adj[4, 3]) + (B_mat[4, 1] * lambda_adj[4, 4]) + (B_mat[5, 1] * lambda_adj[4, 5]) + (B_mat[6, 1] * lambda_adj[4, 6]) + (B_mat[7, 1] * lambda_adj[4, 7]) + (B_mat[8, 1] * lambda_adj[4, 8]) + (R_mpc[1, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[1, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[1, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[1, 4] * (u_seq[3, 4] - u_ref_hor[3, 4]));
    u_seq[3, 1] := LIMIT(u_min_lim[1], u_seq[3, 1] - (rMPC_StepSize * grad_u[3, 1]), u_max_lim[1]);
    grad_u[3, 2] := (B_mat[1, 2] * lambda_adj[4, 1]) + (B_mat[2, 2] * lambda_adj[4, 2]) + (B_mat[3, 2] * lambda_adj[4, 3]) + (B_mat[4, 2] * lambda_adj[4, 4]) + (B_mat[5, 2] * lambda_adj[4, 5]) + (B_mat[6, 2] * lambda_adj[4, 6]) + (B_mat[7, 2] * lambda_adj[4, 7]) + (B_mat[8, 2] * lambda_adj[4, 8]) + (R_mpc[2, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[2, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[2, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[2, 4] * (u_seq[3, 4] - u_ref_hor[3, 4]));
    u_seq[3, 2] := LIMIT(u_min_lim[2], u_seq[3, 2] - (rMPC_StepSize * grad_u[3, 2]), u_max_lim[2]);
    grad_u[3, 3] := (B_mat[1, 3] * lambda_adj[4, 1]) + (B_mat[2, 3] * lambda_adj[4, 2]) + (B_mat[3, 3] * lambda_adj[4, 3]) + (B_mat[4, 3] * lambda_adj[4, 4]) + (B_mat[5, 3] * lambda_adj[4, 5]) + (B_mat[6, 3] * lambda_adj[4, 6]) + (B_mat[7, 3] * lambda_adj[4, 7]) + (B_mat[8, 3] * lambda_adj[4, 8]) + (R_mpc[3, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[3, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[3, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[3, 4] * (u_seq[3, 4] - u_ref_hor[3, 4]));
    u_seq[3, 3] := LIMIT(u_min_lim[3], u_seq[3, 3] - (rMPC_StepSize * grad_u[3, 3]), u_max_lim[3]);
    grad_u[3, 4] := (B_mat[1, 4] * lambda_adj[4, 1]) + (B_mat[2, 4] * lambda_adj[4, 2]) + (B_mat[3, 4] * lambda_adj[4, 3]) + (B_mat[4, 4] * lambda_adj[4, 4]) + (B_mat[5, 4] * lambda_adj[4, 5]) + (B_mat[6, 4] * lambda_adj[4, 6]) + (B_mat[7, 4] * lambda_adj[4, 7]) + (B_mat[8, 4] * lambda_adj[4, 8]) + (R_mpc[4, 1] * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[4, 2] * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[4, 3] * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[4, 4] * (u_seq[3, 4] - u_ref_hor[3, 4]));
    u_seq[3, 4] := LIMIT(u_min_lim[4], u_seq[3, 4] - (rMPC_StepSize * grad_u[3, 4]), u_max_lim[4]);
    lambda_adj[2, 1] := (Q_mpc[1, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[1, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[1, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[1, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[1, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[1, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[1, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[1, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 1] * lambda_adj[3, 1]) + (A_mat[2, 1] * lambda_adj[3, 2]) + (A_mat[3, 1] * lambda_adj[3, 3]) + (A_mat[4, 1] * lambda_adj[3, 4]) + (A_mat[5, 1] * lambda_adj[3, 5]) + (A_mat[6, 1] * lambda_adj[3, 6]) + (A_mat[7, 1] * lambda_adj[3, 7]) + (A_mat[8, 1] * lambda_adj[3, 8]);
    lambda_adj[2, 2] := (Q_mpc[2, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[2, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[2, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[2, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[2, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[2, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[2, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[2, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 2] * lambda_adj[3, 1]) + (A_mat[2, 2] * lambda_adj[3, 2]) + (A_mat[3, 2] * lambda_adj[3, 3]) + (A_mat[4, 2] * lambda_adj[3, 4]) + (A_mat[5, 2] * lambda_adj[3, 5]) + (A_mat[6, 2] * lambda_adj[3, 6]) + (A_mat[7, 2] * lambda_adj[3, 7]) + (A_mat[8, 2] * lambda_adj[3, 8]);
    lambda_adj[2, 3] := (Q_mpc[3, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[3, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[3, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[3, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[3, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[3, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[3, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[3, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 3] * lambda_adj[3, 1]) + (A_mat[2, 3] * lambda_adj[3, 2]) + (A_mat[3, 3] * lambda_adj[3, 3]) + (A_mat[4, 3] * lambda_adj[3, 4]) + (A_mat[5, 3] * lambda_adj[3, 5]) + (A_mat[6, 3] * lambda_adj[3, 6]) + (A_mat[7, 3] * lambda_adj[3, 7]) + (A_mat[8, 3] * lambda_adj[3, 8]);
    lambda_adj[2, 4] := (Q_mpc[4, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[4, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[4, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[4, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[4, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[4, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[4, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[4, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 4] * lambda_adj[3, 1]) + (A_mat[2, 4] * lambda_adj[3, 2]) + (A_mat[3, 4] * lambda_adj[3, 3]) + (A_mat[4, 4] * lambda_adj[3, 4]) + (A_mat[5, 4] * lambda_adj[3, 5]) + (A_mat[6, 4] * lambda_adj[3, 6]) + (A_mat[7, 4] * lambda_adj[3, 7]) + (A_mat[8, 4] * lambda_adj[3, 8]);
    lambda_adj[2, 5] := (Q_mpc[5, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[5, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[5, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[5, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[5, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[5, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[5, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[5, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 5] * lambda_adj[3, 1]) + (A_mat[2, 5] * lambda_adj[3, 2]) + (A_mat[3, 5] * lambda_adj[3, 3]) + (A_mat[4, 5] * lambda_adj[3, 4]) + (A_mat[5, 5] * lambda_adj[3, 5]) + (A_mat[6, 5] * lambda_adj[3, 6]) + (A_mat[7, 5] * lambda_adj[3, 7]) + (A_mat[8, 5] * lambda_adj[3, 8]);
    lambda_adj[2, 6] := (Q_mpc[6, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[6, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[6, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[6, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[6, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[6, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[6, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[6, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 6] * lambda_adj[3, 1]) + (A_mat[2, 6] * lambda_adj[3, 2]) + (A_mat[3, 6] * lambda_adj[3, 3]) + (A_mat[4, 6] * lambda_adj[3, 4]) + (A_mat[5, 6] * lambda_adj[3, 5]) + (A_mat[6, 6] * lambda_adj[3, 6]) + (A_mat[7, 6] * lambda_adj[3, 7]) + (A_mat[8, 6] * lambda_adj[3, 8]);
    lambda_adj[2, 7] := (Q_mpc[7, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[7, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[7, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[7, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[7, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[7, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[7, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[7, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 7] * lambda_adj[3, 1]) + (A_mat[2, 7] * lambda_adj[3, 2]) + (A_mat[3, 7] * lambda_adj[3, 3]) + (A_mat[4, 7] * lambda_adj[3, 4]) + (A_mat[5, 7] * lambda_adj[3, 5]) + (A_mat[6, 7] * lambda_adj[3, 6]) + (A_mat[7, 7] * lambda_adj[3, 7]) + (A_mat[8, 7] * lambda_adj[3, 8]);
    lambda_adj[2, 8] := (Q_mpc[8, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[8, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[8, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[8, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[8, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[8, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[8, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[8, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (A_mat[1, 8] * lambda_adj[3, 1]) + (A_mat[2, 8] * lambda_adj[3, 2]) + (A_mat[3, 8] * lambda_adj[3, 3]) + (A_mat[4, 8] * lambda_adj[3, 4]) + (A_mat[5, 8] * lambda_adj[3, 5]) + (A_mat[6, 8] * lambda_adj[3, 6]) + (A_mat[7, 8] * lambda_adj[3, 7]) + (A_mat[8, 8] * lambda_adj[3, 8]);
    grad_u[2, 1] := (B_mat[1, 1] * lambda_adj[3, 1]) + (B_mat[2, 1] * lambda_adj[3, 2]) + (B_mat[3, 1] * lambda_adj[3, 3]) + (B_mat[4, 1] * lambda_adj[3, 4]) + (B_mat[5, 1] * lambda_adj[3, 5]) + (B_mat[6, 1] * lambda_adj[3, 6]) + (B_mat[7, 1] * lambda_adj[3, 7]) + (B_mat[8, 1] * lambda_adj[3, 8]) + (R_mpc[1, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[1, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[1, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[1, 4] * (u_seq[2, 4] - u_ref_hor[2, 4]));
    u_seq[2, 1] := LIMIT(u_min_lim[1], u_seq[2, 1] - (rMPC_StepSize * grad_u[2, 1]), u_max_lim[1]);
    grad_u[2, 2] := (B_mat[1, 2] * lambda_adj[3, 1]) + (B_mat[2, 2] * lambda_adj[3, 2]) + (B_mat[3, 2] * lambda_adj[3, 3]) + (B_mat[4, 2] * lambda_adj[3, 4]) + (B_mat[5, 2] * lambda_adj[3, 5]) + (B_mat[6, 2] * lambda_adj[3, 6]) + (B_mat[7, 2] * lambda_adj[3, 7]) + (B_mat[8, 2] * lambda_adj[3, 8]) + (R_mpc[2, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[2, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[2, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[2, 4] * (u_seq[2, 4] - u_ref_hor[2, 4]));
    u_seq[2, 2] := LIMIT(u_min_lim[2], u_seq[2, 2] - (rMPC_StepSize * grad_u[2, 2]), u_max_lim[2]);
    grad_u[2, 3] := (B_mat[1, 3] * lambda_adj[3, 1]) + (B_mat[2, 3] * lambda_adj[3, 2]) + (B_mat[3, 3] * lambda_adj[3, 3]) + (B_mat[4, 3] * lambda_adj[3, 4]) + (B_mat[5, 3] * lambda_adj[3, 5]) + (B_mat[6, 3] * lambda_adj[3, 6]) + (B_mat[7, 3] * lambda_adj[3, 7]) + (B_mat[8, 3] * lambda_adj[3, 8]) + (R_mpc[3, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[3, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[3, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[3, 4] * (u_seq[2, 4] - u_ref_hor[2, 4]));
    u_seq[2, 3] := LIMIT(u_min_lim[3], u_seq[2, 3] - (rMPC_StepSize * grad_u[2, 3]), u_max_lim[3]);
    grad_u[2, 4] := (B_mat[1, 4] * lambda_adj[3, 1]) + (B_mat[2, 4] * lambda_adj[3, 2]) + (B_mat[3, 4] * lambda_adj[3, 3]) + (B_mat[4, 4] * lambda_adj[3, 4]) + (B_mat[5, 4] * lambda_adj[3, 5]) + (B_mat[6, 4] * lambda_adj[3, 6]) + (B_mat[7, 4] * lambda_adj[3, 7]) + (B_mat[8, 4] * lambda_adj[3, 8]) + (R_mpc[4, 1] * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[4, 2] * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[4, 3] * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[4, 4] * (u_seq[2, 4] - u_ref_hor[2, 4]));
    u_seq[2, 4] := LIMIT(u_min_lim[4], u_seq[2, 4] - (rMPC_StepSize * grad_u[2, 4]), u_max_lim[4]);
    lambda_adj[1, 1] := (Q_mpc[1, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[1, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[1, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[1, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[1, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[1, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[1, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[1, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 1] * lambda_adj[2, 1]) + (A_mat[2, 1] * lambda_adj[2, 2]) + (A_mat[3, 1] * lambda_adj[2, 3]) + (A_mat[4, 1] * lambda_adj[2, 4]) + (A_mat[5, 1] * lambda_adj[2, 5]) + (A_mat[6, 1] * lambda_adj[2, 6]) + (A_mat[7, 1] * lambda_adj[2, 7]) + (A_mat[8, 1] * lambda_adj[2, 8]);
    lambda_adj[1, 2] := (Q_mpc[2, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[2, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[2, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[2, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[2, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[2, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[2, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[2, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 2] * lambda_adj[2, 1]) + (A_mat[2, 2] * lambda_adj[2, 2]) + (A_mat[3, 2] * lambda_adj[2, 3]) + (A_mat[4, 2] * lambda_adj[2, 4]) + (A_mat[5, 2] * lambda_adj[2, 5]) + (A_mat[6, 2] * lambda_adj[2, 6]) + (A_mat[7, 2] * lambda_adj[2, 7]) + (A_mat[8, 2] * lambda_adj[2, 8]);
    lambda_adj[1, 3] := (Q_mpc[3, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[3, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[3, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[3, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[3, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[3, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[3, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[3, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 3] * lambda_adj[2, 1]) + (A_mat[2, 3] * lambda_adj[2, 2]) + (A_mat[3, 3] * lambda_adj[2, 3]) + (A_mat[4, 3] * lambda_adj[2, 4]) + (A_mat[5, 3] * lambda_adj[2, 5]) + (A_mat[6, 3] * lambda_adj[2, 6]) + (A_mat[7, 3] * lambda_adj[2, 7]) + (A_mat[8, 3] * lambda_adj[2, 8]);
    lambda_adj[1, 4] := (Q_mpc[4, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[4, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[4, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[4, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[4, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[4, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[4, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[4, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 4] * lambda_adj[2, 1]) + (A_mat[2, 4] * lambda_adj[2, 2]) + (A_mat[3, 4] * lambda_adj[2, 3]) + (A_mat[4, 4] * lambda_adj[2, 4]) + (A_mat[5, 4] * lambda_adj[2, 5]) + (A_mat[6, 4] * lambda_adj[2, 6]) + (A_mat[7, 4] * lambda_adj[2, 7]) + (A_mat[8, 4] * lambda_adj[2, 8]);
    lambda_adj[1, 5] := (Q_mpc[5, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[5, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[5, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[5, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[5, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[5, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[5, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[5, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 5] * lambda_adj[2, 1]) + (A_mat[2, 5] * lambda_adj[2, 2]) + (A_mat[3, 5] * lambda_adj[2, 3]) + (A_mat[4, 5] * lambda_adj[2, 4]) + (A_mat[5, 5] * lambda_adj[2, 5]) + (A_mat[6, 5] * lambda_adj[2, 6]) + (A_mat[7, 5] * lambda_adj[2, 7]) + (A_mat[8, 5] * lambda_adj[2, 8]);
    lambda_adj[1, 6] := (Q_mpc[6, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[6, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[6, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[6, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[6, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[6, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[6, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[6, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 6] * lambda_adj[2, 1]) + (A_mat[2, 6] * lambda_adj[2, 2]) + (A_mat[3, 6] * lambda_adj[2, 3]) + (A_mat[4, 6] * lambda_adj[2, 4]) + (A_mat[5, 6] * lambda_adj[2, 5]) + (A_mat[6, 6] * lambda_adj[2, 6]) + (A_mat[7, 6] * lambda_adj[2, 7]) + (A_mat[8, 6] * lambda_adj[2, 8]);
    lambda_adj[1, 7] := (Q_mpc[7, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[7, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[7, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[7, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[7, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[7, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[7, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[7, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 7] * lambda_adj[2, 1]) + (A_mat[2, 7] * lambda_adj[2, 2]) + (A_mat[3, 7] * lambda_adj[2, 3]) + (A_mat[4, 7] * lambda_adj[2, 4]) + (A_mat[5, 7] * lambda_adj[2, 5]) + (A_mat[6, 7] * lambda_adj[2, 6]) + (A_mat[7, 7] * lambda_adj[2, 7]) + (A_mat[8, 7] * lambda_adj[2, 8]);
    lambda_adj[1, 8] := (Q_mpc[8, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[8, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[8, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[8, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[8, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[8, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[8, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[8, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (A_mat[1, 8] * lambda_adj[2, 1]) + (A_mat[2, 8] * lambda_adj[2, 2]) + (A_mat[3, 8] * lambda_adj[2, 3]) + (A_mat[4, 8] * lambda_adj[2, 4]) + (A_mat[5, 8] * lambda_adj[2, 5]) + (A_mat[6, 8] * lambda_adj[2, 6]) + (A_mat[7, 8] * lambda_adj[2, 7]) + (A_mat[8, 8] * lambda_adj[2, 8]);
    grad_u[1, 1] := (B_mat[1, 1] * lambda_adj[2, 1]) + (B_mat[2, 1] * lambda_adj[2, 2]) + (B_mat[3, 1] * lambda_adj[2, 3]) + (B_mat[4, 1] * lambda_adj[2, 4]) + (B_mat[5, 1] * lambda_adj[2, 5]) + (B_mat[6, 1] * lambda_adj[2, 6]) + (B_mat[7, 1] * lambda_adj[2, 7]) + (B_mat[8, 1] * lambda_adj[2, 8]) + (R_mpc[1, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[1, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[1, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[1, 4] * (u_seq[1, 4] - u_ref_hor[1, 4]));
    u_seq[1, 1] := LIMIT(u_min_lim[1], u_seq[1, 1] - (rMPC_StepSize * grad_u[1, 1]), u_max_lim[1]);
    grad_u[1, 2] := (B_mat[1, 2] * lambda_adj[2, 1]) + (B_mat[2, 2] * lambda_adj[2, 2]) + (B_mat[3, 2] * lambda_adj[2, 3]) + (B_mat[4, 2] * lambda_adj[2, 4]) + (B_mat[5, 2] * lambda_adj[2, 5]) + (B_mat[6, 2] * lambda_adj[2, 6]) + (B_mat[7, 2] * lambda_adj[2, 7]) + (B_mat[8, 2] * lambda_adj[2, 8]) + (R_mpc[2, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[2, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[2, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[2, 4] * (u_seq[1, 4] - u_ref_hor[1, 4]));
    u_seq[1, 2] := LIMIT(u_min_lim[2], u_seq[1, 2] - (rMPC_StepSize * grad_u[1, 2]), u_max_lim[2]);
    grad_u[1, 3] := (B_mat[1, 3] * lambda_adj[2, 1]) + (B_mat[2, 3] * lambda_adj[2, 2]) + (B_mat[3, 3] * lambda_adj[2, 3]) + (B_mat[4, 3] * lambda_adj[2, 4]) + (B_mat[5, 3] * lambda_adj[2, 5]) + (B_mat[6, 3] * lambda_adj[2, 6]) + (B_mat[7, 3] * lambda_adj[2, 7]) + (B_mat[8, 3] * lambda_adj[2, 8]) + (R_mpc[3, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[3, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[3, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[3, 4] * (u_seq[1, 4] - u_ref_hor[1, 4]));
    u_seq[1, 3] := LIMIT(u_min_lim[3], u_seq[1, 3] - (rMPC_StepSize * grad_u[1, 3]), u_max_lim[3]);
    grad_u[1, 4] := (B_mat[1, 4] * lambda_adj[2, 1]) + (B_mat[2, 4] * lambda_adj[2, 2]) + (B_mat[3, 4] * lambda_adj[2, 3]) + (B_mat[4, 4] * lambda_adj[2, 4]) + (B_mat[5, 4] * lambda_adj[2, 5]) + (B_mat[6, 4] * lambda_adj[2, 6]) + (B_mat[7, 4] * lambda_adj[2, 7]) + (B_mat[8, 4] * lambda_adj[2, 8]) + (R_mpc[4, 1] * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[4, 2] * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[4, 3] * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[4, 4] * (u_seq[1, 4] - u_ref_hor[1, 4]));
    u_seq[1, 4] := LIMIT(u_min_lim[4], u_seq[1, 4] - (rMPC_StepSize * grad_u[1, 4]), u_max_lim[4]);
    lambda_adj[0, 1] := (Q_mpc[1, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[1, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[1, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[1, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[1, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[1, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[1, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[1, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 1] * lambda_adj[1, 1]) + (A_mat[2, 1] * lambda_adj[1, 2]) + (A_mat[3, 1] * lambda_adj[1, 3]) + (A_mat[4, 1] * lambda_adj[1, 4]) + (A_mat[5, 1] * lambda_adj[1, 5]) + (A_mat[6, 1] * lambda_adj[1, 6]) + (A_mat[7, 1] * lambda_adj[1, 7]) + (A_mat[8, 1] * lambda_adj[1, 8]);
    lambda_adj[0, 2] := (Q_mpc[2, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[2, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[2, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[2, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[2, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[2, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[2, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[2, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 2] * lambda_adj[1, 1]) + (A_mat[2, 2] * lambda_adj[1, 2]) + (A_mat[3, 2] * lambda_adj[1, 3]) + (A_mat[4, 2] * lambda_adj[1, 4]) + (A_mat[5, 2] * lambda_adj[1, 5]) + (A_mat[6, 2] * lambda_adj[1, 6]) + (A_mat[7, 2] * lambda_adj[1, 7]) + (A_mat[8, 2] * lambda_adj[1, 8]);
    lambda_adj[0, 3] := (Q_mpc[3, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[3, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[3, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[3, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[3, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[3, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[3, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[3, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 3] * lambda_adj[1, 1]) + (A_mat[2, 3] * lambda_adj[1, 2]) + (A_mat[3, 3] * lambda_adj[1, 3]) + (A_mat[4, 3] * lambda_adj[1, 4]) + (A_mat[5, 3] * lambda_adj[1, 5]) + (A_mat[6, 3] * lambda_adj[1, 6]) + (A_mat[7, 3] * lambda_adj[1, 7]) + (A_mat[8, 3] * lambda_adj[1, 8]);
    lambda_adj[0, 4] := (Q_mpc[4, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[4, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[4, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[4, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[4, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[4, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[4, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[4, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 4] * lambda_adj[1, 1]) + (A_mat[2, 4] * lambda_adj[1, 2]) + (A_mat[3, 4] * lambda_adj[1, 3]) + (A_mat[4, 4] * lambda_adj[1, 4]) + (A_mat[5, 4] * lambda_adj[1, 5]) + (A_mat[6, 4] * lambda_adj[1, 6]) + (A_mat[7, 4] * lambda_adj[1, 7]) + (A_mat[8, 4] * lambda_adj[1, 8]);
    lambda_adj[0, 5] := (Q_mpc[5, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[5, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[5, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[5, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[5, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[5, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[5, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[5, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 5] * lambda_adj[1, 1]) + (A_mat[2, 5] * lambda_adj[1, 2]) + (A_mat[3, 5] * lambda_adj[1, 3]) + (A_mat[4, 5] * lambda_adj[1, 4]) + (A_mat[5, 5] * lambda_adj[1, 5]) + (A_mat[6, 5] * lambda_adj[1, 6]) + (A_mat[7, 5] * lambda_adj[1, 7]) + (A_mat[8, 5] * lambda_adj[1, 8]);
    lambda_adj[0, 6] := (Q_mpc[6, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[6, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[6, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[6, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[6, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[6, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[6, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[6, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 6] * lambda_adj[1, 1]) + (A_mat[2, 6] * lambda_adj[1, 2]) + (A_mat[3, 6] * lambda_adj[1, 3]) + (A_mat[4, 6] * lambda_adj[1, 4]) + (A_mat[5, 6] * lambda_adj[1, 5]) + (A_mat[6, 6] * lambda_adj[1, 6]) + (A_mat[7, 6] * lambda_adj[1, 7]) + (A_mat[8, 6] * lambda_adj[1, 8]);
    lambda_adj[0, 7] := (Q_mpc[7, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[7, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[7, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[7, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[7, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[7, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[7, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[7, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 7] * lambda_adj[1, 1]) + (A_mat[2, 7] * lambda_adj[1, 2]) + (A_mat[3, 7] * lambda_adj[1, 3]) + (A_mat[4, 7] * lambda_adj[1, 4]) + (A_mat[5, 7] * lambda_adj[1, 5]) + (A_mat[6, 7] * lambda_adj[1, 6]) + (A_mat[7, 7] * lambda_adj[1, 7]) + (A_mat[8, 7] * lambda_adj[1, 8]);
    lambda_adj[0, 8] := (Q_mpc[8, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[8, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[8, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[8, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[8, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[8, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[8, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[8, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (A_mat[1, 8] * lambda_adj[1, 1]) + (A_mat[2, 8] * lambda_adj[1, 2]) + (A_mat[3, 8] * lambda_adj[1, 3]) + (A_mat[4, 8] * lambda_adj[1, 4]) + (A_mat[5, 8] * lambda_adj[1, 5]) + (A_mat[6, 8] * lambda_adj[1, 6]) + (A_mat[7, 8] * lambda_adj[1, 7]) + (A_mat[8, 8] * lambda_adj[1, 8]);
    grad_u[0, 1] := (B_mat[1, 1] * lambda_adj[1, 1]) + (B_mat[2, 1] * lambda_adj[1, 2]) + (B_mat[3, 1] * lambda_adj[1, 3]) + (B_mat[4, 1] * lambda_adj[1, 4]) + (B_mat[5, 1] * lambda_adj[1, 5]) + (B_mat[6, 1] * lambda_adj[1, 6]) + (B_mat[7, 1] * lambda_adj[1, 7]) + (B_mat[8, 1] * lambda_adj[1, 8]) + (R_mpc[1, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[1, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[1, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[1, 4] * (u_seq[0, 4] - u_ref_hor[0, 4]));
    u_seq[0, 1] := LIMIT(u_min_lim[1], u_seq[0, 1] - (rMPC_StepSize * grad_u[0, 1]), u_max_lim[1]);
    grad_u[0, 2] := (B_mat[1, 2] * lambda_adj[1, 1]) + (B_mat[2, 2] * lambda_adj[1, 2]) + (B_mat[3, 2] * lambda_adj[1, 3]) + (B_mat[4, 2] * lambda_adj[1, 4]) + (B_mat[5, 2] * lambda_adj[1, 5]) + (B_mat[6, 2] * lambda_adj[1, 6]) + (B_mat[7, 2] * lambda_adj[1, 7]) + (B_mat[8, 2] * lambda_adj[1, 8]) + (R_mpc[2, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[2, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[2, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[2, 4] * (u_seq[0, 4] - u_ref_hor[0, 4]));
    u_seq[0, 2] := LIMIT(u_min_lim[2], u_seq[0, 2] - (rMPC_StepSize * grad_u[0, 2]), u_max_lim[2]);
    grad_u[0, 3] := (B_mat[1, 3] * lambda_adj[1, 1]) + (B_mat[2, 3] * lambda_adj[1, 2]) + (B_mat[3, 3] * lambda_adj[1, 3]) + (B_mat[4, 3] * lambda_adj[1, 4]) + (B_mat[5, 3] * lambda_adj[1, 5]) + (B_mat[6, 3] * lambda_adj[1, 6]) + (B_mat[7, 3] * lambda_adj[1, 7]) + (B_mat[8, 3] * lambda_adj[1, 8]) + (R_mpc[3, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[3, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[3, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[3, 4] * (u_seq[0, 4] - u_ref_hor[0, 4]));
    u_seq[0, 3] := LIMIT(u_min_lim[3], u_seq[0, 3] - (rMPC_StepSize * grad_u[0, 3]), u_max_lim[3]);
    grad_u[0, 4] := (B_mat[1, 4] * lambda_adj[1, 1]) + (B_mat[2, 4] * lambda_adj[1, 2]) + (B_mat[3, 4] * lambda_adj[1, 3]) + (B_mat[4, 4] * lambda_adj[1, 4]) + (B_mat[5, 4] * lambda_adj[1, 5]) + (B_mat[6, 4] * lambda_adj[1, 6]) + (B_mat[7, 4] * lambda_adj[1, 7]) + (B_mat[8, 4] * lambda_adj[1, 8]) + (R_mpc[4, 1] * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[4, 2] * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[4, 3] * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[4, 4] * (u_seq[0, 4] - u_ref_hor[0, 4]));
    u_seq[0, 4] := LIMIT(u_min_lim[4], u_seq[0, 4] - (rMPC_StepSize * grad_u[0, 4]), u_max_lim[4]);

    (* === Pass 2: Forward Re-Evaluation After Gradient Step & Horizon Slew Projection === *)
    x_horizon[1, 1] := (A_mat[1, 1] * x_horizon[0, 1]) + (A_mat[1, 2] * x_horizon[0, 2]) + (A_mat[1, 3] * x_horizon[0, 3]) + (A_mat[1, 4] * x_horizon[0, 4]) + (A_mat[1, 5] * x_horizon[0, 5]) + (A_mat[1, 6] * x_horizon[0, 6]) + (A_mat[1, 7] * x_horizon[0, 7]) + (A_mat[1, 8] * x_horizon[0, 8]) + (B_mat[1, 1] * u_seq[0, 1]) + (B_mat[1, 2] * u_seq[0, 2]) + (B_mat[1, 3] * u_seq[0, 3]) + (B_mat[1, 4] * u_seq[0, 4]);
    x_horizon[1, 2] := (A_mat[2, 1] * x_horizon[0, 1]) + (A_mat[2, 2] * x_horizon[0, 2]) + (A_mat[2, 3] * x_horizon[0, 3]) + (A_mat[2, 4] * x_horizon[0, 4]) + (A_mat[2, 5] * x_horizon[0, 5]) + (A_mat[2, 6] * x_horizon[0, 6]) + (A_mat[2, 7] * x_horizon[0, 7]) + (A_mat[2, 8] * x_horizon[0, 8]) + (B_mat[2, 1] * u_seq[0, 1]) + (B_mat[2, 2] * u_seq[0, 2]) + (B_mat[2, 3] * u_seq[0, 3]) + (B_mat[2, 4] * u_seq[0, 4]);
    x_horizon[1, 3] := (A_mat[3, 1] * x_horizon[0, 1]) + (A_mat[3, 2] * x_horizon[0, 2]) + (A_mat[3, 3] * x_horizon[0, 3]) + (A_mat[3, 4] * x_horizon[0, 4]) + (A_mat[3, 5] * x_horizon[0, 5]) + (A_mat[3, 6] * x_horizon[0, 6]) + (A_mat[3, 7] * x_horizon[0, 7]) + (A_mat[3, 8] * x_horizon[0, 8]) + (B_mat[3, 1] * u_seq[0, 1]) + (B_mat[3, 2] * u_seq[0, 2]) + (B_mat[3, 3] * u_seq[0, 3]) + (B_mat[3, 4] * u_seq[0, 4]);
    x_horizon[1, 4] := (A_mat[4, 1] * x_horizon[0, 1]) + (A_mat[4, 2] * x_horizon[0, 2]) + (A_mat[4, 3] * x_horizon[0, 3]) + (A_mat[4, 4] * x_horizon[0, 4]) + (A_mat[4, 5] * x_horizon[0, 5]) + (A_mat[4, 6] * x_horizon[0, 6]) + (A_mat[4, 7] * x_horizon[0, 7]) + (A_mat[4, 8] * x_horizon[0, 8]) + (B_mat[4, 1] * u_seq[0, 1]) + (B_mat[4, 2] * u_seq[0, 2]) + (B_mat[4, 3] * u_seq[0, 3]) + (B_mat[4, 4] * u_seq[0, 4]);
    x_horizon[1, 5] := (A_mat[5, 1] * x_horizon[0, 1]) + (A_mat[5, 2] * x_horizon[0, 2]) + (A_mat[5, 3] * x_horizon[0, 3]) + (A_mat[5, 4] * x_horizon[0, 4]) + (A_mat[5, 5] * x_horizon[0, 5]) + (A_mat[5, 6] * x_horizon[0, 6]) + (A_mat[5, 7] * x_horizon[0, 7]) + (A_mat[5, 8] * x_horizon[0, 8]) + (B_mat[5, 1] * u_seq[0, 1]) + (B_mat[5, 2] * u_seq[0, 2]) + (B_mat[5, 3] * u_seq[0, 3]) + (B_mat[5, 4] * u_seq[0, 4]);
    x_horizon[1, 6] := (A_mat[6, 1] * x_horizon[0, 1]) + (A_mat[6, 2] * x_horizon[0, 2]) + (A_mat[6, 3] * x_horizon[0, 3]) + (A_mat[6, 4] * x_horizon[0, 4]) + (A_mat[6, 5] * x_horizon[0, 5]) + (A_mat[6, 6] * x_horizon[0, 6]) + (A_mat[6, 7] * x_horizon[0, 7]) + (A_mat[6, 8] * x_horizon[0, 8]) + (B_mat[6, 1] * u_seq[0, 1]) + (B_mat[6, 2] * u_seq[0, 2]) + (B_mat[6, 3] * u_seq[0, 3]) + (B_mat[6, 4] * u_seq[0, 4]);
    x_horizon[1, 7] := (A_mat[7, 1] * x_horizon[0, 1]) + (A_mat[7, 2] * x_horizon[0, 2]) + (A_mat[7, 3] * x_horizon[0, 3]) + (A_mat[7, 4] * x_horizon[0, 4]) + (A_mat[7, 5] * x_horizon[0, 5]) + (A_mat[7, 6] * x_horizon[0, 6]) + (A_mat[7, 7] * x_horizon[0, 7]) + (A_mat[7, 8] * x_horizon[0, 8]) + (B_mat[7, 1] * u_seq[0, 1]) + (B_mat[7, 2] * u_seq[0, 2]) + (B_mat[7, 3] * u_seq[0, 3]) + (B_mat[7, 4] * u_seq[0, 4]);
    x_horizon[1, 8] := (A_mat[8, 1] * x_horizon[0, 1]) + (A_mat[8, 2] * x_horizon[0, 2]) + (A_mat[8, 3] * x_horizon[0, 3]) + (A_mat[8, 4] * x_horizon[0, 4]) + (A_mat[8, 5] * x_horizon[0, 5]) + (A_mat[8, 6] * x_horizon[0, 6]) + (A_mat[8, 7] * x_horizon[0, 7]) + (A_mat[8, 8] * x_horizon[0, 8]) + (B_mat[8, 1] * u_seq[0, 1]) + (B_mat[8, 2] * u_seq[0, 2]) + (B_mat[8, 3] * u_seq[0, 3]) + (B_mat[8, 4] * u_seq[0, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[1, 1] - u_seq[0, 1], du_slew_lim[1]);
    u_seq[1, 1] := LIMIT(u_min_lim[1], u_seq[0, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[1, 2] - u_seq[0, 2], du_slew_lim[2]);
    u_seq[1, 2] := LIMIT(u_min_lim[2], u_seq[0, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[1, 3] - u_seq[0, 3], du_slew_lim[3]);
    u_seq[1, 3] := LIMIT(u_min_lim[3], u_seq[0, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[1, 4] - u_seq[0, 4], du_slew_lim[4]);
    u_seq[1, 4] := LIMIT(u_min_lim[4], u_seq[0, 4] + rTempA, u_max_lim[4]);
    x_horizon[2, 1] := (A_mat[1, 1] * x_horizon[1, 1]) + (A_mat[1, 2] * x_horizon[1, 2]) + (A_mat[1, 3] * x_horizon[1, 3]) + (A_mat[1, 4] * x_horizon[1, 4]) + (A_mat[1, 5] * x_horizon[1, 5]) + (A_mat[1, 6] * x_horizon[1, 6]) + (A_mat[1, 7] * x_horizon[1, 7]) + (A_mat[1, 8] * x_horizon[1, 8]) + (B_mat[1, 1] * u_seq[1, 1]) + (B_mat[1, 2] * u_seq[1, 2]) + (B_mat[1, 3] * u_seq[1, 3]) + (B_mat[1, 4] * u_seq[1, 4]);
    x_horizon[2, 2] := (A_mat[2, 1] * x_horizon[1, 1]) + (A_mat[2, 2] * x_horizon[1, 2]) + (A_mat[2, 3] * x_horizon[1, 3]) + (A_mat[2, 4] * x_horizon[1, 4]) + (A_mat[2, 5] * x_horizon[1, 5]) + (A_mat[2, 6] * x_horizon[1, 6]) + (A_mat[2, 7] * x_horizon[1, 7]) + (A_mat[2, 8] * x_horizon[1, 8]) + (B_mat[2, 1] * u_seq[1, 1]) + (B_mat[2, 2] * u_seq[1, 2]) + (B_mat[2, 3] * u_seq[1, 3]) + (B_mat[2, 4] * u_seq[1, 4]);
    x_horizon[2, 3] := (A_mat[3, 1] * x_horizon[1, 1]) + (A_mat[3, 2] * x_horizon[1, 2]) + (A_mat[3, 3] * x_horizon[1, 3]) + (A_mat[3, 4] * x_horizon[1, 4]) + (A_mat[3, 5] * x_horizon[1, 5]) + (A_mat[3, 6] * x_horizon[1, 6]) + (A_mat[3, 7] * x_horizon[1, 7]) + (A_mat[3, 8] * x_horizon[1, 8]) + (B_mat[3, 1] * u_seq[1, 1]) + (B_mat[3, 2] * u_seq[1, 2]) + (B_mat[3, 3] * u_seq[1, 3]) + (B_mat[3, 4] * u_seq[1, 4]);
    x_horizon[2, 4] := (A_mat[4, 1] * x_horizon[1, 1]) + (A_mat[4, 2] * x_horizon[1, 2]) + (A_mat[4, 3] * x_horizon[1, 3]) + (A_mat[4, 4] * x_horizon[1, 4]) + (A_mat[4, 5] * x_horizon[1, 5]) + (A_mat[4, 6] * x_horizon[1, 6]) + (A_mat[4, 7] * x_horizon[1, 7]) + (A_mat[4, 8] * x_horizon[1, 8]) + (B_mat[4, 1] * u_seq[1, 1]) + (B_mat[4, 2] * u_seq[1, 2]) + (B_mat[4, 3] * u_seq[1, 3]) + (B_mat[4, 4] * u_seq[1, 4]);
    x_horizon[2, 5] := (A_mat[5, 1] * x_horizon[1, 1]) + (A_mat[5, 2] * x_horizon[1, 2]) + (A_mat[5, 3] * x_horizon[1, 3]) + (A_mat[5, 4] * x_horizon[1, 4]) + (A_mat[5, 5] * x_horizon[1, 5]) + (A_mat[5, 6] * x_horizon[1, 6]) + (A_mat[5, 7] * x_horizon[1, 7]) + (A_mat[5, 8] * x_horizon[1, 8]) + (B_mat[5, 1] * u_seq[1, 1]) + (B_mat[5, 2] * u_seq[1, 2]) + (B_mat[5, 3] * u_seq[1, 3]) + (B_mat[5, 4] * u_seq[1, 4]);
    x_horizon[2, 6] := (A_mat[6, 1] * x_horizon[1, 1]) + (A_mat[6, 2] * x_horizon[1, 2]) + (A_mat[6, 3] * x_horizon[1, 3]) + (A_mat[6, 4] * x_horizon[1, 4]) + (A_mat[6, 5] * x_horizon[1, 5]) + (A_mat[6, 6] * x_horizon[1, 6]) + (A_mat[6, 7] * x_horizon[1, 7]) + (A_mat[6, 8] * x_horizon[1, 8]) + (B_mat[6, 1] * u_seq[1, 1]) + (B_mat[6, 2] * u_seq[1, 2]) + (B_mat[6, 3] * u_seq[1, 3]) + (B_mat[6, 4] * u_seq[1, 4]);
    x_horizon[2, 7] := (A_mat[7, 1] * x_horizon[1, 1]) + (A_mat[7, 2] * x_horizon[1, 2]) + (A_mat[7, 3] * x_horizon[1, 3]) + (A_mat[7, 4] * x_horizon[1, 4]) + (A_mat[7, 5] * x_horizon[1, 5]) + (A_mat[7, 6] * x_horizon[1, 6]) + (A_mat[7, 7] * x_horizon[1, 7]) + (A_mat[7, 8] * x_horizon[1, 8]) + (B_mat[7, 1] * u_seq[1, 1]) + (B_mat[7, 2] * u_seq[1, 2]) + (B_mat[7, 3] * u_seq[1, 3]) + (B_mat[7, 4] * u_seq[1, 4]);
    x_horizon[2, 8] := (A_mat[8, 1] * x_horizon[1, 1]) + (A_mat[8, 2] * x_horizon[1, 2]) + (A_mat[8, 3] * x_horizon[1, 3]) + (A_mat[8, 4] * x_horizon[1, 4]) + (A_mat[8, 5] * x_horizon[1, 5]) + (A_mat[8, 6] * x_horizon[1, 6]) + (A_mat[8, 7] * x_horizon[1, 7]) + (A_mat[8, 8] * x_horizon[1, 8]) + (B_mat[8, 1] * u_seq[1, 1]) + (B_mat[8, 2] * u_seq[1, 2]) + (B_mat[8, 3] * u_seq[1, 3]) + (B_mat[8, 4] * u_seq[1, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[2, 1] - u_seq[1, 1], du_slew_lim[1]);
    u_seq[2, 1] := LIMIT(u_min_lim[1], u_seq[1, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[2, 2] - u_seq[1, 2], du_slew_lim[2]);
    u_seq[2, 2] := LIMIT(u_min_lim[2], u_seq[1, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[2, 3] - u_seq[1, 3], du_slew_lim[3]);
    u_seq[2, 3] := LIMIT(u_min_lim[3], u_seq[1, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[2, 4] - u_seq[1, 4], du_slew_lim[4]);
    u_seq[2, 4] := LIMIT(u_min_lim[4], u_seq[1, 4] + rTempA, u_max_lim[4]);
    x_horizon[3, 1] := (A_mat[1, 1] * x_horizon[2, 1]) + (A_mat[1, 2] * x_horizon[2, 2]) + (A_mat[1, 3] * x_horizon[2, 3]) + (A_mat[1, 4] * x_horizon[2, 4]) + (A_mat[1, 5] * x_horizon[2, 5]) + (A_mat[1, 6] * x_horizon[2, 6]) + (A_mat[1, 7] * x_horizon[2, 7]) + (A_mat[1, 8] * x_horizon[2, 8]) + (B_mat[1, 1] * u_seq[2, 1]) + (B_mat[1, 2] * u_seq[2, 2]) + (B_mat[1, 3] * u_seq[2, 3]) + (B_mat[1, 4] * u_seq[2, 4]);
    x_horizon[3, 2] := (A_mat[2, 1] * x_horizon[2, 1]) + (A_mat[2, 2] * x_horizon[2, 2]) + (A_mat[2, 3] * x_horizon[2, 3]) + (A_mat[2, 4] * x_horizon[2, 4]) + (A_mat[2, 5] * x_horizon[2, 5]) + (A_mat[2, 6] * x_horizon[2, 6]) + (A_mat[2, 7] * x_horizon[2, 7]) + (A_mat[2, 8] * x_horizon[2, 8]) + (B_mat[2, 1] * u_seq[2, 1]) + (B_mat[2, 2] * u_seq[2, 2]) + (B_mat[2, 3] * u_seq[2, 3]) + (B_mat[2, 4] * u_seq[2, 4]);
    x_horizon[3, 3] := (A_mat[3, 1] * x_horizon[2, 1]) + (A_mat[3, 2] * x_horizon[2, 2]) + (A_mat[3, 3] * x_horizon[2, 3]) + (A_mat[3, 4] * x_horizon[2, 4]) + (A_mat[3, 5] * x_horizon[2, 5]) + (A_mat[3, 6] * x_horizon[2, 6]) + (A_mat[3, 7] * x_horizon[2, 7]) + (A_mat[3, 8] * x_horizon[2, 8]) + (B_mat[3, 1] * u_seq[2, 1]) + (B_mat[3, 2] * u_seq[2, 2]) + (B_mat[3, 3] * u_seq[2, 3]) + (B_mat[3, 4] * u_seq[2, 4]);
    x_horizon[3, 4] := (A_mat[4, 1] * x_horizon[2, 1]) + (A_mat[4, 2] * x_horizon[2, 2]) + (A_mat[4, 3] * x_horizon[2, 3]) + (A_mat[4, 4] * x_horizon[2, 4]) + (A_mat[4, 5] * x_horizon[2, 5]) + (A_mat[4, 6] * x_horizon[2, 6]) + (A_mat[4, 7] * x_horizon[2, 7]) + (A_mat[4, 8] * x_horizon[2, 8]) + (B_mat[4, 1] * u_seq[2, 1]) + (B_mat[4, 2] * u_seq[2, 2]) + (B_mat[4, 3] * u_seq[2, 3]) + (B_mat[4, 4] * u_seq[2, 4]);
    x_horizon[3, 5] := (A_mat[5, 1] * x_horizon[2, 1]) + (A_mat[5, 2] * x_horizon[2, 2]) + (A_mat[5, 3] * x_horizon[2, 3]) + (A_mat[5, 4] * x_horizon[2, 4]) + (A_mat[5, 5] * x_horizon[2, 5]) + (A_mat[5, 6] * x_horizon[2, 6]) + (A_mat[5, 7] * x_horizon[2, 7]) + (A_mat[5, 8] * x_horizon[2, 8]) + (B_mat[5, 1] * u_seq[2, 1]) + (B_mat[5, 2] * u_seq[2, 2]) + (B_mat[5, 3] * u_seq[2, 3]) + (B_mat[5, 4] * u_seq[2, 4]);
    x_horizon[3, 6] := (A_mat[6, 1] * x_horizon[2, 1]) + (A_mat[6, 2] * x_horizon[2, 2]) + (A_mat[6, 3] * x_horizon[2, 3]) + (A_mat[6, 4] * x_horizon[2, 4]) + (A_mat[6, 5] * x_horizon[2, 5]) + (A_mat[6, 6] * x_horizon[2, 6]) + (A_mat[6, 7] * x_horizon[2, 7]) + (A_mat[6, 8] * x_horizon[2, 8]) + (B_mat[6, 1] * u_seq[2, 1]) + (B_mat[6, 2] * u_seq[2, 2]) + (B_mat[6, 3] * u_seq[2, 3]) + (B_mat[6, 4] * u_seq[2, 4]);
    x_horizon[3, 7] := (A_mat[7, 1] * x_horizon[2, 1]) + (A_mat[7, 2] * x_horizon[2, 2]) + (A_mat[7, 3] * x_horizon[2, 3]) + (A_mat[7, 4] * x_horizon[2, 4]) + (A_mat[7, 5] * x_horizon[2, 5]) + (A_mat[7, 6] * x_horizon[2, 6]) + (A_mat[7, 7] * x_horizon[2, 7]) + (A_mat[7, 8] * x_horizon[2, 8]) + (B_mat[7, 1] * u_seq[2, 1]) + (B_mat[7, 2] * u_seq[2, 2]) + (B_mat[7, 3] * u_seq[2, 3]) + (B_mat[7, 4] * u_seq[2, 4]);
    x_horizon[3, 8] := (A_mat[8, 1] * x_horizon[2, 1]) + (A_mat[8, 2] * x_horizon[2, 2]) + (A_mat[8, 3] * x_horizon[2, 3]) + (A_mat[8, 4] * x_horizon[2, 4]) + (A_mat[8, 5] * x_horizon[2, 5]) + (A_mat[8, 6] * x_horizon[2, 6]) + (A_mat[8, 7] * x_horizon[2, 7]) + (A_mat[8, 8] * x_horizon[2, 8]) + (B_mat[8, 1] * u_seq[2, 1]) + (B_mat[8, 2] * u_seq[2, 2]) + (B_mat[8, 3] * u_seq[2, 3]) + (B_mat[8, 4] * u_seq[2, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[3, 1] - u_seq[2, 1], du_slew_lim[1]);
    u_seq[3, 1] := LIMIT(u_min_lim[1], u_seq[2, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[3, 2] - u_seq[2, 2], du_slew_lim[2]);
    u_seq[3, 2] := LIMIT(u_min_lim[2], u_seq[2, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[3, 3] - u_seq[2, 3], du_slew_lim[3]);
    u_seq[3, 3] := LIMIT(u_min_lim[3], u_seq[2, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[3, 4] - u_seq[2, 4], du_slew_lim[4]);
    u_seq[3, 4] := LIMIT(u_min_lim[4], u_seq[2, 4] + rTempA, u_max_lim[4]);
    x_horizon[4, 1] := (A_mat[1, 1] * x_horizon[3, 1]) + (A_mat[1, 2] * x_horizon[3, 2]) + (A_mat[1, 3] * x_horizon[3, 3]) + (A_mat[1, 4] * x_horizon[3, 4]) + (A_mat[1, 5] * x_horizon[3, 5]) + (A_mat[1, 6] * x_horizon[3, 6]) + (A_mat[1, 7] * x_horizon[3, 7]) + (A_mat[1, 8] * x_horizon[3, 8]) + (B_mat[1, 1] * u_seq[3, 1]) + (B_mat[1, 2] * u_seq[3, 2]) + (B_mat[1, 3] * u_seq[3, 3]) + (B_mat[1, 4] * u_seq[3, 4]);
    x_horizon[4, 2] := (A_mat[2, 1] * x_horizon[3, 1]) + (A_mat[2, 2] * x_horizon[3, 2]) + (A_mat[2, 3] * x_horizon[3, 3]) + (A_mat[2, 4] * x_horizon[3, 4]) + (A_mat[2, 5] * x_horizon[3, 5]) + (A_mat[2, 6] * x_horizon[3, 6]) + (A_mat[2, 7] * x_horizon[3, 7]) + (A_mat[2, 8] * x_horizon[3, 8]) + (B_mat[2, 1] * u_seq[3, 1]) + (B_mat[2, 2] * u_seq[3, 2]) + (B_mat[2, 3] * u_seq[3, 3]) + (B_mat[2, 4] * u_seq[3, 4]);
    x_horizon[4, 3] := (A_mat[3, 1] * x_horizon[3, 1]) + (A_mat[3, 2] * x_horizon[3, 2]) + (A_mat[3, 3] * x_horizon[3, 3]) + (A_mat[3, 4] * x_horizon[3, 4]) + (A_mat[3, 5] * x_horizon[3, 5]) + (A_mat[3, 6] * x_horizon[3, 6]) + (A_mat[3, 7] * x_horizon[3, 7]) + (A_mat[3, 8] * x_horizon[3, 8]) + (B_mat[3, 1] * u_seq[3, 1]) + (B_mat[3, 2] * u_seq[3, 2]) + (B_mat[3, 3] * u_seq[3, 3]) + (B_mat[3, 4] * u_seq[3, 4]);
    x_horizon[4, 4] := (A_mat[4, 1] * x_horizon[3, 1]) + (A_mat[4, 2] * x_horizon[3, 2]) + (A_mat[4, 3] * x_horizon[3, 3]) + (A_mat[4, 4] * x_horizon[3, 4]) + (A_mat[4, 5] * x_horizon[3, 5]) + (A_mat[4, 6] * x_horizon[3, 6]) + (A_mat[4, 7] * x_horizon[3, 7]) + (A_mat[4, 8] * x_horizon[3, 8]) + (B_mat[4, 1] * u_seq[3, 1]) + (B_mat[4, 2] * u_seq[3, 2]) + (B_mat[4, 3] * u_seq[3, 3]) + (B_mat[4, 4] * u_seq[3, 4]);
    x_horizon[4, 5] := (A_mat[5, 1] * x_horizon[3, 1]) + (A_mat[5, 2] * x_horizon[3, 2]) + (A_mat[5, 3] * x_horizon[3, 3]) + (A_mat[5, 4] * x_horizon[3, 4]) + (A_mat[5, 5] * x_horizon[3, 5]) + (A_mat[5, 6] * x_horizon[3, 6]) + (A_mat[5, 7] * x_horizon[3, 7]) + (A_mat[5, 8] * x_horizon[3, 8]) + (B_mat[5, 1] * u_seq[3, 1]) + (B_mat[5, 2] * u_seq[3, 2]) + (B_mat[5, 3] * u_seq[3, 3]) + (B_mat[5, 4] * u_seq[3, 4]);
    x_horizon[4, 6] := (A_mat[6, 1] * x_horizon[3, 1]) + (A_mat[6, 2] * x_horizon[3, 2]) + (A_mat[6, 3] * x_horizon[3, 3]) + (A_mat[6, 4] * x_horizon[3, 4]) + (A_mat[6, 5] * x_horizon[3, 5]) + (A_mat[6, 6] * x_horizon[3, 6]) + (A_mat[6, 7] * x_horizon[3, 7]) + (A_mat[6, 8] * x_horizon[3, 8]) + (B_mat[6, 1] * u_seq[3, 1]) + (B_mat[6, 2] * u_seq[3, 2]) + (B_mat[6, 3] * u_seq[3, 3]) + (B_mat[6, 4] * u_seq[3, 4]);
    x_horizon[4, 7] := (A_mat[7, 1] * x_horizon[3, 1]) + (A_mat[7, 2] * x_horizon[3, 2]) + (A_mat[7, 3] * x_horizon[3, 3]) + (A_mat[7, 4] * x_horizon[3, 4]) + (A_mat[7, 5] * x_horizon[3, 5]) + (A_mat[7, 6] * x_horizon[3, 6]) + (A_mat[7, 7] * x_horizon[3, 7]) + (A_mat[7, 8] * x_horizon[3, 8]) + (B_mat[7, 1] * u_seq[3, 1]) + (B_mat[7, 2] * u_seq[3, 2]) + (B_mat[7, 3] * u_seq[3, 3]) + (B_mat[7, 4] * u_seq[3, 4]);
    x_horizon[4, 8] := (A_mat[8, 1] * x_horizon[3, 1]) + (A_mat[8, 2] * x_horizon[3, 2]) + (A_mat[8, 3] * x_horizon[3, 3]) + (A_mat[8, 4] * x_horizon[3, 4]) + (A_mat[8, 5] * x_horizon[3, 5]) + (A_mat[8, 6] * x_horizon[3, 6]) + (A_mat[8, 7] * x_horizon[3, 7]) + (A_mat[8, 8] * x_horizon[3, 8]) + (B_mat[8, 1] * u_seq[3, 1]) + (B_mat[8, 2] * u_seq[3, 2]) + (B_mat[8, 3] * u_seq[3, 3]) + (B_mat[8, 4] * u_seq[3, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[4, 1] - u_seq[3, 1], du_slew_lim[1]);
    u_seq[4, 1] := LIMIT(u_min_lim[1], u_seq[3, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[4, 2] - u_seq[3, 2], du_slew_lim[2]);
    u_seq[4, 2] := LIMIT(u_min_lim[2], u_seq[3, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[4, 3] - u_seq[3, 3], du_slew_lim[3]);
    u_seq[4, 3] := LIMIT(u_min_lim[3], u_seq[3, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[4, 4] - u_seq[3, 4], du_slew_lim[4]);
    u_seq[4, 4] := LIMIT(u_min_lim[4], u_seq[3, 4] + rTempA, u_max_lim[4]);
    x_horizon[5, 1] := (A_mat[1, 1] * x_horizon[4, 1]) + (A_mat[1, 2] * x_horizon[4, 2]) + (A_mat[1, 3] * x_horizon[4, 3]) + (A_mat[1, 4] * x_horizon[4, 4]) + (A_mat[1, 5] * x_horizon[4, 5]) + (A_mat[1, 6] * x_horizon[4, 6]) + (A_mat[1, 7] * x_horizon[4, 7]) + (A_mat[1, 8] * x_horizon[4, 8]) + (B_mat[1, 1] * u_seq[4, 1]) + (B_mat[1, 2] * u_seq[4, 2]) + (B_mat[1, 3] * u_seq[4, 3]) + (B_mat[1, 4] * u_seq[4, 4]);
    x_horizon[5, 2] := (A_mat[2, 1] * x_horizon[4, 1]) + (A_mat[2, 2] * x_horizon[4, 2]) + (A_mat[2, 3] * x_horizon[4, 3]) + (A_mat[2, 4] * x_horizon[4, 4]) + (A_mat[2, 5] * x_horizon[4, 5]) + (A_mat[2, 6] * x_horizon[4, 6]) + (A_mat[2, 7] * x_horizon[4, 7]) + (A_mat[2, 8] * x_horizon[4, 8]) + (B_mat[2, 1] * u_seq[4, 1]) + (B_mat[2, 2] * u_seq[4, 2]) + (B_mat[2, 3] * u_seq[4, 3]) + (B_mat[2, 4] * u_seq[4, 4]);
    x_horizon[5, 3] := (A_mat[3, 1] * x_horizon[4, 1]) + (A_mat[3, 2] * x_horizon[4, 2]) + (A_mat[3, 3] * x_horizon[4, 3]) + (A_mat[3, 4] * x_horizon[4, 4]) + (A_mat[3, 5] * x_horizon[4, 5]) + (A_mat[3, 6] * x_horizon[4, 6]) + (A_mat[3, 7] * x_horizon[4, 7]) + (A_mat[3, 8] * x_horizon[4, 8]) + (B_mat[3, 1] * u_seq[4, 1]) + (B_mat[3, 2] * u_seq[4, 2]) + (B_mat[3, 3] * u_seq[4, 3]) + (B_mat[3, 4] * u_seq[4, 4]);
    x_horizon[5, 4] := (A_mat[4, 1] * x_horizon[4, 1]) + (A_mat[4, 2] * x_horizon[4, 2]) + (A_mat[4, 3] * x_horizon[4, 3]) + (A_mat[4, 4] * x_horizon[4, 4]) + (A_mat[4, 5] * x_horizon[4, 5]) + (A_mat[4, 6] * x_horizon[4, 6]) + (A_mat[4, 7] * x_horizon[4, 7]) + (A_mat[4, 8] * x_horizon[4, 8]) + (B_mat[4, 1] * u_seq[4, 1]) + (B_mat[4, 2] * u_seq[4, 2]) + (B_mat[4, 3] * u_seq[4, 3]) + (B_mat[4, 4] * u_seq[4, 4]);
    x_horizon[5, 5] := (A_mat[5, 1] * x_horizon[4, 1]) + (A_mat[5, 2] * x_horizon[4, 2]) + (A_mat[5, 3] * x_horizon[4, 3]) + (A_mat[5, 4] * x_horizon[4, 4]) + (A_mat[5, 5] * x_horizon[4, 5]) + (A_mat[5, 6] * x_horizon[4, 6]) + (A_mat[5, 7] * x_horizon[4, 7]) + (A_mat[5, 8] * x_horizon[4, 8]) + (B_mat[5, 1] * u_seq[4, 1]) + (B_mat[5, 2] * u_seq[4, 2]) + (B_mat[5, 3] * u_seq[4, 3]) + (B_mat[5, 4] * u_seq[4, 4]);
    x_horizon[5, 6] := (A_mat[6, 1] * x_horizon[4, 1]) + (A_mat[6, 2] * x_horizon[4, 2]) + (A_mat[6, 3] * x_horizon[4, 3]) + (A_mat[6, 4] * x_horizon[4, 4]) + (A_mat[6, 5] * x_horizon[4, 5]) + (A_mat[6, 6] * x_horizon[4, 6]) + (A_mat[6, 7] * x_horizon[4, 7]) + (A_mat[6, 8] * x_horizon[4, 8]) + (B_mat[6, 1] * u_seq[4, 1]) + (B_mat[6, 2] * u_seq[4, 2]) + (B_mat[6, 3] * u_seq[4, 3]) + (B_mat[6, 4] * u_seq[4, 4]);
    x_horizon[5, 7] := (A_mat[7, 1] * x_horizon[4, 1]) + (A_mat[7, 2] * x_horizon[4, 2]) + (A_mat[7, 3] * x_horizon[4, 3]) + (A_mat[7, 4] * x_horizon[4, 4]) + (A_mat[7, 5] * x_horizon[4, 5]) + (A_mat[7, 6] * x_horizon[4, 6]) + (A_mat[7, 7] * x_horizon[4, 7]) + (A_mat[7, 8] * x_horizon[4, 8]) + (B_mat[7, 1] * u_seq[4, 1]) + (B_mat[7, 2] * u_seq[4, 2]) + (B_mat[7, 3] * u_seq[4, 3]) + (B_mat[7, 4] * u_seq[4, 4]);
    x_horizon[5, 8] := (A_mat[8, 1] * x_horizon[4, 1]) + (A_mat[8, 2] * x_horizon[4, 2]) + (A_mat[8, 3] * x_horizon[4, 3]) + (A_mat[8, 4] * x_horizon[4, 4]) + (A_mat[8, 5] * x_horizon[4, 5]) + (A_mat[8, 6] * x_horizon[4, 6]) + (A_mat[8, 7] * x_horizon[4, 7]) + (A_mat[8, 8] * x_horizon[4, 8]) + (B_mat[8, 1] * u_seq[4, 1]) + (B_mat[8, 2] * u_seq[4, 2]) + (B_mat[8, 3] * u_seq[4, 3]) + (B_mat[8, 4] * u_seq[4, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[5, 1] - u_seq[4, 1], du_slew_lim[1]);
    u_seq[5, 1] := LIMIT(u_min_lim[1], u_seq[4, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[5, 2] - u_seq[4, 2], du_slew_lim[2]);
    u_seq[5, 2] := LIMIT(u_min_lim[2], u_seq[4, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[5, 3] - u_seq[4, 3], du_slew_lim[3]);
    u_seq[5, 3] := LIMIT(u_min_lim[3], u_seq[4, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[5, 4] - u_seq[4, 4], du_slew_lim[4]);
    u_seq[5, 4] := LIMIT(u_min_lim[4], u_seq[4, 4] + rTempA, u_max_lim[4]);
    x_horizon[6, 1] := (A_mat[1, 1] * x_horizon[5, 1]) + (A_mat[1, 2] * x_horizon[5, 2]) + (A_mat[1, 3] * x_horizon[5, 3]) + (A_mat[1, 4] * x_horizon[5, 4]) + (A_mat[1, 5] * x_horizon[5, 5]) + (A_mat[1, 6] * x_horizon[5, 6]) + (A_mat[1, 7] * x_horizon[5, 7]) + (A_mat[1, 8] * x_horizon[5, 8]) + (B_mat[1, 1] * u_seq[5, 1]) + (B_mat[1, 2] * u_seq[5, 2]) + (B_mat[1, 3] * u_seq[5, 3]) + (B_mat[1, 4] * u_seq[5, 4]);
    x_horizon[6, 2] := (A_mat[2, 1] * x_horizon[5, 1]) + (A_mat[2, 2] * x_horizon[5, 2]) + (A_mat[2, 3] * x_horizon[5, 3]) + (A_mat[2, 4] * x_horizon[5, 4]) + (A_mat[2, 5] * x_horizon[5, 5]) + (A_mat[2, 6] * x_horizon[5, 6]) + (A_mat[2, 7] * x_horizon[5, 7]) + (A_mat[2, 8] * x_horizon[5, 8]) + (B_mat[2, 1] * u_seq[5, 1]) + (B_mat[2, 2] * u_seq[5, 2]) + (B_mat[2, 3] * u_seq[5, 3]) + (B_mat[2, 4] * u_seq[5, 4]);
    x_horizon[6, 3] := (A_mat[3, 1] * x_horizon[5, 1]) + (A_mat[3, 2] * x_horizon[5, 2]) + (A_mat[3, 3] * x_horizon[5, 3]) + (A_mat[3, 4] * x_horizon[5, 4]) + (A_mat[3, 5] * x_horizon[5, 5]) + (A_mat[3, 6] * x_horizon[5, 6]) + (A_mat[3, 7] * x_horizon[5, 7]) + (A_mat[3, 8] * x_horizon[5, 8]) + (B_mat[3, 1] * u_seq[5, 1]) + (B_mat[3, 2] * u_seq[5, 2]) + (B_mat[3, 3] * u_seq[5, 3]) + (B_mat[3, 4] * u_seq[5, 4]);
    x_horizon[6, 4] := (A_mat[4, 1] * x_horizon[5, 1]) + (A_mat[4, 2] * x_horizon[5, 2]) + (A_mat[4, 3] * x_horizon[5, 3]) + (A_mat[4, 4] * x_horizon[5, 4]) + (A_mat[4, 5] * x_horizon[5, 5]) + (A_mat[4, 6] * x_horizon[5, 6]) + (A_mat[4, 7] * x_horizon[5, 7]) + (A_mat[4, 8] * x_horizon[5, 8]) + (B_mat[4, 1] * u_seq[5, 1]) + (B_mat[4, 2] * u_seq[5, 2]) + (B_mat[4, 3] * u_seq[5, 3]) + (B_mat[4, 4] * u_seq[5, 4]);
    x_horizon[6, 5] := (A_mat[5, 1] * x_horizon[5, 1]) + (A_mat[5, 2] * x_horizon[5, 2]) + (A_mat[5, 3] * x_horizon[5, 3]) + (A_mat[5, 4] * x_horizon[5, 4]) + (A_mat[5, 5] * x_horizon[5, 5]) + (A_mat[5, 6] * x_horizon[5, 6]) + (A_mat[5, 7] * x_horizon[5, 7]) + (A_mat[5, 8] * x_horizon[5, 8]) + (B_mat[5, 1] * u_seq[5, 1]) + (B_mat[5, 2] * u_seq[5, 2]) + (B_mat[5, 3] * u_seq[5, 3]) + (B_mat[5, 4] * u_seq[5, 4]);
    x_horizon[6, 6] := (A_mat[6, 1] * x_horizon[5, 1]) + (A_mat[6, 2] * x_horizon[5, 2]) + (A_mat[6, 3] * x_horizon[5, 3]) + (A_mat[6, 4] * x_horizon[5, 4]) + (A_mat[6, 5] * x_horizon[5, 5]) + (A_mat[6, 6] * x_horizon[5, 6]) + (A_mat[6, 7] * x_horizon[5, 7]) + (A_mat[6, 8] * x_horizon[5, 8]) + (B_mat[6, 1] * u_seq[5, 1]) + (B_mat[6, 2] * u_seq[5, 2]) + (B_mat[6, 3] * u_seq[5, 3]) + (B_mat[6, 4] * u_seq[5, 4]);
    x_horizon[6, 7] := (A_mat[7, 1] * x_horizon[5, 1]) + (A_mat[7, 2] * x_horizon[5, 2]) + (A_mat[7, 3] * x_horizon[5, 3]) + (A_mat[7, 4] * x_horizon[5, 4]) + (A_mat[7, 5] * x_horizon[5, 5]) + (A_mat[7, 6] * x_horizon[5, 6]) + (A_mat[7, 7] * x_horizon[5, 7]) + (A_mat[7, 8] * x_horizon[5, 8]) + (B_mat[7, 1] * u_seq[5, 1]) + (B_mat[7, 2] * u_seq[5, 2]) + (B_mat[7, 3] * u_seq[5, 3]) + (B_mat[7, 4] * u_seq[5, 4]);
    x_horizon[6, 8] := (A_mat[8, 1] * x_horizon[5, 1]) + (A_mat[8, 2] * x_horizon[5, 2]) + (A_mat[8, 3] * x_horizon[5, 3]) + (A_mat[8, 4] * x_horizon[5, 4]) + (A_mat[8, 5] * x_horizon[5, 5]) + (A_mat[8, 6] * x_horizon[5, 6]) + (A_mat[8, 7] * x_horizon[5, 7]) + (A_mat[8, 8] * x_horizon[5, 8]) + (B_mat[8, 1] * u_seq[5, 1]) + (B_mat[8, 2] * u_seq[5, 2]) + (B_mat[8, 3] * u_seq[5, 3]) + (B_mat[8, 4] * u_seq[5, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[6, 1] - u_seq[5, 1], du_slew_lim[1]);
    u_seq[6, 1] := LIMIT(u_min_lim[1], u_seq[5, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[6, 2] - u_seq[5, 2], du_slew_lim[2]);
    u_seq[6, 2] := LIMIT(u_min_lim[2], u_seq[5, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[6, 3] - u_seq[5, 3], du_slew_lim[3]);
    u_seq[6, 3] := LIMIT(u_min_lim[3], u_seq[5, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[6, 4] - u_seq[5, 4], du_slew_lim[4]);
    u_seq[6, 4] := LIMIT(u_min_lim[4], u_seq[5, 4] + rTempA, u_max_lim[4]);
    x_horizon[7, 1] := (A_mat[1, 1] * x_horizon[6, 1]) + (A_mat[1, 2] * x_horizon[6, 2]) + (A_mat[1, 3] * x_horizon[6, 3]) + (A_mat[1, 4] * x_horizon[6, 4]) + (A_mat[1, 5] * x_horizon[6, 5]) + (A_mat[1, 6] * x_horizon[6, 6]) + (A_mat[1, 7] * x_horizon[6, 7]) + (A_mat[1, 8] * x_horizon[6, 8]) + (B_mat[1, 1] * u_seq[6, 1]) + (B_mat[1, 2] * u_seq[6, 2]) + (B_mat[1, 3] * u_seq[6, 3]) + (B_mat[1, 4] * u_seq[6, 4]);
    x_horizon[7, 2] := (A_mat[2, 1] * x_horizon[6, 1]) + (A_mat[2, 2] * x_horizon[6, 2]) + (A_mat[2, 3] * x_horizon[6, 3]) + (A_mat[2, 4] * x_horizon[6, 4]) + (A_mat[2, 5] * x_horizon[6, 5]) + (A_mat[2, 6] * x_horizon[6, 6]) + (A_mat[2, 7] * x_horizon[6, 7]) + (A_mat[2, 8] * x_horizon[6, 8]) + (B_mat[2, 1] * u_seq[6, 1]) + (B_mat[2, 2] * u_seq[6, 2]) + (B_mat[2, 3] * u_seq[6, 3]) + (B_mat[2, 4] * u_seq[6, 4]);
    x_horizon[7, 3] := (A_mat[3, 1] * x_horizon[6, 1]) + (A_mat[3, 2] * x_horizon[6, 2]) + (A_mat[3, 3] * x_horizon[6, 3]) + (A_mat[3, 4] * x_horizon[6, 4]) + (A_mat[3, 5] * x_horizon[6, 5]) + (A_mat[3, 6] * x_horizon[6, 6]) + (A_mat[3, 7] * x_horizon[6, 7]) + (A_mat[3, 8] * x_horizon[6, 8]) + (B_mat[3, 1] * u_seq[6, 1]) + (B_mat[3, 2] * u_seq[6, 2]) + (B_mat[3, 3] * u_seq[6, 3]) + (B_mat[3, 4] * u_seq[6, 4]);
    x_horizon[7, 4] := (A_mat[4, 1] * x_horizon[6, 1]) + (A_mat[4, 2] * x_horizon[6, 2]) + (A_mat[4, 3] * x_horizon[6, 3]) + (A_mat[4, 4] * x_horizon[6, 4]) + (A_mat[4, 5] * x_horizon[6, 5]) + (A_mat[4, 6] * x_horizon[6, 6]) + (A_mat[4, 7] * x_horizon[6, 7]) + (A_mat[4, 8] * x_horizon[6, 8]) + (B_mat[4, 1] * u_seq[6, 1]) + (B_mat[4, 2] * u_seq[6, 2]) + (B_mat[4, 3] * u_seq[6, 3]) + (B_mat[4, 4] * u_seq[6, 4]);
    x_horizon[7, 5] := (A_mat[5, 1] * x_horizon[6, 1]) + (A_mat[5, 2] * x_horizon[6, 2]) + (A_mat[5, 3] * x_horizon[6, 3]) + (A_mat[5, 4] * x_horizon[6, 4]) + (A_mat[5, 5] * x_horizon[6, 5]) + (A_mat[5, 6] * x_horizon[6, 6]) + (A_mat[5, 7] * x_horizon[6, 7]) + (A_mat[5, 8] * x_horizon[6, 8]) + (B_mat[5, 1] * u_seq[6, 1]) + (B_mat[5, 2] * u_seq[6, 2]) + (B_mat[5, 3] * u_seq[6, 3]) + (B_mat[5, 4] * u_seq[6, 4]);
    x_horizon[7, 6] := (A_mat[6, 1] * x_horizon[6, 1]) + (A_mat[6, 2] * x_horizon[6, 2]) + (A_mat[6, 3] * x_horizon[6, 3]) + (A_mat[6, 4] * x_horizon[6, 4]) + (A_mat[6, 5] * x_horizon[6, 5]) + (A_mat[6, 6] * x_horizon[6, 6]) + (A_mat[6, 7] * x_horizon[6, 7]) + (A_mat[6, 8] * x_horizon[6, 8]) + (B_mat[6, 1] * u_seq[6, 1]) + (B_mat[6, 2] * u_seq[6, 2]) + (B_mat[6, 3] * u_seq[6, 3]) + (B_mat[6, 4] * u_seq[6, 4]);
    x_horizon[7, 7] := (A_mat[7, 1] * x_horizon[6, 1]) + (A_mat[7, 2] * x_horizon[6, 2]) + (A_mat[7, 3] * x_horizon[6, 3]) + (A_mat[7, 4] * x_horizon[6, 4]) + (A_mat[7, 5] * x_horizon[6, 5]) + (A_mat[7, 6] * x_horizon[6, 6]) + (A_mat[7, 7] * x_horizon[6, 7]) + (A_mat[7, 8] * x_horizon[6, 8]) + (B_mat[7, 1] * u_seq[6, 1]) + (B_mat[7, 2] * u_seq[6, 2]) + (B_mat[7, 3] * u_seq[6, 3]) + (B_mat[7, 4] * u_seq[6, 4]);
    x_horizon[7, 8] := (A_mat[8, 1] * x_horizon[6, 1]) + (A_mat[8, 2] * x_horizon[6, 2]) + (A_mat[8, 3] * x_horizon[6, 3]) + (A_mat[8, 4] * x_horizon[6, 4]) + (A_mat[8, 5] * x_horizon[6, 5]) + (A_mat[8, 6] * x_horizon[6, 6]) + (A_mat[8, 7] * x_horizon[6, 7]) + (A_mat[8, 8] * x_horizon[6, 8]) + (B_mat[8, 1] * u_seq[6, 1]) + (B_mat[8, 2] * u_seq[6, 2]) + (B_mat[8, 3] * u_seq[6, 3]) + (B_mat[8, 4] * u_seq[6, 4]);
    rTempA := LIMIT(-du_slew_lim[1], u_seq[7, 1] - u_seq[6, 1], du_slew_lim[1]);
    u_seq[7, 1] := LIMIT(u_min_lim[1], u_seq[6, 1] + rTempA, u_max_lim[1]);
    rTempA := LIMIT(-du_slew_lim[2], u_seq[7, 2] - u_seq[6, 2], du_slew_lim[2]);
    u_seq[7, 2] := LIMIT(u_min_lim[2], u_seq[6, 2] + rTempA, u_max_lim[2]);
    rTempA := LIMIT(-du_slew_lim[3], u_seq[7, 3] - u_seq[6, 3], du_slew_lim[3]);
    u_seq[7, 3] := LIMIT(u_min_lim[3], u_seq[6, 3] + rTempA, u_max_lim[3]);
    rTempA := LIMIT(-du_slew_lim[4], u_seq[7, 4] - u_seq[6, 4], du_slew_lim[4]);
    u_seq[7, 4] := LIMIT(u_min_lim[4], u_seq[6, 4] + rTempA, u_max_lim[4]);
    x_horizon[8, 1] := (A_mat[1, 1] * x_horizon[7, 1]) + (A_mat[1, 2] * x_horizon[7, 2]) + (A_mat[1, 3] * x_horizon[7, 3]) + (A_mat[1, 4] * x_horizon[7, 4]) + (A_mat[1, 5] * x_horizon[7, 5]) + (A_mat[1, 6] * x_horizon[7, 6]) + (A_mat[1, 7] * x_horizon[7, 7]) + (A_mat[1, 8] * x_horizon[7, 8]) + (B_mat[1, 1] * u_seq[7, 1]) + (B_mat[1, 2] * u_seq[7, 2]) + (B_mat[1, 3] * u_seq[7, 3]) + (B_mat[1, 4] * u_seq[7, 4]);
    x_horizon[8, 2] := (A_mat[2, 1] * x_horizon[7, 1]) + (A_mat[2, 2] * x_horizon[7, 2]) + (A_mat[2, 3] * x_horizon[7, 3]) + (A_mat[2, 4] * x_horizon[7, 4]) + (A_mat[2, 5] * x_horizon[7, 5]) + (A_mat[2, 6] * x_horizon[7, 6]) + (A_mat[2, 7] * x_horizon[7, 7]) + (A_mat[2, 8] * x_horizon[7, 8]) + (B_mat[2, 1] * u_seq[7, 1]) + (B_mat[2, 2] * u_seq[7, 2]) + (B_mat[2, 3] * u_seq[7, 3]) + (B_mat[2, 4] * u_seq[7, 4]);
    x_horizon[8, 3] := (A_mat[3, 1] * x_horizon[7, 1]) + (A_mat[3, 2] * x_horizon[7, 2]) + (A_mat[3, 3] * x_horizon[7, 3]) + (A_mat[3, 4] * x_horizon[7, 4]) + (A_mat[3, 5] * x_horizon[7, 5]) + (A_mat[3, 6] * x_horizon[7, 6]) + (A_mat[3, 7] * x_horizon[7, 7]) + (A_mat[3, 8] * x_horizon[7, 8]) + (B_mat[3, 1] * u_seq[7, 1]) + (B_mat[3, 2] * u_seq[7, 2]) + (B_mat[3, 3] * u_seq[7, 3]) + (B_mat[3, 4] * u_seq[7, 4]);
    x_horizon[8, 4] := (A_mat[4, 1] * x_horizon[7, 1]) + (A_mat[4, 2] * x_horizon[7, 2]) + (A_mat[4, 3] * x_horizon[7, 3]) + (A_mat[4, 4] * x_horizon[7, 4]) + (A_mat[4, 5] * x_horizon[7, 5]) + (A_mat[4, 6] * x_horizon[7, 6]) + (A_mat[4, 7] * x_horizon[7, 7]) + (A_mat[4, 8] * x_horizon[7, 8]) + (B_mat[4, 1] * u_seq[7, 1]) + (B_mat[4, 2] * u_seq[7, 2]) + (B_mat[4, 3] * u_seq[7, 3]) + (B_mat[4, 4] * u_seq[7, 4]);
    x_horizon[8, 5] := (A_mat[5, 1] * x_horizon[7, 1]) + (A_mat[5, 2] * x_horizon[7, 2]) + (A_mat[5, 3] * x_horizon[7, 3]) + (A_mat[5, 4] * x_horizon[7, 4]) + (A_mat[5, 5] * x_horizon[7, 5]) + (A_mat[5, 6] * x_horizon[7, 6]) + (A_mat[5, 7] * x_horizon[7, 7]) + (A_mat[5, 8] * x_horizon[7, 8]) + (B_mat[5, 1] * u_seq[7, 1]) + (B_mat[5, 2] * u_seq[7, 2]) + (B_mat[5, 3] * u_seq[7, 3]) + (B_mat[5, 4] * u_seq[7, 4]);
    x_horizon[8, 6] := (A_mat[6, 1] * x_horizon[7, 1]) + (A_mat[6, 2] * x_horizon[7, 2]) + (A_mat[6, 3] * x_horizon[7, 3]) + (A_mat[6, 4] * x_horizon[7, 4]) + (A_mat[6, 5] * x_horizon[7, 5]) + (A_mat[6, 6] * x_horizon[7, 6]) + (A_mat[6, 7] * x_horizon[7, 7]) + (A_mat[6, 8] * x_horizon[7, 8]) + (B_mat[6, 1] * u_seq[7, 1]) + (B_mat[6, 2] * u_seq[7, 2]) + (B_mat[6, 3] * u_seq[7, 3]) + (B_mat[6, 4] * u_seq[7, 4]);
    x_horizon[8, 7] := (A_mat[7, 1] * x_horizon[7, 1]) + (A_mat[7, 2] * x_horizon[7, 2]) + (A_mat[7, 3] * x_horizon[7, 3]) + (A_mat[7, 4] * x_horizon[7, 4]) + (A_mat[7, 5] * x_horizon[7, 5]) + (A_mat[7, 6] * x_horizon[7, 6]) + (A_mat[7, 7] * x_horizon[7, 7]) + (A_mat[7, 8] * x_horizon[7, 8]) + (B_mat[7, 1] * u_seq[7, 1]) + (B_mat[7, 2] * u_seq[7, 2]) + (B_mat[7, 3] * u_seq[7, 3]) + (B_mat[7, 4] * u_seq[7, 4]);
    x_horizon[8, 8] := (A_mat[8, 1] * x_horizon[7, 1]) + (A_mat[8, 2] * x_horizon[7, 2]) + (A_mat[8, 3] * x_horizon[7, 3]) + (A_mat[8, 4] * x_horizon[7, 4]) + (A_mat[8, 5] * x_horizon[7, 5]) + (A_mat[8, 6] * x_horizon[7, 6]) + (A_mat[8, 7] * x_horizon[7, 7]) + (A_mat[8, 8] * x_horizon[7, 8]) + (B_mat[8, 1] * u_seq[7, 1]) + (B_mat[8, 2] * u_seq[7, 2]) + (B_mat[8, 3] * u_seq[7, 3]) + (B_mat[8, 4] * u_seq[7, 4]);

    (* === Evaluate Final N=8 Quadratic Cost J & Gradient Norm === *)
    rMPC_CostTotal := 0.0;
    rMPC_GradNorm := 0.0;
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[0, 1] - x_ref_hor[0, 1]) * (x_horizon[0, 1] - x_ref_hor[0, 1])) + (Q_mpc[2, 2] * (x_horizon[0, 2] - x_ref_hor[0, 2]) * (x_horizon[0, 2] - x_ref_hor[0, 2])) + (Q_mpc[3, 3] * (x_horizon[0, 3] - x_ref_hor[0, 3]) * (x_horizon[0, 3] - x_ref_hor[0, 3])) + (Q_mpc[4, 4] * (x_horizon[0, 4] - x_ref_hor[0, 4]) * (x_horizon[0, 4] - x_ref_hor[0, 4])) + (Q_mpc[5, 5] * (x_horizon[0, 5] - x_ref_hor[0, 5]) * (x_horizon[0, 5] - x_ref_hor[0, 5])) + (Q_mpc[6, 6] * (x_horizon[0, 6] - x_ref_hor[0, 6]) * (x_horizon[0, 6] - x_ref_hor[0, 6])) + (Q_mpc[7, 7] * (x_horizon[0, 7] - x_ref_hor[0, 7]) * (x_horizon[0, 7] - x_ref_hor[0, 7])) + (Q_mpc[8, 8] * (x_horizon[0, 8] - x_ref_hor[0, 8]) * (x_horizon[0, 8] - x_ref_hor[0, 8])) + (R_mpc[1, 1] * (u_seq[0, 1] - u_ref_hor[0, 1]) * (u_seq[0, 1] - u_ref_hor[0, 1])) + (R_mpc[2, 2] * (u_seq[0, 2] - u_ref_hor[0, 2]) * (u_seq[0, 2] - u_ref_hor[0, 2])) + (R_mpc[3, 3] * (u_seq[0, 3] - u_ref_hor[0, 3]) * (u_seq[0, 3] - u_ref_hor[0, 3])) + (R_mpc[4, 4] * (u_seq[0, 4] - u_ref_hor[0, 4]) * (u_seq[0, 4] - u_ref_hor[0, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[0, 1] * grad_u[0, 1]) + (grad_u[0, 2] * grad_u[0, 2]) + (grad_u[0, 3] * grad_u[0, 3]) + (grad_u[0, 4] * grad_u[0, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[1, 1] - x_ref_hor[1, 1]) * (x_horizon[1, 1] - x_ref_hor[1, 1])) + (Q_mpc[2, 2] * (x_horizon[1, 2] - x_ref_hor[1, 2]) * (x_horizon[1, 2] - x_ref_hor[1, 2])) + (Q_mpc[3, 3] * (x_horizon[1, 3] - x_ref_hor[1, 3]) * (x_horizon[1, 3] - x_ref_hor[1, 3])) + (Q_mpc[4, 4] * (x_horizon[1, 4] - x_ref_hor[1, 4]) * (x_horizon[1, 4] - x_ref_hor[1, 4])) + (Q_mpc[5, 5] * (x_horizon[1, 5] - x_ref_hor[1, 5]) * (x_horizon[1, 5] - x_ref_hor[1, 5])) + (Q_mpc[6, 6] * (x_horizon[1, 6] - x_ref_hor[1, 6]) * (x_horizon[1, 6] - x_ref_hor[1, 6])) + (Q_mpc[7, 7] * (x_horizon[1, 7] - x_ref_hor[1, 7]) * (x_horizon[1, 7] - x_ref_hor[1, 7])) + (Q_mpc[8, 8] * (x_horizon[1, 8] - x_ref_hor[1, 8]) * (x_horizon[1, 8] - x_ref_hor[1, 8])) + (R_mpc[1, 1] * (u_seq[1, 1] - u_ref_hor[1, 1]) * (u_seq[1, 1] - u_ref_hor[1, 1])) + (R_mpc[2, 2] * (u_seq[1, 2] - u_ref_hor[1, 2]) * (u_seq[1, 2] - u_ref_hor[1, 2])) + (R_mpc[3, 3] * (u_seq[1, 3] - u_ref_hor[1, 3]) * (u_seq[1, 3] - u_ref_hor[1, 3])) + (R_mpc[4, 4] * (u_seq[1, 4] - u_ref_hor[1, 4]) * (u_seq[1, 4] - u_ref_hor[1, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[1, 1] * grad_u[1, 1]) + (grad_u[1, 2] * grad_u[1, 2]) + (grad_u[1, 3] * grad_u[1, 3]) + (grad_u[1, 4] * grad_u[1, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[2, 1] - x_ref_hor[2, 1]) * (x_horizon[2, 1] - x_ref_hor[2, 1])) + (Q_mpc[2, 2] * (x_horizon[2, 2] - x_ref_hor[2, 2]) * (x_horizon[2, 2] - x_ref_hor[2, 2])) + (Q_mpc[3, 3] * (x_horizon[2, 3] - x_ref_hor[2, 3]) * (x_horizon[2, 3] - x_ref_hor[2, 3])) + (Q_mpc[4, 4] * (x_horizon[2, 4] - x_ref_hor[2, 4]) * (x_horizon[2, 4] - x_ref_hor[2, 4])) + (Q_mpc[5, 5] * (x_horizon[2, 5] - x_ref_hor[2, 5]) * (x_horizon[2, 5] - x_ref_hor[2, 5])) + (Q_mpc[6, 6] * (x_horizon[2, 6] - x_ref_hor[2, 6]) * (x_horizon[2, 6] - x_ref_hor[2, 6])) + (Q_mpc[7, 7] * (x_horizon[2, 7] - x_ref_hor[2, 7]) * (x_horizon[2, 7] - x_ref_hor[2, 7])) + (Q_mpc[8, 8] * (x_horizon[2, 8] - x_ref_hor[2, 8]) * (x_horizon[2, 8] - x_ref_hor[2, 8])) + (R_mpc[1, 1] * (u_seq[2, 1] - u_ref_hor[2, 1]) * (u_seq[2, 1] - u_ref_hor[2, 1])) + (R_mpc[2, 2] * (u_seq[2, 2] - u_ref_hor[2, 2]) * (u_seq[2, 2] - u_ref_hor[2, 2])) + (R_mpc[3, 3] * (u_seq[2, 3] - u_ref_hor[2, 3]) * (u_seq[2, 3] - u_ref_hor[2, 3])) + (R_mpc[4, 4] * (u_seq[2, 4] - u_ref_hor[2, 4]) * (u_seq[2, 4] - u_ref_hor[2, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[2, 1] * grad_u[2, 1]) + (grad_u[2, 2] * grad_u[2, 2]) + (grad_u[2, 3] * grad_u[2, 3]) + (grad_u[2, 4] * grad_u[2, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[3, 1] - x_ref_hor[3, 1]) * (x_horizon[3, 1] - x_ref_hor[3, 1])) + (Q_mpc[2, 2] * (x_horizon[3, 2] - x_ref_hor[3, 2]) * (x_horizon[3, 2] - x_ref_hor[3, 2])) + (Q_mpc[3, 3] * (x_horizon[3, 3] - x_ref_hor[3, 3]) * (x_horizon[3, 3] - x_ref_hor[3, 3])) + (Q_mpc[4, 4] * (x_horizon[3, 4] - x_ref_hor[3, 4]) * (x_horizon[3, 4] - x_ref_hor[3, 4])) + (Q_mpc[5, 5] * (x_horizon[3, 5] - x_ref_hor[3, 5]) * (x_horizon[3, 5] - x_ref_hor[3, 5])) + (Q_mpc[6, 6] * (x_horizon[3, 6] - x_ref_hor[3, 6]) * (x_horizon[3, 6] - x_ref_hor[3, 6])) + (Q_mpc[7, 7] * (x_horizon[3, 7] - x_ref_hor[3, 7]) * (x_horizon[3, 7] - x_ref_hor[3, 7])) + (Q_mpc[8, 8] * (x_horizon[3, 8] - x_ref_hor[3, 8]) * (x_horizon[3, 8] - x_ref_hor[3, 8])) + (R_mpc[1, 1] * (u_seq[3, 1] - u_ref_hor[3, 1]) * (u_seq[3, 1] - u_ref_hor[3, 1])) + (R_mpc[2, 2] * (u_seq[3, 2] - u_ref_hor[3, 2]) * (u_seq[3, 2] - u_ref_hor[3, 2])) + (R_mpc[3, 3] * (u_seq[3, 3] - u_ref_hor[3, 3]) * (u_seq[3, 3] - u_ref_hor[3, 3])) + (R_mpc[4, 4] * (u_seq[3, 4] - u_ref_hor[3, 4]) * (u_seq[3, 4] - u_ref_hor[3, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[3, 1] * grad_u[3, 1]) + (grad_u[3, 2] * grad_u[3, 2]) + (grad_u[3, 3] * grad_u[3, 3]) + (grad_u[3, 4] * grad_u[3, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[4, 1] - x_ref_hor[4, 1]) * (x_horizon[4, 1] - x_ref_hor[4, 1])) + (Q_mpc[2, 2] * (x_horizon[4, 2] - x_ref_hor[4, 2]) * (x_horizon[4, 2] - x_ref_hor[4, 2])) + (Q_mpc[3, 3] * (x_horizon[4, 3] - x_ref_hor[4, 3]) * (x_horizon[4, 3] - x_ref_hor[4, 3])) + (Q_mpc[4, 4] * (x_horizon[4, 4] - x_ref_hor[4, 4]) * (x_horizon[4, 4] - x_ref_hor[4, 4])) + (Q_mpc[5, 5] * (x_horizon[4, 5] - x_ref_hor[4, 5]) * (x_horizon[4, 5] - x_ref_hor[4, 5])) + (Q_mpc[6, 6] * (x_horizon[4, 6] - x_ref_hor[4, 6]) * (x_horizon[4, 6] - x_ref_hor[4, 6])) + (Q_mpc[7, 7] * (x_horizon[4, 7] - x_ref_hor[4, 7]) * (x_horizon[4, 7] - x_ref_hor[4, 7])) + (Q_mpc[8, 8] * (x_horizon[4, 8] - x_ref_hor[4, 8]) * (x_horizon[4, 8] - x_ref_hor[4, 8])) + (R_mpc[1, 1] * (u_seq[4, 1] - u_ref_hor[4, 1]) * (u_seq[4, 1] - u_ref_hor[4, 1])) + (R_mpc[2, 2] * (u_seq[4, 2] - u_ref_hor[4, 2]) * (u_seq[4, 2] - u_ref_hor[4, 2])) + (R_mpc[3, 3] * (u_seq[4, 3] - u_ref_hor[4, 3]) * (u_seq[4, 3] - u_ref_hor[4, 3])) + (R_mpc[4, 4] * (u_seq[4, 4] - u_ref_hor[4, 4]) * (u_seq[4, 4] - u_ref_hor[4, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[4, 1] * grad_u[4, 1]) + (grad_u[4, 2] * grad_u[4, 2]) + (grad_u[4, 3] * grad_u[4, 3]) + (grad_u[4, 4] * grad_u[4, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[5, 1] - x_ref_hor[5, 1]) * (x_horizon[5, 1] - x_ref_hor[5, 1])) + (Q_mpc[2, 2] * (x_horizon[5, 2] - x_ref_hor[5, 2]) * (x_horizon[5, 2] - x_ref_hor[5, 2])) + (Q_mpc[3, 3] * (x_horizon[5, 3] - x_ref_hor[5, 3]) * (x_horizon[5, 3] - x_ref_hor[5, 3])) + (Q_mpc[4, 4] * (x_horizon[5, 4] - x_ref_hor[5, 4]) * (x_horizon[5, 4] - x_ref_hor[5, 4])) + (Q_mpc[5, 5] * (x_horizon[5, 5] - x_ref_hor[5, 5]) * (x_horizon[5, 5] - x_ref_hor[5, 5])) + (Q_mpc[6, 6] * (x_horizon[5, 6] - x_ref_hor[5, 6]) * (x_horizon[5, 6] - x_ref_hor[5, 6])) + (Q_mpc[7, 7] * (x_horizon[5, 7] - x_ref_hor[5, 7]) * (x_horizon[5, 7] - x_ref_hor[5, 7])) + (Q_mpc[8, 8] * (x_horizon[5, 8] - x_ref_hor[5, 8]) * (x_horizon[5, 8] - x_ref_hor[5, 8])) + (R_mpc[1, 1] * (u_seq[5, 1] - u_ref_hor[5, 1]) * (u_seq[5, 1] - u_ref_hor[5, 1])) + (R_mpc[2, 2] * (u_seq[5, 2] - u_ref_hor[5, 2]) * (u_seq[5, 2] - u_ref_hor[5, 2])) + (R_mpc[3, 3] * (u_seq[5, 3] - u_ref_hor[5, 3]) * (u_seq[5, 3] - u_ref_hor[5, 3])) + (R_mpc[4, 4] * (u_seq[5, 4] - u_ref_hor[5, 4]) * (u_seq[5, 4] - u_ref_hor[5, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[5, 1] * grad_u[5, 1]) + (grad_u[5, 2] * grad_u[5, 2]) + (grad_u[5, 3] * grad_u[5, 3]) + (grad_u[5, 4] * grad_u[5, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[6, 1] - x_ref_hor[6, 1]) * (x_horizon[6, 1] - x_ref_hor[6, 1])) + (Q_mpc[2, 2] * (x_horizon[6, 2] - x_ref_hor[6, 2]) * (x_horizon[6, 2] - x_ref_hor[6, 2])) + (Q_mpc[3, 3] * (x_horizon[6, 3] - x_ref_hor[6, 3]) * (x_horizon[6, 3] - x_ref_hor[6, 3])) + (Q_mpc[4, 4] * (x_horizon[6, 4] - x_ref_hor[6, 4]) * (x_horizon[6, 4] - x_ref_hor[6, 4])) + (Q_mpc[5, 5] * (x_horizon[6, 5] - x_ref_hor[6, 5]) * (x_horizon[6, 5] - x_ref_hor[6, 5])) + (Q_mpc[6, 6] * (x_horizon[6, 6] - x_ref_hor[6, 6]) * (x_horizon[6, 6] - x_ref_hor[6, 6])) + (Q_mpc[7, 7] * (x_horizon[6, 7] - x_ref_hor[6, 7]) * (x_horizon[6, 7] - x_ref_hor[6, 7])) + (Q_mpc[8, 8] * (x_horizon[6, 8] - x_ref_hor[6, 8]) * (x_horizon[6, 8] - x_ref_hor[6, 8])) + (R_mpc[1, 1] * (u_seq[6, 1] - u_ref_hor[6, 1]) * (u_seq[6, 1] - u_ref_hor[6, 1])) + (R_mpc[2, 2] * (u_seq[6, 2] - u_ref_hor[6, 2]) * (u_seq[6, 2] - u_ref_hor[6, 2])) + (R_mpc[3, 3] * (u_seq[6, 3] - u_ref_hor[6, 3]) * (u_seq[6, 3] - u_ref_hor[6, 3])) + (R_mpc[4, 4] * (u_seq[6, 4] - u_ref_hor[6, 4]) * (u_seq[6, 4] - u_ref_hor[6, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[6, 1] * grad_u[6, 1]) + (grad_u[6, 2] * grad_u[6, 2]) + (grad_u[6, 3] * grad_u[6, 3]) + (grad_u[6, 4] * grad_u[6, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (Q_mpc[1, 1] * (x_horizon[7, 1] - x_ref_hor[7, 1]) * (x_horizon[7, 1] - x_ref_hor[7, 1])) + (Q_mpc[2, 2] * (x_horizon[7, 2] - x_ref_hor[7, 2]) * (x_horizon[7, 2] - x_ref_hor[7, 2])) + (Q_mpc[3, 3] * (x_horizon[7, 3] - x_ref_hor[7, 3]) * (x_horizon[7, 3] - x_ref_hor[7, 3])) + (Q_mpc[4, 4] * (x_horizon[7, 4] - x_ref_hor[7, 4]) * (x_horizon[7, 4] - x_ref_hor[7, 4])) + (Q_mpc[5, 5] * (x_horizon[7, 5] - x_ref_hor[7, 5]) * (x_horizon[7, 5] - x_ref_hor[7, 5])) + (Q_mpc[6, 6] * (x_horizon[7, 6] - x_ref_hor[7, 6]) * (x_horizon[7, 6] - x_ref_hor[7, 6])) + (Q_mpc[7, 7] * (x_horizon[7, 7] - x_ref_hor[7, 7]) * (x_horizon[7, 7] - x_ref_hor[7, 7])) + (Q_mpc[8, 8] * (x_horizon[7, 8] - x_ref_hor[7, 8]) * (x_horizon[7, 8] - x_ref_hor[7, 8])) + (R_mpc[1, 1] * (u_seq[7, 1] - u_ref_hor[7, 1]) * (u_seq[7, 1] - u_ref_hor[7, 1])) + (R_mpc[2, 2] * (u_seq[7, 2] - u_ref_hor[7, 2]) * (u_seq[7, 2] - u_ref_hor[7, 2])) + (R_mpc[3, 3] * (u_seq[7, 3] - u_ref_hor[7, 3]) * (u_seq[7, 3] - u_ref_hor[7, 3])) + (R_mpc[4, 4] * (u_seq[7, 4] - u_ref_hor[7, 4]) * (u_seq[7, 4] - u_ref_hor[7, 4]));
    rMPC_GradNorm := rMPC_GradNorm + (grad_u[7, 1] * grad_u[7, 1]) + (grad_u[7, 2] * grad_u[7, 2]) + (grad_u[7, 3] * grad_u[7, 3]) + (grad_u[7, 4] * grad_u[7, 4]);
    rMPC_CostTotal := rMPC_CostTotal + (P_term[1, 1] * (x_horizon[8, 1] - x_ref_hor[8, 1]) * (x_horizon[8, 1] - x_ref_hor[8, 1])) + (P_term[2, 2] * (x_horizon[8, 2] - x_ref_hor[8, 2]) * (x_horizon[8, 2] - x_ref_hor[8, 2])) + (P_term[3, 3] * (x_horizon[8, 3] - x_ref_hor[8, 3]) * (x_horizon[8, 3] - x_ref_hor[8, 3])) + (P_term[4, 4] * (x_horizon[8, 4] - x_ref_hor[8, 4]) * (x_horizon[8, 4] - x_ref_hor[8, 4])) + (P_term[5, 5] * (x_horizon[8, 5] - x_ref_hor[8, 5]) * (x_horizon[8, 5] - x_ref_hor[8, 5])) + (P_term[6, 6] * (x_horizon[8, 6] - x_ref_hor[8, 6]) * (x_horizon[8, 6] - x_ref_hor[8, 6])) + (P_term[7, 7] * (x_horizon[8, 7] - x_ref_hor[8, 7]) * (x_horizon[8, 7] - x_ref_hor[8, 7])) + (P_term[8, 8] * (x_horizon[8, 8] - x_ref_hor[8, 8]) * (x_horizon[8, 8] - x_ref_hor[8, 8]));
    rMPC_GradNorm := SQRT(MAX(0.0, rMPC_GradNorm));

    (* === Apply Slew-Rate Clamping to First Optimal Move u_seq[0, 1..4] === *)
    u_prev[1] := u_curr[1];
    rTempA := LIMIT(-du_slew_lim[1], u_seq[0, 1] - u_prev[1], du_slew_lim[1]);
    u_curr[1] := LIMIT(u_min_lim[1], u_prev[1] + rTempA, u_max_lim[1]);
    u_prev[2] := u_curr[2];
    rTempA := LIMIT(-du_slew_lim[2], u_seq[0, 2] - u_prev[2], du_slew_lim[2]);
    u_curr[2] := LIMIT(u_min_lim[2], u_prev[2] + rTempA, u_max_lim[2]);
    u_prev[3] := u_curr[3];
    rTempA := LIMIT(-du_slew_lim[3], u_seq[0, 3] - u_prev[3], du_slew_lim[3]);
    u_curr[3] := LIMIT(u_min_lim[3], u_prev[3] + rTempA, u_max_lim[3]);
    u_prev[4] := u_curr[4];
    rTempA := LIMIT(-du_slew_lim[4], u_seq[0, 4] - u_prev[4], du_slew_lim[4]);
    u_curr[4] := LIMIT(u_min_lim[4], u_prev[4] + rTempA, u_max_lim[4]);
ELSE
    (* Bumpless Fallback PID / Safe Shutdown Holding *)
    u_prev[1] := u_curr[1];
    u_prev[2] := u_curr[2];
    u_prev[3] := u_curr[3];
    u_prev[4] := u_curr[4];
    IF (ePackMLState = 6) OR (ePackMLState = 5) THEN
        u_curr[1] := LIMIT(u_min_lim[1], 14.0 * ((rRampSpeedTarget_rpm * 0.104719755) - x_state[1]), u_max_lim[1]);
        u_curr[2] := 0.0;
        u_curr[3] := LIMIT(0.0, 45.0 * (rSpUnderCoverPressure_bar - rTMR_GasPress_Voted) + 38.0, 100.0);
        u_curr[4] := LIMIT(-1.5, 0.002 * (rSpLifterPreload_N - rTMR_LiftFrc_Voted), 1.5);
    ELSE
        u_curr[1] := 0.0;
        u_curr[2] := 0.0;
        u_curr[3] := 0.0;
        u_curr[4] := 0.0;
    END_IF;
    u_seq[0, 1] := u_curr[1];
    u_seq[0, 2] := u_curr[2];
    u_seq[0, 3] := u_curr[3];
    u_seq[0, 4] := u_curr[4];
    u_seq[1, 1] := u_curr[1];
    u_seq[1, 2] := u_curr[2];
    u_seq[1, 3] := u_curr[3];
    u_seq[1, 4] := u_curr[4];
    u_seq[2, 1] := u_curr[1];
    u_seq[2, 2] := u_curr[2];
    u_seq[2, 3] := u_curr[3];
    u_seq[2, 4] := u_curr[4];
    u_seq[3, 1] := u_curr[1];
    u_seq[3, 2] := u_curr[2];
    u_seq[3, 3] := u_curr[3];
    u_seq[3, 4] := u_curr[4];
    u_seq[4, 1] := u_curr[1];
    u_seq[4, 2] := u_curr[2];
    u_seq[4, 3] := u_curr[3];
    u_seq[4, 4] := u_curr[4];
    u_seq[5, 1] := u_curr[1];
    u_seq[5, 2] := u_curr[2];
    u_seq[5, 3] := u_curr[3];
    u_seq[5, 4] := u_curr[4];
    u_seq[6, 1] := u_curr[1];
    u_seq[6, 2] := u_curr[2];
    u_seq[6, 3] := u_curr[3];
    u_seq[6, 4] := u_curr[4];
    u_seq[7, 1] := u_curr[1];
    u_seq[7, 2] := u_curr[2];
    u_seq[7, 3] := u_curr[3];
    u_seq[7, 4] := u_curr[4];
END_IF;

(* --- 3.4 Map Optimal Control Vector u_curr[1..4] & Per-Head Micro-Trim Actuators --- *)
rOutTurretTorqueFF_Nm    := u_curr[1];
rOutOp1RollRadialTrim_um := u_curr[2] * 0.65;
rOutOp2RollRadialTrim_um := u_curr[2];
rOutCO2ValveCmd_pct      := u_curr[3];
rOutSteamVacValveCmd_pct := LIMIT(0.0, (rSpSteamVacTemp_degC - rSteamSupplyTemp_degC) * 1.5 + (u_curr[3] * 0.72), 100.0);
rOutLifterAirReg_bar     := LIMIT(0.5, 4.2 + u_curr[4], 6.0);
rOutFillerSyncTrim_deg   := LIMIT(-5.0, -0.35 * x_state[2], 5.0);

rOutH01_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH01_IntegTrim_um + rH01_ThermalDrift_um, 60.0);
rOutH02_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH02_IntegTrim_um + rH02_ThermalDrift_um, 60.0);
rOutH03_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH03_IntegTrim_um + rH03_ThermalDrift_um, 60.0);
rOutH04_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH04_IntegTrim_um + rH04_ThermalDrift_um, 60.0);
rOutH05_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH05_IntegTrim_um + rH05_ThermalDrift_um, 60.0);
rOutH06_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH06_IntegTrim_um + rH06_ThermalDrift_um, 60.0);
rOutH07_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH07_IntegTrim_um + rH07_ThermalDrift_um, 60.0);
rOutH08_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH08_IntegTrim_um + rH08_ThermalDrift_um, 60.0);
rOutH09_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH09_IntegTrim_um + rH09_ThermalDrift_um, 60.0);
rOutH10_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH10_IntegTrim_um + rH10_ThermalDrift_um, 60.0);
rOutH11_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH11_IntegTrim_um + rH11_ThermalDrift_um, 60.0);
rOutH12_MicroTrim_um := LIMIT(-60.0, u_curr[2] - rH12_IntegTrim_um + rH12_ThermalDrift_um, 60.0);

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(* ============================================================================ *)
(* State Encoding: 1=Clearing, 2=Stopped, 3=Resetting, 4=Idle, 5=Starting,      *)
(* 6=Execute, 7=Completing, 8=Complete, 9=Holding, 10=Held, 11=Unholding,       *)
(* 12=Suspending, 13=Suspended, 14=Unsuspending, 15=Stopping, 16=Aborting,      *)
(* 17=Aborted                                                                   *)
(* ============================================================================ *)

(* --- 4.1 Mode Arbitration (Only changeable in STOPPED, IDLE, or ABORTED) --- *)
IF (ePackMLState = 2) OR (ePackMLState = 4) OR (ePackMLState = 17) THEN
    IF (iCmdUnitMode >= 1) AND (iCmdUnitMode <= 5) THEN
        ePackMLMode := iCmdUnitMode;
    END_IF;
END_IF;
iOutPackMLMode := ePackMLMode;

(* --- 4.2 Pre-Start Mechanical, Utility & Safety Permissives --- *)
bPermissiveStartOK := bOutSIF_STO_Healthy AND (NOT bSIF_SafetyFault) AND
                      (NOT bAnyCriticalHHLLAlarm) AND (rHydClampPress_bar >= 95.0) AND
                      (rPlantAirPress_bar >= 5.0) AND (rCO2SupplyPress_bar >= 4.0) AND
                      (rServoDCBusVolt_V >= 540.0) AND (rSpindleCoolantFlow_m3h >= 2.2) AND
                      (NOT bTMR_TurretSpd_AllLost) AND (NOT bTMR_ChuckAx_AllLost);

(* Electronic cam phase lock check against upstream rotary can filler *)
IF ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) > 1.5 THEN
    bFillerCamSyncError := TRUE;
    rSyncLockTimer_ms := 0.0;
ELSE
    bFillerCamSyncError := FALSE;
    IF rTMR_TurretSpd_Voted > 10.0 THEN
        rSyncLockTimer_ms := MIN(5000.0, rSyncLockTimer_ms + rScanTime_ms);
    ELSE
        rSyncLockTimer_ms := 0.0;
    END_IF;
END_IF;
bOutFillerCamLocked := (rSyncLockTimer_ms >= 500.0) AND bFillerSyncReady;

(* --- 4.3 State Entry Dwell Timer Update --- *)
IF ePackMLState <> ePackMLPrevState THEN
    rStateDwellTimer_ms := 0.0;
    ePackMLPrevState := ePackMLState;
ELSE
    rStateDwellTimer_ms := rStateDwellTimer_ms + rScanTime_ms;
END_IF;

(* --- 4.4 High-Priority Global Safety & Critical Trip Override -> ABORTING --- *)
IF (bCmdAbort OR (NOT bOutSIF_STO_Healthy) OR bSIF_SafetyFault OR bAnyCriticalHHLLAlarm) AND
   (ePackMLState <> 16) AND (ePackMLState <> 17) AND (ePackMLState <> 1) THEN
    ePackMLState := 16; (* Immediate transition to ABORTING *)
END_IF;

(* --- 4.5 Global Stop Request (from active/hold/suspend states) -> STOPPING --- *)
IF bCmdStop AND (ePackMLState <> 2) AND (ePackMLState <> 15) AND (ePackMLState <> 16) AND (ePackMLState <> 17) AND (ePackMLState <> 1) THEN
    ePackMLState := 15; (* Controlled transition to STOPPING *)
END_IF;

(* --- 4.6 17-State PackML Finite State Machine Execution --- *)
CASE ePackMLState OF
    1: (* STATE 1: CLEARING - Clear safety faults, reset timers & verify STO recovery *)
        rRampSpeedTarget_rpm := 0.0;
        bOutLidDropSolenoidEn := FALSE;
        bOutInfeedCanGateOpen := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        rPurgeTimer_ms := 0.0;
        rTailOutTimer_ms := 0.0;
        IF (NOT bSIF_SafetyFault) AND bOutSIF_STO_Healthy AND (NOT bAnyCriticalHHLLAlarm) AND (rStateDwellTimer_ms >= 500.0) THEN
            ePackMLState := 2; (* Transition to STOPPED *)
        END_IF;

    2: (* STATE 2: STOPPED - Turret stationary, actuators de-energized, awaiting Reset *)
        rRampSpeedTarget_rpm := 0.0;
        bOutLidDropSolenoidEn := FALSE;
        bOutInfeedCanGateOpen := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        rOutTurretSpeedCmd_rpm := 0.0;
        IF bCmdReset AND bPermissiveStartOK THEN
            ePackMLState := 3; (* Transition to RESETTING *)
        END_IF;

    3: (* STATE 3: RESETTING - Homing servo cam, checking 12 heads & pressurizing hydraulics *)
        rRampSpeedTarget_rpm := 0.0;
        bOutLidDropSolenoidEn := FALSE;
        bOutInfeedCanGateOpen := FALSE;
        rPurgeTimer_ms := 0.0;
        iCIPSubStep := 0;
        IF (NOT bPermissiveStartOK) THEN
            ePackMLState := 15; (* Abort reset to STOPPING if permissive lost *)
        ELSIF (rStateDwellTimer_ms >= 1200.0) AND (rHydClampPress_bar >= 105.0) THEN
            ePackMLState := 4; (* Transition to IDLE *)
        END_IF;

    4: (* STATE 4: IDLE - Ready for Production, Maintenance SLS Jog, or CIP/SIP Wash *)
        rRampSpeedTarget_rpm := 0.0;
        bOutLidDropSolenoidEn := FALSE;
        bOutInfeedCanGateOpen := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        IF (ePackMLMode = 1) AND bCmdStart AND bPermissiveStartOK THEN
            ePackMLState := 5; (* Production Starting *)
        ELSIF (ePackMLMode = 2) AND bCmdManualJog AND bOutSIF_SLS_Permitted THEN
            ePackMLState := 5; (* Maintenance SLS Jog Starting *)
        ELSIF (ePackMLMode = 4) AND bCmdCIPWashStart AND bPermissiveStartOK THEN
            ePackMLState := 5; (* CIP/SIP Washdown Starting *)
        ELSIF (ePackMLMode = 5) AND bCmdStart AND bPermissiveStartOK THEN
            ePackMLState := 5; (* Dry-Cycle Piezo Calibration Starting *)
        END_IF;

    5: (* STATE 5: STARTING - CO2/Steam-Vac pre-purge, electronic cam sync & speed ramp *)
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        IF ePackMLMode = 2 THEN
            (* Maintenance SLS Safe Limited Speed <= 5.0 rpm (60 cpm) *)
            rRampSpeedTarget_rpm := MIN(5.0, rRampSpeedTarget_rpm + (10.0 * rDeltaT_s));
            IF (rTMR_TurretSpd_Voted >= 4.5) OR (rStateDwellTimer_ms >= 1000.0) THEN
                ePackMLState := 6;
            END_IF;
        ELSIF ePackMLMode = 4 THEN
            (* CIP/SIP Mode: low-speed 18 rpm washdown rotation *)
            rRampSpeedTarget_rpm := MIN(18.0, rRampSpeedTarget_rpm + (15.0 * rDeltaT_s));
            bOutCIPSprayValvesOpen := TRUE;
            iCIPSubStep := 1;
            rCIPCycleTimer_ms := 0.0;
            IF ABS(rTMR_TurretSpd_Voted - 18.0) <= 1.5 THEN
                ePackMLState := 6;
            END_IF;
        ELSE
            (* Production / DryCal: Pre-purge under-cover CO2/N2/Steam-Vac chamber *)
            rPurgeTimer_ms := rPurgeTimer_ms + rScanTime_ms;
            rTempA := LIMIT(15.0, rSpLineSpeed_cpm / 12.0, 175.0);
            IF rPurgeTimer_ms >= 1500.0 THEN
                IF bFillerSyncReady THEN
                    rTempA := LIMIT(15.0, rFillerLineSpeed_cpm / 12.0, 175.0);
                END_IF;
                IF rRampSpeedTarget_rpm < rTempA THEN
                    rRampSpeedTarget_rpm := MIN(rTempA, rRampSpeedTarget_rpm + (rRampSpeedRate_rpm_s * rDeltaT_s));
                END_IF;
                IF (ABS(rTMR_TurretSpd_Voted - rTempA) <= 2.0) AND ((ePackMLMode = 5) OR bOutFillerCamLocked) THEN
                    ePackMLState := 6; (* Enter EXECUTE at synchronized target speed *)
                END_IF;
            END_IF;
        END_IF;

    6: (* STATE 6: EXECUTE - Full 2,000 cans/min synchronized rotary double-seaming *)
        IF ePackMLMode = 1 THEN
            (* Production Mode: match rotary filler line speed [cans/min] *)
            IF bFillerSyncReady THEN
                rTempA := LIMIT(25.0, rFillerLineSpeed_cpm / 12.0, 175.0);
            ELSE
                rTempA := LIMIT(25.0, rSpLineSpeed_cpm / 12.0, 175.0);
            END_IF;
            IF rRampSpeedTarget_rpm < rTempA THEN
                rRampSpeedTarget_rpm := MIN(rTempA, rRampSpeedTarget_rpm + (rRampSpeedRate_rpm_s * rDeltaT_s));
            ELSIF rRampSpeedTarget_rpm > rTempA THEN
                rRampSpeedTarget_rpm := MAX(rTempA, rRampSpeedTarget_rpm - (rRampSpeedRate_rpm_s * rDeltaT_s));
            END_IF;
            bOutInfeedCanGateOpen := bInfeedCanPresent AND bLidStackReady AND bDownstreamConveyorReady;
            bOutLidDropSolenoidEn := bInfeedCanPresent AND bLidStackReady;
            bOutCIPSprayValvesOpen := FALSE;
            IF bCmdHold THEN
                ePackMLState := 9; (* HOLDING *)
            ELSIF bCmdSuspend OR (NOT bDownstreamConveyorReady) OR (NOT bLidStackReady) THEN
                ePackMLState := 12; (* SUSPENDING *)
            ELSIF bCmdComplete THEN
                rTailOutTimer_ms := 0.0;
                ePackMLState := 7; (* COMPLETING *)
            END_IF;
        ELSIF ePackMLMode = 2 THEN
            (* Maintenance SLS Jog *)
            bOutInfeedCanGateOpen := FALSE;
            bOutLidDropSolenoidEn := FALSE;
            IF (NOT bCmdManualJog) OR (NOT bOutSIF_SLS_Permitted) THEN
                ePackMLState := 15; (* STOPPING *)
            END_IF;
        ELSIF ePackMLMode = 4 THEN
            (* CIP/SIP Multi-Stage Caustic Sanitation Loop *)
            bOutInfeedCanGateOpen := FALSE;
            bOutLidDropSolenoidEn := FALSE;
            bOutCIPSprayValvesOpen := TRUE;
            rCIPCycleTimer_ms := rCIPCycleTimer_ms + rScanTime_ms;
            IF rCIPCycleTimer_ms < 60000.0 THEN
                iCIPSubStep := 1; (* Pre-rinse 45 deg C *)
            ELSIF rCIPCycleTimer_ms < 240000.0 THEN
                iCIPSubStep := 2; (* Hot Caustic 2.0% NaOH at 78 deg C *)
            ELSIF rCIPCycleTimer_ms < 360000.0 THEN
                iCIPSubStep := 3; (* Acid Neutralization Rinse *)
            ELSIF rCIPCycleTimer_ms < 450000.0 THEN
                iCIPSubStep := 4; (* Culinary Sterile Final Rinse *)
            ELSE
                iCIPSubStep := 5; (* Sterile Air Blow-Off *)
                bOutCIPSprayValvesOpen := FALSE;
                ePackMLState := 7; (* COMPLETING *)
            END_IF;
        ELSE
            (* Dry-Cycle Calibration Mode *)
            bOutInfeedCanGateOpen := FALSE;
            bOutLidDropSolenoidEn := FALSE;
            IF bCmdComplete THEN
                ePackMLState := 7;
            END_IF;
        END_IF;

    7: (* STATE 7: COMPLETING - Close infeed gate & tail-out remaining 12 turret pockets *)
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        rTailOutTimer_ms := rTailOutTimer_ms + rScanTime_ms;
        IF rTailOutTimer_ms >= 2500.0 THEN
            rRampSpeedTarget_rpm := MAX(0.0, rRampSpeedTarget_rpm - (60.0 * rDeltaT_s));
            IF rTMR_TurretSpd_Voted <= 1.5 THEN
                rRampSpeedTarget_rpm := 0.0;
                ePackMLState := 8; (* COMPLETE *)
            END_IF;
        END_IF;

    8: (* STATE 8: COMPLETE - Batch tail-out finished, awaiting Reset *)
        rRampSpeedTarget_rpm := 0.0;
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        IF bCmdReset THEN
            ePackMLState := 3; (* RESETTING *)
        END_IF;

    9: (* STATE 9: HOLDING - Controlled deceleration while maintaining seam completion *)
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        rRampSpeedTarget_rpm := MAX(0.0, rRampSpeedTarget_rpm - (55.0 * rDeltaT_s));
        IF rTMR_TurretSpd_Voted <= 1.5 THEN
            rRampSpeedTarget_rpm := 0.0;
            ePackMLState := 10; (* HELD *)
        END_IF;

    10: (* STATE 10: HELD - Turret paused under operator hold, utilities active *)
        rRampSpeedTarget_rpm := 0.0;
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        IF bCmdUnhold AND bPermissiveStartOK THEN
            ePackMLState := 11; (* UNHOLDING *)
        END_IF;

    11: (* STATE 11: UNHOLDING - Re-establish CO2 blanket & ramp back to line sync *)
        rTempA := LIMIT(25.0, rSpLineSpeed_cpm / 12.0, 175.0);
        rRampSpeedTarget_rpm := MIN(rTempA, rRampSpeedTarget_rpm + (rRampSpeedRate_rpm_s * rDeltaT_s));
        IF (ABS(rTMR_TurretSpd_Voted - rTempA) <= 2.5) AND bOutFillerCamLocked THEN
            ePackMLState := 6; (* EXECUTE *)
        END_IF;

    12: (* STATE 12: SUSPENDING - Downstream conveyor backup or lid starvation slow-down *)
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        rRampSpeedTarget_rpm := MAX(0.0, rRampSpeedTarget_rpm - (65.0 * rDeltaT_s));
        IF rTMR_TurretSpd_Voted <= 1.5 THEN
            rRampSpeedTarget_rpm := 0.0;
            ePackMLState := 13; (* SUSPENDED *)
        END_IF;

    13: (* STATE 13: SUSPENDED - Idle standby waiting for downstream/lid recovery *)
        rRampSpeedTarget_rpm := 0.0;
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        IF bCmdUnsuspend OR (bDownstreamConveyorReady AND bLidStackReady AND (NOT bCmdSuspend)) THEN
            IF bPermissiveStartOK THEN
                ePackMLState := 14; (* UNSUSPENDING *)
            END_IF;
        END_IF;

    14: (* STATE 14: UNSUSPENDING - Ramp up and re-lock electronic cam to filler *)
        rTempA := LIMIT(25.0, rFillerLineSpeed_cpm / 12.0, 175.0);
        rRampSpeedTarget_rpm := MIN(rTempA, rRampSpeedTarget_rpm + (rRampSpeedRate_rpm_s * rDeltaT_s));
        IF (ABS(rTMR_TurretSpd_Voted - rTempA) <= 2.5) AND bOutFillerCamLocked THEN
            ePackMLState := 6; (* EXECUTE *)
        END_IF;

    15: (* STATE 15: STOPPING - Controlled normal deceleration to standstill *)
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        rRampSpeedTarget_rpm := MAX(0.0, rRampSpeedTarget_rpm - (75.0 * rDeltaT_s));
        IF rTMR_TurretSpd_Voted <= 1.0 THEN
            rRampSpeedTarget_rpm := 0.0;
            ePackMLState := 2; (* STOPPED *)
        END_IF;

    16: (* STATE 16: ABORTING - Emergency / Cat 4 SS1 rapid deceleration & isolate *)
        rRampSpeedTarget_rpm := 0.0;
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        rOutTurretSpeedCmd_rpm := 0.0;
        IF (rTMR_TurretSpd_Voted <= 1.5) OR (rStateDwellTimer_ms >= 2500.0) THEN
            ePackMLState := 17; (* ABORTED *)
        END_IF;

    17: (* STATE 17: ABORTED - Safe state latched, requires Clear command *)
        rRampSpeedTarget_rpm := 0.0;
        bOutInfeedCanGateOpen := FALSE;
        bOutLidDropSolenoidEn := FALSE;
        bOutCIPSprayValvesOpen := FALSE;
        rOutTurretSpeedCmd_rpm := 0.0;
        IF bCmdClear AND bOutSIF_STO_Healthy AND (NOT bSIF_SafetyFault) THEN
            ePackMLState := 1; (* CLEARING *)
        END_IF;
ELSE
    ePackMLState := 16; (* Failsafe catch-all -> ABORTING *)
END_CASE;

iOutPackMLState := ePackMLState;
IF (ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 7) OR (ePackMLState = 9) OR
   (ePackMLState = 11) OR (ePackMLState = 12) OR (ePackMLState = 14) OR (ePackMLState = 15) THEN
    rOutTurretSpeedCmd_rpm := rRampSpeedTarget_rpm;
ELSE
    rOutTurretSpeedCmd_rpm := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND & DEBOUNCE    *)
(* ============================================================================ *)
(* --- ISA-18.2 Alarm Channel: Rotary Turret Overspeed/Underspeed [rpm] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_TurretSpd_Shelved := TRUE;
ELSE
    bAlm_TurretSpd_Shelved := FALSE;
END_IF;

IF (NOT bAlm_TurretSpd_Shelved) THEN
    IF (rTMR_TurretSpd_Voted >= 190.0000) THEN
        rAlm_TurretSpd_DebHH_ms := rAlm_TurretSpd_DebHH_ms + rScanTime_ms;
        IF rAlm_TurretSpd_DebHH_ms >= 20.0 THEN
            bAlm_TurretSpd_HH := TRUE;
            bAlm_TurretSpd_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TurretSpd_Voted <= (190.0000 - 2.0000)) THEN
        rAlm_TurretSpd_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TurretSpd_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_TurretSpd_Voted >= 178.0000) THEN
        rAlm_TurretSpd_DebH_ms := rAlm_TurretSpd_DebH_ms + rScanTime_ms;
        IF rAlm_TurretSpd_DebH_ms >= 100.0 THEN
            bAlm_TurretSpd_H := TRUE;
            bAlm_TurretSpd_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TurretSpd_Voted <= (178.0000 - 2.0000)) THEN
        rAlm_TurretSpd_DebH_ms := 0.0;
        bAlm_TurretSpd_H := FALSE;
    END_IF;

    IF (rTMR_TurretSpd_Voted <= -1.0000) THEN
        rAlm_TurretSpd_DebL_ms := rAlm_TurretSpd_DebL_ms + rScanTime_ms;
        IF rAlm_TurretSpd_DebL_ms >= 100.0 THEN
            bAlm_TurretSpd_L := TRUE;
            bAlm_TurretSpd_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TurretSpd_Voted >= (-1.0000 + 2.0000)) THEN
        rAlm_TurretSpd_DebL_ms := 0.0;
        bAlm_TurretSpd_L := FALSE;
    END_IF;

    IF (rTMR_TurretSpd_Voted <= -5.0000) THEN
        rAlm_TurretSpd_DebLL_ms := rAlm_TurretSpd_DebLL_ms + rScanTime_ms;
        IF rAlm_TurretSpd_DebLL_ms >= 20.0 THEN
            bAlm_TurretSpd_LL := TRUE;
            bAlm_TurretSpd_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_TurretSpd_Voted >= (-5.0000 + 2.0000)) THEN
        rAlm_TurretSpd_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_TurretSpd_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_TurretSpd_HH := FALSE; bAlm_TurretSpd_H := FALSE;
    bAlm_TurretSpd_L := FALSE;  bAlm_TurretSpd_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_TurretSpd_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Filler-Seamer Electronic Cam Phase Error [deg] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_SyncErr_Shelved := TRUE;
ELSE
    bAlm_SyncErr_Shelved := FALSE;
END_IF;

IF (NOT bAlm_SyncErr_Shelved) THEN
    IF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) >= 4.5000) THEN
        rAlm_SyncErr_DebHH_ms := rAlm_SyncErr_DebHH_ms + rScanTime_ms;
        IF rAlm_SyncErr_DebHH_ms >= 15.0 THEN
            bAlm_SyncErr_HH := TRUE;
            bAlm_SyncErr_Ack := FALSE;
        END_IF;
    ELSIF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) <= (4.5000 - 0.2500)) THEN
        rAlm_SyncErr_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_SyncErr_HH := FALSE;
        END_IF;
    END_IF;

    IF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) >= 2.0000) THEN
        rAlm_SyncErr_DebH_ms := rAlm_SyncErr_DebH_ms + rScanTime_ms;
        IF rAlm_SyncErr_DebH_ms >= 60.0 THEN
            bAlm_SyncErr_H := TRUE;
            bAlm_SyncErr_Ack := FALSE;
        END_IF;
    ELSIF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) <= (2.0000 - 0.2500)) THEN
        rAlm_SyncErr_DebH_ms := 0.0;
        bAlm_SyncErr_H := FALSE;
    END_IF;

    IF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) <= -1.0000) THEN
        rAlm_SyncErr_DebL_ms := rAlm_SyncErr_DebL_ms + rScanTime_ms;
        IF rAlm_SyncErr_DebL_ms >= 60.0 THEN
            bAlm_SyncErr_L := TRUE;
            bAlm_SyncErr_Ack := FALSE;
        END_IF;
    ELSIF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) >= (-1.0000 + 0.2500)) THEN
        rAlm_SyncErr_DebL_ms := 0.0;
        bAlm_SyncErr_L := FALSE;
    END_IF;

    IF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) <= -5.0000) THEN
        rAlm_SyncErr_DebLL_ms := rAlm_SyncErr_DebLL_ms + rScanTime_ms;
        IF rAlm_SyncErr_DebLL_ms >= 15.0 THEN
            bAlm_SyncErr_LL := TRUE;
            bAlm_SyncErr_Ack := FALSE;
        END_IF;
    ELSIF (ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg) >= (-5.0000 + 0.2500)) THEN
        rAlm_SyncErr_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_SyncErr_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_SyncErr_HH := FALSE; bAlm_SyncErr_H := FALSE;
    bAlm_SyncErr_L := FALSE;  bAlm_SyncErr_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_SyncErr_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Chuck Axial Clamping Force [kN] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_ChuckAx_Shelved := TRUE;
ELSE
    bAlm_ChuckAx_Shelved := FALSE;
END_IF;

IF (NOT bAlm_ChuckAx_Shelved) THEN
    IF (rTMR_ChuckAx_Voted >= 3.2000) THEN
        rAlm_ChuckAx_DebHH_ms := rAlm_ChuckAx_DebHH_ms + rScanTime_ms;
        IF rAlm_ChuckAx_DebHH_ms >= 25.0 THEN
            bAlm_ChuckAx_HH := TRUE;
            bAlm_ChuckAx_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_ChuckAx_Voted <= (3.2000 - 0.0800)) THEN
        rAlm_ChuckAx_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_ChuckAx_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_ChuckAx_Voted >= 2.6000) THEN
        rAlm_ChuckAx_DebH_ms := rAlm_ChuckAx_DebH_ms + rScanTime_ms;
        IF rAlm_ChuckAx_DebH_ms >= 80.0 THEN
            bAlm_ChuckAx_H := TRUE;
            bAlm_ChuckAx_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_ChuckAx_Voted <= (2.6000 - 0.0800)) THEN
        rAlm_ChuckAx_DebH_ms := 0.0;
        bAlm_ChuckAx_H := FALSE;
    END_IF;

    IF (rTMR_ChuckAx_Voted <= 0.8000) THEN
        rAlm_ChuckAx_DebL_ms := rAlm_ChuckAx_DebL_ms + rScanTime_ms;
        IF rAlm_ChuckAx_DebL_ms >= 80.0 THEN
            bAlm_ChuckAx_L := TRUE;
            bAlm_ChuckAx_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_ChuckAx_Voted >= (0.8000 + 0.0800)) THEN
        rAlm_ChuckAx_DebL_ms := 0.0;
        bAlm_ChuckAx_L := FALSE;
    END_IF;

    IF (rTMR_ChuckAx_Voted <= 0.3500) THEN
        rAlm_ChuckAx_DebLL_ms := rAlm_ChuckAx_DebLL_ms + rScanTime_ms;
        IF rAlm_ChuckAx_DebLL_ms >= 25.0 THEN
            bAlm_ChuckAx_LL := TRUE;
            bAlm_ChuckAx_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_ChuckAx_Voted >= (0.3500 + 0.0800)) THEN
        rAlm_ChuckAx_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_ChuckAx_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_ChuckAx_HH := FALSE; bAlm_ChuckAx_H := FALSE;
    bAlm_ChuckAx_L := FALSE;  bAlm_ChuckAx_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_ChuckAx_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Under-Cover CO2/Steam-Vac Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_GasPress_Shelved := TRUE;
ELSE
    bAlm_GasPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_GasPress_Shelved) THEN
    IF (rTMR_GasPress_Voted >= 2.2000) THEN
        rAlm_GasPress_DebHH_ms := rAlm_GasPress_DebHH_ms + rScanTime_ms;
        IF rAlm_GasPress_DebHH_ms >= 100.0 THEN
            bAlm_GasPress_HH := TRUE;
            bAlm_GasPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_GasPress_Voted <= (2.2000 - 0.0400)) THEN
        rAlm_GasPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_GasPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_GasPress_Voted >= 1.5000) THEN
        rAlm_GasPress_DebH_ms := rAlm_GasPress_DebH_ms + rScanTime_ms;
        IF rAlm_GasPress_DebH_ms >= 250.0 THEN
            bAlm_GasPress_H := TRUE;
            bAlm_GasPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_GasPress_Voted <= (1.5000 - 0.0400)) THEN
        rAlm_GasPress_DebH_ms := 0.0;
        bAlm_GasPress_H := FALSE;
    END_IF;

    IF (rTMR_GasPress_Voted <= 0.2500) THEN
        rAlm_GasPress_DebL_ms := rAlm_GasPress_DebL_ms + rScanTime_ms;
        IF rAlm_GasPress_DebL_ms >= 250.0 THEN
            bAlm_GasPress_L := TRUE;
            bAlm_GasPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_GasPress_Voted >= (0.2500 + 0.0400)) THEN
        rAlm_GasPress_DebL_ms := 0.0;
        bAlm_GasPress_L := FALSE;
    END_IF;

    IF (rTMR_GasPress_Voted <= 0.1000) THEN
        rAlm_GasPress_DebLL_ms := rAlm_GasPress_DebLL_ms + rScanTime_ms;
        IF rAlm_GasPress_DebLL_ms >= 100.0 THEN
            bAlm_GasPress_LL := TRUE;
            bAlm_GasPress_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_GasPress_Voted >= (0.1000 + 0.0400)) THEN
        rAlm_GasPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_GasPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_GasPress_HH := FALSE; bAlm_GasPress_H := FALSE;
    bAlm_GasPress_L := FALSE;  bAlm_GasPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_GasPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Culinary Steam Header Temperature [degC] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_SteamTemp_Shelved := TRUE;
ELSE
    bAlm_SteamTemp_Shelved := FALSE;
END_IF;

IF (NOT bAlm_SteamTemp_Shelved) THEN
    IF (rSteamSupplyTemp_degC >= 155.0000) THEN
        rAlm_SteamTemp_DebHH_ms := rAlm_SteamTemp_DebHH_ms + rScanTime_ms;
        IF rAlm_SteamTemp_DebHH_ms >= 500.0 THEN
            bAlm_SteamTemp_HH := TRUE;
            bAlm_SteamTemp_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyTemp_degC <= (155.0000 - 2.0000)) THEN
        rAlm_SteamTemp_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_SteamTemp_HH := FALSE;
        END_IF;
    END_IF;

    IF (rSteamSupplyTemp_degC >= 140.0000) THEN
        rAlm_SteamTemp_DebH_ms := rAlm_SteamTemp_DebH_ms + rScanTime_ms;
        IF rAlm_SteamTemp_DebH_ms >= 1000.0 THEN
            bAlm_SteamTemp_H := TRUE;
            bAlm_SteamTemp_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyTemp_degC <= (140.0000 - 2.0000)) THEN
        rAlm_SteamTemp_DebH_ms := 0.0;
        bAlm_SteamTemp_H := FALSE;
    END_IF;

    IF (rSteamSupplyTemp_degC <= 105.0000) THEN
        rAlm_SteamTemp_DebL_ms := rAlm_SteamTemp_DebL_ms + rScanTime_ms;
        IF rAlm_SteamTemp_DebL_ms >= 1000.0 THEN
            bAlm_SteamTemp_L := TRUE;
            bAlm_SteamTemp_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyTemp_degC >= (105.0000 + 2.0000)) THEN
        rAlm_SteamTemp_DebL_ms := 0.0;
        bAlm_SteamTemp_L := FALSE;
    END_IF;

    IF (rSteamSupplyTemp_degC <= 95.0000) THEN
        rAlm_SteamTemp_DebLL_ms := rAlm_SteamTemp_DebLL_ms + rScanTime_ms;
        IF rAlm_SteamTemp_DebLL_ms >= 500.0 THEN
            bAlm_SteamTemp_LL := TRUE;
            bAlm_SteamTemp_Ack := FALSE;
        END_IF;
    ELSIF (rSteamSupplyTemp_degC >= (95.0000 + 2.0000)) THEN
        rAlm_SteamTemp_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_SteamTemp_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_SteamTemp_HH := FALSE; bAlm_SteamTemp_H := FALSE;
    bAlm_SteamTemp_L := FALSE;  bAlm_SteamTemp_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_SteamTemp_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Residual Headspace Oxygen Concentration [%] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_HeadO2_Shelved := TRUE;
ELSE
    bAlm_HeadO2_Shelved := FALSE;
END_IF;

IF (NOT bAlm_HeadO2_Shelved) THEN
    IF (rOutEstHeadspaceO2_pct >= 2.5000) THEN
        rAlm_HeadO2_DebHH_ms := rAlm_HeadO2_DebHH_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebHH_ms >= 200.0 THEN
            bAlm_HeadO2_HH := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rOutEstHeadspaceO2_pct <= (2.5000 - 0.0800)) THEN
        rAlm_HeadO2_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HeadO2_HH := FALSE;
        END_IF;
    END_IF;

    IF (rOutEstHeadspaceO2_pct >= 1.2000) THEN
        rAlm_HeadO2_DebH_ms := rAlm_HeadO2_DebH_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebH_ms >= 500.0 THEN
            bAlm_HeadO2_H := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rOutEstHeadspaceO2_pct <= (1.2000 - 0.0800)) THEN
        rAlm_HeadO2_DebH_ms := 0.0;
        bAlm_HeadO2_H := FALSE;
    END_IF;

    IF (rOutEstHeadspaceO2_pct <= -0.5000) THEN
        rAlm_HeadO2_DebL_ms := rAlm_HeadO2_DebL_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebL_ms >= 500.0 THEN
            bAlm_HeadO2_L := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rOutEstHeadspaceO2_pct >= (-0.5000 + 0.0800)) THEN
        rAlm_HeadO2_DebL_ms := 0.0;
        bAlm_HeadO2_L := FALSE;
    END_IF;

    IF (rOutEstHeadspaceO2_pct <= -1.0000) THEN
        rAlm_HeadO2_DebLL_ms := rAlm_HeadO2_DebLL_ms + rScanTime_ms;
        IF rAlm_HeadO2_DebLL_ms >= 200.0 THEN
            bAlm_HeadO2_LL := TRUE;
            bAlm_HeadO2_Ack := FALSE;
        END_IF;
    ELSIF (rOutEstHeadspaceO2_pct >= (-1.0000 + 0.0800)) THEN
        rAlm_HeadO2_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HeadO2_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_HeadO2_HH := FALSE; bAlm_HeadO2_H := FALSE;
    bAlm_HeadO2_L := FALSE;  bAlm_HeadO2_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_HeadO2_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Lifter Cam In-Feed Spring Preload [N] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_LiftFrc_Shelved := TRUE;
ELSE
    bAlm_LiftFrc_Shelved := FALSE;
END_IF;

IF (NOT bAlm_LiftFrc_Shelved) THEN
    IF (rTMR_LiftFrc_Voted >= 2100.0000) THEN
        rAlm_LiftFrc_DebHH_ms := rAlm_LiftFrc_DebHH_ms + rScanTime_ms;
        IF rAlm_LiftFrc_DebHH_ms >= 50.0 THEN
            bAlm_LiftFrc_HH := TRUE;
            bAlm_LiftFrc_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LiftFrc_Voted <= (2100.0000 - 35.0000)) THEN
        rAlm_LiftFrc_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_LiftFrc_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_LiftFrc_Voted >= 1650.0000) THEN
        rAlm_LiftFrc_DebH_ms := rAlm_LiftFrc_DebH_ms + rScanTime_ms;
        IF rAlm_LiftFrc_DebH_ms >= 150.0 THEN
            bAlm_LiftFrc_H := TRUE;
            bAlm_LiftFrc_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LiftFrc_Voted <= (1650.0000 - 35.0000)) THEN
        rAlm_LiftFrc_DebH_ms := 0.0;
        bAlm_LiftFrc_H := FALSE;
    END_IF;

    IF (rTMR_LiftFrc_Voted <= 750.0000) THEN
        rAlm_LiftFrc_DebL_ms := rAlm_LiftFrc_DebL_ms + rScanTime_ms;
        IF rAlm_LiftFrc_DebL_ms >= 150.0 THEN
            bAlm_LiftFrc_L := TRUE;
            bAlm_LiftFrc_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LiftFrc_Voted >= (750.0000 + 35.0000)) THEN
        rAlm_LiftFrc_DebL_ms := 0.0;
        bAlm_LiftFrc_L := FALSE;
    END_IF;

    IF (rTMR_LiftFrc_Voted <= 500.0000) THEN
        rAlm_LiftFrc_DebLL_ms := rAlm_LiftFrc_DebLL_ms + rScanTime_ms;
        IF rAlm_LiftFrc_DebLL_ms >= 50.0 THEN
            bAlm_LiftFrc_LL := TRUE;
            bAlm_LiftFrc_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_LiftFrc_Voted >= (500.0000 + 35.0000)) THEN
        rAlm_LiftFrc_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_LiftFrc_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_LiftFrc_HH := FALSE; bAlm_LiftFrc_H := FALSE;
    bAlm_LiftFrc_L := FALSE;  bAlm_LiftFrc_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_LiftFrc_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Main Turret Servo Shaft Torque [Nm] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_DrvTrq_Shelved := TRUE;
ELSE
    bAlm_DrvTrq_Shelved := FALSE;
END_IF;

IF (NOT bAlm_DrvTrq_Shelved) THEN
    IF (rMainDriveTorque_Nm >= 580.0000) THEN
        rAlm_DrvTrq_DebHH_ms := rAlm_DrvTrq_DebHH_ms + rScanTime_ms;
        IF rAlm_DrvTrq_DebHH_ms >= 20.0 THEN
            bAlm_DrvTrq_HH := TRUE;
            bAlm_DrvTrq_Ack := FALSE;
        END_IF;
    ELSIF (rMainDriveTorque_Nm <= (580.0000 - 15.0000)) THEN
        rAlm_DrvTrq_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DrvTrq_HH := FALSE;
        END_IF;
    END_IF;

    IF (rMainDriveTorque_Nm >= 460.0000) THEN
        rAlm_DrvTrq_DebH_ms := rAlm_DrvTrq_DebH_ms + rScanTime_ms;
        IF rAlm_DrvTrq_DebH_ms >= 80.0 THEN
            bAlm_DrvTrq_H := TRUE;
            bAlm_DrvTrq_Ack := FALSE;
        END_IF;
    ELSIF (rMainDriveTorque_Nm <= (460.0000 - 15.0000)) THEN
        rAlm_DrvTrq_DebH_ms := 0.0;
        bAlm_DrvTrq_H := FALSE;
    END_IF;

    IF (rMainDriveTorque_Nm <= -50.0000) THEN
        rAlm_DrvTrq_DebL_ms := rAlm_DrvTrq_DebL_ms + rScanTime_ms;
        IF rAlm_DrvTrq_DebL_ms >= 80.0 THEN
            bAlm_DrvTrq_L := TRUE;
            bAlm_DrvTrq_Ack := FALSE;
        END_IF;
    ELSIF (rMainDriveTorque_Nm >= (-50.0000 + 15.0000)) THEN
        rAlm_DrvTrq_DebL_ms := 0.0;
        bAlm_DrvTrq_L := FALSE;
    END_IF;

    IF (rMainDriveTorque_Nm <= -150.0000) THEN
        rAlm_DrvTrq_DebLL_ms := rAlm_DrvTrq_DebLL_ms + rScanTime_ms;
        IF rAlm_DrvTrq_DebLL_ms >= 20.0 THEN
            bAlm_DrvTrq_LL := TRUE;
            bAlm_DrvTrq_Ack := FALSE;
        END_IF;
    ELSIF (rMainDriveTorque_Nm >= (-150.0000 + 15.0000)) THEN
        rAlm_DrvTrq_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DrvTrq_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_DrvTrq_HH := FALSE; bAlm_DrvTrq_H := FALSE;
    bAlm_DrvTrq_L := FALSE;  bAlm_DrvTrq_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_DrvTrq_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Turret Gearbox & Spindle Oil Temp [degC] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_OilTemp_Shelved := TRUE;
ELSE
    bAlm_OilTemp_Shelved := FALSE;
END_IF;

IF (NOT bAlm_OilTemp_Shelved) THEN
    IF (rTMR_OilTemp_Voted >= 88.0000) THEN
        rAlm_OilTemp_DebHH_ms := rAlm_OilTemp_DebHH_ms + rScanTime_ms;
        IF rAlm_OilTemp_DebHH_ms >= 500.0 THEN
            bAlm_OilTemp_HH := TRUE;
            bAlm_OilTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_OilTemp_Voted <= (88.0000 - 2.0000)) THEN
        rAlm_OilTemp_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_OilTemp_HH := FALSE;
        END_IF;
    END_IF;

    IF (rTMR_OilTemp_Voted >= 74.0000) THEN
        rAlm_OilTemp_DebH_ms := rAlm_OilTemp_DebH_ms + rScanTime_ms;
        IF rAlm_OilTemp_DebH_ms >= 1500.0 THEN
            bAlm_OilTemp_H := TRUE;
            bAlm_OilTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_OilTemp_Voted <= (74.0000 - 2.0000)) THEN
        rAlm_OilTemp_DebH_ms := 0.0;
        bAlm_OilTemp_H := FALSE;
    END_IF;

    IF (rTMR_OilTemp_Voted <= 15.0000) THEN
        rAlm_OilTemp_DebL_ms := rAlm_OilTemp_DebL_ms + rScanTime_ms;
        IF rAlm_OilTemp_DebL_ms >= 1500.0 THEN
            bAlm_OilTemp_L := TRUE;
            bAlm_OilTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_OilTemp_Voted >= (15.0000 + 2.0000)) THEN
        rAlm_OilTemp_DebL_ms := 0.0;
        bAlm_OilTemp_L := FALSE;
    END_IF;

    IF (rTMR_OilTemp_Voted <= 5.0000) THEN
        rAlm_OilTemp_DebLL_ms := rAlm_OilTemp_DebLL_ms + rScanTime_ms;
        IF rAlm_OilTemp_DebLL_ms >= 500.0 THEN
            bAlm_OilTemp_LL := TRUE;
            bAlm_OilTemp_Ack := FALSE;
        END_IF;
    ELSIF (rTMR_OilTemp_Voted >= (5.0000 + 2.0000)) THEN
        rAlm_OilTemp_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_OilTemp_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_OilTemp_HH := FALSE; bAlm_OilTemp_H := FALSE;
    bAlm_OilTemp_L := FALSE;  bAlm_OilTemp_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_OilTemp_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Common Servo DC Bus Voltage [V] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_DCBus_Shelved := TRUE;
ELSE
    bAlm_DCBus_Shelved := FALSE;
END_IF;

IF (NOT bAlm_DCBus_Shelved) THEN
    IF (rServoDCBusVolt_V >= 780.0000) THEN
        rAlm_DCBus_DebHH_ms := rAlm_DCBus_DebHH_ms + rScanTime_ms;
        IF rAlm_DCBus_DebHH_ms >= 15.0 THEN
            bAlm_DCBus_HH := TRUE;
            bAlm_DCBus_Ack := FALSE;
        END_IF;
    ELSIF (rServoDCBusVolt_V <= (780.0000 - 12.0000)) THEN
        rAlm_DCBus_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DCBus_HH := FALSE;
        END_IF;
    END_IF;

    IF (rServoDCBusVolt_V >= 720.0000) THEN
        rAlm_DCBus_DebH_ms := rAlm_DCBus_DebH_ms + rScanTime_ms;
        IF rAlm_DCBus_DebH_ms >= 100.0 THEN
            bAlm_DCBus_H := TRUE;
            bAlm_DCBus_Ack := FALSE;
        END_IF;
    ELSIF (rServoDCBusVolt_V <= (720.0000 - 12.0000)) THEN
        rAlm_DCBus_DebH_ms := 0.0;
        bAlm_DCBus_H := FALSE;
    END_IF;

    IF (rServoDCBusVolt_V <= 550.0000) THEN
        rAlm_DCBus_DebL_ms := rAlm_DCBus_DebL_ms + rScanTime_ms;
        IF rAlm_DCBus_DebL_ms >= 100.0 THEN
            bAlm_DCBus_L := TRUE;
            bAlm_DCBus_Ack := FALSE;
        END_IF;
    ELSIF (rServoDCBusVolt_V >= (550.0000 + 12.0000)) THEN
        rAlm_DCBus_DebL_ms := 0.0;
        bAlm_DCBus_L := FALSE;
    END_IF;

    IF (rServoDCBusVolt_V <= 500.0000) THEN
        rAlm_DCBus_DebLL_ms := rAlm_DCBus_DebLL_ms + rScanTime_ms;
        IF rAlm_DCBus_DebLL_ms >= 15.0 THEN
            bAlm_DCBus_LL := TRUE;
            bAlm_DCBus_Ack := FALSE;
        END_IF;
    ELSIF (rServoDCBusVolt_V >= (500.0000 + 12.0000)) THEN
        rAlm_DCBus_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DCBus_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_DCBus_HH := FALSE; bAlm_DCBus_H := FALSE;
    bAlm_DCBus_L := FALSE;  bAlm_DCBus_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_DCBus_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Hydraulic Turret Height Clamp Pressure [bar] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_HydPress_Shelved := TRUE;
ELSE
    bAlm_HydPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_HydPress_Shelved) THEN
    IF (rHydClampPress_bar >= 165.0000) THEN
        rAlm_HydPress_DebHH_ms := rAlm_HydPress_DebHH_ms + rScanTime_ms;
        IF rAlm_HydPress_DebHH_ms >= 40.0 THEN
            bAlm_HydPress_HH := TRUE;
            bAlm_HydPress_Ack := FALSE;
        END_IF;
    ELSIF (rHydClampPress_bar <= (165.0000 - 3.0000)) THEN
        rAlm_HydPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HydPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rHydClampPress_bar >= 145.0000) THEN
        rAlm_HydPress_DebH_ms := rAlm_HydPress_DebH_ms + rScanTime_ms;
        IF rAlm_HydPress_DebH_ms >= 150.0 THEN
            bAlm_HydPress_H := TRUE;
            bAlm_HydPress_Ack := FALSE;
        END_IF;
    ELSIF (rHydClampPress_bar <= (145.0000 - 3.0000)) THEN
        rAlm_HydPress_DebH_ms := 0.0;
        bAlm_HydPress_H := FALSE;
    END_IF;

    IF (rHydClampPress_bar <= 98.0000) THEN
        rAlm_HydPress_DebL_ms := rAlm_HydPress_DebL_ms + rScanTime_ms;
        IF rAlm_HydPress_DebL_ms >= 150.0 THEN
            bAlm_HydPress_L := TRUE;
            bAlm_HydPress_Ack := FALSE;
        END_IF;
    ELSIF (rHydClampPress_bar >= (98.0000 + 3.0000)) THEN
        rAlm_HydPress_DebL_ms := 0.0;
        bAlm_HydPress_L := FALSE;
    END_IF;

    IF (rHydClampPress_bar <= 85.0000) THEN
        rAlm_HydPress_DebLL_ms := rAlm_HydPress_DebLL_ms + rScanTime_ms;
        IF rAlm_HydPress_DebLL_ms >= 40.0 THEN
            bAlm_HydPress_LL := TRUE;
            bAlm_HydPress_Ack := FALSE;
        END_IF;
    ELSIF (rHydClampPress_bar >= (85.0000 + 3.0000)) THEN
        rAlm_HydPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_HydPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_HydPress_HH := FALSE; bAlm_HydPress_H := FALSE;
    bAlm_HydPress_L := FALSE;  bAlm_HydPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_HydPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Plant Instrument & Reject Air Supply [bar] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_AirPress_Shelved := TRUE;
ELSE
    bAlm_AirPress_Shelved := FALSE;
END_IF;

IF (NOT bAlm_AirPress_Shelved) THEN
    IF (rPlantAirPress_bar >= 9.0000) THEN
        rAlm_AirPress_DebHH_ms := rAlm_AirPress_DebHH_ms + rScanTime_ms;
        IF rAlm_AirPress_DebHH_ms >= 100.0 THEN
            bAlm_AirPress_HH := TRUE;
            bAlm_AirPress_Ack := FALSE;
        END_IF;
    ELSIF (rPlantAirPress_bar <= (9.0000 - 0.2000)) THEN
        rAlm_AirPress_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_AirPress_HH := FALSE;
        END_IF;
    END_IF;

    IF (rPlantAirPress_bar >= 7.8000) THEN
        rAlm_AirPress_DebH_ms := rAlm_AirPress_DebH_ms + rScanTime_ms;
        IF rAlm_AirPress_DebH_ms >= 300.0 THEN
            bAlm_AirPress_H := TRUE;
            bAlm_AirPress_Ack := FALSE;
        END_IF;
    ELSIF (rPlantAirPress_bar <= (7.8000 - 0.2000)) THEN
        rAlm_AirPress_DebH_ms := 0.0;
        bAlm_AirPress_H := FALSE;
    END_IF;

    IF (rPlantAirPress_bar <= 5.2000) THEN
        rAlm_AirPress_DebL_ms := rAlm_AirPress_DebL_ms + rScanTime_ms;
        IF rAlm_AirPress_DebL_ms >= 300.0 THEN
            bAlm_AirPress_L := TRUE;
            bAlm_AirPress_Ack := FALSE;
        END_IF;
    ELSIF (rPlantAirPress_bar >= (5.2000 + 0.2000)) THEN
        rAlm_AirPress_DebL_ms := 0.0;
        bAlm_AirPress_L := FALSE;
    END_IF;

    IF (rPlantAirPress_bar <= 4.4000) THEN
        rAlm_AirPress_DebLL_ms := rAlm_AirPress_DebLL_ms + rScanTime_ms;
        IF rAlm_AirPress_DebLL_ms >= 100.0 THEN
            bAlm_AirPress_LL := TRUE;
            bAlm_AirPress_Ack := FALSE;
        END_IF;
    ELSIF (rPlantAirPress_bar >= (4.4000 + 0.2000)) THEN
        rAlm_AirPress_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_AirPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_AirPress_HH := FALSE; bAlm_AirPress_H := FALSE;
    bAlm_AirPress_L := FALSE;  bAlm_AirPress_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_AirPress_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Infeed Starwheel Can-Jam Torque [Nm] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_InfeedTrq_Shelved := TRUE;
ELSE
    bAlm_InfeedTrq_Shelved := FALSE;
END_IF;

IF (NOT bAlm_InfeedTrq_Shelved) THEN
    IF (rInfeedStarTorque_Nm >= 65.0000) THEN
        rAlm_InfeedTrq_DebHH_ms := rAlm_InfeedTrq_DebHH_ms + rScanTime_ms;
        IF rAlm_InfeedTrq_DebHH_ms >= 10.0 THEN
            bAlm_InfeedTrq_HH := TRUE;
            bAlm_InfeedTrq_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedStarTorque_Nm <= (65.0000 - 2.0000)) THEN
        rAlm_InfeedTrq_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_InfeedTrq_HH := FALSE;
        END_IF;
    END_IF;

    IF (rInfeedStarTorque_Nm >= 42.0000) THEN
        rAlm_InfeedTrq_DebH_ms := rAlm_InfeedTrq_DebH_ms + rScanTime_ms;
        IF rAlm_InfeedTrq_DebH_ms >= 50.0 THEN
            bAlm_InfeedTrq_H := TRUE;
            bAlm_InfeedTrq_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedStarTorque_Nm <= (42.0000 - 2.0000)) THEN
        rAlm_InfeedTrq_DebH_ms := 0.0;
        bAlm_InfeedTrq_H := FALSE;
    END_IF;

    IF (rInfeedStarTorque_Nm <= -5.0000) THEN
        rAlm_InfeedTrq_DebL_ms := rAlm_InfeedTrq_DebL_ms + rScanTime_ms;
        IF rAlm_InfeedTrq_DebL_ms >= 50.0 THEN
            bAlm_InfeedTrq_L := TRUE;
            bAlm_InfeedTrq_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedStarTorque_Nm >= (-5.0000 + 2.0000)) THEN
        rAlm_InfeedTrq_DebL_ms := 0.0;
        bAlm_InfeedTrq_L := FALSE;
    END_IF;

    IF (rInfeedStarTorque_Nm <= -15.0000) THEN
        rAlm_InfeedTrq_DebLL_ms := rAlm_InfeedTrq_DebLL_ms + rScanTime_ms;
        IF rAlm_InfeedTrq_DebLL_ms >= 10.0 THEN
            bAlm_InfeedTrq_LL := TRUE;
            bAlm_InfeedTrq_Ack := FALSE;
        END_IF;
    ELSIF (rInfeedStarTorque_Nm >= (-15.0000 + 2.0000)) THEN
        rAlm_InfeedTrq_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_InfeedTrq_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_InfeedTrq_HH := FALSE; bAlm_InfeedTrq_H := FALSE;
    bAlm_InfeedTrq_L := FALSE;  bAlm_InfeedTrq_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_InfeedTrq_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Discharge Mass Conveyor Accumulation [%] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_DischBack_Shelved := TRUE;
ELSE
    bAlm_DischBack_Shelved := FALSE;
END_IF;

IF (NOT bAlm_DischBack_Shelved) THEN
    IF (rDischargeBackPress_pct >= 95.0000) THEN
        rAlm_DischBack_DebHH_ms := rAlm_DischBack_DebHH_ms + rScanTime_ms;
        IF rAlm_DischBack_DebHH_ms >= 250.0 THEN
            bAlm_DischBack_HH := TRUE;
            bAlm_DischBack_Ack := FALSE;
        END_IF;
    ELSIF (rDischargeBackPress_pct <= (95.0000 - 4.0000)) THEN
        rAlm_DischBack_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DischBack_HH := FALSE;
        END_IF;
    END_IF;

    IF (rDischargeBackPress_pct >= 80.0000) THEN
        rAlm_DischBack_DebH_ms := rAlm_DischBack_DebH_ms + rScanTime_ms;
        IF rAlm_DischBack_DebH_ms >= 600.0 THEN
            bAlm_DischBack_H := TRUE;
            bAlm_DischBack_Ack := FALSE;
        END_IF;
    ELSIF (rDischargeBackPress_pct <= (80.0000 - 4.0000)) THEN
        rAlm_DischBack_DebH_ms := 0.0;
        bAlm_DischBack_H := FALSE;
    END_IF;

    IF (rDischargeBackPress_pct <= -5.0000) THEN
        rAlm_DischBack_DebL_ms := rAlm_DischBack_DebL_ms + rScanTime_ms;
        IF rAlm_DischBack_DebL_ms >= 600.0 THEN
            bAlm_DischBack_L := TRUE;
            bAlm_DischBack_Ack := FALSE;
        END_IF;
    ELSIF (rDischargeBackPress_pct >= (-5.0000 + 4.0000)) THEN
        rAlm_DischBack_DebL_ms := 0.0;
        bAlm_DischBack_L := FALSE;
    END_IF;

    IF (rDischargeBackPress_pct <= -10.0000) THEN
        rAlm_DischBack_DebLL_ms := rAlm_DischBack_DebLL_ms + rScanTime_ms;
        IF rAlm_DischBack_DebLL_ms >= 250.0 THEN
            bAlm_DischBack_LL := TRUE;
            bAlm_DischBack_Ack := FALSE;
        END_IF;
    ELSIF (rDischargeBackPress_pct >= (-10.0000 + 4.0000)) THEN
        rAlm_DischBack_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_DischBack_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_DischBack_HH := FALSE; bAlm_DischBack_H := FALSE;
    bAlm_DischBack_L := FALSE;  bAlm_DischBack_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_DischBack_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Piezo Charge Amp Noise Floor [mV] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_PiezoNoise_Shelved := TRUE;
ELSE
    bAlm_PiezoNoise_Shelved := FALSE;
END_IF;

IF (NOT bAlm_PiezoNoise_Shelved) THEN
    IF (rPiezoNoiseFloor_mV >= 25.0000) THEN
        rAlm_PiezoNoise_DebHH_ms := rAlm_PiezoNoise_DebHH_ms + rScanTime_ms;
        IF rAlm_PiezoNoise_DebHH_ms >= 100.0 THEN
            bAlm_PiezoNoise_HH := TRUE;
            bAlm_PiezoNoise_Ack := FALSE;
        END_IF;
    ELSIF (rPiezoNoiseFloor_mV <= (25.0000 - 1.0000)) THEN
        rAlm_PiezoNoise_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_PiezoNoise_HH := FALSE;
        END_IF;
    END_IF;

    IF (rPiezoNoiseFloor_mV >= 12.0000) THEN
        rAlm_PiezoNoise_DebH_ms := rAlm_PiezoNoise_DebH_ms + rScanTime_ms;
        IF rAlm_PiezoNoise_DebH_ms >= 400.0 THEN
            bAlm_PiezoNoise_H := TRUE;
            bAlm_PiezoNoise_Ack := FALSE;
        END_IF;
    ELSIF (rPiezoNoiseFloor_mV <= (12.0000 - 1.0000)) THEN
        rAlm_PiezoNoise_DebH_ms := 0.0;
        bAlm_PiezoNoise_H := FALSE;
    END_IF;

    IF (rPiezoNoiseFloor_mV <= -1.0000) THEN
        rAlm_PiezoNoise_DebL_ms := rAlm_PiezoNoise_DebL_ms + rScanTime_ms;
        IF rAlm_PiezoNoise_DebL_ms >= 400.0 THEN
            bAlm_PiezoNoise_L := TRUE;
            bAlm_PiezoNoise_Ack := FALSE;
        END_IF;
    ELSIF (rPiezoNoiseFloor_mV >= (-1.0000 + 1.0000)) THEN
        rAlm_PiezoNoise_DebL_ms := 0.0;
        bAlm_PiezoNoise_L := FALSE;
    END_IF;

    IF (rPiezoNoiseFloor_mV <= -2.0000) THEN
        rAlm_PiezoNoise_DebLL_ms := rAlm_PiezoNoise_DebLL_ms + rScanTime_ms;
        IF rAlm_PiezoNoise_DebLL_ms >= 100.0 THEN
            bAlm_PiezoNoise_LL := TRUE;
            bAlm_PiezoNoise_Ack := FALSE;
        END_IF;
    ELSIF (rPiezoNoiseFloor_mV >= (-2.0000 + 1.0000)) THEN
        rAlm_PiezoNoise_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_PiezoNoise_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_PiezoNoise_HH := FALSE; bAlm_PiezoNoise_H := FALSE;
    bAlm_PiezoNoise_L := FALSE;  bAlm_PiezoNoise_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_PiezoNoise_Ack := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Turret Heat Exchanger Coolant Flow [m3/h] --- *)
IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN
    bAlm_CoolFlow_Shelved := TRUE;
ELSE
    bAlm_CoolFlow_Shelved := FALSE;
END_IF;

IF (NOT bAlm_CoolFlow_Shelved) THEN
    IF (rSpindleCoolantFlow_m3h >= 8.5000) THEN
        rAlm_CoolFlow_DebHH_ms := rAlm_CoolFlow_DebHH_ms + rScanTime_ms;
        IF rAlm_CoolFlow_DebHH_ms >= 200.0 THEN
            bAlm_CoolFlow_HH := TRUE;
            bAlm_CoolFlow_Ack := FALSE;
        END_IF;
    ELSIF (rSpindleCoolantFlow_m3h <= (8.5000 - 0.2000)) THEN
        rAlm_CoolFlow_DebHH_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CoolFlow_HH := FALSE;
        END_IF;
    END_IF;

    IF (rSpindleCoolantFlow_m3h >= 6.5000) THEN
        rAlm_CoolFlow_DebH_ms := rAlm_CoolFlow_DebH_ms + rScanTime_ms;
        IF rAlm_CoolFlow_DebH_ms >= 500.0 THEN
            bAlm_CoolFlow_H := TRUE;
            bAlm_CoolFlow_Ack := FALSE;
        END_IF;
    ELSIF (rSpindleCoolantFlow_m3h <= (6.5000 - 0.2000)) THEN
        rAlm_CoolFlow_DebH_ms := 0.0;
        bAlm_CoolFlow_H := FALSE;
    END_IF;

    IF (rSpindleCoolantFlow_m3h <= 2.4000) THEN
        rAlm_CoolFlow_DebL_ms := rAlm_CoolFlow_DebL_ms + rScanTime_ms;
        IF rAlm_CoolFlow_DebL_ms >= 500.0 THEN
            bAlm_CoolFlow_L := TRUE;
            bAlm_CoolFlow_Ack := FALSE;
        END_IF;
    ELSIF (rSpindleCoolantFlow_m3h >= (2.4000 + 0.2000)) THEN
        rAlm_CoolFlow_DebL_ms := 0.0;
        bAlm_CoolFlow_L := FALSE;
    END_IF;

    IF (rSpindleCoolantFlow_m3h <= 1.6000) THEN
        rAlm_CoolFlow_DebLL_ms := rAlm_CoolFlow_DebLL_ms + rScanTime_ms;
        IF rAlm_CoolFlow_DebLL_ms >= 200.0 THEN
            bAlm_CoolFlow_LL := TRUE;
            bAlm_CoolFlow_Ack := FALSE;
        END_IF;
    ELSIF (rSpindleCoolantFlow_m3h >= (1.6000 + 0.2000)) THEN
        rAlm_CoolFlow_DebLL_ms := 0.0;
        IF bCmdAlarmAckAll THEN
            bAlm_CoolFlow_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    bAlm_CoolFlow_HH := FALSE; bAlm_CoolFlow_H := FALSE;
    bAlm_CoolFlow_L := FALSE;  bAlm_CoolFlow_LL := FALSE;
END_IF;

IF bCmdAlarmAckAll THEN
    bAlm_CoolFlow_Ack := TRUE;
END_IF;

(* --- 5.2 Individual 12-Head Seam Quality & Mechanical ISA-18.2 Alarms --- *)
bOutRejectDiverterPulse := FALSE;
(* Head 01 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH01_RejectFlag := FALSE;
IF bH01_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH01_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H01_Op1HH := TRUE;
    ELSE
        bAlm_H01_Op1HH := FALSE;
    END_IF;
    IF rH01_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H01_Op1LL := TRUE;
    ELSE
        bAlm_H01_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH01_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H01_Op2HH := TRUE;
    ELSE
        bAlm_H01_Op2HH := FALSE;
    END_IF;
    IF rH01_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H01_Op2LL := TRUE;
    ELSE
        bAlm_H01_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH01_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH01_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H01_ThickOut := TRUE;
    ELSE
        bAlm_H01_ThickOut := FALSE;
    END_IF;
    IF rH01_WrinkleIndex >= 6.5 THEN
        bAlm_H01_WrinkleHH := TRUE;
    ELSE
        bAlm_H01_WrinkleHH := FALSE;
    END_IF;
    IF rH01_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H01_SpringLL := TRUE;
    ELSE
        bAlm_H01_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H01_Op1HH OR bAlm_H01_Op1LL OR bAlm_H01_Op2HH OR bAlm_H01_Op2LL OR bAlm_H01_ThickOut OR bAlm_H01_WrinkleHH OR bAlm_H01_SpringLL THEN
        bOutH01_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H01_ConsecBad := iAlm_H01_ConsecBad + 1;
    ELSE
        iAlm_H01_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 02 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH02_RejectFlag := FALSE;
IF bH02_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH02_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H02_Op1HH := TRUE;
    ELSE
        bAlm_H02_Op1HH := FALSE;
    END_IF;
    IF rH02_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H02_Op1LL := TRUE;
    ELSE
        bAlm_H02_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH02_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H02_Op2HH := TRUE;
    ELSE
        bAlm_H02_Op2HH := FALSE;
    END_IF;
    IF rH02_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H02_Op2LL := TRUE;
    ELSE
        bAlm_H02_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH02_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH02_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H02_ThickOut := TRUE;
    ELSE
        bAlm_H02_ThickOut := FALSE;
    END_IF;
    IF rH02_WrinkleIndex >= 6.5 THEN
        bAlm_H02_WrinkleHH := TRUE;
    ELSE
        bAlm_H02_WrinkleHH := FALSE;
    END_IF;
    IF rH02_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H02_SpringLL := TRUE;
    ELSE
        bAlm_H02_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H02_Op1HH OR bAlm_H02_Op1LL OR bAlm_H02_Op2HH OR bAlm_H02_Op2LL OR bAlm_H02_ThickOut OR bAlm_H02_WrinkleHH OR bAlm_H02_SpringLL THEN
        bOutH02_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H02_ConsecBad := iAlm_H02_ConsecBad + 1;
    ELSE
        iAlm_H02_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 03 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH03_RejectFlag := FALSE;
IF bH03_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH03_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H03_Op1HH := TRUE;
    ELSE
        bAlm_H03_Op1HH := FALSE;
    END_IF;
    IF rH03_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H03_Op1LL := TRUE;
    ELSE
        bAlm_H03_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH03_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H03_Op2HH := TRUE;
    ELSE
        bAlm_H03_Op2HH := FALSE;
    END_IF;
    IF rH03_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H03_Op2LL := TRUE;
    ELSE
        bAlm_H03_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH03_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH03_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H03_ThickOut := TRUE;
    ELSE
        bAlm_H03_ThickOut := FALSE;
    END_IF;
    IF rH03_WrinkleIndex >= 6.5 THEN
        bAlm_H03_WrinkleHH := TRUE;
    ELSE
        bAlm_H03_WrinkleHH := FALSE;
    END_IF;
    IF rH03_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H03_SpringLL := TRUE;
    ELSE
        bAlm_H03_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H03_Op1HH OR bAlm_H03_Op1LL OR bAlm_H03_Op2HH OR bAlm_H03_Op2LL OR bAlm_H03_ThickOut OR bAlm_H03_WrinkleHH OR bAlm_H03_SpringLL THEN
        bOutH03_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H03_ConsecBad := iAlm_H03_ConsecBad + 1;
    ELSE
        iAlm_H03_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 04 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH04_RejectFlag := FALSE;
IF bH04_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH04_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H04_Op1HH := TRUE;
    ELSE
        bAlm_H04_Op1HH := FALSE;
    END_IF;
    IF rH04_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H04_Op1LL := TRUE;
    ELSE
        bAlm_H04_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH04_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H04_Op2HH := TRUE;
    ELSE
        bAlm_H04_Op2HH := FALSE;
    END_IF;
    IF rH04_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H04_Op2LL := TRUE;
    ELSE
        bAlm_H04_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH04_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH04_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H04_ThickOut := TRUE;
    ELSE
        bAlm_H04_ThickOut := FALSE;
    END_IF;
    IF rH04_WrinkleIndex >= 6.5 THEN
        bAlm_H04_WrinkleHH := TRUE;
    ELSE
        bAlm_H04_WrinkleHH := FALSE;
    END_IF;
    IF rH04_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H04_SpringLL := TRUE;
    ELSE
        bAlm_H04_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H04_Op1HH OR bAlm_H04_Op1LL OR bAlm_H04_Op2HH OR bAlm_H04_Op2LL OR bAlm_H04_ThickOut OR bAlm_H04_WrinkleHH OR bAlm_H04_SpringLL THEN
        bOutH04_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H04_ConsecBad := iAlm_H04_ConsecBad + 1;
    ELSE
        iAlm_H04_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 05 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH05_RejectFlag := FALSE;
IF bH05_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH05_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H05_Op1HH := TRUE;
    ELSE
        bAlm_H05_Op1HH := FALSE;
    END_IF;
    IF rH05_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H05_Op1LL := TRUE;
    ELSE
        bAlm_H05_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH05_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H05_Op2HH := TRUE;
    ELSE
        bAlm_H05_Op2HH := FALSE;
    END_IF;
    IF rH05_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H05_Op2LL := TRUE;
    ELSE
        bAlm_H05_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH05_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH05_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H05_ThickOut := TRUE;
    ELSE
        bAlm_H05_ThickOut := FALSE;
    END_IF;
    IF rH05_WrinkleIndex >= 6.5 THEN
        bAlm_H05_WrinkleHH := TRUE;
    ELSE
        bAlm_H05_WrinkleHH := FALSE;
    END_IF;
    IF rH05_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H05_SpringLL := TRUE;
    ELSE
        bAlm_H05_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H05_Op1HH OR bAlm_H05_Op1LL OR bAlm_H05_Op2HH OR bAlm_H05_Op2LL OR bAlm_H05_ThickOut OR bAlm_H05_WrinkleHH OR bAlm_H05_SpringLL THEN
        bOutH05_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H05_ConsecBad := iAlm_H05_ConsecBad + 1;
    ELSE
        iAlm_H05_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 06 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH06_RejectFlag := FALSE;
IF bH06_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH06_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H06_Op1HH := TRUE;
    ELSE
        bAlm_H06_Op1HH := FALSE;
    END_IF;
    IF rH06_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H06_Op1LL := TRUE;
    ELSE
        bAlm_H06_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH06_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H06_Op2HH := TRUE;
    ELSE
        bAlm_H06_Op2HH := FALSE;
    END_IF;
    IF rH06_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H06_Op2LL := TRUE;
    ELSE
        bAlm_H06_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH06_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH06_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H06_ThickOut := TRUE;
    ELSE
        bAlm_H06_ThickOut := FALSE;
    END_IF;
    IF rH06_WrinkleIndex >= 6.5 THEN
        bAlm_H06_WrinkleHH := TRUE;
    ELSE
        bAlm_H06_WrinkleHH := FALSE;
    END_IF;
    IF rH06_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H06_SpringLL := TRUE;
    ELSE
        bAlm_H06_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H06_Op1HH OR bAlm_H06_Op1LL OR bAlm_H06_Op2HH OR bAlm_H06_Op2LL OR bAlm_H06_ThickOut OR bAlm_H06_WrinkleHH OR bAlm_H06_SpringLL THEN
        bOutH06_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H06_ConsecBad := iAlm_H06_ConsecBad + 1;
    ELSE
        iAlm_H06_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 07 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH07_RejectFlag := FALSE;
IF bH07_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH07_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H07_Op1HH := TRUE;
    ELSE
        bAlm_H07_Op1HH := FALSE;
    END_IF;
    IF rH07_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H07_Op1LL := TRUE;
    ELSE
        bAlm_H07_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH07_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H07_Op2HH := TRUE;
    ELSE
        bAlm_H07_Op2HH := FALSE;
    END_IF;
    IF rH07_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H07_Op2LL := TRUE;
    ELSE
        bAlm_H07_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH07_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH07_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H07_ThickOut := TRUE;
    ELSE
        bAlm_H07_ThickOut := FALSE;
    END_IF;
    IF rH07_WrinkleIndex >= 6.5 THEN
        bAlm_H07_WrinkleHH := TRUE;
    ELSE
        bAlm_H07_WrinkleHH := FALSE;
    END_IF;
    IF rH07_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H07_SpringLL := TRUE;
    ELSE
        bAlm_H07_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H07_Op1HH OR bAlm_H07_Op1LL OR bAlm_H07_Op2HH OR bAlm_H07_Op2LL OR bAlm_H07_ThickOut OR bAlm_H07_WrinkleHH OR bAlm_H07_SpringLL THEN
        bOutH07_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H07_ConsecBad := iAlm_H07_ConsecBad + 1;
    ELSE
        iAlm_H07_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 08 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH08_RejectFlag := FALSE;
IF bH08_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH08_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H08_Op1HH := TRUE;
    ELSE
        bAlm_H08_Op1HH := FALSE;
    END_IF;
    IF rH08_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H08_Op1LL := TRUE;
    ELSE
        bAlm_H08_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH08_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H08_Op2HH := TRUE;
    ELSE
        bAlm_H08_Op2HH := FALSE;
    END_IF;
    IF rH08_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H08_Op2LL := TRUE;
    ELSE
        bAlm_H08_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH08_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH08_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H08_ThickOut := TRUE;
    ELSE
        bAlm_H08_ThickOut := FALSE;
    END_IF;
    IF rH08_WrinkleIndex >= 6.5 THEN
        bAlm_H08_WrinkleHH := TRUE;
    ELSE
        bAlm_H08_WrinkleHH := FALSE;
    END_IF;
    IF rH08_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H08_SpringLL := TRUE;
    ELSE
        bAlm_H08_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H08_Op1HH OR bAlm_H08_Op1LL OR bAlm_H08_Op2HH OR bAlm_H08_Op2LL OR bAlm_H08_ThickOut OR bAlm_H08_WrinkleHH OR bAlm_H08_SpringLL THEN
        bOutH08_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H08_ConsecBad := iAlm_H08_ConsecBad + 1;
    ELSE
        iAlm_H08_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 09 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH09_RejectFlag := FALSE;
IF bH09_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH09_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H09_Op1HH := TRUE;
    ELSE
        bAlm_H09_Op1HH := FALSE;
    END_IF;
    IF rH09_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H09_Op1LL := TRUE;
    ELSE
        bAlm_H09_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH09_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H09_Op2HH := TRUE;
    ELSE
        bAlm_H09_Op2HH := FALSE;
    END_IF;
    IF rH09_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H09_Op2LL := TRUE;
    ELSE
        bAlm_H09_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH09_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH09_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H09_ThickOut := TRUE;
    ELSE
        bAlm_H09_ThickOut := FALSE;
    END_IF;
    IF rH09_WrinkleIndex >= 6.5 THEN
        bAlm_H09_WrinkleHH := TRUE;
    ELSE
        bAlm_H09_WrinkleHH := FALSE;
    END_IF;
    IF rH09_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H09_SpringLL := TRUE;
    ELSE
        bAlm_H09_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H09_Op1HH OR bAlm_H09_Op1LL OR bAlm_H09_Op2HH OR bAlm_H09_Op2LL OR bAlm_H09_ThickOut OR bAlm_H09_WrinkleHH OR bAlm_H09_SpringLL THEN
        bOutH09_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H09_ConsecBad := iAlm_H09_ConsecBad + 1;
    ELSE
        iAlm_H09_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 10 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH10_RejectFlag := FALSE;
IF bH10_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH10_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H10_Op1HH := TRUE;
    ELSE
        bAlm_H10_Op1HH := FALSE;
    END_IF;
    IF rH10_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H10_Op1LL := TRUE;
    ELSE
        bAlm_H10_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH10_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H10_Op2HH := TRUE;
    ELSE
        bAlm_H10_Op2HH := FALSE;
    END_IF;
    IF rH10_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H10_Op2LL := TRUE;
    ELSE
        bAlm_H10_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH10_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH10_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H10_ThickOut := TRUE;
    ELSE
        bAlm_H10_ThickOut := FALSE;
    END_IF;
    IF rH10_WrinkleIndex >= 6.5 THEN
        bAlm_H10_WrinkleHH := TRUE;
    ELSE
        bAlm_H10_WrinkleHH := FALSE;
    END_IF;
    IF rH10_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H10_SpringLL := TRUE;
    ELSE
        bAlm_H10_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H10_Op1HH OR bAlm_H10_Op1LL OR bAlm_H10_Op2HH OR bAlm_H10_Op2LL OR bAlm_H10_ThickOut OR bAlm_H10_WrinkleHH OR bAlm_H10_SpringLL THEN
        bOutH10_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H10_ConsecBad := iAlm_H10_ConsecBad + 1;
    ELSE
        iAlm_H10_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 11 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH11_RejectFlag := FALSE;
IF bH11_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH11_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H11_Op1HH := TRUE;
    ELSE
        bAlm_H11_Op1HH := FALSE;
    END_IF;
    IF rH11_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H11_Op1LL := TRUE;
    ELSE
        bAlm_H11_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH11_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H11_Op2HH := TRUE;
    ELSE
        bAlm_H11_Op2HH := FALSE;
    END_IF;
    IF rH11_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H11_Op2LL := TRUE;
    ELSE
        bAlm_H11_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH11_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH11_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H11_ThickOut := TRUE;
    ELSE
        bAlm_H11_ThickOut := FALSE;
    END_IF;
    IF rH11_WrinkleIndex >= 6.5 THEN
        bAlm_H11_WrinkleHH := TRUE;
    ELSE
        bAlm_H11_WrinkleHH := FALSE;
    END_IF;
    IF rH11_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H11_SpringLL := TRUE;
    ELSE
        bAlm_H11_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H11_Op1HH OR bAlm_H11_Op1LL OR bAlm_H11_Op2HH OR bAlm_H11_Op2LL OR bAlm_H11_ThickOut OR bAlm_H11_WrinkleHH OR bAlm_H11_SpringLL THEN
        bOutH11_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H11_ConsecBad := iAlm_H11_ConsecBad + 1;
    ELSE
        iAlm_H11_ConsecBad := 0;
    END_IF;
END_IF;

(* Head 12 Per-Cycle Piezo & Seam Integrity Evaluation *)
bOutH12_RejectFlag := FALSE;
IF bH12_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN
    (* Check 1st-Op curl force HH/LL *)
    IF rH12_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN
        bAlm_H12_Op1HH := TRUE;
    ELSE
        bAlm_H12_Op1HH := FALSE;
    END_IF;
    IF rH12_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN
        bAlm_H12_Op1LL := TRUE;
    ELSE
        bAlm_H12_Op1LL := FALSE;
    END_IF;
    (* Check 2nd-Op ironing force HH/LL *)
    IF rH12_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN
        bAlm_H12_Op2HH := TRUE;
    ELSE
        bAlm_H12_Op2HH := FALSE;
    END_IF;
    IF rH12_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN
        bAlm_H12_Op2LL := TRUE;
    ELSE
        bAlm_H12_Op2LL := FALSE;
    END_IF;
    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)
    IF (ABS(rH12_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH12_EstOverlap_um < rSpOverlapMin_um) THEN
        bAlm_H12_ThickOut := TRUE;
    ELSE
        bAlm_H12_ThickOut := FALSE;
    END_IF;
    IF rH12_WrinkleIndex >= 6.5 THEN
        bAlm_H12_WrinkleHH := TRUE;
    ELSE
        bAlm_H12_WrinkleHH := FALSE;
    END_IF;
    IF rH12_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN
        bAlm_H12_SpringLL := TRUE;
    ELSE
        bAlm_H12_SpringLL := FALSE;
    END_IF;
    (* Increment production counters & trigger high-speed air-knife reject *)
    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;
    IF bAlm_H12_Op1HH OR bAlm_H12_Op1LL OR bAlm_H12_Op2HH OR bAlm_H12_Op2LL OR bAlm_H12_ThickOut OR bAlm_H12_WrinkleHH OR bAlm_H12_SpringLL THEN
        bOutH12_RejectFlag := TRUE;
        bOutRejectDiverterPulse := TRUE;
        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;
        iAlm_H12_ConsecBad := iAlm_H12_ConsecBad + 1;
    ELSE
        iAlm_H12_ConsecBad := 0;
    END_IF;
END_IF;

(* --- 5.3 Aggregate ISA-18.2 Priority Escalation & Global Trip Flags --- *)
bOutAnyCriticalHHLLAlarm := bAlm_TurretSpd_HH OR bAlm_SyncErr_HH OR bAlm_ChuckAx_HH OR bAlm_ChuckAx_LL OR
                            bAlm_DrvTrq_HH OR bAlm_OilTemp_HH OR bAlm_DCBus_HH OR bAlm_DCBus_LL OR
                            bAlm_HydPress_LL OR bAlm_AirPress_LL OR bAlm_InfeedTrq_HH OR bAlm_CoolFlow_LL OR
                            (iAlm_H01_ConsecBad >= 3) OR (iAlm_H02_ConsecBad >= 3) OR (iAlm_H03_ConsecBad >= 3) OR
                            (iAlm_H04_ConsecBad >= 3) OR (iAlm_H05_ConsecBad >= 3) OR (iAlm_H06_ConsecBad >= 3) OR
                            (iAlm_H07_ConsecBad >= 3) OR (iAlm_H08_ConsecBad >= 3) OR (iAlm_H09_ConsecBad >= 3) OR
                            (iAlm_H10_ConsecBad >= 3) OR (iAlm_H11_ConsecBad >= 3) OR (iAlm_H12_ConsecBad >= 3);

bOutAnyWarningHLAlarm := bAlm_TurretSpd_H OR bAlm_SyncErr_H OR bAlm_ChuckAx_H OR bAlm_ChuckAx_L OR
                         bAlm_GasPress_H OR bAlm_GasPress_L OR bAlm_SteamTemp_H OR bAlm_SteamTemp_L OR
                         bAlm_HeadO2_H OR bAlm_LiftFrc_H OR bAlm_LiftFrc_L OR bAlm_DrvTrq_H OR
                         bAlm_OilTemp_H OR bAlm_DCBus_H OR bAlm_DCBus_L OR bAlm_HydPress_L OR
                         bAlm_AirPress_L OR bAlm_InfeedTrq_H OR bAlm_DischBack_H OR bAlm_PiezoNoise_H OR bAlm_CoolFlow_L;

IF bOutAnyCriticalHHLLAlarm THEN
    iOutHighestAlarmPriority := 1; (* Emergency / Critical Trip *)
ELSIF bOutAnyWarningHLAlarm THEN
    iOutHighestAlarmPriority := 2; (* High / Process Warning *)
ELSIF bTMR_TurretSpd_Degraded OR bTMR_FillerPhs_Degraded OR bTMR_ChuckAx_Degraded OR
      bTMR_GasPress_Degraded OR bTMR_LiftFrc_Degraded OR bTMR_OilTemp_Degraded THEN
    iOutHighestAlarmPriority := 4; (* Diagnostic / Redundancy Degraded *)
ELSE
    iOutHighestAlarmPriority := 0; (* Healthy *)
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS/SIF) ISO 13849-1 CAT 4 PL e         *)
(* ============================================================================ *)
(* --- 6.1 Dual-Channel E-Stop OSSD Discrepancy Supervision (< 50 ms) --- *)
(* Cat 4 Dual-Channel Evaluation: Emergency Stop Dual-Channel Loop *)
IF (bSIF_EStop_ChA <> bSIF_EStop_ChB) THEN
    rSIF_EStopDisc_ms := rSIF_EStopDisc_ms + rScanTime_ms;
    IF rSIF_EStopDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
    bSIF_EStopOK := FALSE;
ELSIF bSIF_EStop_ChA AND bSIF_EStop_ChB THEN
    rSIF_EStopDisc_ms := 0.0;
    bSIF_EStopOK := TRUE;
ELSE
    rSIF_EStopDisc_ms := 0.0;
    bSIF_EStopOK := FALSE;
END_IF;

(* --- 6.2 Four Transparent Polycarbonate Enclosure Guard Doors (Cat 4 OSSD) --- *)
(* Door Front: Front Operator Polycarbonate Guard *)
IF (bSIF_DoorFront_ChA <> bSIF_DoorFront_ChB) THEN
    rSIF_DoorFrontDisc_ms := rSIF_DoorFrontDisc_ms + rScanTime_ms;
    IF rSIF_DoorFrontDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
ELSE
    rSIF_DoorFrontDisc_ms := 0.0;
END_IF;

(* Door Rear: Rear Drive & Gearbox Enclosure Guard *)
IF (bSIF_DoorRear_ChA <> bSIF_DoorRear_ChB) THEN
    rSIF_DoorRearDisc_ms := rSIF_DoorRearDisc_ms + rScanTime_ms;
    IF rSIF_DoorRearDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
ELSE
    rSIF_DoorRearDisc_ms := 0.0;
END_IF;

(* Door Infeed: Infeed Starwheel & Lid Feed Guard *)
IF (bSIF_DoorInfeed_ChA <> bSIF_DoorInfeed_ChB) THEN
    rSIF_DoorInfeedDisc_ms := rSIF_DoorInfeedDisc_ms + rScanTime_ms;
    IF rSIF_DoorInfeedDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
ELSE
    rSIF_DoorInfeedDisc_ms := 0.0;
END_IF;

(* Door Disch: Discharge Turret & Reject Chute Guard *)
IF (bSIF_DoorDisch_ChA <> bSIF_DoorDisch_ChB) THEN
    rSIF_DoorDischDisc_ms := rSIF_DoorDischDisc_ms + rScanTime_ms;
    IF rSIF_DoorDischDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
ELSE
    rSIF_DoorDischDisc_ms := 0.0;
END_IF;

IF bSIF_DoorFront_ChA AND bSIF_DoorFront_ChB AND bSIF_DoorRear_ChA AND bSIF_DoorRear_ChB AND
   bSIF_DoorInfeed_ChA AND bSIF_DoorInfeed_ChB AND bSIF_DoorDisch_ChA AND bSIF_DoorDisch_ChB AND
   (rSIF_DoorFrontDisc_ms = 0.0) AND (rSIF_DoorRearDisc_ms = 0.0) AND
   (rSIF_DoorInfeedDisc_ms = 0.0) AND (rSIF_DoorDischDisc_ms = 0.0) THEN
    bSIF_AllDoorsClosedOK := TRUE;
ELSE
    bSIF_AllDoorsClosedOK := FALSE;
END_IF;

(* --- 6.3 Infeed / Discharge Can-Jam Chute Safety Gate (Cat 4 Dual Channel) --- *)
(* Cat 4 Dual-Channel Evaluation: Can-Jam Chute Safety Interlock Gate *)
IF (bSIF_CanJamChute_ChA <> bSIF_CanJamChute_ChB) THEN
    rSIF_JamChuteDisc_ms := rSIF_JamChuteDisc_ms + rScanTime_ms;
    IF rSIF_JamChuteDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
    bSIF_JamChuteOK := FALSE;
ELSIF bSIF_CanJamChute_ChA AND bSIF_CanJamChute_ChB THEN
    rSIF_JamChuteDisc_ms := 0.0;
    bSIF_JamChuteOK := TRUE;
ELSE
    rSIF_JamChuteDisc_ms := 0.0;
    bSIF_JamChuteOK := FALSE;
END_IF;

(* --- 6.4 External Device Monitoring (EDM) on Main Servo Safety Contactors --- *)
IF (bSIF_EDM_ContactorA <> bSIF_EDM_ContactorB) THEN
    rSIF_EDM_Timer_ms := rSIF_EDM_Timer_ms + rScanTime_ms;
    IF rSIF_EDM_Timer_ms >= 100.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
    bSIF_EDM_OK := FALSE;
ELSIF bSIF_EDM_ContactorA AND bSIF_EDM_ContactorB THEN
    rSIF_EDM_Timer_ms := 0.0;
    bSIF_EDM_OK := TRUE;
ELSE
    rSIF_EDM_Timer_ms := 0.0;
    bSIF_EDM_OK := FALSE;
END_IF;

(* --- 6.5 CO2 / N2 Enclosed Personnel Oxygen Deficiency Monitor (>= 19.5% O2) --- *)
IF rAmbientEnclosureO2_pct >= 19.5 THEN
    bSIF_O2EnclosureOK := TRUE;
ELSE
    bSIF_O2EnclosureOK := FALSE;
END_IF;

(* --- 6.6 Zero-Speed Standstill Verification & Guard-Locking Solenoid Release --- *)
IF (rTMR_TurretSpd_Voted <= 2.0) AND (ABS(rOutTurretSpeedCmd_rpm) <= 0.5) THEN
    rSIF_ZeroSpeedTimer_ms := MIN(5000.0, rSIF_ZeroSpeedTimer_ms + rScanTime_ms);
ELSE
    rSIF_ZeroSpeedTimer_ms := 0.0;
END_IF;
bSIF_ZeroSpeedConfirmed := (rSIF_ZeroSpeedTimer_ms >= 2000.0);
bOutSIF_GuardLockRelease := bSIF_ZeroSpeedConfirmed AND bSIF_O2EnclosureOK AND ((ePackMLState = 2) OR (ePackMLState = 4) OR (ePackMLState = 17));

(* --- 6.7 Safe Limited Speed (SLS <= 5 rpm / 60 cpm) Maintenance Pendant --- *)
IF (bSIF_JogEnablePendant_ChA <> bSIF_JogEnablePendant_ChB) THEN
    rSIF_JogPendDisc_ms := rSIF_JogPendDisc_ms + rScanTime_ms;
    IF rSIF_JogPendDisc_ms >= 50.0 THEN
        bSIF_FaultLatch := TRUE;
    END_IF;
ELSE
    rSIF_JogPendDisc_ms := 0.0;
END_IF;
bOutSIF_SLS_Permitted := bSIF_EStopOK AND bSIF_EDM_OK AND (NOT bSIF_FaultLatch) AND
                         bSIF_JogEnablePendant_ChA AND bSIF_JogEnablePendant_ChB AND
                         (ePackMLMode = 2) AND (rTMR_TurretSpd_Voted <= 5.5);

(* --- 6.8 Safety Reset Edge Detection & STO / SS1 Output Actuation --- *)
IF bSIF_SafeResetPulse AND (NOT bSIF_PrevResetPulse) THEN
    IF bSIF_EStopOK AND bSIF_AllDoorsClosedOK AND bSIF_JamChuteOK AND bSIF_EDM_OK AND
       (rSIF_EStopDisc_ms = 0.0) AND (rSIF_DoorFrontDisc_ms = 0.0) AND (rSIF_DoorRearDisc_ms = 0.0) AND
       (rSIF_DoorInfeedDisc_ms = 0.0) AND (rSIF_DoorDischDisc_ms = 0.0) AND (rSIF_JamChuteDisc_ms = 0.0) THEN
        bSIF_FaultLatch := FALSE;
    END_IF;
END_IF;
bSIF_PrevResetPulse := bSIF_SafeResetPulse;

bOutSIF_SafetyFault := bSIF_FaultLatch;
bOutSIF_STO_Healthy := bSIF_EStopOK AND bSIF_JamChuteOK AND bSIF_EDM_OK AND (NOT bSIF_FaultLatch) AND
                       (bSIF_AllDoorsClosedOK OR bOutSIF_SLS_Permitted);

IF (NOT bOutSIF_STO_Healthy) AND (rTMR_TurretSpd_Voted > 1.5) THEN
    bOutSIF_SS1_Active := TRUE;
    rSIF_SS1RampTimer_ms := rSIF_SS1RampTimer_ms + rScanTime_ms;
    IF rSIF_SS1RampTimer_ms >= 2200.0 THEN
        bSIF_FaultLatch := TRUE; (* SS1 deceleration timeout exceeded Cat 4 threshold *)
    END_IF;
ELSE
    bOutSIF_SS1_Active := FALSE;
    rSIF_SS1RampTimer_ms := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY & ROLLING 50-CAN SPC (Cpk) BUFFERS      *)
(* ============================================================================ *)
(* --- 7.1 Initialize or Reset 50-Can Circular SPC Ring Buffers --- *)
IF bSysFirstScan OR bCmdResetSPCBuffers OR (NOT bSPC_BufferInit) THEN
    FOR iIdx := 1 TO 50 DO
        arrSPC_SeamThick_um[iIdx] := rSpSeamThicknessNom_um;
        arrSPC_Overlap_um[iIdx]   := 1180.0;
        arrSPC_Op2Force_kN[iIdx]  := rSpOp2RadialForce_kN;
    END_FOR;
    iSPC_WriteIdx := 1;
    iSPC_SampleCount := 50;
    iSPC_ConsecAboveMean := 0;
    iSPC_ConsecBelowMean := 0;
    iSPC_TrendUpCount := 0;
    iSPC_TrendDnCount := 0;
    rSPC_PrevThickSample := rSpSeamThicknessNom_um;
    bSPC_Rule1_Out3Sigma := FALSE;
    bSPC_Rule2_9OneSide := FALSE;
    bSPC_Rule3_6Trending := FALSE;
    bSPC_BufferInit := TRUE;
END_IF;

(* --- 7.2 Push Newly Captured Can Seam Sample into Rolling 50-Can Ring Buffer --- *)
IF bAnyHeadCapturedThisScan AND (ePackMLState = 6) THEN
    arrSPC_SeamThick_um[iSPC_WriteIdx] := rLastCapturedThick_um;
    arrSPC_Overlap_um[iSPC_WriteIdx]   := rLastCapturedOverlap_um;
    arrSPC_Op2Force_kN[iSPC_WriteIdx]  := rLastCapturedOp2_kN;
    iSPC_WriteIdx := iSPC_WriteIdx + 1;
    IF iSPC_WriteIdx > 50 THEN
        iSPC_WriteIdx := 1;
    END_IF;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;

    (* Recompute exact 50-can rolling Mean, Variance, StdDev & Cpk *)
    rSPC_ThickSum := 0.0; rSPC_ThickSumSq := 0.0;
    rSPC_OverlapSum := 0.0; rSPC_OverlapSumSq := 0.0;
    rSPC_Op2Sum := 0.0; rSPC_Op2SumSq := 0.0;
    FOR iIdx := 1 TO 50 DO
        rSPC_ThickSum     := rSPC_ThickSum + arrSPC_SeamThick_um[iIdx];
        rSPC_ThickSumSq   := rSPC_ThickSumSq + (arrSPC_SeamThick_um[iIdx] * arrSPC_SeamThick_um[iIdx]);
        rSPC_OverlapSum   := rSPC_OverlapSum + arrSPC_Overlap_um[iIdx];
        rSPC_OverlapSumSq := rSPC_OverlapSumSq + (arrSPC_Overlap_um[iIdx] * arrSPC_Overlap_um[iIdx]);
        rSPC_Op2Sum       := rSPC_Op2Sum + arrSPC_Op2Force_kN[iIdx];
        rSPC_Op2SumSq     := rSPC_Op2SumSq + (arrSPC_Op2Force_kN[iIdx] * arrSPC_Op2Force_kN[iIdx]);
    END_FOR;

    rOutSPC_SeamThickMean_um := rSPC_ThickSum / 50.0;
    rTempA := rSPC_OverlapSum / 50.0;
    rTempB := rSPC_Op2Sum / 50.0;

    rSPC_ThickVar   := MAX(0.0001, (rSPC_ThickSumSq / 50.0) - (rOutSPC_SeamThickMean_um * rOutSPC_SeamThickMean_um));
    rSPC_OverlapVar := MAX(0.0001, (rSPC_OverlapSumSq / 50.0) - (rTempA * rTempA));
    rSPC_Op2Var     := MAX(0.000001, (rSPC_Op2SumSq / 50.0) - (rTempB * rTempB));

    rSPC_ThickStd   := SQRT(rSPC_ThickVar);
    rSPC_OverlapStd := SQRT(rSPC_OverlapVar);
    rSPC_Op2Std     := SQRT(rSPC_Op2Var);
    rOutSPC_SeamThickStd_um := rSPC_ThickStd;

    (* Process Capability Cpk = min((USL - mean)/(3*sigma), (mean - LSL)/(3*sigma)) *)
    (* Seam Thickness Spec: Nominal +/- 45.0 [um] *)
    rSPC_Cpu_Thick := ((rSpSeamThicknessNom_um + 45.0) - rOutSPC_SeamThickMean_um) / MAX(0.01, 3.0 * rSPC_ThickStd);
    rSPC_Cpl_Thick := (rOutSPC_SeamThickMean_um - (rSpSeamThicknessNom_um - 45.0)) / MAX(0.01, 3.0 * rSPC_ThickStd);
    rSPC_Cp_Thick  := 90.0 / MAX(0.01, 6.0 * rSPC_ThickStd);
    rOutSPC_SeamThickCpk := LIMIT(0.0, MIN(rSPC_Cpu_Thick, rSPC_Cpl_Thick), 10.0);

    (* Overlap One-Sided Lower Spec: LSL = rSpOverlapMin_um [um] *)
    rOutSPC_OverlapCpk := LIMIT(0.0, (rTempA - rSpOverlapMin_um) / MAX(0.01, 3.0 * rSPC_OverlapStd), 10.0);

    (* 2nd-Op Radial Force Spec: Nominal +/- 0.45 [kN] *)
    rTempC := MIN(((rSpOp2RadialForce_kN + 0.45) - rTempB), (rTempB - (rSpOp2RadialForce_kN - 0.45)));
    rOutSPC_Op2ForceCpk := LIMIT(0.0, rTempC / MAX(0.001, 3.0 * rSPC_Op2Std), 10.0);

    (* Western Electric SPC Run Rules *)
    IF ABS(rLastCapturedThick_um - rOutSPC_SeamThickMean_um) > (3.0 * rSPC_ThickStd) THEN
        bSPC_Rule1_Out3Sigma := TRUE;
    ELSE
        bSPC_Rule1_Out3Sigma := FALSE;
    END_IF;

    IF rLastCapturedThick_um > rOutSPC_SeamThickMean_um THEN
        iSPC_ConsecAboveMean := iSPC_ConsecAboveMean + 1;
        iSPC_ConsecBelowMean := 0;
    ELSIF rLastCapturedThick_um < rOutSPC_SeamThickMean_um THEN
        iSPC_ConsecBelowMean := iSPC_ConsecBelowMean + 1;
        iSPC_ConsecAboveMean := 0;
    END_IF;
    bSPC_Rule2_9OneSide := (iSPC_ConsecAboveMean >= 9) OR (iSPC_ConsecBelowMean >= 9);

    IF rLastCapturedThick_um > rSPC_PrevThickSample THEN
        iSPC_TrendUpCount := iSPC_TrendUpCount + 1;
        iSPC_TrendDnCount := 0;
    ELSIF rLastCapturedThick_um < rSPC_PrevThickSample THEN
        iSPC_TrendDnCount := iSPC_TrendDnCount + 1;
        iSPC_TrendUpCount := 0;
    END_IF;
    bSPC_Rule3_6Trending := (iSPC_TrendUpCount >= 6) OR (iSPC_TrendDnCount >= 6);
    rSPC_PrevThickSample := rLastCapturedThick_um;
END_IF;

(* --- 7.3 Pack 8x 32-Bit Industrial Telemetry & Diagnostic Registers (DWORD) --- *)
(* StatusWord0: PackML State, Mode, Sync & Actuators *)
dwOutStatusWord0 := INT_TO_DWORD(ePackMLState) OR SHL(INT_TO_DWORD(ePackMLMode), 8);
IF bPermissiveStartOK THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00010000; END_IF;
IF bOutFillerCamLocked THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00020000; END_IF;
IF bOutInfeedCanGateOpen THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00040000; END_IF;
IF bOutLidDropSolenoidEn THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00080000; END_IF;
IF bOutRejectDiverterPulse THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00100000; END_IF;
IF bOutCIPSprayValvesOpen THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00200000; END_IF;
IF bCmdMPCEnable THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#00400000; END_IF;
IF bSystemClock1Hz THEN dwOutStatusWord0 := dwOutStatusWord0 OR 16#80000000; END_IF;

(* StatusWord1: TMR 2oo3 Sensor Triad Diagnostics *)
dwOutStatusWord1 := 16#00000000;
IF bTMR_TurretSpd_FltA THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 0); END_IF;
IF bTMR_TurretSpd_FltB THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 1); END_IF;
IF bTMR_TurretSpd_FltC THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 2); END_IF;
IF bTMR_TurretSpd_Degraded THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 3); END_IF;
IF bTMR_TurretSpd_AllLost THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 4); END_IF;
IF bTMR_FillerPhs_FltA THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 5); END_IF;
IF bTMR_FillerPhs_FltB THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 6); END_IF;
IF bTMR_FillerPhs_FltC THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 7); END_IF;
IF bTMR_FillerPhs_Degraded THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 8); END_IF;
IF bTMR_FillerPhs_AllLost THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 9); END_IF;
IF bTMR_ChuckAx_FltA THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 10); END_IF;
IF bTMR_ChuckAx_FltB THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 11); END_IF;
IF bTMR_ChuckAx_FltC THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 12); END_IF;
IF bTMR_ChuckAx_Degraded THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 13); END_IF;
IF bTMR_ChuckAx_AllLost THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 14); END_IF;
IF bTMR_GasPress_FltA THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 15); END_IF;
IF bTMR_GasPress_FltB THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 16); END_IF;
IF bTMR_GasPress_FltC THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 17); END_IF;
IF bTMR_GasPress_Degraded THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 18); END_IF;
IF bTMR_GasPress_AllLost THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 19); END_IF;
IF bTMR_LiftFrc_FltA THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 20); END_IF;
IF bTMR_LiftFrc_FltB THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 21); END_IF;
IF bTMR_LiftFrc_FltC THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 22); END_IF;
IF bTMR_LiftFrc_Degraded THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 23); END_IF;
IF bTMR_LiftFrc_AllLost THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 24); END_IF;
IF bTMR_OilTemp_FltA THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 25); END_IF;
IF bTMR_OilTemp_FltB THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 26); END_IF;
IF bTMR_OilTemp_FltC THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 27); END_IF;
IF bTMR_OilTemp_Degraded THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 28); END_IF;
IF bTMR_OilTemp_AllLost THEN dwOutStatusWord1 := dwOutStatusWord1 OR SHL(DWORD#1, 29); END_IF;

(* StatusWord2: 12-Head Mechanical Can Presence & Reject Status *)
dwOutStatusWord2 := 16#00000000;
IF bH01_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 0); END_IF;
IF bOutH01_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 16); END_IF;
IF bH02_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 1); END_IF;
IF bOutH02_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 17); END_IF;
IF bH03_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 2); END_IF;
IF bOutH03_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 18); END_IF;
IF bH04_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 3); END_IF;
IF bOutH04_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 19); END_IF;
IF bH05_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 4); END_IF;
IF bOutH05_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 20); END_IF;
IF bH06_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 5); END_IF;
IF bOutH06_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 21); END_IF;
IF bH07_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 6); END_IF;
IF bOutH07_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 22); END_IF;
IF bH08_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 7); END_IF;
IF bOutH08_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 23); END_IF;
IF bH09_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 8); END_IF;
IF bOutH09_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 24); END_IF;
IF bH10_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 9); END_IF;
IF bOutH10_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 25); END_IF;
IF bH11_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 10); END_IF;
IF bOutH11_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 26); END_IF;
IF bH12_CanDetected THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 11); END_IF;
IF bOutH12_RejectFlag THEN dwOutStatusWord2 := dwOutStatusWord2 OR SHL(DWORD#1, 27); END_IF;

(* StatusWord3: MPC & State-Space Observer Health *)
dwOutStatusWord3 := 16#00000000;
IF bObsInitialized THEN dwOutStatusWord3 := dwOutStatusWord3 OR 16#00000001; END_IF;
IF rObsResidualNorm > 0.5 THEN dwOutStatusWord3 := dwOutStatusWord3 OR 16#00000002; END_IF;
IF rMPC_GradNorm < 1.0 THEN dwOutStatusWord3 := dwOutStatusWord3 OR 16#00000004; END_IF;
IF bAnyHeadCapturedThisScan THEN dwOutStatusWord3 := dwOutStatusWord3 OR 16#00000008; END_IF;

(* AlarmWord0: Global ISA-18.2 Process Alarms *)
dwOutAlarmWord0 := 16#00000000;
IF bAlm_TurretSpd_HH OR bAlm_TurretSpd_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 0); END_IF;
IF bAlm_TurretSpd_H OR bAlm_TurretSpd_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 16); END_IF;
IF bAlm_SyncErr_HH OR bAlm_SyncErr_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 1); END_IF;
IF bAlm_SyncErr_H OR bAlm_SyncErr_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 17); END_IF;
IF bAlm_ChuckAx_HH OR bAlm_ChuckAx_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 2); END_IF;
IF bAlm_ChuckAx_H OR bAlm_ChuckAx_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 18); END_IF;
IF bAlm_GasPress_HH OR bAlm_GasPress_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 3); END_IF;
IF bAlm_GasPress_H OR bAlm_GasPress_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 19); END_IF;
IF bAlm_SteamTemp_HH OR bAlm_SteamTemp_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 4); END_IF;
IF bAlm_SteamTemp_H OR bAlm_SteamTemp_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 20); END_IF;
IF bAlm_HeadO2_HH OR bAlm_HeadO2_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 5); END_IF;
IF bAlm_HeadO2_H OR bAlm_HeadO2_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 21); END_IF;
IF bAlm_LiftFrc_HH OR bAlm_LiftFrc_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 6); END_IF;
IF bAlm_LiftFrc_H OR bAlm_LiftFrc_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 22); END_IF;
IF bAlm_DrvTrq_HH OR bAlm_DrvTrq_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 7); END_IF;
IF bAlm_DrvTrq_H OR bAlm_DrvTrq_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 23); END_IF;
IF bAlm_OilTemp_HH OR bAlm_OilTemp_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 8); END_IF;
IF bAlm_OilTemp_H OR bAlm_OilTemp_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 24); END_IF;
IF bAlm_DCBus_HH OR bAlm_DCBus_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 9); END_IF;
IF bAlm_DCBus_H OR bAlm_DCBus_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 25); END_IF;
IF bAlm_HydPress_HH OR bAlm_HydPress_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 10); END_IF;
IF bAlm_HydPress_H OR bAlm_HydPress_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 26); END_IF;
IF bAlm_AirPress_HH OR bAlm_AirPress_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 11); END_IF;
IF bAlm_AirPress_H OR bAlm_AirPress_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 27); END_IF;
IF bAlm_InfeedTrq_HH OR bAlm_InfeedTrq_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 12); END_IF;
IF bAlm_InfeedTrq_H OR bAlm_InfeedTrq_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 28); END_IF;
IF bAlm_DischBack_HH OR bAlm_DischBack_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 13); END_IF;
IF bAlm_DischBack_H OR bAlm_DischBack_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 29); END_IF;
IF bAlm_PiezoNoise_HH OR bAlm_PiezoNoise_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 14); END_IF;
IF bAlm_PiezoNoise_H OR bAlm_PiezoNoise_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 30); END_IF;
IF bAlm_CoolFlow_HH OR bAlm_CoolFlow_LL THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 15); END_IF;
IF bAlm_CoolFlow_H OR bAlm_CoolFlow_L THEN dwOutAlarmWord0 := dwOutAlarmWord0 OR SHL(DWORD#1, 31); END_IF;

(* AlarmWord1: 12-Head Individual Seam & Mechanical Alarms *)
dwOutAlarmWord1 := 16#00000000;
IF bAlm_H01_Op1HH OR bAlm_H01_Op1LL OR bAlm_H01_Op2HH OR bAlm_H01_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 0); END_IF;
IF bAlm_H01_ThickOut OR bAlm_H01_WrinkleHH OR bAlm_H01_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 16); END_IF;
IF bAlm_H02_Op1HH OR bAlm_H02_Op1LL OR bAlm_H02_Op2HH OR bAlm_H02_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 1); END_IF;
IF bAlm_H02_ThickOut OR bAlm_H02_WrinkleHH OR bAlm_H02_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 17); END_IF;
IF bAlm_H03_Op1HH OR bAlm_H03_Op1LL OR bAlm_H03_Op2HH OR bAlm_H03_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 2); END_IF;
IF bAlm_H03_ThickOut OR bAlm_H03_WrinkleHH OR bAlm_H03_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 18); END_IF;
IF bAlm_H04_Op1HH OR bAlm_H04_Op1LL OR bAlm_H04_Op2HH OR bAlm_H04_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 3); END_IF;
IF bAlm_H04_ThickOut OR bAlm_H04_WrinkleHH OR bAlm_H04_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 19); END_IF;
IF bAlm_H05_Op1HH OR bAlm_H05_Op1LL OR bAlm_H05_Op2HH OR bAlm_H05_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 4); END_IF;
IF bAlm_H05_ThickOut OR bAlm_H05_WrinkleHH OR bAlm_H05_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 20); END_IF;
IF bAlm_H06_Op1HH OR bAlm_H06_Op1LL OR bAlm_H06_Op2HH OR bAlm_H06_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 5); END_IF;
IF bAlm_H06_ThickOut OR bAlm_H06_WrinkleHH OR bAlm_H06_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 21); END_IF;
IF bAlm_H07_Op1HH OR bAlm_H07_Op1LL OR bAlm_H07_Op2HH OR bAlm_H07_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 6); END_IF;
IF bAlm_H07_ThickOut OR bAlm_H07_WrinkleHH OR bAlm_H07_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 22); END_IF;
IF bAlm_H08_Op1HH OR bAlm_H08_Op1LL OR bAlm_H08_Op2HH OR bAlm_H08_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 7); END_IF;
IF bAlm_H08_ThickOut OR bAlm_H08_WrinkleHH OR bAlm_H08_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 23); END_IF;
IF bAlm_H09_Op1HH OR bAlm_H09_Op1LL OR bAlm_H09_Op2HH OR bAlm_H09_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 8); END_IF;
IF bAlm_H09_ThickOut OR bAlm_H09_WrinkleHH OR bAlm_H09_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 24); END_IF;
IF bAlm_H10_Op1HH OR bAlm_H10_Op1LL OR bAlm_H10_Op2HH OR bAlm_H10_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 9); END_IF;
IF bAlm_H10_ThickOut OR bAlm_H10_WrinkleHH OR bAlm_H10_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 25); END_IF;
IF bAlm_H11_Op1HH OR bAlm_H11_Op1LL OR bAlm_H11_Op2HH OR bAlm_H11_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 10); END_IF;
IF bAlm_H11_ThickOut OR bAlm_H11_WrinkleHH OR bAlm_H11_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 26); END_IF;
IF bAlm_H12_Op1HH OR bAlm_H12_Op1LL OR bAlm_H12_Op2HH OR bAlm_H12_Op2LL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 11); END_IF;
IF bAlm_H12_ThickOut OR bAlm_H12_WrinkleHH OR bAlm_H12_SpringLL THEN dwOutAlarmWord1 := dwOutAlarmWord1 OR SHL(DWORD#1, 27); END_IF;

(* SafetyWord0: ISO 13849-1 Cat 4 PL e Guard & Interlock Register *)
dwOutSafetyWord0 := 16#00000000;
IF bSIF_EStopOK THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000001; END_IF;
IF bSIF_AllDoorsClosedOK THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000002; END_IF;
IF bSIF_JamChuteOK THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000004; END_IF;
IF bSIF_EDM_OK THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000008; END_IF;
IF bSIF_O2EnclosureOK THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000010; END_IF;
IF bSIF_ZeroSpeedConfirmed THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000020; END_IF;
IF bOutSIF_STO_Healthy THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000040; END_IF;
IF bOutSIF_SS1_Active THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000080; END_IF;
IF bOutSIF_SLS_Permitted THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000100; END_IF;
IF bOutSIF_GuardLockRelease THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#00000200; END_IF;
IF bOutSIF_SafetyFault THEN dwOutSafetyWord0 := dwOutSafetyWord0 OR 16#80000000; END_IF;

(* DiagSPCWord0: 50-Can SPC Capability & Western Electric Run Rules *)
dwOutDiagSPCWord0 := 16#00000000;
IF bSPC_BufferInit THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000001; END_IF;
IF rOutSPC_SeamThickCpk >= 1.67 THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000002; END_IF;
IF rOutSPC_SeamThickCpk < 1.33 THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000004; END_IF;
IF rOutSPC_OverlapCpk < 1.33 THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000008; END_IF;
IF rOutSPC_Op2ForceCpk < 1.33 THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000010; END_IF;
IF bSPC_Rule1_Out3Sigma THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000020; END_IF;
IF bSPC_Rule2_9OneSide THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000040; END_IF;
IF bSPC_Rule3_6Trending THEN dwOutDiagSPCWord0 := dwOutDiagSPCWord0 OR 16#00000080; END_IF;

END_FUNCTION_BLOCK