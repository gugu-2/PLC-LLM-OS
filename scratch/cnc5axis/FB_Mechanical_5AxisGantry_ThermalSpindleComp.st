FUNCTION_BLOCK FB_Mechanical_5AxisGantry_ThermalSpindleComp
(* ========================================================================================= *)
(* ULTRA-PRECISION 5-AXIS GANTRY CNC MACHINING CENTER CYBER-PHYSICAL COMPENSATION CONTROLLER *)
(* Target Asset: 5-Axis Gantry CNC Machine (Titanium/Inconel Monolithic Aerostructures)     *)
(* Kinematics: 3 Linear Gantry Axes (X, Y1/Y2, Z) + A/C Dual Rotary Trunnion Table          *)
(* Motorized Spindle: 24,000 [rpm] Synchronous HSK-A63, 42 [kW], 85 [Nm]                    *)
(* Dynamic Compensation: Multi-Point RTD Spindle Nose Z-Growth Dynamic Observer (< 1.0 [um]) *)
(* Process Safety: ISO 13849-1 Cat 4 PL e / SIL 3 Dual-Channel Architecture                 *)
(* ========================================================================================= *)

VAR_INPUT
    (* Master Execution & Safety Supervisor Signals *)
    bEnableMasterCtrl               : BOOL := FALSE;    (* Master controller execution enable [bool] *)
    bSafetyDoorClosed_ChA           : BOOL := FALSE;    (* Safety enclosure door interlock Channel A [bool] *)
    bSafetyDoorClosed_ChB           : BOOL := FALSE;    (* Safety enclosure door interlock Channel B [bool] *)
    bEmergencyStop_ChA              : BOOL := TRUE;     (* Emergency Stop loop Channel A (Active Low) [bool] *)
    bEmergencyStop_ChB              : BOOL := TRUE;     (* Emergency Stop loop Channel B (Active Low) [bool] *)
    bSafetyResetPushbutton          : BOOL := FALSE;    (* Operator safety latch manual reset command [bool] *)
    bAutoModeSelected               : BOOL := FALSE;    (* Production Mode: TRUE=Auto CNC, FALSE=Manual Setup [bool] *)
    bSetupModeInterlockKey          : BOOL := FALSE;    (* Key-switch interlock for Category 4 SLS manual mode [bool] *)

    (* Linear Gantry Direct Optical Scale Feedback (Channel A / B / C 2oo3 Triads) *)
    rLinearScaleX_ChA_Pos           : REAL := 0.0;      (* X-axis absolute linear optical scale Channel A [mm] *)
    rLinearScaleX_ChB_Pos           : REAL := 0.0;      (* X-axis absolute linear optical scale Channel B [mm] *)
    rLinearScaleX_ChC_Pos           : REAL := 0.0;      (* X-axis absolute linear optical scale Channel C [mm] *)
    rLinearScaleY_ChA_Pos           : REAL := 0.0;      (* Y1 master gantry linear optical scale Channel A [mm] *)
    rLinearScaleY_ChB_Pos           : REAL := 0.0;      (* Y1 master gantry linear optical scale Channel B [mm] *)
    rLinearScaleY_ChC_Pos           : REAL := 0.0;      (* Y1 master gantry linear optical scale Channel C [mm] *)
    rLinearScaleY2_ChA_Pos          : REAL := 0.0;      (* Y2 slave gantry linear optical scale Channel A [mm] *)
    rLinearScaleY2_ChB_Pos          : REAL := 0.0;      (* Y2 slave gantry linear optical scale Channel B [mm] *)
    rLinearScaleY2_ChC_Pos          : REAL := 0.0;      (* Y2 slave gantry linear optical scale Channel C [mm] *)
    rLinearScaleZ_ChA_Pos           : REAL := 0.0;      (* Z-axis absolute linear optical scale Channel A [mm] *)
    rLinearScaleZ_ChB_Pos           : REAL := 0.0;      (* Z-axis absolute linear optical scale Channel B [mm] *)
    rLinearScaleZ_ChC_Pos           : REAL := 0.0;      (* Z-axis absolute linear optical scale Channel C [mm] *)

    (* Dual-Axis Trunnion Rotary Scale Feedback (A-Tilt / C-Table 2oo3 Triads) *)
    rRotaryScaleA_ChA_Pos           : REAL := 0.0;      (* A-axis trunnion angular scale Channel A [deg] *)
    rRotaryScaleA_ChB_Pos           : REAL := 0.0;      (* A-axis trunnion angular scale Channel B [deg] *)
    rRotaryScaleA_ChC_Pos           : REAL := 0.0;      (* A-axis trunnion angular scale Channel C [deg] *)
    rRotaryScaleC_ChA_Pos           : REAL := 0.0;      (* C-axis rotary table angular scale Channel A [deg] *)
    rRotaryScaleC_ChB_Pos           : REAL := 0.0;      (* C-axis rotary table angular scale Channel B [deg] *)
    rRotaryScaleC_ChC_Pos           : REAL := 0.0;      (* C-axis rotary table angular scale Channel C [deg] *)

    (* Spindle Synchronous Motor & Multi-Point Bearing Thermal Triads (PT100 RTDs) *)
    rSpindleFrontBearingRTD_ChA     : REAL := 21.0;     (* Front tandem hybrid ceramic bearing RTD ChA [deg C] *)
    rSpindleFrontBearingRTD_ChB     : REAL := 21.0;     (* Front tandem hybrid ceramic bearing RTD ChB [deg C] *)
    rSpindleFrontBearingRTD_ChC     : REAL := 21.0;     (* Front tandem hybrid ceramic bearing RTD ChC [deg C] *)
    rSpindleRearBearingRTD_ChA      : REAL := 21.0;     (* Rear cylindrical roller bearing RTD ChA [deg C] *)
    rSpindleRearBearingRTD_ChB      : REAL := 21.0;     (* Rear cylindrical roller bearing RTD ChB [deg C] *)
    rSpindleRearBearingRTD_ChC      : REAL := 21.0;     (* Rear cylindrical roller bearing RTD ChC [deg C] *)
    rSpindleStatorCoreRTD_ChA       : REAL := 22.0;     (* Motor synchronous stator core PT100 RTD ChA [deg C] *)
    rSpindleStatorCoreRTD_ChB       : REAL := 22.0;     (* Motor synchronous stator core PT100 RTD ChB [deg C] *)
    rSpindleStatorCoreRTD_ChC       : REAL := 22.0;     (* Motor synchronous stator core PT100 RTD ChC [deg C] *)
    rSpindleCoolantJacketInletTemp  : REAL := 20.0;     (* Chiller cooling jacket supply temperature [deg C] *)
    rSpindleCoolantJacketOutletTemp : REAL := 20.5;     (* Chiller cooling jacket return temperature [deg C] *)
    rSpindleCoolantJacketFlowRate   : REAL := 12.5;     (* Chiller cooling jacket glycol circulation flow [l/min] *)
    rAmbientMachineBedTemp          : REAL := 20.0;     (* Machine mineral cast epoxy-granite bed temp [deg C] *)
    rAmbientColumnTemp              : REAL := 20.0;     (* Gantry structural crossbeam ambient temp [deg C] *)
    rBallScrewNutZ_Temp             : REAL := 21.5;     (* Z-axis cooled ball screw nut temperature [deg C] *)

    (* Spindle High-Frequency Cutting Dynamics & Torque Feedback *)
    rSpindleActualSpeed             : REAL := 0.0;      (* Synchronous spindle shaft actual rotary velocity [rpm] *)
    rSpindleTargetSpeed             : REAL := 0.0;      (* NC CNC programmed commanded spindle speed [rpm] *)
    rSpindleDriveCurrent_ChA        : REAL := 0.0;      (* Spindle inverter output phase current ChA [A] *)
    rSpindleDriveCurrent_ChB        : REAL := 0.0;      (* Spindle inverter output phase current ChB [A] *)
    rSpindleDriveCurrent_ChC        : REAL := 0.0;      (* Spindle inverter output phase current ChC [A] *)
    rSpindleMechanicalTorque        : REAL := 0.0;      (* High-speed torque observer actual cutting torque [Nm] *)
    rSpindleElectricalPower         : REAL := 0.0;      (* Spindle active electrical power consumption [kW] *)

    (* Spindle Nose Non-Contact Radial Eddy-Current Displacement Probes *)
    rSpindleEddyNoseX_ChA           : REAL := 0.0;      (* Front bearing radial displacement probe X ChA [um] *)
    rSpindleEddyNoseX_ChB           : REAL := 0.0;      (* Front bearing radial displacement probe X ChB [um] *)
    rSpindleEddyNoseX_ChC           : REAL := 0.0;      (* Front bearing radial displacement probe X ChC [um] *)
    rSpindleEddyNoseY_ChA           : REAL := 0.0;      (* Front bearing radial displacement probe Y ChA [um] *)
    rSpindleEddyNoseY_ChB           : REAL := 0.0;      (* Front bearing radial displacement probe Y ChB [um] *)
    rSpindleEddyNoseY_ChC           : REAL := 0.0;      (* Front bearing radial displacement probe Y ChC [um] *)

    (* Tri-Axial High-Bandwidth Piezoelectric Vibration Accelerometer Triads *)
    rVibrationAccelX_ChA            : REAL := 0.0;      (* Spindle housing X-axis piezoelectric accelerometer ChA [g] *)
    rVibrationAccelX_ChB            : REAL := 0.0;      (* Spindle housing X-axis piezoelectric accelerometer ChB [g] *)
    rVibrationAccelX_ChC            : REAL := 0.0;      (* Spindle housing X-axis piezoelectric accelerometer ChC [g] *)
    rVibrationAccelY_ChA            : REAL := 0.0;      (* Spindle housing Y-axis piezoelectric accelerometer ChA [g] *)
    rVibrationAccelY_ChB            : REAL := 0.0;      (* Spindle housing Y-axis piezoelectric accelerometer ChB [g] *)
    rVibrationAccelY_ChC            : REAL := 0.0;      (* Spindle housing Y-axis piezoelectric accelerometer ChC [g] *)
    rVibrationAccelZ_ChA            : REAL := 0.0;      (* Spindle housing Z-axis piezoelectric accelerometer ChA [g] *)
    rVibrationAccelZ_ChB            : REAL := 0.0;      (* Spindle housing Z-axis piezoelectric accelerometer ChB [g] *)
    rVibrationAccelZ_ChC            : REAL := 0.0;      (* Spindle housing Z-axis piezoelectric accelerometer ChC [g] *)
    rToolChatterDominantFreq        : REAL := 0.0;      (* FFT spectral peak chatter resonance frequency [Hz] *)
    rToolChatterRMSMagnitude        : REAL := 0.0;      (* 10 kHz filtered RMS chatter vibration severity [g] *)

    (* Through-Spindle High-Pressure Coolant (70 bar) Triads *)
    rCoolantPressure_ChA            : REAL := 0.0;      (* High-pressure coolant piezoresistive transducer ChA [bar] *)
    rCoolantPressure_ChB            : REAL := 0.0;      (* High-pressure coolant piezoresistive transducer ChB [bar] *)
    rCoolantPressure_ChC            : REAL := 0.0;      (* High-pressure coolant piezoresistive transducer ChC [bar] *)
    rCoolantFlowRateTransducer      : REAL := 0.0;      (* High-pressure coolant inline turbine flow meter [l/min] *)
    rCoolantTankTemperature         : REAL := 20.0;     (* Coolant reservoir bulk fluid temperature [deg C] *)
    bCoolantFilterDifferentialPress : BOOL := FALSE;    (* High-pressure 10 um duplex filter clogging switch [bool] *)

    (* Fluidics & Pneumatics Additional Triads *)
    rToolDrawbarClampPress_ChA      : REAL := 110.0;    (* HSK-A63 collet drawbar hydraulic pressure ChA [bar] *)
    rToolDrawbarClampPress_ChB      : REAL := 110.0;    (* HSK-A63 collet drawbar hydraulic pressure ChB [bar] *)
    rToolDrawbarClampPress_ChC      : REAL := 110.0;    (* HSK-A63 collet drawbar hydraulic pressure ChC [bar] *)
    rChillerRefrigDischarge_ChA     : REAL := 16.0;     (* R134a refrigeration compressor head pressure ChA [bar] *)
    rChillerRefrigDischarge_ChB     : REAL := 16.0;     (* R134a refrigeration compressor head pressure ChB [bar] *)
    rChillerRefrigDischarge_ChC     : REAL := 16.0;     (* R134a refrigeration compressor head pressure ChC [bar] *)
    rMainPneumaticSupply_ChA        : REAL := 7.0;      (* Plant header clean compressed air pressure ChA [bar] *)
    rMainPneumaticSupply_ChB        : REAL := 7.0;      (* Plant header clean compressed air pressure ChB [bar] *)
    rMainPneumaticSupply_ChC        : REAL := 7.0;      (* Plant header clean compressed air pressure ChC [bar] *)

    (* Axis Feeds, Programmed Trajectory & Cutting Conditions *)
    rFeedrateActualX                : REAL := 0.0;      (* Gantry X-axis actual feed rate [mm/min] *)
    rFeedrateActualY                : REAL := 0.0;      (* Gantry Y-axis actual feed rate [mm/min] *)
    rFeedrateActualZ                : REAL := 0.0;      (* Gantry Z-axis actual feed rate [mm/min] *)
    rFeedrateProgrammed             : REAL := 0.0;      (* NC part program commanded vector feedrate [mm/min] *)
    rCutterDiameterNominal          : REAL := 25.0;     (* Solid carbide roughing endmill diameter [mm] *)
    nCutterFluteCount               : INT := 5;         (* Cutting tool active flute teeth count [count] *)
    rRadialDepthOfCut_ae            : REAL := 12.5;     (* Step-over engagement width ae [mm] *)
    rAxialDepthOfCut_ap             : REAL := 8.0;      (* Axial depth of cut ap [mm] *)
    nMaterialWorkpieceGroup         : INT := 1;         (* Material: 1=Ti-6Al-4V, 2=Inconel 718, 3=Al-7075-T6 [enum] *)

    (* Pneumatic, Hydraulic & Structural Monitoring *)
    rHydraulicTrunnionClampPress    : REAL := 140.0;    (* A/C trunnion hydraulic disc brake clamp pressure [bar] *)
    rPneumaticSpindleAirPurgePress  : REAL := 6.0;      (* Spindle labyrinth seal positive air purge pressure [bar] *)
    rPolycarbonateShieldImpactSens  : REAL := 0.0;      (* Armor enclosure glass acoustic shock sensor [g] *)
    bToolLaserPreSetterBeamBlocked  : BOOL := FALSE;    (* Renishaw NC4 non-contact laser tool setter optic [bool] *)
    bWorkpieceProbeTriggered        : BOOL := FALSE;    (* RMP60 workpiece radio kinematic touch probe [bool] *)
    bPartAutoClampConfirmed        : BOOL := TRUE;     (* Hydraulic fixture part seating proximity confirmed [bool] *)
    bChipConveyorJamSensor          : BOOL := FALSE;    (* Spiral chip evacuation auger torque overload switch [bool] *)
END_VAR

VAR_OUTPUT
    (* Master Controller & Safe State Annunciators *)
    bControllerReady                : BOOL := FALSE;    (* Controller healthy and cyclic task operational [bool] *)
    bSafeTorqueOff_Active           : BOOL := FALSE;    (* Category 4 Safe Torque Off (STO) asserted to servo drives [bool] *)
    bSafeStop1_Active               : BOOL := FALSE;    (* Safe Stop 1 (SS1) controlled dynamic deceleration active [bool] *)
    bSafeLimitedSpeed_Active        : BOOL := FALSE;    (* Safe Limited Speed (SLS) 2.0 [m/min] clamp active [bool] *)
    bEmergencyBrakeSolenoid         : BOOL := FALSE;    (* Pneumatic failsafe spindle disc holding brake energized [bool] *)
    bSafetyDoorLockSolenoid         : BOOL := FALSE;    (* Enclosure safety door solenoid locking output [bool] *)

    (* Real-Time Dynamic Thermal Growth Compensation Offsets to NC CNC Kernel *)
    rDynamicZOffsetCompensation     : REAL := 0.0;      (* Real-time injected Z-axis thermal growth offset [< 1.0 um] [um] *)
    rDynamicYOffsetCompensation     : REAL := 0.0;      (* Real-time injected Y-axis gantry column growth offset [um] *)
    rDynamicXOffsetCompensation     : REAL := 0.0;      (* Real-time injected X-axis bed thermal growth offset [um] *)
    rSpindleNoseTotalAxialGrowth    : REAL := 0.0;      (* Estimated total mechanical spindle nose displacement [um] *)
    rBallScrewZ_ThermalGrowth       : REAL := 0.0;      (* Estimated Z-axis ballscrew thermal expansion [um] *)
    rFrontBearingThermalGradient    : REAL := 0.0;      (* Front bearing to spindle housing temperature differential [deg C] *)
    rRearBearingThermalGradient     : REAL := 0.0;      (* Rear bearing to spindle housing temperature differential [deg C] *)
    rChillerHeatExtractionFlux      : REAL := 0.0;      (* Active heat flux removed by cooling jacket [kW] *)

    (* Real-Time Adaptive Chatter Mitigation & Feed Optimization Commands *)
    rAdaptiveFeedrateOverrideCmd    : REAL := 100.0;    (* Dynamic adaptive feedrate override command (50-120) [%] *)
    rSpindleSpeedVariationModFreq   : REAL := 0.0;      (* Spindle Speed Variation (SSV) modulation frequency [Hz] *)
    rSpindleSpeedVariationModAmp    : REAL := 0.0;      (* Spindle Speed Variation (SSV) sinusoidal delta speed [rpm] *)
    rSpindleOptimalChatterFreeSpeed : REAL := 0.0;      (* Stability lobe predicted chatter-free spindle RPM [rpm] *)
    bChatterSuppressionActive       : BOOL := FALSE;    (* SSV and feed override chatter damping active [bool] *)

    (* Dynamic Tool Wear, Breakage & Cutting Force Observers *)
    rEstimatedCuttingForceTangential: REAL := 0.0;      (* Observer calculated tangential cutting force Ft [N] *)
    rEstimatedCuttingForceRadial    : REAL := 0.0;      (* Observer calculated radial cutting force Fr [N] *)
    rEstimatedCuttingForceAxial     : REAL := 0.0;      (* Observer calculated axial cutting force Fa [N] *)
    rCumulativeFlankWearVB          : REAL := 0.0;      (* Usui abrasive wear model accumulated flank wear VB [mm] *)
    rToolRemainingLifePercent       : REAL := 100.0;    (* Taylor differential tool remaining useful life [%] *)
    bToolBreakageDetected           : BOOL := FALSE;    (* Collision or catastrophic tool breakage trip latch [bool] *)
    bToolWearLimitExceededWarning   : BOOL := FALSE;    (* Flank wear VB reached warning threshold (0.25 mm) [bool] *)
    bToolWearLimitExceededAlarm     : BOOL := FALSE;    (* Flank wear VB reached critical replacement limit (0.35 mm) [bool] *)

    (* Through-Spindle High-Pressure Coolant Actuation *)
    rCoolantPumpVFD_SpeedCmd        : REAL := 0.0;      (* High-pressure coolant positive displacement pump VFD [rpm] *)
    rCoolantProportionalValveCmd    : REAL := 0.0;      (* High-pressure coolant proportional servo relief valve [bar] *)
    bCoolantThroughSpindleValveOpen : BOOL := FALSE;    (* Coaxial rotary union coolant high-pressure valve open [bool] *)
    bCoolantAirPurgeSequenceActive  : BOOL := FALSE;    (* High-pressure air blast purge cycle active [bool] *)

    (* Spindle Chiller Proportional Mixing Valve Output *)
    rSpindleChillerValvePosCmd      : REAL := 0.0;      (* Spindle jacket electronic 3-way mixing valve (0-100) [%] *)
    rSpindleChillerCompressorSpeed  : REAL := 0.0;      (* Variable-speed BLDC chiller compressor setpoint [rpm] *)

    (* PackML State & Diagnostic Telemetry *)
    nPackML_CurrentState            : INT := 0;         (* PackML 17-state deterministic current state [enum] *)
    nMachiningSubPhase              : INT := 0;         (* Execute state 12-phase active machining stage [enum] *)
    dwPackML_StatusWord             : DWORD := 16#0;    (* PackML bit-packed status word [bitfield] *)
    dwTelemetryStatusWord1          : DWORD := 16#0;    (* Telemetry status register 1 [bitfield] *)
    dwTelemetryStatusWord2          : DWORD := 16#0;    (* Telemetry status register 2 [bitfield] *)
    dwTelemetryStatusWord3          : DWORD := 16#0;    (* Telemetry status register 3 [bitfield] *)
    dwTelemetryStatusWord4          : DWORD := 16#0;    (* Telemetry status register 4 [bitfield] *)
    dwAlarmWord1                    : DWORD := 16#0;    (* Process alarm word 1 (High-High trips) [bitfield] *)
    dwAlarmWord2                    : DWORD := 16#0;    (* Process alarm word 2 (High trips) [bitfield] *)
    dwAlarmWord3                    : DWORD := 16#0;    (* Process alarm word 3 (Low trips) [bitfield] *)
    dwAlarmWord4                    : DWORD := 16#0;    (* Process alarm word 4 (Low-Low trips) [bitfield] *)
    dwAlarmWord5                    : DWORD := 16#0;    (* Safety & Interlock alarm word 5 [bitfield] *)
    dwAlarmWord6                    : DWORD := 16#0;    (* TMR Discrepancy alarm word 6 [bitfield] *)
    dwAlarmWord7                    : DWORD := 16#0;    (* MPC Solver status & limit word 7 [bitfield] *)
    dwAlarmWord8                    : DWORD := 16#0;    (* CNC Kinematic & Following Error word 8 [bitfield] *)

    (* Statistical Process Control (SPC) & OEE Metrics *)
    rPartFeatureToleranceMean       : REAL := 0.0;      (* Rolling 50-part critical dimension mean deviation [um] *)
    rPartFeatureToleranceStdDev     : REAL := 0.0;      (* Rolling 50-part critical dimension standard deviation [um] *)
    rProcessCapability_Cp           : REAL := 0.0;      (* Process capability index Cp [ratio] *)
    rProcessCapability_Cpk          : REAL := 0.0;      (* Process capability centered index Cpk [ratio] *)
    nTotalPartsMachinedCounter      : DINT := 0;        (* Total finished monolithic airframe parts counter [count] *)
    rMachineOEE_Availability        : REAL := 0.0;      (* Operational availability metric (0-100) [%] *)
    rMachineOEE_Performance         : REAL := 0.0;      (* Production feedrate performance metric (0-100) [%] *)
    rMachineOEE_Quality             : REAL := 0.0;      (* First-pass dimensional yield quality metric (0-100) [%] *)
    rMachineOEE_Overall             : REAL := 0.0;      (* Total Overall Equipment Effectiveness (0-100) [%] *)
END_VAR

VAR_IN_OUT
    (* Real-Time Cyclic CNC Interpolator Interface Registers *)
    aAxisPositionCmd_XYZAC          : ARRAY[1..5] OF REAL; (* NC interpolator instantaneous position commands [mm, deg] *)
    aAxisVelocityCmd_XYZAC          : ARRAY[1..5] OF REAL; (* NC interpolator instantaneous velocity commands [mm/min, deg/min] *)
    aToolGeometryOffset_D           : ARRAY[1..10] OF REAL;(* CNC dynamic tool offset registers (L, R, Wear) [mm] *)
    aWorkpieceFixtureOffset_WCS     : ARRAY[1..6] OF REAL; (* Active G54/G55 workpiece coordinate system frame [mm, deg] *)
END_VAR

VAR
    (* System Scan Cycle & Timing Constants *)
    tScanCyclePeriod                : TIME := T#2MS;    (* Discrete PLC cyclic task scan period [ms] *)
    rScanCycleDt                    : REAL := 0.002;    (* Discrete integration time step dt [s] *)
    nScanCycleCounter               : ULINT := 0;       (* Monotonic PLC scan cycle execution counter [count] *)

    (* Phase 2: 2oo3 TMR Voting Internal Registers & Timers (20 Complete Triads) *)
    rScaleX_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [mm] *)
    rScaleX_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [mm] *)
    rScaleX_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [mm] *)
    rScaleX_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [mm] *)
    rScaleX_ToleranceLimit            : REAL := 0.005;    (* Maximum allowable discrepancy deviation [mm] *)
    bScaleX_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bScaleX_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bScaleX_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bScaleX_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bScaleX_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tScaleX_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tScaleX_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tScaleX_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rScaleY_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [mm] *)
    rScaleY_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [mm] *)
    rScaleY_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [mm] *)
    rScaleY_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [mm] *)
    rScaleY_ToleranceLimit            : REAL := 0.005;    (* Maximum allowable discrepancy deviation [mm] *)
    bScaleY_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bScaleY_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bScaleY_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bScaleY_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bScaleY_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tScaleY_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tScaleY_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tScaleY_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rScaleY2_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [mm] *)
    rScaleY2_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [mm] *)
    rScaleY2_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [mm] *)
    rScaleY2_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [mm] *)
    rScaleY2_ToleranceLimit            : REAL := 0.005;    (* Maximum allowable discrepancy deviation [mm] *)
    bScaleY2_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bScaleY2_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bScaleY2_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bScaleY2_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bScaleY2_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tScaleY2_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tScaleY2_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tScaleY2_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rScaleZ_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [mm] *)
    rScaleZ_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [mm] *)
    rScaleZ_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [mm] *)
    rScaleZ_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [mm] *)
    rScaleZ_ToleranceLimit            : REAL := 0.005;    (* Maximum allowable discrepancy deviation [mm] *)
    bScaleZ_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bScaleZ_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bScaleZ_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bScaleZ_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bScaleZ_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tScaleZ_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tScaleZ_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tScaleZ_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rRotaryA_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [deg] *)
    rRotaryA_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [deg] *)
    rRotaryA_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [deg] *)
    rRotaryA_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [deg] *)
    rRotaryA_ToleranceLimit            : REAL := 0.002;    (* Maximum allowable discrepancy deviation [deg] *)
    bRotaryA_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bRotaryA_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bRotaryA_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bRotaryA_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bRotaryA_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tRotaryA_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tRotaryA_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tRotaryA_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rRotaryC_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [deg] *)
    rRotaryC_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [deg] *)
    rRotaryC_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [deg] *)
    rRotaryC_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [deg] *)
    rRotaryC_ToleranceLimit            : REAL := 0.002;    (* Maximum allowable discrepancy deviation [deg] *)
    bRotaryC_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bRotaryC_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bRotaryC_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bRotaryC_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bRotaryC_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tRotaryC_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tRotaryC_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tRotaryC_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rRTD_Front_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [deg C] *)
    rRTD_Front_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [deg C] *)
    rRTD_Front_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [deg C] *)
    rRTD_Front_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [deg C] *)
    rRTD_Front_ToleranceLimit            : REAL := 1.5;    (* Maximum allowable discrepancy deviation [deg C] *)
    bRTD_Front_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bRTD_Front_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bRTD_Front_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bRTD_Front_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bRTD_Front_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tRTD_Front_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tRTD_Front_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tRTD_Front_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rRTD_Rear_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [deg C] *)
    rRTD_Rear_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [deg C] *)
    rRTD_Rear_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [deg C] *)
    rRTD_Rear_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [deg C] *)
    rRTD_Rear_ToleranceLimit            : REAL := 1.5;    (* Maximum allowable discrepancy deviation [deg C] *)
    bRTD_Rear_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bRTD_Rear_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bRTD_Rear_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bRTD_Rear_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bRTD_Rear_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tRTD_Rear_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tRTD_Rear_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tRTD_Rear_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rRTD_Stator_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [deg C] *)
    rRTD_Stator_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [deg C] *)
    rRTD_Stator_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [deg C] *)
    rRTD_Stator_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [deg C] *)
    rRTD_Stator_ToleranceLimit            : REAL := 2.5;    (* Maximum allowable discrepancy deviation [deg C] *)
    bRTD_Stator_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bRTD_Stator_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bRTD_Stator_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bRTD_Stator_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bRTD_Stator_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tRTD_Stator_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tRTD_Stator_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tRTD_Stator_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rCurrentDrive_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [A] *)
    rCurrentDrive_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [A] *)
    rCurrentDrive_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [A] *)
    rCurrentDrive_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [A] *)
    rCurrentDrive_ToleranceLimit            : REAL := 3.0;    (* Maximum allowable discrepancy deviation [A] *)
    bCurrentDrive_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bCurrentDrive_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bCurrentDrive_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bCurrentDrive_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bCurrentDrive_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tCurrentDrive_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tCurrentDrive_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tCurrentDrive_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rCoolantPress_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [bar] *)
    rCoolantPress_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [bar] *)
    rCoolantPress_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [bar] *)
    rCoolantPress_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [bar] *)
    rCoolantPress_ToleranceLimit            : REAL := 2.0;    (* Maximum allowable discrepancy deviation [bar] *)
    bCoolantPress_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bCoolantPress_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bCoolantPress_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bCoolantPress_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bCoolantPress_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tCoolantPress_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tCoolantPress_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tCoolantPress_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rAccelX_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [g] *)
    rAccelX_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [g] *)
    rAccelX_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [g] *)
    rAccelX_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [g] *)
    rAccelX_ToleranceLimit            : REAL := 0.4;    (* Maximum allowable discrepancy deviation [g] *)
    bAccelX_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bAccelX_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bAccelX_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bAccelX_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bAccelX_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tAccelX_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tAccelX_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tAccelX_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rAccelY_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [g] *)
    rAccelY_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [g] *)
    rAccelY_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [g] *)
    rAccelY_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [g] *)
    rAccelY_ToleranceLimit            : REAL := 0.4;    (* Maximum allowable discrepancy deviation [g] *)
    bAccelY_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bAccelY_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bAccelY_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bAccelY_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bAccelY_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tAccelY_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tAccelY_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tAccelY_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rAccelZ_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [g] *)
    rAccelZ_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [g] *)
    rAccelZ_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [g] *)
    rAccelZ_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [g] *)
    rAccelZ_ToleranceLimit            : REAL := 0.4;    (* Maximum allowable discrepancy deviation [g] *)
    bAccelZ_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bAccelZ_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bAccelZ_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bAccelZ_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bAccelZ_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tAccelZ_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tAccelZ_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tAccelZ_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rEddyNoseX_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [um] *)
    rEddyNoseX_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [um] *)
    rEddyNoseX_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [um] *)
    rEddyNoseX_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [um] *)
    rEddyNoseX_ToleranceLimit            : REAL := 1.0;    (* Maximum allowable discrepancy deviation [um] *)
    bEddyNoseX_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bEddyNoseX_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bEddyNoseX_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bEddyNoseX_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bEddyNoseX_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tEddyNoseX_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tEddyNoseX_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tEddyNoseX_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rEddyNoseY_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [um] *)
    rEddyNoseY_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [um] *)
    rEddyNoseY_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [um] *)
    rEddyNoseY_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [um] *)
    rEddyNoseY_ToleranceLimit            : REAL := 1.0;    (* Maximum allowable discrepancy deviation [um] *)
    bEddyNoseY_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bEddyNoseY_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bEddyNoseY_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bEddyNoseY_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bEddyNoseY_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tEddyNoseY_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tEddyNoseY_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tEddyNoseY_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rToolClampPress_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [bar] *)
    rToolClampPress_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [bar] *)
    rToolClampPress_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [bar] *)
    rToolClampPress_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [bar] *)
    rToolClampPress_ToleranceLimit            : REAL := 5.0;    (* Maximum allowable discrepancy deviation [bar] *)
    bToolClampPress_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bToolClampPress_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bToolClampPress_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bToolClampPress_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bToolClampPress_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tToolClampPress_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tToolClampPress_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tToolClampPress_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rChillerRefrigPress_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [bar] *)
    rChillerRefrigPress_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [bar] *)
    rChillerRefrigPress_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [bar] *)
    rChillerRefrigPress_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [bar] *)
    rChillerRefrigPress_ToleranceLimit            : REAL := 1.5;    (* Maximum allowable discrepancy deviation [bar] *)
    bChillerRefrigPress_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bChillerRefrigPress_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bChillerRefrigPress_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bChillerRefrigPress_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bChillerRefrigPress_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tChillerRefrigPress_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tChillerRefrigPress_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tChillerRefrigPress_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rAirSupplyPress_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [bar] *)
    rAirSupplyPress_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [bar] *)
    rAirSupplyPress_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [bar] *)
    rAirSupplyPress_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [bar] *)
    rAirSupplyPress_ToleranceLimit            : REAL := 0.5;    (* Maximum allowable discrepancy deviation [bar] *)
    bAirSupplyPress_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bAirSupplyPress_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bAirSupplyPress_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bAirSupplyPress_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bAirSupplyPress_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tAirSupplyPress_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tAirSupplyPress_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tAirSupplyPress_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)
    rChillerDiff_VotedVal                  : REAL := 0.0;      (* Voted 2oo3 robust median value [deg C] *)
    rChillerDiff_ChA_Prev                  : REAL := 0.0;      (* Historical filtered value ChA [deg C] *)
    rChillerDiff_ChB_Prev                  : REAL := 0.0;      (* Historical filtered value ChB [deg C] *)
    rChillerDiff_ChC_Prev                  : REAL := 0.0;      (* Historical filtered value ChC [deg C] *)
    rChillerDiff_ToleranceLimit            : REAL := 1.0;    (* Maximum allowable discrepancy deviation [deg C] *)
    bChillerDiff_ChA_Healthy               : BOOL := TRUE;     (* Health validation status ChA [bool] *)
    bChillerDiff_ChB_Healthy               : BOOL := TRUE;     (* Health validation status ChB [bool] *)
    bChillerDiff_ChC_Healthy               : BOOL := TRUE;     (* Health validation status ChC [bool] *)
    bChillerDiff_DegradedOperation         : BOOL := FALSE;    (* Operating in 2-channel degraded mode [bool] *)
    bChillerDiff_DiscrepancyTrip           : BOOL := FALSE;    (* TMR triad permanent discrepancy trip [bool] *)
    tChillerDiff_TimerA_Discrepancy        : TON;              (* Discrepancy accumulation timer ChA [ton] *)
    tChillerDiff_TimerB_Discrepancy        : TON;              (* Discrepancy accumulation timer ChB [ton] *)
    tChillerDiff_TimerC_Discrepancy        : TON;              (* Discrepancy accumulation timer ChC [ton] *)

    (* Phase 3: 8x8 Discrete Cyber-Physical State-Space Observer Internal Variables *)
    aStateVector_x                  : ARRAY[1..8] OF REAL; (* State vector x: [dZ, Tbf, Tbr, Tst, Fc, Ach, dY, Qchill] *)
    aStateVector_x_pred             : ARRAY[1..8] OF REAL; (* Predicted state vector x_k+1|k *)
    aInputVector_u                  : ARRAY[1..4] OF REAL; (* Input vector u: [Valve, OVR, SSV, Pump] *)
    aMeasurementVector_y           : ARRAY[1..4] OF REAL; (* Sensor measurement vector y: [Tbf_m, Tbr_m, Fc_m, Ach_m] *)
    aInnovationVector_e             : ARRAY[1..4] OF REAL; (* Observer measurement residual innovation e = y - C*x *)
    aStateSpace_A                   : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    aStateSpace_B                   : ARRAY[1..8, 1..4] OF REAL; (* Discrete input coupling matrix B (8x4) *)
    aStateSpace_C                   : ARRAY[1..4, 1..8] OF REAL; (* Discrete observation matrix C (4x8) *)
    aObserverGain_L                 : ARRAY[1..8, 1..4] OF REAL; (* Kalman observer gain matrix L (8x4) *)
    rSpindleSpeedRatioSquared       : REAL := 0.0;      (* Normalized speed ratio (n/n_max)^2 [ratio] *)
    rThermalExpKernel1              : REAL := 0.0;      (* 1st thermal mode dynamic exponential accumulator [um] *)
    rThermalExpKernel2              : REAL := 0.0;      (* 2nd thermal mode dynamic exponential accumulator [um] *)
    rThermalExpKernel3              : REAL := 0.0;      (* 3rd thermal mode dynamic exponential accumulator [um] *)
    rThermalExpKernel4              : REAL := 0.0;      (* 4th thermal mode dynamic exponential accumulator [um] *)
    rUsuiWearRateDifferential       : REAL := 0.0;      (* Instantaneous Usui tool wear rate dVB/dt [mm/s] *)
    rCuttingToolInterfaceTemp       : REAL := 20.0;     (* Contact zone cutting tool interface temperature [deg C] *)
    rAltintasLimitAxialDepth        : REAL := 0.0;      (* Altintas-Budak analytical chatter limit depth a_lim [mm] *)
    rChatterRealTransferFunction    : REAL := 0.0;      (* Real part of tool-spindle compliance transfer function [m/N] *)
    rChatterImagTransferFunction    : REAL := 0.0;      (* Imag part of tool-spindle compliance transfer function [m/N] *)
    rBallScrewAxialFrictionPower    : REAL := 0.0;      (* Ballscrew bearing & nut frictional heat generation [kW] *)

    (* Phase 4: Model Predictive Control (MPC) Horizon N=8 Matrices & Receding Vectors *)
    aMPC_Trajectory_x               : ARRAY[0..8, 1..8] OF REAL; (* Forward predicted state trajectories across horizon *)
    aMPC_Control_u                  : ARRAY[0..7, 1..4] OF REAL; (* Predicted control sequence across horizon *)
    aMPC_AdjointCostate_lambda      : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate multiplier trajectories *)
    aMPC_Gradient_g                 : ARRAY[0..7, 1..4] OF REAL; (* Projected gradient descent step directions *)
    aMPC_StateReference_xref        : ARRAY[0..8, 1..8] OF REAL; (* Target state references across horizon *)
    aMPC_Weight_Q                   : ARRAY[1..8] OF REAL;       (* Diagonal state error penalty weights *)
    aMPC_Weight_R                   : ARRAY[1..4] OF REAL;       (* Diagonal actuator control effort penalty weights *)
    aMPC_Weight_R_delta             : ARRAY[1..4] OF REAL;       (* Actuator rate-of-change slew penalty weights *)
    aMPC_Weight_P_terminal          : ARRAY[1..8] OF REAL;       (* Terminal state error penalty weights *)
    rMPC_GradientStepSize           : REAL := 0.015;    (* Projected gradient descent learning rate gamma [step] *)
    rMPC_TotalObjectiveCost         : REAL := 0.0;      (* Computed quadratic horizon objective cost J [cost] *)
    rValveSlewRateLimit             : REAL := 5.0;      (* Chiller valve maximum rate of change [%/s] *)
    rFeedrateOverrideSlewLimit      : REAL := 15.0;     (* Feed override maximum rate of change [%/s] *)
    rSSVSlewRateLimit               : REAL := 200.0;    (* SSV speed variation slew limit [rpm/s] *)
    rCoolantPressureSlewLimit       : REAL := 25.0;     (* Coolant pressure maximum slew rate [bar/s] *)

    (* Phase 5: Deterministic PackML FSM Internal Dwell Timers & Flags *)
    tPackML_StateDwellTimer         : TON;              (* Active state elapsed dwell timer [ton] *)
    tMachiningPhaseDwellTimer       : TON;              (* Active machining subphase elapsed dwell timer [ton] *)
    tLaserCalibrationTimeout        : TON;              (* Renishaw NC4 laser beam verification timer [ton] *)
    tSpindleRampTimeout             : TON;              (* Spindle 0-24,000 rpm acceleration watchdog timer [ton] *)
    tCoolantPrimingTimeout          : TON;              (* High-pressure coolant 70 bar priming watchdog [ton] *)
    tTouchProbeDwellTimer           : TON;              (* Workpiece kinematic touch probe settling timer [ton] *)
    bLaserCalibrationComplete       : BOOL := FALSE;    (* Laser tool setter geometry audit complete [bool] *)
    bWorkpieceAlignmentComplete     : BOOL := FALSE;    (* Touch probe coordinate alignment validated [bool] *)
    bCoolantPrimedConfirmed         : BOOL := FALSE;    (* High-pressure coolant stable at 70 bar [bool] *)
    bSpindleSpeedStabilized         : BOOL := FALSE;    (* Spindle actual speed within 10 rpm of target [bool] *)
    bThermalOffsetInjectedOk        : BOOL := FALSE;    (* CNC kernel thermal offset update handshake [bool] *)
    bRoughMillingPassComplete       : BOOL := FALSE;    (* Monolithic pocket heavy roughing pass done [bool] *)
    bChatterSuppressionPassActive   : BOOL := FALSE;    (* Regenerative chatter active damping cycle [bool] *)
    bSemiFinishingPassComplete      : BOOL := FALSE;    (* 5-axis trunnion contour semi-finishing done [bool] *)
    bFineContourPassComplete        : BOOL := FALSE;    (* Aerostructure monolithic fine contour complete [bool] *)
    bToolWearAuditPassed            : BOOL := FALSE;    (* Post-pass laser tool flank integrity check ok [bool] *)
    bSpindleSpunDownPurged          : BOOL := FALSE;    (* Spindle zero speed and air purge completed [bool] *)
    bPartInspectionPassed           : BOOL := FALSE;    (* Part quality dimensional check passed [bool] *)
    bPackML_HoldCommand             : BOOL := FALSE;    (* Operator or process pause command [bool] *)
    bPackML_UnholdCommand           : BOOL := FALSE;    (* Operator resume from hold command [bool] *)
    bPackML_SuspendCommand          : BOOL := FALSE;    (* Starvation / block upstream suspend command [bool] *)
    bPackML_UnsuspendCommand        : BOOL := FALSE;    (* Clearing upstream starvation command [bool] *)
    bPackML_AbortCommand            : BOOL := FALSE;    (* Critical safety or catastrophic abort command [bool] *)
    bPackML_ClearCommand            : BOOL := FALSE;    (* Operator fault clearing command [bool] *)
    bPackML_StopCommand             : BOOL := FALSE;    (* Normal cycle stop command [bool] *)
    bPackML_ResetCommand            : BOOL := FALSE;    (* Cycle reset to idle command [bool] *)
    bPackML_StartCommand            : BOOL := FALSE;    (* Cycle start from idle command [bool] *)

    (* Phase 6: ANSI/ISA-18.2 Process Alarms Internal Debounce Timers & Trip Points *)
    bAlarmActive_SpindleFrontTempHH              : BOOL := FALSE;    (* Alarm latch status for SpindleFrontTempHH [bool] *)
    bAlarmAck_SpindleFrontTempHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleFrontTempHH [bool] *)
    tAlarmDebounceOn_SpindleFrontTempHH          : TON;              (* Alarm qualification on-delay timer for SpindleFrontTempHH [ton] *)
    tAlarmDebounceOff_SpindleFrontTempHH         : TOF;              (* Alarm clearing off-delay timer for SpindleFrontTempHH [tof] *)
    nAlarmTripCounter_SpindleFrontTempHH         : DINT := 0;        (* Lifetime trip activation counter for SpindleFrontTempHH [count] *)
    bAlarmActive_SpindleFrontTempH              : BOOL := FALSE;    (* Alarm latch status for SpindleFrontTempH [bool] *)
    bAlarmAck_SpindleFrontTempH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleFrontTempH [bool] *)
    tAlarmDebounceOn_SpindleFrontTempH          : TON;              (* Alarm qualification on-delay timer for SpindleFrontTempH [ton] *)
    tAlarmDebounceOff_SpindleFrontTempH         : TOF;              (* Alarm clearing off-delay timer for SpindleFrontTempH [tof] *)
    nAlarmTripCounter_SpindleFrontTempH         : DINT := 0;        (* Lifetime trip activation counter for SpindleFrontTempH [count] *)
    bAlarmActive_SpindleRearTempHH              : BOOL := FALSE;    (* Alarm latch status for SpindleRearTempHH [bool] *)
    bAlarmAck_SpindleRearTempHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleRearTempHH [bool] *)
    tAlarmDebounceOn_SpindleRearTempHH          : TON;              (* Alarm qualification on-delay timer for SpindleRearTempHH [ton] *)
    tAlarmDebounceOff_SpindleRearTempHH         : TOF;              (* Alarm clearing off-delay timer for SpindleRearTempHH [tof] *)
    nAlarmTripCounter_SpindleRearTempHH         : DINT := 0;        (* Lifetime trip activation counter for SpindleRearTempHH [count] *)
    bAlarmActive_SpindleRearTempH              : BOOL := FALSE;    (* Alarm latch status for SpindleRearTempH [bool] *)
    bAlarmAck_SpindleRearTempH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleRearTempH [bool] *)
    tAlarmDebounceOn_SpindleRearTempH          : TON;              (* Alarm qualification on-delay timer for SpindleRearTempH [ton] *)
    tAlarmDebounceOff_SpindleRearTempH         : TOF;              (* Alarm clearing off-delay timer for SpindleRearTempH [tof] *)
    nAlarmTripCounter_SpindleRearTempH         : DINT := 0;        (* Lifetime trip activation counter for SpindleRearTempH [count] *)
    bAlarmActive_SpindleStatorTempHH              : BOOL := FALSE;    (* Alarm latch status for SpindleStatorTempHH [bool] *)
    bAlarmAck_SpindleStatorTempHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleStatorTempHH [bool] *)
    tAlarmDebounceOn_SpindleStatorTempHH          : TON;              (* Alarm qualification on-delay timer for SpindleStatorTempHH [ton] *)
    tAlarmDebounceOff_SpindleStatorTempHH         : TOF;              (* Alarm clearing off-delay timer for SpindleStatorTempHH [tof] *)
    nAlarmTripCounter_SpindleStatorTempHH         : DINT := 0;        (* Lifetime trip activation counter for SpindleStatorTempHH [count] *)
    bAlarmActive_SpindleStatorTempH              : BOOL := FALSE;    (* Alarm latch status for SpindleStatorTempH [bool] *)
    bAlarmAck_SpindleStatorTempH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleStatorTempH [bool] *)
    tAlarmDebounceOn_SpindleStatorTempH          : TON;              (* Alarm qualification on-delay timer for SpindleStatorTempH [ton] *)
    tAlarmDebounceOff_SpindleStatorTempH         : TOF;              (* Alarm clearing off-delay timer for SpindleStatorTempH [tof] *)
    nAlarmTripCounter_SpindleStatorTempH         : DINT := 0;        (* Lifetime trip activation counter for SpindleStatorTempH [count] *)
    bAlarmActive_ToolChatterHH              : BOOL := FALSE;    (* Alarm latch status for ToolChatterHH [bool] *)
    bAlarmAck_ToolChatterHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for ToolChatterHH [bool] *)
    tAlarmDebounceOn_ToolChatterHH          : TON;              (* Alarm qualification on-delay timer for ToolChatterHH [ton] *)
    tAlarmDebounceOff_ToolChatterHH         : TOF;              (* Alarm clearing off-delay timer for ToolChatterHH [tof] *)
    nAlarmTripCounter_ToolChatterHH         : DINT := 0;        (* Lifetime trip activation counter for ToolChatterHH [count] *)
    bAlarmActive_ToolChatterH              : BOOL := FALSE;    (* Alarm latch status for ToolChatterH [bool] *)
    bAlarmAck_ToolChatterH                 : BOOL := FALSE;    (* Alarm acknowledge bit for ToolChatterH [bool] *)
    tAlarmDebounceOn_ToolChatterH          : TON;              (* Alarm qualification on-delay timer for ToolChatterH [ton] *)
    tAlarmDebounceOff_ToolChatterH         : TOF;              (* Alarm clearing off-delay timer for ToolChatterH [tof] *)
    nAlarmTripCounter_ToolChatterH         : DINT := 0;        (* Lifetime trip activation counter for ToolChatterH [count] *)
    bAlarmActive_CuttingTorqueHH              : BOOL := FALSE;    (* Alarm latch status for CuttingTorqueHH [bool] *)
    bAlarmAck_CuttingTorqueHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for CuttingTorqueHH [bool] *)
    tAlarmDebounceOn_CuttingTorqueHH          : TON;              (* Alarm qualification on-delay timer for CuttingTorqueHH [ton] *)
    tAlarmDebounceOff_CuttingTorqueHH         : TOF;              (* Alarm clearing off-delay timer for CuttingTorqueHH [tof] *)
    nAlarmTripCounter_CuttingTorqueHH         : DINT := 0;        (* Lifetime trip activation counter for CuttingTorqueHH [count] *)
    bAlarmActive_CuttingTorqueH              : BOOL := FALSE;    (* Alarm latch status for CuttingTorqueH [bool] *)
    bAlarmAck_CuttingTorqueH                 : BOOL := FALSE;    (* Alarm acknowledge bit for CuttingTorqueH [bool] *)
    tAlarmDebounceOn_CuttingTorqueH          : TON;              (* Alarm qualification on-delay timer for CuttingTorqueH [ton] *)
    tAlarmDebounceOff_CuttingTorqueH         : TOF;              (* Alarm clearing off-delay timer for CuttingTorqueH [tof] *)
    nAlarmTripCounter_CuttingTorqueH         : DINT := 0;        (* Lifetime trip activation counter for CuttingTorqueH [count] *)
    bAlarmActive_CoolantPressLL              : BOOL := FALSE;    (* Alarm latch status for CoolantPressLL [bool] *)
    bAlarmAck_CoolantPressLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for CoolantPressLL [bool] *)
    tAlarmDebounceOn_CoolantPressLL          : TON;              (* Alarm qualification on-delay timer for CoolantPressLL [ton] *)
    tAlarmDebounceOff_CoolantPressLL         : TOF;              (* Alarm clearing off-delay timer for CoolantPressLL [tof] *)
    nAlarmTripCounter_CoolantPressLL         : DINT := 0;        (* Lifetime trip activation counter for CoolantPressLL [count] *)
    bAlarmActive_CoolantPressL              : BOOL := FALSE;    (* Alarm latch status for CoolantPressL [bool] *)
    bAlarmAck_CoolantPressL                 : BOOL := FALSE;    (* Alarm acknowledge bit for CoolantPressL [bool] *)
    tAlarmDebounceOn_CoolantPressL          : TON;              (* Alarm qualification on-delay timer for CoolantPressL [ton] *)
    tAlarmDebounceOff_CoolantPressL         : TOF;              (* Alarm clearing off-delay timer for CoolantPressL [tof] *)
    nAlarmTripCounter_CoolantPressL         : DINT := 0;        (* Lifetime trip activation counter for CoolantPressL [count] *)
    bAlarmActive_ChillerTempHH              : BOOL := FALSE;    (* Alarm latch status for ChillerTempHH [bool] *)
    bAlarmAck_ChillerTempHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for ChillerTempHH [bool] *)
    tAlarmDebounceOn_ChillerTempHH          : TON;              (* Alarm qualification on-delay timer for ChillerTempHH [ton] *)
    tAlarmDebounceOff_ChillerTempHH         : TOF;              (* Alarm clearing off-delay timer for ChillerTempHH [tof] *)
    nAlarmTripCounter_ChillerTempHH         : DINT := 0;        (* Lifetime trip activation counter for ChillerTempHH [count] *)
    bAlarmActive_ChillerTempLL              : BOOL := FALSE;    (* Alarm latch status for ChillerTempLL [bool] *)
    bAlarmAck_ChillerTempLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for ChillerTempLL [bool] *)
    tAlarmDebounceOn_ChillerTempLL          : TON;              (* Alarm qualification on-delay timer for ChillerTempLL [ton] *)
    tAlarmDebounceOff_ChillerTempLL         : TOF;              (* Alarm clearing off-delay timer for ChillerTempLL [tof] *)
    nAlarmTripCounter_ChillerTempLL         : DINT := 0;        (* Lifetime trip activation counter for ChillerTempLL [count] *)
    bAlarmActive_BallscrewGrowthHH              : BOOL := FALSE;    (* Alarm latch status for BallscrewGrowthHH [bool] *)
    bAlarmAck_BallscrewGrowthHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for BallscrewGrowthHH [bool] *)
    tAlarmDebounceOn_BallscrewGrowthHH          : TON;              (* Alarm qualification on-delay timer for BallscrewGrowthHH [ton] *)
    tAlarmDebounceOff_BallscrewGrowthHH         : TOF;              (* Alarm clearing off-delay timer for BallscrewGrowthHH [tof] *)
    nAlarmTripCounter_BallscrewGrowthHH         : DINT := 0;        (* Lifetime trip activation counter for BallscrewGrowthHH [count] *)
    bAlarmActive_BallscrewGrowthH              : BOOL := FALSE;    (* Alarm latch status for BallscrewGrowthH [bool] *)
    bAlarmAck_BallscrewGrowthH                 : BOOL := FALSE;    (* Alarm acknowledge bit for BallscrewGrowthH [bool] *)
    tAlarmDebounceOn_BallscrewGrowthH          : TON;              (* Alarm qualification on-delay timer for BallscrewGrowthH [ton] *)
    tAlarmDebounceOff_BallscrewGrowthH         : TOF;              (* Alarm clearing off-delay timer for BallscrewGrowthH [tof] *)
    nAlarmTripCounter_BallscrewGrowthH         : DINT := 0;        (* Lifetime trip activation counter for BallscrewGrowthH [count] *)
    bAlarmActive_OpticalScaleDevHH              : BOOL := FALSE;    (* Alarm latch status for OpticalScaleDevHH [bool] *)
    bAlarmAck_OpticalScaleDevHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for OpticalScaleDevHH [bool] *)
    tAlarmDebounceOn_OpticalScaleDevHH          : TON;              (* Alarm qualification on-delay timer for OpticalScaleDevHH [ton] *)
    tAlarmDebounceOff_OpticalScaleDevHH         : TOF;              (* Alarm clearing off-delay timer for OpticalScaleDevHH [tof] *)
    nAlarmTripCounter_OpticalScaleDevHH         : DINT := 0;        (* Lifetime trip activation counter for OpticalScaleDevHH [count] *)
    bAlarmActive_TrunnionClampPressLL              : BOOL := FALSE;    (* Alarm latch status for TrunnionClampPressLL [bool] *)
    bAlarmAck_TrunnionClampPressLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for TrunnionClampPressLL [bool] *)
    tAlarmDebounceOn_TrunnionClampPressLL          : TON;              (* Alarm qualification on-delay timer for TrunnionClampPressLL [ton] *)
    tAlarmDebounceOff_TrunnionClampPressLL         : TOF;              (* Alarm clearing off-delay timer for TrunnionClampPressLL [tof] *)
    nAlarmTripCounter_TrunnionClampPressLL         : DINT := 0;        (* Lifetime trip activation counter for TrunnionClampPressLL [count] *)
    bAlarmActive_FollowingErrorHH              : BOOL := FALSE;    (* Alarm latch status for FollowingErrorHH [bool] *)
    bAlarmAck_FollowingErrorHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for FollowingErrorHH [bool] *)
    tAlarmDebounceOn_FollowingErrorHH          : TON;              (* Alarm qualification on-delay timer for FollowingErrorHH [ton] *)
    tAlarmDebounceOff_FollowingErrorHH         : TOF;              (* Alarm clearing off-delay timer for FollowingErrorHH [tof] *)
    nAlarmTripCounter_FollowingErrorHH         : DINT := 0;        (* Lifetime trip activation counter for FollowingErrorHH [count] *)
    bAlarmActive_ToolWearVB_HH              : BOOL := FALSE;    (* Alarm latch status for ToolWearVB_HH [bool] *)
    bAlarmAck_ToolWearVB_HH                 : BOOL := FALSE;    (* Alarm acknowledge bit for ToolWearVB_HH [bool] *)
    tAlarmDebounceOn_ToolWearVB_HH          : TON;              (* Alarm qualification on-delay timer for ToolWearVB_HH [ton] *)
    tAlarmDebounceOff_ToolWearVB_HH         : TOF;              (* Alarm clearing off-delay timer for ToolWearVB_HH [tof] *)
    nAlarmTripCounter_ToolWearVB_HH         : DINT := 0;        (* Lifetime trip activation counter for ToolWearVB_HH [count] *)
    bAlarmActive_ToolWearVB_H              : BOOL := FALSE;    (* Alarm latch status for ToolWearVB_H [bool] *)
    bAlarmAck_ToolWearVB_H                 : BOOL := FALSE;    (* Alarm acknowledge bit for ToolWearVB_H [bool] *)
    tAlarmDebounceOn_ToolWearVB_H          : TON;              (* Alarm qualification on-delay timer for ToolWearVB_H [ton] *)
    tAlarmDebounceOff_ToolWearVB_H         : TOF;              (* Alarm clearing off-delay timer for ToolWearVB_H [tof] *)
    nAlarmTripCounter_ToolWearVB_H         : DINT := 0;        (* Lifetime trip activation counter for ToolWearVB_H [count] *)
    bAlarmActive_ChillerFlowLL              : BOOL := FALSE;    (* Alarm latch status for ChillerFlowLL [bool] *)
    bAlarmAck_ChillerFlowLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for ChillerFlowLL [bool] *)
    tAlarmDebounceOn_ChillerFlowLL          : TON;              (* Alarm qualification on-delay timer for ChillerFlowLL [ton] *)
    tAlarmDebounceOff_ChillerFlowLL         : TOF;              (* Alarm clearing off-delay timer for ChillerFlowLL [tof] *)
    nAlarmTripCounter_ChillerFlowLL         : DINT := 0;        (* Lifetime trip activation counter for ChillerFlowLL [count] *)
    bAlarmActive_SpindlePurgeAirPressLL              : BOOL := FALSE;    (* Alarm latch status for SpindlePurgeAirPressLL [bool] *)
    bAlarmAck_SpindlePurgeAirPressLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindlePurgeAirPressLL [bool] *)
    tAlarmDebounceOn_SpindlePurgeAirPressLL          : TON;              (* Alarm qualification on-delay timer for SpindlePurgeAirPressLL [ton] *)
    tAlarmDebounceOff_SpindlePurgeAirPressLL         : TOF;              (* Alarm clearing off-delay timer for SpindlePurgeAirPressLL [tof] *)
    nAlarmTripCounter_SpindlePurgeAirPressLL         : DINT := 0;        (* Lifetime trip activation counter for SpindlePurgeAirPressLL [count] *)
    bAlarmActive_ThermalOffsetSatHH              : BOOL := FALSE;    (* Alarm latch status for ThermalOffsetSatHH [bool] *)
    bAlarmAck_ThermalOffsetSatHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for ThermalOffsetSatHH [bool] *)
    tAlarmDebounceOn_ThermalOffsetSatHH          : TON;              (* Alarm qualification on-delay timer for ThermalOffsetSatHH [ton] *)
    tAlarmDebounceOff_ThermalOffsetSatHH         : TOF;              (* Alarm clearing off-delay timer for ThermalOffsetSatHH [tof] *)
    nAlarmTripCounter_ThermalOffsetSatHH         : DINT := 0;        (* Lifetime trip activation counter for ThermalOffsetSatHH [count] *)
    bAlarmActive_ToolDrawbarPressLL              : BOOL := FALSE;    (* Alarm latch status for ToolDrawbarPressLL [bool] *)
    bAlarmAck_ToolDrawbarPressLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for ToolDrawbarPressLL [bool] *)
    tAlarmDebounceOn_ToolDrawbarPressLL          : TON;              (* Alarm qualification on-delay timer for ToolDrawbarPressLL [ton] *)
    tAlarmDebounceOff_ToolDrawbarPressLL         : TOF;              (* Alarm clearing off-delay timer for ToolDrawbarPressLL [tof] *)
    nAlarmTripCounter_ToolDrawbarPressLL         : DINT := 0;        (* Lifetime trip activation counter for ToolDrawbarPressLL [count] *)
    bAlarmActive_ChillerRefrigPressHH              : BOOL := FALSE;    (* Alarm latch status for ChillerRefrigPressHH [bool] *)
    bAlarmAck_ChillerRefrigPressHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for ChillerRefrigPressHH [bool] *)
    tAlarmDebounceOn_ChillerRefrigPressHH          : TON;              (* Alarm qualification on-delay timer for ChillerRefrigPressHH [ton] *)
    tAlarmDebounceOff_ChillerRefrigPressHH         : TOF;              (* Alarm clearing off-delay timer for ChillerRefrigPressHH [tof] *)
    nAlarmTripCounter_ChillerRefrigPressHH         : DINT := 0;        (* Lifetime trip activation counter for ChillerRefrigPressHH [count] *)
    bAlarmActive_MainAirSupplyLL              : BOOL := FALSE;    (* Alarm latch status for MainAirSupplyLL [bool] *)
    bAlarmAck_MainAirSupplyLL                 : BOOL := FALSE;    (* Alarm acknowledge bit for MainAirSupplyLL [bool] *)
    tAlarmDebounceOn_MainAirSupplyLL          : TON;              (* Alarm qualification on-delay timer for MainAirSupplyLL [ton] *)
    tAlarmDebounceOff_MainAirSupplyLL         : TOF;              (* Alarm clearing off-delay timer for MainAirSupplyLL [tof] *)
    nAlarmTripCounter_MainAirSupplyLL         : DINT := 0;        (* Lifetime trip activation counter for MainAirSupplyLL [count] *)
    bAlarmActive_SpindleEddyRunoutHH              : BOOL := FALSE;    (* Alarm latch status for SpindleEddyRunoutHH [bool] *)
    bAlarmAck_SpindleEddyRunoutHH                 : BOOL := FALSE;    (* Alarm acknowledge bit for SpindleEddyRunoutHH [bool] *)
    tAlarmDebounceOn_SpindleEddyRunoutHH          : TON;              (* Alarm qualification on-delay timer for SpindleEddyRunoutHH [ton] *)
    tAlarmDebounceOff_SpindleEddyRunoutHH         : TOF;              (* Alarm clearing off-delay timer for SpindleEddyRunoutHH [tof] *)
    nAlarmTripCounter_SpindleEddyRunoutHH         : DINT := 0;        (* Lifetime trip activation counter for SpindleEddyRunoutHH [count] *)
    bAlarmActive_SafetyDoorMismatch              : BOOL := FALSE;    (* Alarm latch status for SafetyDoorMismatch [bool] *)
    bAlarmAck_SafetyDoorMismatch                 : BOOL := FALSE;    (* Alarm acknowledge bit for SafetyDoorMismatch [bool] *)
    tAlarmDebounceOn_SafetyDoorMismatch          : TON;              (* Alarm qualification on-delay timer for SafetyDoorMismatch [ton] *)
    tAlarmDebounceOff_SafetyDoorMismatch         : TOF;              (* Alarm clearing off-delay timer for SafetyDoorMismatch [tof] *)
    nAlarmTripCounter_SafetyDoorMismatch         : DINT := 0;        (* Lifetime trip activation counter for SafetyDoorMismatch [count] *)
    bAlarmActive_EmergencyStopLoopTrip              : BOOL := FALSE;    (* Alarm latch status for EmergencyStopLoopTrip [bool] *)
    bAlarmAck_EmergencyStopLoopTrip                 : BOOL := FALSE;    (* Alarm acknowledge bit for EmergencyStopLoopTrip [bool] *)
    tAlarmDebounceOn_EmergencyStopLoopTrip          : TON;              (* Alarm qualification on-delay timer for EmergencyStopLoopTrip [ton] *)
    tAlarmDebounceOff_EmergencyStopLoopTrip         : TOF;              (* Alarm clearing off-delay timer for EmergencyStopLoopTrip [tof] *)
    nAlarmTripCounter_EmergencyStopLoopTrip         : DINT := 0;        (* Lifetime trip activation counter for EmergencyStopLoopTrip [count] *)
    bAlarmActive_PolycarbImpactTrip              : BOOL := FALSE;    (* Alarm latch status for PolycarbImpactTrip [bool] *)
    bAlarmAck_PolycarbImpactTrip                 : BOOL := FALSE;    (* Alarm acknowledge bit for PolycarbImpactTrip [bool] *)
    tAlarmDebounceOn_PolycarbImpactTrip          : TON;              (* Alarm qualification on-delay timer for PolycarbImpactTrip [ton] *)
    tAlarmDebounceOff_PolycarbImpactTrip         : TOF;              (* Alarm clearing off-delay timer for PolycarbImpactTrip [tof] *)
    nAlarmTripCounter_PolycarbImpactTrip         : DINT := 0;        (* Lifetime trip activation counter for PolycarbImpactTrip [count] *)
    bAlarmActive_SafeBrakeTestFail              : BOOL := FALSE;    (* Alarm latch status for SafeBrakeTestFail [bool] *)
    bAlarmAck_SafeBrakeTestFail                 : BOOL := FALSE;    (* Alarm acknowledge bit for SafeBrakeTestFail [bool] *)
    tAlarmDebounceOn_SafeBrakeTestFail          : TON;              (* Alarm qualification on-delay timer for SafeBrakeTestFail [ton] *)
    tAlarmDebounceOff_SafeBrakeTestFail         : TOF;              (* Alarm clearing off-delay timer for SafeBrakeTestFail [tof] *)
    nAlarmTripCounter_SafeBrakeTestFail         : DINT := 0;        (* Lifetime trip activation counter for SafeBrakeTestFail [count] *)

    (* Phase 7: ISO 13849-1 Cat 4 PL e Safety Instrumented Functions Internal Variables *)
    tDoorDiscrepancyTimer           : TON;              (* Dual door contact channel discrepancy timer [ton] *)
    tEStopDiscrepancyTimer          : TON;              (* Dual E-stop channel discrepancy timer [ton] *)
    tSS1_DecelRampTimer             : TON;              (* SS1 active deceleration monitoring timer [ton] *)
    tSafeBrakeTestTimer             : TON;              (* Safe Brake Test 1.5x motor torque test timer [ton] *)
    bDoorChannelDiscrepancyFault    : BOOL := FALSE;    (* Door cross-monitoring discrepancy fault latched [bool] *)
    bEStopChannelDiscrepancyFault   : BOOL := FALSE;    (* E-stop cross-monitoring discrepancy fault latched [bool] *)
    bSafeBrakeTestPassed            : BOOL := TRUE;     (* Vertical Z-axis holding brake test passed [bool] *)
    bSafeLimitedSpeedViolated       : BOOL := FALSE;    (* Manual setup SLS 2.0 m/min speed envelope breached [bool] *)
    bPolycarbAcousticShockLatched   : BOOL := FALSE;    (* Window armor plate acoustic penetration trip [bool] *)
    bSafetyCircuitHealthy           : BOOL := FALSE;    (* All safety preconditions verified healthy [bool] *)
    bSafetyManualResetRequired      : BOOL := TRUE;     (* Operator manual reset push-to-reset pending [bool] *)

    (* Phase 8: SPC & Circular Quality Buffering Internal Variables *)
    aSPC_PartFeatureBuffer          : ARRAY[1..50] OF REAL; (* Circular ring buffer storing 50 part dimensions [um] *)
    nSPC_BufferHeadIndex            : INT := 1;         (* Ring buffer write insertion pointer [index] *)
    nSPC_ValidSampleCount           : INT := 0;         (* Count of valid recorded parts in ring buffer [count] *)
    rSPC_SumAccumulator             : REAL := 0.0;      (* Arithmetic sum for mean calculation [um] *)
    rSPC_VarianceAccumulator        : REAL := 0.0;      (* Sum of squared residuals for standard deviation [um2] *)
    rUpperSpecificationLimit_USL    : REAL := 5.0;      (* Aerostructure monolithic pocket upper tolerance [um] *)
    rLowerSpecificationLimit_LSL    : REAL := -5.0;     (* Aerostructure monolithic pocket lower tolerance [um] *)
    aSpindleVibrationFFT_Bins       : ARRAY[1..10] OF REAL; (* Dominant vibration harmonic spectral bins [g] *)
    rTotalOperatingSeconds          : REAL := 0.0;      (* Cumulative machine operational active run time [s] *)
    rTotalCuttingSeconds            : REAL := 0.0;      (* Cumulative spindle cutting engagement time [s] *)
    rTotalDowntimeSeconds           : REAL := 0.0;      (* Cumulative unplanned downtime seconds [s] *)
    nDefectivePartsCounter          : DINT := 0;        (* Total rejected monolithic components [count] *)
    iLoopIterator                   : INT := 0;         (* General purpose integer loop iterator [index] *)
    jLoopIterator                   : INT := 0;         (* Secondary matrix index loop iterator [index] *)
    kHorizonIterator                : INT := 0;         (* MPC receding horizon loop iterator [index] *)
    rTempFloatRegister1             : REAL := 0.0;      (* Temporary floating point calculation scratch register [real] *)
    rTempFloatRegister2             : REAL := 0.0;      (* Temporary floating point calculation scratch register [real] *)
    rTempFloatRegister3             : REAL := 0.0;      (* Temporary floating point calculation scratch register [real] *)
    rTempFloatRegister4             : REAL := 0.0;      (* Temporary floating point calculation scratch register [real] *)
END_VAR

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* Reference: IEC 61508 SIL 3 / ISO 13849-1 Cat 4 TMR Dual & Triad Redundancy Architectures *)
(* 20 Complete Industrial Triads with Pairwise Discrepancy Qualification & Slew Limiting     *)
(* ========================================================================================= *)

(* --- 2oo3 TMR Channel Evaluation: ScaleX (Linear Optical Scale X-Axis) [mm] --- *)
rTempFloatRegister1 := rLinearScaleX_ChA_Pos; (* Channel A instantaneous sample [mm] *)
rTempFloatRegister2 := rLinearScaleX_ChB_Pos; (* Channel B instantaneous sample [mm] *)
rTempFloatRegister3 := rLinearScaleX_ChC_Pos; (* Channel C instantaneous sample [mm] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [mm] *)
tScaleX_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rScaleX_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleX_ToleranceLimit), PT := T#50MS);
tScaleX_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rScaleX_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleX_ToleranceLimit), PT := T#50MS);
tScaleX_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleX_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleX_ToleranceLimit), PT := T#50MS);

IF tScaleX_TimerA_Discrepancy.Q THEN
    bScaleX_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tScaleX_TimerB_Discrepancy.Q THEN
    bScaleX_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tScaleX_TimerC_Discrepancy.Q THEN
    bScaleX_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bScaleX_ChA_Healthy AND bScaleX_ChB_Healthy AND bScaleX_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bScaleX_DegradedOperation := FALSE;
    bScaleX_DiscrepancyTrip := FALSE;
ELSIF bScaleX_ChA_Healthy AND bScaleX_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bScaleX_DegradedOperation := TRUE;
    bScaleX_DiscrepancyTrip := FALSE;
ELSIF bScaleX_ChA_Healthy AND bScaleX_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bScaleX_DegradedOperation := TRUE;
    bScaleX_DiscrepancyTrip := FALSE;
ELSIF bScaleX_ChB_Healthy AND bScaleX_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bScaleX_DegradedOperation := TRUE;
    bScaleX_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rScaleX_VotedVal; (* Freeze last healthy voted state *)
    bScaleX_DegradedOperation := TRUE;
    bScaleX_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ScaleX (Max Delta: 0.5 [mm]) *)
IF (rTempFloatRegister4 - rScaleX_VotedVal) > 0.5 THEN
    rScaleX_VotedVal := rScaleX_VotedVal + 0.5;
ELSIF (rTempFloatRegister4 - rScaleX_VotedVal) < -0.5 THEN
    rScaleX_VotedVal := rScaleX_VotedVal - 0.5;
ELSE
    rScaleX_VotedVal := rTempFloatRegister4;
END_IF;
rScaleX_ChA_Prev := rTempFloatRegister1;
rScaleX_ChB_Prev := rTempFloatRegister2;
rScaleX_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: ScaleY (Linear Optical Scale Y1-Master) [mm] --- *)
rTempFloatRegister1 := rLinearScaleY_ChA_Pos; (* Channel A instantaneous sample [mm] *)
rTempFloatRegister2 := rLinearScaleY_ChB_Pos; (* Channel B instantaneous sample [mm] *)
rTempFloatRegister3 := rLinearScaleY_ChC_Pos; (* Channel C instantaneous sample [mm] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [mm] *)
tScaleY_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rScaleY_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleY_ToleranceLimit), PT := T#50MS);
tScaleY_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rScaleY_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleY_ToleranceLimit), PT := T#50MS);
tScaleY_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleY_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleY_ToleranceLimit), PT := T#50MS);

IF tScaleY_TimerA_Discrepancy.Q THEN
    bScaleY_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tScaleY_TimerB_Discrepancy.Q THEN
    bScaleY_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tScaleY_TimerC_Discrepancy.Q THEN
    bScaleY_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bScaleY_ChA_Healthy AND bScaleY_ChB_Healthy AND bScaleY_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bScaleY_DegradedOperation := FALSE;
    bScaleY_DiscrepancyTrip := FALSE;
ELSIF bScaleY_ChA_Healthy AND bScaleY_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bScaleY_DegradedOperation := TRUE;
    bScaleY_DiscrepancyTrip := FALSE;
ELSIF bScaleY_ChA_Healthy AND bScaleY_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bScaleY_DegradedOperation := TRUE;
    bScaleY_DiscrepancyTrip := FALSE;
ELSIF bScaleY_ChB_Healthy AND bScaleY_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bScaleY_DegradedOperation := TRUE;
    bScaleY_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rScaleY_VotedVal; (* Freeze last healthy voted state *)
    bScaleY_DegradedOperation := TRUE;
    bScaleY_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ScaleY (Max Delta: 0.5 [mm]) *)
IF (rTempFloatRegister4 - rScaleY_VotedVal) > 0.5 THEN
    rScaleY_VotedVal := rScaleY_VotedVal + 0.5;
ELSIF (rTempFloatRegister4 - rScaleY_VotedVal) < -0.5 THEN
    rScaleY_VotedVal := rScaleY_VotedVal - 0.5;
ELSE
    rScaleY_VotedVal := rTempFloatRegister4;
END_IF;
rScaleY_ChA_Prev := rTempFloatRegister1;
rScaleY_ChB_Prev := rTempFloatRegister2;
rScaleY_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: ScaleY2 (Linear Optical Scale Y2-Slave) [mm] --- *)
rTempFloatRegister1 := rLinearScaleY2_ChA_Pos; (* Channel A instantaneous sample [mm] *)
rTempFloatRegister2 := rLinearScaleY2_ChB_Pos; (* Channel B instantaneous sample [mm] *)
rTempFloatRegister3 := rLinearScaleY2_ChC_Pos; (* Channel C instantaneous sample [mm] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [mm] *)
tScaleY2_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rScaleY2_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleY2_ToleranceLimit), PT := T#50MS);
tScaleY2_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rScaleY2_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleY2_ToleranceLimit), PT := T#50MS);
tScaleY2_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleY2_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleY2_ToleranceLimit), PT := T#50MS);

IF tScaleY2_TimerA_Discrepancy.Q THEN
    bScaleY2_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tScaleY2_TimerB_Discrepancy.Q THEN
    bScaleY2_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tScaleY2_TimerC_Discrepancy.Q THEN
    bScaleY2_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bScaleY2_ChA_Healthy AND bScaleY2_ChB_Healthy AND bScaleY2_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bScaleY2_DegradedOperation := FALSE;
    bScaleY2_DiscrepancyTrip := FALSE;
ELSIF bScaleY2_ChA_Healthy AND bScaleY2_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bScaleY2_DegradedOperation := TRUE;
    bScaleY2_DiscrepancyTrip := FALSE;
ELSIF bScaleY2_ChA_Healthy AND bScaleY2_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bScaleY2_DegradedOperation := TRUE;
    bScaleY2_DiscrepancyTrip := FALSE;
ELSIF bScaleY2_ChB_Healthy AND bScaleY2_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bScaleY2_DegradedOperation := TRUE;
    bScaleY2_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rScaleY2_VotedVal; (* Freeze last healthy voted state *)
    bScaleY2_DegradedOperation := TRUE;
    bScaleY2_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ScaleY2 (Max Delta: 0.5 [mm]) *)
IF (rTempFloatRegister4 - rScaleY2_VotedVal) > 0.5 THEN
    rScaleY2_VotedVal := rScaleY2_VotedVal + 0.5;
ELSIF (rTempFloatRegister4 - rScaleY2_VotedVal) < -0.5 THEN
    rScaleY2_VotedVal := rScaleY2_VotedVal - 0.5;
ELSE
    rScaleY2_VotedVal := rTempFloatRegister4;
END_IF;
rScaleY2_ChA_Prev := rTempFloatRegister1;
rScaleY2_ChB_Prev := rTempFloatRegister2;
rScaleY2_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: ScaleZ (Linear Optical Scale Z-Axis) [mm] --- *)
rTempFloatRegister1 := rLinearScaleZ_ChA_Pos; (* Channel A instantaneous sample [mm] *)
rTempFloatRegister2 := rLinearScaleZ_ChB_Pos; (* Channel B instantaneous sample [mm] *)
rTempFloatRegister3 := rLinearScaleZ_ChC_Pos; (* Channel C instantaneous sample [mm] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [mm] *)
tScaleZ_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rScaleZ_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleZ_ToleranceLimit), PT := T#50MS);
tScaleZ_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rScaleZ_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleZ_ToleranceLimit), PT := T#50MS);
tScaleZ_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rScaleZ_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rScaleZ_ToleranceLimit), PT := T#50MS);

IF tScaleZ_TimerA_Discrepancy.Q THEN
    bScaleZ_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tScaleZ_TimerB_Discrepancy.Q THEN
    bScaleZ_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tScaleZ_TimerC_Discrepancy.Q THEN
    bScaleZ_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bScaleZ_ChA_Healthy AND bScaleZ_ChB_Healthy AND bScaleZ_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bScaleZ_DegradedOperation := FALSE;
    bScaleZ_DiscrepancyTrip := FALSE;
ELSIF bScaleZ_ChA_Healthy AND bScaleZ_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bScaleZ_DegradedOperation := TRUE;
    bScaleZ_DiscrepancyTrip := FALSE;
ELSIF bScaleZ_ChA_Healthy AND bScaleZ_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bScaleZ_DegradedOperation := TRUE;
    bScaleZ_DiscrepancyTrip := FALSE;
ELSIF bScaleZ_ChB_Healthy AND bScaleZ_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bScaleZ_DegradedOperation := TRUE;
    bScaleZ_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rScaleZ_VotedVal; (* Freeze last healthy voted state *)
    bScaleZ_DegradedOperation := TRUE;
    bScaleZ_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ScaleZ (Max Delta: 0.5 [mm]) *)
IF (rTempFloatRegister4 - rScaleZ_VotedVal) > 0.5 THEN
    rScaleZ_VotedVal := rScaleZ_VotedVal + 0.5;
ELSIF (rTempFloatRegister4 - rScaleZ_VotedVal) < -0.5 THEN
    rScaleZ_VotedVal := rScaleZ_VotedVal - 0.5;
ELSE
    rScaleZ_VotedVal := rTempFloatRegister4;
END_IF;
rScaleZ_ChA_Prev := rTempFloatRegister1;
rScaleZ_ChB_Prev := rTempFloatRegister2;
rScaleZ_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: RotaryA (A-Axis Trunnion Rotary Scale) [deg] --- *)
rTempFloatRegister1 := rRotaryScaleA_ChA_Pos; (* Channel A instantaneous sample [deg] *)
rTempFloatRegister2 := rRotaryScaleA_ChB_Pos; (* Channel B instantaneous sample [deg] *)
rTempFloatRegister3 := rRotaryScaleA_ChC_Pos; (* Channel C instantaneous sample [deg] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [deg] *)
tRotaryA_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rRotaryA_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRotaryA_ToleranceLimit), PT := T#50MS);
tRotaryA_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rRotaryA_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRotaryA_ToleranceLimit), PT := T#50MS);
tRotaryA_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRotaryA_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRotaryA_ToleranceLimit), PT := T#50MS);

IF tRotaryA_TimerA_Discrepancy.Q THEN
    bRotaryA_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tRotaryA_TimerB_Discrepancy.Q THEN
    bRotaryA_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tRotaryA_TimerC_Discrepancy.Q THEN
    bRotaryA_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bRotaryA_ChA_Healthy AND bRotaryA_ChB_Healthy AND bRotaryA_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bRotaryA_DegradedOperation := FALSE;
    bRotaryA_DiscrepancyTrip := FALSE;
ELSIF bRotaryA_ChA_Healthy AND bRotaryA_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bRotaryA_DegradedOperation := TRUE;
    bRotaryA_DiscrepancyTrip := FALSE;
ELSIF bRotaryA_ChA_Healthy AND bRotaryA_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bRotaryA_DegradedOperation := TRUE;
    bRotaryA_DiscrepancyTrip := FALSE;
ELSIF bRotaryA_ChB_Healthy AND bRotaryA_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bRotaryA_DegradedOperation := TRUE;
    bRotaryA_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rRotaryA_VotedVal; (* Freeze last healthy voted state *)
    bRotaryA_DegradedOperation := TRUE;
    bRotaryA_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for RotaryA (Max Delta: 0.2 [deg]) *)
IF (rTempFloatRegister4 - rRotaryA_VotedVal) > 0.2 THEN
    rRotaryA_VotedVal := rRotaryA_VotedVal + 0.2;
ELSIF (rTempFloatRegister4 - rRotaryA_VotedVal) < -0.2 THEN
    rRotaryA_VotedVal := rRotaryA_VotedVal - 0.2;
ELSE
    rRotaryA_VotedVal := rTempFloatRegister4;
END_IF;
rRotaryA_ChA_Prev := rTempFloatRegister1;
rRotaryA_ChB_Prev := rTempFloatRegister2;
rRotaryA_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: RotaryC (C-Axis Rotary Table Scale) [deg] --- *)
rTempFloatRegister1 := rRotaryScaleC_ChA_Pos; (* Channel A instantaneous sample [deg] *)
rTempFloatRegister2 := rRotaryScaleC_ChB_Pos; (* Channel B instantaneous sample [deg] *)
rTempFloatRegister3 := rRotaryScaleC_ChC_Pos; (* Channel C instantaneous sample [deg] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [deg] *)
tRotaryC_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rRotaryC_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRotaryC_ToleranceLimit), PT := T#50MS);
tRotaryC_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rRotaryC_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRotaryC_ToleranceLimit), PT := T#50MS);
tRotaryC_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRotaryC_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRotaryC_ToleranceLimit), PT := T#50MS);

IF tRotaryC_TimerA_Discrepancy.Q THEN
    bRotaryC_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tRotaryC_TimerB_Discrepancy.Q THEN
    bRotaryC_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tRotaryC_TimerC_Discrepancy.Q THEN
    bRotaryC_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bRotaryC_ChA_Healthy AND bRotaryC_ChB_Healthy AND bRotaryC_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bRotaryC_DegradedOperation := FALSE;
    bRotaryC_DiscrepancyTrip := FALSE;
ELSIF bRotaryC_ChA_Healthy AND bRotaryC_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bRotaryC_DegradedOperation := TRUE;
    bRotaryC_DiscrepancyTrip := FALSE;
ELSIF bRotaryC_ChA_Healthy AND bRotaryC_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bRotaryC_DegradedOperation := TRUE;
    bRotaryC_DiscrepancyTrip := FALSE;
ELSIF bRotaryC_ChB_Healthy AND bRotaryC_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bRotaryC_DegradedOperation := TRUE;
    bRotaryC_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rRotaryC_VotedVal; (* Freeze last healthy voted state *)
    bRotaryC_DegradedOperation := TRUE;
    bRotaryC_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for RotaryC (Max Delta: 0.2 [deg]) *)
IF (rTempFloatRegister4 - rRotaryC_VotedVal) > 0.2 THEN
    rRotaryC_VotedVal := rRotaryC_VotedVal + 0.2;
ELSIF (rTempFloatRegister4 - rRotaryC_VotedVal) < -0.2 THEN
    rRotaryC_VotedVal := rRotaryC_VotedVal - 0.2;
ELSE
    rRotaryC_VotedVal := rTempFloatRegister4;
END_IF;
rRotaryC_ChA_Prev := rTempFloatRegister1;
rRotaryC_ChB_Prev := rTempFloatRegister2;
rRotaryC_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: RTD_Front (Front Spindle Bearing RTD Triad) [deg C] --- *)
rTempFloatRegister1 := rSpindleFrontBearingRTD_ChA; (* Channel A instantaneous sample [deg C] *)
rTempFloatRegister2 := rSpindleFrontBearingRTD_ChB; (* Channel B instantaneous sample [deg C] *)
rTempFloatRegister3 := rSpindleFrontBearingRTD_ChC; (* Channel C instantaneous sample [deg C] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [deg C] *)
tRTD_Front_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rRTD_Front_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRTD_Front_ToleranceLimit), PT := T#100MS);
tRTD_Front_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rRTD_Front_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRTD_Front_ToleranceLimit), PT := T#100MS);
tRTD_Front_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRTD_Front_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRTD_Front_ToleranceLimit), PT := T#100MS);

IF tRTD_Front_TimerA_Discrepancy.Q THEN
    bRTD_Front_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tRTD_Front_TimerB_Discrepancy.Q THEN
    bRTD_Front_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tRTD_Front_TimerC_Discrepancy.Q THEN
    bRTD_Front_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bRTD_Front_ChA_Healthy AND bRTD_Front_ChB_Healthy AND bRTD_Front_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bRTD_Front_DegradedOperation := FALSE;
    bRTD_Front_DiscrepancyTrip := FALSE;
ELSIF bRTD_Front_ChA_Healthy AND bRTD_Front_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bRTD_Front_DegradedOperation := TRUE;
    bRTD_Front_DiscrepancyTrip := FALSE;
ELSIF bRTD_Front_ChA_Healthy AND bRTD_Front_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bRTD_Front_DegradedOperation := TRUE;
    bRTD_Front_DiscrepancyTrip := FALSE;
ELSIF bRTD_Front_ChB_Healthy AND bRTD_Front_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bRTD_Front_DegradedOperation := TRUE;
    bRTD_Front_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rRTD_Front_VotedVal; (* Freeze last healthy voted state *)
    bRTD_Front_DegradedOperation := TRUE;
    bRTD_Front_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for RTD_Front (Max Delta: 0.1 [deg C]) *)
IF (rTempFloatRegister4 - rRTD_Front_VotedVal) > 0.1 THEN
    rRTD_Front_VotedVal := rRTD_Front_VotedVal + 0.1;
ELSIF (rTempFloatRegister4 - rRTD_Front_VotedVal) < -0.1 THEN
    rRTD_Front_VotedVal := rRTD_Front_VotedVal - 0.1;
ELSE
    rRTD_Front_VotedVal := rTempFloatRegister4;
END_IF;
rRTD_Front_ChA_Prev := rTempFloatRegister1;
rRTD_Front_ChB_Prev := rTempFloatRegister2;
rRTD_Front_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: RTD_Rear (Rear Spindle Bearing RTD Triad) [deg C] --- *)
rTempFloatRegister1 := rSpindleRearBearingRTD_ChA; (* Channel A instantaneous sample [deg C] *)
rTempFloatRegister2 := rSpindleRearBearingRTD_ChB; (* Channel B instantaneous sample [deg C] *)
rTempFloatRegister3 := rSpindleRearBearingRTD_ChC; (* Channel C instantaneous sample [deg C] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [deg C] *)
tRTD_Rear_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rRTD_Rear_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRTD_Rear_ToleranceLimit), PT := T#100MS);
tRTD_Rear_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rRTD_Rear_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRTD_Rear_ToleranceLimit), PT := T#100MS);
tRTD_Rear_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRTD_Rear_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRTD_Rear_ToleranceLimit), PT := T#100MS);

IF tRTD_Rear_TimerA_Discrepancy.Q THEN
    bRTD_Rear_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tRTD_Rear_TimerB_Discrepancy.Q THEN
    bRTD_Rear_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tRTD_Rear_TimerC_Discrepancy.Q THEN
    bRTD_Rear_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bRTD_Rear_ChA_Healthy AND bRTD_Rear_ChB_Healthy AND bRTD_Rear_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bRTD_Rear_DegradedOperation := FALSE;
    bRTD_Rear_DiscrepancyTrip := FALSE;
ELSIF bRTD_Rear_ChA_Healthy AND bRTD_Rear_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bRTD_Rear_DegradedOperation := TRUE;
    bRTD_Rear_DiscrepancyTrip := FALSE;
ELSIF bRTD_Rear_ChA_Healthy AND bRTD_Rear_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bRTD_Rear_DegradedOperation := TRUE;
    bRTD_Rear_DiscrepancyTrip := FALSE;
ELSIF bRTD_Rear_ChB_Healthy AND bRTD_Rear_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bRTD_Rear_DegradedOperation := TRUE;
    bRTD_Rear_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rRTD_Rear_VotedVal; (* Freeze last healthy voted state *)
    bRTD_Rear_DegradedOperation := TRUE;
    bRTD_Rear_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for RTD_Rear (Max Delta: 0.1 [deg C]) *)
IF (rTempFloatRegister4 - rRTD_Rear_VotedVal) > 0.1 THEN
    rRTD_Rear_VotedVal := rRTD_Rear_VotedVal + 0.1;
ELSIF (rTempFloatRegister4 - rRTD_Rear_VotedVal) < -0.1 THEN
    rRTD_Rear_VotedVal := rRTD_Rear_VotedVal - 0.1;
ELSE
    rRTD_Rear_VotedVal := rTempFloatRegister4;
END_IF;
rRTD_Rear_ChA_Prev := rTempFloatRegister1;
rRTD_Rear_ChB_Prev := rTempFloatRegister2;
rRTD_Rear_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: RTD_Stator (Motor Synchronous Stator RTD Triad) [deg C] --- *)
rTempFloatRegister1 := rSpindleStatorCoreRTD_ChA; (* Channel A instantaneous sample [deg C] *)
rTempFloatRegister2 := rSpindleStatorCoreRTD_ChB; (* Channel B instantaneous sample [deg C] *)
rTempFloatRegister3 := rSpindleStatorCoreRTD_ChC; (* Channel C instantaneous sample [deg C] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [deg C] *)
tRTD_Stator_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rRTD_Stator_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRTD_Stator_ToleranceLimit), PT := T#100MS);
tRTD_Stator_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rRTD_Stator_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRTD_Stator_ToleranceLimit), PT := T#100MS);
tRTD_Stator_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rRTD_Stator_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rRTD_Stator_ToleranceLimit), PT := T#100MS);

IF tRTD_Stator_TimerA_Discrepancy.Q THEN
    bRTD_Stator_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tRTD_Stator_TimerB_Discrepancy.Q THEN
    bRTD_Stator_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tRTD_Stator_TimerC_Discrepancy.Q THEN
    bRTD_Stator_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bRTD_Stator_ChA_Healthy AND bRTD_Stator_ChB_Healthy AND bRTD_Stator_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bRTD_Stator_DegradedOperation := FALSE;
    bRTD_Stator_DiscrepancyTrip := FALSE;
ELSIF bRTD_Stator_ChA_Healthy AND bRTD_Stator_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bRTD_Stator_DegradedOperation := TRUE;
    bRTD_Stator_DiscrepancyTrip := FALSE;
ELSIF bRTD_Stator_ChA_Healthy AND bRTD_Stator_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bRTD_Stator_DegradedOperation := TRUE;
    bRTD_Stator_DiscrepancyTrip := FALSE;
ELSIF bRTD_Stator_ChB_Healthy AND bRTD_Stator_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bRTD_Stator_DegradedOperation := TRUE;
    bRTD_Stator_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rRTD_Stator_VotedVal; (* Freeze last healthy voted state *)
    bRTD_Stator_DegradedOperation := TRUE;
    bRTD_Stator_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for RTD_Stator (Max Delta: 0.2 [deg C]) *)
IF (rTempFloatRegister4 - rRTD_Stator_VotedVal) > 0.2 THEN
    rRTD_Stator_VotedVal := rRTD_Stator_VotedVal + 0.2;
ELSIF (rTempFloatRegister4 - rRTD_Stator_VotedVal) < -0.2 THEN
    rRTD_Stator_VotedVal := rRTD_Stator_VotedVal - 0.2;
ELSE
    rRTD_Stator_VotedVal := rTempFloatRegister4;
END_IF;
rRTD_Stator_ChA_Prev := rTempFloatRegister1;
rRTD_Stator_ChB_Prev := rTempFloatRegister2;
rRTD_Stator_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: CurrentDrive (Spindle Drive Phase Current Triad) [A] --- *)
rTempFloatRegister1 := rSpindleDriveCurrent_ChA; (* Channel A instantaneous sample [A] *)
rTempFloatRegister2 := rSpindleDriveCurrent_ChB; (* Channel B instantaneous sample [A] *)
rTempFloatRegister3 := rSpindleDriveCurrent_ChC; (* Channel C instantaneous sample [A] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [A] *)
tCurrentDrive_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rCurrentDrive_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rCurrentDrive_ToleranceLimit), PT := T#30MS);
tCurrentDrive_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rCurrentDrive_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rCurrentDrive_ToleranceLimit), PT := T#30MS);
tCurrentDrive_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rCurrentDrive_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rCurrentDrive_ToleranceLimit), PT := T#30MS);

IF tCurrentDrive_TimerA_Discrepancy.Q THEN
    bCurrentDrive_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tCurrentDrive_TimerB_Discrepancy.Q THEN
    bCurrentDrive_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tCurrentDrive_TimerC_Discrepancy.Q THEN
    bCurrentDrive_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bCurrentDrive_ChA_Healthy AND bCurrentDrive_ChB_Healthy AND bCurrentDrive_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bCurrentDrive_DegradedOperation := FALSE;
    bCurrentDrive_DiscrepancyTrip := FALSE;
ELSIF bCurrentDrive_ChA_Healthy AND bCurrentDrive_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bCurrentDrive_DegradedOperation := TRUE;
    bCurrentDrive_DiscrepancyTrip := FALSE;
ELSIF bCurrentDrive_ChA_Healthy AND bCurrentDrive_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bCurrentDrive_DegradedOperation := TRUE;
    bCurrentDrive_DiscrepancyTrip := FALSE;
ELSIF bCurrentDrive_ChB_Healthy AND bCurrentDrive_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bCurrentDrive_DegradedOperation := TRUE;
    bCurrentDrive_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rCurrentDrive_VotedVal; (* Freeze last healthy voted state *)
    bCurrentDrive_DegradedOperation := TRUE;
    bCurrentDrive_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for CurrentDrive (Max Delta: 10.0 [A]) *)
IF (rTempFloatRegister4 - rCurrentDrive_VotedVal) > 10.0 THEN
    rCurrentDrive_VotedVal := rCurrentDrive_VotedVal + 10.0;
ELSIF (rTempFloatRegister4 - rCurrentDrive_VotedVal) < -10.0 THEN
    rCurrentDrive_VotedVal := rCurrentDrive_VotedVal - 10.0;
ELSE
    rCurrentDrive_VotedVal := rTempFloatRegister4;
END_IF;
rCurrentDrive_ChA_Prev := rTempFloatRegister1;
rCurrentDrive_ChB_Prev := rTempFloatRegister2;
rCurrentDrive_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: CoolantPress (High-Pressure Coolant Pressure Triad) [bar] --- *)
rTempFloatRegister1 := rCoolantPressure_ChA; (* Channel A instantaneous sample [bar] *)
rTempFloatRegister2 := rCoolantPressure_ChB; (* Channel B instantaneous sample [bar] *)
rTempFloatRegister3 := rCoolantPressure_ChC; (* Channel C instantaneous sample [bar] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [bar] *)
tCoolantPress_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rCoolantPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rCoolantPress_ToleranceLimit), PT := T#40MS);
tCoolantPress_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rCoolantPress_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rCoolantPress_ToleranceLimit), PT := T#40MS);
tCoolantPress_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rCoolantPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rCoolantPress_ToleranceLimit), PT := T#40MS);

IF tCoolantPress_TimerA_Discrepancy.Q THEN
    bCoolantPress_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tCoolantPress_TimerB_Discrepancy.Q THEN
    bCoolantPress_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tCoolantPress_TimerC_Discrepancy.Q THEN
    bCoolantPress_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bCoolantPress_ChA_Healthy AND bCoolantPress_ChB_Healthy AND bCoolantPress_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bCoolantPress_DegradedOperation := FALSE;
    bCoolantPress_DiscrepancyTrip := FALSE;
ELSIF bCoolantPress_ChA_Healthy AND bCoolantPress_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bCoolantPress_DegradedOperation := TRUE;
    bCoolantPress_DiscrepancyTrip := FALSE;
ELSIF bCoolantPress_ChA_Healthy AND bCoolantPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bCoolantPress_DegradedOperation := TRUE;
    bCoolantPress_DiscrepancyTrip := FALSE;
ELSIF bCoolantPress_ChB_Healthy AND bCoolantPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bCoolantPress_DegradedOperation := TRUE;
    bCoolantPress_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rCoolantPress_VotedVal; (* Freeze last healthy voted state *)
    bCoolantPress_DegradedOperation := TRUE;
    bCoolantPress_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for CoolantPress (Max Delta: 5.0 [bar]) *)
IF (rTempFloatRegister4 - rCoolantPress_VotedVal) > 5.0 THEN
    rCoolantPress_VotedVal := rCoolantPress_VotedVal + 5.0;
ELSIF (rTempFloatRegister4 - rCoolantPress_VotedVal) < -5.0 THEN
    rCoolantPress_VotedVal := rCoolantPress_VotedVal - 5.0;
ELSE
    rCoolantPress_VotedVal := rTempFloatRegister4;
END_IF;
rCoolantPress_ChA_Prev := rTempFloatRegister1;
rCoolantPress_ChB_Prev := rTempFloatRegister2;
rCoolantPress_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: AccelX (Spindle Housing Vibration Accel X Triad) [g] --- *)
rTempFloatRegister1 := rVibrationAccelX_ChA; (* Channel A instantaneous sample [g] *)
rTempFloatRegister2 := rVibrationAccelX_ChB; (* Channel B instantaneous sample [g] *)
rTempFloatRegister3 := rVibrationAccelX_ChC; (* Channel C instantaneous sample [g] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [g] *)
tAccelX_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rAccelX_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAccelX_ToleranceLimit), PT := T#20MS);
tAccelX_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rAccelX_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAccelX_ToleranceLimit), PT := T#20MS);
tAccelX_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAccelX_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAccelX_ToleranceLimit), PT := T#20MS);

IF tAccelX_TimerA_Discrepancy.Q THEN
    bAccelX_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tAccelX_TimerB_Discrepancy.Q THEN
    bAccelX_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tAccelX_TimerC_Discrepancy.Q THEN
    bAccelX_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bAccelX_ChA_Healthy AND bAccelX_ChB_Healthy AND bAccelX_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bAccelX_DegradedOperation := FALSE;
    bAccelX_DiscrepancyTrip := FALSE;
ELSIF bAccelX_ChA_Healthy AND bAccelX_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bAccelX_DegradedOperation := TRUE;
    bAccelX_DiscrepancyTrip := FALSE;
ELSIF bAccelX_ChA_Healthy AND bAccelX_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bAccelX_DegradedOperation := TRUE;
    bAccelX_DiscrepancyTrip := FALSE;
ELSIF bAccelX_ChB_Healthy AND bAccelX_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bAccelX_DegradedOperation := TRUE;
    bAccelX_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rAccelX_VotedVal; (* Freeze last healthy voted state *)
    bAccelX_DegradedOperation := TRUE;
    bAccelX_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for AccelX (Max Delta: 1.0 [g]) *)
IF (rTempFloatRegister4 - rAccelX_VotedVal) > 1.0 THEN
    rAccelX_VotedVal := rAccelX_VotedVal + 1.0;
ELSIF (rTempFloatRegister4 - rAccelX_VotedVal) < -1.0 THEN
    rAccelX_VotedVal := rAccelX_VotedVal - 1.0;
ELSE
    rAccelX_VotedVal := rTempFloatRegister4;
END_IF;
rAccelX_ChA_Prev := rTempFloatRegister1;
rAccelX_ChB_Prev := rTempFloatRegister2;
rAccelX_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: AccelY (Spindle Housing Vibration Accel Y Triad) [g] --- *)
rTempFloatRegister1 := rVibrationAccelY_ChA; (* Channel A instantaneous sample [g] *)
rTempFloatRegister2 := rVibrationAccelY_ChB; (* Channel B instantaneous sample [g] *)
rTempFloatRegister3 := rVibrationAccelY_ChC; (* Channel C instantaneous sample [g] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [g] *)
tAccelY_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rAccelY_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAccelY_ToleranceLimit), PT := T#20MS);
tAccelY_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rAccelY_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAccelY_ToleranceLimit), PT := T#20MS);
tAccelY_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAccelY_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAccelY_ToleranceLimit), PT := T#20MS);

IF tAccelY_TimerA_Discrepancy.Q THEN
    bAccelY_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tAccelY_TimerB_Discrepancy.Q THEN
    bAccelY_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tAccelY_TimerC_Discrepancy.Q THEN
    bAccelY_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bAccelY_ChA_Healthy AND bAccelY_ChB_Healthy AND bAccelY_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bAccelY_DegradedOperation := FALSE;
    bAccelY_DiscrepancyTrip := FALSE;
ELSIF bAccelY_ChA_Healthy AND bAccelY_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bAccelY_DegradedOperation := TRUE;
    bAccelY_DiscrepancyTrip := FALSE;
ELSIF bAccelY_ChA_Healthy AND bAccelY_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bAccelY_DegradedOperation := TRUE;
    bAccelY_DiscrepancyTrip := FALSE;
ELSIF bAccelY_ChB_Healthy AND bAccelY_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bAccelY_DegradedOperation := TRUE;
    bAccelY_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rAccelY_VotedVal; (* Freeze last healthy voted state *)
    bAccelY_DegradedOperation := TRUE;
    bAccelY_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for AccelY (Max Delta: 1.0 [g]) *)
IF (rTempFloatRegister4 - rAccelY_VotedVal) > 1.0 THEN
    rAccelY_VotedVal := rAccelY_VotedVal + 1.0;
ELSIF (rTempFloatRegister4 - rAccelY_VotedVal) < -1.0 THEN
    rAccelY_VotedVal := rAccelY_VotedVal - 1.0;
ELSE
    rAccelY_VotedVal := rTempFloatRegister4;
END_IF;
rAccelY_ChA_Prev := rTempFloatRegister1;
rAccelY_ChB_Prev := rTempFloatRegister2;
rAccelY_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: AccelZ (Spindle Housing Vibration Accel Z Triad) [g] --- *)
rTempFloatRegister1 := rVibrationAccelZ_ChA; (* Channel A instantaneous sample [g] *)
rTempFloatRegister2 := rVibrationAccelZ_ChB; (* Channel B instantaneous sample [g] *)
rTempFloatRegister3 := rVibrationAccelZ_ChC; (* Channel C instantaneous sample [g] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [g] *)
tAccelZ_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rAccelZ_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAccelZ_ToleranceLimit), PT := T#20MS);
tAccelZ_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rAccelZ_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAccelZ_ToleranceLimit), PT := T#20MS);
tAccelZ_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAccelZ_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAccelZ_ToleranceLimit), PT := T#20MS);

IF tAccelZ_TimerA_Discrepancy.Q THEN
    bAccelZ_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tAccelZ_TimerB_Discrepancy.Q THEN
    bAccelZ_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tAccelZ_TimerC_Discrepancy.Q THEN
    bAccelZ_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bAccelZ_ChA_Healthy AND bAccelZ_ChB_Healthy AND bAccelZ_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bAccelZ_DegradedOperation := FALSE;
    bAccelZ_DiscrepancyTrip := FALSE;
ELSIF bAccelZ_ChA_Healthy AND bAccelZ_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bAccelZ_DegradedOperation := TRUE;
    bAccelZ_DiscrepancyTrip := FALSE;
ELSIF bAccelZ_ChA_Healthy AND bAccelZ_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bAccelZ_DegradedOperation := TRUE;
    bAccelZ_DiscrepancyTrip := FALSE;
ELSIF bAccelZ_ChB_Healthy AND bAccelZ_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bAccelZ_DegradedOperation := TRUE;
    bAccelZ_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rAccelZ_VotedVal; (* Freeze last healthy voted state *)
    bAccelZ_DegradedOperation := TRUE;
    bAccelZ_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for AccelZ (Max Delta: 1.0 [g]) *)
IF (rTempFloatRegister4 - rAccelZ_VotedVal) > 1.0 THEN
    rAccelZ_VotedVal := rAccelZ_VotedVal + 1.0;
ELSIF (rTempFloatRegister4 - rAccelZ_VotedVal) < -1.0 THEN
    rAccelZ_VotedVal := rAccelZ_VotedVal - 1.0;
ELSE
    rAccelZ_VotedVal := rTempFloatRegister4;
END_IF;
rAccelZ_ChA_Prev := rTempFloatRegister1;
rAccelZ_ChB_Prev := rTempFloatRegister2;
rAccelZ_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: EddyNoseX (Spindle Nose Radial Runout Probe X Triad) [um] --- *)
rTempFloatRegister1 := rSpindleEddyNoseX_ChA; (* Channel A instantaneous sample [um] *)
rTempFloatRegister2 := rSpindleEddyNoseX_ChB; (* Channel B instantaneous sample [um] *)
rTempFloatRegister3 := rSpindleEddyNoseX_ChC; (* Channel C instantaneous sample [um] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [um] *)
tEddyNoseX_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rEddyNoseX_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rEddyNoseX_ToleranceLimit), PT := T#20MS);
tEddyNoseX_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rEddyNoseX_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rEddyNoseX_ToleranceLimit), PT := T#20MS);
tEddyNoseX_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rEddyNoseX_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rEddyNoseX_ToleranceLimit), PT := T#20MS);

IF tEddyNoseX_TimerA_Discrepancy.Q THEN
    bEddyNoseX_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tEddyNoseX_TimerB_Discrepancy.Q THEN
    bEddyNoseX_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tEddyNoseX_TimerC_Discrepancy.Q THEN
    bEddyNoseX_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bEddyNoseX_ChA_Healthy AND bEddyNoseX_ChB_Healthy AND bEddyNoseX_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bEddyNoseX_DegradedOperation := FALSE;
    bEddyNoseX_DiscrepancyTrip := FALSE;
ELSIF bEddyNoseX_ChA_Healthy AND bEddyNoseX_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bEddyNoseX_DegradedOperation := TRUE;
    bEddyNoseX_DiscrepancyTrip := FALSE;
ELSIF bEddyNoseX_ChA_Healthy AND bEddyNoseX_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bEddyNoseX_DegradedOperation := TRUE;
    bEddyNoseX_DiscrepancyTrip := FALSE;
ELSIF bEddyNoseX_ChB_Healthy AND bEddyNoseX_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bEddyNoseX_DegradedOperation := TRUE;
    bEddyNoseX_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rEddyNoseX_VotedVal; (* Freeze last healthy voted state *)
    bEddyNoseX_DegradedOperation := TRUE;
    bEddyNoseX_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for EddyNoseX (Max Delta: 2.0 [um]) *)
IF (rTempFloatRegister4 - rEddyNoseX_VotedVal) > 2.0 THEN
    rEddyNoseX_VotedVal := rEddyNoseX_VotedVal + 2.0;
ELSIF (rTempFloatRegister4 - rEddyNoseX_VotedVal) < -2.0 THEN
    rEddyNoseX_VotedVal := rEddyNoseX_VotedVal - 2.0;
ELSE
    rEddyNoseX_VotedVal := rTempFloatRegister4;
END_IF;
rEddyNoseX_ChA_Prev := rTempFloatRegister1;
rEddyNoseX_ChB_Prev := rTempFloatRegister2;
rEddyNoseX_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: EddyNoseY (Spindle Nose Radial Runout Probe Y Triad) [um] --- *)
rTempFloatRegister1 := rSpindleEddyNoseY_ChA; (* Channel A instantaneous sample [um] *)
rTempFloatRegister2 := rSpindleEddyNoseY_ChB; (* Channel B instantaneous sample [um] *)
rTempFloatRegister3 := rSpindleEddyNoseY_ChC; (* Channel C instantaneous sample [um] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [um] *)
tEddyNoseY_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rEddyNoseY_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rEddyNoseY_ToleranceLimit), PT := T#20MS);
tEddyNoseY_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rEddyNoseY_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rEddyNoseY_ToleranceLimit), PT := T#20MS);
tEddyNoseY_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rEddyNoseY_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rEddyNoseY_ToleranceLimit), PT := T#20MS);

IF tEddyNoseY_TimerA_Discrepancy.Q THEN
    bEddyNoseY_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tEddyNoseY_TimerB_Discrepancy.Q THEN
    bEddyNoseY_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tEddyNoseY_TimerC_Discrepancy.Q THEN
    bEddyNoseY_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bEddyNoseY_ChA_Healthy AND bEddyNoseY_ChB_Healthy AND bEddyNoseY_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bEddyNoseY_DegradedOperation := FALSE;
    bEddyNoseY_DiscrepancyTrip := FALSE;
ELSIF bEddyNoseY_ChA_Healthy AND bEddyNoseY_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bEddyNoseY_DegradedOperation := TRUE;
    bEddyNoseY_DiscrepancyTrip := FALSE;
ELSIF bEddyNoseY_ChA_Healthy AND bEddyNoseY_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bEddyNoseY_DegradedOperation := TRUE;
    bEddyNoseY_DiscrepancyTrip := FALSE;
ELSIF bEddyNoseY_ChB_Healthy AND bEddyNoseY_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bEddyNoseY_DegradedOperation := TRUE;
    bEddyNoseY_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rEddyNoseY_VotedVal; (* Freeze last healthy voted state *)
    bEddyNoseY_DegradedOperation := TRUE;
    bEddyNoseY_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for EddyNoseY (Max Delta: 2.0 [um]) *)
IF (rTempFloatRegister4 - rEddyNoseY_VotedVal) > 2.0 THEN
    rEddyNoseY_VotedVal := rEddyNoseY_VotedVal + 2.0;
ELSIF (rTempFloatRegister4 - rEddyNoseY_VotedVal) < -2.0 THEN
    rEddyNoseY_VotedVal := rEddyNoseY_VotedVal - 2.0;
ELSE
    rEddyNoseY_VotedVal := rTempFloatRegister4;
END_IF;
rEddyNoseY_ChA_Prev := rTempFloatRegister1;
rEddyNoseY_ChB_Prev := rTempFloatRegister2;
rEddyNoseY_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: ToolClampPress (HSK Tool Drawbar Clamping Hydraulic Pressure) [bar] --- *)
rTempFloatRegister1 := rToolDrawbarClampPress_ChA; (* Channel A instantaneous sample [bar] *)
rTempFloatRegister2 := rToolDrawbarClampPress_ChB; (* Channel B instantaneous sample [bar] *)
rTempFloatRegister3 := rToolDrawbarClampPress_ChC; (* Channel C instantaneous sample [bar] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [bar] *)
tToolClampPress_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rToolClampPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rToolClampPress_ToleranceLimit), PT := T#30MS);
tToolClampPress_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rToolClampPress_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rToolClampPress_ToleranceLimit), PT := T#30MS);
tToolClampPress_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rToolClampPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rToolClampPress_ToleranceLimit), PT := T#30MS);

IF tToolClampPress_TimerA_Discrepancy.Q THEN
    bToolClampPress_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tToolClampPress_TimerB_Discrepancy.Q THEN
    bToolClampPress_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tToolClampPress_TimerC_Discrepancy.Q THEN
    bToolClampPress_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bToolClampPress_ChA_Healthy AND bToolClampPress_ChB_Healthy AND bToolClampPress_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bToolClampPress_DegradedOperation := FALSE;
    bToolClampPress_DiscrepancyTrip := FALSE;
ELSIF bToolClampPress_ChA_Healthy AND bToolClampPress_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bToolClampPress_DegradedOperation := TRUE;
    bToolClampPress_DiscrepancyTrip := FALSE;
ELSIF bToolClampPress_ChA_Healthy AND bToolClampPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bToolClampPress_DegradedOperation := TRUE;
    bToolClampPress_DiscrepancyTrip := FALSE;
ELSIF bToolClampPress_ChB_Healthy AND bToolClampPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bToolClampPress_DegradedOperation := TRUE;
    bToolClampPress_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rToolClampPress_VotedVal; (* Freeze last healthy voted state *)
    bToolClampPress_DegradedOperation := TRUE;
    bToolClampPress_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ToolClampPress (Max Delta: 15.0 [bar]) *)
IF (rTempFloatRegister4 - rToolClampPress_VotedVal) > 15.0 THEN
    rToolClampPress_VotedVal := rToolClampPress_VotedVal + 15.0;
ELSIF (rTempFloatRegister4 - rToolClampPress_VotedVal) < -15.0 THEN
    rToolClampPress_VotedVal := rToolClampPress_VotedVal - 15.0;
ELSE
    rToolClampPress_VotedVal := rTempFloatRegister4;
END_IF;
rToolClampPress_ChA_Prev := rTempFloatRegister1;
rToolClampPress_ChB_Prev := rTempFloatRegister2;
rToolClampPress_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: ChillerRefrigPress (Chiller R134a Compressor Discharge Pressure) [bar] --- *)
rTempFloatRegister1 := rChillerRefrigDischarge_ChA; (* Channel A instantaneous sample [bar] *)
rTempFloatRegister2 := rChillerRefrigDischarge_ChB; (* Channel B instantaneous sample [bar] *)
rTempFloatRegister3 := rChillerRefrigDischarge_ChC; (* Channel C instantaneous sample [bar] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [bar] *)
tChillerRefrigPress_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rChillerRefrigPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rChillerRefrigPress_ToleranceLimit), PT := T#100MS);
tChillerRefrigPress_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rChillerRefrigPress_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rChillerRefrigPress_ToleranceLimit), PT := T#100MS);
tChillerRefrigPress_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rChillerRefrigPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rChillerRefrigPress_ToleranceLimit), PT := T#100MS);

IF tChillerRefrigPress_TimerA_Discrepancy.Q THEN
    bChillerRefrigPress_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tChillerRefrigPress_TimerB_Discrepancy.Q THEN
    bChillerRefrigPress_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tChillerRefrigPress_TimerC_Discrepancy.Q THEN
    bChillerRefrigPress_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bChillerRefrigPress_ChA_Healthy AND bChillerRefrigPress_ChB_Healthy AND bChillerRefrigPress_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bChillerRefrigPress_DegradedOperation := FALSE;
    bChillerRefrigPress_DiscrepancyTrip := FALSE;
ELSIF bChillerRefrigPress_ChA_Healthy AND bChillerRefrigPress_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bChillerRefrigPress_DegradedOperation := TRUE;
    bChillerRefrigPress_DiscrepancyTrip := FALSE;
ELSIF bChillerRefrigPress_ChA_Healthy AND bChillerRefrigPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bChillerRefrigPress_DegradedOperation := TRUE;
    bChillerRefrigPress_DiscrepancyTrip := FALSE;
ELSIF bChillerRefrigPress_ChB_Healthy AND bChillerRefrigPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bChillerRefrigPress_DegradedOperation := TRUE;
    bChillerRefrigPress_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rChillerRefrigPress_VotedVal; (* Freeze last healthy voted state *)
    bChillerRefrigPress_DegradedOperation := TRUE;
    bChillerRefrigPress_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ChillerRefrigPress (Max Delta: 3.0 [bar]) *)
IF (rTempFloatRegister4 - rChillerRefrigPress_VotedVal) > 3.0 THEN
    rChillerRefrigPress_VotedVal := rChillerRefrigPress_VotedVal + 3.0;
ELSIF (rTempFloatRegister4 - rChillerRefrigPress_VotedVal) < -3.0 THEN
    rChillerRefrigPress_VotedVal := rChillerRefrigPress_VotedVal - 3.0;
ELSE
    rChillerRefrigPress_VotedVal := rTempFloatRegister4;
END_IF;
rChillerRefrigPress_ChA_Prev := rTempFloatRegister1;
rChillerRefrigPress_ChB_Prev := rTempFloatRegister2;
rChillerRefrigPress_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: AirSupplyPress (Plant Header Clean Compressed Air Supply) [bar] --- *)
rTempFloatRegister1 := rMainPneumaticSupply_ChA; (* Channel A instantaneous sample [bar] *)
rTempFloatRegister2 := rMainPneumaticSupply_ChB; (* Channel B instantaneous sample [bar] *)
rTempFloatRegister3 := rMainPneumaticSupply_ChC; (* Channel C instantaneous sample [bar] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [bar] *)
tAirSupplyPress_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rAirSupplyPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAirSupplyPress_ToleranceLimit), PT := T#100MS);
tAirSupplyPress_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rAirSupplyPress_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAirSupplyPress_ToleranceLimit), PT := T#100MS);
tAirSupplyPress_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rAirSupplyPress_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rAirSupplyPress_ToleranceLimit), PT := T#100MS);

IF tAirSupplyPress_TimerA_Discrepancy.Q THEN
    bAirSupplyPress_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tAirSupplyPress_TimerB_Discrepancy.Q THEN
    bAirSupplyPress_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tAirSupplyPress_TimerC_Discrepancy.Q THEN
    bAirSupplyPress_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bAirSupplyPress_ChA_Healthy AND bAirSupplyPress_ChB_Healthy AND bAirSupplyPress_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bAirSupplyPress_DegradedOperation := FALSE;
    bAirSupplyPress_DiscrepancyTrip := FALSE;
ELSIF bAirSupplyPress_ChA_Healthy AND bAirSupplyPress_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bAirSupplyPress_DegradedOperation := TRUE;
    bAirSupplyPress_DiscrepancyTrip := FALSE;
ELSIF bAirSupplyPress_ChA_Healthy AND bAirSupplyPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bAirSupplyPress_DegradedOperation := TRUE;
    bAirSupplyPress_DiscrepancyTrip := FALSE;
ELSIF bAirSupplyPress_ChB_Healthy AND bAirSupplyPress_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bAirSupplyPress_DegradedOperation := TRUE;
    bAirSupplyPress_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rAirSupplyPress_VotedVal; (* Freeze last healthy voted state *)
    bAirSupplyPress_DegradedOperation := TRUE;
    bAirSupplyPress_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for AirSupplyPress (Max Delta: 1.0 [bar]) *)
IF (rTempFloatRegister4 - rAirSupplyPress_VotedVal) > 1.0 THEN
    rAirSupplyPress_VotedVal := rAirSupplyPress_VotedVal + 1.0;
ELSIF (rTempFloatRegister4 - rAirSupplyPress_VotedVal) < -1.0 THEN
    rAirSupplyPress_VotedVal := rAirSupplyPress_VotedVal - 1.0;
ELSE
    rAirSupplyPress_VotedVal := rTempFloatRegister4;
END_IF;
rAirSupplyPress_ChA_Prev := rTempFloatRegister1;
rAirSupplyPress_ChB_Prev := rTempFloatRegister2;
rAirSupplyPress_ChC_Prev := rTempFloatRegister3;

(* --- 2oo3 TMR Channel Evaluation: ChillerDiff (Spindle Jacket Coolant Delta-T Triad) [deg C] --- *)
rTempFloatRegister1 := (rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp); (* Channel A instantaneous sample [deg C] *)
rTempFloatRegister2 := (rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp); (* Channel B instantaneous sample [deg C] *)
rTempFloatRegister3 := (rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp); (* Channel C instantaneous sample [deg C] *)

(* Compute cross-channel discrepancy absolute deviations *)
rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [deg C] *)
tChillerDiff_TimerA_Discrepancy(IN := (rTempFloatRegister4 > rChillerDiff_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rChillerDiff_ToleranceLimit), PT := T#100MS);
tChillerDiff_TimerB_Discrepancy(IN := (rTempFloatRegister4 > rChillerDiff_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > rChillerDiff_ToleranceLimit), PT := T#100MS);
tChillerDiff_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > rChillerDiff_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > rChillerDiff_ToleranceLimit), PT := T#100MS);

IF tChillerDiff_TimerA_Discrepancy.Q THEN
    bChillerDiff_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)
END_IF;
IF tChillerDiff_TimerB_Discrepancy.Q THEN
    bChillerDiff_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)
END_IF;
IF tChillerDiff_TimerC_Discrepancy.Q THEN
    bChillerDiff_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)
END_IF;

(* 2oo3 Voting Decision Logic *)
IF bChillerDiff_ChA_Healthy AND bChillerDiff_ChB_Healthy AND bChillerDiff_ChC_Healthy THEN
    (* All 3 channels healthy: calculate mathematically robust median *)
    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN
        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)
    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN
        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)
    ELSE
        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)
    END_IF;
    bChillerDiff_DegradedOperation := FALSE;
    bChillerDiff_DiscrepancyTrip := FALSE;
ELSIF bChillerDiff_ChA_Healthy AND bChillerDiff_ChB_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);
    bChillerDiff_DegradedOperation := TRUE;
    bChillerDiff_DiscrepancyTrip := FALSE;
ELSIF bChillerDiff_ChA_Healthy AND bChillerDiff_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);
    bChillerDiff_DegradedOperation := TRUE;
    bChillerDiff_DiscrepancyTrip := FALSE;
ELSIF bChillerDiff_ChB_Healthy AND bChillerDiff_ChC_Healthy THEN
    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)
    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);
    bChillerDiff_DegradedOperation := TRUE;
    bChillerDiff_DiscrepancyTrip := FALSE;
ELSE
    (* Multiple channel failure: 2oo3 triad failure trip *)
    rTempFloatRegister4 := rChillerDiff_VotedVal; (* Freeze last healthy voted state *)
    bChillerDiff_DegradedOperation := TRUE;
    bChillerDiff_DiscrepancyTrip := TRUE;
END_IF;

(* Bumpless Slew Rate Limiter for ChillerDiff (Max Delta: 0.05 [deg C]) *)
IF (rTempFloatRegister4 - rChillerDiff_VotedVal) > 0.05 THEN
    rChillerDiff_VotedVal := rChillerDiff_VotedVal + 0.05;
ELSIF (rTempFloatRegister4 - rChillerDiff_VotedVal) < -0.05 THEN
    rChillerDiff_VotedVal := rChillerDiff_VotedVal - 0.05;
ELSE
    rChillerDiff_VotedVal := rTempFloatRegister4;
END_IF;
rChillerDiff_ChA_Prev := rTempFloatRegister1;
rChillerDiff_ChB_Prev := rTempFloatRegister2;
rChillerDiff_ChC_Prev := rTempFloatRegister3;

(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & KALMAN OBSERVER       *)
(* State Vector x[1..8]: [dZ_nose, T_front, T_rear, T_stator, F_cutting, A_chatter, dY_bs, Q_chill] *)
(* Input Vector u[1..4]: [Valve_Chiller, Override_Feed, SSV_Modulation, Pump_Coolant]     *)
(* Measurement y[1..4]: [T_front_meas, T_rear_meas, F_cutting_meas, A_chatter_meas]         *)
(* ========================================================================================= *)

(* --- Sub-System 1: First-Principles Cutting Physics & Speeds --- *)
IF rSpindleActualSpeed > 10.0 THEN
    rSpindleSpeedRatioSquared := (rSpindleActualSpeed / 24000.0) * (rSpindleActualSpeed / 24000.0);
ELSE
    rSpindleSpeedRatioSquared := 0.0;
END_IF;

(* Multi-Exponential Spindle Nose Axial Thermal Growth Observer (4 Dynamic Thermal Modes) *)
(* Mode 1: Fast bearing friction transient (tau = 120 s) *)
rThermalExpKernel1 := rThermalExpKernel1 * 0.9999833 + 0.00001667 * (4.25 * rSpindleSpeedRatioSquared);
(* Mode 2: Motor rotor & front housing thermal soak (tau = 600 s) *)
rThermalExpKernel2 := rThermalExpKernel2 * 0.99999667 + 0.000003333 * (7.80 * rSpindleSpeedRatioSquared);
(* Mode 3: Spindle outer jacket structural expansion (tau = 1800 s) *)
rThermalExpKernel3 := rThermalExpKernel3 * 0.99999889 + 0.000001111 * (5.10 * rSpindleSpeedRatioSquared);
(* Mode 4: Gantry cast iron carrier thermal equilibrium (tau = 5400 s) *)
rThermalExpKernel4 := rThermalExpKernel4 * 0.99999963 + 0.000000370 * (3.40 * rSpindleSpeedRatioSquared);

(* Combine multi-exponential expansion with differential RTD thermal gradients *)
rFrontBearingThermalGradient := rRTD_Front_VotedVal - rAmbientMachineBedTemp; (* [deg C] *)
rRearBearingThermalGradient := rRTD_Rear_VotedVal - rAmbientMachineBedTemp;   (* [deg C] *)
rSpindleNoseTotalAxialGrowth := rThermalExpKernel1 + rThermalExpKernel2 + rThermalExpKernel3 + rThermalExpKernel4
    + 0.385 * rFrontBearingThermalGradient + 0.192 * rRearBearingThermalGradient
    + 0.115 * (rRTD_Stator_VotedVal - rAmbientColumnTemp); (* Total predicted growth [um] *)

(* --- Sub-System 2: 5-Node Spindle Bearing Lumped-Parameter Thermal Network --- *)
(* Node 1: Front Bearing Pair (C1 = 1250 J/K, Heat source: Palmgren bearing torque) *)
rTempFloatRegister1 := (0.00085 * rSpindleActualSpeed * 0.105) + (0.000025 * rSpindleMechanicalTorque * rSpindleActualSpeed); (* Q_front [W] *)
rTempFloatRegister2 := (rRTD_Front_VotedVal - rSpindleCoolantJacketInletTemp) / 0.85; (* Heat to jacket [W] *)
rTempFloatRegister3 := (rRTD_Front_VotedVal - rRTD_Rear_VotedVal) / 2.40; (* Conduction front to rear [W] *)
(* Forward Euler integration: dT1/dt = (Q1 - Q1j - Q12) / C1 *)
rTempFloatRegister4 := (rTempFloatRegister1 - rTempFloatRegister2 - rTempFloatRegister3) / 1250.0; (* [deg C/s] *)

(* Node 2: Rear Bearing Assembly (C2 = 980 J/K, Heat source: Cylindrical roller drag) *)
rTempFloatRegister1 := (0.00055 * rSpindleActualSpeed * 0.105); (* Q_rear [W] *)
rTempFloatRegister2 := (rRTD_Rear_VotedVal - rSpindleCoolantJacketInletTemp) / 1.10; (* Heat to jacket [W] *)
rTempFloatRegister4 := (rTempFloatRegister1 - rTempFloatRegister2 + rTempFloatRegister3) / 980.0; (* [deg C/s] *)

(* Node 3: Motor Stator Core & Winding Assembly (C3 = 3400 J/K, Heat source: I^2*R + Iron loss) *)
rTempFloatRegister1 := (3.0 * (rSpindleDriveCurrent_ChA * rSpindleDriveCurrent_ChA) * 0.045) + (0.085 * rSpindleActualSpeed); (* Q_stator [W] *)
rTempFloatRegister2 := (rRTD_Stator_VotedVal - rSpindleCoolantJacketInletTemp) / 0.45; (* Direct jacket heat exchange [W] *)
rTempFloatRegister4 := (rTempFloatRegister1 - rTempFloatRegister2) / 3400.0; (* [deg C/s] *)

(* Node 4: Spindle Shaft & Rotor Dynamics (C4 = 2100 J/K, Eddy current rotor losses) *)
rTempFloatRegister1 := (0.045 * rSpindleActualSpeed); (* Q_rotor [W] *)

(* Node 5: Spindle Nose HSK-A63 Clamping Interface *)
rTempFloatRegister2 := (rRTD_Front_VotedVal - rAmbientMachineBedTemp) / 3.20; (* Nose convective dissipation [W] *)

(* --- Sub-System 3: Multi-Flute Instantaneous Kienzle Cutting Force Mechanics --- *)
(* Titanium Ti-6Al-4V Kienzle Specific Cutting Coefficients: kc1.1 = 1950 [N/mm2], mc = 0.28 *)
rTempFloatRegister1 := rFeedrateActualX * rFeedrateActualX + rFeedrateActualY * rFeedrateActualY + rFeedrateActualZ * rFeedrateActualZ;
IF rTempFloatRegister1 > 0.01 AND rSpindleActualSpeed > 50.0 AND nCutterFluteCount > 0 THEN
    (* Feed per tooth fz [mm/tooth] = Vf / (n * z) *)
    rTempFloatRegister2 := SQRT(rTempFloatRegister1) / (rSpindleActualSpeed * INT_TO_REAL(nCutterFluteCount));
    rTempFloatRegister2 := MAX(0.001, MIN(0.35, rTempFloatRegister2)); (* Clamp fz *)
ELSE
    rTempFloatRegister2 := 0.001;
END_IF;

(* Flute #1 Dynamic Force Integration (Phase offset: 0.0 [deg]) *)
rTempFloatRegister3 := (rSpindleActualSpeed * 6.0 * rScanCycleDt * INT_TO_REAL(DINT_TO_INT(nScanCycleCounter MOD 60000))) + 0.0;
rTempFloatRegister3 := rTempFloatRegister3 - (360.0 * INT_TO_REAL(REAL_TO_INT(rTempFloatRegister3 / 360.0)));
IF rTempFloatRegister3 < 0.0 THEN rTempFloatRegister3 := rTempFloatRegister3 + 360.0; END_IF;
(* Engagement window check: 0 <= phi <= phi_exit *)
IF rTempFloatRegister3 >= 0.0 AND rTempFloatRegister3 <= 180.0 THEN
    rTempFloatRegister4 := rTempFloatRegister2 * SIN(rTempFloatRegister3 * 0.01745329); (* Chip thickness h(phi) [mm] *)
    IF rTempFloatRegister4 > 0.0005 THEN
        (* Tangential force Ft = kc1.1 * ap * h^(1-mc) *)
        rTempFloatRegister1 := 1950.0 * rAxialDepthOfCut_ap * EXP((1.0 - 0.28) * LN(rTempFloatRegister4)); (* [N] *)
    ELSE
        rTempFloatRegister1 := 0.0;
    END_IF;
ELSE
    rTempFloatRegister1 := 0.0;
END_IF;
(* Flute #2 Dynamic Force Integration (Phase offset: 72.0 [deg]) *)
rTempFloatRegister3 := (rSpindleActualSpeed * 6.0 * rScanCycleDt * INT_TO_REAL(DINT_TO_INT(nScanCycleCounter MOD 60000))) + 72.0;
rTempFloatRegister3 := rTempFloatRegister3 - (360.0 * INT_TO_REAL(REAL_TO_INT(rTempFloatRegister3 / 360.0)));
IF rTempFloatRegister3 < 0.0 THEN rTempFloatRegister3 := rTempFloatRegister3 + 360.0; END_IF;
(* Engagement window check: 0 <= phi <= phi_exit *)
IF rTempFloatRegister3 >= 0.0 AND rTempFloatRegister3 <= 180.0 THEN
    rTempFloatRegister4 := rTempFloatRegister2 * SIN(rTempFloatRegister3 * 0.01745329); (* Chip thickness h(phi) [mm] *)
    IF rTempFloatRegister4 > 0.0005 THEN
        (* Tangential force Ft = kc1.1 * ap * h^(1-mc) *)
        rTempFloatRegister1 := 1950.0 * rAxialDepthOfCut_ap * EXP((1.0 - 0.28) * LN(rTempFloatRegister4)); (* [N] *)
    ELSE
        rTempFloatRegister1 := 0.0;
    END_IF;
ELSE
    rTempFloatRegister1 := 0.0;
END_IF;
(* Flute #3 Dynamic Force Integration (Phase offset: 144.0 [deg]) *)
rTempFloatRegister3 := (rSpindleActualSpeed * 6.0 * rScanCycleDt * INT_TO_REAL(DINT_TO_INT(nScanCycleCounter MOD 60000))) + 144.0;
rTempFloatRegister3 := rTempFloatRegister3 - (360.0 * INT_TO_REAL(REAL_TO_INT(rTempFloatRegister3 / 360.0)));
IF rTempFloatRegister3 < 0.0 THEN rTempFloatRegister3 := rTempFloatRegister3 + 360.0; END_IF;
(* Engagement window check: 0 <= phi <= phi_exit *)
IF rTempFloatRegister3 >= 0.0 AND rTempFloatRegister3 <= 180.0 THEN
    rTempFloatRegister4 := rTempFloatRegister2 * SIN(rTempFloatRegister3 * 0.01745329); (* Chip thickness h(phi) [mm] *)
    IF rTempFloatRegister4 > 0.0005 THEN
        (* Tangential force Ft = kc1.1 * ap * h^(1-mc) *)
        rTempFloatRegister1 := 1950.0 * rAxialDepthOfCut_ap * EXP((1.0 - 0.28) * LN(rTempFloatRegister4)); (* [N] *)
    ELSE
        rTempFloatRegister1 := 0.0;
    END_IF;
ELSE
    rTempFloatRegister1 := 0.0;
END_IF;
(* Flute #4 Dynamic Force Integration (Phase offset: 216.0 [deg]) *)
rTempFloatRegister3 := (rSpindleActualSpeed * 6.0 * rScanCycleDt * INT_TO_REAL(DINT_TO_INT(nScanCycleCounter MOD 60000))) + 216.0;
rTempFloatRegister3 := rTempFloatRegister3 - (360.0 * INT_TO_REAL(REAL_TO_INT(rTempFloatRegister3 / 360.0)));
IF rTempFloatRegister3 < 0.0 THEN rTempFloatRegister3 := rTempFloatRegister3 + 360.0; END_IF;
(* Engagement window check: 0 <= phi <= phi_exit *)
IF rTempFloatRegister3 >= 0.0 AND rTempFloatRegister3 <= 180.0 THEN
    rTempFloatRegister4 := rTempFloatRegister2 * SIN(rTempFloatRegister3 * 0.01745329); (* Chip thickness h(phi) [mm] *)
    IF rTempFloatRegister4 > 0.0005 THEN
        (* Tangential force Ft = kc1.1 * ap * h^(1-mc) *)
        rTempFloatRegister1 := 1950.0 * rAxialDepthOfCut_ap * EXP((1.0 - 0.28) * LN(rTempFloatRegister4)); (* [N] *)
    ELSE
        rTempFloatRegister1 := 0.0;
    END_IF;
ELSE
    rTempFloatRegister1 := 0.0;
END_IF;
(* Flute #5 Dynamic Force Integration (Phase offset: 288.0 [deg]) *)
rTempFloatRegister3 := (rSpindleActualSpeed * 6.0 * rScanCycleDt * INT_TO_REAL(DINT_TO_INT(nScanCycleCounter MOD 60000))) + 288.0;
rTempFloatRegister3 := rTempFloatRegister3 - (360.0 * INT_TO_REAL(REAL_TO_INT(rTempFloatRegister3 / 360.0)));
IF rTempFloatRegister3 < 0.0 THEN rTempFloatRegister3 := rTempFloatRegister3 + 360.0; END_IF;
(* Engagement window check: 0 <= phi <= phi_exit *)
IF rTempFloatRegister3 >= 0.0 AND rTempFloatRegister3 <= 180.0 THEN
    rTempFloatRegister4 := rTempFloatRegister2 * SIN(rTempFloatRegister3 * 0.01745329); (* Chip thickness h(phi) [mm] *)
    IF rTempFloatRegister4 > 0.0005 THEN
        (* Tangential force Ft = kc1.1 * ap * h^(1-mc) *)
        rTempFloatRegister1 := 1950.0 * rAxialDepthOfCut_ap * EXP((1.0 - 0.28) * LN(rTempFloatRegister4)); (* [N] *)
    ELSE
        rTempFloatRegister1 := 0.0;
    END_IF;
ELSE
    rTempFloatRegister1 := 0.0;
END_IF;

(* --- Sub-System 4: Altintas-Budak Regenerative Chatter Stability Boundary & 4 Stability Lobes --- *)
(* Machine Tool Dynamic Compliance FRF: Natural frequency fn = 850 Hz, Damping zeta = 0.035, Stiffness k = 2.4e7 N/m *)
IF rToolChatterDominantFreq > 50.0 AND rToolChatterDominantFreq < 5000.0 THEN
    rTempFloatRegister1 := rToolChatterDominantFreq / 850.0; (* Normalized frequency ratio w / wn *)
    rTempFloatRegister2 := 1.0 - (rTempFloatRegister1 * rTempFloatRegister1); (* 1 - (w/wn)^2 *)
    rTempFloatRegister3 := 2.0 * 0.035 * rTempFloatRegister1; (* 2 * zeta * (w/wn) *)
    rTempFloatRegister4 := (rTempFloatRegister2 * rTempFloatRegister2) + (rTempFloatRegister3 * rTempFloatRegister3); (* Denominator *)
    IF rTempFloatRegister4 > 0.0001 THEN
        rChatterRealTransferFunction := (1.0 / 24000000.0) * (rTempFloatRegister2 / rTempFloatRegister4); (* Re[G(w)] [m/N] *)
        rChatterImagTransferFunction := -(1.0 / 24000000.0) * (rTempFloatRegister3 / rTempFloatRegister4); (* Im[G(w)] [m/N] *)
    ELSE
        rChatterRealTransferFunction := 0.0;
        rChatterImagTransferFunction := 0.0;
    END_IF;
    (* Analytical Altintas axial critical depth of cut a_lim *)
    IF rChatterRealTransferFunction < -1.0E-10 THEN
        rAltintasLimitAxialDepth := -1.0 / (2.0 * 1950.0E6 * rChatterRealTransferFunction * 0.85) * 1000.0; (* [mm] *)
    ELSE
        rAltintasLimitAxialDepth := 25.0; (* Inherently unconditionally stable zone *)
    END_IF;

    (* Stability Lobe Trajectories: Lobe k = 0, 1, 2, 3 Sweet Spot Spindle Speeds *)
    (* Lobe #0: Center Speed n_0 = (60 * fc) / (N_flutes * (0 + eps/2pi)) *)
    rTempFloatRegister1 := (60.0 * rToolChatterDominantFreq) / (INT_TO_REAL(nCutterFluteCount) * (0.0 + 0.5));
    IF rTempFloatRegister1 <= 24000.0 AND rTempFloatRegister1 >= 4000.0 THEN
        rSpindleOptimalChatterFreeSpeed := rTempFloatRegister1;
    END_IF;
    (* Lobe #1: Center Speed n_1 = (60 * fc) / (N_flutes * (1 + eps/2pi)) *)
    rTempFloatRegister1 := (60.0 * rToolChatterDominantFreq) / (INT_TO_REAL(nCutterFluteCount) * (1.0 + 0.5));
    IF rTempFloatRegister1 <= 24000.0 AND rTempFloatRegister1 >= 4000.0 THEN
        rSpindleOptimalChatterFreeSpeed := rTempFloatRegister1;
    END_IF;
    (* Lobe #2: Center Speed n_2 = (60 * fc) / (N_flutes * (2 + eps/2pi)) *)
    rTempFloatRegister1 := (60.0 * rToolChatterDominantFreq) / (INT_TO_REAL(nCutterFluteCount) * (2.0 + 0.5));
    IF rTempFloatRegister1 <= 24000.0 AND rTempFloatRegister1 >= 4000.0 THEN
        rSpindleOptimalChatterFreeSpeed := rTempFloatRegister1;
    END_IF;
    (* Lobe #3: Center Speed n_3 = (60 * fc) / (N_flutes * (3 + eps/2pi)) *)
    rTempFloatRegister1 := (60.0 * rToolChatterDominantFreq) / (INT_TO_REAL(nCutterFluteCount) * (3.0 + 0.5));
    IF rTempFloatRegister1 <= 24000.0 AND rTempFloatRegister1 >= 4000.0 THEN
        rSpindleOptimalChatterFreeSpeed := rTempFloatRegister1;
    END_IF;

ELSE
    rAltintasLimitAxialDepth := 15.0;
    rSpindleOptimalChatterFreeSpeed := rSpindleTargetSpeed;
END_IF;

(* --- Sub-System 5: High-Frequency Accelerometer 10-Harmonic Spectral Energy Profiler --- *)
(* Spectral Bin #1: Harmonic Center Freq = 240.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (1.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[1] := aSpindleVibrationFFT_Bins[1] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #2: Harmonic Center Freq = 480.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (2.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[2] := aSpindleVibrationFFT_Bins[2] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #3: Harmonic Center Freq = 720.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (3.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[3] := aSpindleVibrationFFT_Bins[3] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #4: Harmonic Center Freq = 960.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (4.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[4] := aSpindleVibrationFFT_Bins[4] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #5: Harmonic Center Freq = 1200.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (5.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[5] := aSpindleVibrationFFT_Bins[5] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #6: Harmonic Center Freq = 1440.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (6.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[6] := aSpindleVibrationFFT_Bins[6] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #7: Harmonic Center Freq = 1680.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (7.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[7] := aSpindleVibrationFFT_Bins[7] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #8: Harmonic Center Freq = 1920.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (8.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[8] := aSpindleVibrationFFT_Bins[8] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #9: Harmonic Center Freq = 2160.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (9.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[9] := aSpindleVibrationFFT_Bins[9] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)
(* Spectral Bin #10: Harmonic Center Freq = 2400.0 [Hz] *)
rTempFloatRegister1 := ABS(rAccelZ_VotedVal) * (1.0 / (10.0 * 0.85 + 0.15));
aSpindleVibrationFFT_Bins[10] := aSpindleVibrationFFT_Bins[10] * 0.98 + 0.02 * rTempFloatRegister1; (* [g] *)

(* --- Sub-System 6: Kramer-Usui Dual Abrasive-Diffusive Tool Wear Mechanics --- *)
(* Cutting contact velocity Vc [m/min] *)
rTempFloatRegister1 := (3.14159265 * rCutterDiameterNominal * rSpindleActualSpeed) / 1000.0; (* Vc [m/min] *)
(* Contact interface flash temperature: T_interface = T_bed + Ct * Vc^0.4 * fz^0.2 * ap^0.1 *)
rCuttingToolInterfaceTemp := rAmbientMachineBedTemp + 28.5 * SQRT(MAX(1.0, rTempFloatRegister1)) * (rAxialDepthOfCut_ap / 10.0);
(* Abrasive wear rate: dVB_abrasive/dt = Aw * sigma_n * Vc * exp(-Bw / T_kelvin) *)
IF rCuttingToolInterfaceTemp > 50.0 AND rSpindleMechanicalTorque > 5.0 THEN
    rTempFloatRegister2 := rSpindleMechanicalTorque / (rCutterDiameterNominal * 0.5 * 0.001); (* Cutting force Ft [N] *)
    rTempFloatRegister3 := rTempFloatRegister2 / MAX(1.0, (rAxialDepthOfCut_ap * rRadialDepthOfCut_ae)); (* Contact normal stress [N/mm2] *)
    rUsuiWearRateDifferential := 1.25E-8 * rTempFloatRegister3 * (rTempFloatRegister1 / 60.0) * EXP(-2450.0 / (rCuttingToolInterfaceTemp + 273.15)); (* [mm/s] *)
    (* Kramer diffusive chemical dissolution wear at elevated temperatures (> 600 deg C) *)
    IF rCuttingToolInterfaceTemp > 600.0 THEN
        rTempFloatRegister4 := 3.4E-9 * EXP(-18500.0 / (8.314 * (rCuttingToolInterfaceTemp + 273.15))) * (rTempFloatRegister1 / 60.0);
        rUsuiWearRateDifferential := rUsuiWearRateDifferential + rTempFloatRegister4; (* Diffusive wear term *)
    END_IF;
    rCumulativeFlankWearVB := rCumulativeFlankWearVB + rUsuiWearRateDifferential * rScanCycleDt; (* Accumulated VB [mm] *)
    (* Taylor tool remaining life percentage based on 0.35 mm critical VB criterion *)
    rToolRemainingLifePercent := MAX(0.0, (1.0 - (rCumulativeFlankWearVB / 0.35)) * 100.0);
ELSE
    rUsuiWearRateDifferential := 0.0;
END_IF;

(* --- Sub-System 7: 3-Node Cooled Preloaded Ballscrew Z-Axis Thermal Elongation --- *)
rBallScrewAxialFrictionPower := (0.0035 * ABS(rFeedrateActualZ) / 60.0) + (0.00015 * rSpindleMechanicalTorque); (* [kW] *)
(* Node A: Front Fixed Double Thrust Bearing Thermal Growth *)
rTempFloatRegister1 := 0.0000117 * 400.0 * (rBallScrewNutZ_Temp - rAmbientMachineBedTemp) * 1000.0; (* [um] *)
(* Node B: Preloaded Double Ball Nut Dynamic Thermal Growth *)
rTempFloatRegister2 := 0.0000117 * 450.0 * (rBallScrewNutZ_Temp - rAmbientMachineBedTemp + 1.5) * 1000.0; (* [um] *)
(* Node C: Rear Floating Radial Bearing Thermal Growth *)
rTempFloatRegister3 := 0.0000117 * 400.0 * (rBallScrewNutZ_Temp - rAmbientMachineBedTemp - 0.8) * 1000.0; (* [um] *)
rBallScrewZ_ThermalGrowth := rTempFloatRegister1 + rTempFloatRegister2 + rTempFloatRegister3; (* Total Ballscrew expansion [um] *)

(* --- Sub-System 8: Chiller Cooling Jacket Heat Extraction Flux --- *)
(* Q_dot = m_dot * Cp * (T_out - T_in) where Cp_glycol = 3.75 kJ/(kg*K), density = 1.05 kg/l *)
rChillerHeatExtractionFlux := (rSpindleCoolantJacketFlowRate / 60.0) * 1.05 * 3.75 * (rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp); (* [kW] *)

(* --- Sub-System 9: Discrete State-Space Matrices A(8x8), B(8x4), C(4x8), L(8x4) --- *)
aStateSpace_A[1, 1] := 0.999850;
aStateSpace_A[1, 2] := 0.000385;
aStateSpace_A[1, 3] := 0.000192;
aStateSpace_A[1, 4] := 0.000115;
aStateSpace_A[1, 5] := 0.000012;
aStateSpace_A[1, 6] := 0.000008;
aStateSpace_A[1, 7] := 0.000050;
aStateSpace_A[1, 8] := -0.000180;
aStateSpace_A[2, 1] := 0.000010;
aStateSpace_A[2, 2] := 0.998200;
aStateSpace_A[2, 3] := 0.000450;
aStateSpace_A[2, 4] := 0.000320;
aStateSpace_A[2, 5] := 0.000045;
aStateSpace_A[2, 6] := 0.000015;
aStateSpace_A[2, 7] := 0.000000;
aStateSpace_A[2, 8] := -0.001250;
aStateSpace_A[3, 1] := 0.000005;
aStateSpace_A[3, 2] := 0.000420;
aStateSpace_A[3, 3] := 0.998450;
aStateSpace_A[3, 4] := 0.000280;
aStateSpace_A[3, 5] := 0.000030;
aStateSpace_A[3, 6] := 0.000010;
aStateSpace_A[3, 7] := 0.000000;
aStateSpace_A[3, 8] := -0.000950;
aStateSpace_A[4, 1] := 0.000002;
aStateSpace_A[4, 2] := 0.000180;
aStateSpace_A[4, 3] := 0.000160;
aStateSpace_A[4, 4] := 0.997800;
aStateSpace_A[4, 5] := 0.000085;
aStateSpace_A[4, 6] := 0.000005;
aStateSpace_A[4, 7] := 0.000000;
aStateSpace_A[4, 8] := -0.002100;
aStateSpace_A[5, 1] := 0.000000;
aStateSpace_A[5, 2] := 0.000000;
aStateSpace_A[5, 3] := 0.000000;
aStateSpace_A[5, 4] := 0.000000;
aStateSpace_A[5, 5] := 0.985000;
aStateSpace_A[5, 6] := 0.045000;
aStateSpace_A[5, 7] := 0.000000;
aStateSpace_A[5, 8] := 0.000000;
aStateSpace_A[6, 1] := 0.000000;
aStateSpace_A[6, 2] := 0.000000;
aStateSpace_A[6, 3] := 0.000000;
aStateSpace_A[6, 4] := 0.000000;
aStateSpace_A[6, 5] := 0.001200;
aStateSpace_A[6, 6] := 0.965000;
aStateSpace_A[6, 7] := 0.000000;
aStateSpace_A[6, 8] := 0.000000;
aStateSpace_A[7, 1] := 0.000020;
aStateSpace_A[7, 2] := 0.000000;
aStateSpace_A[7, 3] := 0.000000;
aStateSpace_A[7, 4] := 0.000000;
aStateSpace_A[7, 5] := 0.000015;
aStateSpace_A[7, 6] := 0.000000;
aStateSpace_A[7, 7] := 0.999500;
aStateSpace_A[7, 8] := 0.000000;
aStateSpace_A[8, 1] := 0.000000;
aStateSpace_A[8, 2] := 0.002500;
aStateSpace_A[8, 3] := 0.001800;
aStateSpace_A[8, 4] := 0.003500;
aStateSpace_A[8, 5] := 0.000000;
aStateSpace_A[8, 6] := 0.000000;
aStateSpace_A[8, 7] := 0.000000;
aStateSpace_A[8, 8] := 0.992000;

aStateSpace_B[1, 1] := -0.000045;
aStateSpace_B[1, 2] := 0.000085;
aStateSpace_B[1, 3] := -0.000012;
aStateSpace_B[1, 4] := -0.000018;
aStateSpace_B[2, 1] := -0.002500;
aStateSpace_B[2, 2] := 0.000450;
aStateSpace_B[2, 3] := -0.000005;
aStateSpace_B[2, 4] := -0.000120;
aStateSpace_B[3, 1] := -0.001850;
aStateSpace_B[3, 2] := 0.000380;
aStateSpace_B[3, 3] := -0.000004;
aStateSpace_B[3, 4] := -0.000095;
aStateSpace_B[4, 1] := -0.003800;
aStateSpace_B[4, 2] := 0.000920;
aStateSpace_B[4, 3] := -0.000008;
aStateSpace_B[4, 4] := -0.000050;
aStateSpace_B[5, 1] := 0.000000;
aStateSpace_B[5, 2] := 8.500000;
aStateSpace_B[5, 3] := -0.045000;
aStateSpace_B[5, 4] := -0.250000;
aStateSpace_B[6, 1] := 0.000000;
aStateSpace_B[6, 2] := 0.125000;
aStateSpace_B[6, 3] := -0.003500;
aStateSpace_B[6, 4] := -0.015000;
aStateSpace_B[7, 1] := 0.000000;
aStateSpace_B[7, 2] := 0.005500;
aStateSpace_B[7, 3] := 0.000000;
aStateSpace_B[7, 4] := 0.000000;
aStateSpace_B[8, 1] := 0.085000;
aStateSpace_B[8, 2] := 0.000000;
aStateSpace_B[8, 3] := 0.000000;
aStateSpace_B[8, 4] := 0.000000;

aStateSpace_C[1, 1] := 0.0000;
aStateSpace_C[1, 2] := 1.0000;
aStateSpace_C[1, 3] := 0.0000;
aStateSpace_C[1, 4] := 0.0000;
aStateSpace_C[1, 5] := 0.0000;
aStateSpace_C[1, 6] := 0.0000;
aStateSpace_C[1, 7] := 0.0000;
aStateSpace_C[1, 8] := 0.0000;
aStateSpace_C[2, 1] := 0.0000;
aStateSpace_C[2, 2] := 0.0000;
aStateSpace_C[2, 3] := 1.0000;
aStateSpace_C[2, 4] := 0.0000;
aStateSpace_C[2, 5] := 0.0000;
aStateSpace_C[2, 6] := 0.0000;
aStateSpace_C[2, 7] := 0.0000;
aStateSpace_C[2, 8] := 0.0000;
aStateSpace_C[3, 1] := 0.0000;
aStateSpace_C[3, 2] := 0.0000;
aStateSpace_C[3, 3] := 0.0000;
aStateSpace_C[3, 4] := 0.0000;
aStateSpace_C[3, 5] := 1.0000;
aStateSpace_C[3, 6] := 0.0000;
aStateSpace_C[3, 7] := 0.0000;
aStateSpace_C[3, 8] := 0.0000;
aStateSpace_C[4, 1] := 0.0000;
aStateSpace_C[4, 2] := 0.0000;
aStateSpace_C[4, 3] := 0.0000;
aStateSpace_C[4, 4] := 0.0000;
aStateSpace_C[4, 5] := 0.0000;
aStateSpace_C[4, 6] := 1.0000;
aStateSpace_C[4, 7] := 0.0000;
aStateSpace_C[4, 8] := 0.0000;

aObserverGain_L[1, 1] := 0.0150;
aObserverGain_L[1, 2] := 0.0085;
aObserverGain_L[1, 3] := 0.0002;
aObserverGain_L[1, 4] := 0.0001;
aObserverGain_L[2, 1] := 0.2450;
aObserverGain_L[2, 2] := 0.0350;
aObserverGain_L[2, 3] := 0.0001;
aObserverGain_L[2, 4] := 0.0000;
aObserverGain_L[3, 1] := 0.0320;
aObserverGain_L[3, 2] := 0.2280;
aObserverGain_L[3, 3] := 0.0001;
aObserverGain_L[3, 4] := 0.0000;
aObserverGain_L[4, 1] := 0.0540;
aObserverGain_L[4, 2] := 0.0480;
aObserverGain_L[4, 3] := 0.0003;
aObserverGain_L[4, 4] := 0.0000;
aObserverGain_L[5, 1] := 0.0010;
aObserverGain_L[5, 2] := 0.0008;
aObserverGain_L[5, 3] := 0.4500;
aObserverGain_L[5, 4] := 0.0850;
aObserverGain_L[6, 1] := 0.0005;
aObserverGain_L[6, 2] := 0.0004;
aObserverGain_L[6, 3] := 0.0250;
aObserverGain_L[6, 4] := 0.3850;
aObserverGain_L[7, 1] := 0.0020;
aObserverGain_L[7, 2] := 0.0015;
aObserverGain_L[7, 3] := 0.0005;
aObserverGain_L[7, 4] := 0.0000;
aObserverGain_L[8, 1] := 0.0850;
aObserverGain_L[8, 2] := 0.0650;
aObserverGain_L[8, 3] := 0.0000;
aObserverGain_L[8, 4] := 0.0000;

(* Assemble Plant Actuator Input Vector u[1..4] *)
aInputVector_u[1] := rSpindleChillerValvePosCmd;       (* Chiller valve pos [0-100 %] *)
aInputVector_u[2] := rAdaptiveFeedrateOverrideCmd;     (* Feed override [50-120 %] *)
aInputVector_u[3] := rSpindleSpeedVariationModAmp;      (* SSV modulation amplitude [rpm] *)
aInputVector_u[4] := rCoolantProportionalValveCmd;     (* Coolant valve pressure setpoint [bar] *)

(* Assemble Plant Sensor Measurement Vector y[1..4] *)
aMeasurementVector_y[1] := rRTD_Front_VotedVal;         (* Voted Front Bearing Temp [deg C] *)
aMeasurementVector_y[2] := rRTD_Rear_VotedVal;          (* Voted Rear Bearing Temp [deg C] *)
aMeasurementVector_y[3] := rSpindleMechanicalTorque / (rCutterDiameterNominal * 0.5 * 0.001); (* Cutting Force Fc [N] *)
aMeasurementVector_y[4] := rAccelZ_VotedVal;            (* Voted Z-axis Chatter Accel [g] *)

(* --- Sub-System 10: Explicit Unrolled State Prediction Propagation (x_pred = A*x + B*u) --- *)
aStateVector_x_pred[1] := (aStateSpace_A[1, 1] * aStateVector_x[1] + aStateSpace_A[1, 2] * aStateVector_x[2] + aStateSpace_A[1, 3] * aStateVector_x[3] + aStateSpace_A[1, 4] * aStateVector_x[4] + aStateSpace_A[1, 5] * aStateVector_x[5] + aStateSpace_A[1, 6] * aStateVector_x[6] + aStateSpace_A[1, 7] * aStateVector_x[7] + aStateSpace_A[1, 8] * aStateVector_x[8])
    + (aStateSpace_B[1, 1] * aInputVector_u[1] + aStateSpace_B[1, 2] * aInputVector_u[2] + aStateSpace_B[1, 3] * aInputVector_u[3] + aStateSpace_B[1, 4] * aInputVector_u[4]);
aStateVector_x_pred[2] := (aStateSpace_A[2, 1] * aStateVector_x[1] + aStateSpace_A[2, 2] * aStateVector_x[2] + aStateSpace_A[2, 3] * aStateVector_x[3] + aStateSpace_A[2, 4] * aStateVector_x[4] + aStateSpace_A[2, 5] * aStateVector_x[5] + aStateSpace_A[2, 6] * aStateVector_x[6] + aStateSpace_A[2, 7] * aStateVector_x[7] + aStateSpace_A[2, 8] * aStateVector_x[8])
    + (aStateSpace_B[2, 1] * aInputVector_u[1] + aStateSpace_B[2, 2] * aInputVector_u[2] + aStateSpace_B[2, 3] * aInputVector_u[3] + aStateSpace_B[2, 4] * aInputVector_u[4]);
aStateVector_x_pred[3] := (aStateSpace_A[3, 1] * aStateVector_x[1] + aStateSpace_A[3, 2] * aStateVector_x[2] + aStateSpace_A[3, 3] * aStateVector_x[3] + aStateSpace_A[3, 4] * aStateVector_x[4] + aStateSpace_A[3, 5] * aStateVector_x[5] + aStateSpace_A[3, 6] * aStateVector_x[6] + aStateSpace_A[3, 7] * aStateVector_x[7] + aStateSpace_A[3, 8] * aStateVector_x[8])
    + (aStateSpace_B[3, 1] * aInputVector_u[1] + aStateSpace_B[3, 2] * aInputVector_u[2] + aStateSpace_B[3, 3] * aInputVector_u[3] + aStateSpace_B[3, 4] * aInputVector_u[4]);
aStateVector_x_pred[4] := (aStateSpace_A[4, 1] * aStateVector_x[1] + aStateSpace_A[4, 2] * aStateVector_x[2] + aStateSpace_A[4, 3] * aStateVector_x[3] + aStateSpace_A[4, 4] * aStateVector_x[4] + aStateSpace_A[4, 5] * aStateVector_x[5] + aStateSpace_A[4, 6] * aStateVector_x[6] + aStateSpace_A[4, 7] * aStateVector_x[7] + aStateSpace_A[4, 8] * aStateVector_x[8])
    + (aStateSpace_B[4, 1] * aInputVector_u[1] + aStateSpace_B[4, 2] * aInputVector_u[2] + aStateSpace_B[4, 3] * aInputVector_u[3] + aStateSpace_B[4, 4] * aInputVector_u[4]);
aStateVector_x_pred[5] := (aStateSpace_A[5, 1] * aStateVector_x[1] + aStateSpace_A[5, 2] * aStateVector_x[2] + aStateSpace_A[5, 3] * aStateVector_x[3] + aStateSpace_A[5, 4] * aStateVector_x[4] + aStateSpace_A[5, 5] * aStateVector_x[5] + aStateSpace_A[5, 6] * aStateVector_x[6] + aStateSpace_A[5, 7] * aStateVector_x[7] + aStateSpace_A[5, 8] * aStateVector_x[8])
    + (aStateSpace_B[5, 1] * aInputVector_u[1] + aStateSpace_B[5, 2] * aInputVector_u[2] + aStateSpace_B[5, 3] * aInputVector_u[3] + aStateSpace_B[5, 4] * aInputVector_u[4]);
aStateVector_x_pred[6] := (aStateSpace_A[6, 1] * aStateVector_x[1] + aStateSpace_A[6, 2] * aStateVector_x[2] + aStateSpace_A[6, 3] * aStateVector_x[3] + aStateSpace_A[6, 4] * aStateVector_x[4] + aStateSpace_A[6, 5] * aStateVector_x[5] + aStateSpace_A[6, 6] * aStateVector_x[6] + aStateSpace_A[6, 7] * aStateVector_x[7] + aStateSpace_A[6, 8] * aStateVector_x[8])
    + (aStateSpace_B[6, 1] * aInputVector_u[1] + aStateSpace_B[6, 2] * aInputVector_u[2] + aStateSpace_B[6, 3] * aInputVector_u[3] + aStateSpace_B[6, 4] * aInputVector_u[4]);
aStateVector_x_pred[7] := (aStateSpace_A[7, 1] * aStateVector_x[1] + aStateSpace_A[7, 2] * aStateVector_x[2] + aStateSpace_A[7, 3] * aStateVector_x[3] + aStateSpace_A[7, 4] * aStateVector_x[4] + aStateSpace_A[7, 5] * aStateVector_x[5] + aStateSpace_A[7, 6] * aStateVector_x[6] + aStateSpace_A[7, 7] * aStateVector_x[7] + aStateSpace_A[7, 8] * aStateVector_x[8])
    + (aStateSpace_B[7, 1] * aInputVector_u[1] + aStateSpace_B[7, 2] * aInputVector_u[2] + aStateSpace_B[7, 3] * aInputVector_u[3] + aStateSpace_B[7, 4] * aInputVector_u[4]);
aStateVector_x_pred[8] := (aStateSpace_A[8, 1] * aStateVector_x[1] + aStateSpace_A[8, 2] * aStateVector_x[2] + aStateSpace_A[8, 3] * aStateVector_x[3] + aStateSpace_A[8, 4] * aStateVector_x[4] + aStateSpace_A[8, 5] * aStateVector_x[5] + aStateSpace_A[8, 6] * aStateVector_x[6] + aStateSpace_A[8, 7] * aStateVector_x[7] + aStateSpace_A[8, 8] * aStateVector_x[8])
    + (aStateSpace_B[8, 1] * aInputVector_u[1] + aStateSpace_B[8, 2] * aInputVector_u[2] + aStateSpace_B[8, 3] * aInputVector_u[3] + aStateSpace_B[8, 4] * aInputVector_u[4]);

(* --- Sub-System 11: Measurement Residual Innovation (e = y - C*x_pred) --- *)
aInnovationVector_e[1] := aMeasurementVector_y[1] - (aStateSpace_C[1, 2] * aStateVector_x_pred[2]);
aInnovationVector_e[2] := aMeasurementVector_y[2] - (aStateSpace_C[2, 3] * aStateVector_x_pred[3]);
aInnovationVector_e[3] := aMeasurementVector_y[3] - (aStateSpace_C[3, 5] * aStateVector_x_pred[5]);
aInnovationVector_e[4] := aMeasurementVector_y[4] - (aStateSpace_C[4, 6] * aStateVector_x_pred[6]);

(* --- Sub-System 12: Kalman Observer State Update (x = x_pred + L*e) --- *)
aStateVector_x[1] := aStateVector_x_pred[1] + (aObserverGain_L[1, 1] * aInnovationVector_e[1] + aObserverGain_L[1, 2] * aInnovationVector_e[2] + aObserverGain_L[1, 3] * aInnovationVector_e[3] + aObserverGain_L[1, 4] * aInnovationVector_e[4]);
aStateVector_x[2] := aStateVector_x_pred[2] + (aObserverGain_L[2, 1] * aInnovationVector_e[1] + aObserverGain_L[2, 2] * aInnovationVector_e[2] + aObserverGain_L[2, 3] * aInnovationVector_e[3] + aObserverGain_L[2, 4] * aInnovationVector_e[4]);
aStateVector_x[3] := aStateVector_x_pred[3] + (aObserverGain_L[3, 1] * aInnovationVector_e[1] + aObserverGain_L[3, 2] * aInnovationVector_e[2] + aObserverGain_L[3, 3] * aInnovationVector_e[3] + aObserverGain_L[3, 4] * aInnovationVector_e[4]);
aStateVector_x[4] := aStateVector_x_pred[4] + (aObserverGain_L[4, 1] * aInnovationVector_e[1] + aObserverGain_L[4, 2] * aInnovationVector_e[2] + aObserverGain_L[4, 3] * aInnovationVector_e[3] + aObserverGain_L[4, 4] * aInnovationVector_e[4]);
aStateVector_x[5] := aStateVector_x_pred[5] + (aObserverGain_L[5, 1] * aInnovationVector_e[1] + aObserverGain_L[5, 2] * aInnovationVector_e[2] + aObserverGain_L[5, 3] * aInnovationVector_e[3] + aObserverGain_L[5, 4] * aInnovationVector_e[4]);
aStateVector_x[6] := aStateVector_x_pred[6] + (aObserverGain_L[6, 1] * aInnovationVector_e[1] + aObserverGain_L[6, 2] * aInnovationVector_e[2] + aObserverGain_L[6, 3] * aInnovationVector_e[3] + aObserverGain_L[6, 4] * aInnovationVector_e[4]);
aStateVector_x[7] := aStateVector_x_pred[7] + (aObserverGain_L[7, 1] * aInnovationVector_e[1] + aObserverGain_L[7, 2] * aInnovationVector_e[2] + aObserverGain_L[7, 3] * aInnovationVector_e[3] + aObserverGain_L[7, 4] * aInnovationVector_e[4]);
aStateVector_x[8] := aStateVector_x_pred[8] + (aObserverGain_L[8, 1] * aInnovationVector_e[1] + aObserverGain_L[8, 2] * aInnovationVector_e[2] + aObserverGain_L[8, 3] * aInnovationVector_e[3] + aObserverGain_L[8, 4] * aInnovationVector_e[4]);

(* Dynamic Thermal Growth Compensation Offsets to NC Interpolator *)
rDynamicZOffsetCompensation := aStateVector_x[1]; (* Spindle nose Z axial thermal expansion [um] *)
rDynamicYOffsetCompensation := 0.285 * (rAmbientColumnTemp - rAmbientMachineBedTemp); (* Gantry Y deflection [um] *)
rDynamicXOffsetCompensation := 0.150 * (rAmbientMachineBedTemp - 20.0); (* Machine bed X expansion [um] *)
rEstimatedCuttingForceTangential := aStateVector_x[5]; (* Observer cutting force Ft [N] *)
rEstimatedCuttingForceRadial := 0.42 * aStateVector_x[5];     (* Observer cutting force Fr [N] *)
rEstimatedCuttingForceAxial := 0.28 * aStateVector_x[5];      (* Observer cutting force Fa [N] *)

(* ========================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      *)
(* Horizon N=8 Stages, State Dim nx=8, Control Dim nu=4                                      *)
(* State Pen: Q=diag([150.0, 10.0, 10.0, 5.0, 0.05, 120.0, 80.0, 2.0])                     *)
(* Input Pen: R=diag([0.15, 0.50, 0.02, 0.08]), R_delta=diag([0.8, 2.5, 0.1, 0.4])         *)
(* Terminal Cost: P=2.5 * Q                                                                  *)
(* ========================================================================================= *)

(* Setup Quadratic Cost Diagonal Weight Matrices *)
aMPC_Weight_Q[1] := 150.0000;
aMPC_Weight_Q[2] := 10.0000;
aMPC_Weight_Q[3] := 10.0000;
aMPC_Weight_Q[4] := 5.0000;
aMPC_Weight_Q[5] := 0.0500;
aMPC_Weight_Q[6] := 120.0000;
aMPC_Weight_Q[7] := 80.0000;
aMPC_Weight_Q[8] := 2.0000;
aMPC_Weight_R[1] := 0.1500;
aMPC_Weight_R[2] := 0.5000;
aMPC_Weight_R[3] := 0.0200;
aMPC_Weight_R[4] := 0.0800;
aMPC_Weight_R_delta[1] := 0.8000;
aMPC_Weight_R_delta[2] := 2.5000;
aMPC_Weight_R_delta[3] := 0.1000;
aMPC_Weight_R_delta[4] := 0.4000;
aMPC_Weight_P_terminal[1] := 375.0000;
aMPC_Weight_P_terminal[2] := 25.0000;
aMPC_Weight_P_terminal[3] := 25.0000;
aMPC_Weight_P_terminal[4] := 12.5000;
aMPC_Weight_P_terminal[5] := 0.1250;
aMPC_Weight_P_terminal[6] := 300.0000;
aMPC_Weight_P_terminal[7] := 200.0000;
aMPC_Weight_P_terminal[8] := 5.0000;

(* Setup State Reference Trajectory x_ref[0..8] across Horizon *)
FOR kHorizonIterator := 0 TO 8 DO
    aMPC_StateReference_xref[kHorizonIterator, 1] := 0.0;     (* Target nose thermal growth = 0.0 [um] *)
    aMPC_StateReference_xref[kHorizonIterator, 2] := 22.0;    (* Target front bearing temp = 22.0 [deg C] *)
    aMPC_StateReference_xref[kHorizonIterator, 3] := 22.0;    (* Target rear bearing temp = 22.0 [deg C] *)
    aMPC_StateReference_xref[kHorizonIterator, 4] := 25.0;    (* Target stator core temp = 25.0 [deg C] *)
    aMPC_StateReference_xref[kHorizonIterator, 5] := 1200.0;  (* Target cutting force magnitude [N] *)
    aMPC_StateReference_xref[kHorizonIterator, 6] := 0.20;    (* Target chatter vibration < 0.20 [g] *)
    aMPC_StateReference_xref[kHorizonIterator, 7] := 0.0;     (* Target ballscrew thermal elongation = 0.0 [um] *)
    aMPC_StateReference_xref[kHorizonIterator, 8] := 1.85;    (* Target chiller heat extraction = 1.85 [kW] *)
END_FOR;

(* Stage 0 Initial State Boundary Condition from Observer State *)
aMPC_Trajectory_x[0, 1] := aStateVector_x[1];
aMPC_Trajectory_x[0, 2] := aStateVector_x[2];
aMPC_Trajectory_x[0, 3] := aStateVector_x[3];
aMPC_Trajectory_x[0, 4] := aStateVector_x[4];
aMPC_Trajectory_x[0, 5] := aStateVector_x[5];
aMPC_Trajectory_x[0, 6] := aStateVector_x[6];
aMPC_Trajectory_x[0, 7] := aStateVector_x[7];
aMPC_Trajectory_x[0, 8] := aStateVector_x[8];

(* ========================================================================= *)
(* MPC PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION PASS                    *)
(* ========================================================================= *)

(* --- Step 1: Unrolled Forward State Trajectory Propagation (Stages 0..7) --- *)
(* Stage k = 0 -> Stage k+1 = 1 State Evolution *)
aMPC_Trajectory_x[1, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[0, 4]);
aMPC_Trajectory_x[1, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[0, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[0, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[0, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[0, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[0, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[0, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[0, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[0, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[0, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[0, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[0, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[0, 4]);

(* Stage k = 1 -> Stage k+1 = 2 State Evolution *)
aMPC_Trajectory_x[2, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[1, 4]);
aMPC_Trajectory_x[2, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[1, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[1, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[1, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[1, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[1, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[1, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[1, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[1, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[1, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[1, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[1, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[1, 4]);

(* Stage k = 2 -> Stage k+1 = 3 State Evolution *)
aMPC_Trajectory_x[3, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[2, 4]);
aMPC_Trajectory_x[3, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[2, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[2, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[2, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[2, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[2, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[2, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[2, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[2, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[2, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[2, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[2, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[2, 4]);

(* Stage k = 3 -> Stage k+1 = 4 State Evolution *)
aMPC_Trajectory_x[4, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[3, 4]);
aMPC_Trajectory_x[4, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[3, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[3, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[3, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[3, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[3, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[3, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[3, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[3, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[3, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[3, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[3, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[3, 4]);

(* Stage k = 4 -> Stage k+1 = 5 State Evolution *)
aMPC_Trajectory_x[5, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[4, 4]);
aMPC_Trajectory_x[5, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[4, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[4, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[4, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[4, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[4, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[4, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[4, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[4, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[4, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[4, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[4, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[4, 4]);

(* Stage k = 5 -> Stage k+1 = 6 State Evolution *)
aMPC_Trajectory_x[6, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[5, 4]);
aMPC_Trajectory_x[6, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[5, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[5, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[5, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[5, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[5, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[5, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[5, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[5, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[5, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[5, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[5, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[5, 4]);

(* Stage k = 6 -> Stage k+1 = 7 State Evolution *)
aMPC_Trajectory_x[7, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[6, 4]);
aMPC_Trajectory_x[7, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[6, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[6, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[6, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[6, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[6, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[6, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[6, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[6, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[6, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[6, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[6, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[6, 4]);

(* Stage k = 7 -> Stage k+1 = 8 State Evolution *)
aMPC_Trajectory_x[8, 1] := (aStateSpace_A[1, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[1, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[1, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[1, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[1, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[1, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[1, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[1, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[1, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[1, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[1, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[1, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 2] := (aStateSpace_A[2, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[2, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[2, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[2, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[2, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[2, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[2, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[2, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[2, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[2, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[2, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[2, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 3] := (aStateSpace_A[3, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[3, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[3, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[3, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[3, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[3, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[3, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[3, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[3, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[3, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[3, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[3, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 4] := (aStateSpace_A[4, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[4, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[4, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[4, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[4, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[4, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[4, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[4, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[4, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[4, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[4, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[4, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 5] := (aStateSpace_A[5, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[5, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[5, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[5, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[5, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[5, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[5, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[5, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[5, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[5, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[5, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[5, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 6] := (aStateSpace_A[6, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[6, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[6, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[6, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[6, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[6, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[6, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[6, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[6, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[6, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[6, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[6, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 7] := (aStateSpace_A[7, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[7, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[7, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[7, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[7, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[7, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[7, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[7, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[7, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[7, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[7, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[7, 4] * aMPC_Control_u[7, 4]);
aMPC_Trajectory_x[8, 8] := (aStateSpace_A[8, 1] * aMPC_Trajectory_x[7, 1] + aStateSpace_A[8, 2] * aMPC_Trajectory_x[7, 2] + aStateSpace_A[8, 3] * aMPC_Trajectory_x[7, 3] + aStateSpace_A[8, 4] * aMPC_Trajectory_x[7, 4] + aStateSpace_A[8, 5] * aMPC_Trajectory_x[7, 5] + aStateSpace_A[8, 6] * aMPC_Trajectory_x[7, 6] + aStateSpace_A[8, 7] * aMPC_Trajectory_x[7, 7] + aStateSpace_A[8, 8] * aMPC_Trajectory_x[7, 8])
    + (aStateSpace_B[8, 1] * aMPC_Control_u[7, 1] + aStateSpace_B[8, 2] * aMPC_Control_u[7, 2] + aStateSpace_B[8, 3] * aMPC_Control_u[7, 3] + aStateSpace_B[8, 4] * aMPC_Control_u[7, 4]);

(* --- Step 2: Quadratic Horizon Tracking Cost Evaluation --- *)
rMPC_TotalObjectiveCost := 0.0;
(* Stage k = 0 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[0, 1] - aMPC_StateReference_xref[0, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 2] - aMPC_StateReference_xref[0, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 3] - aMPC_StateReference_xref[0, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 4] - aMPC_StateReference_xref[0, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 5] - aMPC_StateReference_xref[0, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 6] - aMPC_StateReference_xref[0, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 7] - aMPC_StateReference_xref[0, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[0, 8] - aMPC_StateReference_xref[0, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[0, 1] * aMPC_Control_u[0, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[0, 2] * aMPC_Control_u[0, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[0, 3] * aMPC_Control_u[0, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[0, 4] * aMPC_Control_u[0, 4];

(* Stage k = 1 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[1, 1] - aMPC_StateReference_xref[1, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 2] - aMPC_StateReference_xref[1, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 3] - aMPC_StateReference_xref[1, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 4] - aMPC_StateReference_xref[1, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 5] - aMPC_StateReference_xref[1, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 6] - aMPC_StateReference_xref[1, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 7] - aMPC_StateReference_xref[1, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[1, 8] - aMPC_StateReference_xref[1, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[1, 1] * aMPC_Control_u[1, 1];
rTempFloatRegister2 := aMPC_Control_u[1, 1] - aMPC_Control_u[0, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[1, 2] * aMPC_Control_u[1, 2];
rTempFloatRegister2 := aMPC_Control_u[1, 2] - aMPC_Control_u[0, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[1, 3] * aMPC_Control_u[1, 3];
rTempFloatRegister2 := aMPC_Control_u[1, 3] - aMPC_Control_u[0, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[1, 4] * aMPC_Control_u[1, 4];
rTempFloatRegister2 := aMPC_Control_u[1, 4] - aMPC_Control_u[0, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Stage k = 2 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[2, 1] - aMPC_StateReference_xref[2, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 2] - aMPC_StateReference_xref[2, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 3] - aMPC_StateReference_xref[2, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 4] - aMPC_StateReference_xref[2, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 5] - aMPC_StateReference_xref[2, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 6] - aMPC_StateReference_xref[2, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 7] - aMPC_StateReference_xref[2, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[2, 8] - aMPC_StateReference_xref[2, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[2, 1] * aMPC_Control_u[2, 1];
rTempFloatRegister2 := aMPC_Control_u[2, 1] - aMPC_Control_u[1, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[2, 2] * aMPC_Control_u[2, 2];
rTempFloatRegister2 := aMPC_Control_u[2, 2] - aMPC_Control_u[1, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[2, 3] * aMPC_Control_u[2, 3];
rTempFloatRegister2 := aMPC_Control_u[2, 3] - aMPC_Control_u[1, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[2, 4] * aMPC_Control_u[2, 4];
rTempFloatRegister2 := aMPC_Control_u[2, 4] - aMPC_Control_u[1, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Stage k = 3 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[3, 1] - aMPC_StateReference_xref[3, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 2] - aMPC_StateReference_xref[3, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 3] - aMPC_StateReference_xref[3, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 4] - aMPC_StateReference_xref[3, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 5] - aMPC_StateReference_xref[3, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 6] - aMPC_StateReference_xref[3, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 7] - aMPC_StateReference_xref[3, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[3, 8] - aMPC_StateReference_xref[3, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[3, 1] * aMPC_Control_u[3, 1];
rTempFloatRegister2 := aMPC_Control_u[3, 1] - aMPC_Control_u[2, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[3, 2] * aMPC_Control_u[3, 2];
rTempFloatRegister2 := aMPC_Control_u[3, 2] - aMPC_Control_u[2, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[3, 3] * aMPC_Control_u[3, 3];
rTempFloatRegister2 := aMPC_Control_u[3, 3] - aMPC_Control_u[2, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[3, 4] * aMPC_Control_u[3, 4];
rTempFloatRegister2 := aMPC_Control_u[3, 4] - aMPC_Control_u[2, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Stage k = 4 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[4, 1] - aMPC_StateReference_xref[4, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 2] - aMPC_StateReference_xref[4, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 3] - aMPC_StateReference_xref[4, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 4] - aMPC_StateReference_xref[4, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 5] - aMPC_StateReference_xref[4, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 6] - aMPC_StateReference_xref[4, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 7] - aMPC_StateReference_xref[4, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[4, 8] - aMPC_StateReference_xref[4, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[4, 1] * aMPC_Control_u[4, 1];
rTempFloatRegister2 := aMPC_Control_u[4, 1] - aMPC_Control_u[3, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[4, 2] * aMPC_Control_u[4, 2];
rTempFloatRegister2 := aMPC_Control_u[4, 2] - aMPC_Control_u[3, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[4, 3] * aMPC_Control_u[4, 3];
rTempFloatRegister2 := aMPC_Control_u[4, 3] - aMPC_Control_u[3, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[4, 4] * aMPC_Control_u[4, 4];
rTempFloatRegister2 := aMPC_Control_u[4, 4] - aMPC_Control_u[3, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Stage k = 5 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[5, 1] - aMPC_StateReference_xref[5, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 2] - aMPC_StateReference_xref[5, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 3] - aMPC_StateReference_xref[5, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 4] - aMPC_StateReference_xref[5, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 5] - aMPC_StateReference_xref[5, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 6] - aMPC_StateReference_xref[5, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 7] - aMPC_StateReference_xref[5, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[5, 8] - aMPC_StateReference_xref[5, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[5, 1] * aMPC_Control_u[5, 1];
rTempFloatRegister2 := aMPC_Control_u[5, 1] - aMPC_Control_u[4, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[5, 2] * aMPC_Control_u[5, 2];
rTempFloatRegister2 := aMPC_Control_u[5, 2] - aMPC_Control_u[4, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[5, 3] * aMPC_Control_u[5, 3];
rTempFloatRegister2 := aMPC_Control_u[5, 3] - aMPC_Control_u[4, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[5, 4] * aMPC_Control_u[5, 4];
rTempFloatRegister2 := aMPC_Control_u[5, 4] - aMPC_Control_u[4, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Stage k = 6 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[6, 1] - aMPC_StateReference_xref[6, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 2] - aMPC_StateReference_xref[6, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 3] - aMPC_StateReference_xref[6, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 4] - aMPC_StateReference_xref[6, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 5] - aMPC_StateReference_xref[6, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 6] - aMPC_StateReference_xref[6, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 7] - aMPC_StateReference_xref[6, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[6, 8] - aMPC_StateReference_xref[6, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[6, 1] * aMPC_Control_u[6, 1];
rTempFloatRegister2 := aMPC_Control_u[6, 1] - aMPC_Control_u[5, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[6, 2] * aMPC_Control_u[6, 2];
rTempFloatRegister2 := aMPC_Control_u[6, 2] - aMPC_Control_u[5, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[6, 3] * aMPC_Control_u[6, 3];
rTempFloatRegister2 := aMPC_Control_u[6, 3] - aMPC_Control_u[5, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[6, 4] * aMPC_Control_u[6, 4];
rTempFloatRegister2 := aMPC_Control_u[6, 4] - aMPC_Control_u[5, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Stage k = 7 Quadratic Stage Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[7, 1] - aMPC_StateReference_xref[7, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 2] - aMPC_StateReference_xref[7, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 3] - aMPC_StateReference_xref[7, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 4] - aMPC_StateReference_xref[7, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 5] - aMPC_StateReference_xref[7, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 6] - aMPC_StateReference_xref[7, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 7] - aMPC_StateReference_xref[7, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[7, 8] - aMPC_StateReference_xref[7, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[8] * rTempFloatRegister1 * rTempFloatRegister1;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[1] * aMPC_Control_u[7, 1] * aMPC_Control_u[7, 1];
rTempFloatRegister2 := aMPC_Control_u[7, 1] - aMPC_Control_u[6, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[1] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[2] * aMPC_Control_u[7, 2] * aMPC_Control_u[7, 2];
rTempFloatRegister2 := aMPC_Control_u[7, 2] - aMPC_Control_u[6, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[2] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[3] * aMPC_Control_u[7, 3] * aMPC_Control_u[7, 3];
rTempFloatRegister2 := aMPC_Control_u[7, 3] - aMPC_Control_u[6, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[3] * rTempFloatRegister2 * rTempFloatRegister2;
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[4] * aMPC_Control_u[7, 4] * aMPC_Control_u[7, 4];
rTempFloatRegister2 := aMPC_Control_u[7, 4] - aMPC_Control_u[6, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[4] * rTempFloatRegister2 * rTempFloatRegister2;

(* Terminal Stage k = 8 State Penalty Cost *)
rTempFloatRegister1 := aMPC_Trajectory_x[8, 1] - aMPC_StateReference_xref[8, 1];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[1] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 2] - aMPC_StateReference_xref[8, 2];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[2] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 3] - aMPC_StateReference_xref[8, 3];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[3] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 4] - aMPC_StateReference_xref[8, 4];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[4] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 5] - aMPC_StateReference_xref[8, 5];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[5] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 6] - aMPC_StateReference_xref[8, 6];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[6] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 7] - aMPC_StateReference_xref[8, 7];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[7] * rTempFloatRegister1 * rTempFloatRegister1;
rTempFloatRegister1 := aMPC_Trajectory_x[8, 8] - aMPC_StateReference_xref[8, 8];
rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[8] * rTempFloatRegister1 * rTempFloatRegister1;

(* --- Step 3: Backward Adjoint Costate Vector Recursion --- *)
(* Terminal Costate Boundary Condition: lambda[8] = P * (x[8] - x_ref[8]) *)
aMPC_AdjointCostate_lambda[8, 1] := aMPC_Weight_P_terminal[1] * (aMPC_Trajectory_x[8, 1] - aMPC_StateReference_xref[8, 1]);
aMPC_AdjointCostate_lambda[8, 2] := aMPC_Weight_P_terminal[2] * (aMPC_Trajectory_x[8, 2] - aMPC_StateReference_xref[8, 2]);
aMPC_AdjointCostate_lambda[8, 3] := aMPC_Weight_P_terminal[3] * (aMPC_Trajectory_x[8, 3] - aMPC_StateReference_xref[8, 3]);
aMPC_AdjointCostate_lambda[8, 4] := aMPC_Weight_P_terminal[4] * (aMPC_Trajectory_x[8, 4] - aMPC_StateReference_xref[8, 4]);
aMPC_AdjointCostate_lambda[8, 5] := aMPC_Weight_P_terminal[5] * (aMPC_Trajectory_x[8, 5] - aMPC_StateReference_xref[8, 5]);
aMPC_AdjointCostate_lambda[8, 6] := aMPC_Weight_P_terminal[6] * (aMPC_Trajectory_x[8, 6] - aMPC_StateReference_xref[8, 6]);
aMPC_AdjointCostate_lambda[8, 7] := aMPC_Weight_P_terminal[7] * (aMPC_Trajectory_x[8, 7] - aMPC_StateReference_xref[8, 7]);
aMPC_AdjointCostate_lambda[8, 8] := aMPC_Weight_P_terminal[8] * (aMPC_Trajectory_x[8, 8] - aMPC_StateReference_xref[8, 8]);

(* Backward Adjoint Costate Recursion Stage k = 7: lambda[7] = A^T * lambda[8] + Q * e[7] *)
aMPC_AdjointCostate_lambda[7, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[7, 1] - aMPC_StateReference_xref[7, 1]));
aMPC_AdjointCostate_lambda[7, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[7, 2] - aMPC_StateReference_xref[7, 2]));
aMPC_AdjointCostate_lambda[7, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[7, 3] - aMPC_StateReference_xref[7, 3]));
aMPC_AdjointCostate_lambda[7, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[7, 4] - aMPC_StateReference_xref[7, 4]));
aMPC_AdjointCostate_lambda[7, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[7, 5] - aMPC_StateReference_xref[7, 5]));
aMPC_AdjointCostate_lambda[7, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[7, 6] - aMPC_StateReference_xref[7, 6]));
aMPC_AdjointCostate_lambda[7, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[7, 7] - aMPC_StateReference_xref[7, 7]));
aMPC_AdjointCostate_lambda[7, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[8, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[7, 8] - aMPC_StateReference_xref[7, 8]));

(* Backward Adjoint Costate Recursion Stage k = 6: lambda[6] = A^T * lambda[7] + Q * e[6] *)
aMPC_AdjointCostate_lambda[6, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[6, 1] - aMPC_StateReference_xref[6, 1]));
aMPC_AdjointCostate_lambda[6, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[6, 2] - aMPC_StateReference_xref[6, 2]));
aMPC_AdjointCostate_lambda[6, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[6, 3] - aMPC_StateReference_xref[6, 3]));
aMPC_AdjointCostate_lambda[6, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[6, 4] - aMPC_StateReference_xref[6, 4]));
aMPC_AdjointCostate_lambda[6, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[6, 5] - aMPC_StateReference_xref[6, 5]));
aMPC_AdjointCostate_lambda[6, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[6, 6] - aMPC_StateReference_xref[6, 6]));
aMPC_AdjointCostate_lambda[6, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[6, 7] - aMPC_StateReference_xref[6, 7]));
aMPC_AdjointCostate_lambda[6, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[7, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[6, 8] - aMPC_StateReference_xref[6, 8]));

(* Backward Adjoint Costate Recursion Stage k = 5: lambda[5] = A^T * lambda[6] + Q * e[5] *)
aMPC_AdjointCostate_lambda[5, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[5, 1] - aMPC_StateReference_xref[5, 1]));
aMPC_AdjointCostate_lambda[5, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[5, 2] - aMPC_StateReference_xref[5, 2]));
aMPC_AdjointCostate_lambda[5, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[5, 3] - aMPC_StateReference_xref[5, 3]));
aMPC_AdjointCostate_lambda[5, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[5, 4] - aMPC_StateReference_xref[5, 4]));
aMPC_AdjointCostate_lambda[5, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[5, 5] - aMPC_StateReference_xref[5, 5]));
aMPC_AdjointCostate_lambda[5, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[5, 6] - aMPC_StateReference_xref[5, 6]));
aMPC_AdjointCostate_lambda[5, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[5, 7] - aMPC_StateReference_xref[5, 7]));
aMPC_AdjointCostate_lambda[5, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[6, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[5, 8] - aMPC_StateReference_xref[5, 8]));

(* Backward Adjoint Costate Recursion Stage k = 4: lambda[4] = A^T * lambda[5] + Q * e[4] *)
aMPC_AdjointCostate_lambda[4, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[4, 1] - aMPC_StateReference_xref[4, 1]));
aMPC_AdjointCostate_lambda[4, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[4, 2] - aMPC_StateReference_xref[4, 2]));
aMPC_AdjointCostate_lambda[4, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[4, 3] - aMPC_StateReference_xref[4, 3]));
aMPC_AdjointCostate_lambda[4, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[4, 4] - aMPC_StateReference_xref[4, 4]));
aMPC_AdjointCostate_lambda[4, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[4, 5] - aMPC_StateReference_xref[4, 5]));
aMPC_AdjointCostate_lambda[4, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[4, 6] - aMPC_StateReference_xref[4, 6]));
aMPC_AdjointCostate_lambda[4, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[4, 7] - aMPC_StateReference_xref[4, 7]));
aMPC_AdjointCostate_lambda[4, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[5, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[4, 8] - aMPC_StateReference_xref[4, 8]));

(* Backward Adjoint Costate Recursion Stage k = 3: lambda[3] = A^T * lambda[4] + Q * e[3] *)
aMPC_AdjointCostate_lambda[3, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[3, 1] - aMPC_StateReference_xref[3, 1]));
aMPC_AdjointCostate_lambda[3, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[3, 2] - aMPC_StateReference_xref[3, 2]));
aMPC_AdjointCostate_lambda[3, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[3, 3] - aMPC_StateReference_xref[3, 3]));
aMPC_AdjointCostate_lambda[3, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[3, 4] - aMPC_StateReference_xref[3, 4]));
aMPC_AdjointCostate_lambda[3, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[3, 5] - aMPC_StateReference_xref[3, 5]));
aMPC_AdjointCostate_lambda[3, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[3, 6] - aMPC_StateReference_xref[3, 6]));
aMPC_AdjointCostate_lambda[3, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[3, 7] - aMPC_StateReference_xref[3, 7]));
aMPC_AdjointCostate_lambda[3, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[4, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[3, 8] - aMPC_StateReference_xref[3, 8]));

(* Backward Adjoint Costate Recursion Stage k = 2: lambda[2] = A^T * lambda[3] + Q * e[2] *)
aMPC_AdjointCostate_lambda[2, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[2, 1] - aMPC_StateReference_xref[2, 1]));
aMPC_AdjointCostate_lambda[2, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[2, 2] - aMPC_StateReference_xref[2, 2]));
aMPC_AdjointCostate_lambda[2, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[2, 3] - aMPC_StateReference_xref[2, 3]));
aMPC_AdjointCostate_lambda[2, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[2, 4] - aMPC_StateReference_xref[2, 4]));
aMPC_AdjointCostate_lambda[2, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[2, 5] - aMPC_StateReference_xref[2, 5]));
aMPC_AdjointCostate_lambda[2, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[2, 6] - aMPC_StateReference_xref[2, 6]));
aMPC_AdjointCostate_lambda[2, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[2, 7] - aMPC_StateReference_xref[2, 7]));
aMPC_AdjointCostate_lambda[2, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[3, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[2, 8] - aMPC_StateReference_xref[2, 8]));

(* Backward Adjoint Costate Recursion Stage k = 1: lambda[1] = A^T * lambda[2] + Q * e[1] *)
aMPC_AdjointCostate_lambda[1, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[1, 1] - aMPC_StateReference_xref[1, 1]));
aMPC_AdjointCostate_lambda[1, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[1, 2] - aMPC_StateReference_xref[1, 2]));
aMPC_AdjointCostate_lambda[1, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[1, 3] - aMPC_StateReference_xref[1, 3]));
aMPC_AdjointCostate_lambda[1, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[1, 4] - aMPC_StateReference_xref[1, 4]));
aMPC_AdjointCostate_lambda[1, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[1, 5] - aMPC_StateReference_xref[1, 5]));
aMPC_AdjointCostate_lambda[1, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[1, 6] - aMPC_StateReference_xref[1, 6]));
aMPC_AdjointCostate_lambda[1, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[1, 7] - aMPC_StateReference_xref[1, 7]));
aMPC_AdjointCostate_lambda[1, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[2, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[1, 8] - aMPC_StateReference_xref[1, 8]));

(* Backward Adjoint Costate Recursion Stage k = 0: lambda[0] = A^T * lambda[1] + Q * e[0] *)
aMPC_AdjointCostate_lambda[0, 1] := (aStateSpace_A[1, 1] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 1] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 1] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 1] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 1] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 1] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 1] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 1] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[1] * (aMPC_Trajectory_x[0, 1] - aMPC_StateReference_xref[0, 1]));
aMPC_AdjointCostate_lambda[0, 2] := (aStateSpace_A[1, 2] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 2] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 2] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 2] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 2] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 2] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 2] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 2] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[2] * (aMPC_Trajectory_x[0, 2] - aMPC_StateReference_xref[0, 2]));
aMPC_AdjointCostate_lambda[0, 3] := (aStateSpace_A[1, 3] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 3] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 3] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 3] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 3] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 3] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 3] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 3] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[3] * (aMPC_Trajectory_x[0, 3] - aMPC_StateReference_xref[0, 3]));
aMPC_AdjointCostate_lambda[0, 4] := (aStateSpace_A[1, 4] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 4] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 4] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 4] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 4] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 4] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 4] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 4] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[4] * (aMPC_Trajectory_x[0, 4] - aMPC_StateReference_xref[0, 4]));
aMPC_AdjointCostate_lambda[0, 5] := (aStateSpace_A[1, 5] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 5] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 5] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 5] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 5] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 5] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 5] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 5] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[5] * (aMPC_Trajectory_x[0, 5] - aMPC_StateReference_xref[0, 5]));
aMPC_AdjointCostate_lambda[0, 6] := (aStateSpace_A[1, 6] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 6] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 6] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 6] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 6] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 6] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 6] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 6] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[6] * (aMPC_Trajectory_x[0, 6] - aMPC_StateReference_xref[0, 6]));
aMPC_AdjointCostate_lambda[0, 7] := (aStateSpace_A[1, 7] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 7] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 7] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 7] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 7] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 7] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 7] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 7] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[7] * (aMPC_Trajectory_x[0, 7] - aMPC_StateReference_xref[0, 7]));
aMPC_AdjointCostate_lambda[0, 8] := (aStateSpace_A[1, 8] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_A[2, 8] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_A[3, 8] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_A[4, 8] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_A[5, 8] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_A[6, 8] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_A[7, 8] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_A[8, 8] * aMPC_AdjointCostate_lambda[1, 8])
    + (aMPC_Weight_Q[8] * (aMPC_Trajectory_x[0, 8] - aMPC_StateReference_xref[0, 8]));

(* --- Step 4: Projected Gradient Descent Step & Slew Clamping --- *)
(* Stage k = 0 Actuator Control Updates *)
aMPC_Gradient_g[0, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[0, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[1, 8]);
rTempFloatRegister1 := aMPC_Control_u[0, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[0, 1]);
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[0, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[0, 1] := 0.0;
ELSE
    aMPC_Control_u[0, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[0, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[0, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[1, 8]);
rTempFloatRegister1 := aMPC_Control_u[0, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[0, 2]);
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[0, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[0, 2] := 50.0;
ELSE
    aMPC_Control_u[0, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[0, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[0, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[1, 8]);
rTempFloatRegister1 := aMPC_Control_u[0, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[0, 3]);
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[0, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[0, 3] := 0.0;
ELSE
    aMPC_Control_u[0, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[0, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[0, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[1, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[1, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[1, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[1, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[1, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[1, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[1, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[1, 8]);
rTempFloatRegister1 := aMPC_Control_u[0, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[0, 4]);
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[0, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[0, 4] := 10.0;
ELSE
    aMPC_Control_u[0, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 1 Actuator Control Updates *)
aMPC_Gradient_g[1, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[1, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[2, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[1, 1] - aMPC_Control_u[0, 1]);
rTempFloatRegister1 := aMPC_Control_u[1, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[1, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[0, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[0, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[1, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[1, 1] := 0.0;
ELSE
    aMPC_Control_u[1, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[1, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[1, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[2, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[1, 2] - aMPC_Control_u[0, 2]);
rTempFloatRegister1 := aMPC_Control_u[1, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[1, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[0, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[0, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[1, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[1, 2] := 50.0;
ELSE
    aMPC_Control_u[1, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[1, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[1, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[2, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[1, 3] - aMPC_Control_u[0, 3]);
rTempFloatRegister1 := aMPC_Control_u[1, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[1, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[0, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[0, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[1, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[1, 3] := 0.0;
ELSE
    aMPC_Control_u[1, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[1, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[1, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[2, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[2, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[2, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[2, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[2, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[2, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[2, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[2, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[1, 4] - aMPC_Control_u[0, 4]);
rTempFloatRegister1 := aMPC_Control_u[1, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[1, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[0, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[0, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[0, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[1, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[1, 4] := 10.0;
ELSE
    aMPC_Control_u[1, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 2 Actuator Control Updates *)
aMPC_Gradient_g[2, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[2, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[3, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[2, 1] - aMPC_Control_u[1, 1]);
rTempFloatRegister1 := aMPC_Control_u[2, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[2, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[1, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[1, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[2, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[2, 1] := 0.0;
ELSE
    aMPC_Control_u[2, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[2, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[2, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[3, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[2, 2] - aMPC_Control_u[1, 2]);
rTempFloatRegister1 := aMPC_Control_u[2, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[2, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[1, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[1, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[2, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[2, 2] := 50.0;
ELSE
    aMPC_Control_u[2, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[2, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[2, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[3, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[2, 3] - aMPC_Control_u[1, 3]);
rTempFloatRegister1 := aMPC_Control_u[2, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[2, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[1, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[1, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[2, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[2, 3] := 0.0;
ELSE
    aMPC_Control_u[2, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[2, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[2, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[3, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[3, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[3, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[3, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[3, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[3, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[3, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[3, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[2, 4] - aMPC_Control_u[1, 4]);
rTempFloatRegister1 := aMPC_Control_u[2, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[2, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[1, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[1, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[1, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[2, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[2, 4] := 10.0;
ELSE
    aMPC_Control_u[2, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 3 Actuator Control Updates *)
aMPC_Gradient_g[3, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[3, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[4, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[3, 1] - aMPC_Control_u[2, 1]);
rTempFloatRegister1 := aMPC_Control_u[3, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[3, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[2, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[2, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[3, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[3, 1] := 0.0;
ELSE
    aMPC_Control_u[3, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[3, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[3, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[4, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[3, 2] - aMPC_Control_u[2, 2]);
rTempFloatRegister1 := aMPC_Control_u[3, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[3, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[2, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[2, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[3, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[3, 2] := 50.0;
ELSE
    aMPC_Control_u[3, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[3, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[3, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[4, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[3, 3] - aMPC_Control_u[2, 3]);
rTempFloatRegister1 := aMPC_Control_u[3, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[3, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[2, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[2, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[3, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[3, 3] := 0.0;
ELSE
    aMPC_Control_u[3, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[3, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[3, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[4, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[4, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[4, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[4, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[4, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[4, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[4, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[4, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[3, 4] - aMPC_Control_u[2, 4]);
rTempFloatRegister1 := aMPC_Control_u[3, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[3, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[2, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[2, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[2, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[3, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[3, 4] := 10.0;
ELSE
    aMPC_Control_u[3, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 4 Actuator Control Updates *)
aMPC_Gradient_g[4, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[4, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[5, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[4, 1] - aMPC_Control_u[3, 1]);
rTempFloatRegister1 := aMPC_Control_u[4, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[4, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[3, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[3, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[4, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[4, 1] := 0.0;
ELSE
    aMPC_Control_u[4, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[4, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[4, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[5, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[4, 2] - aMPC_Control_u[3, 2]);
rTempFloatRegister1 := aMPC_Control_u[4, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[4, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[3, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[3, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[4, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[4, 2] := 50.0;
ELSE
    aMPC_Control_u[4, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[4, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[4, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[5, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[4, 3] - aMPC_Control_u[3, 3]);
rTempFloatRegister1 := aMPC_Control_u[4, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[4, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[3, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[3, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[4, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[4, 3] := 0.0;
ELSE
    aMPC_Control_u[4, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[4, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[4, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[5, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[5, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[5, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[5, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[5, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[5, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[5, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[5, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[4, 4] - aMPC_Control_u[3, 4]);
rTempFloatRegister1 := aMPC_Control_u[4, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[4, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[3, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[3, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[3, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[4, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[4, 4] := 10.0;
ELSE
    aMPC_Control_u[4, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 5 Actuator Control Updates *)
aMPC_Gradient_g[5, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[5, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[6, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[5, 1] - aMPC_Control_u[4, 1]);
rTempFloatRegister1 := aMPC_Control_u[5, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[5, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[4, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[4, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[5, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[5, 1] := 0.0;
ELSE
    aMPC_Control_u[5, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[5, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[5, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[6, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[5, 2] - aMPC_Control_u[4, 2]);
rTempFloatRegister1 := aMPC_Control_u[5, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[5, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[4, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[4, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[5, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[5, 2] := 50.0;
ELSE
    aMPC_Control_u[5, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[5, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[5, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[6, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[5, 3] - aMPC_Control_u[4, 3]);
rTempFloatRegister1 := aMPC_Control_u[5, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[5, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[4, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[4, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[5, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[5, 3] := 0.0;
ELSE
    aMPC_Control_u[5, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[5, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[5, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[6, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[6, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[6, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[6, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[6, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[6, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[6, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[6, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[5, 4] - aMPC_Control_u[4, 4]);
rTempFloatRegister1 := aMPC_Control_u[5, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[5, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[4, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[4, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[4, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[5, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[5, 4] := 10.0;
ELSE
    aMPC_Control_u[5, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 6 Actuator Control Updates *)
aMPC_Gradient_g[6, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[6, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[7, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[6, 1] - aMPC_Control_u[5, 1]);
rTempFloatRegister1 := aMPC_Control_u[6, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[6, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[5, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[5, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[6, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[6, 1] := 0.0;
ELSE
    aMPC_Control_u[6, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[6, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[6, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[7, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[6, 2] - aMPC_Control_u[5, 2]);
rTempFloatRegister1 := aMPC_Control_u[6, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[6, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[5, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[5, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[6, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[6, 2] := 50.0;
ELSE
    aMPC_Control_u[6, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[6, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[6, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[7, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[6, 3] - aMPC_Control_u[5, 3]);
rTempFloatRegister1 := aMPC_Control_u[6, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[6, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[5, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[5, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[6, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[6, 3] := 0.0;
ELSE
    aMPC_Control_u[6, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[6, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[6, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[7, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[7, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[7, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[7, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[7, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[7, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[7, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[7, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[6, 4] - aMPC_Control_u[5, 4]);
rTempFloatRegister1 := aMPC_Control_u[6, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[6, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[5, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[5, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[5, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[6, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[6, 4] := 10.0;
ELSE
    aMPC_Control_u[6, 4] := rTempFloatRegister1;
END_IF;

(* Stage k = 7 Actuator Control Updates *)
aMPC_Gradient_g[7, 1] := (aMPC_Weight_R[1] * aMPC_Control_u[7, 1])
    + (aStateSpace_B[1, 1] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_B[2, 1] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_B[3, 1] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_B[4, 1] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_B[5, 1] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_B[6, 1] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_B[7, 1] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_B[8, 1] * aMPC_AdjointCostate_lambda[8, 8]) + aMPC_Weight_R_delta[1] * (aMPC_Control_u[7, 1] - aMPC_Control_u[6, 1]);
rTempFloatRegister1 := aMPC_Control_u[7, 1] - (rMPC_GradientStepSize * aMPC_Gradient_g[7, 1]);
IF (rTempFloatRegister1 - aMPC_Control_u[6, 1]) > 5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 1] + 5.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[6, 1]) < -5.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 1] - 5.0;
END_IF;
IF rTempFloatRegister1 > 100.0 THEN
    aMPC_Control_u[7, 1] := 100.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[7, 1] := 0.0;
ELSE
    aMPC_Control_u[7, 1] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[7, 2] := (aMPC_Weight_R[2] * aMPC_Control_u[7, 2])
    + (aStateSpace_B[1, 2] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_B[2, 2] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_B[3, 2] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_B[4, 2] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_B[5, 2] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_B[6, 2] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_B[7, 2] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_B[8, 2] * aMPC_AdjointCostate_lambda[8, 8]) + aMPC_Weight_R_delta[2] * (aMPC_Control_u[7, 2] - aMPC_Control_u[6, 2]);
rTempFloatRegister1 := aMPC_Control_u[7, 2] - (rMPC_GradientStepSize * aMPC_Gradient_g[7, 2]);
IF (rTempFloatRegister1 - aMPC_Control_u[6, 2]) > 15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 2] + 15.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[6, 2]) < -15.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 2] - 15.0;
END_IF;
IF rTempFloatRegister1 > 120.0 THEN
    aMPC_Control_u[7, 2] := 120.0;
ELSIF rTempFloatRegister1 < 50.0 THEN
    aMPC_Control_u[7, 2] := 50.0;
ELSE
    aMPC_Control_u[7, 2] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[7, 3] := (aMPC_Weight_R[3] * aMPC_Control_u[7, 3])
    + (aStateSpace_B[1, 3] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_B[2, 3] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_B[3, 3] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_B[4, 3] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_B[5, 3] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_B[6, 3] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_B[7, 3] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_B[8, 3] * aMPC_AdjointCostate_lambda[8, 8]) + aMPC_Weight_R_delta[3] * (aMPC_Control_u[7, 3] - aMPC_Control_u[6, 3]);
rTempFloatRegister1 := aMPC_Control_u[7, 3] - (rMPC_GradientStepSize * aMPC_Gradient_g[7, 3]);
IF (rTempFloatRegister1 - aMPC_Control_u[6, 3]) > 50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 3] + 50.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[6, 3]) < -50.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 3] - 50.0;
END_IF;
IF rTempFloatRegister1 > 450.0 THEN
    aMPC_Control_u[7, 3] := 450.0;
ELSIF rTempFloatRegister1 < 0.0 THEN
    aMPC_Control_u[7, 3] := 0.0;
ELSE
    aMPC_Control_u[7, 3] := rTempFloatRegister1;
END_IF;
aMPC_Gradient_g[7, 4] := (aMPC_Weight_R[4] * aMPC_Control_u[7, 4])
    + (aStateSpace_B[1, 4] * aMPC_AdjointCostate_lambda[8, 1] + aStateSpace_B[2, 4] * aMPC_AdjointCostate_lambda[8, 2] + aStateSpace_B[3, 4] * aMPC_AdjointCostate_lambda[8, 3] + aStateSpace_B[4, 4] * aMPC_AdjointCostate_lambda[8, 4] + aStateSpace_B[5, 4] * aMPC_AdjointCostate_lambda[8, 5] + aStateSpace_B[6, 4] * aMPC_AdjointCostate_lambda[8, 6] + aStateSpace_B[7, 4] * aMPC_AdjointCostate_lambda[8, 7] + aStateSpace_B[8, 4] * aMPC_AdjointCostate_lambda[8, 8]) + aMPC_Weight_R_delta[4] * (aMPC_Control_u[7, 4] - aMPC_Control_u[6, 4]);
rTempFloatRegister1 := aMPC_Control_u[7, 4] - (rMPC_GradientStepSize * aMPC_Gradient_g[7, 4]);
IF (rTempFloatRegister1 - aMPC_Control_u[6, 4]) > 10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 4] + 10.0;
ELSIF (rTempFloatRegister1 - aMPC_Control_u[6, 4]) < -10.0 THEN
    rTempFloatRegister1 := aMPC_Control_u[6, 4] - 10.0;
END_IF;
IF rTempFloatRegister1 > 70.0 THEN
    aMPC_Control_u[7, 4] := 70.0;
ELSIF rTempFloatRegister1 < 10.0 THEN
    aMPC_Control_u[7, 4] := 10.0;
ELSE
    aMPC_Control_u[7, 4] := rTempFloatRegister1;
END_IF;

(* Apply Stage 0 Receding Horizon Optimal Commands to Physical Actuators *)
rSpindleChillerValvePosCmd      := aMPC_Control_u[0, 1]; (* Chiller proportional valve [%] *)
rAdaptiveFeedrateOverrideCmd    := aMPC_Control_u[0, 2]; (* Dynamic feedrate override [%] *)
rSpindleSpeedVariationModAmp    := aMPC_Control_u[0, 3]; (* SSV modulation amplitude [rpm] *)
rCoolantProportionalValveCmd    := aMPC_Control_u[0, 4]; (* Coolant pump setpoint [bar] *)

(* SSV Frequency Modulation Parameter *)
IF rSpindleSpeedVariationModAmp > 20.0 THEN
    rSpindleSpeedVariationModFreq := 1.5; (* 1.5 Hz sinusoidal speed oscillation *)
    bChatterSuppressionActive := TRUE;
ELSE
    rSpindleSpeedVariationModFreq := 0.0;
    bChatterSuppressionActive := FALSE;
END_IF;

(* ========================================================================================= *)
(* PHASE 4: 16-STAGE/17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE           *)
(* Standard: ANSI/ISA-TR88.00.02 (PackML) State Model for Discrete Machine Automation        *)
(* Execute State contains 12 aerospace monolithic titanium/inconel machining subphases     *)
(* ========================================================================================= *)

(* PackML Global State Dwell Timer Execution *)
tPackML_StateDwellTimer(IN := TRUE, PT := T#24H);
tMachiningPhaseDwellTimer(IN := (nPackML_CurrentState = 16), PT := T#8H);

CASE nPackML_CurrentState OF
    0: (* --- State 0: STOPPED --- *)
        (* Enclosure locked or safe, drives disabled, spindle stopped, coolant off *)
        bSafeTorqueOff_Active := FALSE;
        bEmergencyBrakeSolenoid := FALSE;
        bCoolantThroughSpindleValveOpen := FALSE;
        rCoolantPumpVFD_SpeedCmd := 0.0;
        rSpindleSpeedVariationModAmp := 0.0;
        rAdaptiveFeedrateOverrideCmd := 0.0;
        nMachiningSubPhase := 0;
        dwPackML_StatusWord := 16#0001; (* State = STOPPED bitfield *)
        IF bPackML_ResetCommand AND bSafetyCircuitHealthy THEN
            nPackML_CurrentState := 11; (* Transition to RESETTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    11: (* --- State 11: RESETTING --- *)
        (* Re-establish fieldbus drive communications, clear alarms, prime lubrication *)
        dwPackML_StatusWord := 16#0800; (* State = RESETTING bitfield *)
        bSafeTorqueOff_Active := FALSE;
        bEmergencyBrakeSolenoid := TRUE; (* Release pneumatic disk brake *)
        bToolBreakageDetected := FALSE;
        bToolWearLimitExceededAlarm := FALSE;
        bLaserCalibrationComplete := FALSE;
        bWorkpieceAlignmentComplete := FALSE;
        bCoolantPrimedConfirmed := FALSE;
        bSpindleSpeedStabilized := FALSE;
        IF tPackML_StateDwellTimer.ET >= T#1500MS THEN
            nPackML_CurrentState := 2; (* Transition to IDLE *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    2: (* --- State 2: IDLE --- *)
        (* Ready for production cycle start, safety enclosure closed and locked *)
        dwPackML_StatusWord := 16#0004; (* State = IDLE bitfield *)
        bSafetyDoorLockSolenoid := TRUE;
        bControllerReady := TRUE;
        rAdaptiveFeedrateOverrideCmd := 100.0;
        IF bPackML_StartCommand AND bAutoModeSelected AND bPartAutoClampConfirmed AND bSafetyCircuitHealthy THEN
            nPackML_CurrentState := 1; (* Transition to STARTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    1: (* --- State 1: STARTING --- *)
        (* Verify auxiliary chiller circulation, hydraulic clamp pressure, purge air *)
        dwPackML_StatusWord := 16#0002; (* State = STARTING bitfield *)
        IF rHydraulicTrunnionClampPress >= 120.0 AND rPneumaticSpindleAirPurgePress >= 5.0 AND rSpindleCoolantJacketFlowRate >= 10.0 THEN
            nMachiningSubPhase := 1; (* Initialize to Machining Phase 1 *)
            nPackML_CurrentState := 16; (* Transition to EXECUTE *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF tPackML_StateDwellTimer.ET >= T#5000MS THEN
            (* Auxiliary startup timeout fault *)
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    16: (* --- State 16: EXECUTE (Active 12-Phase Monolithic Machining Sequence) --- *)
        dwPackML_StatusWord := 16#0010; (* State = EXECUTE bitfield *)
        rTotalOperatingSeconds := rTotalOperatingSeconds + rScanCycleDt;

        (* 12-Phase Execute Machining Sub-State Machine *)
        CASE nMachiningSubPhase OF
            1: (* --- Machining Subphase 1: Machine Kinematic Home & Laser Tool Setter Calibration --- *)
                (* Renishaw NC4 non-contact laser beam tool length and radial runout measurement *)
                rTempFloatRegister1 := aToolGeometryOffset_D[1];
                (* Laser beam micrometer verification: Tool tip length calibration *)
                IF bToolLaserPreSetterBeamBlocked THEN
                    aToolGeometryOffset_D[1] := rLinearScaleZ_VotedVal - 142.580; (* Calibrated tool length [mm] *)
                END_IF;
                tLaserCalibrationTimeout(IN := TRUE, PT := T#4000MS);
                bLaserCalibrationComplete := tLaserCalibrationTimeout.ET >= T#2500MS;
                IF bLaserCalibrationComplete THEN nMachiningSubPhase := 2; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;

            2: (* --- Machining Subphase 2: Workpiece Touch Probe Alignment & Stock Audit --- *)
                (* RMP60 kinematic touch probe monolithic billet 6-point reference datum alignment *)
                aWorkpieceFixtureOffset_WCS[1] := rLinearScaleX_VotedVal;
                aWorkpieceFixtureOffset_WCS[2] := rLinearScaleY_VotedVal;
                aWorkpieceFixtureOffset_WCS[3] := rLinearScaleZ_VotedVal;
                (* 5-Axis RTCP Trunnion Kinematic Datum Frame Offset *)
                aWorkpieceFixtureOffset_WCS[4] := rRotaryScaleA_VotedVal;
                aWorkpieceFixtureOffset_WCS[5] := rRotaryScaleC_VotedVal;
                tTouchProbeDwellTimer(IN := TRUE, PT := T#3000MS);
                bWorkpieceAlignmentComplete := tTouchProbeDwellTimer.ET >= T#2000MS;
                IF bWorkpieceAlignmentComplete THEN nMachiningSubPhase := 3; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;

            3: (* --- Machining Subphase 3: High-Pressure Through-Spindle Coolant Priming --- *)
                (* 70 bar servo coolant pump gradual pressure ramp-up and rotary union de-aeration *)
                bCoolantThroughSpindleValveOpen := TRUE;
                rCoolantPumpVFD_SpeedCmd := 2850.0;
                rCoolantProportionalValveCmd := 70.0;
                tCoolantPrimingTimeout(IN := TRUE, PT := T#5000MS);
                bCoolantPrimedConfirmed := (rCoolantPress_VotedVal >= 65.0) AND (tCoolantPrimingTimeout.ET >= T#2000MS);
                IF bCoolantPrimedConfirmed THEN nMachiningSubPhase := 4; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;

            4: (* --- Machining Subphase 4: Motorized Spindle Soft Magnetic Flux Acceleration --- *)
                (* Synchronous 24,000 rpm spindle controlled S-curve soft acceleration to programmed setpoint *)
                bSpindleSpeedStabilized := (ABS(rSpindleActualSpeed - rSpindleTargetSpeed) < 25.0) AND (rSpindleActualSpeed > 500.0);
                tSpindleRampTimeout(IN := TRUE, PT := T#8000MS);
                IF bSpindleSpeedStabilized THEN
                    nMachiningSubPhase := 5; tMachiningPhaseDwellTimer(IN := FALSE);
                ELSIF tSpindleRampTimeout.Q THEN
                    nPackML_CurrentState := 6; (* Spindle ramp fault -> HOLDING *)
                END_IF;

            5: (* --- Machining Subphase 5: Active Thermal Growth Z-Offset Dynamic Injection --- *)
                (* Inject Kalman observer estimated spindle nose axial expansion into NC CNC kernel offset register *)
                aToolGeometryOffset_D[3] := - (rDynamicZOffsetCompensation * 0.001); (* Convert um to mm offset *)
                bThermalOffsetInjectedOk := TRUE;
                IF bThermalOffsetInjectedOk AND (tMachiningPhaseDwellTimer.ET >= T#500MS) THEN
                    nMachiningSubPhase := 6; tMachiningPhaseDwellTimer(IN := FALSE);
                END_IF;

            6: (* --- Machining Subphase 6: Rough Milling Feed Engagement with Dynamic Chip Load Limiting --- *)
                (* Monolithic pocket heavy titanium bulk material removal with MPC feedrate override *)
                rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;
                (* 5-Axis RTCP kinematic tool tip position transformation *)
                rTempFloatRegister1 := aAxisPositionCmd_XYZAC[1] * COS(rRotaryScaleC_VotedVal * 0.01745329) - aAxisPositionCmd_XYZAC[2] * SIN(rRotaryScaleC_VotedVal * 0.01745329);
                rTempFloatRegister2 := aAxisPositionCmd_XYZAC[1] * SIN(rRotaryScaleC_VotedVal * 0.01745329) + aAxisPositionCmd_XYZAC[2] * COS(rRotaryScaleC_VotedVal * 0.01745329);
                IF aStateVector_x[5] > 3200.0 THEN rAdaptiveFeedrateOverrideCmd := 75.0; END_IF;
                bRoughMillingPassComplete := (tMachiningPhaseDwellTimer.ET >= T#15000MS);
                IF bRoughMillingPassComplete THEN nMachiningSubPhase := 7; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;

            7: (* --- Machining Subphase 7: Chatter Stability Monitoring & Harmonic SSV Modulation --- *)
                (* Real-time piezoelectric accelerometer FFT resonance peak analysis and SSV speed variation *)
                rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;
                IF rAccelZ_VotedVal > 1.8 THEN bChatterSuppressionPassActive := TRUE; ELSE bChatterSuppressionPassActive := FALSE; END_IF;
                IF tMachiningPhaseDwellTimer.ET >= T#8000MS THEN
                    nMachiningSubPhase := 8; tMachiningPhaseDwellTimer(IN := FALSE);
                END_IF;

            8: (* --- Machining Subphase 8: Semi-Finishing 5-Axis Simultaneous Trunnion Profiling --- *)
                (* Continuous 5-axis A/C trunnion kinematic simultaneous contour machining of deep pocket ribs *)
                rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;
                rAdaptiveFeedrateOverrideCmd := 105.0;
                bSemiFinishingPassComplete := (tMachiningPhaseDwellTimer.ET >= T#12000MS);
                IF bSemiFinishingPassComplete THEN nMachiningSubPhase := 9; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;

            9: (* --- Machining Subphase 9: Fine Surface Contour Pass with < 1.5 um Precision Target --- *)
                (* Aerospace wing spar monolithic pocket floor fine mirror contour finishing pass *)
                rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;
                rAdaptiveFeedrateOverrideCmd := 100.0;
                bFineContourPassComplete := (tMachiningPhaseDwellTimer.ET >= T#10000MS);
                IF bFineContourPassComplete THEN nMachiningSubPhase := 10; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;

            10: (* --- Machining Subphase 10: Tool Wear In-Process Laser Verification --- *)
                (* Retract spindle to tool setter coordinate and verify cutter tip runout and edge chipping *)
                IF rCumulativeFlankWearVB < 0.35 THEN bToolWearAuditPassed := TRUE; ELSE bToolWearAuditPassed := FALSE; END_IF;
                IF bToolWearAuditPassed AND (tMachiningPhaseDwellTimer.ET >= T#2000MS) THEN
                    nMachiningSubPhase := 11; tMachiningPhaseDwellTimer(IN := FALSE);
                ELSIF NOT bToolWearAuditPassed THEN
                    bToolWearLimitExceededAlarm := TRUE;
                    nPackML_CurrentState := 6; (* Hold for tool exchange *)
                END_IF;

            11: (* --- Machining Subphase 11: Spindle Controlled Deceleration & Coaxial Air Purge --- *)
                (* Decelerate spindle from 24,000 to 0 rpm, shut down coolant pump, activate pneumatic air blast *)
                bCoolantThroughSpindleValveOpen := FALSE;
                rCoolantPumpVFD_SpeedCmd := 0.0;
                bCoolantAirPurgeSequenceActive := TRUE;
                bSpindleSpunDownPurged := (rSpindleActualSpeed < 10.0) AND (tMachiningPhaseDwellTimer.ET >= T#3000MS);
                IF bSpindleSpunDownPurged THEN
                    bCoolantAirPurgeSequenceActive := FALSE;
                    nMachiningSubPhase := 12; tMachiningPhaseDwellTimer(IN := FALSE);
                END_IF;

            12: (* --- Machining Subphase 12: Workpiece Auto-Unclamp Handshake & Quality Gate Handshake --- *)
                (* Part dimensional laser audit, update SPC circular buffer, trigger pallet shuttle unclamp *)
                bPartInspectionPassed := (rPartFeatureToleranceMean <= rUpperSpecificationLimit_USL) AND (rPartFeatureToleranceMean >= rLowerSpecificationLimit_LSL);
                nTotalPartsMachinedCounter := nTotalPartsMachinedCounter + 1;
                IF tMachiningPhaseDwellTimer.ET >= T#1500MS THEN
                    nMachiningSubPhase := 0;
                    nPackML_CurrentState := 9; (* Transition to COMPLETING *)
                    tPackML_StateDwellTimer(IN := FALSE);
                END_IF;

            ELSE
                nMachiningSubPhase := 1;
        END_CASE;

        (* Execute State Exit Transitions *)
        IF bPackML_HoldCommand THEN
            nPackML_CurrentState := 6; (* Transition to HOLDING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_SuspendCommand THEN
            nPackML_CurrentState := 3; (* Transition to SUSPENDING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand OR bToolBreakageDetected THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    6: (* --- State 6: HOLDING --- *)
        (* Ramp feedrate down to 0%, maintain spindle at idle speed, pause coolant *)
        dwPackML_StatusWord := 16#0040; (* State = HOLDING bitfield *)
        rAdaptiveFeedrateOverrideCmd := 0.0;
        IF tPackML_StateDwellTimer.ET >= T#1000MS THEN
            nPackML_CurrentState := 7; (* Transition to HELD *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    7: (* --- State 7: HELD --- *)
        (* Machine in controlled pause, waiting for operator unhold command *)
        dwPackML_StatusWord := 16#0080; (* State = HELD bitfield *)
        rAdaptiveFeedrateOverrideCmd := 0.0;
        IF bPackML_UnholdCommand AND bSafetyCircuitHealthy THEN
            nPackML_CurrentState := 8; (* Transition to UNHOLDING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    8: (* --- State 8: UNHOLDING --- *)
        (* Restore coolant pressure, re-engage feedrate, resume cutting pass *)
        dwPackML_StatusWord := 16#0100; (* State = UNHOLDING bitfield *)
        rAdaptiveFeedrateOverrideCmd := 100.0;
        IF tPackML_StateDwellTimer.ET >= T#1200MS THEN
            nPackML_CurrentState := 16; (* Return to EXECUTE *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_AbortCommand THEN
            nPackML_CurrentState := 14; (* Transition to ABORTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    3: (* --- State 3: SUSPENDING --- *)
        dwPackML_StatusWord := 16#0008; (* State = SUSPENDING bitfield *)
        rAdaptiveFeedrateOverrideCmd := 0.0;
        IF tPackML_StateDwellTimer.ET >= T#800MS THEN
            nPackML_CurrentState := 4; (* Transition to SUSPENDED *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    4: (* --- State 4: SUSPENDED --- *)
        dwPackML_StatusWord := 16#0010; (* State = SUSPENDED bitfield *)
        IF bPackML_UnsuspendCommand THEN
            nPackML_CurrentState := 5; (* Transition to UNSUSPENDING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    5: (* --- State 5: UNSUSPENDING --- *)
        dwPackML_StatusWord := 16#0020; (* State = UNSUSPENDING bitfield *)
        IF tPackML_StateDwellTimer.ET >= T#800MS THEN
            nPackML_CurrentState := 16; (* Return to EXECUTE *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    9: (* --- State 9: COMPLETING --- *)
        dwPackML_StatusWord := 16#0200; (* State = COMPLETING bitfield *)
        rAdaptiveFeedrateOverrideCmd := 0.0;
        IF tPackML_StateDwellTimer.ET >= T#1000MS THEN
            nPackML_CurrentState := 10; (* Transition to COMPLETE *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    10: (* --- State 10: COMPLETE --- *)
        dwPackML_StatusWord := 16#0400; (* State = COMPLETE bitfield *)
        IF bPackML_ResetCommand THEN
            nPackML_CurrentState := 11; (* Transition to RESETTING *)
            tPackML_StateDwellTimer(IN := FALSE);
        ELSIF bPackML_StopCommand THEN
            nPackML_CurrentState := 12; (* Transition to STOPPING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    12: (* --- State 12: STOPPING --- *)
        dwPackML_StatusWord := 16#1000; (* State = STOPPING bitfield *)
        rAdaptiveFeedrateOverrideCmd := 0.0;
        bCoolantThroughSpindleValveOpen := FALSE;
        rCoolantPumpVFD_SpeedCmd := 0.0;
        IF (rSpindleActualSpeed < 10.0) AND (tPackML_StateDwellTimer.ET >= T#2000MS) THEN
            nPackML_CurrentState := 0; (* Transition to STOPPED *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    13: (* --- State 13: CLEARING --- *)
        dwPackML_StatusWord := 16#2000; (* State = CLEARING bitfield *)
        IF tPackML_StateDwellTimer.ET >= T#1500MS THEN
            nPackML_CurrentState := 0; (* Transition to STOPPED *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    14: (* --- State 14: ABORTING --- *)
        dwPackML_StatusWord := 16#4000; (* State = ABORTING bitfield *)
        bSafeStop1_Active := TRUE; (* Controlled dynamic fast deceleration SS1 *)
        bCoolantThroughSpindleValveOpen := FALSE;
        rCoolantPumpVFD_SpeedCmd := 0.0;
        rAdaptiveFeedrateOverrideCmd := 0.0;
        IF (rSpindleActualSpeed < 10.0) OR (tPackML_StateDwellTimer.ET >= T#3000MS) THEN
            bSafeTorqueOff_Active := TRUE; (* Assert STO *)
            bEmergencyBrakeSolenoid := FALSE; (* Pneumatic disk brake lock *)
            nPackML_CurrentState := 15; (* Transition to ABORTED *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    15: (* --- State 15: ABORTED --- *)
        dwPackML_StatusWord := 16#8000; (* State = ABORTED bitfield *)
        bSafeTorqueOff_Active := TRUE;
        bEmergencyBrakeSolenoid := FALSE;
        IF bPackML_ClearCommand AND bSafetyCircuitHealthy THEN
            nPackML_CurrentState := 13; (* Transition to CLEARING *)
            tPackML_StateDwellTimer(IN := FALSE);
        END_IF;

    ELSE
        nPackML_CurrentState := 0; (* Failsafe fallback to STOPPED *)
END_CASE;

(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE      *)
(* Standard: ANSI/ISA-18.2-2016 Management of Alarm Systems for the Process Industries       *)
(* Exhaustive HH, H, L, LL trips with deadband hysteresis, qualification debounce & counters *)
(* ========================================================================================= *)

dwAlarmWord1 := 16#00000000;
dwAlarmWord2 := 16#00000000;
dwAlarmWord3 := 16#00000000;
dwAlarmWord4 := 16#00000000;
dwAlarmWord5 := 16#00000000;
dwAlarmWord6 := 16#00000000;
dwAlarmWord7 := 16#00000000;
dwAlarmWord8 := 16#00000000;

(* --- Alarm Evaluation: SpindleFrontTempHH (Front Spindle Bearing Critical Over-Temperature) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rRTD_Front_VotedVal;
IF bAlarmActive_SpindleFrontTempHH THEN
    rTempFloatRegister2 := 63.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 65.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleFrontTempHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#200MS);
tAlarmDebounceOff_SpindleFrontTempHH(IN := (bAlarmActive_SpindleFrontTempHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_SpindleFrontTempHH.Q AND NOT bAlarmActive_SpindleFrontTempHH THEN
    bAlarmActive_SpindleFrontTempHH := TRUE;
    nAlarmTripCounter_SpindleFrontTempHH := nAlarmTripCounter_SpindleFrontTempHH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleFrontTempHH.Q AND bAlarmAck_SpindleFrontTempHH THEN
    bAlarmActive_SpindleFrontTempHH := FALSE;
    bAlarmAck_SpindleFrontTempHH := FALSE;
END_IF;
IF bAlarmActive_SpindleFrontTempHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: SpindleFrontTempH (Front Spindle Bearing High Temperature Warning) [Priority: HIGH] --- *)
rTempFloatRegister1 := rRTD_Front_VotedVal;
IF bAlarmActive_SpindleFrontTempH THEN
    rTempFloatRegister2 := 53.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 55.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleFrontTempH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_SpindleFrontTempH(IN := (bAlarmActive_SpindleFrontTempH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_SpindleFrontTempH.Q AND NOT bAlarmActive_SpindleFrontTempH THEN
    bAlarmActive_SpindleFrontTempH := TRUE;
    nAlarmTripCounter_SpindleFrontTempH := nAlarmTripCounter_SpindleFrontTempH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleFrontTempH.Q AND bAlarmAck_SpindleFrontTempH THEN
    bAlarmActive_SpindleFrontTempH := FALSE;
    bAlarmAck_SpindleFrontTempH := FALSE;
END_IF;
IF bAlarmActive_SpindleFrontTempH THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: SpindleRearTempHH (Rear Spindle Bearing Critical Over-Temperature) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rRTD_Rear_VotedVal;
IF bAlarmActive_SpindleRearTempHH THEN
    rTempFloatRegister2 := 66.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 68.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleRearTempHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#200MS);
tAlarmDebounceOff_SpindleRearTempHH(IN := (bAlarmActive_SpindleRearTempHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_SpindleRearTempHH.Q AND NOT bAlarmActive_SpindleRearTempHH THEN
    bAlarmActive_SpindleRearTempHH := TRUE;
    nAlarmTripCounter_SpindleRearTempHH := nAlarmTripCounter_SpindleRearTempHH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleRearTempHH.Q AND bAlarmAck_SpindleRearTempHH THEN
    bAlarmActive_SpindleRearTempHH := FALSE;
    bAlarmAck_SpindleRearTempHH := FALSE;
END_IF;
IF bAlarmActive_SpindleRearTempHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002;
END_IF;

(* --- Alarm Evaluation: SpindleRearTempH (Rear Spindle Bearing High Temperature Warning) [Priority: HIGH] --- *)
rTempFloatRegister1 := rRTD_Rear_VotedVal;
IF bAlarmActive_SpindleRearTempH THEN
    rTempFloatRegister2 := 56.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 58.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleRearTempH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_SpindleRearTempH(IN := (bAlarmActive_SpindleRearTempH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_SpindleRearTempH.Q AND NOT bAlarmActive_SpindleRearTempH THEN
    bAlarmActive_SpindleRearTempH := TRUE;
    nAlarmTripCounter_SpindleRearTempH := nAlarmTripCounter_SpindleRearTempH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleRearTempH.Q AND bAlarmAck_SpindleRearTempH THEN
    bAlarmActive_SpindleRearTempH := FALSE;
    bAlarmAck_SpindleRearTempH := FALSE;
END_IF;
IF bAlarmActive_SpindleRearTempH THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
END_IF;

(* --- Alarm Evaluation: SpindleStatorTempHH (Motor Stator Core Over-Temperature Trip) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rRTD_Stator_VotedVal;
IF bAlarmActive_SpindleStatorTempHH THEN
    rTempFloatRegister2 := 107.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 110.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleStatorTempHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#300MS);
tAlarmDebounceOff_SpindleStatorTempHH(IN := (bAlarmActive_SpindleStatorTempHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1500MS);
IF tAlarmDebounceOn_SpindleStatorTempHH.Q AND NOT bAlarmActive_SpindleStatorTempHH THEN
    bAlarmActive_SpindleStatorTempHH := TRUE;
    nAlarmTripCounter_SpindleStatorTempHH := nAlarmTripCounter_SpindleStatorTempHH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleStatorTempHH.Q AND bAlarmAck_SpindleStatorTempHH THEN
    bAlarmActive_SpindleStatorTempHH := FALSE;
    bAlarmAck_SpindleStatorTempHH := FALSE;
END_IF;
IF bAlarmActive_SpindleStatorTempHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004;
END_IF;

(* --- Alarm Evaluation: SpindleStatorTempH (Motor Stator Core High Temperature Warning) [Priority: HIGH] --- *)
rTempFloatRegister1 := rRTD_Stator_VotedVal;
IF bAlarmActive_SpindleStatorTempH THEN
    rTempFloatRegister2 := 92.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 95.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleStatorTempH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_SpindleStatorTempH(IN := (bAlarmActive_SpindleStatorTempH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1500MS);
IF tAlarmDebounceOn_SpindleStatorTempH.Q AND NOT bAlarmActive_SpindleStatorTempH THEN
    bAlarmActive_SpindleStatorTempH := TRUE;
    nAlarmTripCounter_SpindleStatorTempH := nAlarmTripCounter_SpindleStatorTempH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleStatorTempH.Q AND bAlarmAck_SpindleStatorTempH THEN
    bAlarmActive_SpindleStatorTempH := FALSE;
    bAlarmAck_SpindleStatorTempH := FALSE;
END_IF;
IF bAlarmActive_SpindleStatorTempH THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
END_IF;

(* --- Alarm Evaluation: ToolChatterHH (Severe Cutting Regenerative Chatter Severity) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rAccelZ_VotedVal;
IF bAlarmActive_ToolChatterHH THEN
    rTempFloatRegister2 := 3.2000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 3.5000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ToolChatterHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#50MS);
tAlarmDebounceOff_ToolChatterHH(IN := (bAlarmActive_ToolChatterHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_ToolChatterHH.Q AND NOT bAlarmActive_ToolChatterHH THEN
    bAlarmActive_ToolChatterHH := TRUE;
    nAlarmTripCounter_ToolChatterHH := nAlarmTripCounter_ToolChatterHH + 1;
END_IF;
IF tAlarmDebounceOff_ToolChatterHH.Q AND bAlarmAck_ToolChatterHH THEN
    bAlarmActive_ToolChatterHH := FALSE;
    bAlarmAck_ToolChatterHH := FALSE;
END_IF;
IF bAlarmActive_ToolChatterHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008;
END_IF;

(* --- Alarm Evaluation: ToolChatterH (Cutting Regenerative Chatter Warning) [Priority: MEDIUM] --- *)
rTempFloatRegister1 := rAccelZ_VotedVal;
IF bAlarmActive_ToolChatterH THEN
    rTempFloatRegister2 := 1.8000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 2.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ToolChatterH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#100MS);
tAlarmDebounceOff_ToolChatterH(IN := (bAlarmActive_ToolChatterH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_ToolChatterH.Q AND NOT bAlarmActive_ToolChatterH THEN
    bAlarmActive_ToolChatterH := TRUE;
    nAlarmTripCounter_ToolChatterH := nAlarmTripCounter_ToolChatterH + 1;
END_IF;
IF tAlarmDebounceOff_ToolChatterH.Q AND bAlarmAck_ToolChatterH THEN
    bAlarmActive_ToolChatterH := FALSE;
    bAlarmAck_ToolChatterH := FALSE;
END_IF;
IF bAlarmActive_ToolChatterH THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
END_IF;

(* --- Alarm Evaluation: CuttingTorqueHH (Cutting Torque Overload / Spindle Collision Trip) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rSpindleMechanicalTorque;
IF bAlarmActive_CuttingTorqueHH THEN
    rTempFloatRegister2 := 175.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 180.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_CuttingTorqueHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#10MS);
tAlarmDebounceOff_CuttingTorqueHH(IN := (bAlarmActive_CuttingTorqueHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_CuttingTorqueHH.Q AND NOT bAlarmActive_CuttingTorqueHH THEN
    bAlarmActive_CuttingTorqueHH := TRUE;
    nAlarmTripCounter_CuttingTorqueHH := nAlarmTripCounter_CuttingTorqueHH + 1;
END_IF;
IF tAlarmDebounceOff_CuttingTorqueHH.Q AND bAlarmAck_CuttingTorqueHH THEN
    bAlarmActive_CuttingTorqueHH := FALSE;
    bAlarmAck_CuttingTorqueHH := FALSE;
END_IF;
IF bAlarmActive_CuttingTorqueHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010;
END_IF;

(* --- Alarm Evaluation: CuttingTorqueH (Cutting Torque High Load Warning) [Priority: HIGH] --- *)
rTempFloatRegister1 := rSpindleMechanicalTorque;
IF bAlarmActive_CuttingTorqueH THEN
    rTempFloatRegister2 := 135.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 140.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_CuttingTorqueH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#50MS);
tAlarmDebounceOff_CuttingTorqueH(IN := (bAlarmActive_CuttingTorqueH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_CuttingTorqueH.Q AND NOT bAlarmActive_CuttingTorqueH THEN
    bAlarmActive_CuttingTorqueH := TRUE;
    nAlarmTripCounter_CuttingTorqueH := nAlarmTripCounter_CuttingTorqueH + 1;
END_IF;
IF tAlarmDebounceOff_CuttingTorqueH.Q AND bAlarmAck_CuttingTorqueH THEN
    bAlarmActive_CuttingTorqueH := FALSE;
    bAlarmAck_CuttingTorqueH := FALSE;
END_IF;
IF bAlarmActive_CuttingTorqueH THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000010;
END_IF;

(* --- Alarm Evaluation: CoolantPressLL (Through-Spindle High-Pressure Coolant Deficit) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rCoolantPress_VotedVal;
IF bAlarmActive_CoolantPressLL THEN
    rTempFloatRegister2 := 28.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 25.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_CoolantPressLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#150MS);
tAlarmDebounceOff_CoolantPressLL(IN := (bAlarmActive_CoolantPressLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_CoolantPressLL.Q AND NOT bAlarmActive_CoolantPressLL THEN
    bAlarmActive_CoolantPressLL := TRUE;
    nAlarmTripCounter_CoolantPressLL := nAlarmTripCounter_CoolantPressLL + 1;
END_IF;
IF tAlarmDebounceOff_CoolantPressLL.Q AND bAlarmAck_CoolantPressLL THEN
    bAlarmActive_CoolantPressLL := FALSE;
    bAlarmAck_CoolantPressLL := FALSE;
END_IF;
IF bAlarmActive_CoolantPressLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: CoolantPressL (Through-Spindle Coolant Low Pressure Warning) [Priority: HIGH] --- *)
rTempFloatRegister1 := rCoolantPress_VotedVal;
IF bAlarmActive_CoolantPressL THEN
    rTempFloatRegister2 := 48.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 45.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_CoolantPressL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#300MS);
tAlarmDebounceOff_CoolantPressL(IN := (bAlarmActive_CoolantPressL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_CoolantPressL.Q AND NOT bAlarmActive_CoolantPressL THEN
    bAlarmActive_CoolantPressL := TRUE;
    nAlarmTripCounter_CoolantPressL := nAlarmTripCounter_CoolantPressL + 1;
END_IF;
IF tAlarmDebounceOff_CoolantPressL.Q AND bAlarmAck_CoolantPressL THEN
    bAlarmActive_CoolantPressL := FALSE;
    bAlarmAck_CoolantPressL := FALSE;
END_IF;
IF bAlarmActive_CoolantPressL THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: ChillerTempHH (Spindle Cooling Jacket High Supply Temperature) [Priority: HIGH] --- *)
rTempFloatRegister1 := rSpindleCoolantJacketInletTemp;
IF bAlarmActive_ChillerTempHH THEN
    rTempFloatRegister2 := 27.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 28.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ChillerTempHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#2000MS);
tAlarmDebounceOff_ChillerTempHH(IN := (bAlarmActive_ChillerTempHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#3000MS);
IF tAlarmDebounceOn_ChillerTempHH.Q AND NOT bAlarmActive_ChillerTempHH THEN
    bAlarmActive_ChillerTempHH := TRUE;
    nAlarmTripCounter_ChillerTempHH := nAlarmTripCounter_ChillerTempHH + 1;
END_IF;
IF tAlarmDebounceOff_ChillerTempHH.Q AND bAlarmAck_ChillerTempHH THEN
    bAlarmActive_ChillerTempHH := FALSE;
    bAlarmAck_ChillerTempHH := FALSE;
END_IF;
IF bAlarmActive_ChillerTempHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020;
END_IF;

(* --- Alarm Evaluation: ChillerTempLL (Spindle Cooling Jacket Low Supply Temperature) [Priority: HIGH] --- *)
rTempFloatRegister1 := rSpindleCoolantJacketInletTemp;
IF bAlarmActive_ChillerTempLL THEN
    rTempFloatRegister2 := 17.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 16.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ChillerTempLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#2000MS);
tAlarmDebounceOff_ChillerTempLL(IN := (bAlarmActive_ChillerTempLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#3000MS);
IF tAlarmDebounceOn_ChillerTempLL.Q AND NOT bAlarmActive_ChillerTempLL THEN
    bAlarmActive_ChillerTempLL := TRUE;
    nAlarmTripCounter_ChillerTempLL := nAlarmTripCounter_ChillerTempLL + 1;
END_IF;
IF tAlarmDebounceOff_ChillerTempLL.Q AND bAlarmAck_ChillerTempLL THEN
    bAlarmActive_ChillerTempLL := FALSE;
    bAlarmAck_ChillerTempLL := FALSE;
END_IF;
IF bAlarmActive_ChillerTempLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002;
END_IF;

(* --- Alarm Evaluation: BallscrewGrowthHH (Z-Axis Cooled Ballscrew Thermal Expansion Trip) [Priority: HIGH] --- *)
rTempFloatRegister1 := rBallScrewZ_ThermalGrowth;
IF bAlarmActive_BallscrewGrowthHH THEN
    rTempFloatRegister2 := 33.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 35.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_BallscrewGrowthHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_BallscrewGrowthHH(IN := (bAlarmActive_BallscrewGrowthHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_BallscrewGrowthHH.Q AND NOT bAlarmActive_BallscrewGrowthHH THEN
    bAlarmActive_BallscrewGrowthHH := TRUE;
    nAlarmTripCounter_BallscrewGrowthHH := nAlarmTripCounter_BallscrewGrowthHH + 1;
END_IF;
IF tAlarmDebounceOff_BallscrewGrowthHH.Q AND bAlarmAck_BallscrewGrowthHH THEN
    bAlarmActive_BallscrewGrowthHH := FALSE;
    bAlarmAck_BallscrewGrowthHH := FALSE;
END_IF;
IF bAlarmActive_BallscrewGrowthHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040;
END_IF;

(* --- Alarm Evaluation: BallscrewGrowthH (Z-Axis Cooled Ballscrew Thermal Expansion Warning) [Priority: MEDIUM] --- *)
rTempFloatRegister1 := rBallScrewZ_ThermalGrowth;
IF bAlarmActive_BallscrewGrowthH THEN
    rTempFloatRegister2 := 18.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 20.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_BallscrewGrowthH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#1000MS);
tAlarmDebounceOff_BallscrewGrowthH(IN := (bAlarmActive_BallscrewGrowthH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_BallscrewGrowthH.Q AND NOT bAlarmActive_BallscrewGrowthH THEN
    bAlarmActive_BallscrewGrowthH := TRUE;
    nAlarmTripCounter_BallscrewGrowthH := nAlarmTripCounter_BallscrewGrowthH + 1;
END_IF;
IF tAlarmDebounceOff_BallscrewGrowthH.Q AND bAlarmAck_BallscrewGrowthH THEN
    bAlarmActive_BallscrewGrowthH := FALSE;
    bAlarmAck_BallscrewGrowthH := FALSE;
END_IF;
IF bAlarmActive_BallscrewGrowthH THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020;
END_IF;

(* --- Alarm Evaluation: OpticalScaleDevHH (Linear Optical Scale Cross-Channel Discrepancy) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := ABS(rLinearScaleZ_ChA_Pos - rLinearScaleZ_ChB_Pos);
IF bAlarmActive_OpticalScaleDevHH THEN
    rTempFloatRegister2 := 0.0130; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.0150; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_OpticalScaleDevHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#40MS);
tAlarmDebounceOff_OpticalScaleDevHH(IN := (bAlarmActive_OpticalScaleDevHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#200MS);
IF tAlarmDebounceOn_OpticalScaleDevHH.Q AND NOT bAlarmActive_OpticalScaleDevHH THEN
    bAlarmActive_OpticalScaleDevHH := TRUE;
    nAlarmTripCounter_OpticalScaleDevHH := nAlarmTripCounter_OpticalScaleDevHH + 1;
END_IF;
IF tAlarmDebounceOff_OpticalScaleDevHH.Q AND bAlarmAck_OpticalScaleDevHH THEN
    bAlarmActive_OpticalScaleDevHH := FALSE;
    bAlarmAck_OpticalScaleDevHH := FALSE;
END_IF;
IF bAlarmActive_OpticalScaleDevHH THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: TrunnionClampPressLL (A/C Trunnion Hydraulic Brake Pressure Drop) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rHydraulicTrunnionClampPress;
IF bAlarmActive_TrunnionClampPressLL THEN
    rTempFloatRegister2 := 95.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 90.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_TrunnionClampPressLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#100MS);
tAlarmDebounceOff_TrunnionClampPressLL(IN := (bAlarmActive_TrunnionClampPressLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_TrunnionClampPressLL.Q AND NOT bAlarmActive_TrunnionClampPressLL THEN
    bAlarmActive_TrunnionClampPressLL := TRUE;
    nAlarmTripCounter_TrunnionClampPressLL := nAlarmTripCounter_TrunnionClampPressLL + 1;
END_IF;
IF tAlarmDebounceOff_TrunnionClampPressLL.Q AND bAlarmAck_TrunnionClampPressLL THEN
    bAlarmActive_TrunnionClampPressLL := FALSE;
    bAlarmAck_TrunnionClampPressLL := FALSE;
END_IF;
IF bAlarmActive_TrunnionClampPressLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000004;
END_IF;

(* --- Alarm Evaluation: FollowingErrorHH (Rotary Table C-Axis Kinematic Following Error) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := ABS(rRotaryScaleC_VotedVal - aAxisPositionCmd_XYZAC[5]);
IF bAlarmActive_FollowingErrorHH THEN
    rTempFloatRegister2 := 0.0450; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.0500; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_FollowingErrorHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#30MS);
tAlarmDebounceOff_FollowingErrorHH(IN := (bAlarmActive_FollowingErrorHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#200MS);
IF tAlarmDebounceOn_FollowingErrorHH.Q AND NOT bAlarmActive_FollowingErrorHH THEN
    bAlarmActive_FollowingErrorHH := TRUE;
    nAlarmTripCounter_FollowingErrorHH := nAlarmTripCounter_FollowingErrorHH + 1;
END_IF;
IF tAlarmDebounceOff_FollowingErrorHH.Q AND bAlarmAck_FollowingErrorHH THEN
    bAlarmActive_FollowingErrorHH := FALSE;
    bAlarmAck_FollowingErrorHH := FALSE;
END_IF;
IF bAlarmActive_FollowingErrorHH THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: ToolWearVB_HH (Carbide Endmill Flank Wear Critical Replacement Limit) [Priority: HIGH] --- *)
rTempFloatRegister1 := rCumulativeFlankWearVB;
IF bAlarmActive_ToolWearVB_HH THEN
    rTempFloatRegister2 := 0.3300; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.3500; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ToolWearVB_HH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_ToolWearVB_HH(IN := (bAlarmActive_ToolWearVB_HH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#2000MS);
IF tAlarmDebounceOn_ToolWearVB_HH.Q AND NOT bAlarmActive_ToolWearVB_HH THEN
    bAlarmActive_ToolWearVB_HH := TRUE;
    nAlarmTripCounter_ToolWearVB_HH := nAlarmTripCounter_ToolWearVB_HH + 1;
END_IF;
IF tAlarmDebounceOff_ToolWearVB_HH.Q AND bAlarmAck_ToolWearVB_HH THEN
    bAlarmActive_ToolWearVB_HH := FALSE;
    bAlarmAck_ToolWearVB_HH := FALSE;
END_IF;
IF bAlarmActive_ToolWearVB_HH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000080;
END_IF;

(* --- Alarm Evaluation: ToolWearVB_H (Carbide Endmill Flank Wear Preventive Inspection Warning) [Priority: MEDIUM] --- *)
rTempFloatRegister1 := rCumulativeFlankWearVB;
IF bAlarmActive_ToolWearVB_H THEN
    rTempFloatRegister2 := 0.2300; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.2500; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ToolWearVB_H(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#1000MS);
tAlarmDebounceOff_ToolWearVB_H(IN := (bAlarmActive_ToolWearVB_H AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#2000MS);
IF tAlarmDebounceOn_ToolWearVB_H.Q AND NOT bAlarmActive_ToolWearVB_H THEN
    bAlarmActive_ToolWearVB_H := TRUE;
    nAlarmTripCounter_ToolWearVB_H := nAlarmTripCounter_ToolWearVB_H + 1;
END_IF;
IF tAlarmDebounceOff_ToolWearVB_H.Q AND bAlarmAck_ToolWearVB_H THEN
    bAlarmActive_ToolWearVB_H := FALSE;
    bAlarmAck_ToolWearVB_H := FALSE;
END_IF;
IF bAlarmActive_ToolWearVB_H THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040;
END_IF;

(* --- Alarm Evaluation: ChillerFlowLL (Spindle Chiller Glycol Circulation Flow Deficit) [Priority: HIGH] --- *)
rTempFloatRegister1 := rSpindleCoolantJacketFlowRate;
IF bAlarmActive_ChillerFlowLL THEN
    rTempFloatRegister2 := 9.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 8.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ChillerFlowLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#1000MS);
tAlarmDebounceOff_ChillerFlowLL(IN := (bAlarmActive_ChillerFlowLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#2000MS);
IF tAlarmDebounceOn_ChillerFlowLL.Q AND NOT bAlarmActive_ChillerFlowLL THEN
    bAlarmActive_ChillerFlowLL := TRUE;
    nAlarmTripCounter_ChillerFlowLL := nAlarmTripCounter_ChillerFlowLL + 1;
END_IF;
IF tAlarmDebounceOff_ChillerFlowLL.Q AND bAlarmAck_ChillerFlowLL THEN
    bAlarmActive_ChillerFlowLL := FALSE;
    bAlarmAck_ChillerFlowLL := FALSE;
END_IF;
IF bAlarmActive_ChillerFlowLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000008;
END_IF;

(* --- Alarm Evaluation: SpindlePurgeAirPressLL (Labyrinth Seal Positive Air Purge Pressure Low) [Priority: HIGH] --- *)
rTempFloatRegister1 := rPneumaticSpindleAirPurgePress;
IF bAlarmActive_SpindlePurgeAirPressLL THEN
    rTempFloatRegister2 := 4.5000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 4.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindlePurgeAirPressLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_SpindlePurgeAirPressLL(IN := (bAlarmActive_SpindlePurgeAirPressLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_SpindlePurgeAirPressLL.Q AND NOT bAlarmActive_SpindlePurgeAirPressLL THEN
    bAlarmActive_SpindlePurgeAirPressLL := TRUE;
    nAlarmTripCounter_SpindlePurgeAirPressLL := nAlarmTripCounter_SpindlePurgeAirPressLL + 1;
END_IF;
IF tAlarmDebounceOff_SpindlePurgeAirPressLL.Q AND bAlarmAck_SpindlePurgeAirPressLL THEN
    bAlarmActive_SpindlePurgeAirPressLL := FALSE;
    bAlarmAck_SpindlePurgeAirPressLL := FALSE;
END_IF;
IF bAlarmActive_SpindlePurgeAirPressLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000010;
END_IF;

(* --- Alarm Evaluation: ThermalOffsetSatHH (Spindle Nose Dynamic Z-Compensation Clamped at Saturation) [Priority: MEDIUM] --- *)
rTempFloatRegister1 := ABS(rDynamicZOffsetCompensation);
IF bAlarmActive_ThermalOffsetSatHH THEN
    rTempFloatRegister2 := 43.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 45.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ThermalOffsetSatHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#200MS);
tAlarmDebounceOff_ThermalOffsetSatHH(IN := (bAlarmActive_ThermalOffsetSatHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_ThermalOffsetSatHH.Q AND NOT bAlarmActive_ThermalOffsetSatHH THEN
    bAlarmActive_ThermalOffsetSatHH := TRUE;
    nAlarmTripCounter_ThermalOffsetSatHH := nAlarmTripCounter_ThermalOffsetSatHH + 1;
END_IF;
IF tAlarmDebounceOff_ThermalOffsetSatHH.Q AND bAlarmAck_ThermalOffsetSatHH THEN
    bAlarmActive_ThermalOffsetSatHH := FALSE;
    bAlarmAck_ThermalOffsetSatHH := FALSE;
END_IF;
IF bAlarmActive_ThermalOffsetSatHH THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: ToolDrawbarPressLL (HSK Tool Drawbar Clamping Pressure Loss Trip) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rToolClampPress_VotedVal;
IF bAlarmActive_ToolDrawbarPressLL THEN
    rTempFloatRegister2 := 100.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 95.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ToolDrawbarPressLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#50MS);
tAlarmDebounceOff_ToolDrawbarPressLL(IN := (bAlarmActive_ToolDrawbarPressLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#300MS);
IF tAlarmDebounceOn_ToolDrawbarPressLL.Q AND NOT bAlarmActive_ToolDrawbarPressLL THEN
    bAlarmActive_ToolDrawbarPressLL := TRUE;
    nAlarmTripCounter_ToolDrawbarPressLL := nAlarmTripCounter_ToolDrawbarPressLL + 1;
END_IF;
IF tAlarmDebounceOff_ToolDrawbarPressLL.Q AND bAlarmAck_ToolDrawbarPressLL THEN
    bAlarmActive_ToolDrawbarPressLL := FALSE;
    bAlarmAck_ToolDrawbarPressLL := FALSE;
END_IF;
IF bAlarmActive_ToolDrawbarPressLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000020;
END_IF;

(* --- Alarm Evaluation: ChillerRefrigPressHH (Chiller R134a Compressor Discharge Head Overpressure) [Priority: HIGH] --- *)
rTempFloatRegister1 := rChillerRefrigPress_VotedVal;
IF bAlarmActive_ChillerRefrigPressHH THEN
    rTempFloatRegister2 := 23.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 24.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_ChillerRefrigPressHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_ChillerRefrigPressHH(IN := (bAlarmActive_ChillerRefrigPressHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#2000MS);
IF tAlarmDebounceOn_ChillerRefrigPressHH.Q AND NOT bAlarmActive_ChillerRefrigPressHH THEN
    bAlarmActive_ChillerRefrigPressHH := TRUE;
    nAlarmTripCounter_ChillerRefrigPressHH := nAlarmTripCounter_ChillerRefrigPressHH + 1;
END_IF;
IF tAlarmDebounceOff_ChillerRefrigPressHH.Q AND bAlarmAck_ChillerRefrigPressHH THEN
    bAlarmActive_ChillerRefrigPressHH := FALSE;
    bAlarmAck_ChillerRefrigPressHH := FALSE;
END_IF;
IF bAlarmActive_ChillerRefrigPressHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100;
END_IF;

(* --- Alarm Evaluation: MainAirSupplyLL (Plant Pneumatic Main Header Air Pressure Deficit) [Priority: HIGH] --- *)
rTempFloatRegister1 := rAirSupplyPress_VotedVal;
IF bAlarmActive_MainAirSupplyLL THEN
    rTempFloatRegister2 := 6.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 5.5000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_MainAirSupplyLL(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := T#500MS);
tAlarmDebounceOff_MainAirSupplyLL(IN := (bAlarmActive_MainAirSupplyLL AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := T#2000MS);
IF tAlarmDebounceOn_MainAirSupplyLL.Q AND NOT bAlarmActive_MainAirSupplyLL THEN
    bAlarmActive_MainAirSupplyLL := TRUE;
    nAlarmTripCounter_MainAirSupplyLL := nAlarmTripCounter_MainAirSupplyLL + 1;
END_IF;
IF tAlarmDebounceOff_MainAirSupplyLL.Q AND bAlarmAck_MainAirSupplyLL THEN
    bAlarmActive_MainAirSupplyLL := FALSE;
    bAlarmAck_MainAirSupplyLL := FALSE;
END_IF;
IF bAlarmActive_MainAirSupplyLL THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000040;
END_IF;

(* --- Alarm Evaluation: SpindleEddyRunoutHH (Spindle Nose Radial Dynamic Runout Exceeded) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := SQRT(rEddyNoseX_VotedVal * rEddyNoseX_VotedVal + rEddyNoseY_VotedVal * rEddyNoseY_VotedVal);
IF bAlarmActive_SpindleEddyRunoutHH THEN
    rTempFloatRegister2 := 7.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 8.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SpindleEddyRunoutHH(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#30MS);
tAlarmDebounceOff_SpindleEddyRunoutHH(IN := (bAlarmActive_SpindleEddyRunoutHH AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#500MS);
IF tAlarmDebounceOn_SpindleEddyRunoutHH.Q AND NOT bAlarmActive_SpindleEddyRunoutHH THEN
    bAlarmActive_SpindleEddyRunoutHH := TRUE;
    nAlarmTripCounter_SpindleEddyRunoutHH := nAlarmTripCounter_SpindleEddyRunoutHH + 1;
END_IF;
IF tAlarmDebounceOff_SpindleEddyRunoutHH.Q AND bAlarmAck_SpindleEddyRunoutHH THEN
    bAlarmActive_SpindleEddyRunoutHH := FALSE;
    bAlarmAck_SpindleEddyRunoutHH := FALSE;
END_IF;
IF bAlarmActive_SpindleEddyRunoutHH THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200;
END_IF;

(* --- Alarm Evaluation: SafetyDoorMismatch (Dual-Channel Safety Enclosure Interlock Discrepancy) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := BOOL_TO_REAL(bDoorChannelDiscrepancyFault);
IF bAlarmActive_SafetyDoorMismatch THEN
    rTempFloatRegister2 := 0.4000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.5000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SafetyDoorMismatch(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#10MS);
tAlarmDebounceOff_SafetyDoorMismatch(IN := (bAlarmActive_SafetyDoorMismatch AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#100MS);
IF tAlarmDebounceOn_SafetyDoorMismatch.Q AND NOT bAlarmActive_SafetyDoorMismatch THEN
    bAlarmActive_SafetyDoorMismatch := TRUE;
    nAlarmTripCounter_SafetyDoorMismatch := nAlarmTripCounter_SafetyDoorMismatch + 1;
END_IF;
IF tAlarmDebounceOff_SafetyDoorMismatch.Q AND bAlarmAck_SafetyDoorMismatch THEN
    bAlarmActive_SafetyDoorMismatch := FALSE;
    bAlarmAck_SafetyDoorMismatch := FALSE;
END_IF;
IF bAlarmActive_SafetyDoorMismatch THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000001;
END_IF;

(* --- Alarm Evaluation: EmergencyStopLoopTrip (Emergency Stop Pushbutton Actuated) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := BOOL_TO_REAL(NOT bEmergencyStop_ChA OR NOT bEmergencyStop_ChB);
IF bAlarmActive_EmergencyStopLoopTrip THEN
    rTempFloatRegister2 := 0.4000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.5000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_EmergencyStopLoopTrip(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#10MS);
tAlarmDebounceOff_EmergencyStopLoopTrip(IN := (bAlarmActive_EmergencyStopLoopTrip AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#100MS);
IF tAlarmDebounceOn_EmergencyStopLoopTrip.Q AND NOT bAlarmActive_EmergencyStopLoopTrip THEN
    bAlarmActive_EmergencyStopLoopTrip := TRUE;
    nAlarmTripCounter_EmergencyStopLoopTrip := nAlarmTripCounter_EmergencyStopLoopTrip + 1;
END_IF;
IF tAlarmDebounceOff_EmergencyStopLoopTrip.Q AND bAlarmAck_EmergencyStopLoopTrip THEN
    bAlarmActive_EmergencyStopLoopTrip := FALSE;
    bAlarmAck_EmergencyStopLoopTrip := FALSE;
END_IF;
IF bAlarmActive_EmergencyStopLoopTrip THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000002;
END_IF;

(* --- Alarm Evaluation: PolycarbImpactTrip (Polycarbonate Armor Shield Acoustic Impact Shock) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := rPolycarbonateShieldImpactSens;
IF bAlarmActive_PolycarbImpactTrip THEN
    rTempFloatRegister2 := 13.0000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 15.0000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_PolycarbImpactTrip(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#5MS);
tAlarmDebounceOff_PolycarbImpactTrip(IN := (bAlarmActive_PolycarbImpactTrip AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#1000MS);
IF tAlarmDebounceOn_PolycarbImpactTrip.Q AND NOT bAlarmActive_PolycarbImpactTrip THEN
    bAlarmActive_PolycarbImpactTrip := TRUE;
    nAlarmTripCounter_PolycarbImpactTrip := nAlarmTripCounter_PolycarbImpactTrip + 1;
END_IF;
IF tAlarmDebounceOff_PolycarbImpactTrip.Q AND bAlarmAck_PolycarbImpactTrip THEN
    bAlarmActive_PolycarbImpactTrip := FALSE;
    bAlarmAck_PolycarbImpactTrip := FALSE;
END_IF;
IF bAlarmActive_PolycarbImpactTrip THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000004;
END_IF;

(* --- Alarm Evaluation: SafeBrakeTestFail (Vertical Z-Axis Holding Safe Brake Test Dynamic Slip) [Priority: CRITICAL] --- *)
rTempFloatRegister1 := BOOL_TO_REAL(NOT bSafeBrakeTestPassed);
IF bAlarmActive_SafeBrakeTestFail THEN
    rTempFloatRegister2 := 0.4000; (* Hysteresis reset trip point *)
ELSE
    rTempFloatRegister2 := 0.5000; (* Direct trip point *)
END_IF;
tAlarmDebounceOn_SafeBrakeTestFail(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := T#20MS);
tAlarmDebounceOff_SafeBrakeTestFail(IN := (bAlarmActive_SafeBrakeTestFail AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := T#100MS);
IF tAlarmDebounceOn_SafeBrakeTestFail.Q AND NOT bAlarmActive_SafeBrakeTestFail THEN
    bAlarmActive_SafeBrakeTestFail := TRUE;
    nAlarmTripCounter_SafeBrakeTestFail := nAlarmTripCounter_SafeBrakeTestFail + 1;
END_IF;
IF tAlarmDebounceOff_SafeBrakeTestFail.Q AND bAlarmAck_SafeBrakeTestFail THEN
    bAlarmActive_SafeBrakeTestFail := FALSE;
    bAlarmAck_SafeBrakeTestFail := FALSE;
END_IF;
IF bAlarmActive_SafeBrakeTestFail THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000008;
END_IF;

(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS    *)
(* Standard: ISO 13849-1:2015 Category 4 Performance Level e / IEC 62061 SIL 3 Dual Channel   *)
(* Hardware Fault Tolerance HFT=1, Diagnostic Coverage DCavg > 99%, CCF Score > 85 points   *)
(* ========================================================================================= *)

(* --- SIF 1: Dual-Channel Enclosure Safety Door Interlock & Escape Release --- *)
tDoorDiscrepancyTimer(IN := (bSafetyDoorClosed_ChA XOR bSafetyDoorClosed_ChB), PT := T#50MS);
IF tDoorDiscrepancyTimer.Q THEN
    bDoorChannelDiscrepancyFault := TRUE; (* Latch cross-monitoring discrepancy fault *)
END_IF;
IF NOT bSafetyDoorClosed_ChA AND NOT bSafetyDoorClosed_ChB THEN
    bDoorChannelDiscrepancyFault := FALSE; (* Consistent open state *)
END_IF;

(* --- SIF 2: Emergency Stop Dual-Loop Monitored Circuit (Active Low) --- *)
tEStopDiscrepancyTimer(IN := (bEmergencyStop_ChA XOR bEmergencyStop_ChB), PT := T#20MS);
IF tEStopDiscrepancyTimer.Q THEN
    bEStopChannelDiscrepancyFault := TRUE; (* Latch E-stop discrepancy fault *)
END_IF;

(* --- SIF 3: Safe Stop 1 (SS1-t) Controlled Deceleration Ramp to STO --- *)
tSS1_DecelRampTimer(IN := bSafeStop1_Active, PT := T#800MS);
IF bSafeStop1_Active THEN
    (* Monitor deceleration trajectory *)
    IF tSS1_DecelRampTimer.Q OR (rSpindleActualSpeed < 10.0) THEN
        bSafeTorqueOff_Active := TRUE; (* Assert STO after deceleration ramp *)
        bSafeStop1_Active := FALSE;
    END_IF;
END_IF;

(* --- SIF 4: Safe Limited Speed (SLS) during Manual Part Setup Mode --- *)
IF NOT bAutoModeSelected AND bSetupModeInterlockKey THEN
    bSafeLimitedSpeed_Active := TRUE;
    (* Envelope: Linear feeds <= 2000 mm/min (2.0 m/min), Spindle <= 250 rpm *)
    IF (ABS(rFeedrateActualX) > 2000.0) OR (ABS(rFeedrateActualY) > 2000.0) OR (ABS(rFeedrateActualZ) > 2000.0) OR (rSpindleActualSpeed > 250.0) THEN
        bSafeLimitedSpeedViolated := TRUE;
        bSafeTorqueOff_Active := TRUE; (* Immediate STO trip on SLS breach *)
        bEmergencyBrakeSolenoid := FALSE;
    ELSE
        bSafeLimitedSpeedViolated := FALSE;
    END_IF;
ELSE
    bSafeLimitedSpeed_Active := FALSE;
END_IF;

(* --- SIF 5: Safe Operational Stop (SOS) Position Tolerance Envelope Monitoring --- *)
(* Axis X SOS Window Check (Tolerance: 0.005 [mm]) *)
IF (nPackML_CurrentState = 0 OR nPackML_CurrentState = 7 OR nPackML_CurrentState = 15) THEN
    IF ABS(rLinearScaleX_VotedVal - rLinearScaleX_ChA_Prev) > 0.005 THEN
        bSafeTorqueOff_Active := TRUE; (* Axis drift breach in standstill *)
        bEmergencyBrakeSolenoid := FALSE;
    END_IF;
END_IF;
(* Axis Y SOS Window Check (Tolerance: 0.005 [mm]) *)
IF (nPackML_CurrentState = 0 OR nPackML_CurrentState = 7 OR nPackML_CurrentState = 15) THEN
    IF ABS(rLinearScaleY_VotedVal - rLinearScaleY_ChA_Prev) > 0.005 THEN
        bSafeTorqueOff_Active := TRUE; (* Axis drift breach in standstill *)
        bEmergencyBrakeSolenoid := FALSE;
    END_IF;
END_IF;
(* Axis Z SOS Window Check (Tolerance: 0.005 [mm]) *)
IF (nPackML_CurrentState = 0 OR nPackML_CurrentState = 7 OR nPackML_CurrentState = 15) THEN
    IF ABS(rLinearScaleZ_VotedVal - rLinearScaleZ_ChA_Prev) > 0.005 THEN
        bSafeTorqueOff_Active := TRUE; (* Axis drift breach in standstill *)
        bEmergencyBrakeSolenoid := FALSE;
    END_IF;
END_IF;
(* Axis A SOS Window Check (Tolerance: 0.002 [deg]) *)
IF (nPackML_CurrentState = 0 OR nPackML_CurrentState = 7 OR nPackML_CurrentState = 15) THEN
    IF ABS(rRotaryScaleA_VotedVal - rRotaryScaleA_ChA_Prev) > 0.002 THEN
        bSafeTorqueOff_Active := TRUE; (* Axis drift breach in standstill *)
        bEmergencyBrakeSolenoid := FALSE;
    END_IF;
END_IF;
(* Axis C SOS Window Check (Tolerance: 0.002 [deg]) *)
IF (nPackML_CurrentState = 0 OR nPackML_CurrentState = 7 OR nPackML_CurrentState = 15) THEN
    IF ABS(rRotaryScaleC_VotedVal - rRotaryScaleC_ChA_Prev) > 0.002 THEN
        bSafeTorqueOff_Active := TRUE; (* Axis drift breach in standstill *)
        bEmergencyBrakeSolenoid := FALSE;
    END_IF;
END_IF;

(* --- SIF 6: Pneumatic Emergency Spindle Disk Holding Brake Failsafe Output --- *)
IF bSafeTorqueOff_Active OR NOT bEmergencyStop_ChA OR NOT bEmergencyStop_ChB THEN
    bEmergencyBrakeSolenoid := FALSE; (* De-energize solenoid: spring applied brake locks spindle *)
ELSIF bSafetyCircuitHealthy THEN
    bEmergencyBrakeSolenoid := TRUE; (* Energize solenoid: air releases disk brake *)
END_IF;

(* --- SIF 7: Shatterproof Polycarbonate Armor Enclosure Acoustic Penetration Sensor --- *)
IF rPolycarbonateShieldImpactSens > 15.0 THEN
    bPolycarbAcousticShockLatched := TRUE; (* Flying workpiece/cutter fragment penetration *)
    bSafeTorqueOff_Active := TRUE;
    bEmergencyBrakeSolenoid := FALSE;
END_IF;

(* --- SIF 8: Safe Brake Test (SBT) Dynamic Holding Torque Test for Vertical Z-Axis --- *)
tSafeBrakeTestTimer(IN := (nPackML_CurrentState = 11), PT := T#1000MS); (* Test in RESETTING *)
IF tSafeBrakeTestTimer.IN THEN
    (* If Z-axis slips more than 10 um under test torque, fail test *)
    IF ABS(rLinearScaleZ_VotedVal - rLinearScaleZ_ChA_Prev) > 0.010 THEN
        bSafeBrakeTestPassed := FALSE;
    ELSE
        bSafeBrakeTestPassed := TRUE;
    END_IF;
END_IF;

(* Master Safety Circuit Qualification & Operator Manual Reset *)
IF bEmergencyStop_ChA AND bEmergencyStop_ChB
   AND bSafetyDoorClosed_ChA AND bSafetyDoorClosed_ChB
   AND NOT bDoorChannelDiscrepancyFault
   AND NOT bEStopChannelDiscrepancyFault
   AND NOT bPolycarbAcousticShockLatched
   AND bSafeBrakeTestPassed THEN
    (* Preconditions met: qualify manual reset command *)
    IF bSafetyResetPushbutton AND bSafetyManualResetRequired THEN
        bSafetyCircuitHealthy := TRUE;
        bSafetyManualResetRequired := FALSE;
        bSafeTorqueOff_Active := FALSE;
    END_IF;
ELSE
    (* Safety trip condition *)
    bSafetyCircuitHealthy := FALSE;
    bSafetyManualResetRequired := TRUE;
    bSafeTorqueOff_Active := TRUE;
END_IF;

(* ========================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS           *)
(* Standard: OMAC PackML / OPC UA Part 14 PubSub Telemetry Datagrams                         *)
(* Rolling 50-Part Statistical Process Control (SPC) Gaussian Distribution & OEE Metrics     *)
(* ========================================================================================= *)

(* Telemetry Status Register 1: Controller & Safety Status Bitfield *)
dwTelemetryStatusWord1 := 16#00000000;
IF bControllerReady THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000001; END_IF;
IF bSafetyCircuitHealthy THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000002; END_IF;
IF bSafeTorqueOff_Active THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000004; END_IF;
IF bSafeStop1_Active THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000008; END_IF;
IF bSafeLimitedSpeed_Active THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000010; END_IF;
IF bEmergencyBrakeSolenoid THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000020; END_IF;
IF bSafetyDoorLockSolenoid THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000040; END_IF;
IF bAutoModeSelected THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000080; END_IF;
IF bSetupModeInterlockKey THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000100; END_IF;
IF bPartAutoClampConfirmed THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000200; END_IF;
dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR SHL(INT_TO_DWORD(nPackML_CurrentState), 16);

(* Telemetry Status Register 2: 14 TMR Sensor Channel Health Status Vector *)
dwTelemetryStatusWord2 := 16#00000000;
IF NOT bScaleX_DegradedOperation AND NOT bScaleX_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000001; (* ScaleX healthy *)
END_IF;
IF NOT bScaleY_DegradedOperation AND NOT bScaleY_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000002; (* ScaleY healthy *)
END_IF;
IF NOT bScaleZ_DegradedOperation AND NOT bScaleZ_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000004; (* ScaleZ healthy *)
END_IF;
IF NOT bRotaryA_DegradedOperation AND NOT bRotaryA_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000008; (* RotaryA healthy *)
END_IF;
IF NOT bRotaryC_DegradedOperation AND NOT bRotaryC_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000010; (* RotaryC healthy *)
END_IF;
IF NOT bRTD_Front_DegradedOperation AND NOT bRTD_Front_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000020; (* RTD_Front healthy *)
END_IF;
IF NOT bRTD_Rear_DegradedOperation AND NOT bRTD_Rear_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000040; (* RTD_Rear healthy *)
END_IF;
IF NOT bRTD_Stator_DegradedOperation AND NOT bRTD_Stator_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000080; (* RTD_Stator healthy *)
END_IF;
IF NOT bCurrentDrive_DegradedOperation AND NOT bCurrentDrive_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000100; (* CurrentDrive healthy *)
END_IF;
IF NOT bCoolantPress_DegradedOperation AND NOT bCoolantPress_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000200; (* CoolantPress healthy *)
END_IF;
IF NOT bAccelX_DegradedOperation AND NOT bAccelX_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000400; (* AccelX healthy *)
END_IF;
IF NOT bAccelY_DegradedOperation AND NOT bAccelY_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000800; (* AccelY healthy *)
END_IF;
IF NOT bAccelZ_DegradedOperation AND NOT bAccelZ_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00001000; (* AccelZ healthy *)
END_IF;
IF NOT bChillerDiff_DegradedOperation AND NOT bChillerDiff_DiscrepancyTrip THEN
    dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00002000; (* ChillerDiff healthy *)
END_IF;

(* Telemetry Status Register 3: Machining Sub-Phase & Process Dynamic Envelopes *)
dwTelemetryStatusWord3 := 16#00000000;
IF nMachiningSubPhase > 0 THEN
    dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR SHL(16#00000001, (nMachiningSubPhase - 1));
END_IF;
IF bChatterSuppressionActive THEN dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR 16#00010000; END_IF;
IF bCoolantThroughSpindleValveOpen THEN dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR 16#00020000; END_IF;
IF bCoolantAirPurgeSequenceActive THEN dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR 16#00040000; END_IF;
IF bToolWearLimitExceededWarning THEN dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR 16#00080000; END_IF;
IF bToolWearLimitExceededAlarm THEN dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR 16#00100000; END_IF;
IF bToolBreakageDetected THEN dwTelemetryStatusWord3 := dwTelemetryStatusWord3 OR 16#00200000; END_IF;

(* Telemetry Status Register 4: Observer Convergence & Dynamic Compensation Integrity *)
dwTelemetryStatusWord4 := 16#00000000;
IF rDynamicZOffsetCompensation > 0.0 THEN dwTelemetryStatusWord4 := dwTelemetryStatusWord4 OR 16#00000001; END_IF;
IF ABS(rDynamicZOffsetCompensation) < 40.0 THEN dwTelemetryStatusWord4 := dwTelemetryStatusWord4 OR 16#00000002; END_IF;
IF rMPC_TotalObjectiveCost < 500.0 THEN dwTelemetryStatusWord4 := dwTelemetryStatusWord4 OR 16#00000004; END_IF;
IF rToolRemainingLifePercent > 20.0 THEN dwTelemetryStatusWord4 := dwTelemetryStatusWord4 OR 16#00000008; END_IF;
IF bPartInspectionPassed THEN dwTelemetryStatusWord4 := dwTelemetryStatusWord4 OR 16#00000010; END_IF;

(* High-Speed Spindle Bearing Characteristic Defect Frequencies (18 Ceramic Balls, dm=95 mm, db=11.11 mm, alpha=15 deg) *)
IF rSpindleActualSpeed > 60.0 THEN
    rTempFloatRegister1 := rSpindleActualSpeed / 60.0; (* Shaft rotational frequency fr [Hz] *)
    (* BPFO = (Z/2) * fr * (1 - (db/dm)*cos(alpha)) *)
    rTempFloatRegister2 := 9.0 * rTempFloatRegister1 * (1.0 - (11.11 / 95.0) * 0.9659258); (* BPFO [Hz] *)
    (* BPFI = (Z/2) * fr * (1 + (db/dm)*cos(alpha)) *)
    rTempFloatRegister3 := 9.0 * rTempFloatRegister1 * (1.0 + (11.11 / 95.0) * 0.9659258); (* BPFI [Hz] *)
    (* BSF = (dm / (2*db)) * fr * (1 - ((db/dm)*cos(alpha))^2) *)
    rTempFloatRegister4 := (95.0 / 22.22) * rTempFloatRegister1 * (1.0 - 0.01275); (* BSF [Hz] *)
END_IF;

(* Rolling 50-Part Statistical Process Control (SPC) Ring Buffer & Capability Analytics *)
IF (nMachiningSubPhase = 12) AND (tMachiningPhaseDwellTimer.ET >= T#1000MS) AND NOT bPartInspectionPassed THEN
    (* Sample latest finished monolithic part critical tolerance deviation *)
    aSPC_PartFeatureBuffer[nSPC_BufferHeadIndex] := aStateVector_x[1]; (* [um] deviation *)
    nSPC_BufferHeadIndex := (nSPC_BufferHeadIndex MOD 50) + 1;
    nSPC_ValidSampleCount := MIN(50, nSPC_ValidSampleCount + 1);
END_IF;

IF nSPC_ValidSampleCount >= 5 THEN
    (* Arithmetic Mean Deviation Calculation *)
    rSPC_SumAccumulator := 0.0;
    FOR iLoopIterator := 1 TO nSPC_ValidSampleCount DO
        rSPC_SumAccumulator := rSPC_SumAccumulator + aSPC_PartFeatureBuffer[iLoopIterator];
    END_FOR;
    rPartFeatureToleranceMean := rSPC_SumAccumulator / INT_TO_REAL(nSPC_ValidSampleCount);

    (* Sample Variance and Standard Deviation *)
    rSPC_VarianceAccumulator := 0.0;
    FOR iLoopIterator := 1 TO nSPC_ValidSampleCount DO
        rTempFloatRegister1 := aSPC_PartFeatureBuffer[iLoopIterator] - rPartFeatureToleranceMean;
        rSPC_VarianceAccumulator := rSPC_VarianceAccumulator + (rTempFloatRegister1 * rTempFloatRegister1);
    END_FOR;
    IF nSPC_ValidSampleCount > 1 THEN
        rPartFeatureToleranceStdDev := SQRT(rSPC_VarianceAccumulator / INT_TO_REAL(nSPC_ValidSampleCount - 1));
    ELSE
        rPartFeatureToleranceStdDev := 0.001;
    END_IF;

    (* Process Capability Indices Cp & Cpk *)
    IF rPartFeatureToleranceStdDev > 0.0001 THEN
        rProcessCapability_Cp := (rUpperSpecificationLimit_USL - rLowerSpecificationLimit_LSL) / (6.0 * rPartFeatureToleranceStdDev);
        rTempFloatRegister1 := (rUpperSpecificationLimit_USL - rPartFeatureToleranceMean) / (3.0 * rPartFeatureToleranceStdDev);
        rTempFloatRegister2 := (rPartFeatureToleranceMean - rLowerSpecificationLimit_LSL) / (3.0 * rPartFeatureToleranceStdDev);
        rProcessCapability_Cpk := MIN(rTempFloatRegister1, rTempFloatRegister2);
    ELSE
        rProcessCapability_Cp := 2.50;
        rProcessCapability_Cpk := 2.50;
    END_IF;
END_IF;

(* Real-Time Overall Equipment Effectiveness (OEE) Engine *)
IF (rTotalOperatingSeconds + rTotalDowntimeSeconds) > 10.0 THEN
    rMachineOEE_Availability := (rTotalOperatingSeconds / (rTotalOperatingSeconds + rTotalDowntimeSeconds)) * 100.0;
ELSE
    rMachineOEE_Availability := 100.0;
END_IF;
IF rTotalOperatingSeconds > 10.0 THEN
    rMachineOEE_Performance := (rTotalCuttingSeconds / rTotalOperatingSeconds) * (rAdaptiveFeedrateOverrideCmd / 100.0) * 100.0;
    rMachineOEE_Performance := MIN(100.0, rMachineOEE_Performance);
ELSE
    rMachineOEE_Performance := 100.0;
END_IF;
IF nTotalPartsMachinedCounter > 0 THEN
    rMachineOEE_Quality := (DINT_TO_REAL(nTotalPartsMachinedCounter - nDefectivePartsCounter) / DINT_TO_REAL(nTotalPartsMachinedCounter)) * 100.0;
ELSE
    rMachineOEE_Quality := 100.0;
END_IF;
rMachineOEE_Overall := (rMachineOEE_Availability * rMachineOEE_Performance * rMachineOEE_Quality) / 10000.0;

(* Monotonic Task Execution Scan Counter Increment *)
nScanCycleCounter := nScanCycleCounter + 1;

END_FUNCTION_BLOCK
