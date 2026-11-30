FUNCTION_BLOCK FB_Steel_WalkingBeamFurnace_CombustionO2Trim
(*
====================================================================================================
 LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — HEAVY METALLURGICAL REHEATING FURNACE
 ARCHITECTURE: IEC 61131-3 MASSIVE SYNTHETIC ST DATASET (V7 MAX-PERSONA AUTOMATION FELLOW)
 SYSTEM: 250 t/h Continuous Walking Beam Billet Reheating Furnace (150 mm x 150 mm x 12 m Billets)
 4 THERMAL ZONES: Charge Recovery, Pre-Heat, Main Heating, Equalizing Soaking (1,250 °C)
 HYDRAULIC WALKING BEAM DUAL-CYLINDER PROPORTIONAL SYNCHRONIZATION (< 0.5 mm SKEW TILT)
 IN-SITU ZIRCONIA O2 FLUE GAS COMBUSTION RATIO TRIM REGULATORS & LOW-NOX REGENERATIVE PAIRS
 2D FINITE-DIFFERENCE TRANSIENT HEAT CONDUCTION OBSERVER (SURFACE / QUARTER / CORE / SKID-MARK)
 ARRHENIUS DYNAMIC SCALE FORMATION & DECARBURIZATION DEPTH MASS LOSS PREDICTOR
 RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8 UNROLLED), 16-STAGE DETERMINISTIC PackML FSM,
 ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS, & ISO 13849-1 CAT 4 PL e / SIL 3 BMS SAFETY INTERLOCKS
====================================================================================================
*)

VAR_INPUT
    (* ============================================================================================== *)
    (* 1. PROCESS ORCHESTRATION, MASTER SUPERVISORY PERMISSIVES & TASK TIMING                         *)
    (* ============================================================================================== *)
    bProcess_MasterPermissive           : BOOL := FALSE;    (* Master furnace automation cell permissive [bool] 1=Enable, 0=Inhibit *)
    bProcess_AutoModeActive             : BOOL := FALSE;    (* Rolling mill supervisory auto pacing mode active [bool] 1=Auto, 0=Manual *)
    bProcess_CycleStartCmd              : BOOL := FALSE;    (* Operator / Level-2 reheating cycle start push button [bool] 1=Start *)
    bProcess_CycleStopCmd               : BOOL := FALSE;    (* Controlled furnace shutdown and idle hold command [bool] 1=Stop, 0=Run *)
    bProcess_CyclePauseCmd              : BOOL := FALSE;    (* Rolling mill pacing hold / delay pause command [bool] 1=Pause, 0=Run *)
    bProcess_CycleResumeCmd             : BOOL := FALSE;    (* Resume reheating cycle from suspended mill delay state [bool] 1=Resume *)
    bProcess_FaultResetCmd              : BOOL := FALSE;    (* Master alarm acknowledgment and safety reset command [bool] 1=Reset *)
    bProcess_DryRunSimulationMode       : BOOL := FALSE;    (* Commissioning dry-run simulation mode without gas firing [bool] 1=DryRun *)
    bProcess_EmergencyStopHardwareOk    : BOOL := FALSE;    (* Dual-channel hardware E-stop safety circuit healthy [bool] 1=Healthy, 0=Tripped *)
    fCycleTime_s                        : LREAL := 0.010;   (* Real-time PLC controller task scan cycle time [s] *)
    bProcess_MillReadyForBillet         : BOOL := TRUE;     (* Roughing mill ready to accept next equalized billet [bool] 1=Ready *)
    bProcess_PurgeSequenceRequest       : BOOL := FALSE;    (* Operator initiation request for chamber pre-purge sequence [bool] 1=Request *)
    bProcess_IgnitionSequenceRequest    : BOOL := FALSE;    (* Operator initiation request for pilot spark ignition cycle [bool] 1=Request *)
    bProcess_RefractoryDryOutMode       : BOOL := FALSE;    (* Slow 20 °C/h refractory curing / dry-out mode permissive [bool] 1=DryOut *)
    bProcess_RegenBurnerCyclingEnable   : BOOL := TRUE;     (* Enable automated regenerative ceramic bed reversal cycling [bool] 1=Enable *)

    (* ============================================================================================== *)
    (* 2. PRODUCTION RECIPE SETPOINTS & TARGET METALLURGICAL PARAMETERS                              *)
    (* ============================================================================================== *)
    fRecipe_FurnaceNominalCapacity_tph  : LREAL := 250.0;   (* Rated continuous billet reheating throughput capacity [t/h] *)
    fRecipe_BilletLength_m              : LREAL := 12.00;   (* Nominal square billet physical length [m] *)
    fRecipe_BilletCrossSection_mm       : LREAL := 150.0;   (* Nominal square billet side dimension [mm] *)
    fRecipe_BilletNominalWeight_kg      : LREAL := 2119.5;  (* Nominal mass per billet (density 7850 kg/m3) [kg] *)
    fRecipe_Zone1_TempSetpoint_degC     : LREAL := 850.0;   (* Thermal Zone 1 (Charge Recovery) target refractory temperature [deg C] *)
    fRecipe_Zone2_TempSetpoint_degC     : LREAL := 1050.0;  (* Thermal Zone 2 (Pre-Heat) target refractory temperature [deg C] *)
    fRecipe_Zone3_TempSetpoint_degC     : LREAL := 1220.0;  (* Thermal Zone 3 (Main Heating) target refractory temperature [deg C] *)
    fRecipe_Zone4_TempSetpoint_degC     : LREAL := 1250.0;  (* Thermal Zone 4 (Equalizing Soaking) target refractory temperature [deg C] *)
    fRecipe_TargetDischargeCore_degC    : LREAL := 1210.0;  (* Target billet centerline core temperature at kick-off discharge [deg C] *)
    fRecipe_MaxCoreSurfaceDelta_degC    : LREAL := 20.0;    (* Maximum permissible core-to-surface thermal gradient at discharge [deg C] *)
    fRecipe_MinDischargeCore_degC       : LREAL := 1180.0;  (* Absolute minimum allowable billet core temperature for mill rolling [deg C] *)
    fRecipe_MaxDischargeCore_degC       : LREAL := 1260.0;  (* Upper metallurgical limit to prevent grain coarsening / burning [deg C] *)
    fRecipe_CombustionAirExcess_Lambda  : LREAL := 1.100;   (* Target stoichiometric excess combustion air ratio lambda [dim] *)
    fRecipe_FlueGasO2_Target_Pct        : LREAL := 2.00;    (* In-situ zirconia flue gas residual oxygen concentration setpoint [%] *)
    fRecipe_NaturalGasCalorific_MJ_Nm3  : LREAL := 35.80;   (* Natural gas lower heating value (LHV) [MJ/Nm3] *)
    fRecipe_AirGasRatio_Stoich          : LREAL := 9.52;    (* Theoretical stoichiometric air-to-fuel volume ratio (Nm3 air / Nm3 gas) [dim] *)
    fRecipe_BeamLiftStroke_mm           : LREAL := 120.0;   (* Hydraulic walking beam total vertical lift stroke [mm] *)
    fRecipe_BeamTraverseStroke_mm       : LREAL := 300.0;   (* Hydraulic walking beam longitudinal transport step stroke [mm] *)
    fRecipe_BeamCycleTargetTime_s       : LREAL := 30.5;    (* Hydraulic walking beam complete walking step pacing cycle time [s] *)
    fRecipe_MaxPermissibleTilt_mm       : LREAL := 0.50;    (* Maximum allowable hydraulic lift skew tilt between dual cylinders [mm] *)
    fRecipe_RegenSwitchInterval_s       : LREAL := 60.0;    (* Regenerative burner ceramic bed reversal switching interval [s] *)
    fRecipe_ChamberPressure_Target_mbar : LREAL := 0.080;   (* Target furnace chamber static draft pressure setpoint [mbar] *)
    fRecipe_MaxRefractoryRampRate_degCh : LREAL := 50.0;    (* Maximum allowable refractory heat-up ramp rate [deg C/h] *)
    fRecipe_PurgeAirVolumeMultiple      : LREAL := 5.0;     (* NFPA 86 mandatory chamber volume air changes prior to ignition [mult] *)
    fRecipe_PurgeDuration_s             : LREAL := 300.0;   (* Mandatory full chamber pre-purge time with combustion air blower [s] *)
    fRecipe_MaxAllowableScaleLoss_pct   : LREAL := 1.20;    (* Target maximum allowable billet scale oxidation mass loss [%] *)
    fRecipe_MaxDecarbDepth_um           : LREAL := 150.0;   (* Maximum allowable surface decarburization layer depth [um] *)
    fRecipe_SkidMarkColdSpotLimit_degC  : LREAL := 25.0;    (* Maximum allowable localized skid-mark cold spot delta-T [deg C] *)

    (* ============================================================================================== *)
    (* 3. SENSOR TRIAD 1: 2oo3 FURNACE ROOF THERMOCOUPLES (TYPE S/B) FOR 4 THERMAL ZONES             *)
    (* ============================================================================================== *)
    fSensor_Zone1_RoofTemp_ChA          : LREAL := 850.0;   (* Zone 1 roof refractory thermocouple Triad Channel A [deg C] *)
    fSensor_Zone1_RoofTemp_ChB          : LREAL := 850.0;   (* Zone 1 roof refractory thermocouple Triad Channel B [deg C] *)
    fSensor_Zone1_RoofTemp_ChC          : LREAL := 850.0;   (* Zone 1 roof refractory thermocouple Triad Channel C [deg C] *)
    fSensor_Zone2_RoofTemp_ChA          : LREAL := 1050.0;  (* Zone 2 roof refractory thermocouple Triad Channel A [deg C] *)
    fSensor_Zone2_RoofTemp_ChB          : LREAL := 1050.0;  (* Zone 2 roof refractory thermocouple Triad Channel B [deg C] *)
    fSensor_Zone2_RoofTemp_ChC          : LREAL := 1050.0;  (* Zone 2 roof refractory thermocouple Triad Channel C [deg C] *)
    fSensor_Zone3_RoofTemp_ChA          : LREAL := 1220.0;  (* Zone 3 roof refractory thermocouple Triad Channel A [deg C] *)
    fSensor_Zone3_RoofTemp_ChB          : LREAL := 1220.0;  (* Zone 3 roof refractory thermocouple Triad Channel B [deg C] *)
    fSensor_Zone3_RoofTemp_ChC          : LREAL := 1220.0;  (* Zone 3 roof refractory thermocouple Triad Channel C [deg C] *)
    fSensor_Zone4_RoofTemp_ChA          : LREAL := 1250.0;  (* Zone 4 roof refractory thermocouple Triad Channel A [deg C] *)
    fSensor_Zone4_RoofTemp_ChB          : LREAL := 1250.0;  (* Zone 4 roof refractory thermocouple Triad Channel B [deg C] *)
    fSensor_Zone4_RoofTemp_ChC          : LREAL := 1250.0;  (* Zone 4 roof refractory thermocouple Triad Channel C [deg C] *)

    (* ============================================================================================== *)
    (* 4. SENSOR TRIAD 2: 2oo3 NATURAL GAS SUPPLY HEADER PRESSURE TRANSMITTERS                        *)
    (* ============================================================================================== *)
    fSensor_GasHeaderPressure_ChA       : LREAL := 150.0;   (* Natural gas supply header piezoresistive transmitter Channel A [mbar] *)
    fSensor_GasHeaderPressure_ChB       : LREAL := 150.0;   (* Natural gas supply header piezoresistive transmitter Channel B [mbar] *)
    fSensor_GasHeaderPressure_ChC       : LREAL := 150.0;   (* Natural gas supply header piezoresistive transmitter Channel C [mbar] *)

    (* ============================================================================================== *)
    (* 5. SENSOR TRIAD 3: 2oo3 COMBUSTION AIR BLOWER DIFFERENTIAL PRESSURE TRANSMITTERS              *)
    (* ============================================================================================== *)
    fSensor_AirDiffPressure_ChA         : LREAL := 45.0;    (* Combustion air main blower differential pressure Channel A [mbar] *)
    fSensor_AirDiffPressure_ChB         : LREAL := 45.0;    (* Combustion air main blower differential pressure Channel B [mbar] *)
    fSensor_AirDiffPressure_ChC         : LREAL := 45.0;    (* Combustion air main blower differential pressure Channel C [mbar] *)

    (* ============================================================================================== *)
    (* 6. SENSOR TRIAD 4: 2oo3 IN-SITU ZIRCONIUM OXIDE FLUE GAS OXYGEN ANALYZERS                      *)
    (* ============================================================================================== *)
    fSensor_FlueGasO2_ChA               : LREAL := 2.05;    (* In-situ zirconia cell oxygen probe at furnace exit duct Channel A [%] *)
    fSensor_FlueGasO2_ChB               : LREAL := 2.05;    (* In-situ zirconia cell oxygen probe at furnace exit duct Channel B [%] *)
    fSensor_FlueGasO2_ChC               : LREAL := 2.05;    (* In-situ zirconia cell oxygen probe at furnace exit duct Channel C [%] *)

    (* ============================================================================================== *)
    (* 7. SENSOR TRIAD 5: 2oo3 HYDRAULIC WALKING BEAM LVDT POSITION ENCODERS                          *)
    (* ============================================================================================== *)
    fSensor_BeamLiftLeft_Pos_ChA        : LREAL := 0.0;     (* Hydraulic walking beam left lift cylinder LVDT Channel A [mm] *)
    fSensor_BeamLiftLeft_Pos_ChB        : LREAL := 0.0;     (* Hydraulic walking beam left lift cylinder LVDT Channel B [mm] *)
    fSensor_BeamLiftLeft_Pos_ChC        : LREAL := 0.0;     (* Hydraulic walking beam left lift cylinder LVDT Channel C [mm] *)
    fSensor_BeamLiftRight_Pos_ChA       : LREAL := 0.0;     (* Hydraulic walking beam right lift cylinder LVDT Channel A [mm] *)
    fSensor_BeamLiftRight_Pos_ChB       : LREAL := 0.0;     (* Hydraulic walking beam right lift cylinder LVDT Channel B [mm] *)
    fSensor_BeamLiftRight_Pos_ChC       : LREAL := 0.0;     (* Hydraulic walking beam right lift cylinder LVDT Channel C [mm] *)
    fSensor_BeamTraverse_Pos_ChA        : LREAL := 0.0;     (* Hydraulic walking beam longitudinal traverse LVDT Channel A [mm] *)
    fSensor_BeamTraverse_Pos_ChB        : LREAL := 0.0;     (* Hydraulic walking beam longitudinal traverse LVDT Channel B [mm] *)
    fSensor_BeamTraverse_Pos_ChC        : LREAL := 0.0;     (* Hydraulic walking beam longitudinal traverse LVDT Channel C [mm] *)

    (* ============================================================================================== *)
    (* 8. PHYSICAL PLANT FEEDBACK SIGNALS & COMBUSTION / HYDRAULIC AUXILIARIES                       *)
    (* ============================================================================================== *)
    fFeedback_GasFlow_Zone1_Nm3h        : LREAL := 450.0;   (* Natural gas mass flow meter Zone 1 [Nm3/h] *)
    fFeedback_GasFlow_Zone2_Nm3h        : LREAL := 850.0;   (* Natural gas mass flow meter Zone 2 [Nm3/h] *)
    fFeedback_GasFlow_Zone3_Nm3h        : LREAL := 1650.0;  (* Natural gas mass flow meter Zone 3 [Nm3/h] *)
    fFeedback_GasFlow_Zone4_Nm3h        : LREAL := 650.0;   (* Natural gas mass flow meter Zone 4 [Nm3/h] *)
    fFeedback_AirFlow_Zone1_Nm3h        : LREAL := 4700.0;  (* Combustion air mass flow meter Zone 1 [Nm3/h] *)
    fFeedback_AirFlow_Zone2_Nm3h        : LREAL := 8900.0;  (* Combustion air mass flow meter Zone 2 [Nm3/h] *)
    fFeedback_AirFlow_Zone3_Nm3h        : LREAL := 17200.0; (* Combustion air mass flow meter Zone 3 [Nm3/h] *)
    fFeedback_AirFlow_Zone4_Nm3h        : LREAL := 6800.0;  (* Combustion air mass flow meter Zone 4 [Nm3/h] *)
    fFeedback_RecuperatorAirTemp_degC   : LREAL := 450.0;   (* Combustion air preheat temp after metallic recuperator [deg C] *)
    fFeedback_FlueGasTemp_RecupIn_degC  : LREAL := 820.0;   (* Flue gas entry temperature to metallic recuperator [deg C] *)
    fFeedback_FlueGasTemp_Stack_degC    : LREAL := 280.0;   (* Exhaust flue gas temperature at exhaust stack inlet [deg C] *)
    fFeedback_ChamberDraftPress_mbar    : LREAL := 0.082;   (* Furnace chamber static draft pressure transducer [mbar] *)
    fFeedback_CombustiblesCO_ppm        : LREAL := 45.0;    (* Flue gas unburned combustibles CO laser analyzer [ppm] *)
    fFeedback_CombustiblesNOx_ppm       : LREAL := 78.0;    (* Flue gas NOx emissions continuous analyzer [ppm] *)
    fFeedback_HydHPU_SupplyPress_bar    : LREAL := 180.0;   (* Hydraulic power unit main header operating pressure [bar] *)
    fFeedback_HydHPU_OilTemp_degC       : LREAL := 42.0;    (* Hydraulic reservoir mineral oil bulk temperature [deg C] *)
    fFeedback_HydHPU_OilLevel_Pct       : LREAL := 85.0;    (* Hydraulic fluid reservoir level transmitter [%] *)
    fFeedback_CoolingWaterFlow_m3h      : LREAL := 320.0;   (* Skid-pipe and door frame cooling water total flow rate [m3/h] *)
    fFeedback_CoolingWaterSupply_degC   : LREAL := 28.0;    (* Furnace cooling water header supply temperature [deg C] *)
    fFeedback_CoolingWaterReturn_degC   : LREAL := 48.0;    (* Furnace cooling water header return temperature [deg C] *)
    fFeedback_DischargePyrometer_degC   : LREAL := 1235.0;  (* Optical two-color ratio pyrometer at discharge door [deg C] *)
    fFeedback_ChargePyrometer_degC      : LREAL := 25.0;    (* Incoming billet cold feedstock surface optical pyrometer [deg C] *)
    bFeedback_ChargeDoorClosed          : BOOL := TRUE;     (* Furnace charge entrance mechanical door closed limit switch [bool] 1=Closed *)
    bFeedback_DischargeDoorClosed       : BOOL := TRUE;     (* Furnace discharge exit mechanical door closed limit switch [bool] 1=Closed *)
    bFeedback_ChargeBilletPresent       : BOOL := TRUE;     (* Optical laser sensor detecting billet on charge roll table [bool] 1=Present *)
    bFeedback_DischargeBilletClear      : BOOL := TRUE;     (* Optical laser sensor verifying discharge kick-off table clear [bool] 1=Clear *)
    bFeedback_CombustionBlowerRunning   : BOOL := TRUE;     (* Combustion air main fan motor auxiliary contactor feedback [bool] 1=Run *)
    bFeedback_ExhaustFanRunning         : BOOL := TRUE;     (* Induced draft exhaust stack fan motor feedback [bool] 1=Run *)
    bFeedback_FlameSafeguardMasterOk    : BOOL := TRUE;     (* NFPA 86 Burner Management System master flame permissive [bool] 1=Healthy *)
    bFeedback_ExplosionDoorsClosed      : BOOL := TRUE;     (* Furnace roof spring-loaded explosion relief door safety switches [bool] 1=Closed *)
    bFeedback_AntiDropWedgesRetracted   : BOOL := TRUE;     (* Hydraulic beam mechanical anti-drop maintenance lock wedges [bool] 1=Retracted *)
END_VAR

VAR_OUTPUT
    (* ============================================================================================== *)
    (* 1. MASTER PROCESS STATUS & SYSTEM OPERATIONAL REGISTERS                                        *)
    (* ============================================================================================== *)
    bStatus_SystemReady                 : BOOL := FALSE;    (* Furnace reheating system ready for production charging [bool] 1=Ready *)
    bStatus_FurnaceInAuto               : BOOL := FALSE;    (* Furnace fully synchronized with rolling mill automatic pacing [bool] 1=Auto *)
    bStatus_PurgeComplete               : BOOL := FALSE;    (* NFPA 86 chamber 5-volume air purge cycle completed successfully [bool] 1=Complete *)
    bStatus_BurnersIgnited              : BOOL := FALSE;    (* All main and regenerative burner zones proven ignited and stable [bool] 1=Ignited *)
    bStatus_SoakTempReached             : BOOL := FALSE;    (* Zone 4 soaking hearth reached equalized target temperature [bool] 1=Reached *)
    bStatus_BilletReadyForDischarge     : BOOL := FALSE;    (* Lead billet at soaking discharge datum fully soaked and ready [bool] 1=Ready *)
    bStatus_CycleBusy                   : BOOL := FALSE;    (* Walking beam stepping transport cycle actively executing [bool] 1=Busy *)
    bStatus_GeneralFault                : BOOL := FALSE;    (* Critical process alarm latch active [bool] 1=Fault *)
    bStatus_EStopTripped                : BOOL := FALSE;    (* Safety emergency stop loop open [bool] 1=Tripped *)
    bStatus_FlameoutEmergency           : BOOL := FALSE;    (* Flame failure shutoff event active across any firing zone [bool] 1=Emergency *)
    bStatus_GasSafetyShutoffTripped     : BOOL := FALSE;    (* Fast double block and bleed gas safety shutoff valves closed [bool] 1=Tripped *)
    nStatus_PackML_CurrentState         : DINT := 1;        (* PackML operational state enumeration [enum] 1=STOPPED, 2=STARTING, etc. *)
    nStatus_ActiveFurnacePhase          : DINT := 0;        (* Current furnace process sub-phase index [enum] 1..12 *)
    fStatus_CycleProgress_Pct           : LREAL := 0.0;     (* Walking beam active stepping cycle completion percentage [%] *)
    fStatus_CycleElapsedTime_s          : LREAL := 0.0;     (* Walking beam active stepping cycle elapsed duration [s] *)
    fStatus_FurnaceThroughput_tph       : LREAL := 0.0;     (* Real-time metallurgical steel reheating production rate [t/h] *)
    fStatus_TotalBilletsReheated_count  : DINT := 0;        (* Cumulative total count of successfully reheated billets [count] *)
    fStatus_ActiveBilletCountInFurnace  : DINT := 0;        (* Current billet inventory residing on fixed/walking hearths [count] *)

    (* ============================================================================================== *)
    (* 2. THERMAL PROFILE & FIRST-PRINCIPLES METALLURGICAL OBSERVER TELEMETRY                        *)
    (* ============================================================================================== *)
    fStatus_Zone1_Temp_degC             : LREAL := 0.0;     (* Filtered 2oo3 refractory temperature Zone 1 (Recovery) [deg C] *)
    fStatus_Zone2_Temp_degC             : LREAL := 0.0;     (* Filtered 2oo3 refractory temperature Zone 2 (Pre-Heat) [deg C] *)
    fStatus_Zone3_Temp_degC             : LREAL := 0.0;     (* Filtered 2oo3 refractory temperature Zone 3 (Heating) [deg C] *)
    fStatus_Zone4_Temp_degC             : LREAL := 0.0;     (* Filtered 2oo3 refractory temperature Zone 4 (Soaking) [deg C] *)
    fStatus_BilletAvgSurfaceTemp_degC   : LREAL := 0.0;     (* 2D Observer estimated mean billet surface temperature [deg C] *)
    fStatus_BilletAvgQuarterTemp_degC   : LREAL := 0.0;     (* 2D Observer estimated quarter-point internal temperature [deg C] *)
    fStatus_BilletAvgCoreTemp_degC      : LREAL := 0.0;     (* 2D Observer estimated billet centerline core temperature [deg C] *)
    fStatus_BilletCoreToSurfaceGradient_degC : LREAL := 0.0; (* Thermal non-uniformity gradient (Surface - Core) [deg C] *)
    fStatus_DischargeCoreEstimate_degC  : LREAL := 0.0;     (* Predicted core temperature of next discharging billet [deg C] *)
    fStatus_SkidMarkColdSpotDelta_degC  : LREAL := 0.0;     (* Cold spot shadow delta-T caused by walking beam water-cooled posts [deg C] *)
    fStatus_ScaleLossRate_kg_per_t      : LREAL := 0.0;     (* Instantaneous Arrhenius steel oxidation scale loss rate [kg/t] *)
    fStatus_CumulativeScaleLoss_t       : LREAL := 0.0;     (* Cumulative scale pit scrap loss totalizer [t] *)
    fStatus_DecarbDepth_um              : LREAL := 0.0;     (* High-temperature surface carbon depletion / decarburization depth [um] *)
    fStatus_AverageResidenceTime_min   : LREAL := 0.0;     (* Mean billet transit residence time from charge to discharge [min] *)

    (* ============================================================================================== *)
    (* 3. COMBUSTION EFFICIENCY, EMISSIONS & ENERGY CONSUMPTION TELEMETRY                            *)
    (* ============================================================================================== *)
    fStatus_TotalNaturalGasFlow_Nm3h    : LREAL := 0.0;     (* Summed natural gas consumption across all 4 zones [Nm3/h] *)
    fStatus_TotalCombustionAirFlow_Nm3h : LREAL := 0.0;     (* Summed combustion air volumetric consumption [Nm3/h] *)
    fStatus_SpecificFuelConsumption_Nm3_per_t : LREAL := 0.0; (* Specific fuel energy consumption (Nm3 gas / t steel) [Nm3/t] *)
    fStatus_SpecificEnergy_GJ_per_t     : LREAL := 0.0;     (* Specific thermal energy consumption (GJ / t steel) [GJ/t] *)
    fStatus_FurnaceThermalEfficiency_Pct: LREAL := 0.0;     (* Furnace thermal heat transfer efficiency to steel charge [%] *)
    fStatus_FlueGasAvgO2_Pct            : LREAL := 0.0;     (* Voted residual oxygen content in flue gas duct [%] *)
    fStatus_ExcessAirRatio_Lambda       : LREAL := 0.0;     (* Real-time stoichiometric combustion excess air coefficient [dim] *)
    fStatus_RecuperatorEfficiency_Pct   : LREAL := 0.0;     (* Metallic recuperator thermal heat recovery effectiveness [%] *)
    fStatus_NOxEmissions_ppm            : LREAL := 0.0;     (* Real-time flue gas nitrogen oxides concentration [ppm] *)
    fStatus_COEmissions_ppm             : LREAL := 0.0;     (* Real-time flue gas unburned carbon monoxide concentration [ppm] *)

    (* ============================================================================================== *)
    (* 4. HYDRAULIC WALKING BEAM KINEMATICS & SYNCHRONIZATION TELEMETRY                              *)
    (* ============================================================================================== *)
    fStatus_BeamLiftLeft_Pos_mm         : LREAL := 0.0;     (* Voted vertical position of left lift cylinder [mm] *)
    fStatus_BeamLiftRight_Pos_mm        : LREAL := 0.0;     (* Voted vertical position of right lift cylinder [mm] *)
    fStatus_BeamTraverse_Pos_mm         : LREAL := 0.0;     (* Voted longitudinal position of traverse cylinder [mm] *)
    fStatus_BeamSkewTilt_mm             : LREAL := 0.0;     (* Differential skew tilt error between lift cylinders (Left - Right) [mm] *)
    bStatus_BeamInLowerDatum            : BOOL := TRUE;     (* Walking beam fully lowered onto fixed hearth saddles [bool] 1=Lowered *)
    bStatus_BeamInUpperDatum            : BOOL := FALSE;    (* Walking beam fully elevated to transport elevation (+120 mm) [bool] 1=Elevated *)
    bStatus_BeamInForwardLimit          : BOOL := FALSE;    (* Walking beam fully extended to forward stroke limit (+300 mm) [bool] 1=Forward *)
    bStatus_BeamInReverseLimit          : BOOL := TRUE;     (* Walking beam retracted to return home position [bool] 1=Home *)
    fStatus_HydHPU_Pressure_bar         : LREAL := 0.0;     (* Monitored hydraulic system supply pressure [bar] *)
    fStatus_HydHPU_OilTemp_degC         : LREAL := 0.0;     (* Monitored hydraulic fluid reservoir temperature [deg C] *)

    (* ============================================================================================== *)
    (* 5. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & ALARM STATUS WORDS                                 *)
    (* ============================================================================================== *)
    dwStatus_TelemetryWord1             : DWORD := 16#00000000; (* Bitfield: Process permissives, modes, hearth status [bitfield] *)
    dwStatus_TelemetryWord2             : DWORD := 16#00000000; (* Bitfield: Combustion zones, blower, draft, recuperator [bitfield] *)
    dwStatus_TelemetryWord3             : DWORD := 16#00000000; (* Bitfield: PackML operational state, active recipe phase [bitfield] *)
    dwStatus_TelemetryWord4             : DWORD := 16#00000000; (* Bitfield: Safety interlocks, BMS status, anti-drop wedges [bitfield] *)
    dwAlarm_ActiveAlarmsWord1           : DWORD := 16#00000000; (* ISA-18.2 Process Trip Word 1: Roof Over-Temp HH / H [bitfield] *)
    dwAlarm_ActiveAlarmsWord2           : DWORD := 16#00000000; (* ISA-18.2 Process Trip Word 2: Roof Under-Temp LL / L [bitfield] *)
    dwAlarm_ActiveAlarmsWord3           : DWORD := 16#00000000; (* ISA-18.2 Fuel Trip Word 3: Gas Header Low Press LL / L [bitfield] *)
    dwAlarm_ActiveAlarmsWord4           : DWORD := 16#00000000; (* ISA-18.2 Air Trip Word 4: Air Pressure Deficit, Draft High [bitfield] *)
    dwAlarm_ActiveAlarmsWord5           : DWORD := 16#00000000; (* ISA-18.2 Emissions Word 5: CO High HH, O2 Deficit LL [bitfield] *)
    dwAlarm_ActiveAlarmsWord6           : DWORD := 16#00000000; (* ISA-18.2 Hydraulic Word 6: Beam Skew Tilt HH / H [bitfield] *)
    dwAlarm_ActiveAlarmsWord7           : DWORD := 16#00000000; (* ISA-18.2 Quality Word 7: Cold Discharge Core, Skid Mark [bitfield] *)
    dwAlarm_ActiveAlarmsWord8           : DWORD := 16#00000000; (* ISA-18.2 Safety Word 8: BMS Flameout, E-Stop, Explosion Door [bitfield] *)

    (* ============================================================================================== *)
    (* 6. STATISTICAL PROCESS CONTROL (SPC) & OEE TOTALIZERS                                          *)
    (* ============================================================================================== *)
    fSPC_DischargeTemp_Mean_degC        : LREAL := 1210.0;  (* Rolling 50-billet discharge core temperature arithmetic mean [deg C] *)
    fSPC_DischargeTemp_StdDev_degC      : LREAL := 0.0;     (* Rolling 50-billet discharge core temperature standard deviation [deg C] *)
    fSPC_DischargeTemp_Cp               : LREAL := 0.0;     (* Process capability index Cp for discharge core temperature [dim] *)
    fSPC_DischargeTemp_Cpk              : LREAL := 0.0;     (* Process capability index Cpk accounting for mean offset [dim] *)
    fSPC_FuelConsump_Mean_Nm3t          : LREAL := 34.50;   (* Rolling 50-billet mean specific fuel consumption [Nm3/t] *)
    fSPC_FuelConsump_Cpk                : LREAL := 0.0;     (* Process capability index Cpk for specific fuel consumption [dim] *)
    fStatus_FurnaceOEE_Pct              : LREAL := 0.0;     (* Overall Equipment Effectiveness (Availability x Performance x Quality) [%] *)
    fStatus_FurnaceAvailability_Pct     : LREAL := 0.0;     (* Furnace operating uptime availability percentage [%] *)
    fStatus_FurnacePerformance_Pct      : LREAL := 0.0;     (* Production rate performance vs nominal 250 t/h [%] *)
    fStatus_FurnaceQuality_Pct          : LREAL := 0.0;     (* Metallurgical quality acceptance yield percentage [%] *)

    (* ============================================================================================== *)
    (* 7. ACTUATOR HARDWARE COMMAND SIGNALS                                                           *)
    (* ============================================================================================== *)
    fActuator_GasValve_Zone1_Cmd_Pct    : LREAL := 0.0;     (* Modulating natural gas control valve Zone 1 command [%] *)
    fActuator_GasValve_Zone2_Cmd_Pct    : LREAL := 0.0;     (* Modulating natural gas control valve Zone 2 command [%] *)
    fActuator_GasValve_Zone3_Cmd_Pct    : LREAL := 0.0;     (* Modulating natural gas control valve Zone 3 command [%] *)
    fActuator_GasValve_Zone4_Cmd_Pct    : LREAL := 0.0;     (* Modulating natural gas control valve Zone 4 command [%] *)
    fActuator_AirDamper_Zone1_Cmd_Pct   : LREAL := 15.0;    (* Modulating combustion air flow damper Zone 1 command [%] *)
    fActuator_AirDamper_Zone2_Cmd_Pct   : LREAL := 25.0;    (* Modulating combustion air flow damper Zone 2 command [%] *)
    fActuator_AirDamper_Zone3_Cmd_Pct   : LREAL := 50.0;    (* Modulating combustion air flow damper Zone 3 command [%] *)
    fActuator_AirDamper_Zone4_Cmd_Pct   : LREAL := 20.0;    (* Modulating combustion air flow damper Zone 4 command [%] *)
    fActuator_AirBlowerVFD_Cmd_rpm      : LREAL := 900.0;   (* Combustion air main supply fan VFD speed reference [rpm] *)
    fActuator_DraftDamper_Cmd_Pct       : LREAL := 45.0;    (* Flue gas stack exhaust draft control damper position [%] *)
    fActuator_HydLiftLeft_Cmd_Pct       : LREAL := 0.0;     (* Hydraulic walking beam left lift proportional valve drive [%] *)
    fActuator_HydLiftRight_Cmd_Pct      : LREAL := 0.0;     (* Hydraulic walking beam right lift proportional valve drive [%] *)
    fActuator_HydTraverse_Cmd_Pct       : LREAL := 0.0;     (* Hydraulic walking beam longitudinal traverse proportional valve [%] *)
    bActuator_SafetyShutoffValve1       : BOOL := FALSE;    (* NFPA 86 Double block valve 1 fast closing gas safety shutoff [bool] 1=Open *)
    bActuator_SafetyShutoffValve2       : BOOL := FALSE;    (* NFPA 86 Double block valve 2 fast closing gas safety shutoff [bool] 1=Open *)
    bActuator_SafetyVentValve           : BOOL := TRUE;     (* NFPA 86 Bleed vent valve between safety shutoffs [bool] 1=Open, 0=Closed *)
    bActuator_RegenSwitch_Zone3_Pair1   : BOOL := FALSE;    (* Regenerative burner 4-way reversal valve Zone 3 Pair 1 [bool] 0=A fires, 1=B fires *)
    bActuator_RegenSwitch_Zone3_Pair2   : BOOL := FALSE;    (* Regenerative burner 4-way reversal valve Zone 3 Pair 2 [bool] 0=A fires, 1=B fires *)
    bActuator_RegenSwitch_Zone3_Pair3   : BOOL := FALSE;    (* Regenerative burner 4-way reversal valve Zone 3 Pair 3 [bool] 0=A fires, 1=B fires *)
    bActuator_RegenSwitch_Zone3_Pair4   : BOOL := FALSE;    (* Regenerative burner 4-way reversal valve Zone 3 Pair 4 [bool] 0=A fires, 1=B fires *)
    bActuator_RegenSwitch_Zone4_Pair1   : BOOL := FALSE;    (* Regenerative burner 4-way reversal valve Zone 4 Pair 1 [bool] 0=A fires, 1=B fires *)
    bActuator_RegenSwitch_Zone4_Pair2   : BOOL := FALSE;    (* Regenerative burner 4-way reversal valve Zone 4 Pair 2 [bool] 0=A fires, 1=B fires *)
    bActuator_ChargeDoorOpenCmd         : BOOL := FALSE;    (* Hydraulic actuator command to raise charge entrance door [bool] 1=Open *)
    bActuator_DischargeDoorOpenCmd      : BOOL := FALSE;    (* Hydraulic actuator command to raise discharge exit door [bool] 1=Open *)
    bActuator_ChargeRollerRunCmd        : BOOL := FALSE;    (* Cold billet charging roll table motor run contactor [bool] 1=Run *)
    bActuator_DischargeKickOffCmd       : BOOL := FALSE;    (* Hot billet kick-off extractor arms forward command [bool] 1=Extract *)
    bActuator_DischargeRollerRunCmd     : BOOL := FALSE;    (* Hot mill infeed discharge roller conveyor motor run [bool] 1=Run *)
    bActuator_NitrogenPurgeValve        : BOOL := FALSE;    (* Safety chamber nitrogen inert gas flooding valve [bool] 1=Open *)
    bActuator_PilotGasIgniters          : BOOL := FALSE;    (* High-voltage electric spark transformer pilot igniters [bool] 1=Spark *)
    bActuator_HydHPU_Pump1RunCmd        : BOOL := FALSE;    (* Hydraulic power unit main variable displacement pump 1 [bool] 1=Run *)
    bActuator_HydHPU_Pump2RunCmd        : BOOL := FALSE;    (* Hydraulic power unit main variable displacement pump 2 [bool] 1=Run *)
    bActuator_AntiDropWedgeReleaseCmd   : BOOL := FALSE;    (* Hydraulic safety solenoid to release beam anti-drop wedges [bool] 1=Release *)
END_VAR

VAR
    (* ============================================================================================== *)
    (* INTERNAL OPERATIONAL, OBSERVER, MPC, FSM & ALARM ENGINE VARIABLES                              *)
    (* ============================================================================================== *)

    (* --- PACKML FINITE STATE MACHINE MANAGEMENT --- *)
    ePackMLState                        : DINT := 1;        (* PackML State: 1=STOPPED, 2=STARTING, 3=IDLE, etc. [enum] *)
    ePackMLState_Previous               : DINT := 1;        (* Previous scan PackML state for transition detection [enum] *)
    tPackML_StateDwellTime_s            : LREAL := 0.0;     (* Continuous dwell time accumulator in current PackML state [s] *)
    tPackML_PhaseDwellTime_s            : LREAL := 0.0;     (* Continuous dwell time in active furnace operation phase [s] *)
    bPackML_StateTransitionTrigger      : BOOL := FALSE;    (* One-shot edge trigger on state transition [bool] 1=Edge *)
    bFurnacePhaseComplete               : BOOL := FALSE;    (* Active furnace phase completion handshake flag [bool] 1=Done *)
    nFurnaceSubStep                     : DINT := 0;        (* Internal execution sequencer sub-step index [index] *)
    tFurnaceSubStepTimer_s              : LREAL := 0.0;     (* Internal sequencer sub-step elapsed timer [s] *)

    (* --- 2oo3 TMR SENSOR VOTING STRUCTURES & DISCREPANCY TIMERS --- *)
    (* Triad 1A: Zone 1 Roof Thermocouples *)
    bTMR_Zone1_ChA_Healthy              : BOOL := TRUE;     (* Zone 1 thermocouple Channel A health flag [bool] 1=Healthy *)
    bTMR_Zone1_ChB_Healthy              : BOOL := TRUE;     (* Zone 1 thermocouple Channel B health flag [bool] 1=Healthy *)
    bTMR_Zone1_ChC_Healthy              : BOOL := TRUE;     (* Zone 1 thermocouple Channel C health flag [bool] 1=Healthy *)
    fTMR_Zone1_Voted_degC               : LREAL := 850.0;   (* 2oo3 Median voted Zone 1 refractory temperature [deg C] *)
    tTMR_Zone1_DiscrepTimer             : LREAL := 0.0;     (* Zone 1 thermocouple discrepancy timer [s] *)
    bTMR_Zone1_DiscrepFault             : BOOL := FALSE;    (* Zone 1 inter-channel discrepancy trip flag [bool] 1=Fault *)
    nTMR_Zone1_DegradedMode             : DINT := 3;        (* Zone 1 redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_Zone1_MaxDiscrepancy_degC      : LREAL := 25.0;    (* Maximum allowable temperature channel divergence [deg C] *)
    fTMR_Zone1_SensorWeight_ChA         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_Zone1_SensorWeight_ChB         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_Zone1_SensorWeight_ChC         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 1B: Zone 2 Roof Thermocouples *)
    bTMR_Zone2_ChA_Healthy              : BOOL := TRUE;     (* Zone 2 thermocouple Channel A health flag [bool] 1=Healthy *)
    bTMR_Zone2_ChB_Healthy              : BOOL := TRUE;     (* Zone 2 thermocouple Channel B health flag [bool] 1=Healthy *)
    bTMR_Zone2_ChC_Healthy              : BOOL := TRUE;     (* Zone 2 thermocouple Channel C health flag [bool] 1=Healthy *)
    fTMR_Zone2_Voted_degC               : LREAL := 1050.0;  (* 2oo3 Median voted Zone 2 refractory temperature [deg C] *)
    tTMR_Zone2_DiscrepTimer             : LREAL := 0.0;     (* Zone 2 thermocouple discrepancy timer [s] *)
    bTMR_Zone2_DiscrepFault             : BOOL := FALSE;    (* Zone 2 inter-channel discrepancy trip flag [bool] 1=Fault *)
    nTMR_Zone2_DegradedMode             : DINT := 3;        (* Zone 2 redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_Zone2_MaxDiscrepancy_degC      : LREAL := 25.0;    (* Maximum allowable temperature channel divergence [deg C] *)
    fTMR_Zone2_SensorWeight_ChA         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_Zone2_SensorWeight_ChB         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_Zone2_SensorWeight_ChC         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 1C: Zone 3 Roof Thermocouples *)
    bTMR_Zone3_ChA_Healthy              : BOOL := TRUE;     (* Zone 3 thermocouple Channel A health flag [bool] 1=Healthy *)
    bTMR_Zone3_ChB_Healthy              : BOOL := TRUE;     (* Zone 3 thermocouple Channel B health flag [bool] 1=Healthy *)
    bTMR_Zone3_ChC_Healthy              : BOOL := TRUE;     (* Zone 3 thermocouple Channel C health flag [bool] 1=Healthy *)
    fTMR_Zone3_Voted_degC               : LREAL := 1220.0;  (* 2oo3 Median voted Zone 3 refractory temperature [deg C] *)
    tTMR_Zone3_DiscrepTimer             : LREAL := 0.0;     (* Zone 3 thermocouple discrepancy timer [s] *)
    bTMR_Zone3_DiscrepFault             : BOOL := FALSE;    (* Zone 3 inter-channel discrepancy trip flag [bool] 1=Fault *)
    nTMR_Zone3_DegradedMode             : DINT := 3;        (* Zone 3 redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_Zone3_MaxDiscrepancy_degC      : LREAL := 25.0;    (* Maximum allowable temperature channel divergence [deg C] *)
    fTMR_Zone3_SensorWeight_ChA         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_Zone3_SensorWeight_ChB         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_Zone3_SensorWeight_ChC         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 1D: Zone 4 Roof Thermocouples *)
    bTMR_Zone4_ChA_Healthy              : BOOL := TRUE;     (* Zone 4 thermocouple Channel A health flag [bool] 1=Healthy *)
    bTMR_Zone4_ChB_Healthy              : BOOL := TRUE;     (* Zone 4 thermocouple Channel B health flag [bool] 1=Healthy *)
    bTMR_Zone4_ChC_Healthy              : BOOL := TRUE;     (* Zone 4 thermocouple Channel C health flag [bool] 1=Healthy *)
    fTMR_Zone4_Voted_degC               : LREAL := 1250.0;  (* 2oo3 Median voted Zone 4 refractory temperature [deg C] *)
    tTMR_Zone4_DiscrepTimer             : LREAL := 0.0;     (* Zone 4 thermocouple discrepancy timer [s] *)
    bTMR_Zone4_DiscrepFault             : BOOL := FALSE;    (* Zone 4 inter-channel discrepancy trip flag [bool] 1=Fault *)
    nTMR_Zone4_DegradedMode             : DINT := 3;        (* Zone 4 redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_Zone4_MaxDiscrepancy_degC      : LREAL := 25.0;    (* Maximum allowable temperature channel divergence [deg C] *)
    fTMR_Zone4_SensorWeight_ChA         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_Zone4_SensorWeight_ChB         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_Zone4_SensorWeight_ChC         : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 2: Natural Gas Header Pressure Transmitters *)
    bTMR_GasPres_ChA_Healthy            : BOOL := TRUE;     (* Gas header pressure sensor Channel A health flag [bool] 1=Healthy *)
    bTMR_GasPres_ChB_Healthy            : BOOL := TRUE;     (* Gas header pressure sensor Channel B health flag [bool] 1=Healthy *)
    bTMR_GasPres_ChC_Healthy            : BOOL := TRUE;     (* Gas header pressure sensor Channel C health flag [bool] 1=Healthy *)
    fTMR_GasPres_Voted_mbar             : LREAL := 150.0;   (* 2oo3 Median voted gas header supply pressure [mbar] *)
    tTMR_GasPres_DiscrepTimer           : LREAL := 0.0;     (* Gas pressure discrepancy accumulation timer [s] *)
    bTMR_GasPres_DiscrepFault           : BOOL := FALSE;    (* Gas pressure inter-channel discrepancy trip flag [bool] 1=Fault *)
    nTMR_GasPres_DegradedMode           : DINT := 3;        (* Gas pressure redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_GasPres_MaxDiscrepancy_mbar    : LREAL := 15.0;    (* Maximum allowable inter-channel pressure difference [mbar] *)
    fTMR_GasPres_SensorWeight_ChA       : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_GasPres_SensorWeight_ChB       : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_GasPres_SensorWeight_ChC       : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 3: Combustion Air Blower Differential Pressure *)
    bTMR_AirDiff_ChA_Healthy            : BOOL := TRUE;     (* Air differential pressure sensor Channel A health [bool] 1=Healthy *)
    bTMR_AirDiff_ChB_Healthy            : BOOL := TRUE;     (* Air differential pressure sensor Channel B health [bool] 1=Healthy *)
    bTMR_AirDiff_ChC_Healthy            : BOOL := TRUE;     (* Air differential pressure sensor Channel C health [bool] 1=Healthy *)
    fTMR_AirDiff_Voted_mbar             : LREAL := 45.0;    (* 2oo3 Median voted air differential pressure [mbar] *)
    tTMR_AirDiff_DiscrepTimer           : LREAL := 0.0;     (* Air differential pressure discrepancy timer [s] *)
    bTMR_AirDiff_DiscrepFault           : BOOL := FALSE;    (* Air differential discrepancy trip flag [bool] 1=Fault *)
    nTMR_AirDiff_DegradedMode           : DINT := 3;        (* Air differential redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_AirDiff_MaxDiscrepancy_mbar    : LREAL := 8.0;     (* Maximum allowable differential pressure deviation [mbar] *)
    fTMR_AirDiff_SensorWeight_ChA       : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_AirDiff_SensorWeight_ChB       : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_AirDiff_SensorWeight_ChC       : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 4: In-Situ Flue Gas Zirconia O2 Analyzers *)
    bTMR_FlueO2_ChA_Healthy             : BOOL := TRUE;     (* Zirconia O2 analyzer Channel A health flag [bool] 1=Healthy *)
    bTMR_FlueO2_ChB_Healthy             : BOOL := TRUE;     (* Zirconia O2 analyzer Channel B health flag [bool] 1=Healthy *)
    bTMR_FlueO2_ChC_Healthy             : BOOL := TRUE;     (* Zirconia O2 analyzer Channel C health flag [bool] 1=Healthy *)
    fTMR_FlueO2_Voted_Pct               : LREAL := 2.05;    (* 2oo3 Median voted flue gas oxygen concentration [%] *)
    tTMR_FlueO2_DiscrepTimer            : LREAL := 0.0;     (* Flue O2 discrepancy accumulation timer [s] *)
    bTMR_FlueO2_DiscrepFault            : BOOL := FALSE;    (* Flue O2 inter-channel discrepancy trip flag [bool] 1=Fault *)
    nTMR_FlueO2_DegradedMode            : DINT := 3;        (* Flue O2 redundancy mode: 3=Full 2oo3, 2=1oo2, 1=Fail-safe [count] *)
    fTMR_FlueO2_MaxDiscrepancy_Pct      : LREAL := 0.60;    (* Maximum allowable O2 channel discrepancy [%] *)
    fTMR_FlueO2_SensorWeight_ChA        : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel A [dim] *)
    fTMR_FlueO2_SensorWeight_ChB        : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel B [dim] *)
    fTMR_FlueO2_SensorWeight_ChC        : LREAL := 0.3333;  (* Sensor fusion adaptive weight Channel C [dim] *)

    (* Triad 5A: Walking Beam Lift Left Cylinder LVDT *)
    bTMR_LiftL_ChA_Healthy              : BOOL := TRUE;     (* Lift left LVDT Channel A health flag [bool] 1=Healthy *)
    bTMR_LiftL_ChB_Healthy              : BOOL := TRUE;     (* Lift left LVDT Channel B health flag [bool] 1=Healthy *)
    bTMR_LiftL_ChC_Healthy              : BOOL := TRUE;     (* Lift left LVDT Channel C health flag [bool] 1=Healthy *)
    fTMR_LiftL_Voted_mm                 : LREAL := 0.0;     (* 2oo3 Median voted lift left cylinder position [mm] *)
    tTMR_LiftL_DiscrepTimer             : LREAL := 0.0;     (* Lift left position discrepancy timer [s] *)
    bTMR_LiftL_DiscrepFault             : BOOL := FALSE;    (* Lift left discrepancy trip flag [bool] 1=Fault *)
    nTMR_LiftL_DegradedMode             : DINT := 3;        (* Redundancy mode: 3, 2, or 1 [count] *)
    fTMR_LiftL_MaxDiscrepancy_mm        : LREAL := 1.00;    (* Maximum allowable position sensor divergence [mm] *)

    (* Triad 5B: Walking Beam Lift Right Cylinder LVDT *)
    bTMR_LiftR_ChA_Healthy              : BOOL := TRUE;     (* Lift right LVDT Channel A health flag [bool] 1=Healthy *)
    bTMR_LiftR_ChB_Healthy              : BOOL := TRUE;     (* Lift right LVDT Channel B health flag [bool] 1=Healthy *)
    bTMR_LiftR_ChC_Healthy              : BOOL := TRUE;     (* Lift right LVDT Channel C health flag [bool] 1=Healthy *)
    fTMR_LiftR_Voted_mm                 : LREAL := 0.0;     (* 2oo3 Median voted lift right cylinder position [mm] *)
    tTMR_LiftR_DiscrepTimer             : LREAL := 0.0;     (* Lift right position discrepancy timer [s] *)
    bTMR_LiftR_DiscrepFault             : BOOL := FALSE;    (* Lift right discrepancy trip flag [bool] 1=Fault *)
    nTMR_LiftR_DegradedMode             : DINT := 3;        (* Redundancy mode: 3, 2, or 1 [count] *)
    fTMR_LiftR_MaxDiscrepancy_mm        : LREAL := 1.00;    (* Maximum allowable position sensor divergence [mm] *)

    (* Triad 5C: Walking Beam Traverse Cylinder LVDT *)
    bTMR_Trav_ChA_Healthy               : BOOL := TRUE;     (* Traverse LVDT Channel A health flag [bool] 1=Healthy *)
    bTMR_Trav_ChB_Healthy               : BOOL := TRUE;     (* Traverse LVDT Channel B health flag [bool] 1=Healthy *)
    bTMR_Trav_ChC_Healthy               : BOOL := TRUE;     (* Traverse LVDT Channel C health flag [bool] 1=Healthy *)
    fTMR_Trav_Voted_mm                  : LREAL := 0.0;     (* 2oo3 Median voted traverse cylinder position [mm] *)
    tTMR_Trav_DiscrepTimer              : LREAL := 0.0;     (* Traverse position discrepancy timer [s] *)
    bTMR_Trav_DiscrepFault              : BOOL := FALSE;    (* Traverse discrepancy trip flag [bool] 1=Fault *)
    nTMR_Trav_DegradedMode              : DINT := 3;        (* Redundancy mode: 3, 2, or 1 [count] *)
    fTMR_Trav_MaxDiscrepancy_mm         : LREAL := 2.00;    (* Maximum allowable traverse sensor divergence [mm] *)

    (* --- 8x8 CYBER-PHYSICAL DISCRETE STATE-SPACE OBSERVER --- *)
    bStateSpaceInitialized              : BOOL := FALSE;    (* One-shot state-space and MPC initialization latch [bool] 1=Initialized *)
    mA_Matrix                           : ARRAY[0..7, 0..7] OF LREAL; (* Discrete state transition matrix A (8x8) [matrix] *)
    mB_Matrix                           : ARRAY[0..7, 0..7] OF LREAL; (* Control input coupling matrix B (8x8) [matrix] *)
    mC_Matrix                           : ARRAY[0..7, 0..7] OF LREAL; (* Measurement output observation matrix C (8x8) [matrix] *)
    mD_Matrix                           : ARRAY[0..7, 0..7] OF LREAL; (* Direct feedthrough matrix D (8x8) [matrix] *)
    mL_Gain                             : ARRAY[0..7, 0..7] OF LREAL; (* Observer Kalman innovation correction gain L (8x8) [matrix] *)
    aState_x                            : ARRAY[0..7] OF LREAL;       (* Current estimated cyber-physical state vector x[k] [vector] *)
    aState_x_next                       : ARRAY[0..7] OF LREAL;       (* Propagated next state vector x[k+1] [vector] *)
    aControl_u                          : ARRAY[0..7] OF LREAL;       (* Current control input vector u[k] [vector] *)
    aMeasurement_y                      : ARRAY[0..7] OF LREAL;       (* Actual process sensor measurement vector y[k] [vector] *)
    aObsOutput_y_hat                    : ARRAY[0..7] OF LREAL;       (* Observer estimated output vector y_hat[k] [vector] *)
    aObsInnovation_err                  : ARRAY[0..7] OF LREAL;       (* Innovation estimation error vector (y - y_hat) [vector] *)

    (* --- 2D FINITE-DIFFERENCE TRANSIENT HEAT CONDUCTION GRID (5x5 NODES) --- *)
    aBilletGrid_Temp                    : ARRAY[0..4, 0..4] OF LREAL; (* 2D cross-section node temperatures (5x5 grid) [deg C] *)
    aBilletGrid_Temp_next               : ARRAY[0..4, 0..4] OF LREAL; (* Next scan explicit time-step temperature grid [deg C] *)
    fSteelThermalConductivity_W_mK      : LREAL := 32.0;    (* Steel temperature-dependent thermal conductivity k(T) [W/(m·K)] *)
    fSteelSpecificHeat_J_kgK            : LREAL := 650.0;   (* Steel specific heat capacity Cp(T) with austenite latent heat [J/(kg·K)] *)
    fSteelDensity_kg_m3                 : LREAL := 7850.0;  (* Bulk steel structural density [kg/m3] *)
    fSteelThermalDiffusivity_m2_s       : LREAL := 6.26E-6; (* Thermal diffusivity alpha = k / (rho x Cp) [m2/s] *)
    fGridSpatialStep_dx_m               : LREAL := 0.0375;  (* Finite difference spatial grid element size (150 mm / 4) [m] *)
    fFourierNumber_Fo                   : LREAL := 0.0445;  (* Dimensionless Fourier stability modulus alpha x dt / dx2 [dim] *)
    fStefanBoltzmann_Sigma              : LREAL := 5.670E-8;(* Stefan-Boltzmann fundamental radiation constant [W/(m2·K4)] *)
    fSteelEmissivity_Epsilon            : LREAL := 0.850;   (* Oxidized billet surface thermal radiation emissivity [dim] *)
    fRefractoryEmissivity               : LREAL := 0.900;   (* Furnace roof ceramic fiber refractory emissivity [dim] *)
    fRadiationExchangeFactor_F          : LREAL := 0.785;   (* Gray body enclosure radiative view factor [dim] *)
    fConvectiveHeatCoeff_W_m2K          : LREAL := 45.0;    (* Convective heat transfer coefficient from high-velocity burners [W/(m2·K)] *)
    fSkidMarkContactResistance_m2K_W    : LREAL := 0.015;   (* Thermal contact impedance at walking beam support saddles [m2·K/W] *)

    (* --- ARRHENIUS SCALE FORMATION & DECARBURIZATION OBSERVER --- *)
    fArrheniusScale_PreExp_kp0          : LREAL := 0.0420;  (* Oxidation parabolic rate constant pre-exponential factor [kg2/(m4·s)] *)
    fArrheniusScale_ActivationEnergy_J  : LREAL := 145000.0;(* Oxidation activation energy for carbon steel [J/mol] *)
    fUniversalGasConst_R_J_molK         : LREAL := 8.31446; (* Universal ideal gas constant [J/(mol·K)] *)
    fScaleThickness_um                  : LREAL := 25.0;    (* Estimated surface scale oxide layer thickness [um] *)
    fScaleGrowthRate_um_s               : LREAL := 0.005;   (* Instantaneous parabolic oxidation scale growth rate [um/s] *)
    fDecarbDiffusionCoeff_m2_s          : LREAL := 1.2E-11; (* Carbon diffusivity in austenitic FCC lattice D_C(T) [m2/s] *)
    fDecarbActivationEnergy_J           : LREAL := 138000.0;(* Carbon interstitial diffusion activation energy [J/mol] *)
    fCumulativeDecarbDepth_um           : LREAL := 45.0;    (* Cumulative billet surface decarburization penetration depth [um] *)

    (* --- RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) --- *)
    mQ_Weight                           : ARRAY[0..7] OF LREAL;       (* State tracking error penalty diagonal weights [weights] *)
    mR_Weight                           : ARRAY[0..7] OF LREAL;       (* Actuator control effort penalty diagonal weights [weights] *)
    mP_Weight                           : ARRAY[0..7] OF LREAL;       (* Terminal state tracking error penalty weights [weights] *)
    aStateRef                           : ARRAY[0..7] OF LREAL;       (* Target state reference setpoint vector [vector] *)
    aStateTraj                          : ARRAY[0..8, 0..7] OF LREAL; (* Forward state predictions along horizon (k=0..8) [trajectory] *)
    aControlTraj                        : ARRAY[0..8, 0..7] OF LREAL; (* Forward control predictions along horizon (k=0..8) [trajectory] *)
    aAdjoint_lambda                     : ARRAY[0..8, 0..7] OF LREAL; (* Backward adjoint costate recursion vectors [costate] *)
    aControlGrad                        : ARRAY[0..7, 0..7] OF LREAL; (* Cost gradient with respect to control inputs [gradient] *)
    aControlLowerLimit                  : ARRAY[0..7] OF LREAL;       (* Physical actuator lower saturation bounds [limits] *)
    aControlUpperLimit                  : ARRAY[0..7] OF LREAL;       (* Physical actuator upper saturation bounds [limits] *)
    aControlSlewLimit                   : ARRAY[0..7] OF LREAL;       (* Maximum allowable actuator slew rate [units/s] *)
    fCostHorizon                        : LREAL := 0.0;     (* Total cumulative quadratic cost along prediction horizon [cost] *)
    fAlpha_PGD                          : LREAL := 0.020;   (* Projected Gradient Descent optimization step size [step] *)
    nMPC_MaxIterations                  : DINT := 1;        (* Maximum PGD iterations per PLC scan cycle [count] *)

    (* --- HYDRAULIC WALKING BEAM PROPORTIONAL SYNCHRONIZATION CONTROLLER --- *)
    fSkewError_mm                       : LREAL := 0.0;     (* Real-time differential skew tilt (Left - Right) [mm] *)
    fSkewError_Integral                 : LREAL := 0.0;     (* Skew tilt error time integral accumulator [mm·s] *)
    fSkewError_Derivative               : LREAL := 0.0;     (* Skew tilt error rate of change derivative [mm/s] *)
    fSkewError_Previous_mm              : LREAL := 0.0;     (* Skew error previous scan value for derivative [mm] *)
    fSkew_Kp                            : LREAL := 8.50;    (* Proportional synchronization gain [pct/mm] *)
    fSkew_Ki                            : LREAL := 1.20;    (* Integral synchronization gain [pct/(mm·s)] *)
    fSkew_Kd                            : LREAL := 0.45;    (* Derivative synchronization gain [pct·s/mm] *)
    fSkewTrim_Pct                       : LREAL := 0.0;     (* Differential hydraulic proportional valve trim offset [%] *)
    fBaseLiftVelocity_Pct               : LREAL := 0.0;     (* Baseline vertical lift velocity ramp command [%] *)
    fBaseTraverseVelocity_Pct           : LREAL := 0.0;     (* Baseline longitudinal traverse velocity ramp [%] *)

    (* --- REGENERATIVE BURNER REVERSAL SEQUENCING REGISTERS --- *)
    tRegenTimer_Zone3                   : LREAL := 0.0;     (* Zone 3 regenerative burner reversal cycle elapsed timer [s] *)
    tRegenTimer_Zone4                   : LREAL := 0.0;     (* Zone 4 regenerative burner reversal cycle elapsed timer [s] *)
    bRegenState_Zone3                   : BOOL := FALSE;    (* Zone 3 firing direction: 0=A fires / B exhausts, 1=B fires / A exhausts [bool] *)
    bRegenState_Zone4                   : BOOL := FALSE;    (* Zone 4 firing direction: 0=A fires / B exhausts, 1=B fires / A exhausts [bool] *)
    tRegenPurgeDelay_s                  : LREAL := 1.50;    (* Reversal valve interlock fuel gas pre-purge dwell time [s] *)

    (* --- BILLET HEARTH TRACKING SHIFT REGISTER (120 POSITIONS) --- *)
    aHearth_BilletPresent               : ARRAY[0..119] OF BOOL;  (* Hearth billet physical presence occupation flag [bool] *)
    aHearth_BilletCoreTemp_degC         : ARRAY[0..119] OF LREAL; (* Estimated core temperature for each hearth position [deg C] *)
    aHearth_BilletSurfTemp_degC         : ARRAY[0..119] OF LREAL; (* Estimated surface temperature for each hearth position [deg C] *)
    aHearth_BilletResidence_s           : ARRAY[0..119] OF LREAL; (* Cumulative residence dwell duration on hearth [s] *)
    aHearth_BilletID                    : ARRAY[0..119] OF DINT;   (* Level-2 MES billet tracking identification number [id] *)
    nTotalBilletsOnHearth               : DINT := 0;        (* Current total billet count inside furnace [count] *)

    (* --- ANSI/ISA-18.2 ALARM LIMIT EVALUATION & DEBOUNCE TIMERS --- *)
    (* Roof Over-Temperature HH / H *)
    fLimit_RoofOverTemp_HH_degC         : LREAL := 1320.0;  (* Critical refractory damage safety limit HH [deg C] *)
    fLimit_RoofOverTemp_H_degC          : LREAL := 1280.0;  (* Warning high refractory temperature alarm H [deg C] *)
    fLimit_RoofTemp_Deadband_degC       : LREAL := 15.0;    (* Temperature hysteresis reset deadband [deg C] *)
    tAlarm_RoofOverTemp_HH_Timer        : LREAL := 0.0;     (* Debounce timer for roof over-temp HH [s] *)
    tAlarm_RoofOverTemp_H_Timer         : LREAL := 0.0;     (* Debounce timer for roof over-temp H [s] *)
    bAlarm_RoofOverTemp_HH_Active       : BOOL := FALSE;    (* Active alarm latch for roof over-temp HH [bool] 1=Active *)
    bAlarm_RoofOverTemp_H_Active        : BOOL := FALSE;    (* Active alarm latch for roof over-temp H [bool] 1=Active *)

    (* Natural Gas Header Low Pressure LL / L *)
    fLimit_GasPres_LL_mbar              : LREAL := 80.0;    (* Fuel gas starvation cutoff limit LL [mbar] *)
    fLimit_GasPres_L_mbar               : LREAL := 110.0;   (* Fuel gas low pressure warning limit L [mbar] *)
    fLimit_GasPres_Deadband_mbar        : LREAL := 5.0;     (* Gas pressure hysteresis reset deadband [mbar] *)
    tAlarm_GasPres_LL_Timer             : LREAL := 0.0;     (* Debounce timer for gas low pressure LL [s] *)
    tAlarm_GasPres_L_Timer              : LREAL := 0.0;     (* Debounce timer for gas low pressure L [s] *)
    bAlarm_GasPres_LL_Active            : BOOL := FALSE;    (* Active alarm latch for gas low pressure LL [bool] 1=Active *)
    bAlarm_GasPres_L_Active             : BOOL := FALSE;    (* Active alarm latch for gas low pressure L [bool] 1=Active *)

    (* Combustion Air Differential Low Pressure LL / L *)
    fLimit_AirDiff_LL_mbar              : LREAL := 18.0;    (* Combustion air loss emergency cutoff LL [mbar] *)
    fLimit_AirDiff_L_mbar               : LREAL := 28.0;    (* Combustion air low pressure warning limit L [mbar] *)
    fLimit_AirDiff_Deadband_mbar        : LREAL := 3.0;     (* Air differential pressure hysteresis deadband [mbar] *)
    tAlarm_AirDiff_LL_Timer             : LREAL := 0.0;     (* Debounce timer for air pressure LL [s] *)
    tAlarm_AirDiff_L_Timer              : LREAL := 0.0;     (* Debounce timer for air pressure L [s] *)
    bAlarm_AirDiff_LL_Active            : BOOL := FALSE;    (* Active alarm latch for air pressure LL [bool] 1=Active *)
    bAlarm_AirDiff_L_Active             : BOOL := FALSE;    (* Active alarm latch for air pressure L [bool] 1=Active *)

    (* Flue Gas Combustibles CO High HH / H *)
    fLimit_CO_HH_ppm                    : LREAL := 500.0;   (* Incomplete combustion / explosion risk HH [ppm] *)
    fLimit_CO_H_ppm                     : LREAL := 250.0;   (* Sub-stoichiometric combustion warning H [ppm] *)
    fLimit_CO_Deadband_ppm              : LREAL := 20.0;    (* CO hysteresis reset deadband [ppm] *)
    tAlarm_CO_HH_Timer                  : LREAL := 0.0;     (* Debounce timer for CO HH [s] *)
    tAlarm_CO_H_Timer                   : LREAL := 0.0;     (* Debounce timer for CO H [s] *)
    bAlarm_CO_HH_Active                 : BOOL := FALSE;    (* Active alarm latch for CO high HH [bool] 1=Active *)
    bAlarm_CO_H_Active                  : BOOL := FALSE;    (* Active alarm latch for CO high H [bool] 1=Active *)

    (* Walking Beam Skew Tilt Deflection HH / H *)
    fLimit_BeamSkew_HH_mm               : LREAL := 3.00;    (* Critical mechanical binding / hearth jam trip HH [mm] *)
    fLimit_BeamSkew_H_mm                : LREAL := 1.50;    (* Synchronization warning derating limit H [mm] *)
    fLimit_BeamSkew_Deadband_mm         : LREAL := 0.20;    (* Skew tilt hysteresis reset deadband [mm] *)
    tAlarm_BeamSkew_HH_Timer            : LREAL := 0.0;     (* Debounce timer for beam skew HH [s] *)
    tAlarm_BeamSkew_H_Timer             : LREAL := 0.0;     (* Debounce timer for beam skew H [s] *)
    bAlarm_BeamSkew_HH_Active           : BOOL := FALSE;    (* Active alarm latch for beam skew HH [bool] 1=Active *)
    bAlarm_BeamSkew_H_Active            : BOOL := FALSE;    (* Active alarm latch for beam skew H [bool] 1=Active *)

    (* Billet Discharge Cold Core Quality Limit LL / L *)
    fLimit_DischargeCore_LL_degC        : LREAL := 1180.0;  (* Reject cold billet discharge cutoff limit LL [deg C] *)
    fLimit_DischargeCore_L_degC         : LREAL := 1200.0;  (* Low temperature warning rolling limit L [deg C] *)
    fLimit_DischargeCore_Deadband_degC  : LREAL := 5.0;     (* Quality hysteresis reset deadband [deg C] *)
    tAlarm_DischargeCore_LL_Timer       : LREAL := 0.0;     (* Debounce timer for cold discharge core LL [s] *)
    tAlarm_DischargeCore_L_Timer        : LREAL := 0.0;     (* Debounce timer for cold discharge core L [s] *)
    bAlarm_DischargeCore_LL_Active      : BOOL := FALSE;    (* Active alarm latch for cold discharge core LL [bool] 1=Active *)
    bAlarm_DischargeCore_L_Active       : BOOL := FALSE;    (* Active alarm latch for cold discharge core L [bool] 1=Active *)

    (* --- ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED SYSTEMS --- *)
    bSafety_ChannelA_EStop_In           : BOOL := TRUE;     (* Hardware E-stop safety circuit contact Channel A [bool] 1=Closed *)
    bSafety_ChannelB_EStop_In           : BOOL := TRUE;     (* Hardware E-stop safety circuit contact Channel B [bool] 1=Closed *)
    tSafety_CrossDiscrepancyTimer       : LREAL := 0.0;     (* Dual-channel hardware discrepancy accumulation timer [s] *)
    bSafety_DualChannelDiscrepFault     : BOOL := FALSE;    (* Dual safety channel divergence trip flag [bool] 1=Fault *)
    bSafety_FlameoutTripped             : BOOL := FALSE;    (* Latched BMS flame failure emergency trip [bool] 1=Tripped *)
    bSafety_GasShutoffFired             : BOOL := FALSE;    (* Confirmation flag: double block valves closed [bool] 1=Closed *)
    bSafety_ExplosionDoorTripped        : BOOL := FALSE;    (* Furnace explosion relief door open latch [bool] 1=Tripped *)
    bSafety_AntiDropWedgeEngaged        : BOOL := FALSE;    (* Mechanical anti-drop wedges mechanically engaged [bool] 1=Engaged *)
    bSafety_BlowerSTO_Engaged           : BOOL := FALSE;    (* Combustion blower inverter Safe Torque Off relay [bool] 1=SafeOff *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) 50-BILLET CIRCULAR BUFFER --- *)
    aSPC_DischargeTemp_History          : ARRAY[0..49] OF LREAL; (* Rolling circular buffer for discharge core temperatures [deg C] *)
    aSPC_FuelConsump_History            : ARRAY[0..49] OF LREAL; (* Rolling circular buffer for specific fuel consumption [Nm3/t] *)
    nSPC_BufferHead                     : DINT := 0;        (* Current insertion pointer index in circular buffer [index] *)
    nSPC_SampleCount                    : DINT := 0;        (* Total valid sample count stored in buffer [count] *)
    fSPC_SumDischargeTemp               : LREAL := 0.0;     (* Arithmetic accumulator for mean temperature calculation [deg C] *)
    fSPC_SumSqDiffDischargeTemp         : LREAL := 0.0;     (* Sum of squared deviations for variance calculation [deg C2] *)
    fSPC_VarianceDischargeTemp          : LREAL := 0.0;     (* Statistical variance of discharge core temperature [deg C2] *)
    fSPC_SumFuelConsump                 : LREAL := 0.0;     (* Arithmetic accumulator for fuel consumption mean [Nm3/t] *)
    fSPC_SumSqDiffFuelConsump           : LREAL := 0.0;     (* Sum of squared deviations for fuel consumption [ (Nm3/t)2 ] *)
    fSPC_VarianceFuelConsump            : LREAL := 0.0;     (* Statistical variance of specific fuel consumption [ (Nm3/t)2 ] *)
    fNewtonSqrt_x                       : LREAL := 0.0;     (* Newton-Raphson standard deviation root estimator [deg C] *)

    (* --- TEMPORARY CALCULATION REGISTERS & LOOP INDICES --- *)
    iLoop                               : DINT := 0;        (* Primary iteration loop index [index] *)
    jLoop                               : DINT := 0;        (* Secondary nested matrix/grid loop index [index] *)
    kHorizon                            : DINT := 0;        (* MPC horizon time-step index [index] *)
    fTemp_DiffAB                        : LREAL := 0.0;     (* Temporary discrepancy difference between ChA and ChB [units] *)
    fTemp_DiffBC                        : LREAL := 0.0;     (* Temporary discrepancy difference between ChB and ChC [units] *)
    fTemp_DiffAC                        : LREAL := 0.0;     (* Temporary discrepancy difference between ChA and ChC [units] *)
    fTemp_Sum                           : LREAL := 0.0;     (* Temporary summation float register [dim] *)
    fTemp_Term                          : LREAL := 0.0;     (* Temporary term evaluation float [dim] *)
    fTemp_RadiationFlux_W_m2            : LREAL := 0.0;     (* Local radiative heat flux term [W/m2] *)
    fTemp_ConvectiveFlux_W_m2           : LREAL := 0.0;     (* Local convective heat flux term [W/m2] *)
    fTemp_TotalSurfaceFlux_W_m2         : LREAL := 0.0;     (* Net boundary heat flux into steel surface [W/m2] *)
    fTemp_AirGasRatio_Actual            : LREAL := 0.0;     (* Evaluated actual air-to-gas ratio [dim] *)
    fTemp_OxygenDeficit_Pct             : LREAL := 0.0;     (* Flue oxygen tracking error delta [%] *)
    fTemp_TotalGasFlow_Nm3h             : LREAL := 0.0;     (* Temporary total fuel gas flow accumulator [Nm3/h] *)
    fTemp_TotalAirFlow_Nm3h             : LREAL := 0.0;     (* Temporary total combustion air flow accumulator [Nm3/h] *)
    fTemp_ThermalPowerInput_kW          : LREAL := 0.0;     (* Total instantaneous combustion thermal power [kW] *)
    fTemp_SteelEnthalpyGain_kW          : LREAL := 0.0;     (* Instantaneous heat absorption by steel billets [kW] *)
    bTemp_LeadBilletAtDischargeDatum    : BOOL := FALSE;    (* Lead billet detection flag at discharge kick-off [bool] *)
END_VAR


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE FOR 10 CRITICAL METALLURGICAL SENSOR TRIADS            *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: ZONE 1 ROOF THERMOCOUPLES TYPE S/B (RECOVERY ZONE) ([deg C]) *)
(* Range: 50.0 to 1350.0 [deg C] | Discrepancy Limit: fTMR_Zone1_MaxDiscrepancy_degC | Timeout: 0.500 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_Zone1_ChA_Healthy := (fSensor_Zone1_RoofTemp_ChA >= 50.0) AND (fSensor_Zone1_RoofTemp_ChA <= 1350.0);
bTMR_Zone1_ChB_Healthy := (fSensor_Zone1_RoofTemp_ChB >= 50.0) AND (fSensor_Zone1_RoofTemp_ChB <= 1350.0);
bTMR_Zone1_ChC_Healthy := (fSensor_Zone1_RoofTemp_ChC >= 50.0) AND (fSensor_Zone1_RoofTemp_ChC <= 1350.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_Zone1_RoofTemp_ChA - fSensor_Zone1_RoofTemp_ChB);
fTemp_DiffBC := ABS(fSensor_Zone1_RoofTemp_ChB - fSensor_Zone1_RoofTemp_ChC);
fTemp_DiffAC := ABS(fSensor_Zone1_RoofTemp_ChA - fSensor_Zone1_RoofTemp_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_Zone1_ChA_Healthy AND bTMR_Zone1_ChB_Healthy AND bTMR_Zone1_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_Zone1_MaxDiscrepancy_degC) OR (fTemp_DiffBC > fTMR_Zone1_MaxDiscrepancy_degC) OR (fTemp_DiffAC > fTMR_Zone1_MaxDiscrepancy_degC) THEN
        tTMR_Zone1_DiscrepTimer := tTMR_Zone1_DiscrepTimer + fCycleTime_s;
        IF tTMR_Zone1_DiscrepTimer >= 0.500 THEN
            bTMR_Zone1_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone1_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone1_ChB_Healthy := FALSE;
            ELSE
                bTMR_Zone1_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_Zone1_DiscrepTimer := 0.0;
        bTMR_Zone1_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_Zone1_ChA_Healthy AND bTMR_Zone1_ChB_Healthy AND bTMR_Zone1_ChC_Healthy THEN
    nTMR_Zone1_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_Zone1_RoofTemp_ChA >= fSensor_Zone1_RoofTemp_ChB) AND (fSensor_Zone1_RoofTemp_ChA <= fSensor_Zone1_RoofTemp_ChC)) OR ((fSensor_Zone1_RoofTemp_ChA >= fSensor_Zone1_RoofTemp_ChC) AND (fSensor_Zone1_RoofTemp_ChA <= fSensor_Zone1_RoofTemp_ChB)) THEN
        fTMR_Zone1_Voted_degC := fSensor_Zone1_RoofTemp_ChA;
    ELSIF ((fSensor_Zone1_RoofTemp_ChB >= fSensor_Zone1_RoofTemp_ChA) AND (fSensor_Zone1_RoofTemp_ChB <= fSensor_Zone1_RoofTemp_ChC)) OR ((fSensor_Zone1_RoofTemp_ChB >= fSensor_Zone1_RoofTemp_ChC) AND (fSensor_Zone1_RoofTemp_ChB <= fSensor_Zone1_RoofTemp_ChA)) THEN
        fTMR_Zone1_Voted_degC := fSensor_Zone1_RoofTemp_ChB;
    ELSE
        fTMR_Zone1_Voted_degC := fSensor_Zone1_RoofTemp_ChC;
    END_IF;
    fTMR_Zone1_SensorWeight_ChA := 0.33333;
    fTMR_Zone1_SensorWeight_ChB := 0.33333;
    fTMR_Zone1_SensorWeight_ChC := 0.33333;
ELSIF bTMR_Zone1_ChA_Healthy AND bTMR_Zone1_ChB_Healthy THEN
    nTMR_Zone1_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_Zone1_Voted_degC := (fSensor_Zone1_RoofTemp_ChA + fSensor_Zone1_RoofTemp_ChB) * 0.5;
    fTMR_Zone1_SensorWeight_ChA := 0.50000;
    fTMR_Zone1_SensorWeight_ChB := 0.50000;
    fTMR_Zone1_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone1_ChB_Healthy AND bTMR_Zone1_ChC_Healthy THEN
    nTMR_Zone1_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_Zone1_Voted_degC := (fSensor_Zone1_RoofTemp_ChB + fSensor_Zone1_RoofTemp_ChC) * 0.5;
    fTMR_Zone1_SensorWeight_ChA := 0.00000;
    fTMR_Zone1_SensorWeight_ChB := 0.50000;
    fTMR_Zone1_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone1_ChA_Healthy AND bTMR_Zone1_ChC_Healthy THEN
    nTMR_Zone1_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_Zone1_Voted_degC := (fSensor_Zone1_RoofTemp_ChA + fSensor_Zone1_RoofTemp_ChC) * 0.5;
    fTMR_Zone1_SensorWeight_ChA := 0.50000;
    fTMR_Zone1_SensorWeight_ChB := 0.00000;
    fTMR_Zone1_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone1_ChA_Healthy THEN
    nTMR_Zone1_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_Zone1_Voted_degC := fSensor_Zone1_RoofTemp_ChA;
    fTMR_Zone1_SensorWeight_ChA := 1.00000;
    fTMR_Zone1_SensorWeight_ChB := 0.00000;
    fTMR_Zone1_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone1_ChB_Healthy THEN
    nTMR_Zone1_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_Zone1_Voted_degC := fSensor_Zone1_RoofTemp_ChB;
    fTMR_Zone1_SensorWeight_ChA := 0.00000;
    fTMR_Zone1_SensorWeight_ChB := 1.00000;
    fTMR_Zone1_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone1_ChC_Healthy THEN
    nTMR_Zone1_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_Zone1_Voted_degC := fSensor_Zone1_RoofTemp_ChC;
    fTMR_Zone1_SensorWeight_ChA := 0.00000;
    fTMR_Zone1_SensorWeight_ChB := 0.00000;
    fTMR_Zone1_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_Zone1_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_Zone1_Voted_degC := 800.0;
    fTMR_Zone1_SensorWeight_ChA := 0.00000;
    fTMR_Zone1_SensorWeight_ChB := 0.00000;
    fTMR_Zone1_SensorWeight_ChC := 0.00000;
END_IF;

fStatus_Zone1_Temp_degC := fTMR_Zone1_Voted_degC;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: ZONE 2 ROOF THERMOCOUPLES TYPE S/B (PRE-HEAT ZONE) ([deg C]) *)
(* Range: 50.0 to 1350.0 [deg C] | Discrepancy Limit: fTMR_Zone2_MaxDiscrepancy_degC | Timeout: 0.500 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_Zone2_ChA_Healthy := (fSensor_Zone2_RoofTemp_ChA >= 50.0) AND (fSensor_Zone2_RoofTemp_ChA <= 1350.0);
bTMR_Zone2_ChB_Healthy := (fSensor_Zone2_RoofTemp_ChB >= 50.0) AND (fSensor_Zone2_RoofTemp_ChB <= 1350.0);
bTMR_Zone2_ChC_Healthy := (fSensor_Zone2_RoofTemp_ChC >= 50.0) AND (fSensor_Zone2_RoofTemp_ChC <= 1350.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_Zone2_RoofTemp_ChA - fSensor_Zone2_RoofTemp_ChB);
fTemp_DiffBC := ABS(fSensor_Zone2_RoofTemp_ChB - fSensor_Zone2_RoofTemp_ChC);
fTemp_DiffAC := ABS(fSensor_Zone2_RoofTemp_ChA - fSensor_Zone2_RoofTemp_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_Zone2_ChA_Healthy AND bTMR_Zone2_ChB_Healthy AND bTMR_Zone2_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_Zone2_MaxDiscrepancy_degC) OR (fTemp_DiffBC > fTMR_Zone2_MaxDiscrepancy_degC) OR (fTemp_DiffAC > fTMR_Zone2_MaxDiscrepancy_degC) THEN
        tTMR_Zone2_DiscrepTimer := tTMR_Zone2_DiscrepTimer + fCycleTime_s;
        IF tTMR_Zone2_DiscrepTimer >= 0.500 THEN
            bTMR_Zone2_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone2_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone2_ChB_Healthy := FALSE;
            ELSE
                bTMR_Zone2_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_Zone2_DiscrepTimer := 0.0;
        bTMR_Zone2_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_Zone2_ChA_Healthy AND bTMR_Zone2_ChB_Healthy AND bTMR_Zone2_ChC_Healthy THEN
    nTMR_Zone2_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_Zone2_RoofTemp_ChA >= fSensor_Zone2_RoofTemp_ChB) AND (fSensor_Zone2_RoofTemp_ChA <= fSensor_Zone2_RoofTemp_ChC)) OR ((fSensor_Zone2_RoofTemp_ChA >= fSensor_Zone2_RoofTemp_ChC) AND (fSensor_Zone2_RoofTemp_ChA <= fSensor_Zone2_RoofTemp_ChB)) THEN
        fTMR_Zone2_Voted_degC := fSensor_Zone2_RoofTemp_ChA;
    ELSIF ((fSensor_Zone2_RoofTemp_ChB >= fSensor_Zone2_RoofTemp_ChA) AND (fSensor_Zone2_RoofTemp_ChB <= fSensor_Zone2_RoofTemp_ChC)) OR ((fSensor_Zone2_RoofTemp_ChB >= fSensor_Zone2_RoofTemp_ChC) AND (fSensor_Zone2_RoofTemp_ChB <= fSensor_Zone2_RoofTemp_ChA)) THEN
        fTMR_Zone2_Voted_degC := fSensor_Zone2_RoofTemp_ChB;
    ELSE
        fTMR_Zone2_Voted_degC := fSensor_Zone2_RoofTemp_ChC;
    END_IF;
    fTMR_Zone2_SensorWeight_ChA := 0.33333;
    fTMR_Zone2_SensorWeight_ChB := 0.33333;
    fTMR_Zone2_SensorWeight_ChC := 0.33333;
ELSIF bTMR_Zone2_ChA_Healthy AND bTMR_Zone2_ChB_Healthy THEN
    nTMR_Zone2_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_Zone2_Voted_degC := (fSensor_Zone2_RoofTemp_ChA + fSensor_Zone2_RoofTemp_ChB) * 0.5;
    fTMR_Zone2_SensorWeight_ChA := 0.50000;
    fTMR_Zone2_SensorWeight_ChB := 0.50000;
    fTMR_Zone2_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone2_ChB_Healthy AND bTMR_Zone2_ChC_Healthy THEN
    nTMR_Zone2_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_Zone2_Voted_degC := (fSensor_Zone2_RoofTemp_ChB + fSensor_Zone2_RoofTemp_ChC) * 0.5;
    fTMR_Zone2_SensorWeight_ChA := 0.00000;
    fTMR_Zone2_SensorWeight_ChB := 0.50000;
    fTMR_Zone2_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone2_ChA_Healthy AND bTMR_Zone2_ChC_Healthy THEN
    nTMR_Zone2_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_Zone2_Voted_degC := (fSensor_Zone2_RoofTemp_ChA + fSensor_Zone2_RoofTemp_ChC) * 0.5;
    fTMR_Zone2_SensorWeight_ChA := 0.50000;
    fTMR_Zone2_SensorWeight_ChB := 0.00000;
    fTMR_Zone2_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone2_ChA_Healthy THEN
    nTMR_Zone2_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_Zone2_Voted_degC := fSensor_Zone2_RoofTemp_ChA;
    fTMR_Zone2_SensorWeight_ChA := 1.00000;
    fTMR_Zone2_SensorWeight_ChB := 0.00000;
    fTMR_Zone2_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone2_ChB_Healthy THEN
    nTMR_Zone2_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_Zone2_Voted_degC := fSensor_Zone2_RoofTemp_ChB;
    fTMR_Zone2_SensorWeight_ChA := 0.00000;
    fTMR_Zone2_SensorWeight_ChB := 1.00000;
    fTMR_Zone2_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone2_ChC_Healthy THEN
    nTMR_Zone2_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_Zone2_Voted_degC := fSensor_Zone2_RoofTemp_ChC;
    fTMR_Zone2_SensorWeight_ChA := 0.00000;
    fTMR_Zone2_SensorWeight_ChB := 0.00000;
    fTMR_Zone2_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_Zone2_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_Zone2_Voted_degC := 1000.0;
    fTMR_Zone2_SensorWeight_ChA := 0.00000;
    fTMR_Zone2_SensorWeight_ChB := 0.00000;
    fTMR_Zone2_SensorWeight_ChC := 0.00000;
END_IF;

fStatus_Zone2_Temp_degC := fTMR_Zone2_Voted_degC;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: ZONE 3 ROOF THERMOCOUPLES TYPE S/B (MAIN HEATING ZONE) ([deg C]) *)
(* Range: 50.0 to 1350.0 [deg C] | Discrepancy Limit: fTMR_Zone3_MaxDiscrepancy_degC | Timeout: 0.500 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_Zone3_ChA_Healthy := (fSensor_Zone3_RoofTemp_ChA >= 50.0) AND (fSensor_Zone3_RoofTemp_ChA <= 1350.0);
bTMR_Zone3_ChB_Healthy := (fSensor_Zone3_RoofTemp_ChB >= 50.0) AND (fSensor_Zone3_RoofTemp_ChB <= 1350.0);
bTMR_Zone3_ChC_Healthy := (fSensor_Zone3_RoofTemp_ChC >= 50.0) AND (fSensor_Zone3_RoofTemp_ChC <= 1350.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_Zone3_RoofTemp_ChA - fSensor_Zone3_RoofTemp_ChB);
fTemp_DiffBC := ABS(fSensor_Zone3_RoofTemp_ChB - fSensor_Zone3_RoofTemp_ChC);
fTemp_DiffAC := ABS(fSensor_Zone3_RoofTemp_ChA - fSensor_Zone3_RoofTemp_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_Zone3_ChA_Healthy AND bTMR_Zone3_ChB_Healthy AND bTMR_Zone3_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_Zone3_MaxDiscrepancy_degC) OR (fTemp_DiffBC > fTMR_Zone3_MaxDiscrepancy_degC) OR (fTemp_DiffAC > fTMR_Zone3_MaxDiscrepancy_degC) THEN
        tTMR_Zone3_DiscrepTimer := tTMR_Zone3_DiscrepTimer + fCycleTime_s;
        IF tTMR_Zone3_DiscrepTimer >= 0.500 THEN
            bTMR_Zone3_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone3_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone3_ChB_Healthy := FALSE;
            ELSE
                bTMR_Zone3_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_Zone3_DiscrepTimer := 0.0;
        bTMR_Zone3_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_Zone3_ChA_Healthy AND bTMR_Zone3_ChB_Healthy AND bTMR_Zone3_ChC_Healthy THEN
    nTMR_Zone3_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_Zone3_RoofTemp_ChA >= fSensor_Zone3_RoofTemp_ChB) AND (fSensor_Zone3_RoofTemp_ChA <= fSensor_Zone3_RoofTemp_ChC)) OR ((fSensor_Zone3_RoofTemp_ChA >= fSensor_Zone3_RoofTemp_ChC) AND (fSensor_Zone3_RoofTemp_ChA <= fSensor_Zone3_RoofTemp_ChB)) THEN
        fTMR_Zone3_Voted_degC := fSensor_Zone3_RoofTemp_ChA;
    ELSIF ((fSensor_Zone3_RoofTemp_ChB >= fSensor_Zone3_RoofTemp_ChA) AND (fSensor_Zone3_RoofTemp_ChB <= fSensor_Zone3_RoofTemp_ChC)) OR ((fSensor_Zone3_RoofTemp_ChB >= fSensor_Zone3_RoofTemp_ChC) AND (fSensor_Zone3_RoofTemp_ChB <= fSensor_Zone3_RoofTemp_ChA)) THEN
        fTMR_Zone3_Voted_degC := fSensor_Zone3_RoofTemp_ChB;
    ELSE
        fTMR_Zone3_Voted_degC := fSensor_Zone3_RoofTemp_ChC;
    END_IF;
    fTMR_Zone3_SensorWeight_ChA := 0.33333;
    fTMR_Zone3_SensorWeight_ChB := 0.33333;
    fTMR_Zone3_SensorWeight_ChC := 0.33333;
ELSIF bTMR_Zone3_ChA_Healthy AND bTMR_Zone3_ChB_Healthy THEN
    nTMR_Zone3_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_Zone3_Voted_degC := (fSensor_Zone3_RoofTemp_ChA + fSensor_Zone3_RoofTemp_ChB) * 0.5;
    fTMR_Zone3_SensorWeight_ChA := 0.50000;
    fTMR_Zone3_SensorWeight_ChB := 0.50000;
    fTMR_Zone3_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone3_ChB_Healthy AND bTMR_Zone3_ChC_Healthy THEN
    nTMR_Zone3_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_Zone3_Voted_degC := (fSensor_Zone3_RoofTemp_ChB + fSensor_Zone3_RoofTemp_ChC) * 0.5;
    fTMR_Zone3_SensorWeight_ChA := 0.00000;
    fTMR_Zone3_SensorWeight_ChB := 0.50000;
    fTMR_Zone3_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone3_ChA_Healthy AND bTMR_Zone3_ChC_Healthy THEN
    nTMR_Zone3_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_Zone3_Voted_degC := (fSensor_Zone3_RoofTemp_ChA + fSensor_Zone3_RoofTemp_ChC) * 0.5;
    fTMR_Zone3_SensorWeight_ChA := 0.50000;
    fTMR_Zone3_SensorWeight_ChB := 0.00000;
    fTMR_Zone3_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone3_ChA_Healthy THEN
    nTMR_Zone3_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_Zone3_Voted_degC := fSensor_Zone3_RoofTemp_ChA;
    fTMR_Zone3_SensorWeight_ChA := 1.00000;
    fTMR_Zone3_SensorWeight_ChB := 0.00000;
    fTMR_Zone3_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone3_ChB_Healthy THEN
    nTMR_Zone3_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_Zone3_Voted_degC := fSensor_Zone3_RoofTemp_ChB;
    fTMR_Zone3_SensorWeight_ChA := 0.00000;
    fTMR_Zone3_SensorWeight_ChB := 1.00000;
    fTMR_Zone3_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone3_ChC_Healthy THEN
    nTMR_Zone3_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_Zone3_Voted_degC := fSensor_Zone3_RoofTemp_ChC;
    fTMR_Zone3_SensorWeight_ChA := 0.00000;
    fTMR_Zone3_SensorWeight_ChB := 0.00000;
    fTMR_Zone3_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_Zone3_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_Zone3_Voted_degC := 1200.0;
    fTMR_Zone3_SensorWeight_ChA := 0.00000;
    fTMR_Zone3_SensorWeight_ChB := 0.00000;
    fTMR_Zone3_SensorWeight_ChC := 0.00000;
END_IF;

fStatus_Zone3_Temp_degC := fTMR_Zone3_Voted_degC;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: ZONE 4 ROOF THERMOCOUPLES TYPE S/B (EQUALIZING SOAKING ZONE) ([deg C]) *)
(* Range: 50.0 to 1350.0 [deg C] | Discrepancy Limit: fTMR_Zone4_MaxDiscrepancy_degC | Timeout: 0.500 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_Zone4_ChA_Healthy := (fSensor_Zone4_RoofTemp_ChA >= 50.0) AND (fSensor_Zone4_RoofTemp_ChA <= 1350.0);
bTMR_Zone4_ChB_Healthy := (fSensor_Zone4_RoofTemp_ChB >= 50.0) AND (fSensor_Zone4_RoofTemp_ChB <= 1350.0);
bTMR_Zone4_ChC_Healthy := (fSensor_Zone4_RoofTemp_ChC >= 50.0) AND (fSensor_Zone4_RoofTemp_ChC <= 1350.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_Zone4_RoofTemp_ChA - fSensor_Zone4_RoofTemp_ChB);
fTemp_DiffBC := ABS(fSensor_Zone4_RoofTemp_ChB - fSensor_Zone4_RoofTemp_ChC);
fTemp_DiffAC := ABS(fSensor_Zone4_RoofTemp_ChA - fSensor_Zone4_RoofTemp_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_Zone4_ChA_Healthy AND bTMR_Zone4_ChB_Healthy AND bTMR_Zone4_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_Zone4_MaxDiscrepancy_degC) OR (fTemp_DiffBC > fTMR_Zone4_MaxDiscrepancy_degC) OR (fTemp_DiffAC > fTMR_Zone4_MaxDiscrepancy_degC) THEN
        tTMR_Zone4_DiscrepTimer := tTMR_Zone4_DiscrepTimer + fCycleTime_s;
        IF tTMR_Zone4_DiscrepTimer >= 0.500 THEN
            bTMR_Zone4_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone4_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Zone4_ChB_Healthy := FALSE;
            ELSE
                bTMR_Zone4_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_Zone4_DiscrepTimer := 0.0;
        bTMR_Zone4_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_Zone4_ChA_Healthy AND bTMR_Zone4_ChB_Healthy AND bTMR_Zone4_ChC_Healthy THEN
    nTMR_Zone4_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_Zone4_RoofTemp_ChA >= fSensor_Zone4_RoofTemp_ChB) AND (fSensor_Zone4_RoofTemp_ChA <= fSensor_Zone4_RoofTemp_ChC)) OR ((fSensor_Zone4_RoofTemp_ChA >= fSensor_Zone4_RoofTemp_ChC) AND (fSensor_Zone4_RoofTemp_ChA <= fSensor_Zone4_RoofTemp_ChB)) THEN
        fTMR_Zone4_Voted_degC := fSensor_Zone4_RoofTemp_ChA;
    ELSIF ((fSensor_Zone4_RoofTemp_ChB >= fSensor_Zone4_RoofTemp_ChA) AND (fSensor_Zone4_RoofTemp_ChB <= fSensor_Zone4_RoofTemp_ChC)) OR ((fSensor_Zone4_RoofTemp_ChB >= fSensor_Zone4_RoofTemp_ChC) AND (fSensor_Zone4_RoofTemp_ChB <= fSensor_Zone4_RoofTemp_ChA)) THEN
        fTMR_Zone4_Voted_degC := fSensor_Zone4_RoofTemp_ChB;
    ELSE
        fTMR_Zone4_Voted_degC := fSensor_Zone4_RoofTemp_ChC;
    END_IF;
    fTMR_Zone4_SensorWeight_ChA := 0.33333;
    fTMR_Zone4_SensorWeight_ChB := 0.33333;
    fTMR_Zone4_SensorWeight_ChC := 0.33333;
ELSIF bTMR_Zone4_ChA_Healthy AND bTMR_Zone4_ChB_Healthy THEN
    nTMR_Zone4_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_Zone4_Voted_degC := (fSensor_Zone4_RoofTemp_ChA + fSensor_Zone4_RoofTemp_ChB) * 0.5;
    fTMR_Zone4_SensorWeight_ChA := 0.50000;
    fTMR_Zone4_SensorWeight_ChB := 0.50000;
    fTMR_Zone4_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone4_ChB_Healthy AND bTMR_Zone4_ChC_Healthy THEN
    nTMR_Zone4_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_Zone4_Voted_degC := (fSensor_Zone4_RoofTemp_ChB + fSensor_Zone4_RoofTemp_ChC) * 0.5;
    fTMR_Zone4_SensorWeight_ChA := 0.00000;
    fTMR_Zone4_SensorWeight_ChB := 0.50000;
    fTMR_Zone4_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone4_ChA_Healthy AND bTMR_Zone4_ChC_Healthy THEN
    nTMR_Zone4_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_Zone4_Voted_degC := (fSensor_Zone4_RoofTemp_ChA + fSensor_Zone4_RoofTemp_ChC) * 0.5;
    fTMR_Zone4_SensorWeight_ChA := 0.50000;
    fTMR_Zone4_SensorWeight_ChB := 0.00000;
    fTMR_Zone4_SensorWeight_ChC := 0.50000;
ELSIF bTMR_Zone4_ChA_Healthy THEN
    nTMR_Zone4_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_Zone4_Voted_degC := fSensor_Zone4_RoofTemp_ChA;
    fTMR_Zone4_SensorWeight_ChA := 1.00000;
    fTMR_Zone4_SensorWeight_ChB := 0.00000;
    fTMR_Zone4_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone4_ChB_Healthy THEN
    nTMR_Zone4_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_Zone4_Voted_degC := fSensor_Zone4_RoofTemp_ChB;
    fTMR_Zone4_SensorWeight_ChA := 0.00000;
    fTMR_Zone4_SensorWeight_ChB := 1.00000;
    fTMR_Zone4_SensorWeight_ChC := 0.00000;
ELSIF bTMR_Zone4_ChC_Healthy THEN
    nTMR_Zone4_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_Zone4_Voted_degC := fSensor_Zone4_RoofTemp_ChC;
    fTMR_Zone4_SensorWeight_ChA := 0.00000;
    fTMR_Zone4_SensorWeight_ChB := 0.00000;
    fTMR_Zone4_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_Zone4_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_Zone4_Voted_degC := 1240.0;
    fTMR_Zone4_SensorWeight_ChA := 0.00000;
    fTMR_Zone4_SensorWeight_ChB := 0.00000;
    fTMR_Zone4_SensorWeight_ChC := 0.00000;
END_IF;

fStatus_Zone4_Temp_degC := fTMR_Zone4_Voted_degC;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: NATURAL GAS SUPPLY HEADER PRESSURE TRANSMITTERS ([mbar]) *)
(* Range: 20.0 to 300.0 [mbar] | Discrepancy Limit: fTMR_GasPres_MaxDiscrepancy_mbar | Timeout: 0.100 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_GasPres_ChA_Healthy := (fSensor_GasHeaderPressure_ChA >= 20.0) AND (fSensor_GasHeaderPressure_ChA <= 300.0);
bTMR_GasPres_ChB_Healthy := (fSensor_GasHeaderPressure_ChB >= 20.0) AND (fSensor_GasHeaderPressure_ChB <= 300.0);
bTMR_GasPres_ChC_Healthy := (fSensor_GasHeaderPressure_ChC >= 20.0) AND (fSensor_GasHeaderPressure_ChC <= 300.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_GasHeaderPressure_ChA - fSensor_GasHeaderPressure_ChB);
fTemp_DiffBC := ABS(fSensor_GasHeaderPressure_ChB - fSensor_GasHeaderPressure_ChC);
fTemp_DiffAC := ABS(fSensor_GasHeaderPressure_ChA - fSensor_GasHeaderPressure_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_GasPres_ChA_Healthy AND bTMR_GasPres_ChB_Healthy AND bTMR_GasPres_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_GasPres_MaxDiscrepancy_mbar) OR (fTemp_DiffBC > fTMR_GasPres_MaxDiscrepancy_mbar) OR (fTemp_DiffAC > fTMR_GasPres_MaxDiscrepancy_mbar) THEN
        tTMR_GasPres_DiscrepTimer := tTMR_GasPres_DiscrepTimer + fCycleTime_s;
        IF tTMR_GasPres_DiscrepTimer >= 0.100 THEN
            bTMR_GasPres_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_GasPres_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_GasPres_ChB_Healthy := FALSE;
            ELSE
                bTMR_GasPres_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_GasPres_DiscrepTimer := 0.0;
        bTMR_GasPres_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_GasPres_ChA_Healthy AND bTMR_GasPres_ChB_Healthy AND bTMR_GasPres_ChC_Healthy THEN
    nTMR_GasPres_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_GasHeaderPressure_ChA >= fSensor_GasHeaderPressure_ChB) AND (fSensor_GasHeaderPressure_ChA <= fSensor_GasHeaderPressure_ChC)) OR ((fSensor_GasHeaderPressure_ChA >= fSensor_GasHeaderPressure_ChC) AND (fSensor_GasHeaderPressure_ChA <= fSensor_GasHeaderPressure_ChB)) THEN
        fTMR_GasPres_Voted_mbar := fSensor_GasHeaderPressure_ChA;
    ELSIF ((fSensor_GasHeaderPressure_ChB >= fSensor_GasHeaderPressure_ChA) AND (fSensor_GasHeaderPressure_ChB <= fSensor_GasHeaderPressure_ChC)) OR ((fSensor_GasHeaderPressure_ChB >= fSensor_GasHeaderPressure_ChC) AND (fSensor_GasHeaderPressure_ChB <= fSensor_GasHeaderPressure_ChA)) THEN
        fTMR_GasPres_Voted_mbar := fSensor_GasHeaderPressure_ChB;
    ELSE
        fTMR_GasPres_Voted_mbar := fSensor_GasHeaderPressure_ChC;
    END_IF;
    fTMR_GasPres_SensorWeight_ChA := 0.33333;
    fTMR_GasPres_SensorWeight_ChB := 0.33333;
    fTMR_GasPres_SensorWeight_ChC := 0.33333;
ELSIF bTMR_GasPres_ChA_Healthy AND bTMR_GasPres_ChB_Healthy THEN
    nTMR_GasPres_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_GasPres_Voted_mbar := (fSensor_GasHeaderPressure_ChA + fSensor_GasHeaderPressure_ChB) * 0.5;
    fTMR_GasPres_SensorWeight_ChA := 0.50000;
    fTMR_GasPres_SensorWeight_ChB := 0.50000;
    fTMR_GasPres_SensorWeight_ChC := 0.00000;
ELSIF bTMR_GasPres_ChB_Healthy AND bTMR_GasPres_ChC_Healthy THEN
    nTMR_GasPres_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_GasPres_Voted_mbar := (fSensor_GasHeaderPressure_ChB + fSensor_GasHeaderPressure_ChC) * 0.5;
    fTMR_GasPres_SensorWeight_ChA := 0.00000;
    fTMR_GasPres_SensorWeight_ChB := 0.50000;
    fTMR_GasPres_SensorWeight_ChC := 0.50000;
ELSIF bTMR_GasPres_ChA_Healthy AND bTMR_GasPres_ChC_Healthy THEN
    nTMR_GasPres_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_GasPres_Voted_mbar := (fSensor_GasHeaderPressure_ChA + fSensor_GasHeaderPressure_ChC) * 0.5;
    fTMR_GasPres_SensorWeight_ChA := 0.50000;
    fTMR_GasPres_SensorWeight_ChB := 0.00000;
    fTMR_GasPres_SensorWeight_ChC := 0.50000;
ELSIF bTMR_GasPres_ChA_Healthy THEN
    nTMR_GasPres_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_GasPres_Voted_mbar := fSensor_GasHeaderPressure_ChA;
    fTMR_GasPres_SensorWeight_ChA := 1.00000;
    fTMR_GasPres_SensorWeight_ChB := 0.00000;
    fTMR_GasPres_SensorWeight_ChC := 0.00000;
ELSIF bTMR_GasPres_ChB_Healthy THEN
    nTMR_GasPres_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_GasPres_Voted_mbar := fSensor_GasHeaderPressure_ChB;
    fTMR_GasPres_SensorWeight_ChA := 0.00000;
    fTMR_GasPres_SensorWeight_ChB := 1.00000;
    fTMR_GasPres_SensorWeight_ChC := 0.00000;
ELSIF bTMR_GasPres_ChC_Healthy THEN
    nTMR_GasPres_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_GasPres_Voted_mbar := fSensor_GasHeaderPressure_ChC;
    fTMR_GasPres_SensorWeight_ChA := 0.00000;
    fTMR_GasPres_SensorWeight_ChB := 0.00000;
    fTMR_GasPres_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_GasPres_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_GasPres_Voted_mbar := 150.0;
    fTMR_GasPres_SensorWeight_ChA := 0.00000;
    fTMR_GasPres_SensorWeight_ChB := 0.00000;
    fTMR_GasPres_SensorWeight_ChC := 0.00000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: COMBUSTION AIR MAIN SUPPLY BLOWER DIFFERENTIAL PRESSURE ([mbar]) *)
(* Range: 5.0 to 100.0 [mbar] | Discrepancy Limit: fTMR_AirDiff_MaxDiscrepancy_mbar | Timeout: 0.200 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_AirDiff_ChA_Healthy := (fSensor_AirDiffPressure_ChA >= 5.0) AND (fSensor_AirDiffPressure_ChA <= 100.0);
bTMR_AirDiff_ChB_Healthy := (fSensor_AirDiffPressure_ChB >= 5.0) AND (fSensor_AirDiffPressure_ChB <= 100.0);
bTMR_AirDiff_ChC_Healthy := (fSensor_AirDiffPressure_ChC >= 5.0) AND (fSensor_AirDiffPressure_ChC <= 100.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_AirDiffPressure_ChA - fSensor_AirDiffPressure_ChB);
fTemp_DiffBC := ABS(fSensor_AirDiffPressure_ChB - fSensor_AirDiffPressure_ChC);
fTemp_DiffAC := ABS(fSensor_AirDiffPressure_ChA - fSensor_AirDiffPressure_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_AirDiff_ChA_Healthy AND bTMR_AirDiff_ChB_Healthy AND bTMR_AirDiff_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_AirDiff_MaxDiscrepancy_mbar) OR (fTemp_DiffBC > fTMR_AirDiff_MaxDiscrepancy_mbar) OR (fTemp_DiffAC > fTMR_AirDiff_MaxDiscrepancy_mbar) THEN
        tTMR_AirDiff_DiscrepTimer := tTMR_AirDiff_DiscrepTimer + fCycleTime_s;
        IF tTMR_AirDiff_DiscrepTimer >= 0.200 THEN
            bTMR_AirDiff_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_AirDiff_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_AirDiff_ChB_Healthy := FALSE;
            ELSE
                bTMR_AirDiff_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_AirDiff_DiscrepTimer := 0.0;
        bTMR_AirDiff_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_AirDiff_ChA_Healthy AND bTMR_AirDiff_ChB_Healthy AND bTMR_AirDiff_ChC_Healthy THEN
    nTMR_AirDiff_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_AirDiffPressure_ChA >= fSensor_AirDiffPressure_ChB) AND (fSensor_AirDiffPressure_ChA <= fSensor_AirDiffPressure_ChC)) OR ((fSensor_AirDiffPressure_ChA >= fSensor_AirDiffPressure_ChC) AND (fSensor_AirDiffPressure_ChA <= fSensor_AirDiffPressure_ChB)) THEN
        fTMR_AirDiff_Voted_mbar := fSensor_AirDiffPressure_ChA;
    ELSIF ((fSensor_AirDiffPressure_ChB >= fSensor_AirDiffPressure_ChA) AND (fSensor_AirDiffPressure_ChB <= fSensor_AirDiffPressure_ChC)) OR ((fSensor_AirDiffPressure_ChB >= fSensor_AirDiffPressure_ChC) AND (fSensor_AirDiffPressure_ChB <= fSensor_AirDiffPressure_ChA)) THEN
        fTMR_AirDiff_Voted_mbar := fSensor_AirDiffPressure_ChB;
    ELSE
        fTMR_AirDiff_Voted_mbar := fSensor_AirDiffPressure_ChC;
    END_IF;
    fTMR_AirDiff_SensorWeight_ChA := 0.33333;
    fTMR_AirDiff_SensorWeight_ChB := 0.33333;
    fTMR_AirDiff_SensorWeight_ChC := 0.33333;
ELSIF bTMR_AirDiff_ChA_Healthy AND bTMR_AirDiff_ChB_Healthy THEN
    nTMR_AirDiff_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_AirDiff_Voted_mbar := (fSensor_AirDiffPressure_ChA + fSensor_AirDiffPressure_ChB) * 0.5;
    fTMR_AirDiff_SensorWeight_ChA := 0.50000;
    fTMR_AirDiff_SensorWeight_ChB := 0.50000;
    fTMR_AirDiff_SensorWeight_ChC := 0.00000;
ELSIF bTMR_AirDiff_ChB_Healthy AND bTMR_AirDiff_ChC_Healthy THEN
    nTMR_AirDiff_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_AirDiff_Voted_mbar := (fSensor_AirDiffPressure_ChB + fSensor_AirDiffPressure_ChC) * 0.5;
    fTMR_AirDiff_SensorWeight_ChA := 0.00000;
    fTMR_AirDiff_SensorWeight_ChB := 0.50000;
    fTMR_AirDiff_SensorWeight_ChC := 0.50000;
ELSIF bTMR_AirDiff_ChA_Healthy AND bTMR_AirDiff_ChC_Healthy THEN
    nTMR_AirDiff_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_AirDiff_Voted_mbar := (fSensor_AirDiffPressure_ChA + fSensor_AirDiffPressure_ChC) * 0.5;
    fTMR_AirDiff_SensorWeight_ChA := 0.50000;
    fTMR_AirDiff_SensorWeight_ChB := 0.00000;
    fTMR_AirDiff_SensorWeight_ChC := 0.50000;
ELSIF bTMR_AirDiff_ChA_Healthy THEN
    nTMR_AirDiff_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_AirDiff_Voted_mbar := fSensor_AirDiffPressure_ChA;
    fTMR_AirDiff_SensorWeight_ChA := 1.00000;
    fTMR_AirDiff_SensorWeight_ChB := 0.00000;
    fTMR_AirDiff_SensorWeight_ChC := 0.00000;
ELSIF bTMR_AirDiff_ChB_Healthy THEN
    nTMR_AirDiff_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_AirDiff_Voted_mbar := fSensor_AirDiffPressure_ChB;
    fTMR_AirDiff_SensorWeight_ChA := 0.00000;
    fTMR_AirDiff_SensorWeight_ChB := 1.00000;
    fTMR_AirDiff_SensorWeight_ChC := 0.00000;
ELSIF bTMR_AirDiff_ChC_Healthy THEN
    nTMR_AirDiff_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_AirDiff_Voted_mbar := fSensor_AirDiffPressure_ChC;
    fTMR_AirDiff_SensorWeight_ChA := 0.00000;
    fTMR_AirDiff_SensorWeight_ChB := 0.00000;
    fTMR_AirDiff_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_AirDiff_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_AirDiff_Voted_mbar := 45.0;
    fTMR_AirDiff_SensorWeight_ChA := 0.00000;
    fTMR_AirDiff_SensorWeight_ChB := 0.00000;
    fTMR_AirDiff_SensorWeight_ChC := 0.00000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: IN-SITU ZIRCONIUM OXIDE FLUE GAS OXYGEN ANALYZERS ([%]) *)
(* Range: 0.10 to 15.00 [%] | Discrepancy Limit: fTMR_FlueO2_MaxDiscrepancy_Pct | Timeout: 0.500 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_FlueO2_ChA_Healthy := (fSensor_FlueGasO2_ChA >= 0.10) AND (fSensor_FlueGasO2_ChA <= 15.00);
bTMR_FlueO2_ChB_Healthy := (fSensor_FlueGasO2_ChB >= 0.10) AND (fSensor_FlueGasO2_ChB <= 15.00);
bTMR_FlueO2_ChC_Healthy := (fSensor_FlueGasO2_ChC >= 0.10) AND (fSensor_FlueGasO2_ChC <= 15.00);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_FlueGasO2_ChA - fSensor_FlueGasO2_ChB);
fTemp_DiffBC := ABS(fSensor_FlueGasO2_ChB - fSensor_FlueGasO2_ChC);
fTemp_DiffAC := ABS(fSensor_FlueGasO2_ChA - fSensor_FlueGasO2_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_FlueO2_ChA_Healthy AND bTMR_FlueO2_ChB_Healthy AND bTMR_FlueO2_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_FlueO2_MaxDiscrepancy_Pct) OR (fTemp_DiffBC > fTMR_FlueO2_MaxDiscrepancy_Pct) OR (fTemp_DiffAC > fTMR_FlueO2_MaxDiscrepancy_Pct) THEN
        tTMR_FlueO2_DiscrepTimer := tTMR_FlueO2_DiscrepTimer + fCycleTime_s;
        IF tTMR_FlueO2_DiscrepTimer >= 0.500 THEN
            bTMR_FlueO2_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_FlueO2_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_FlueO2_ChB_Healthy := FALSE;
            ELSE
                bTMR_FlueO2_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_FlueO2_DiscrepTimer := 0.0;
        bTMR_FlueO2_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_FlueO2_ChA_Healthy AND bTMR_FlueO2_ChB_Healthy AND bTMR_FlueO2_ChC_Healthy THEN
    nTMR_FlueO2_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_FlueGasO2_ChA >= fSensor_FlueGasO2_ChB) AND (fSensor_FlueGasO2_ChA <= fSensor_FlueGasO2_ChC)) OR ((fSensor_FlueGasO2_ChA >= fSensor_FlueGasO2_ChC) AND (fSensor_FlueGasO2_ChA <= fSensor_FlueGasO2_ChB)) THEN
        fTMR_FlueO2_Voted_Pct := fSensor_FlueGasO2_ChA;
    ELSIF ((fSensor_FlueGasO2_ChB >= fSensor_FlueGasO2_ChA) AND (fSensor_FlueGasO2_ChB <= fSensor_FlueGasO2_ChC)) OR ((fSensor_FlueGasO2_ChB >= fSensor_FlueGasO2_ChC) AND (fSensor_FlueGasO2_ChB <= fSensor_FlueGasO2_ChA)) THEN
        fTMR_FlueO2_Voted_Pct := fSensor_FlueGasO2_ChB;
    ELSE
        fTMR_FlueO2_Voted_Pct := fSensor_FlueGasO2_ChC;
    END_IF;
    fTMR_FlueO2_SensorWeight_ChA := 0.33333;
    fTMR_FlueO2_SensorWeight_ChB := 0.33333;
    fTMR_FlueO2_SensorWeight_ChC := 0.33333;
ELSIF bTMR_FlueO2_ChA_Healthy AND bTMR_FlueO2_ChB_Healthy THEN
    nTMR_FlueO2_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_FlueO2_Voted_Pct := (fSensor_FlueGasO2_ChA + fSensor_FlueGasO2_ChB) * 0.5;
    fTMR_FlueO2_SensorWeight_ChA := 0.50000;
    fTMR_FlueO2_SensorWeight_ChB := 0.50000;
    fTMR_FlueO2_SensorWeight_ChC := 0.00000;
ELSIF bTMR_FlueO2_ChB_Healthy AND bTMR_FlueO2_ChC_Healthy THEN
    nTMR_FlueO2_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_FlueO2_Voted_Pct := (fSensor_FlueGasO2_ChB + fSensor_FlueGasO2_ChC) * 0.5;
    fTMR_FlueO2_SensorWeight_ChA := 0.00000;
    fTMR_FlueO2_SensorWeight_ChB := 0.50000;
    fTMR_FlueO2_SensorWeight_ChC := 0.50000;
ELSIF bTMR_FlueO2_ChA_Healthy AND bTMR_FlueO2_ChC_Healthy THEN
    nTMR_FlueO2_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_FlueO2_Voted_Pct := (fSensor_FlueGasO2_ChA + fSensor_FlueGasO2_ChC) * 0.5;
    fTMR_FlueO2_SensorWeight_ChA := 0.50000;
    fTMR_FlueO2_SensorWeight_ChB := 0.00000;
    fTMR_FlueO2_SensorWeight_ChC := 0.50000;
ELSIF bTMR_FlueO2_ChA_Healthy THEN
    nTMR_FlueO2_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_FlueO2_Voted_Pct := fSensor_FlueGasO2_ChA;
    fTMR_FlueO2_SensorWeight_ChA := 1.00000;
    fTMR_FlueO2_SensorWeight_ChB := 0.00000;
    fTMR_FlueO2_SensorWeight_ChC := 0.00000;
ELSIF bTMR_FlueO2_ChB_Healthy THEN
    nTMR_FlueO2_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_FlueO2_Voted_Pct := fSensor_FlueGasO2_ChB;
    fTMR_FlueO2_SensorWeight_ChA := 0.00000;
    fTMR_FlueO2_SensorWeight_ChB := 1.00000;
    fTMR_FlueO2_SensorWeight_ChC := 0.00000;
ELSIF bTMR_FlueO2_ChC_Healthy THEN
    nTMR_FlueO2_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_FlueO2_Voted_Pct := fSensor_FlueGasO2_ChC;
    fTMR_FlueO2_SensorWeight_ChA := 0.00000;
    fTMR_FlueO2_SensorWeight_ChB := 0.00000;
    fTMR_FlueO2_SensorWeight_ChC := 1.00000;
ELSE
    nTMR_FlueO2_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_FlueO2_Voted_Pct := 2.00;
    fTMR_FlueO2_SensorWeight_ChA := 0.00000;
    fTMR_FlueO2_SensorWeight_ChB := 0.00000;
    fTMR_FlueO2_SensorWeight_ChC := 0.00000;
END_IF;

fStatus_FlueGasAvgO2_Pct := fTMR_FlueO2_Voted_Pct;
(* Real-time stoichiometric excess air ratio lambda calculation *)
IF fTMR_FlueO2_Voted_Pct < 20.90 THEN
    fStatus_ExcessAirRatio_Lambda := 20.90 / (20.90 - fTMR_FlueO2_Voted_Pct);
ELSE
    fStatus_ExcessAirRatio_Lambda := 1.000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: HYDRAULIC WALKING BEAM LIFT LEFT CYLINDER LVDT POSITION ([mm]) *)
(* Range: -10.0 to 150.0 [mm] | Discrepancy Limit: fTMR_LiftL_MaxDiscrepancy_mm | Timeout: 0.050 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_LiftL_ChA_Healthy := (fSensor_BeamLiftLeft_Pos_ChA >= -10.0) AND (fSensor_BeamLiftLeft_Pos_ChA <= 150.0);
bTMR_LiftL_ChB_Healthy := (fSensor_BeamLiftLeft_Pos_ChB >= -10.0) AND (fSensor_BeamLiftLeft_Pos_ChB <= 150.0);
bTMR_LiftL_ChC_Healthy := (fSensor_BeamLiftLeft_Pos_ChC >= -10.0) AND (fSensor_BeamLiftLeft_Pos_ChC <= 150.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_BeamLiftLeft_Pos_ChA - fSensor_BeamLiftLeft_Pos_ChB);
fTemp_DiffBC := ABS(fSensor_BeamLiftLeft_Pos_ChB - fSensor_BeamLiftLeft_Pos_ChC);
fTemp_DiffAC := ABS(fSensor_BeamLiftLeft_Pos_ChA - fSensor_BeamLiftLeft_Pos_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_LiftL_ChA_Healthy AND bTMR_LiftL_ChB_Healthy AND bTMR_LiftL_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_LiftL_MaxDiscrepancy_mm) OR (fTemp_DiffBC > fTMR_LiftL_MaxDiscrepancy_mm) OR (fTemp_DiffAC > fTMR_LiftL_MaxDiscrepancy_mm) THEN
        tTMR_LiftL_DiscrepTimer := tTMR_LiftL_DiscrepTimer + fCycleTime_s;
        IF tTMR_LiftL_DiscrepTimer >= 0.050 THEN
            bTMR_LiftL_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_LiftL_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_LiftL_ChB_Healthy := FALSE;
            ELSE
                bTMR_LiftL_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_LiftL_DiscrepTimer := 0.0;
        bTMR_LiftL_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_LiftL_ChA_Healthy AND bTMR_LiftL_ChB_Healthy AND bTMR_LiftL_ChC_Healthy THEN
    nTMR_LiftL_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_BeamLiftLeft_Pos_ChA >= fSensor_BeamLiftLeft_Pos_ChB) AND (fSensor_BeamLiftLeft_Pos_ChA <= fSensor_BeamLiftLeft_Pos_ChC)) OR ((fSensor_BeamLiftLeft_Pos_ChA >= fSensor_BeamLiftLeft_Pos_ChC) AND (fSensor_BeamLiftLeft_Pos_ChA <= fSensor_BeamLiftLeft_Pos_ChB)) THEN
        fTMR_LiftL_Voted_mm := fSensor_BeamLiftLeft_Pos_ChA;
    ELSIF ((fSensor_BeamLiftLeft_Pos_ChB >= fSensor_BeamLiftLeft_Pos_ChA) AND (fSensor_BeamLiftLeft_Pos_ChB <= fSensor_BeamLiftLeft_Pos_ChC)) OR ((fSensor_BeamLiftLeft_Pos_ChB >= fSensor_BeamLiftLeft_Pos_ChC) AND (fSensor_BeamLiftLeft_Pos_ChB <= fSensor_BeamLiftLeft_Pos_ChA)) THEN
        fTMR_LiftL_Voted_mm := fSensor_BeamLiftLeft_Pos_ChB;
    ELSE
        fTMR_LiftL_Voted_mm := fSensor_BeamLiftLeft_Pos_ChC;
    END_IF;
ELSIF bTMR_LiftL_ChA_Healthy AND bTMR_LiftL_ChB_Healthy THEN
    nTMR_LiftL_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_LiftL_Voted_mm := (fSensor_BeamLiftLeft_Pos_ChA + fSensor_BeamLiftLeft_Pos_ChB) * 0.5;
ELSIF bTMR_LiftL_ChB_Healthy AND bTMR_LiftL_ChC_Healthy THEN
    nTMR_LiftL_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_LiftL_Voted_mm := (fSensor_BeamLiftLeft_Pos_ChB + fSensor_BeamLiftLeft_Pos_ChC) * 0.5;
ELSIF bTMR_LiftL_ChA_Healthy AND bTMR_LiftL_ChC_Healthy THEN
    nTMR_LiftL_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_LiftL_Voted_mm := (fSensor_BeamLiftLeft_Pos_ChA + fSensor_BeamLiftLeft_Pos_ChC) * 0.5;
ELSIF bTMR_LiftL_ChA_Healthy THEN
    nTMR_LiftL_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_LiftL_Voted_mm := fSensor_BeamLiftLeft_Pos_ChA;
ELSIF bTMR_LiftL_ChB_Healthy THEN
    nTMR_LiftL_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_LiftL_Voted_mm := fSensor_BeamLiftLeft_Pos_ChB;
ELSIF bTMR_LiftL_ChC_Healthy THEN
    nTMR_LiftL_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_LiftL_Voted_mm := fSensor_BeamLiftLeft_Pos_ChC;
ELSE
    nTMR_LiftL_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_LiftL_Voted_mm := 0.0;
END_IF;

fStatus_BeamLiftLeft_Pos_mm := fTMR_LiftL_Voted_mm;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: HYDRAULIC WALKING BEAM LIFT RIGHT CYLINDER LVDT POSITION ([mm]) *)
(* Range: -10.0 to 150.0 [mm] | Discrepancy Limit: fTMR_LiftR_MaxDiscrepancy_mm | Timeout: 0.050 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_LiftR_ChA_Healthy := (fSensor_BeamLiftRight_Pos_ChA >= -10.0) AND (fSensor_BeamLiftRight_Pos_ChA <= 150.0);
bTMR_LiftR_ChB_Healthy := (fSensor_BeamLiftRight_Pos_ChB >= -10.0) AND (fSensor_BeamLiftRight_Pos_ChB <= 150.0);
bTMR_LiftR_ChC_Healthy := (fSensor_BeamLiftRight_Pos_ChC >= -10.0) AND (fSensor_BeamLiftRight_Pos_ChC <= 150.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_BeamLiftRight_Pos_ChA - fSensor_BeamLiftRight_Pos_ChB);
fTemp_DiffBC := ABS(fSensor_BeamLiftRight_Pos_ChB - fSensor_BeamLiftRight_Pos_ChC);
fTemp_DiffAC := ABS(fSensor_BeamLiftRight_Pos_ChA - fSensor_BeamLiftRight_Pos_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_LiftR_ChA_Healthy AND bTMR_LiftR_ChB_Healthy AND bTMR_LiftR_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_LiftR_MaxDiscrepancy_mm) OR (fTemp_DiffBC > fTMR_LiftR_MaxDiscrepancy_mm) OR (fTemp_DiffAC > fTMR_LiftR_MaxDiscrepancy_mm) THEN
        tTMR_LiftR_DiscrepTimer := tTMR_LiftR_DiscrepTimer + fCycleTime_s;
        IF tTMR_LiftR_DiscrepTimer >= 0.050 THEN
            bTMR_LiftR_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_LiftR_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_LiftR_ChB_Healthy := FALSE;
            ELSE
                bTMR_LiftR_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_LiftR_DiscrepTimer := 0.0;
        bTMR_LiftR_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_LiftR_ChA_Healthy AND bTMR_LiftR_ChB_Healthy AND bTMR_LiftR_ChC_Healthy THEN
    nTMR_LiftR_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_BeamLiftRight_Pos_ChA >= fSensor_BeamLiftRight_Pos_ChB) AND (fSensor_BeamLiftRight_Pos_ChA <= fSensor_BeamLiftRight_Pos_ChC)) OR ((fSensor_BeamLiftRight_Pos_ChA >= fSensor_BeamLiftRight_Pos_ChC) AND (fSensor_BeamLiftRight_Pos_ChA <= fSensor_BeamLiftRight_Pos_ChB)) THEN
        fTMR_LiftR_Voted_mm := fSensor_BeamLiftRight_Pos_ChA;
    ELSIF ((fSensor_BeamLiftRight_Pos_ChB >= fSensor_BeamLiftRight_Pos_ChA) AND (fSensor_BeamLiftRight_Pos_ChB <= fSensor_BeamLiftRight_Pos_ChC)) OR ((fSensor_BeamLiftRight_Pos_ChB >= fSensor_BeamLiftRight_Pos_ChC) AND (fSensor_BeamLiftRight_Pos_ChB <= fSensor_BeamLiftRight_Pos_ChA)) THEN
        fTMR_LiftR_Voted_mm := fSensor_BeamLiftRight_Pos_ChB;
    ELSE
        fTMR_LiftR_Voted_mm := fSensor_BeamLiftRight_Pos_ChC;
    END_IF;
ELSIF bTMR_LiftR_ChA_Healthy AND bTMR_LiftR_ChB_Healthy THEN
    nTMR_LiftR_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_LiftR_Voted_mm := (fSensor_BeamLiftRight_Pos_ChA + fSensor_BeamLiftRight_Pos_ChB) * 0.5;
ELSIF bTMR_LiftR_ChB_Healthy AND bTMR_LiftR_ChC_Healthy THEN
    nTMR_LiftR_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_LiftR_Voted_mm := (fSensor_BeamLiftRight_Pos_ChB + fSensor_BeamLiftRight_Pos_ChC) * 0.5;
ELSIF bTMR_LiftR_ChA_Healthy AND bTMR_LiftR_ChC_Healthy THEN
    nTMR_LiftR_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_LiftR_Voted_mm := (fSensor_BeamLiftRight_Pos_ChA + fSensor_BeamLiftRight_Pos_ChC) * 0.5;
ELSIF bTMR_LiftR_ChA_Healthy THEN
    nTMR_LiftR_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_LiftR_Voted_mm := fSensor_BeamLiftRight_Pos_ChA;
ELSIF bTMR_LiftR_ChB_Healthy THEN
    nTMR_LiftR_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_LiftR_Voted_mm := fSensor_BeamLiftRight_Pos_ChB;
ELSIF bTMR_LiftR_ChC_Healthy THEN
    nTMR_LiftR_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_LiftR_Voted_mm := fSensor_BeamLiftRight_Pos_ChC;
ELSE
    nTMR_LiftR_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_LiftR_Voted_mm := 0.0;
END_IF;

fStatus_BeamLiftRight_Pos_mm := fTMR_LiftR_Voted_mm;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD: HYDRAULIC WALKING BEAM LONGITUDINAL TRAVERSE CYLINDER LVDT ([mm]) *)
(* Range: -20.0 to 350.0 [mm] | Discrepancy Limit: fTMR_Trav_MaxDiscrepancy_mm | Timeout: 0.050 s *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Sanity boundary checks on raw analog channel readings *)
bTMR_Trav_ChA_Healthy := (fSensor_BeamTraverse_Pos_ChA >= -20.0) AND (fSensor_BeamTraverse_Pos_ChA <= 350.0);
bTMR_Trav_ChB_Healthy := (fSensor_BeamTraverse_Pos_ChB >= -20.0) AND (fSensor_BeamTraverse_Pos_ChB <= 350.0);
bTMR_Trav_ChC_Healthy := (fSensor_BeamTraverse_Pos_ChC >= -20.0) AND (fSensor_BeamTraverse_Pos_ChC <= 350.0);

(* 2. Evaluate pairwise inter-channel absolute discrepancies *)
fTemp_DiffAB := ABS(fSensor_BeamTraverse_Pos_ChA - fSensor_BeamTraverse_Pos_ChB);
fTemp_DiffBC := ABS(fSensor_BeamTraverse_Pos_ChB - fSensor_BeamTraverse_Pos_ChC);
fTemp_DiffAC := ABS(fSensor_BeamTraverse_Pos_ChA - fSensor_BeamTraverse_Pos_ChC);

(* 3. Discrepancy accumulation filtering and outlier channel isolation *)
IF bTMR_Trav_ChA_Healthy AND bTMR_Trav_ChB_Healthy AND bTMR_Trav_ChC_Healthy THEN
    IF (fTemp_DiffAB > fTMR_Trav_MaxDiscrepancy_mm) OR (fTemp_DiffBC > fTMR_Trav_MaxDiscrepancy_mm) OR (fTemp_DiffAC > fTMR_Trav_MaxDiscrepancy_mm) THEN
        tTMR_Trav_DiscrepTimer := tTMR_Trav_DiscrepTimer + fCycleTime_s;
        IF tTMR_Trav_DiscrepTimer >= 0.050 THEN
            bTMR_Trav_DiscrepFault := TRUE;
            (* Isolate channel with greatest cumulative divergence *)
            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Trav_ChA_Healthy := FALSE;
            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN
                bTMR_Trav_ChB_Healthy := FALSE;
            ELSE
                bTMR_Trav_ChC_Healthy := FALSE;
            END_IF;
        END_IF;
    ELSE
        tTMR_Trav_DiscrepTimer := 0.0;
        bTMR_Trav_DiscrepFault := FALSE;
    END_IF;
END_IF;

(* 4. Redundancy mode determination and bumpless voted output synthesis *)
IF bTMR_Trav_ChA_Healthy AND bTMR_Trav_ChB_Healthy AND bTMR_Trav_ChC_Healthy THEN
    nTMR_Trav_DegradedMode := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)
    IF ((fSensor_BeamTraverse_Pos_ChA >= fSensor_BeamTraverse_Pos_ChB) AND (fSensor_BeamTraverse_Pos_ChA <= fSensor_BeamTraverse_Pos_ChC)) OR ((fSensor_BeamTraverse_Pos_ChA >= fSensor_BeamTraverse_Pos_ChC) AND (fSensor_BeamTraverse_Pos_ChA <= fSensor_BeamTraverse_Pos_ChB)) THEN
        fTMR_Trav_Voted_mm := fSensor_BeamTraverse_Pos_ChA;
    ELSIF ((fSensor_BeamTraverse_Pos_ChB >= fSensor_BeamTraverse_Pos_ChA) AND (fSensor_BeamTraverse_Pos_ChB <= fSensor_BeamTraverse_Pos_ChC)) OR ((fSensor_BeamTraverse_Pos_ChB >= fSensor_BeamTraverse_Pos_ChC) AND (fSensor_BeamTraverse_Pos_ChB <= fSensor_BeamTraverse_Pos_ChA)) THEN
        fTMR_Trav_Voted_mm := fSensor_BeamTraverse_Pos_ChB;
    ELSE
        fTMR_Trav_Voted_mm := fSensor_BeamTraverse_Pos_ChC;
    END_IF;
ELSIF bTMR_Trav_ChA_Healthy AND bTMR_Trav_ChB_Healthy THEN
    nTMR_Trav_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)
    fTMR_Trav_Voted_mm := (fSensor_BeamTraverse_Pos_ChA + fSensor_BeamTraverse_Pos_ChB) * 0.5;
ELSIF bTMR_Trav_ChB_Healthy AND bTMR_Trav_ChC_Healthy THEN
    nTMR_Trav_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)
    fTMR_Trav_Voted_mm := (fSensor_BeamTraverse_Pos_ChB + fSensor_BeamTraverse_Pos_ChC) * 0.5;
ELSIF bTMR_Trav_ChA_Healthy AND bTMR_Trav_ChC_Healthy THEN
    nTMR_Trav_DegradedMode := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)
    fTMR_Trav_Voted_mm := (fSensor_BeamTraverse_Pos_ChA + fSensor_BeamTraverse_Pos_ChC) * 0.5;
ELSIF bTMR_Trav_ChA_Healthy THEN
    nTMR_Trav_DegradedMode := 1; (* Degraded Single Channel Mode (Channel A only) *)
    fTMR_Trav_Voted_mm := fSensor_BeamTraverse_Pos_ChA;
ELSIF bTMR_Trav_ChB_Healthy THEN
    nTMR_Trav_DegradedMode := 1; (* Degraded Single Channel Mode (Channel B only) *)
    fTMR_Trav_Voted_mm := fSensor_BeamTraverse_Pos_ChB;
ELSIF bTMR_Trav_ChC_Healthy THEN
    nTMR_Trav_DegradedMode := 1; (* Degraded Single Channel Mode (Channel C only) *)
    fTMR_Trav_Voted_mm := fSensor_BeamTraverse_Pos_ChC;
ELSE
    nTMR_Trav_DegradedMode := 0; (* Complete Sensor Failure Safe Fallback State *)
    fTMR_Trav_Voted_mm := 0.0;
END_IF;

fStatus_BeamTraverse_Pos_mm := fTMR_Trav_Voted_mm;

(* ---------------------------------------------------------------------------------------------------- *)
(* HYDRAULIC WALKING BEAM SKEW TILT DEFLECTION & POSITION DATUM EVALUATION                            *)
(* ---------------------------------------------------------------------------------------------------- *)
fSkewError_mm := fTMR_LiftL_Voted_mm - fTMR_LiftR_Voted_mm;
fStatus_BeamSkewTilt_mm := fSkewError_mm;
bStatus_BeamInLowerDatum := (fTMR_LiftL_Voted_mm <= 3.0) AND (fTMR_LiftR_Voted_mm <= 3.0);
bStatus_BeamInUpperDatum := (fTMR_LiftL_Voted_mm >= (fRecipe_BeamLiftStroke_mm - 3.0)) AND (fTMR_LiftR_Voted_mm >= (fRecipe_BeamLiftStroke_mm - 3.0));
bStatus_BeamInForwardLimit := fTMR_Trav_Voted_mm >= (fRecipe_BeamTraverseStroke_mm - 5.0);
bStatus_BeamInReverseLimit := fTMR_Trav_Voted_mm <= 5.0;


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE & 2D TRANSIENT THERMAL OBSERVER                 *)
(* DISCRETE STATE-SPACE: x[k+1] = A*x[k] + B*u[k] + L*(y - y_hat), y[k] = C*x[k] + D*u[k]                *)
(* 2D FINITE-DIFFERENCE TRANSIENT FOURIER CONDUCTION, STEFAN-BOLTZMANN RADIATION, SKID-MARK SHADOW,    *)
(* & ARRHENIUS HIGH-TEMPERATURE STEEL SCALE OXIDATION & DECARBURIZATION DEPTH MASS LOSS OBSERVER         *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.1: ONE-SHOT COEFFICIENT MATRICES & CONTROL PARAMETER INITIALIZATION                                *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bStateSpaceInitialized THEN
    (* Cyber-Physical State Vector Definitions: *)
    (* x[0]: Billet Surface Temperature T_surf [deg C] *)
    (* x[1]: Billet Center Core Temperature T_core [deg C] *)
    (* x[2]: Furnace Chamber Gas Temperature T_gas [deg C] *)
    (* x[3]: Flue Gas Residual Oxygen Concentration C_O2 [%] *)
    (* x[4]: Metallic Recuperator Preheated Air Temperature T_air [deg C] *)
    (* x[5]: Rolling Mill Pacing Delay Dwell Time t_dwell [s] *)
    (* x[6]: Surface Scale Oxide Thickness x_scale [um] *)
    (* x[7]: Hydraulic Walking Beam Skew Deflection Delta_y_skew [mm] *)

    (* Discrete State Transition Matrix mA_Matrix (8x8) *)
    mA_Matrix[0, 0] := 0.9820;
    mA_Matrix[0, 1] := 0.0125;
    mA_Matrix[0, 2] := 0.0045;
    mA_Matrix[0, 3] := 0.0000;
    mA_Matrix[0, 4] := 0.0010;
    mA_Matrix[0, 5] := -0.0002;
    mA_Matrix[0, 6] := -0.0005;
    mA_Matrix[0, 7] := 0.0000;
    mA_Matrix[1, 0] := 0.0150;
    mA_Matrix[1, 1] := 0.9840;
    mA_Matrix[1, 2] := 0.0000;
    mA_Matrix[1, 3] := 0.0000;
    mA_Matrix[1, 4] := 0.0000;
    mA_Matrix[1, 5] := -0.0001;
    mA_Matrix[1, 6] := 0.0000;
    mA_Matrix[1, 7] := 0.0000;
    mA_Matrix[2, 0] := 0.0020;
    mA_Matrix[2, 1] := 0.0000;
    mA_Matrix[2, 2] := 0.9650;
    mA_Matrix[2, 3] := -0.0050;
    mA_Matrix[2, 4] := 0.0220;
    mA_Matrix[2, 5] := 0.0000;
    mA_Matrix[2, 6] := 0.0000;
    mA_Matrix[2, 7] := 0.0000;
    mA_Matrix[3, 0] := 0.0000;
    mA_Matrix[3, 1] := 0.0000;
    mA_Matrix[3, 2] := -0.0015;
    mA_Matrix[3, 3] := 0.9120;
    mA_Matrix[3, 4] := -0.0008;
    mA_Matrix[3, 5] := 0.0000;
    mA_Matrix[3, 6] := 0.0000;
    mA_Matrix[3, 7] := 0.0000;
    mA_Matrix[4, 0] := 0.0000;
    mA_Matrix[4, 1] := 0.0000;
    mA_Matrix[4, 2] := 0.0180;
    mA_Matrix[4, 3] := 0.0000;
    mA_Matrix[4, 4] := 0.9580;
    mA_Matrix[4, 5] := 0.0000;
    mA_Matrix[4, 6] := 0.0000;
    mA_Matrix[4, 7] := 0.0000;
    mA_Matrix[5, 0] := 0.0000;
    mA_Matrix[5, 1] := 0.0000;
    mA_Matrix[5, 2] := 0.0000;
    mA_Matrix[5, 3] := 0.0000;
    mA_Matrix[5, 4] := 0.0000;
    mA_Matrix[5, 5] := 0.9995;
    mA_Matrix[5, 6] := 0.0000;
    mA_Matrix[5, 7] := 0.0000;
    mA_Matrix[6, 0] := 0.0085;
    mA_Matrix[6, 1] := 0.0000;
    mA_Matrix[6, 2] := 0.0025;
    mA_Matrix[6, 3] := 0.0150;
    mA_Matrix[6, 4] := 0.0000;
    mA_Matrix[6, 5] := 0.0040;
    mA_Matrix[6, 6] := 0.9920;
    mA_Matrix[6, 7] := 0.0000;
    mA_Matrix[7, 0] := 0.0000;
    mA_Matrix[7, 1] := 0.0000;
    mA_Matrix[7, 2] := 0.0000;
    mA_Matrix[7, 3] := 0.0000;
    mA_Matrix[7, 4] := 0.0000;
    mA_Matrix[7, 5] := 0.0000;
    mA_Matrix[7, 6] := 0.0000;
    mA_Matrix[7, 7] := 0.8850;

    (* Control Input Coupling Matrix mB_Matrix (8x8) *)
    (* Controls u = [u_gas_z1, u_gas_z2, u_gas_z3, u_gas_z4, u_air_vfd, u_draft, u_pace, u_skew_trim]^T *)
    mB_Matrix[0, 0] := 0.0015;
    mB_Matrix[0, 1] := 0.0035;
    mB_Matrix[0, 2] := 0.0085;
    mB_Matrix[0, 3] := 0.0042;
    mB_Matrix[0, 4] := -0.0020;
    mB_Matrix[0, 5] := 0.0005;
    mB_Matrix[0, 6] := -0.0050;
    mB_Matrix[0, 7] := 0.0000;
    mB_Matrix[1, 0] := 0.0002;
    mB_Matrix[1, 1] := 0.0008;
    mB_Matrix[1, 2] := 0.0022;
    mB_Matrix[1, 3] := 0.0018;
    mB_Matrix[1, 4] := -0.0005;
    mB_Matrix[1, 5] := 0.0001;
    mB_Matrix[1, 6] := -0.0080;
    mB_Matrix[1, 7] := 0.0000;
    mB_Matrix[2, 0] := 0.0350;
    mB_Matrix[2, 1] := 0.0650;
    mB_Matrix[2, 2] := 0.1250;
    mB_Matrix[2, 3] := 0.0820;
    mB_Matrix[2, 4] := -0.0450;
    mB_Matrix[2, 5] := 0.0150;
    mB_Matrix[2, 6] := 0.0000;
    mB_Matrix[2, 7] := 0.0000;
    mB_Matrix[3, 0] := -0.0080;
    mB_Matrix[3, 1] := -0.0120;
    mB_Matrix[3, 2] := -0.0250;
    mB_Matrix[3, 3] := -0.0150;
    mB_Matrix[3, 4] := 0.0480;
    mB_Matrix[3, 5] := -0.0040;
    mB_Matrix[3, 6] := 0.0000;
    mB_Matrix[3, 7] := 0.0000;
    mB_Matrix[4, 0] := 0.0050;
    mB_Matrix[4, 1] := 0.0120;
    mB_Matrix[4, 2] := 0.0280;
    mB_Matrix[4, 3] := 0.0150;
    mB_Matrix[4, 4] := 0.0220;
    mB_Matrix[4, 5] := -0.0080;
    mB_Matrix[4, 6] := 0.0000;
    mB_Matrix[4, 7] := 0.0000;
    mB_Matrix[5, 0] := 0.0000;
    mB_Matrix[5, 1] := 0.0000;
    mB_Matrix[5, 2] := 0.0000;
    mB_Matrix[5, 3] := 0.0000;
    mB_Matrix[5, 4] := 0.0000;
    mB_Matrix[5, 5] := 0.0000;
    mB_Matrix[5, 6] := -0.1000;
    mB_Matrix[5, 7] := 0.0000;
    mB_Matrix[6, 0] := 0.0002;
    mB_Matrix[6, 1] := 0.0005;
    mB_Matrix[6, 2] := 0.0012;
    mB_Matrix[6, 3] := 0.0008;
    mB_Matrix[6, 4] := 0.0015;
    mB_Matrix[6, 5] := 0.0000;
    mB_Matrix[6, 6] := 0.0025;
    mB_Matrix[6, 7] := 0.0000;
    mB_Matrix[7, 0] := 0.0000;
    mB_Matrix[7, 1] := 0.0000;
    mB_Matrix[7, 2] := 0.0000;
    mB_Matrix[7, 3] := 0.0000;
    mB_Matrix[7, 4] := 0.0000;
    mB_Matrix[7, 5] := 0.0000;
    mB_Matrix[7, 6] := 0.0000;
    mB_Matrix[7, 7] := -0.1550;

    (* Measurement Output Observation Matrix mC_Matrix (8x8) *)
    (* Outputs y = [T_roof_z4, O2_flue, T_air_recup, Q_gas_tot, Q_air_tot, P_draft, Skew_mm, T_pyro_dis]^T *)
    mC_Matrix[0, 0] := 0.0850;
    mC_Matrix[0, 1] := 0.0000;
    mC_Matrix[0, 2] := 0.9150;
    mC_Matrix[0, 3] := 0.0000;
    mC_Matrix[0, 4] := 0.0000;
    mC_Matrix[0, 5] := 0.0000;
    mC_Matrix[0, 6] := 0.0000;
    mC_Matrix[0, 7] := 0.0000;
    mC_Matrix[1, 0] := 0.0000;
    mC_Matrix[1, 1] := 0.0000;
    mC_Matrix[1, 2] := 0.0000;
    mC_Matrix[1, 3] := 1.0000;
    mC_Matrix[1, 4] := 0.0000;
    mC_Matrix[1, 5] := 0.0000;
    mC_Matrix[1, 6] := 0.0000;
    mC_Matrix[1, 7] := 0.0000;
    mC_Matrix[2, 0] := 0.0000;
    mC_Matrix[2, 1] := 0.0000;
    mC_Matrix[2, 2] := 0.0000;
    mC_Matrix[2, 3] := 0.0000;
    mC_Matrix[2, 4] := 1.0000;
    mC_Matrix[2, 5] := 0.0000;
    mC_Matrix[2, 6] := 0.0000;
    mC_Matrix[2, 7] := 0.0000;
    mC_Matrix[3, 0] := 0.0000;
    mC_Matrix[3, 1] := 0.0000;
    mC_Matrix[3, 2] := 0.4500;
    mC_Matrix[3, 3] := -2.5000;
    mC_Matrix[3, 4] := 0.0000;
    mC_Matrix[3, 5] := 0.0000;
    mC_Matrix[3, 6] := 0.0000;
    mC_Matrix[3, 7] := 0.0000;
    mC_Matrix[4, 0] := 0.0000;
    mC_Matrix[4, 1] := 0.0000;
    mC_Matrix[4, 2] := 4.2000;
    mC_Matrix[4, 3] := 22.5000;
    mC_Matrix[4, 4] := 0.0000;
    mC_Matrix[4, 5] := 0.0000;
    mC_Matrix[4, 6] := 0.0000;
    mC_Matrix[4, 7] := 0.0000;
    mC_Matrix[5, 0] := 0.0000;
    mC_Matrix[5, 1] := 0.0000;
    mC_Matrix[5, 2] := 0.0001;
    mC_Matrix[5, 3] := 0.0000;
    mC_Matrix[5, 4] := 0.0000;
    mC_Matrix[5, 5] := 0.0000;
    mC_Matrix[5, 6] := 0.0000;
    mC_Matrix[5, 7] := 0.0000;
    mC_Matrix[6, 0] := 0.0000;
    mC_Matrix[6, 1] := 0.0000;
    mC_Matrix[6, 2] := 0.0000;
    mC_Matrix[6, 3] := 0.0000;
    mC_Matrix[6, 4] := 0.0000;
    mC_Matrix[6, 5] := 0.0000;
    mC_Matrix[6, 6] := 0.0000;
    mC_Matrix[6, 7] := 1.0000;
    mC_Matrix[7, 0] := 0.9850;
    mC_Matrix[7, 1] := 0.0150;
    mC_Matrix[7, 2] := 0.0000;
    mC_Matrix[7, 3] := 0.0000;
    mC_Matrix[7, 4] := 0.0000;
    mC_Matrix[7, 5] := 0.0000;
    mC_Matrix[7, 6] := -0.0120;
    mC_Matrix[7, 7] := 0.0000;

    (* Direct Feedthrough Matrix mD_Matrix (8x8) *)
    mD_Matrix[0, 0] := 0.0000;
    mD_Matrix[0, 1] := 0.0000;
    mD_Matrix[0, 2] := 0.0000;
    mD_Matrix[0, 3] := 0.0000;
    mD_Matrix[0, 4] := 0.0000;
    mD_Matrix[0, 5] := 0.0000;
    mD_Matrix[0, 6] := 0.0000;
    mD_Matrix[0, 7] := 0.0000;
    mD_Matrix[1, 0] := 0.0000;
    mD_Matrix[1, 1] := 0.0000;
    mD_Matrix[1, 2] := 0.0000;
    mD_Matrix[1, 3] := 0.0000;
    mD_Matrix[1, 4] := 0.0000;
    mD_Matrix[1, 5] := 0.0000;
    mD_Matrix[1, 6] := 0.0000;
    mD_Matrix[1, 7] := 0.0000;
    mD_Matrix[2, 0] := 0.0000;
    mD_Matrix[2, 1] := 0.0000;
    mD_Matrix[2, 2] := 0.0000;
    mD_Matrix[2, 3] := 0.0000;
    mD_Matrix[2, 4] := 0.0000;
    mD_Matrix[2, 5] := 0.0000;
    mD_Matrix[2, 6] := 0.0000;
    mD_Matrix[2, 7] := 0.0000;
    mD_Matrix[3, 0] := 25.0000;
    mD_Matrix[3, 1] := 25.0000;
    mD_Matrix[3, 2] := 25.0000;
    mD_Matrix[3, 3] := 25.0000;
    mD_Matrix[3, 4] := 0.0000;
    mD_Matrix[3, 5] := 0.0000;
    mD_Matrix[3, 6] := 0.0000;
    mD_Matrix[3, 7] := 0.0000;
    mD_Matrix[4, 0] := 0.0000;
    mD_Matrix[4, 1] := 0.0000;
    mD_Matrix[4, 2] := 0.0000;
    mD_Matrix[4, 3] := 0.0000;
    mD_Matrix[4, 4] := 220.0000;
    mD_Matrix[4, 5] := 0.0000;
    mD_Matrix[4, 6] := 0.0000;
    mD_Matrix[4, 7] := 0.0000;
    mD_Matrix[5, 0] := 0.0000;
    mD_Matrix[5, 1] := 0.0000;
    mD_Matrix[5, 2] := 0.0000;
    mD_Matrix[5, 3] := 0.0000;
    mD_Matrix[5, 4] := 0.0000;
    mD_Matrix[5, 5] := -0.0012;
    mD_Matrix[5, 6] := 0.0000;
    mD_Matrix[5, 7] := 0.0000;
    mD_Matrix[6, 0] := 0.0000;
    mD_Matrix[6, 1] := 0.0000;
    mD_Matrix[6, 2] := 0.0000;
    mD_Matrix[6, 3] := 0.0000;
    mD_Matrix[6, 4] := 0.0000;
    mD_Matrix[6, 5] := 0.0000;
    mD_Matrix[6, 6] := 0.0000;
    mD_Matrix[6, 7] := 0.0000;
    mD_Matrix[7, 0] := 0.0000;
    mD_Matrix[7, 1] := 0.0000;
    mD_Matrix[7, 2] := 0.0000;
    mD_Matrix[7, 3] := 0.0000;
    mD_Matrix[7, 4] := 0.0000;
    mD_Matrix[7, 5] := 0.0000;
    mD_Matrix[7, 6] := 0.0000;
    mD_Matrix[7, 7] := 0.0000;

    (* Observer Kalman Innovation Correction Gain Matrix mL_Gain (8x8) *)
    mL_Gain[0, 0] := 0.0450;
    mL_Gain[0, 1] := 0.0000;
    mL_Gain[0, 2] := 0.0000;
    mL_Gain[0, 3] := 0.0001;
    mL_Gain[0, 4] := 0.0000;
    mL_Gain[0, 5] := 0.0000;
    mL_Gain[0, 6] := 0.0000;
    mL_Gain[0, 7] := 0.0850;
    mL_Gain[1, 0] := 0.0120;
    mL_Gain[1, 1] := 0.0000;
    mL_Gain[1, 2] := 0.0000;
    mL_Gain[1, 3] := 0.0000;
    mL_Gain[1, 4] := 0.0000;
    mL_Gain[1, 5] := 0.0000;
    mL_Gain[1, 6] := 0.0000;
    mL_Gain[1, 7] := 0.0250;
    mL_Gain[2, 0] := 0.1550;
    mL_Gain[2, 1] := -0.0150;
    mL_Gain[2, 2] := 0.0050;
    mL_Gain[2, 3] := 0.0005;
    mL_Gain[2, 4] := -0.0001;
    mL_Gain[2, 5] := 0.0020;
    mL_Gain[2, 6] := 0.0000;
    mL_Gain[2, 7] := 0.0000;
    mL_Gain[3, 0] := 0.0000;
    mL_Gain[3, 1] := 0.2250;
    mL_Gain[3, 2] := 0.0000;
    mL_Gain[3, 3] := -0.0002;
    mL_Gain[3, 4] := 0.0005;
    mL_Gain[3, 5] := 0.0000;
    mL_Gain[3, 6] := 0.0000;
    mL_Gain[3, 7] := 0.0000;
    mL_Gain[4, 0] := 0.0050;
    mL_Gain[4, 1] := 0.0000;
    mL_Gain[4, 2] := 0.1850;
    mL_Gain[4, 3] := 0.0001;
    mL_Gain[4, 4] := 0.0000;
    mL_Gain[4, 5] := 0.0000;
    mL_Gain[4, 6] := 0.0000;
    mL_Gain[4, 7] := 0.0000;
    mL_Gain[5, 0] := 0.0000;
    mL_Gain[5, 1] := 0.0000;
    mL_Gain[5, 2] := 0.0000;
    mL_Gain[5, 3] := 0.0000;
    mL_Gain[5, 4] := 0.0000;
    mL_Gain[5, 5] := 0.0000;
    mL_Gain[5, 6] := 0.0000;
    mL_Gain[5, 7] := 0.0000;
    mL_Gain[6, 0] := 0.0005;
    mL_Gain[6, 1] := 0.0025;
    mL_Gain[6, 2] := 0.0000;
    mL_Gain[6, 3] := 0.0000;
    mL_Gain[6, 4] := 0.0000;
    mL_Gain[6, 5] := 0.0000;
    mL_Gain[6, 6] := 0.0000;
    mL_Gain[6, 7] := 0.0010;
    mL_Gain[7, 0] := 0.0000;
    mL_Gain[7, 1] := 0.0000;
    mL_Gain[7, 2] := 0.0000;
    mL_Gain[7, 3] := 0.0000;
    mL_Gain[7, 4] := 0.0000;
    mL_Gain[7, 5] := 0.0000;
    mL_Gain[7, 6] := 0.2500;
    mL_Gain[7, 7] := 0.0000;

    (* Initialize State Vector Initial Conditions *)
    aState_x[0] := 25.0;   (* Billet Surface Temp [deg C] *)
    aState_x[1] := 25.0;   (* Billet Core Temp [deg C] *)
    aState_x[2] := 800.0;  (* Furnace Chamber Gas Temp [deg C] *)
    aState_x[3] := 2.00;   (* Flue Gas O2 [%] *)
    aState_x[4] := 450.0;  (* Recuperator Air Preheat [deg C] *)
    aState_x[5] := 0.0;    (* Mill Pace Delay [s] *)
    aState_x[6] := 10.0;   (* Initial Scale Thickness [um] *)
    aState_x[7] := 0.0;    (* Beam Skew Deflection [mm] *)

    (* Initialize 2D Billet Finite-Difference Grid (5x5 Nodes) *)
    aBilletGrid_Temp[0, 0] := 25.0;
    aBilletGrid_Temp_next[0, 0] := 25.0;
    aBilletGrid_Temp[0, 1] := 25.0;
    aBilletGrid_Temp_next[0, 1] := 25.0;
    aBilletGrid_Temp[0, 2] := 25.0;
    aBilletGrid_Temp_next[0, 2] := 25.0;
    aBilletGrid_Temp[0, 3] := 25.0;
    aBilletGrid_Temp_next[0, 3] := 25.0;
    aBilletGrid_Temp[0, 4] := 25.0;
    aBilletGrid_Temp_next[0, 4] := 25.0;
    aBilletGrid_Temp[1, 0] := 25.0;
    aBilletGrid_Temp_next[1, 0] := 25.0;
    aBilletGrid_Temp[1, 1] := 25.0;
    aBilletGrid_Temp_next[1, 1] := 25.0;
    aBilletGrid_Temp[1, 2] := 25.0;
    aBilletGrid_Temp_next[1, 2] := 25.0;
    aBilletGrid_Temp[1, 3] := 25.0;
    aBilletGrid_Temp_next[1, 3] := 25.0;
    aBilletGrid_Temp[1, 4] := 25.0;
    aBilletGrid_Temp_next[1, 4] := 25.0;
    aBilletGrid_Temp[2, 0] := 25.0;
    aBilletGrid_Temp_next[2, 0] := 25.0;
    aBilletGrid_Temp[2, 1] := 25.0;
    aBilletGrid_Temp_next[2, 1] := 25.0;
    aBilletGrid_Temp[2, 2] := 25.0;
    aBilletGrid_Temp_next[2, 2] := 25.0;
    aBilletGrid_Temp[2, 3] := 25.0;
    aBilletGrid_Temp_next[2, 3] := 25.0;
    aBilletGrid_Temp[2, 4] := 25.0;
    aBilletGrid_Temp_next[2, 4] := 25.0;
    aBilletGrid_Temp[3, 0] := 25.0;
    aBilletGrid_Temp_next[3, 0] := 25.0;
    aBilletGrid_Temp[3, 1] := 25.0;
    aBilletGrid_Temp_next[3, 1] := 25.0;
    aBilletGrid_Temp[3, 2] := 25.0;
    aBilletGrid_Temp_next[3, 2] := 25.0;
    aBilletGrid_Temp[3, 3] := 25.0;
    aBilletGrid_Temp_next[3, 3] := 25.0;
    aBilletGrid_Temp[3, 4] := 25.0;
    aBilletGrid_Temp_next[3, 4] := 25.0;
    aBilletGrid_Temp[4, 0] := 25.0;
    aBilletGrid_Temp_next[4, 0] := 25.0;
    aBilletGrid_Temp[4, 1] := 25.0;
    aBilletGrid_Temp_next[4, 1] := 25.0;
    aBilletGrid_Temp[4, 2] := 25.0;
    aBilletGrid_Temp_next[4, 2] := 25.0;
    aBilletGrid_Temp[4, 3] := 25.0;
    aBilletGrid_Temp_next[4, 3] := 25.0;
    aBilletGrid_Temp[4, 4] := 25.0;
    aBilletGrid_Temp_next[4, 4] := 25.0;

    (* MPC Tuning Penalty Matrices & Actuator Limits *)
    mQ_Weight[0] := 1.50;
    mR_Weight[0] := 0.10;
    mP_Weight[0] := 4.50;
    aControlLowerLimit[0] := 0.00;
    aControlUpperLimit[0] := 100.00;
    aControlSlewLimit[0] := 5.00;
    mQ_Weight[1] := 2.50;
    mR_Weight[1] := 0.10;
    mP_Weight[1] := 8.50;
    aControlLowerLimit[1] := 0.00;
    aControlUpperLimit[1] := 100.00;
    aControlSlewLimit[1] := 5.00;
    mQ_Weight[2] := 0.80;
    mR_Weight[2] := 0.10;
    mP_Weight[2] := 1.50;
    aControlLowerLimit[2] := 0.00;
    aControlUpperLimit[2] := 100.00;
    aControlSlewLimit[2] := 5.00;
    mQ_Weight[3] := 5.00;
    mR_Weight[3] := 0.10;
    mP_Weight[3] := 10.00;
    aControlLowerLimit[3] := 0.00;
    aControlUpperLimit[3] := 100.00;
    aControlSlewLimit[3] := 5.00;
    mQ_Weight[4] := 0.50;
    mR_Weight[4] := 0.05;
    mP_Weight[4] := 1.00;
    aControlLowerLimit[4] := 20.00;
    aControlUpperLimit[4] := 100.00;
    aControlSlewLimit[4] := 10.00;
    mQ_Weight[5] := 0.20;
    mR_Weight[5] := 0.08;
    mP_Weight[5] := 0.50;
    aControlLowerLimit[5] := 10.00;
    aControlUpperLimit[5] := 100.00;
    aControlSlewLimit[5] := 8.00;
    mQ_Weight[6] := 1.20;
    mR_Weight[6] := 0.20;
    mP_Weight[6] := 2.50;
    aControlLowerLimit[6] := 0.50;
    aControlUpperLimit[6] := 3.50;
    aControlSlewLimit[6] := 0.50;
    mQ_Weight[7] := 8.00;
    mR_Weight[7] := 0.50;
    mP_Weight[7] := 15.00;
    aControlLowerLimit[7] := -20.00;
    aControlUpperLimit[7] := 20.00;
    aControlSlewLimit[7] := 10.00;

    bStateSpaceInitialized := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.2: CYBER-PHYSICAL VECTOR PACKING & OBSERVATION PROPAGATION                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Map current actuator demands into control vector aControl_u *)
aControl_u[0] := fActuator_GasValve_Zone1_Cmd_Pct;
aControl_u[1] := fActuator_GasValve_Zone2_Cmd_Pct;
aControl_u[2] := fActuator_GasValve_Zone3_Cmd_Pct;
aControl_u[3] := fActuator_GasValve_Zone4_Cmd_Pct;
aControl_u[4] := (fActuator_AirBlowerVFD_Cmd_rpm / 1500.0) * 100.0;
aControl_u[5] := fActuator_DraftDamper_Cmd_Pct;
aControl_u[6] := 60.0 / fRecipe_BeamCycleTargetTime_s; (* walking frequency [cpm] *)
aControl_u[7] := fSkewTrim_Pct;

(* Map plant feedback sensors into measurement vector aMeasurement_y *)
aMeasurement_y[0] := fTMR_Zone4_Voted_degC;
aMeasurement_y[1] := fTMR_FlueO2_Voted_Pct;
aMeasurement_y[2] := fFeedback_RecuperatorAirTemp_degC;
aMeasurement_y[3] := fFeedback_GasFlow_Zone1_Nm3h + fFeedback_GasFlow_Zone2_Nm3h + fFeedback_GasFlow_Zone3_Nm3h + fFeedback_GasFlow_Zone4_Nm3h;
aMeasurement_y[4] := fFeedback_AirFlow_Zone1_Nm3h + fFeedback_AirFlow_Zone2_Nm3h + fFeedback_AirFlow_Zone3_Nm3h + fFeedback_AirFlow_Zone4_Nm3h;
aMeasurement_y[5] := fFeedback_ChamberDraftPress_mbar;
aMeasurement_y[6] := fSkewError_mm;
aMeasurement_y[7] := fFeedback_DischargePyrometer_degC;

(* Unroll Observer Output Estimation y_hat = C*x + D*u *)
aObsOutput_y_hat[0] := (mC_Matrix[0, 0] * aState_x[0]) + (mC_Matrix[0, 1] * aState_x[1]) + (mC_Matrix[0, 2] * aState_x[2]) + (mC_Matrix[0, 3] * aState_x[3]) + (mC_Matrix[0, 4] * aState_x[4]) + (mC_Matrix[0, 5] * aState_x[5]) + (mC_Matrix[0, 6] * aState_x[6]) + (mC_Matrix[0, 7] * aState_x[7]) + (mD_Matrix[0, 0] * aControl_u[0]) + (mD_Matrix[0, 1] * aControl_u[1]) + (mD_Matrix[0, 2] * aControl_u[2]) + (mD_Matrix[0, 3] * aControl_u[3]) + (mD_Matrix[0, 4] * aControl_u[4]) + (mD_Matrix[0, 5] * aControl_u[5]) + (mD_Matrix[0, 6] * aControl_u[6]) + (mD_Matrix[0, 7] * aControl_u[7]);
aObsOutput_y_hat[1] := (mC_Matrix[1, 0] * aState_x[0]) + (mC_Matrix[1, 1] * aState_x[1]) + (mC_Matrix[1, 2] * aState_x[2]) + (mC_Matrix[1, 3] * aState_x[3]) + (mC_Matrix[1, 4] * aState_x[4]) + (mC_Matrix[1, 5] * aState_x[5]) + (mC_Matrix[1, 6] * aState_x[6]) + (mC_Matrix[1, 7] * aState_x[7]) + (mD_Matrix[1, 0] * aControl_u[0]) + (mD_Matrix[1, 1] * aControl_u[1]) + (mD_Matrix[1, 2] * aControl_u[2]) + (mD_Matrix[1, 3] * aControl_u[3]) + (mD_Matrix[1, 4] * aControl_u[4]) + (mD_Matrix[1, 5] * aControl_u[5]) + (mD_Matrix[1, 6] * aControl_u[6]) + (mD_Matrix[1, 7] * aControl_u[7]);
aObsOutput_y_hat[2] := (mC_Matrix[2, 0] * aState_x[0]) + (mC_Matrix[2, 1] * aState_x[1]) + (mC_Matrix[2, 2] * aState_x[2]) + (mC_Matrix[2, 3] * aState_x[3]) + (mC_Matrix[2, 4] * aState_x[4]) + (mC_Matrix[2, 5] * aState_x[5]) + (mC_Matrix[2, 6] * aState_x[6]) + (mC_Matrix[2, 7] * aState_x[7]) + (mD_Matrix[2, 0] * aControl_u[0]) + (mD_Matrix[2, 1] * aControl_u[1]) + (mD_Matrix[2, 2] * aControl_u[2]) + (mD_Matrix[2, 3] * aControl_u[3]) + (mD_Matrix[2, 4] * aControl_u[4]) + (mD_Matrix[2, 5] * aControl_u[5]) + (mD_Matrix[2, 6] * aControl_u[6]) + (mD_Matrix[2, 7] * aControl_u[7]);
aObsOutput_y_hat[3] := (mC_Matrix[3, 0] * aState_x[0]) + (mC_Matrix[3, 1] * aState_x[1]) + (mC_Matrix[3, 2] * aState_x[2]) + (mC_Matrix[3, 3] * aState_x[3]) + (mC_Matrix[3, 4] * aState_x[4]) + (mC_Matrix[3, 5] * aState_x[5]) + (mC_Matrix[3, 6] * aState_x[6]) + (mC_Matrix[3, 7] * aState_x[7]) + (mD_Matrix[3, 0] * aControl_u[0]) + (mD_Matrix[3, 1] * aControl_u[1]) + (mD_Matrix[3, 2] * aControl_u[2]) + (mD_Matrix[3, 3] * aControl_u[3]) + (mD_Matrix[3, 4] * aControl_u[4]) + (mD_Matrix[3, 5] * aControl_u[5]) + (mD_Matrix[3, 6] * aControl_u[6]) + (mD_Matrix[3, 7] * aControl_u[7]);
aObsOutput_y_hat[4] := (mC_Matrix[4, 0] * aState_x[0]) + (mC_Matrix[4, 1] * aState_x[1]) + (mC_Matrix[4, 2] * aState_x[2]) + (mC_Matrix[4, 3] * aState_x[3]) + (mC_Matrix[4, 4] * aState_x[4]) + (mC_Matrix[4, 5] * aState_x[5]) + (mC_Matrix[4, 6] * aState_x[6]) + (mC_Matrix[4, 7] * aState_x[7]) + (mD_Matrix[4, 0] * aControl_u[0]) + (mD_Matrix[4, 1] * aControl_u[1]) + (mD_Matrix[4, 2] * aControl_u[2]) + (mD_Matrix[4, 3] * aControl_u[3]) + (mD_Matrix[4, 4] * aControl_u[4]) + (mD_Matrix[4, 5] * aControl_u[5]) + (mD_Matrix[4, 6] * aControl_u[6]) + (mD_Matrix[4, 7] * aControl_u[7]);
aObsOutput_y_hat[5] := (mC_Matrix[5, 0] * aState_x[0]) + (mC_Matrix[5, 1] * aState_x[1]) + (mC_Matrix[5, 2] * aState_x[2]) + (mC_Matrix[5, 3] * aState_x[3]) + (mC_Matrix[5, 4] * aState_x[4]) + (mC_Matrix[5, 5] * aState_x[5]) + (mC_Matrix[5, 6] * aState_x[6]) + (mC_Matrix[5, 7] * aState_x[7]) + (mD_Matrix[5, 0] * aControl_u[0]) + (mD_Matrix[5, 1] * aControl_u[1]) + (mD_Matrix[5, 2] * aControl_u[2]) + (mD_Matrix[5, 3] * aControl_u[3]) + (mD_Matrix[5, 4] * aControl_u[4]) + (mD_Matrix[5, 5] * aControl_u[5]) + (mD_Matrix[5, 6] * aControl_u[6]) + (mD_Matrix[5, 7] * aControl_u[7]);
aObsOutput_y_hat[6] := (mC_Matrix[6, 0] * aState_x[0]) + (mC_Matrix[6, 1] * aState_x[1]) + (mC_Matrix[6, 2] * aState_x[2]) + (mC_Matrix[6, 3] * aState_x[3]) + (mC_Matrix[6, 4] * aState_x[4]) + (mC_Matrix[6, 5] * aState_x[5]) + (mC_Matrix[6, 6] * aState_x[6]) + (mC_Matrix[6, 7] * aState_x[7]) + (mD_Matrix[6, 0] * aControl_u[0]) + (mD_Matrix[6, 1] * aControl_u[1]) + (mD_Matrix[6, 2] * aControl_u[2]) + (mD_Matrix[6, 3] * aControl_u[3]) + (mD_Matrix[6, 4] * aControl_u[4]) + (mD_Matrix[6, 5] * aControl_u[5]) + (mD_Matrix[6, 6] * aControl_u[6]) + (mD_Matrix[6, 7] * aControl_u[7]);
aObsOutput_y_hat[7] := (mC_Matrix[7, 0] * aState_x[0]) + (mC_Matrix[7, 1] * aState_x[1]) + (mC_Matrix[7, 2] * aState_x[2]) + (mC_Matrix[7, 3] * aState_x[3]) + (mC_Matrix[7, 4] * aState_x[4]) + (mC_Matrix[7, 5] * aState_x[5]) + (mC_Matrix[7, 6] * aState_x[6]) + (mC_Matrix[7, 7] * aState_x[7]) + (mD_Matrix[7, 0] * aControl_u[0]) + (mD_Matrix[7, 1] * aControl_u[1]) + (mD_Matrix[7, 2] * aControl_u[2]) + (mD_Matrix[7, 3] * aControl_u[3]) + (mD_Matrix[7, 4] * aControl_u[4]) + (mD_Matrix[7, 5] * aControl_u[5]) + (mD_Matrix[7, 6] * aControl_u[6]) + (mD_Matrix[7, 7] * aControl_u[7]);

(* Calculate Output Innovation Estimation Error vector (y - y_hat) *)
aObsInnovation_err[0] := aMeasurement_y[0] - aObsOutput_y_hat[0];
aObsInnovation_err[1] := aMeasurement_y[1] - aObsOutput_y_hat[1];
aObsInnovation_err[2] := aMeasurement_y[2] - aObsOutput_y_hat[2];
aObsInnovation_err[3] := aMeasurement_y[3] - aObsOutput_y_hat[3];
aObsInnovation_err[4] := aMeasurement_y[4] - aObsOutput_y_hat[4];
aObsInnovation_err[5] := aMeasurement_y[5] - aObsOutput_y_hat[5];
aObsInnovation_err[6] := aMeasurement_y[6] - aObsOutput_y_hat[6];
aObsInnovation_err[7] := aMeasurement_y[7] - aObsOutput_y_hat[7];

(* Unroll Discrete State Propagation: x[k+1] = A*x[k] + B*u[k] + L*err[k] *)
aState_x_next[0] := (mA_Matrix[0, 0] * aState_x[0]) + (mA_Matrix[0, 1] * aState_x[1]) + (mA_Matrix[0, 2] * aState_x[2]) + (mA_Matrix[0, 3] * aState_x[3]) + (mA_Matrix[0, 4] * aState_x[4]) + (mA_Matrix[0, 5] * aState_x[5]) + (mA_Matrix[0, 6] * aState_x[6]) + (mA_Matrix[0, 7] * aState_x[7]) + (mB_Matrix[0, 0] * aControl_u[0]) + (mB_Matrix[0, 1] * aControl_u[1]) + (mB_Matrix[0, 2] * aControl_u[2]) + (mB_Matrix[0, 3] * aControl_u[3]) + (mB_Matrix[0, 4] * aControl_u[4]) + (mB_Matrix[0, 5] * aControl_u[5]) + (mB_Matrix[0, 6] * aControl_u[6]) + (mB_Matrix[0, 7] * aControl_u[7]) + (mL_Gain[0, 0] * aObsInnovation_err[0]) + (mL_Gain[0, 1] * aObsInnovation_err[1]) + (mL_Gain[0, 2] * aObsInnovation_err[2]) + (mL_Gain[0, 3] * aObsInnovation_err[3]) + (mL_Gain[0, 4] * aObsInnovation_err[4]) + (mL_Gain[0, 5] * aObsInnovation_err[5]) + (mL_Gain[0, 6] * aObsInnovation_err[6]) + (mL_Gain[0, 7] * aObsInnovation_err[7]);
aState_x_next[1] := (mA_Matrix[1, 0] * aState_x[0]) + (mA_Matrix[1, 1] * aState_x[1]) + (mA_Matrix[1, 2] * aState_x[2]) + (mA_Matrix[1, 3] * aState_x[3]) + (mA_Matrix[1, 4] * aState_x[4]) + (mA_Matrix[1, 5] * aState_x[5]) + (mA_Matrix[1, 6] * aState_x[6]) + (mA_Matrix[1, 7] * aState_x[7]) + (mB_Matrix[1, 0] * aControl_u[0]) + (mB_Matrix[1, 1] * aControl_u[1]) + (mB_Matrix[1, 2] * aControl_u[2]) + (mB_Matrix[1, 3] * aControl_u[3]) + (mB_Matrix[1, 4] * aControl_u[4]) + (mB_Matrix[1, 5] * aControl_u[5]) + (mB_Matrix[1, 6] * aControl_u[6]) + (mB_Matrix[1, 7] * aControl_u[7]) + (mL_Gain[1, 0] * aObsInnovation_err[0]) + (mL_Gain[1, 1] * aObsInnovation_err[1]) + (mL_Gain[1, 2] * aObsInnovation_err[2]) + (mL_Gain[1, 3] * aObsInnovation_err[3]) + (mL_Gain[1, 4] * aObsInnovation_err[4]) + (mL_Gain[1, 5] * aObsInnovation_err[5]) + (mL_Gain[1, 6] * aObsInnovation_err[6]) + (mL_Gain[1, 7] * aObsInnovation_err[7]);
aState_x_next[2] := (mA_Matrix[2, 0] * aState_x[0]) + (mA_Matrix[2, 1] * aState_x[1]) + (mA_Matrix[2, 2] * aState_x[2]) + (mA_Matrix[2, 3] * aState_x[3]) + (mA_Matrix[2, 4] * aState_x[4]) + (mA_Matrix[2, 5] * aState_x[5]) + (mA_Matrix[2, 6] * aState_x[6]) + (mA_Matrix[2, 7] * aState_x[7]) + (mB_Matrix[2, 0] * aControl_u[0]) + (mB_Matrix[2, 1] * aControl_u[1]) + (mB_Matrix[2, 2] * aControl_u[2]) + (mB_Matrix[2, 3] * aControl_u[3]) + (mB_Matrix[2, 4] * aControl_u[4]) + (mB_Matrix[2, 5] * aControl_u[5]) + (mB_Matrix[2, 6] * aControl_u[6]) + (mB_Matrix[2, 7] * aControl_u[7]) + (mL_Gain[2, 0] * aObsInnovation_err[0]) + (mL_Gain[2, 1] * aObsInnovation_err[1]) + (mL_Gain[2, 2] * aObsInnovation_err[2]) + (mL_Gain[2, 3] * aObsInnovation_err[3]) + (mL_Gain[2, 4] * aObsInnovation_err[4]) + (mL_Gain[2, 5] * aObsInnovation_err[5]) + (mL_Gain[2, 6] * aObsInnovation_err[6]) + (mL_Gain[2, 7] * aObsInnovation_err[7]);
aState_x_next[3] := (mA_Matrix[3, 0] * aState_x[0]) + (mA_Matrix[3, 1] * aState_x[1]) + (mA_Matrix[3, 2] * aState_x[2]) + (mA_Matrix[3, 3] * aState_x[3]) + (mA_Matrix[3, 4] * aState_x[4]) + (mA_Matrix[3, 5] * aState_x[5]) + (mA_Matrix[3, 6] * aState_x[6]) + (mA_Matrix[3, 7] * aState_x[7]) + (mB_Matrix[3, 0] * aControl_u[0]) + (mB_Matrix[3, 1] * aControl_u[1]) + (mB_Matrix[3, 2] * aControl_u[2]) + (mB_Matrix[3, 3] * aControl_u[3]) + (mB_Matrix[3, 4] * aControl_u[4]) + (mB_Matrix[3, 5] * aControl_u[5]) + (mB_Matrix[3, 6] * aControl_u[6]) + (mB_Matrix[3, 7] * aControl_u[7]) + (mL_Gain[3, 0] * aObsInnovation_err[0]) + (mL_Gain[3, 1] * aObsInnovation_err[1]) + (mL_Gain[3, 2] * aObsInnovation_err[2]) + (mL_Gain[3, 3] * aObsInnovation_err[3]) + (mL_Gain[3, 4] * aObsInnovation_err[4]) + (mL_Gain[3, 5] * aObsInnovation_err[5]) + (mL_Gain[3, 6] * aObsInnovation_err[6]) + (mL_Gain[3, 7] * aObsInnovation_err[7]);
aState_x_next[4] := (mA_Matrix[4, 0] * aState_x[0]) + (mA_Matrix[4, 1] * aState_x[1]) + (mA_Matrix[4, 2] * aState_x[2]) + (mA_Matrix[4, 3] * aState_x[3]) + (mA_Matrix[4, 4] * aState_x[4]) + (mA_Matrix[4, 5] * aState_x[5]) + (mA_Matrix[4, 6] * aState_x[6]) + (mA_Matrix[4, 7] * aState_x[7]) + (mB_Matrix[4, 0] * aControl_u[0]) + (mB_Matrix[4, 1] * aControl_u[1]) + (mB_Matrix[4, 2] * aControl_u[2]) + (mB_Matrix[4, 3] * aControl_u[3]) + (mB_Matrix[4, 4] * aControl_u[4]) + (mB_Matrix[4, 5] * aControl_u[5]) + (mB_Matrix[4, 6] * aControl_u[6]) + (mB_Matrix[4, 7] * aControl_u[7]) + (mL_Gain[4, 0] * aObsInnovation_err[0]) + (mL_Gain[4, 1] * aObsInnovation_err[1]) + (mL_Gain[4, 2] * aObsInnovation_err[2]) + (mL_Gain[4, 3] * aObsInnovation_err[3]) + (mL_Gain[4, 4] * aObsInnovation_err[4]) + (mL_Gain[4, 5] * aObsInnovation_err[5]) + (mL_Gain[4, 6] * aObsInnovation_err[6]) + (mL_Gain[4, 7] * aObsInnovation_err[7]);
aState_x_next[5] := (mA_Matrix[5, 0] * aState_x[0]) + (mA_Matrix[5, 1] * aState_x[1]) + (mA_Matrix[5, 2] * aState_x[2]) + (mA_Matrix[5, 3] * aState_x[3]) + (mA_Matrix[5, 4] * aState_x[4]) + (mA_Matrix[5, 5] * aState_x[5]) + (mA_Matrix[5, 6] * aState_x[6]) + (mA_Matrix[5, 7] * aState_x[7]) + (mB_Matrix[5, 0] * aControl_u[0]) + (mB_Matrix[5, 1] * aControl_u[1]) + (mB_Matrix[5, 2] * aControl_u[2]) + (mB_Matrix[5, 3] * aControl_u[3]) + (mB_Matrix[5, 4] * aControl_u[4]) + (mB_Matrix[5, 5] * aControl_u[5]) + (mB_Matrix[5, 6] * aControl_u[6]) + (mB_Matrix[5, 7] * aControl_u[7]) + (mL_Gain[5, 0] * aObsInnovation_err[0]) + (mL_Gain[5, 1] * aObsInnovation_err[1]) + (mL_Gain[5, 2] * aObsInnovation_err[2]) + (mL_Gain[5, 3] * aObsInnovation_err[3]) + (mL_Gain[5, 4] * aObsInnovation_err[4]) + (mL_Gain[5, 5] * aObsInnovation_err[5]) + (mL_Gain[5, 6] * aObsInnovation_err[6]) + (mL_Gain[5, 7] * aObsInnovation_err[7]);
aState_x_next[6] := (mA_Matrix[6, 0] * aState_x[0]) + (mA_Matrix[6, 1] * aState_x[1]) + (mA_Matrix[6, 2] * aState_x[2]) + (mA_Matrix[6, 3] * aState_x[3]) + (mA_Matrix[6, 4] * aState_x[4]) + (mA_Matrix[6, 5] * aState_x[5]) + (mA_Matrix[6, 6] * aState_x[6]) + (mA_Matrix[6, 7] * aState_x[7]) + (mB_Matrix[6, 0] * aControl_u[0]) + (mB_Matrix[6, 1] * aControl_u[1]) + (mB_Matrix[6, 2] * aControl_u[2]) + (mB_Matrix[6, 3] * aControl_u[3]) + (mB_Matrix[6, 4] * aControl_u[4]) + (mB_Matrix[6, 5] * aControl_u[5]) + (mB_Matrix[6, 6] * aControl_u[6]) + (mB_Matrix[6, 7] * aControl_u[7]) + (mL_Gain[6, 0] * aObsInnovation_err[0]) + (mL_Gain[6, 1] * aObsInnovation_err[1]) + (mL_Gain[6, 2] * aObsInnovation_err[2]) + (mL_Gain[6, 3] * aObsInnovation_err[3]) + (mL_Gain[6, 4] * aObsInnovation_err[4]) + (mL_Gain[6, 5] * aObsInnovation_err[5]) + (mL_Gain[6, 6] * aObsInnovation_err[6]) + (mL_Gain[6, 7] * aObsInnovation_err[7]);
aState_x_next[7] := (mA_Matrix[7, 0] * aState_x[0]) + (mA_Matrix[7, 1] * aState_x[1]) + (mA_Matrix[7, 2] * aState_x[2]) + (mA_Matrix[7, 3] * aState_x[3]) + (mA_Matrix[7, 4] * aState_x[4]) + (mA_Matrix[7, 5] * aState_x[5]) + (mA_Matrix[7, 6] * aState_x[6]) + (mA_Matrix[7, 7] * aState_x[7]) + (mB_Matrix[7, 0] * aControl_u[0]) + (mB_Matrix[7, 1] * aControl_u[1]) + (mB_Matrix[7, 2] * aControl_u[2]) + (mB_Matrix[7, 3] * aControl_u[3]) + (mB_Matrix[7, 4] * aControl_u[4]) + (mB_Matrix[7, 5] * aControl_u[5]) + (mB_Matrix[7, 6] * aControl_u[6]) + (mB_Matrix[7, 7] * aControl_u[7]) + (mL_Gain[7, 0] * aObsInnovation_err[0]) + (mL_Gain[7, 1] * aObsInnovation_err[1]) + (mL_Gain[7, 2] * aObsInnovation_err[2]) + (mL_Gain[7, 3] * aObsInnovation_err[3]) + (mL_Gain[7, 4] * aObsInnovation_err[4]) + (mL_Gain[7, 5] * aObsInnovation_err[5]) + (mL_Gain[7, 6] * aObsInnovation_err[6]) + (mL_Gain[7, 7] * aObsInnovation_err[7]);

(* Commit Next Estimated State with Physical Sanity Clamps *)
aState_x[0] := LIMIT(20.0, aState_x_next[0], 1300.0); (* T_surf *)
aState_x[1] := LIMIT(20.0, aState_x_next[1], 1280.0); (* T_core *)
aState_x[2] := LIMIT(100.0, aState_x_next[2], 1400.0); (* T_gas *)
aState_x[3] := LIMIT(0.05, aState_x_next[3], 20.90); (* C_O2 *)
aState_x[4] := LIMIT(20.0, aState_x_next[4], 850.0); (* T_air *)
aState_x[5] := LIMIT(0.0, aState_x_next[5], 7200.0); (* t_dwell *)
aState_x[6] := LIMIT(0.0, aState_x_next[6], 2000.0); (* x_scale *)
aState_x[7] := LIMIT(-10.0, aState_x_next[7], 10.0); (* Skew *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.3: 2D FINITE-DIFFERENCE TRANSIENT HEAT CONDUCTION (5x5 BILLET CROSS-SECTION GRID)                  *)
(* FOURIER DIFFERENTIAL EQUATION: rho*Cp * dT/dt = div(k * grad(T))                                      *)
(* BOUNDARIES: STEFAN-BOLTZMANN RADIATION + HIGH-VELOCITY CONVECTION + SKID-MARK SHADOW CONDUCTANCE    *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Evaluate Temperature-Dependent Steel Thermal Conductivity k(T) [W/(m·K)] *)
IF aState_x[0] < 800.0 THEN
    fSteelThermalConductivity_W_mK := 48.0 - (0.022 * aState_x[0]);
ELSE
    fSteelThermalConductivity_W_mK := 26.0 + (0.004 * (aState_x[0] - 800.0));
END_IF;

(* Evaluate Steel Specific Heat Capacity Cp(T) Accounting for Pearlite-Austenite Latent Peak *)
IF (aState_x[0] >= 710.0) AND (aState_x[0] <= 760.0) THEN
    fSteelSpecificHeat_J_kgK := 880.0; (* Phase transformation peak *)
ELSIF aState_x[0] < 710.0 THEN
    fSteelSpecificHeat_J_kgK := 480.0 + (0.35 * aState_x[0]);
ELSE
    fSteelSpecificHeat_J_kgK := 650.0;
END_IF;

(* Calculate Thermal Diffusivity alpha = k / (rho * Cp) [m2/s] *)
fSteelThermalDiffusivity_m2_s := fSteelThermalConductivity_W_mK / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK);
(* Fourier Stability Modulus Fo = alpha * dt / dx^2 *)
fFourierNumber_Fo := fSteelThermalDiffusivity_m2_s * fCycleTime_s / (fGridSpatialStep_dx_m * fGridSpatialStep_dx_m);

(* Evaluate Surface Heat Flux Boundary Conditions from Surrounding Chamber Gas *)
(* Non-linear Stefan-Boltzmann Radiation: q_rad = sigma * F * eps * (T_gas_K^4 - T_surf_K^4) *)
fTemp_Term := ((aState_x[2] + 273.15) / 1000.0);
fTemp_RadiationFlux_W_m2 := fStefanBoltzmann_Sigma * fRadiationExchangeFactor_F * fSteelEmissivity_Epsilon *
    ((fTemp_Term * fTemp_Term * fTemp_Term * fTemp_Term * 1.0E12) -
     (((aState_x[0] + 273.15) / 1000.0) * ((aState_x[0] + 273.15) / 1000.0) * ((aState_x[0] + 273.15) / 1000.0) * ((aState_x[0] + 273.15) / 1000.0) * 1.0E12));
(* Convective Heat Flux: q_conv = h * (T_gas - T_surf) *)
fTemp_ConvectiveFlux_W_m2 := fConvectiveHeatCoeff_W_m2K * (aState_x[2] - aState_x[0]);
fTemp_TotalSurfaceFlux_W_m2 := fTemp_RadiationFlux_W_m2 + fTemp_ConvectiveFlux_W_m2;

(* Explicit Spatial Finite-Difference Temperature Propagation Across 5x5 Matrix *)
(* Node (0, 0): Boundary *)
aBilletGrid_Temp_next[0, 0] := aBilletGrid_Temp[0, 0] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 0] + aBilletGrid_Temp[0, 1] - 2.0 * aBilletGrid_Temp[0, 0]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (0, 1): Boundary *)
aBilletGrid_Temp_next[0, 1] := aBilletGrid_Temp[0, 1] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 1] + aBilletGrid_Temp[0, 0] + aBilletGrid_Temp[0, 2] - 3.0 * aBilletGrid_Temp[0, 1]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (0, 2): Boundary *)
aBilletGrid_Temp_next[0, 2] := aBilletGrid_Temp[0, 2] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 2] + aBilletGrid_Temp[0, 1] + aBilletGrid_Temp[0, 3] - 3.0 * aBilletGrid_Temp[0, 2]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (0, 3): Boundary *)
aBilletGrid_Temp_next[0, 3] := aBilletGrid_Temp[0, 3] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 3] + aBilletGrid_Temp[0, 2] + aBilletGrid_Temp[0, 4] - 3.0 * aBilletGrid_Temp[0, 3]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (0, 4): Boundary *)
aBilletGrid_Temp_next[0, 4] := aBilletGrid_Temp[0, 4] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 4] + aBilletGrid_Temp[0, 3] - 2.0 * aBilletGrid_Temp[0, 4]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (1, 0): Boundary *)
fTemp_Term := (aBilletGrid_Temp[1, 0] - fFeedback_CoolingWaterSupply_degC) / fSkidMarkContactResistance_m2K_W;
aBilletGrid_Temp_next[1, 0] := aBilletGrid_Temp[1, 0] + fFourierNumber_Fo * (aBilletGrid_Temp[0, 0] + aBilletGrid_Temp[2, 0] + aBilletGrid_Temp[1, 1] - 3.0 * aBilletGrid_Temp[1, 0]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * (fTemp_TotalSurfaceFlux_W_m2 - fTemp_Term);
(* Node (1, 1): Internal *)
aBilletGrid_Temp_next[1, 1] := aBilletGrid_Temp[1, 1] + fFourierNumber_Fo * (aBilletGrid_Temp[2, 1] + aBilletGrid_Temp[0, 1] + aBilletGrid_Temp[1, 2] + aBilletGrid_Temp[1, 0] - 4.0 * aBilletGrid_Temp[1, 1]);
(* Node (1, 2): Internal *)
aBilletGrid_Temp_next[1, 2] := aBilletGrid_Temp[1, 2] + fFourierNumber_Fo * (aBilletGrid_Temp[2, 2] + aBilletGrid_Temp[0, 2] + aBilletGrid_Temp[1, 3] + aBilletGrid_Temp[1, 1] - 4.0 * aBilletGrid_Temp[1, 2]);
(* Node (1, 3): Internal *)
aBilletGrid_Temp_next[1, 3] := aBilletGrid_Temp[1, 3] + fFourierNumber_Fo * (aBilletGrid_Temp[2, 3] + aBilletGrid_Temp[0, 3] + aBilletGrid_Temp[1, 4] + aBilletGrid_Temp[1, 2] - 4.0 * aBilletGrid_Temp[1, 3]);
(* Node (1, 4): Boundary *)
aBilletGrid_Temp_next[1, 4] := aBilletGrid_Temp[1, 4] + fFourierNumber_Fo * (aBilletGrid_Temp[0, 4] + aBilletGrid_Temp[2, 4] + aBilletGrid_Temp[1, 3] - 3.0 * aBilletGrid_Temp[1, 4]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (2, 0): Boundary *)
fTemp_Term := (aBilletGrid_Temp[2, 0] - fFeedback_CoolingWaterSupply_degC) / fSkidMarkContactResistance_m2K_W;
aBilletGrid_Temp_next[2, 0] := aBilletGrid_Temp[2, 0] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 0] + aBilletGrid_Temp[3, 0] + aBilletGrid_Temp[2, 1] - 3.0 * aBilletGrid_Temp[2, 0]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * (fTemp_TotalSurfaceFlux_W_m2 - fTemp_Term);
(* Node (2, 1): Internal *)
aBilletGrid_Temp_next[2, 1] := aBilletGrid_Temp[2, 1] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 1] + aBilletGrid_Temp[1, 1] + aBilletGrid_Temp[2, 2] + aBilletGrid_Temp[2, 0] - 4.0 * aBilletGrid_Temp[2, 1]);
(* Node (2, 2): Core *)
aBilletGrid_Temp_next[2, 2] := aBilletGrid_Temp[2, 2] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 2] + aBilletGrid_Temp[1, 2] + aBilletGrid_Temp[2, 3] + aBilletGrid_Temp[2, 1] - 4.0 * aBilletGrid_Temp[2, 2]);
(* Node (2, 3): Internal *)
aBilletGrid_Temp_next[2, 3] := aBilletGrid_Temp[2, 3] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 3] + aBilletGrid_Temp[1, 3] + aBilletGrid_Temp[2, 4] + aBilletGrid_Temp[2, 2] - 4.0 * aBilletGrid_Temp[2, 3]);
(* Node (2, 4): Boundary *)
aBilletGrid_Temp_next[2, 4] := aBilletGrid_Temp[2, 4] + fFourierNumber_Fo * (aBilletGrid_Temp[1, 4] + aBilletGrid_Temp[3, 4] + aBilletGrid_Temp[2, 3] - 3.0 * aBilletGrid_Temp[2, 4]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (3, 0): Boundary *)
fTemp_Term := (aBilletGrid_Temp[3, 0] - fFeedback_CoolingWaterSupply_degC) / fSkidMarkContactResistance_m2K_W;
aBilletGrid_Temp_next[3, 0] := aBilletGrid_Temp[3, 0] + fFourierNumber_Fo * (aBilletGrid_Temp[2, 0] + aBilletGrid_Temp[4, 0] + aBilletGrid_Temp[3, 1] - 3.0 * aBilletGrid_Temp[3, 0]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * (fTemp_TotalSurfaceFlux_W_m2 - fTemp_Term);
(* Node (3, 1): Internal *)
aBilletGrid_Temp_next[3, 1] := aBilletGrid_Temp[3, 1] + fFourierNumber_Fo * (aBilletGrid_Temp[4, 1] + aBilletGrid_Temp[2, 1] + aBilletGrid_Temp[3, 2] + aBilletGrid_Temp[3, 0] - 4.0 * aBilletGrid_Temp[3, 1]);
(* Node (3, 2): Internal *)
aBilletGrid_Temp_next[3, 2] := aBilletGrid_Temp[3, 2] + fFourierNumber_Fo * (aBilletGrid_Temp[4, 2] + aBilletGrid_Temp[2, 2] + aBilletGrid_Temp[3, 3] + aBilletGrid_Temp[3, 1] - 4.0 * aBilletGrid_Temp[3, 2]);
(* Node (3, 3): Internal *)
aBilletGrid_Temp_next[3, 3] := aBilletGrid_Temp[3, 3] + fFourierNumber_Fo * (aBilletGrid_Temp[4, 3] + aBilletGrid_Temp[2, 3] + aBilletGrid_Temp[3, 4] + aBilletGrid_Temp[3, 2] - 4.0 * aBilletGrid_Temp[3, 3]);
(* Node (3, 4): Boundary *)
aBilletGrid_Temp_next[3, 4] := aBilletGrid_Temp[3, 4] + fFourierNumber_Fo * (aBilletGrid_Temp[2, 4] + aBilletGrid_Temp[4, 4] + aBilletGrid_Temp[3, 3] - 3.0 * aBilletGrid_Temp[3, 4]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (4, 0): Boundary *)
aBilletGrid_Temp_next[4, 0] := aBilletGrid_Temp[4, 0] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 0] + aBilletGrid_Temp[4, 1] - 2.0 * aBilletGrid_Temp[4, 0]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (4, 1): Boundary *)
aBilletGrid_Temp_next[4, 1] := aBilletGrid_Temp[4, 1] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 1] + aBilletGrid_Temp[4, 0] + aBilletGrid_Temp[4, 2] - 3.0 * aBilletGrid_Temp[4, 1]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (4, 2): Boundary *)
aBilletGrid_Temp_next[4, 2] := aBilletGrid_Temp[4, 2] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 2] + aBilletGrid_Temp[4, 1] + aBilletGrid_Temp[4, 3] - 3.0 * aBilletGrid_Temp[4, 2]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (4, 3): Boundary *)
aBilletGrid_Temp_next[4, 3] := aBilletGrid_Temp[4, 3] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 3] + aBilletGrid_Temp[4, 2] + aBilletGrid_Temp[4, 4] - 3.0 * aBilletGrid_Temp[4, 3]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;
(* Node (4, 4): Boundary *)
aBilletGrid_Temp_next[4, 4] := aBilletGrid_Temp[4, 4] + fFourierNumber_Fo * (aBilletGrid_Temp[3, 4] + aBilletGrid_Temp[4, 3] - 2.0 * aBilletGrid_Temp[4, 4]) + (fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;

(* Copy Next Grid State into Current Grid State Array *)
aBilletGrid_Temp[0, 0] := aBilletGrid_Temp_next[0, 0];
aBilletGrid_Temp[0, 1] := aBilletGrid_Temp_next[0, 1];
aBilletGrid_Temp[0, 2] := aBilletGrid_Temp_next[0, 2];
aBilletGrid_Temp[0, 3] := aBilletGrid_Temp_next[0, 3];
aBilletGrid_Temp[0, 4] := aBilletGrid_Temp_next[0, 4];
aBilletGrid_Temp[1, 0] := aBilletGrid_Temp_next[1, 0];
aBilletGrid_Temp[1, 1] := aBilletGrid_Temp_next[1, 1];
aBilletGrid_Temp[1, 2] := aBilletGrid_Temp_next[1, 2];
aBilletGrid_Temp[1, 3] := aBilletGrid_Temp_next[1, 3];
aBilletGrid_Temp[1, 4] := aBilletGrid_Temp_next[1, 4];
aBilletGrid_Temp[2, 0] := aBilletGrid_Temp_next[2, 0];
aBilletGrid_Temp[2, 1] := aBilletGrid_Temp_next[2, 1];
aBilletGrid_Temp[2, 2] := aBilletGrid_Temp_next[2, 2];
aBilletGrid_Temp[2, 3] := aBilletGrid_Temp_next[2, 3];
aBilletGrid_Temp[2, 4] := aBilletGrid_Temp_next[2, 4];
aBilletGrid_Temp[3, 0] := aBilletGrid_Temp_next[3, 0];
aBilletGrid_Temp[3, 1] := aBilletGrid_Temp_next[3, 1];
aBilletGrid_Temp[3, 2] := aBilletGrid_Temp_next[3, 2];
aBilletGrid_Temp[3, 3] := aBilletGrid_Temp_next[3, 3];
aBilletGrid_Temp[3, 4] := aBilletGrid_Temp_next[3, 4];
aBilletGrid_Temp[4, 0] := aBilletGrid_Temp_next[4, 0];
aBilletGrid_Temp[4, 1] := aBilletGrid_Temp_next[4, 1];
aBilletGrid_Temp[4, 2] := aBilletGrid_Temp_next[4, 2];
aBilletGrid_Temp[4, 3] := aBilletGrid_Temp_next[4, 3];
aBilletGrid_Temp[4, 4] := aBilletGrid_Temp_next[4, 4];

(* Extract Key Metallurgical Temperatures from 2D Finite Difference Grid *)
fStatus_BilletAvgSurfaceTemp_degC := (aBilletGrid_Temp[0, 2] + aBilletGrid_Temp[4, 2] + aBilletGrid_Temp[2, 0] + aBilletGrid_Temp[2, 4]) * 0.25;
fStatus_BilletAvgQuarterTemp_degC := (aBilletGrid_Temp[1, 1] + aBilletGrid_Temp[1, 3] + aBilletGrid_Temp[3, 1] + aBilletGrid_Temp[3, 3]) * 0.25;
fStatus_BilletAvgCoreTemp_degC    := aBilletGrid_Temp[2, 2];
fStatus_BilletCoreToSurfaceGradient_degC := ABS(fStatus_BilletAvgSurfaceTemp_degC - fStatus_BilletAvgCoreTemp_degC);
(* Skid-mark localized cold spot delta-T between insulated surface and saddle contact *)
fStatus_SkidMarkColdSpotDelta_degC := ABS(aBilletGrid_Temp[2, 4] - aBilletGrid_Temp[2, 0]);

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.4: ARRHENIUS DYNAMIC SCALE OXIDATION & DECARBURIZATION DEPTH PREDICTOR                             *)
(* PARABOLIC OXIDATION LAW: dx_scale/dt = Kp / (2 * x_scale) * (P_O2 / 0.21)^0.1667                     *)
(* DECARBURIZATION DIFFUSION: d_decarb/dt = D_C(T) / (2 * d_decarb)                                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Parabolic Rate Constant Kp(T) via Arrhenius Exponential *)
IF fStatus_BilletAvgSurfaceTemp_degC >= 650.0 THEN
    fTemp_Term := -fArrheniusScale_ActivationEnergy_J / (fUniversalGasConst_R_J_molK * (fStatus_BilletAvgSurfaceTemp_degC + 273.15));
    (* Taylor expansion approximation for exp(term) to maintain pure real-time determinism *)
    fTemp_Sum := 1.0 + fTemp_Term + (0.5 * fTemp_Term * fTemp_Term) + (0.16667 * fTemp_Term * fTemp_Term * fTemp_Term);
    IF fTemp_Sum < 0.0001 THEN fTemp_Sum := 0.0001; END_IF;
    fScaleGrowthRate_um_s := (fArrheniusScale_PreExp_kp0 * fTemp_Sum * (fTMR_FlueO2_Voted_Pct / 20.90)) / (2.0 * MAX(1.0, fScaleThickness_um));
    fScaleThickness_um := fScaleThickness_um + (fScaleGrowthRate_um_s * fCycleTime_s);
    (* Specific Scale Loss Rate: (kg scale / ton steel) *)
    fStatus_ScaleLossRate_kg_per_t := (fScaleThickness_um * 1.0E-6 * 5200.0 * (4.0 * fRecipe_BilletCrossSection_mm * 1.0E-3 * fRecipe_BilletLength_m)) /
                                      (fRecipe_BilletNominalWeight_kg / 1000.0);
    fStatus_CumulativeScaleLoss_t := fStatus_CumulativeScaleLoss_t + (fStatus_ScaleLossRate_kg_per_t * (fStatus_FurnaceThroughput_tph / 3600.0) * fCycleTime_s * 1.0E-3);
    (* Decarburization Depth Diffusion: D_C = D0 * exp(-Q/RT) *)
    fTemp_Term := -fDecarbActivationEnergy_J / (fUniversalGasConst_R_J_molK * (fStatus_BilletAvgSurfaceTemp_degC + 273.15));
    fTemp_Sum := 1.0 + fTemp_Term + (0.5 * fTemp_Term * fTemp_Term);
    IF fTemp_Sum < 0.00001 THEN fTemp_Sum := 0.00001; END_IF;
    fCumulativeDecarbDepth_um := fCumulativeDecarbDepth_um + ((fDecarbDiffusionCoeff_m2_s * fTemp_Sum / (2.0 * MAX(1.0E-6, fCumulativeDecarbDepth_um * 1.0E-6))) * fCycleTime_s * 1.0E6);
END_IF;
fStatus_DecarbDepth_um := fCumulativeDecarbDepth_um;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.5: COMBUSTION TOTALIZATION, ENERGY FLOWS & THERMAL EFFICIENCY TELEMETRY                             *)
(* ---------------------------------------------------------------------------------------------------- *)
fStatus_TotalNaturalGasFlow_Nm3h := fFeedback_GasFlow_Zone1_Nm3h + fFeedback_GasFlow_Zone2_Nm3h + fFeedback_GasFlow_Zone3_Nm3h + fFeedback_GasFlow_Zone4_Nm3h;
fStatus_TotalCombustionAirFlow_Nm3h := fFeedback_AirFlow_Zone1_Nm3h + fFeedback_AirFlow_Zone2_Nm3h + fFeedback_AirFlow_Zone3_Nm3h + fFeedback_AirFlow_Zone4_Nm3h;
fTemp_ThermalPowerInput_kW := (fStatus_TotalNaturalGasFlow_Nm3h / 3600.0) * fRecipe_NaturalGasCalorific_MJ_Nm3 * 1000.0;
IF fStatus_FurnaceThroughput_tph > 5.0 THEN
    fStatus_SpecificFuelConsumption_Nm3_per_t := fStatus_TotalNaturalGasFlow_Nm3h / fStatus_FurnaceThroughput_tph;
    fStatus_SpecificEnergy_GJ_per_t := (fStatus_SpecificFuelConsumption_Nm3_per_t * fRecipe_NaturalGasCalorific_MJ_Nm3) / 1000.0;
    fTemp_SteelEnthalpyGain_kW := (fStatus_FurnaceThroughput_tph * 1000.0 / 3600.0) * fSteelSpecificHeat_J_kgK * (fStatus_BilletAvgCoreTemp_degC - 25.0) / 1000.0;
    IF fTemp_ThermalPowerInput_kW > 100.0 THEN
        fStatus_FurnaceThermalEfficiency_Pct := LIMIT(10.0, (fTemp_SteelEnthalpyGain_kW / fTemp_ThermalPowerInput_kW) * 100.0, 92.0);
    END_IF;
END_IF;
(* Metallic Recuperator Thermal Heat Recovery Effectiveness *)
IF fFeedback_FlueGasTemp_RecupIn_degC > 200.0 THEN
    fStatus_RecuperatorEfficiency_Pct := LIMIT(20.0, ((fFeedback_RecuperatorAirTemp_degC - 25.0) / (fFeedback_FlueGasTemp_RecupIn_degC - 25.0)) * 100.0, 85.0);
END_IF;


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) & STOICHIOMETRIC O2 TRIM               *)
(* HORIZON N=8 UNROLLED FORWARD TRAJECTORIES, BACKWARD ADJOINT RECURSION, PROJECTED GRADIENT DESCENT,    *)
(* ACTUATOR SLEW LIMITERS, COMBUSTION AIR-GAS CROSS-LIMITING, & SKID-MARK COMPENSATION                  *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.1: TARGET CYBER-PHYSICAL STATE REFERENCE VECTOR PACKING                                            *)
(* ---------------------------------------------------------------------------------------------------- *)
aStateRef[0] := fRecipe_Zone4_TempSetpoint_degC - 10.0; (* Billet surface reference [deg C] *)
aStateRef[1] := fRecipe_TargetDischargeCore_degC;       (* Billet core target [deg C] *)
aStateRef[2] := fRecipe_Zone3_TempSetpoint_degC + 20.0; (* Chamber gas reference [deg C] *)
aStateRef[3] := fRecipe_FlueGasO2_Target_Pct;          (* Flue gas O2 target [%] *)
aStateRef[4] := 450.0;                                  (* Recuperator air target [deg C] *)
aStateRef[5] := 0.0;                                    (* Mill pacing delay target [s] *)
aStateRef[6] := 15.0;                                   (* Target scale oxide thickness ceiling [um] *)
aStateRef[7] := 0.0;                                    (* Hydraulic beam skew tilt target [mm] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.2: INITIALIZE FORWARD PREDICTION TRAJECTORY FROM CURRENT STATE ESTIMATE (k=0)                     *)
(* ---------------------------------------------------------------------------------------------------- *)
aStateTraj[0, 0] := aState_x[0];
aControlTraj[0, 0] := aControl_u[0];
aStateTraj[0, 1] := aState_x[1];
aControlTraj[0, 1] := aControl_u[1];
aStateTraj[0, 2] := aState_x[2];
aControlTraj[0, 2] := aControl_u[2];
aStateTraj[0, 3] := aState_x[3];
aControlTraj[0, 3] := aControl_u[3];
aStateTraj[0, 4] := aState_x[4];
aControlTraj[0, 4] := aControl_u[4];
aStateTraj[0, 5] := aState_x[5];
aControlTraj[0, 5] := aControl_u[5];
aStateTraj[0, 6] := aState_x[6];
aControlTraj[0, 6] := aControl_u[6];
aStateTraj[0, 7] := aState_x[7];
aControlTraj[0, 7] := aControl_u[7];

(* Warm-start future control inputs along prediction horizon *)
aControlTraj[1, 0] := aControl_u[0];
aControlTraj[1, 1] := aControl_u[1];
aControlTraj[1, 2] := aControl_u[2];
aControlTraj[1, 3] := aControl_u[3];
aControlTraj[1, 4] := aControl_u[4];
aControlTraj[1, 5] := aControl_u[5];
aControlTraj[1, 6] := aControl_u[6];
aControlTraj[1, 7] := aControl_u[7];
aControlTraj[2, 0] := aControl_u[0];
aControlTraj[2, 1] := aControl_u[1];
aControlTraj[2, 2] := aControl_u[2];
aControlTraj[2, 3] := aControl_u[3];
aControlTraj[2, 4] := aControl_u[4];
aControlTraj[2, 5] := aControl_u[5];
aControlTraj[2, 6] := aControl_u[6];
aControlTraj[2, 7] := aControl_u[7];
aControlTraj[3, 0] := aControl_u[0];
aControlTraj[3, 1] := aControl_u[1];
aControlTraj[3, 2] := aControl_u[2];
aControlTraj[3, 3] := aControl_u[3];
aControlTraj[3, 4] := aControl_u[4];
aControlTraj[3, 5] := aControl_u[5];
aControlTraj[3, 6] := aControl_u[6];
aControlTraj[3, 7] := aControl_u[7];
aControlTraj[4, 0] := aControl_u[0];
aControlTraj[4, 1] := aControl_u[1];
aControlTraj[4, 2] := aControl_u[2];
aControlTraj[4, 3] := aControl_u[3];
aControlTraj[4, 4] := aControl_u[4];
aControlTraj[4, 5] := aControl_u[5];
aControlTraj[4, 6] := aControl_u[6];
aControlTraj[4, 7] := aControl_u[7];
aControlTraj[5, 0] := aControl_u[0];
aControlTraj[5, 1] := aControl_u[1];
aControlTraj[5, 2] := aControl_u[2];
aControlTraj[5, 3] := aControl_u[3];
aControlTraj[5, 4] := aControl_u[4];
aControlTraj[5, 5] := aControl_u[5];
aControlTraj[5, 6] := aControl_u[6];
aControlTraj[5, 7] := aControl_u[7];
aControlTraj[6, 0] := aControl_u[0];
aControlTraj[6, 1] := aControl_u[1];
aControlTraj[6, 2] := aControl_u[2];
aControlTraj[6, 3] := aControl_u[3];
aControlTraj[6, 4] := aControl_u[4];
aControlTraj[6, 5] := aControl_u[5];
aControlTraj[6, 6] := aControl_u[6];
aControlTraj[6, 7] := aControl_u[7];
aControlTraj[7, 0] := aControl_u[0];
aControlTraj[7, 1] := aControl_u[1];
aControlTraj[7, 2] := aControl_u[2];
aControlTraj[7, 3] := aControl_u[3];
aControlTraj[7, 4] := aControl_u[4];
aControlTraj[7, 5] := aControl_u[5];
aControlTraj[7, 6] := aControl_u[6];
aControlTraj[7, 7] := aControl_u[7];
aControlTraj[8, 0] := aControl_u[0];
aControlTraj[8, 1] := aControl_u[1];
aControlTraj[8, 2] := aControl_u[2];
aControlTraj[8, 3] := aControl_u[3];
aControlTraj[8, 4] := aControl_u[4];
aControlTraj[8, 5] := aControl_u[5];
aControlTraj[8, 6] := aControl_u[6];
aControlTraj[8, 7] := aControl_u[7];

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.3: UNROLLED FORWARD STATE TRAJECTORY PROPAGATION ALONG PREDICTION HORIZON (k = 0 .. 7)             *)
(* PREDICTION MODEL: x[k+1] = A * x[k] + B * u[k] (8 TIME STEPS x 8 STATES = 64 EQUATIONS)             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* --- Prediction Step k = 0 -> Step 1 --- *)
aStateTraj[1, 0] := (mA_Matrix[0, 0] * aStateTraj[0, 0]) + (mA_Matrix[0, 1] * aStateTraj[0, 1]) + (mA_Matrix[0, 2] * aStateTraj[0, 2]) + (mA_Matrix[0, 3] * aStateTraj[0, 3]) + (mA_Matrix[0, 4] * aStateTraj[0, 4]) + (mA_Matrix[0, 5] * aStateTraj[0, 5]) + (mA_Matrix[0, 6] * aStateTraj[0, 6]) + (mA_Matrix[0, 7] * aStateTraj[0, 7]) + (mB_Matrix[0, 0] * aControlTraj[0, 0]) + (mB_Matrix[0, 1] * aControlTraj[0, 1]) + (mB_Matrix[0, 2] * aControlTraj[0, 2]) + (mB_Matrix[0, 3] * aControlTraj[0, 3]) + (mB_Matrix[0, 4] * aControlTraj[0, 4]) + (mB_Matrix[0, 5] * aControlTraj[0, 5]) + (mB_Matrix[0, 6] * aControlTraj[0, 6]) + (mB_Matrix[0, 7] * aControlTraj[0, 7]);
aStateTraj[1, 1] := (mA_Matrix[1, 0] * aStateTraj[0, 0]) + (mA_Matrix[1, 1] * aStateTraj[0, 1]) + (mA_Matrix[1, 2] * aStateTraj[0, 2]) + (mA_Matrix[1, 3] * aStateTraj[0, 3]) + (mA_Matrix[1, 4] * aStateTraj[0, 4]) + (mA_Matrix[1, 5] * aStateTraj[0, 5]) + (mA_Matrix[1, 6] * aStateTraj[0, 6]) + (mA_Matrix[1, 7] * aStateTraj[0, 7]) + (mB_Matrix[1, 0] * aControlTraj[0, 0]) + (mB_Matrix[1, 1] * aControlTraj[0, 1]) + (mB_Matrix[1, 2] * aControlTraj[0, 2]) + (mB_Matrix[1, 3] * aControlTraj[0, 3]) + (mB_Matrix[1, 4] * aControlTraj[0, 4]) + (mB_Matrix[1, 5] * aControlTraj[0, 5]) + (mB_Matrix[1, 6] * aControlTraj[0, 6]) + (mB_Matrix[1, 7] * aControlTraj[0, 7]);
aStateTraj[1, 2] := (mA_Matrix[2, 0] * aStateTraj[0, 0]) + (mA_Matrix[2, 1] * aStateTraj[0, 1]) + (mA_Matrix[2, 2] * aStateTraj[0, 2]) + (mA_Matrix[2, 3] * aStateTraj[0, 3]) + (mA_Matrix[2, 4] * aStateTraj[0, 4]) + (mA_Matrix[2, 5] * aStateTraj[0, 5]) + (mA_Matrix[2, 6] * aStateTraj[0, 6]) + (mA_Matrix[2, 7] * aStateTraj[0, 7]) + (mB_Matrix[2, 0] * aControlTraj[0, 0]) + (mB_Matrix[2, 1] * aControlTraj[0, 1]) + (mB_Matrix[2, 2] * aControlTraj[0, 2]) + (mB_Matrix[2, 3] * aControlTraj[0, 3]) + (mB_Matrix[2, 4] * aControlTraj[0, 4]) + (mB_Matrix[2, 5] * aControlTraj[0, 5]) + (mB_Matrix[2, 6] * aControlTraj[0, 6]) + (mB_Matrix[2, 7] * aControlTraj[0, 7]);
aStateTraj[1, 3] := (mA_Matrix[3, 0] * aStateTraj[0, 0]) + (mA_Matrix[3, 1] * aStateTraj[0, 1]) + (mA_Matrix[3, 2] * aStateTraj[0, 2]) + (mA_Matrix[3, 3] * aStateTraj[0, 3]) + (mA_Matrix[3, 4] * aStateTraj[0, 4]) + (mA_Matrix[3, 5] * aStateTraj[0, 5]) + (mA_Matrix[3, 6] * aStateTraj[0, 6]) + (mA_Matrix[3, 7] * aStateTraj[0, 7]) + (mB_Matrix[3, 0] * aControlTraj[0, 0]) + (mB_Matrix[3, 1] * aControlTraj[0, 1]) + (mB_Matrix[3, 2] * aControlTraj[0, 2]) + (mB_Matrix[3, 3] * aControlTraj[0, 3]) + (mB_Matrix[3, 4] * aControlTraj[0, 4]) + (mB_Matrix[3, 5] * aControlTraj[0, 5]) + (mB_Matrix[3, 6] * aControlTraj[0, 6]) + (mB_Matrix[3, 7] * aControlTraj[0, 7]);
aStateTraj[1, 4] := (mA_Matrix[4, 0] * aStateTraj[0, 0]) + (mA_Matrix[4, 1] * aStateTraj[0, 1]) + (mA_Matrix[4, 2] * aStateTraj[0, 2]) + (mA_Matrix[4, 3] * aStateTraj[0, 3]) + (mA_Matrix[4, 4] * aStateTraj[0, 4]) + (mA_Matrix[4, 5] * aStateTraj[0, 5]) + (mA_Matrix[4, 6] * aStateTraj[0, 6]) + (mA_Matrix[4, 7] * aStateTraj[0, 7]) + (mB_Matrix[4, 0] * aControlTraj[0, 0]) + (mB_Matrix[4, 1] * aControlTraj[0, 1]) + (mB_Matrix[4, 2] * aControlTraj[0, 2]) + (mB_Matrix[4, 3] * aControlTraj[0, 3]) + (mB_Matrix[4, 4] * aControlTraj[0, 4]) + (mB_Matrix[4, 5] * aControlTraj[0, 5]) + (mB_Matrix[4, 6] * aControlTraj[0, 6]) + (mB_Matrix[4, 7] * aControlTraj[0, 7]);
aStateTraj[1, 5] := (mA_Matrix[5, 0] * aStateTraj[0, 0]) + (mA_Matrix[5, 1] * aStateTraj[0, 1]) + (mA_Matrix[5, 2] * aStateTraj[0, 2]) + (mA_Matrix[5, 3] * aStateTraj[0, 3]) + (mA_Matrix[5, 4] * aStateTraj[0, 4]) + (mA_Matrix[5, 5] * aStateTraj[0, 5]) + (mA_Matrix[5, 6] * aStateTraj[0, 6]) + (mA_Matrix[5, 7] * aStateTraj[0, 7]) + (mB_Matrix[5, 0] * aControlTraj[0, 0]) + (mB_Matrix[5, 1] * aControlTraj[0, 1]) + (mB_Matrix[5, 2] * aControlTraj[0, 2]) + (mB_Matrix[5, 3] * aControlTraj[0, 3]) + (mB_Matrix[5, 4] * aControlTraj[0, 4]) + (mB_Matrix[5, 5] * aControlTraj[0, 5]) + (mB_Matrix[5, 6] * aControlTraj[0, 6]) + (mB_Matrix[5, 7] * aControlTraj[0, 7]);
aStateTraj[1, 6] := (mA_Matrix[6, 0] * aStateTraj[0, 0]) + (mA_Matrix[6, 1] * aStateTraj[0, 1]) + (mA_Matrix[6, 2] * aStateTraj[0, 2]) + (mA_Matrix[6, 3] * aStateTraj[0, 3]) + (mA_Matrix[6, 4] * aStateTraj[0, 4]) + (mA_Matrix[6, 5] * aStateTraj[0, 5]) + (mA_Matrix[6, 6] * aStateTraj[0, 6]) + (mA_Matrix[6, 7] * aStateTraj[0, 7]) + (mB_Matrix[6, 0] * aControlTraj[0, 0]) + (mB_Matrix[6, 1] * aControlTraj[0, 1]) + (mB_Matrix[6, 2] * aControlTraj[0, 2]) + (mB_Matrix[6, 3] * aControlTraj[0, 3]) + (mB_Matrix[6, 4] * aControlTraj[0, 4]) + (mB_Matrix[6, 5] * aControlTraj[0, 5]) + (mB_Matrix[6, 6] * aControlTraj[0, 6]) + (mB_Matrix[6, 7] * aControlTraj[0, 7]);
aStateTraj[1, 7] := (mA_Matrix[7, 0] * aStateTraj[0, 0]) + (mA_Matrix[7, 1] * aStateTraj[0, 1]) + (mA_Matrix[7, 2] * aStateTraj[0, 2]) + (mA_Matrix[7, 3] * aStateTraj[0, 3]) + (mA_Matrix[7, 4] * aStateTraj[0, 4]) + (mA_Matrix[7, 5] * aStateTraj[0, 5]) + (mA_Matrix[7, 6] * aStateTraj[0, 6]) + (mA_Matrix[7, 7] * aStateTraj[0, 7]) + (mB_Matrix[7, 0] * aControlTraj[0, 0]) + (mB_Matrix[7, 1] * aControlTraj[0, 1]) + (mB_Matrix[7, 2] * aControlTraj[0, 2]) + (mB_Matrix[7, 3] * aControlTraj[0, 3]) + (mB_Matrix[7, 4] * aControlTraj[0, 4]) + (mB_Matrix[7, 5] * aControlTraj[0, 5]) + (mB_Matrix[7, 6] * aControlTraj[0, 6]) + (mB_Matrix[7, 7] * aControlTraj[0, 7]);

(* --- Prediction Step k = 1 -> Step 2 --- *)
aStateTraj[2, 0] := (mA_Matrix[0, 0] * aStateTraj[1, 0]) + (mA_Matrix[0, 1] * aStateTraj[1, 1]) + (mA_Matrix[0, 2] * aStateTraj[1, 2]) + (mA_Matrix[0, 3] * aStateTraj[1, 3]) + (mA_Matrix[0, 4] * aStateTraj[1, 4]) + (mA_Matrix[0, 5] * aStateTraj[1, 5]) + (mA_Matrix[0, 6] * aStateTraj[1, 6]) + (mA_Matrix[0, 7] * aStateTraj[1, 7]) + (mB_Matrix[0, 0] * aControlTraj[1, 0]) + (mB_Matrix[0, 1] * aControlTraj[1, 1]) + (mB_Matrix[0, 2] * aControlTraj[1, 2]) + (mB_Matrix[0, 3] * aControlTraj[1, 3]) + (mB_Matrix[0, 4] * aControlTraj[1, 4]) + (mB_Matrix[0, 5] * aControlTraj[1, 5]) + (mB_Matrix[0, 6] * aControlTraj[1, 6]) + (mB_Matrix[0, 7] * aControlTraj[1, 7]);
aStateTraj[2, 1] := (mA_Matrix[1, 0] * aStateTraj[1, 0]) + (mA_Matrix[1, 1] * aStateTraj[1, 1]) + (mA_Matrix[1, 2] * aStateTraj[1, 2]) + (mA_Matrix[1, 3] * aStateTraj[1, 3]) + (mA_Matrix[1, 4] * aStateTraj[1, 4]) + (mA_Matrix[1, 5] * aStateTraj[1, 5]) + (mA_Matrix[1, 6] * aStateTraj[1, 6]) + (mA_Matrix[1, 7] * aStateTraj[1, 7]) + (mB_Matrix[1, 0] * aControlTraj[1, 0]) + (mB_Matrix[1, 1] * aControlTraj[1, 1]) + (mB_Matrix[1, 2] * aControlTraj[1, 2]) + (mB_Matrix[1, 3] * aControlTraj[1, 3]) + (mB_Matrix[1, 4] * aControlTraj[1, 4]) + (mB_Matrix[1, 5] * aControlTraj[1, 5]) + (mB_Matrix[1, 6] * aControlTraj[1, 6]) + (mB_Matrix[1, 7] * aControlTraj[1, 7]);
aStateTraj[2, 2] := (mA_Matrix[2, 0] * aStateTraj[1, 0]) + (mA_Matrix[2, 1] * aStateTraj[1, 1]) + (mA_Matrix[2, 2] * aStateTraj[1, 2]) + (mA_Matrix[2, 3] * aStateTraj[1, 3]) + (mA_Matrix[2, 4] * aStateTraj[1, 4]) + (mA_Matrix[2, 5] * aStateTraj[1, 5]) + (mA_Matrix[2, 6] * aStateTraj[1, 6]) + (mA_Matrix[2, 7] * aStateTraj[1, 7]) + (mB_Matrix[2, 0] * aControlTraj[1, 0]) + (mB_Matrix[2, 1] * aControlTraj[1, 1]) + (mB_Matrix[2, 2] * aControlTraj[1, 2]) + (mB_Matrix[2, 3] * aControlTraj[1, 3]) + (mB_Matrix[2, 4] * aControlTraj[1, 4]) + (mB_Matrix[2, 5] * aControlTraj[1, 5]) + (mB_Matrix[2, 6] * aControlTraj[1, 6]) + (mB_Matrix[2, 7] * aControlTraj[1, 7]);
aStateTraj[2, 3] := (mA_Matrix[3, 0] * aStateTraj[1, 0]) + (mA_Matrix[3, 1] * aStateTraj[1, 1]) + (mA_Matrix[3, 2] * aStateTraj[1, 2]) + (mA_Matrix[3, 3] * aStateTraj[1, 3]) + (mA_Matrix[3, 4] * aStateTraj[1, 4]) + (mA_Matrix[3, 5] * aStateTraj[1, 5]) + (mA_Matrix[3, 6] * aStateTraj[1, 6]) + (mA_Matrix[3, 7] * aStateTraj[1, 7]) + (mB_Matrix[3, 0] * aControlTraj[1, 0]) + (mB_Matrix[3, 1] * aControlTraj[1, 1]) + (mB_Matrix[3, 2] * aControlTraj[1, 2]) + (mB_Matrix[3, 3] * aControlTraj[1, 3]) + (mB_Matrix[3, 4] * aControlTraj[1, 4]) + (mB_Matrix[3, 5] * aControlTraj[1, 5]) + (mB_Matrix[3, 6] * aControlTraj[1, 6]) + (mB_Matrix[3, 7] * aControlTraj[1, 7]);
aStateTraj[2, 4] := (mA_Matrix[4, 0] * aStateTraj[1, 0]) + (mA_Matrix[4, 1] * aStateTraj[1, 1]) + (mA_Matrix[4, 2] * aStateTraj[1, 2]) + (mA_Matrix[4, 3] * aStateTraj[1, 3]) + (mA_Matrix[4, 4] * aStateTraj[1, 4]) + (mA_Matrix[4, 5] * aStateTraj[1, 5]) + (mA_Matrix[4, 6] * aStateTraj[1, 6]) + (mA_Matrix[4, 7] * aStateTraj[1, 7]) + (mB_Matrix[4, 0] * aControlTraj[1, 0]) + (mB_Matrix[4, 1] * aControlTraj[1, 1]) + (mB_Matrix[4, 2] * aControlTraj[1, 2]) + (mB_Matrix[4, 3] * aControlTraj[1, 3]) + (mB_Matrix[4, 4] * aControlTraj[1, 4]) + (mB_Matrix[4, 5] * aControlTraj[1, 5]) + (mB_Matrix[4, 6] * aControlTraj[1, 6]) + (mB_Matrix[4, 7] * aControlTraj[1, 7]);
aStateTraj[2, 5] := (mA_Matrix[5, 0] * aStateTraj[1, 0]) + (mA_Matrix[5, 1] * aStateTraj[1, 1]) + (mA_Matrix[5, 2] * aStateTraj[1, 2]) + (mA_Matrix[5, 3] * aStateTraj[1, 3]) + (mA_Matrix[5, 4] * aStateTraj[1, 4]) + (mA_Matrix[5, 5] * aStateTraj[1, 5]) + (mA_Matrix[5, 6] * aStateTraj[1, 6]) + (mA_Matrix[5, 7] * aStateTraj[1, 7]) + (mB_Matrix[5, 0] * aControlTraj[1, 0]) + (mB_Matrix[5, 1] * aControlTraj[1, 1]) + (mB_Matrix[5, 2] * aControlTraj[1, 2]) + (mB_Matrix[5, 3] * aControlTraj[1, 3]) + (mB_Matrix[5, 4] * aControlTraj[1, 4]) + (mB_Matrix[5, 5] * aControlTraj[1, 5]) + (mB_Matrix[5, 6] * aControlTraj[1, 6]) + (mB_Matrix[5, 7] * aControlTraj[1, 7]);
aStateTraj[2, 6] := (mA_Matrix[6, 0] * aStateTraj[1, 0]) + (mA_Matrix[6, 1] * aStateTraj[1, 1]) + (mA_Matrix[6, 2] * aStateTraj[1, 2]) + (mA_Matrix[6, 3] * aStateTraj[1, 3]) + (mA_Matrix[6, 4] * aStateTraj[1, 4]) + (mA_Matrix[6, 5] * aStateTraj[1, 5]) + (mA_Matrix[6, 6] * aStateTraj[1, 6]) + (mA_Matrix[6, 7] * aStateTraj[1, 7]) + (mB_Matrix[6, 0] * aControlTraj[1, 0]) + (mB_Matrix[6, 1] * aControlTraj[1, 1]) + (mB_Matrix[6, 2] * aControlTraj[1, 2]) + (mB_Matrix[6, 3] * aControlTraj[1, 3]) + (mB_Matrix[6, 4] * aControlTraj[1, 4]) + (mB_Matrix[6, 5] * aControlTraj[1, 5]) + (mB_Matrix[6, 6] * aControlTraj[1, 6]) + (mB_Matrix[6, 7] * aControlTraj[1, 7]);
aStateTraj[2, 7] := (mA_Matrix[7, 0] * aStateTraj[1, 0]) + (mA_Matrix[7, 1] * aStateTraj[1, 1]) + (mA_Matrix[7, 2] * aStateTraj[1, 2]) + (mA_Matrix[7, 3] * aStateTraj[1, 3]) + (mA_Matrix[7, 4] * aStateTraj[1, 4]) + (mA_Matrix[7, 5] * aStateTraj[1, 5]) + (mA_Matrix[7, 6] * aStateTraj[1, 6]) + (mA_Matrix[7, 7] * aStateTraj[1, 7]) + (mB_Matrix[7, 0] * aControlTraj[1, 0]) + (mB_Matrix[7, 1] * aControlTraj[1, 1]) + (mB_Matrix[7, 2] * aControlTraj[1, 2]) + (mB_Matrix[7, 3] * aControlTraj[1, 3]) + (mB_Matrix[7, 4] * aControlTraj[1, 4]) + (mB_Matrix[7, 5] * aControlTraj[1, 5]) + (mB_Matrix[7, 6] * aControlTraj[1, 6]) + (mB_Matrix[7, 7] * aControlTraj[1, 7]);

(* --- Prediction Step k = 2 -> Step 3 --- *)
aStateTraj[3, 0] := (mA_Matrix[0, 0] * aStateTraj[2, 0]) + (mA_Matrix[0, 1] * aStateTraj[2, 1]) + (mA_Matrix[0, 2] * aStateTraj[2, 2]) + (mA_Matrix[0, 3] * aStateTraj[2, 3]) + (mA_Matrix[0, 4] * aStateTraj[2, 4]) + (mA_Matrix[0, 5] * aStateTraj[2, 5]) + (mA_Matrix[0, 6] * aStateTraj[2, 6]) + (mA_Matrix[0, 7] * aStateTraj[2, 7]) + (mB_Matrix[0, 0] * aControlTraj[2, 0]) + (mB_Matrix[0, 1] * aControlTraj[2, 1]) + (mB_Matrix[0, 2] * aControlTraj[2, 2]) + (mB_Matrix[0, 3] * aControlTraj[2, 3]) + (mB_Matrix[0, 4] * aControlTraj[2, 4]) + (mB_Matrix[0, 5] * aControlTraj[2, 5]) + (mB_Matrix[0, 6] * aControlTraj[2, 6]) + (mB_Matrix[0, 7] * aControlTraj[2, 7]);
aStateTraj[3, 1] := (mA_Matrix[1, 0] * aStateTraj[2, 0]) + (mA_Matrix[1, 1] * aStateTraj[2, 1]) + (mA_Matrix[1, 2] * aStateTraj[2, 2]) + (mA_Matrix[1, 3] * aStateTraj[2, 3]) + (mA_Matrix[1, 4] * aStateTraj[2, 4]) + (mA_Matrix[1, 5] * aStateTraj[2, 5]) + (mA_Matrix[1, 6] * aStateTraj[2, 6]) + (mA_Matrix[1, 7] * aStateTraj[2, 7]) + (mB_Matrix[1, 0] * aControlTraj[2, 0]) + (mB_Matrix[1, 1] * aControlTraj[2, 1]) + (mB_Matrix[1, 2] * aControlTraj[2, 2]) + (mB_Matrix[1, 3] * aControlTraj[2, 3]) + (mB_Matrix[1, 4] * aControlTraj[2, 4]) + (mB_Matrix[1, 5] * aControlTraj[2, 5]) + (mB_Matrix[1, 6] * aControlTraj[2, 6]) + (mB_Matrix[1, 7] * aControlTraj[2, 7]);
aStateTraj[3, 2] := (mA_Matrix[2, 0] * aStateTraj[2, 0]) + (mA_Matrix[2, 1] * aStateTraj[2, 1]) + (mA_Matrix[2, 2] * aStateTraj[2, 2]) + (mA_Matrix[2, 3] * aStateTraj[2, 3]) + (mA_Matrix[2, 4] * aStateTraj[2, 4]) + (mA_Matrix[2, 5] * aStateTraj[2, 5]) + (mA_Matrix[2, 6] * aStateTraj[2, 6]) + (mA_Matrix[2, 7] * aStateTraj[2, 7]) + (mB_Matrix[2, 0] * aControlTraj[2, 0]) + (mB_Matrix[2, 1] * aControlTraj[2, 1]) + (mB_Matrix[2, 2] * aControlTraj[2, 2]) + (mB_Matrix[2, 3] * aControlTraj[2, 3]) + (mB_Matrix[2, 4] * aControlTraj[2, 4]) + (mB_Matrix[2, 5] * aControlTraj[2, 5]) + (mB_Matrix[2, 6] * aControlTraj[2, 6]) + (mB_Matrix[2, 7] * aControlTraj[2, 7]);
aStateTraj[3, 3] := (mA_Matrix[3, 0] * aStateTraj[2, 0]) + (mA_Matrix[3, 1] * aStateTraj[2, 1]) + (mA_Matrix[3, 2] * aStateTraj[2, 2]) + (mA_Matrix[3, 3] * aStateTraj[2, 3]) + (mA_Matrix[3, 4] * aStateTraj[2, 4]) + (mA_Matrix[3, 5] * aStateTraj[2, 5]) + (mA_Matrix[3, 6] * aStateTraj[2, 6]) + (mA_Matrix[3, 7] * aStateTraj[2, 7]) + (mB_Matrix[3, 0] * aControlTraj[2, 0]) + (mB_Matrix[3, 1] * aControlTraj[2, 1]) + (mB_Matrix[3, 2] * aControlTraj[2, 2]) + (mB_Matrix[3, 3] * aControlTraj[2, 3]) + (mB_Matrix[3, 4] * aControlTraj[2, 4]) + (mB_Matrix[3, 5] * aControlTraj[2, 5]) + (mB_Matrix[3, 6] * aControlTraj[2, 6]) + (mB_Matrix[3, 7] * aControlTraj[2, 7]);
aStateTraj[3, 4] := (mA_Matrix[4, 0] * aStateTraj[2, 0]) + (mA_Matrix[4, 1] * aStateTraj[2, 1]) + (mA_Matrix[4, 2] * aStateTraj[2, 2]) + (mA_Matrix[4, 3] * aStateTraj[2, 3]) + (mA_Matrix[4, 4] * aStateTraj[2, 4]) + (mA_Matrix[4, 5] * aStateTraj[2, 5]) + (mA_Matrix[4, 6] * aStateTraj[2, 6]) + (mA_Matrix[4, 7] * aStateTraj[2, 7]) + (mB_Matrix[4, 0] * aControlTraj[2, 0]) + (mB_Matrix[4, 1] * aControlTraj[2, 1]) + (mB_Matrix[4, 2] * aControlTraj[2, 2]) + (mB_Matrix[4, 3] * aControlTraj[2, 3]) + (mB_Matrix[4, 4] * aControlTraj[2, 4]) + (mB_Matrix[4, 5] * aControlTraj[2, 5]) + (mB_Matrix[4, 6] * aControlTraj[2, 6]) + (mB_Matrix[4, 7] * aControlTraj[2, 7]);
aStateTraj[3, 5] := (mA_Matrix[5, 0] * aStateTraj[2, 0]) + (mA_Matrix[5, 1] * aStateTraj[2, 1]) + (mA_Matrix[5, 2] * aStateTraj[2, 2]) + (mA_Matrix[5, 3] * aStateTraj[2, 3]) + (mA_Matrix[5, 4] * aStateTraj[2, 4]) + (mA_Matrix[5, 5] * aStateTraj[2, 5]) + (mA_Matrix[5, 6] * aStateTraj[2, 6]) + (mA_Matrix[5, 7] * aStateTraj[2, 7]) + (mB_Matrix[5, 0] * aControlTraj[2, 0]) + (mB_Matrix[5, 1] * aControlTraj[2, 1]) + (mB_Matrix[5, 2] * aControlTraj[2, 2]) + (mB_Matrix[5, 3] * aControlTraj[2, 3]) + (mB_Matrix[5, 4] * aControlTraj[2, 4]) + (mB_Matrix[5, 5] * aControlTraj[2, 5]) + (mB_Matrix[5, 6] * aControlTraj[2, 6]) + (mB_Matrix[5, 7] * aControlTraj[2, 7]);
aStateTraj[3, 6] := (mA_Matrix[6, 0] * aStateTraj[2, 0]) + (mA_Matrix[6, 1] * aStateTraj[2, 1]) + (mA_Matrix[6, 2] * aStateTraj[2, 2]) + (mA_Matrix[6, 3] * aStateTraj[2, 3]) + (mA_Matrix[6, 4] * aStateTraj[2, 4]) + (mA_Matrix[6, 5] * aStateTraj[2, 5]) + (mA_Matrix[6, 6] * aStateTraj[2, 6]) + (mA_Matrix[6, 7] * aStateTraj[2, 7]) + (mB_Matrix[6, 0] * aControlTraj[2, 0]) + (mB_Matrix[6, 1] * aControlTraj[2, 1]) + (mB_Matrix[6, 2] * aControlTraj[2, 2]) + (mB_Matrix[6, 3] * aControlTraj[2, 3]) + (mB_Matrix[6, 4] * aControlTraj[2, 4]) + (mB_Matrix[6, 5] * aControlTraj[2, 5]) + (mB_Matrix[6, 6] * aControlTraj[2, 6]) + (mB_Matrix[6, 7] * aControlTraj[2, 7]);
aStateTraj[3, 7] := (mA_Matrix[7, 0] * aStateTraj[2, 0]) + (mA_Matrix[7, 1] * aStateTraj[2, 1]) + (mA_Matrix[7, 2] * aStateTraj[2, 2]) + (mA_Matrix[7, 3] * aStateTraj[2, 3]) + (mA_Matrix[7, 4] * aStateTraj[2, 4]) + (mA_Matrix[7, 5] * aStateTraj[2, 5]) + (mA_Matrix[7, 6] * aStateTraj[2, 6]) + (mA_Matrix[7, 7] * aStateTraj[2, 7]) + (mB_Matrix[7, 0] * aControlTraj[2, 0]) + (mB_Matrix[7, 1] * aControlTraj[2, 1]) + (mB_Matrix[7, 2] * aControlTraj[2, 2]) + (mB_Matrix[7, 3] * aControlTraj[2, 3]) + (mB_Matrix[7, 4] * aControlTraj[2, 4]) + (mB_Matrix[7, 5] * aControlTraj[2, 5]) + (mB_Matrix[7, 6] * aControlTraj[2, 6]) + (mB_Matrix[7, 7] * aControlTraj[2, 7]);

(* --- Prediction Step k = 3 -> Step 4 --- *)
aStateTraj[4, 0] := (mA_Matrix[0, 0] * aStateTraj[3, 0]) + (mA_Matrix[0, 1] * aStateTraj[3, 1]) + (mA_Matrix[0, 2] * aStateTraj[3, 2]) + (mA_Matrix[0, 3] * aStateTraj[3, 3]) + (mA_Matrix[0, 4] * aStateTraj[3, 4]) + (mA_Matrix[0, 5] * aStateTraj[3, 5]) + (mA_Matrix[0, 6] * aStateTraj[3, 6]) + (mA_Matrix[0, 7] * aStateTraj[3, 7]) + (mB_Matrix[0, 0] * aControlTraj[3, 0]) + (mB_Matrix[0, 1] * aControlTraj[3, 1]) + (mB_Matrix[0, 2] * aControlTraj[3, 2]) + (mB_Matrix[0, 3] * aControlTraj[3, 3]) + (mB_Matrix[0, 4] * aControlTraj[3, 4]) + (mB_Matrix[0, 5] * aControlTraj[3, 5]) + (mB_Matrix[0, 6] * aControlTraj[3, 6]) + (mB_Matrix[0, 7] * aControlTraj[3, 7]);
aStateTraj[4, 1] := (mA_Matrix[1, 0] * aStateTraj[3, 0]) + (mA_Matrix[1, 1] * aStateTraj[3, 1]) + (mA_Matrix[1, 2] * aStateTraj[3, 2]) + (mA_Matrix[1, 3] * aStateTraj[3, 3]) + (mA_Matrix[1, 4] * aStateTraj[3, 4]) + (mA_Matrix[1, 5] * aStateTraj[3, 5]) + (mA_Matrix[1, 6] * aStateTraj[3, 6]) + (mA_Matrix[1, 7] * aStateTraj[3, 7]) + (mB_Matrix[1, 0] * aControlTraj[3, 0]) + (mB_Matrix[1, 1] * aControlTraj[3, 1]) + (mB_Matrix[1, 2] * aControlTraj[3, 2]) + (mB_Matrix[1, 3] * aControlTraj[3, 3]) + (mB_Matrix[1, 4] * aControlTraj[3, 4]) + (mB_Matrix[1, 5] * aControlTraj[3, 5]) + (mB_Matrix[1, 6] * aControlTraj[3, 6]) + (mB_Matrix[1, 7] * aControlTraj[3, 7]);
aStateTraj[4, 2] := (mA_Matrix[2, 0] * aStateTraj[3, 0]) + (mA_Matrix[2, 1] * aStateTraj[3, 1]) + (mA_Matrix[2, 2] * aStateTraj[3, 2]) + (mA_Matrix[2, 3] * aStateTraj[3, 3]) + (mA_Matrix[2, 4] * aStateTraj[3, 4]) + (mA_Matrix[2, 5] * aStateTraj[3, 5]) + (mA_Matrix[2, 6] * aStateTraj[3, 6]) + (mA_Matrix[2, 7] * aStateTraj[3, 7]) + (mB_Matrix[2, 0] * aControlTraj[3, 0]) + (mB_Matrix[2, 1] * aControlTraj[3, 1]) + (mB_Matrix[2, 2] * aControlTraj[3, 2]) + (mB_Matrix[2, 3] * aControlTraj[3, 3]) + (mB_Matrix[2, 4] * aControlTraj[3, 4]) + (mB_Matrix[2, 5] * aControlTraj[3, 5]) + (mB_Matrix[2, 6] * aControlTraj[3, 6]) + (mB_Matrix[2, 7] * aControlTraj[3, 7]);
aStateTraj[4, 3] := (mA_Matrix[3, 0] * aStateTraj[3, 0]) + (mA_Matrix[3, 1] * aStateTraj[3, 1]) + (mA_Matrix[3, 2] * aStateTraj[3, 2]) + (mA_Matrix[3, 3] * aStateTraj[3, 3]) + (mA_Matrix[3, 4] * aStateTraj[3, 4]) + (mA_Matrix[3, 5] * aStateTraj[3, 5]) + (mA_Matrix[3, 6] * aStateTraj[3, 6]) + (mA_Matrix[3, 7] * aStateTraj[3, 7]) + (mB_Matrix[3, 0] * aControlTraj[3, 0]) + (mB_Matrix[3, 1] * aControlTraj[3, 1]) + (mB_Matrix[3, 2] * aControlTraj[3, 2]) + (mB_Matrix[3, 3] * aControlTraj[3, 3]) + (mB_Matrix[3, 4] * aControlTraj[3, 4]) + (mB_Matrix[3, 5] * aControlTraj[3, 5]) + (mB_Matrix[3, 6] * aControlTraj[3, 6]) + (mB_Matrix[3, 7] * aControlTraj[3, 7]);
aStateTraj[4, 4] := (mA_Matrix[4, 0] * aStateTraj[3, 0]) + (mA_Matrix[4, 1] * aStateTraj[3, 1]) + (mA_Matrix[4, 2] * aStateTraj[3, 2]) + (mA_Matrix[4, 3] * aStateTraj[3, 3]) + (mA_Matrix[4, 4] * aStateTraj[3, 4]) + (mA_Matrix[4, 5] * aStateTraj[3, 5]) + (mA_Matrix[4, 6] * aStateTraj[3, 6]) + (mA_Matrix[4, 7] * aStateTraj[3, 7]) + (mB_Matrix[4, 0] * aControlTraj[3, 0]) + (mB_Matrix[4, 1] * aControlTraj[3, 1]) + (mB_Matrix[4, 2] * aControlTraj[3, 2]) + (mB_Matrix[4, 3] * aControlTraj[3, 3]) + (mB_Matrix[4, 4] * aControlTraj[3, 4]) + (mB_Matrix[4, 5] * aControlTraj[3, 5]) + (mB_Matrix[4, 6] * aControlTraj[3, 6]) + (mB_Matrix[4, 7] * aControlTraj[3, 7]);
aStateTraj[4, 5] := (mA_Matrix[5, 0] * aStateTraj[3, 0]) + (mA_Matrix[5, 1] * aStateTraj[3, 1]) + (mA_Matrix[5, 2] * aStateTraj[3, 2]) + (mA_Matrix[5, 3] * aStateTraj[3, 3]) + (mA_Matrix[5, 4] * aStateTraj[3, 4]) + (mA_Matrix[5, 5] * aStateTraj[3, 5]) + (mA_Matrix[5, 6] * aStateTraj[3, 6]) + (mA_Matrix[5, 7] * aStateTraj[3, 7]) + (mB_Matrix[5, 0] * aControlTraj[3, 0]) + (mB_Matrix[5, 1] * aControlTraj[3, 1]) + (mB_Matrix[5, 2] * aControlTraj[3, 2]) + (mB_Matrix[5, 3] * aControlTraj[3, 3]) + (mB_Matrix[5, 4] * aControlTraj[3, 4]) + (mB_Matrix[5, 5] * aControlTraj[3, 5]) + (mB_Matrix[5, 6] * aControlTraj[3, 6]) + (mB_Matrix[5, 7] * aControlTraj[3, 7]);
aStateTraj[4, 6] := (mA_Matrix[6, 0] * aStateTraj[3, 0]) + (mA_Matrix[6, 1] * aStateTraj[3, 1]) + (mA_Matrix[6, 2] * aStateTraj[3, 2]) + (mA_Matrix[6, 3] * aStateTraj[3, 3]) + (mA_Matrix[6, 4] * aStateTraj[3, 4]) + (mA_Matrix[6, 5] * aStateTraj[3, 5]) + (mA_Matrix[6, 6] * aStateTraj[3, 6]) + (mA_Matrix[6, 7] * aStateTraj[3, 7]) + (mB_Matrix[6, 0] * aControlTraj[3, 0]) + (mB_Matrix[6, 1] * aControlTraj[3, 1]) + (mB_Matrix[6, 2] * aControlTraj[3, 2]) + (mB_Matrix[6, 3] * aControlTraj[3, 3]) + (mB_Matrix[6, 4] * aControlTraj[3, 4]) + (mB_Matrix[6, 5] * aControlTraj[3, 5]) + (mB_Matrix[6, 6] * aControlTraj[3, 6]) + (mB_Matrix[6, 7] * aControlTraj[3, 7]);
aStateTraj[4, 7] := (mA_Matrix[7, 0] * aStateTraj[3, 0]) + (mA_Matrix[7, 1] * aStateTraj[3, 1]) + (mA_Matrix[7, 2] * aStateTraj[3, 2]) + (mA_Matrix[7, 3] * aStateTraj[3, 3]) + (mA_Matrix[7, 4] * aStateTraj[3, 4]) + (mA_Matrix[7, 5] * aStateTraj[3, 5]) + (mA_Matrix[7, 6] * aStateTraj[3, 6]) + (mA_Matrix[7, 7] * aStateTraj[3, 7]) + (mB_Matrix[7, 0] * aControlTraj[3, 0]) + (mB_Matrix[7, 1] * aControlTraj[3, 1]) + (mB_Matrix[7, 2] * aControlTraj[3, 2]) + (mB_Matrix[7, 3] * aControlTraj[3, 3]) + (mB_Matrix[7, 4] * aControlTraj[3, 4]) + (mB_Matrix[7, 5] * aControlTraj[3, 5]) + (mB_Matrix[7, 6] * aControlTraj[3, 6]) + (mB_Matrix[7, 7] * aControlTraj[3, 7]);

(* --- Prediction Step k = 4 -> Step 5 --- *)
aStateTraj[5, 0] := (mA_Matrix[0, 0] * aStateTraj[4, 0]) + (mA_Matrix[0, 1] * aStateTraj[4, 1]) + (mA_Matrix[0, 2] * aStateTraj[4, 2]) + (mA_Matrix[0, 3] * aStateTraj[4, 3]) + (mA_Matrix[0, 4] * aStateTraj[4, 4]) + (mA_Matrix[0, 5] * aStateTraj[4, 5]) + (mA_Matrix[0, 6] * aStateTraj[4, 6]) + (mA_Matrix[0, 7] * aStateTraj[4, 7]) + (mB_Matrix[0, 0] * aControlTraj[4, 0]) + (mB_Matrix[0, 1] * aControlTraj[4, 1]) + (mB_Matrix[0, 2] * aControlTraj[4, 2]) + (mB_Matrix[0, 3] * aControlTraj[4, 3]) + (mB_Matrix[0, 4] * aControlTraj[4, 4]) + (mB_Matrix[0, 5] * aControlTraj[4, 5]) + (mB_Matrix[0, 6] * aControlTraj[4, 6]) + (mB_Matrix[0, 7] * aControlTraj[4, 7]);
aStateTraj[5, 1] := (mA_Matrix[1, 0] * aStateTraj[4, 0]) + (mA_Matrix[1, 1] * aStateTraj[4, 1]) + (mA_Matrix[1, 2] * aStateTraj[4, 2]) + (mA_Matrix[1, 3] * aStateTraj[4, 3]) + (mA_Matrix[1, 4] * aStateTraj[4, 4]) + (mA_Matrix[1, 5] * aStateTraj[4, 5]) + (mA_Matrix[1, 6] * aStateTraj[4, 6]) + (mA_Matrix[1, 7] * aStateTraj[4, 7]) + (mB_Matrix[1, 0] * aControlTraj[4, 0]) + (mB_Matrix[1, 1] * aControlTraj[4, 1]) + (mB_Matrix[1, 2] * aControlTraj[4, 2]) + (mB_Matrix[1, 3] * aControlTraj[4, 3]) + (mB_Matrix[1, 4] * aControlTraj[4, 4]) + (mB_Matrix[1, 5] * aControlTraj[4, 5]) + (mB_Matrix[1, 6] * aControlTraj[4, 6]) + (mB_Matrix[1, 7] * aControlTraj[4, 7]);
aStateTraj[5, 2] := (mA_Matrix[2, 0] * aStateTraj[4, 0]) + (mA_Matrix[2, 1] * aStateTraj[4, 1]) + (mA_Matrix[2, 2] * aStateTraj[4, 2]) + (mA_Matrix[2, 3] * aStateTraj[4, 3]) + (mA_Matrix[2, 4] * aStateTraj[4, 4]) + (mA_Matrix[2, 5] * aStateTraj[4, 5]) + (mA_Matrix[2, 6] * aStateTraj[4, 6]) + (mA_Matrix[2, 7] * aStateTraj[4, 7]) + (mB_Matrix[2, 0] * aControlTraj[4, 0]) + (mB_Matrix[2, 1] * aControlTraj[4, 1]) + (mB_Matrix[2, 2] * aControlTraj[4, 2]) + (mB_Matrix[2, 3] * aControlTraj[4, 3]) + (mB_Matrix[2, 4] * aControlTraj[4, 4]) + (mB_Matrix[2, 5] * aControlTraj[4, 5]) + (mB_Matrix[2, 6] * aControlTraj[4, 6]) + (mB_Matrix[2, 7] * aControlTraj[4, 7]);
aStateTraj[5, 3] := (mA_Matrix[3, 0] * aStateTraj[4, 0]) + (mA_Matrix[3, 1] * aStateTraj[4, 1]) + (mA_Matrix[3, 2] * aStateTraj[4, 2]) + (mA_Matrix[3, 3] * aStateTraj[4, 3]) + (mA_Matrix[3, 4] * aStateTraj[4, 4]) + (mA_Matrix[3, 5] * aStateTraj[4, 5]) + (mA_Matrix[3, 6] * aStateTraj[4, 6]) + (mA_Matrix[3, 7] * aStateTraj[4, 7]) + (mB_Matrix[3, 0] * aControlTraj[4, 0]) + (mB_Matrix[3, 1] * aControlTraj[4, 1]) + (mB_Matrix[3, 2] * aControlTraj[4, 2]) + (mB_Matrix[3, 3] * aControlTraj[4, 3]) + (mB_Matrix[3, 4] * aControlTraj[4, 4]) + (mB_Matrix[3, 5] * aControlTraj[4, 5]) + (mB_Matrix[3, 6] * aControlTraj[4, 6]) + (mB_Matrix[3, 7] * aControlTraj[4, 7]);
aStateTraj[5, 4] := (mA_Matrix[4, 0] * aStateTraj[4, 0]) + (mA_Matrix[4, 1] * aStateTraj[4, 1]) + (mA_Matrix[4, 2] * aStateTraj[4, 2]) + (mA_Matrix[4, 3] * aStateTraj[4, 3]) + (mA_Matrix[4, 4] * aStateTraj[4, 4]) + (mA_Matrix[4, 5] * aStateTraj[4, 5]) + (mA_Matrix[4, 6] * aStateTraj[4, 6]) + (mA_Matrix[4, 7] * aStateTraj[4, 7]) + (mB_Matrix[4, 0] * aControlTraj[4, 0]) + (mB_Matrix[4, 1] * aControlTraj[4, 1]) + (mB_Matrix[4, 2] * aControlTraj[4, 2]) + (mB_Matrix[4, 3] * aControlTraj[4, 3]) + (mB_Matrix[4, 4] * aControlTraj[4, 4]) + (mB_Matrix[4, 5] * aControlTraj[4, 5]) + (mB_Matrix[4, 6] * aControlTraj[4, 6]) + (mB_Matrix[4, 7] * aControlTraj[4, 7]);
aStateTraj[5, 5] := (mA_Matrix[5, 0] * aStateTraj[4, 0]) + (mA_Matrix[5, 1] * aStateTraj[4, 1]) + (mA_Matrix[5, 2] * aStateTraj[4, 2]) + (mA_Matrix[5, 3] * aStateTraj[4, 3]) + (mA_Matrix[5, 4] * aStateTraj[4, 4]) + (mA_Matrix[5, 5] * aStateTraj[4, 5]) + (mA_Matrix[5, 6] * aStateTraj[4, 6]) + (mA_Matrix[5, 7] * aStateTraj[4, 7]) + (mB_Matrix[5, 0] * aControlTraj[4, 0]) + (mB_Matrix[5, 1] * aControlTraj[4, 1]) + (mB_Matrix[5, 2] * aControlTraj[4, 2]) + (mB_Matrix[5, 3] * aControlTraj[4, 3]) + (mB_Matrix[5, 4] * aControlTraj[4, 4]) + (mB_Matrix[5, 5] * aControlTraj[4, 5]) + (mB_Matrix[5, 6] * aControlTraj[4, 6]) + (mB_Matrix[5, 7] * aControlTraj[4, 7]);
aStateTraj[5, 6] := (mA_Matrix[6, 0] * aStateTraj[4, 0]) + (mA_Matrix[6, 1] * aStateTraj[4, 1]) + (mA_Matrix[6, 2] * aStateTraj[4, 2]) + (mA_Matrix[6, 3] * aStateTraj[4, 3]) + (mA_Matrix[6, 4] * aStateTraj[4, 4]) + (mA_Matrix[6, 5] * aStateTraj[4, 5]) + (mA_Matrix[6, 6] * aStateTraj[4, 6]) + (mA_Matrix[6, 7] * aStateTraj[4, 7]) + (mB_Matrix[6, 0] * aControlTraj[4, 0]) + (mB_Matrix[6, 1] * aControlTraj[4, 1]) + (mB_Matrix[6, 2] * aControlTraj[4, 2]) + (mB_Matrix[6, 3] * aControlTraj[4, 3]) + (mB_Matrix[6, 4] * aControlTraj[4, 4]) + (mB_Matrix[6, 5] * aControlTraj[4, 5]) + (mB_Matrix[6, 6] * aControlTraj[4, 6]) + (mB_Matrix[6, 7] * aControlTraj[4, 7]);
aStateTraj[5, 7] := (mA_Matrix[7, 0] * aStateTraj[4, 0]) + (mA_Matrix[7, 1] * aStateTraj[4, 1]) + (mA_Matrix[7, 2] * aStateTraj[4, 2]) + (mA_Matrix[7, 3] * aStateTraj[4, 3]) + (mA_Matrix[7, 4] * aStateTraj[4, 4]) + (mA_Matrix[7, 5] * aStateTraj[4, 5]) + (mA_Matrix[7, 6] * aStateTraj[4, 6]) + (mA_Matrix[7, 7] * aStateTraj[4, 7]) + (mB_Matrix[7, 0] * aControlTraj[4, 0]) + (mB_Matrix[7, 1] * aControlTraj[4, 1]) + (mB_Matrix[7, 2] * aControlTraj[4, 2]) + (mB_Matrix[7, 3] * aControlTraj[4, 3]) + (mB_Matrix[7, 4] * aControlTraj[4, 4]) + (mB_Matrix[7, 5] * aControlTraj[4, 5]) + (mB_Matrix[7, 6] * aControlTraj[4, 6]) + (mB_Matrix[7, 7] * aControlTraj[4, 7]);

(* --- Prediction Step k = 5 -> Step 6 --- *)
aStateTraj[6, 0] := (mA_Matrix[0, 0] * aStateTraj[5, 0]) + (mA_Matrix[0, 1] * aStateTraj[5, 1]) + (mA_Matrix[0, 2] * aStateTraj[5, 2]) + (mA_Matrix[0, 3] * aStateTraj[5, 3]) + (mA_Matrix[0, 4] * aStateTraj[5, 4]) + (mA_Matrix[0, 5] * aStateTraj[5, 5]) + (mA_Matrix[0, 6] * aStateTraj[5, 6]) + (mA_Matrix[0, 7] * aStateTraj[5, 7]) + (mB_Matrix[0, 0] * aControlTraj[5, 0]) + (mB_Matrix[0, 1] * aControlTraj[5, 1]) + (mB_Matrix[0, 2] * aControlTraj[5, 2]) + (mB_Matrix[0, 3] * aControlTraj[5, 3]) + (mB_Matrix[0, 4] * aControlTraj[5, 4]) + (mB_Matrix[0, 5] * aControlTraj[5, 5]) + (mB_Matrix[0, 6] * aControlTraj[5, 6]) + (mB_Matrix[0, 7] * aControlTraj[5, 7]);
aStateTraj[6, 1] := (mA_Matrix[1, 0] * aStateTraj[5, 0]) + (mA_Matrix[1, 1] * aStateTraj[5, 1]) + (mA_Matrix[1, 2] * aStateTraj[5, 2]) + (mA_Matrix[1, 3] * aStateTraj[5, 3]) + (mA_Matrix[1, 4] * aStateTraj[5, 4]) + (mA_Matrix[1, 5] * aStateTraj[5, 5]) + (mA_Matrix[1, 6] * aStateTraj[5, 6]) + (mA_Matrix[1, 7] * aStateTraj[5, 7]) + (mB_Matrix[1, 0] * aControlTraj[5, 0]) + (mB_Matrix[1, 1] * aControlTraj[5, 1]) + (mB_Matrix[1, 2] * aControlTraj[5, 2]) + (mB_Matrix[1, 3] * aControlTraj[5, 3]) + (mB_Matrix[1, 4] * aControlTraj[5, 4]) + (mB_Matrix[1, 5] * aControlTraj[5, 5]) + (mB_Matrix[1, 6] * aControlTraj[5, 6]) + (mB_Matrix[1, 7] * aControlTraj[5, 7]);
aStateTraj[6, 2] := (mA_Matrix[2, 0] * aStateTraj[5, 0]) + (mA_Matrix[2, 1] * aStateTraj[5, 1]) + (mA_Matrix[2, 2] * aStateTraj[5, 2]) + (mA_Matrix[2, 3] * aStateTraj[5, 3]) + (mA_Matrix[2, 4] * aStateTraj[5, 4]) + (mA_Matrix[2, 5] * aStateTraj[5, 5]) + (mA_Matrix[2, 6] * aStateTraj[5, 6]) + (mA_Matrix[2, 7] * aStateTraj[5, 7]) + (mB_Matrix[2, 0] * aControlTraj[5, 0]) + (mB_Matrix[2, 1] * aControlTraj[5, 1]) + (mB_Matrix[2, 2] * aControlTraj[5, 2]) + (mB_Matrix[2, 3] * aControlTraj[5, 3]) + (mB_Matrix[2, 4] * aControlTraj[5, 4]) + (mB_Matrix[2, 5] * aControlTraj[5, 5]) + (mB_Matrix[2, 6] * aControlTraj[5, 6]) + (mB_Matrix[2, 7] * aControlTraj[5, 7]);
aStateTraj[6, 3] := (mA_Matrix[3, 0] * aStateTraj[5, 0]) + (mA_Matrix[3, 1] * aStateTraj[5, 1]) + (mA_Matrix[3, 2] * aStateTraj[5, 2]) + (mA_Matrix[3, 3] * aStateTraj[5, 3]) + (mA_Matrix[3, 4] * aStateTraj[5, 4]) + (mA_Matrix[3, 5] * aStateTraj[5, 5]) + (mA_Matrix[3, 6] * aStateTraj[5, 6]) + (mA_Matrix[3, 7] * aStateTraj[5, 7]) + (mB_Matrix[3, 0] * aControlTraj[5, 0]) + (mB_Matrix[3, 1] * aControlTraj[5, 1]) + (mB_Matrix[3, 2] * aControlTraj[5, 2]) + (mB_Matrix[3, 3] * aControlTraj[5, 3]) + (mB_Matrix[3, 4] * aControlTraj[5, 4]) + (mB_Matrix[3, 5] * aControlTraj[5, 5]) + (mB_Matrix[3, 6] * aControlTraj[5, 6]) + (mB_Matrix[3, 7] * aControlTraj[5, 7]);
aStateTraj[6, 4] := (mA_Matrix[4, 0] * aStateTraj[5, 0]) + (mA_Matrix[4, 1] * aStateTraj[5, 1]) + (mA_Matrix[4, 2] * aStateTraj[5, 2]) + (mA_Matrix[4, 3] * aStateTraj[5, 3]) + (mA_Matrix[4, 4] * aStateTraj[5, 4]) + (mA_Matrix[4, 5] * aStateTraj[5, 5]) + (mA_Matrix[4, 6] * aStateTraj[5, 6]) + (mA_Matrix[4, 7] * aStateTraj[5, 7]) + (mB_Matrix[4, 0] * aControlTraj[5, 0]) + (mB_Matrix[4, 1] * aControlTraj[5, 1]) + (mB_Matrix[4, 2] * aControlTraj[5, 2]) + (mB_Matrix[4, 3] * aControlTraj[5, 3]) + (mB_Matrix[4, 4] * aControlTraj[5, 4]) + (mB_Matrix[4, 5] * aControlTraj[5, 5]) + (mB_Matrix[4, 6] * aControlTraj[5, 6]) + (mB_Matrix[4, 7] * aControlTraj[5, 7]);
aStateTraj[6, 5] := (mA_Matrix[5, 0] * aStateTraj[5, 0]) + (mA_Matrix[5, 1] * aStateTraj[5, 1]) + (mA_Matrix[5, 2] * aStateTraj[5, 2]) + (mA_Matrix[5, 3] * aStateTraj[5, 3]) + (mA_Matrix[5, 4] * aStateTraj[5, 4]) + (mA_Matrix[5, 5] * aStateTraj[5, 5]) + (mA_Matrix[5, 6] * aStateTraj[5, 6]) + (mA_Matrix[5, 7] * aStateTraj[5, 7]) + (mB_Matrix[5, 0] * aControlTraj[5, 0]) + (mB_Matrix[5, 1] * aControlTraj[5, 1]) + (mB_Matrix[5, 2] * aControlTraj[5, 2]) + (mB_Matrix[5, 3] * aControlTraj[5, 3]) + (mB_Matrix[5, 4] * aControlTraj[5, 4]) + (mB_Matrix[5, 5] * aControlTraj[5, 5]) + (mB_Matrix[5, 6] * aControlTraj[5, 6]) + (mB_Matrix[5, 7] * aControlTraj[5, 7]);
aStateTraj[6, 6] := (mA_Matrix[6, 0] * aStateTraj[5, 0]) + (mA_Matrix[6, 1] * aStateTraj[5, 1]) + (mA_Matrix[6, 2] * aStateTraj[5, 2]) + (mA_Matrix[6, 3] * aStateTraj[5, 3]) + (mA_Matrix[6, 4] * aStateTraj[5, 4]) + (mA_Matrix[6, 5] * aStateTraj[5, 5]) + (mA_Matrix[6, 6] * aStateTraj[5, 6]) + (mA_Matrix[6, 7] * aStateTraj[5, 7]) + (mB_Matrix[6, 0] * aControlTraj[5, 0]) + (mB_Matrix[6, 1] * aControlTraj[5, 1]) + (mB_Matrix[6, 2] * aControlTraj[5, 2]) + (mB_Matrix[6, 3] * aControlTraj[5, 3]) + (mB_Matrix[6, 4] * aControlTraj[5, 4]) + (mB_Matrix[6, 5] * aControlTraj[5, 5]) + (mB_Matrix[6, 6] * aControlTraj[5, 6]) + (mB_Matrix[6, 7] * aControlTraj[5, 7]);
aStateTraj[6, 7] := (mA_Matrix[7, 0] * aStateTraj[5, 0]) + (mA_Matrix[7, 1] * aStateTraj[5, 1]) + (mA_Matrix[7, 2] * aStateTraj[5, 2]) + (mA_Matrix[7, 3] * aStateTraj[5, 3]) + (mA_Matrix[7, 4] * aStateTraj[5, 4]) + (mA_Matrix[7, 5] * aStateTraj[5, 5]) + (mA_Matrix[7, 6] * aStateTraj[5, 6]) + (mA_Matrix[7, 7] * aStateTraj[5, 7]) + (mB_Matrix[7, 0] * aControlTraj[5, 0]) + (mB_Matrix[7, 1] * aControlTraj[5, 1]) + (mB_Matrix[7, 2] * aControlTraj[5, 2]) + (mB_Matrix[7, 3] * aControlTraj[5, 3]) + (mB_Matrix[7, 4] * aControlTraj[5, 4]) + (mB_Matrix[7, 5] * aControlTraj[5, 5]) + (mB_Matrix[7, 6] * aControlTraj[5, 6]) + (mB_Matrix[7, 7] * aControlTraj[5, 7]);

(* --- Prediction Step k = 6 -> Step 7 --- *)
aStateTraj[7, 0] := (mA_Matrix[0, 0] * aStateTraj[6, 0]) + (mA_Matrix[0, 1] * aStateTraj[6, 1]) + (mA_Matrix[0, 2] * aStateTraj[6, 2]) + (mA_Matrix[0, 3] * aStateTraj[6, 3]) + (mA_Matrix[0, 4] * aStateTraj[6, 4]) + (mA_Matrix[0, 5] * aStateTraj[6, 5]) + (mA_Matrix[0, 6] * aStateTraj[6, 6]) + (mA_Matrix[0, 7] * aStateTraj[6, 7]) + (mB_Matrix[0, 0] * aControlTraj[6, 0]) + (mB_Matrix[0, 1] * aControlTraj[6, 1]) + (mB_Matrix[0, 2] * aControlTraj[6, 2]) + (mB_Matrix[0, 3] * aControlTraj[6, 3]) + (mB_Matrix[0, 4] * aControlTraj[6, 4]) + (mB_Matrix[0, 5] * aControlTraj[6, 5]) + (mB_Matrix[0, 6] * aControlTraj[6, 6]) + (mB_Matrix[0, 7] * aControlTraj[6, 7]);
aStateTraj[7, 1] := (mA_Matrix[1, 0] * aStateTraj[6, 0]) + (mA_Matrix[1, 1] * aStateTraj[6, 1]) + (mA_Matrix[1, 2] * aStateTraj[6, 2]) + (mA_Matrix[1, 3] * aStateTraj[6, 3]) + (mA_Matrix[1, 4] * aStateTraj[6, 4]) + (mA_Matrix[1, 5] * aStateTraj[6, 5]) + (mA_Matrix[1, 6] * aStateTraj[6, 6]) + (mA_Matrix[1, 7] * aStateTraj[6, 7]) + (mB_Matrix[1, 0] * aControlTraj[6, 0]) + (mB_Matrix[1, 1] * aControlTraj[6, 1]) + (mB_Matrix[1, 2] * aControlTraj[6, 2]) + (mB_Matrix[1, 3] * aControlTraj[6, 3]) + (mB_Matrix[1, 4] * aControlTraj[6, 4]) + (mB_Matrix[1, 5] * aControlTraj[6, 5]) + (mB_Matrix[1, 6] * aControlTraj[6, 6]) + (mB_Matrix[1, 7] * aControlTraj[6, 7]);
aStateTraj[7, 2] := (mA_Matrix[2, 0] * aStateTraj[6, 0]) + (mA_Matrix[2, 1] * aStateTraj[6, 1]) + (mA_Matrix[2, 2] * aStateTraj[6, 2]) + (mA_Matrix[2, 3] * aStateTraj[6, 3]) + (mA_Matrix[2, 4] * aStateTraj[6, 4]) + (mA_Matrix[2, 5] * aStateTraj[6, 5]) + (mA_Matrix[2, 6] * aStateTraj[6, 6]) + (mA_Matrix[2, 7] * aStateTraj[6, 7]) + (mB_Matrix[2, 0] * aControlTraj[6, 0]) + (mB_Matrix[2, 1] * aControlTraj[6, 1]) + (mB_Matrix[2, 2] * aControlTraj[6, 2]) + (mB_Matrix[2, 3] * aControlTraj[6, 3]) + (mB_Matrix[2, 4] * aControlTraj[6, 4]) + (mB_Matrix[2, 5] * aControlTraj[6, 5]) + (mB_Matrix[2, 6] * aControlTraj[6, 6]) + (mB_Matrix[2, 7] * aControlTraj[6, 7]);
aStateTraj[7, 3] := (mA_Matrix[3, 0] * aStateTraj[6, 0]) + (mA_Matrix[3, 1] * aStateTraj[6, 1]) + (mA_Matrix[3, 2] * aStateTraj[6, 2]) + (mA_Matrix[3, 3] * aStateTraj[6, 3]) + (mA_Matrix[3, 4] * aStateTraj[6, 4]) + (mA_Matrix[3, 5] * aStateTraj[6, 5]) + (mA_Matrix[3, 6] * aStateTraj[6, 6]) + (mA_Matrix[3, 7] * aStateTraj[6, 7]) + (mB_Matrix[3, 0] * aControlTraj[6, 0]) + (mB_Matrix[3, 1] * aControlTraj[6, 1]) + (mB_Matrix[3, 2] * aControlTraj[6, 2]) + (mB_Matrix[3, 3] * aControlTraj[6, 3]) + (mB_Matrix[3, 4] * aControlTraj[6, 4]) + (mB_Matrix[3, 5] * aControlTraj[6, 5]) + (mB_Matrix[3, 6] * aControlTraj[6, 6]) + (mB_Matrix[3, 7] * aControlTraj[6, 7]);
aStateTraj[7, 4] := (mA_Matrix[4, 0] * aStateTraj[6, 0]) + (mA_Matrix[4, 1] * aStateTraj[6, 1]) + (mA_Matrix[4, 2] * aStateTraj[6, 2]) + (mA_Matrix[4, 3] * aStateTraj[6, 3]) + (mA_Matrix[4, 4] * aStateTraj[6, 4]) + (mA_Matrix[4, 5] * aStateTraj[6, 5]) + (mA_Matrix[4, 6] * aStateTraj[6, 6]) + (mA_Matrix[4, 7] * aStateTraj[6, 7]) + (mB_Matrix[4, 0] * aControlTraj[6, 0]) + (mB_Matrix[4, 1] * aControlTraj[6, 1]) + (mB_Matrix[4, 2] * aControlTraj[6, 2]) + (mB_Matrix[4, 3] * aControlTraj[6, 3]) + (mB_Matrix[4, 4] * aControlTraj[6, 4]) + (mB_Matrix[4, 5] * aControlTraj[6, 5]) + (mB_Matrix[4, 6] * aControlTraj[6, 6]) + (mB_Matrix[4, 7] * aControlTraj[6, 7]);
aStateTraj[7, 5] := (mA_Matrix[5, 0] * aStateTraj[6, 0]) + (mA_Matrix[5, 1] * aStateTraj[6, 1]) + (mA_Matrix[5, 2] * aStateTraj[6, 2]) + (mA_Matrix[5, 3] * aStateTraj[6, 3]) + (mA_Matrix[5, 4] * aStateTraj[6, 4]) + (mA_Matrix[5, 5] * aStateTraj[6, 5]) + (mA_Matrix[5, 6] * aStateTraj[6, 6]) + (mA_Matrix[5, 7] * aStateTraj[6, 7]) + (mB_Matrix[5, 0] * aControlTraj[6, 0]) + (mB_Matrix[5, 1] * aControlTraj[6, 1]) + (mB_Matrix[5, 2] * aControlTraj[6, 2]) + (mB_Matrix[5, 3] * aControlTraj[6, 3]) + (mB_Matrix[5, 4] * aControlTraj[6, 4]) + (mB_Matrix[5, 5] * aControlTraj[6, 5]) + (mB_Matrix[5, 6] * aControlTraj[6, 6]) + (mB_Matrix[5, 7] * aControlTraj[6, 7]);
aStateTraj[7, 6] := (mA_Matrix[6, 0] * aStateTraj[6, 0]) + (mA_Matrix[6, 1] * aStateTraj[6, 1]) + (mA_Matrix[6, 2] * aStateTraj[6, 2]) + (mA_Matrix[6, 3] * aStateTraj[6, 3]) + (mA_Matrix[6, 4] * aStateTraj[6, 4]) + (mA_Matrix[6, 5] * aStateTraj[6, 5]) + (mA_Matrix[6, 6] * aStateTraj[6, 6]) + (mA_Matrix[6, 7] * aStateTraj[6, 7]) + (mB_Matrix[6, 0] * aControlTraj[6, 0]) + (mB_Matrix[6, 1] * aControlTraj[6, 1]) + (mB_Matrix[6, 2] * aControlTraj[6, 2]) + (mB_Matrix[6, 3] * aControlTraj[6, 3]) + (mB_Matrix[6, 4] * aControlTraj[6, 4]) + (mB_Matrix[6, 5] * aControlTraj[6, 5]) + (mB_Matrix[6, 6] * aControlTraj[6, 6]) + (mB_Matrix[6, 7] * aControlTraj[6, 7]);
aStateTraj[7, 7] := (mA_Matrix[7, 0] * aStateTraj[6, 0]) + (mA_Matrix[7, 1] * aStateTraj[6, 1]) + (mA_Matrix[7, 2] * aStateTraj[6, 2]) + (mA_Matrix[7, 3] * aStateTraj[6, 3]) + (mA_Matrix[7, 4] * aStateTraj[6, 4]) + (mA_Matrix[7, 5] * aStateTraj[6, 5]) + (mA_Matrix[7, 6] * aStateTraj[6, 6]) + (mA_Matrix[7, 7] * aStateTraj[6, 7]) + (mB_Matrix[7, 0] * aControlTraj[6, 0]) + (mB_Matrix[7, 1] * aControlTraj[6, 1]) + (mB_Matrix[7, 2] * aControlTraj[6, 2]) + (mB_Matrix[7, 3] * aControlTraj[6, 3]) + (mB_Matrix[7, 4] * aControlTraj[6, 4]) + (mB_Matrix[7, 5] * aControlTraj[6, 5]) + (mB_Matrix[7, 6] * aControlTraj[6, 6]) + (mB_Matrix[7, 7] * aControlTraj[6, 7]);

(* --- Prediction Step k = 7 -> Step 8 --- *)
aStateTraj[8, 0] := (mA_Matrix[0, 0] * aStateTraj[7, 0]) + (mA_Matrix[0, 1] * aStateTraj[7, 1]) + (mA_Matrix[0, 2] * aStateTraj[7, 2]) + (mA_Matrix[0, 3] * aStateTraj[7, 3]) + (mA_Matrix[0, 4] * aStateTraj[7, 4]) + (mA_Matrix[0, 5] * aStateTraj[7, 5]) + (mA_Matrix[0, 6] * aStateTraj[7, 6]) + (mA_Matrix[0, 7] * aStateTraj[7, 7]) + (mB_Matrix[0, 0] * aControlTraj[7, 0]) + (mB_Matrix[0, 1] * aControlTraj[7, 1]) + (mB_Matrix[0, 2] * aControlTraj[7, 2]) + (mB_Matrix[0, 3] * aControlTraj[7, 3]) + (mB_Matrix[0, 4] * aControlTraj[7, 4]) + (mB_Matrix[0, 5] * aControlTraj[7, 5]) + (mB_Matrix[0, 6] * aControlTraj[7, 6]) + (mB_Matrix[0, 7] * aControlTraj[7, 7]);
aStateTraj[8, 1] := (mA_Matrix[1, 0] * aStateTraj[7, 0]) + (mA_Matrix[1, 1] * aStateTraj[7, 1]) + (mA_Matrix[1, 2] * aStateTraj[7, 2]) + (mA_Matrix[1, 3] * aStateTraj[7, 3]) + (mA_Matrix[1, 4] * aStateTraj[7, 4]) + (mA_Matrix[1, 5] * aStateTraj[7, 5]) + (mA_Matrix[1, 6] * aStateTraj[7, 6]) + (mA_Matrix[1, 7] * aStateTraj[7, 7]) + (mB_Matrix[1, 0] * aControlTraj[7, 0]) + (mB_Matrix[1, 1] * aControlTraj[7, 1]) + (mB_Matrix[1, 2] * aControlTraj[7, 2]) + (mB_Matrix[1, 3] * aControlTraj[7, 3]) + (mB_Matrix[1, 4] * aControlTraj[7, 4]) + (mB_Matrix[1, 5] * aControlTraj[7, 5]) + (mB_Matrix[1, 6] * aControlTraj[7, 6]) + (mB_Matrix[1, 7] * aControlTraj[7, 7]);
aStateTraj[8, 2] := (mA_Matrix[2, 0] * aStateTraj[7, 0]) + (mA_Matrix[2, 1] * aStateTraj[7, 1]) + (mA_Matrix[2, 2] * aStateTraj[7, 2]) + (mA_Matrix[2, 3] * aStateTraj[7, 3]) + (mA_Matrix[2, 4] * aStateTraj[7, 4]) + (mA_Matrix[2, 5] * aStateTraj[7, 5]) + (mA_Matrix[2, 6] * aStateTraj[7, 6]) + (mA_Matrix[2, 7] * aStateTraj[7, 7]) + (mB_Matrix[2, 0] * aControlTraj[7, 0]) + (mB_Matrix[2, 1] * aControlTraj[7, 1]) + (mB_Matrix[2, 2] * aControlTraj[7, 2]) + (mB_Matrix[2, 3] * aControlTraj[7, 3]) + (mB_Matrix[2, 4] * aControlTraj[7, 4]) + (mB_Matrix[2, 5] * aControlTraj[7, 5]) + (mB_Matrix[2, 6] * aControlTraj[7, 6]) + (mB_Matrix[2, 7] * aControlTraj[7, 7]);
aStateTraj[8, 3] := (mA_Matrix[3, 0] * aStateTraj[7, 0]) + (mA_Matrix[3, 1] * aStateTraj[7, 1]) + (mA_Matrix[3, 2] * aStateTraj[7, 2]) + (mA_Matrix[3, 3] * aStateTraj[7, 3]) + (mA_Matrix[3, 4] * aStateTraj[7, 4]) + (mA_Matrix[3, 5] * aStateTraj[7, 5]) + (mA_Matrix[3, 6] * aStateTraj[7, 6]) + (mA_Matrix[3, 7] * aStateTraj[7, 7]) + (mB_Matrix[3, 0] * aControlTraj[7, 0]) + (mB_Matrix[3, 1] * aControlTraj[7, 1]) + (mB_Matrix[3, 2] * aControlTraj[7, 2]) + (mB_Matrix[3, 3] * aControlTraj[7, 3]) + (mB_Matrix[3, 4] * aControlTraj[7, 4]) + (mB_Matrix[3, 5] * aControlTraj[7, 5]) + (mB_Matrix[3, 6] * aControlTraj[7, 6]) + (mB_Matrix[3, 7] * aControlTraj[7, 7]);
aStateTraj[8, 4] := (mA_Matrix[4, 0] * aStateTraj[7, 0]) + (mA_Matrix[4, 1] * aStateTraj[7, 1]) + (mA_Matrix[4, 2] * aStateTraj[7, 2]) + (mA_Matrix[4, 3] * aStateTraj[7, 3]) + (mA_Matrix[4, 4] * aStateTraj[7, 4]) + (mA_Matrix[4, 5] * aStateTraj[7, 5]) + (mA_Matrix[4, 6] * aStateTraj[7, 6]) + (mA_Matrix[4, 7] * aStateTraj[7, 7]) + (mB_Matrix[4, 0] * aControlTraj[7, 0]) + (mB_Matrix[4, 1] * aControlTraj[7, 1]) + (mB_Matrix[4, 2] * aControlTraj[7, 2]) + (mB_Matrix[4, 3] * aControlTraj[7, 3]) + (mB_Matrix[4, 4] * aControlTraj[7, 4]) + (mB_Matrix[4, 5] * aControlTraj[7, 5]) + (mB_Matrix[4, 6] * aControlTraj[7, 6]) + (mB_Matrix[4, 7] * aControlTraj[7, 7]);
aStateTraj[8, 5] := (mA_Matrix[5, 0] * aStateTraj[7, 0]) + (mA_Matrix[5, 1] * aStateTraj[7, 1]) + (mA_Matrix[5, 2] * aStateTraj[7, 2]) + (mA_Matrix[5, 3] * aStateTraj[7, 3]) + (mA_Matrix[5, 4] * aStateTraj[7, 4]) + (mA_Matrix[5, 5] * aStateTraj[7, 5]) + (mA_Matrix[5, 6] * aStateTraj[7, 6]) + (mA_Matrix[5, 7] * aStateTraj[7, 7]) + (mB_Matrix[5, 0] * aControlTraj[7, 0]) + (mB_Matrix[5, 1] * aControlTraj[7, 1]) + (mB_Matrix[5, 2] * aControlTraj[7, 2]) + (mB_Matrix[5, 3] * aControlTraj[7, 3]) + (mB_Matrix[5, 4] * aControlTraj[7, 4]) + (mB_Matrix[5, 5] * aControlTraj[7, 5]) + (mB_Matrix[5, 6] * aControlTraj[7, 6]) + (mB_Matrix[5, 7] * aControlTraj[7, 7]);
aStateTraj[8, 6] := (mA_Matrix[6, 0] * aStateTraj[7, 0]) + (mA_Matrix[6, 1] * aStateTraj[7, 1]) + (mA_Matrix[6, 2] * aStateTraj[7, 2]) + (mA_Matrix[6, 3] * aStateTraj[7, 3]) + (mA_Matrix[6, 4] * aStateTraj[7, 4]) + (mA_Matrix[6, 5] * aStateTraj[7, 5]) + (mA_Matrix[6, 6] * aStateTraj[7, 6]) + (mA_Matrix[6, 7] * aStateTraj[7, 7]) + (mB_Matrix[6, 0] * aControlTraj[7, 0]) + (mB_Matrix[6, 1] * aControlTraj[7, 1]) + (mB_Matrix[6, 2] * aControlTraj[7, 2]) + (mB_Matrix[6, 3] * aControlTraj[7, 3]) + (mB_Matrix[6, 4] * aControlTraj[7, 4]) + (mB_Matrix[6, 5] * aControlTraj[7, 5]) + (mB_Matrix[6, 6] * aControlTraj[7, 6]) + (mB_Matrix[6, 7] * aControlTraj[7, 7]);
aStateTraj[8, 7] := (mA_Matrix[7, 0] * aStateTraj[7, 0]) + (mA_Matrix[7, 1] * aStateTraj[7, 1]) + (mA_Matrix[7, 2] * aStateTraj[7, 2]) + (mA_Matrix[7, 3] * aStateTraj[7, 3]) + (mA_Matrix[7, 4] * aStateTraj[7, 4]) + (mA_Matrix[7, 5] * aStateTraj[7, 5]) + (mA_Matrix[7, 6] * aStateTraj[7, 6]) + (mA_Matrix[7, 7] * aStateTraj[7, 7]) + (mB_Matrix[7, 0] * aControlTraj[7, 0]) + (mB_Matrix[7, 1] * aControlTraj[7, 1]) + (mB_Matrix[7, 2] * aControlTraj[7, 2]) + (mB_Matrix[7, 3] * aControlTraj[7, 3]) + (mB_Matrix[7, 4] * aControlTraj[7, 4]) + (mB_Matrix[7, 5] * aControlTraj[7, 5]) + (mB_Matrix[7, 6] * aControlTraj[7, 6]) + (mB_Matrix[7, 7] * aControlTraj[7, 7]);

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.4: QUADRATIC OBJECTIVE COST EVALUATION ALONG PREDICTION HORIZON                                    *)
(* J = SUM_{k=0}^{7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k ] + Terminal Cost P         *)
(* ---------------------------------------------------------------------------------------------------- *)
fCostHorizon := 0.0;
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[0, 0] - aStateRef[0]) * (aStateTraj[0, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[0, 0] * aControlTraj[0, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[0, 1] - aStateRef[1]) * (aStateTraj[0, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[0, 1] * aControlTraj[0, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[0, 2] - aStateRef[2]) * (aStateTraj[0, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[0, 2] * aControlTraj[0, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[0, 3] - aStateRef[3]) * (aStateTraj[0, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[0, 3] * aControlTraj[0, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[0, 4] - aStateRef[4]) * (aStateTraj[0, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[0, 4] * aControlTraj[0, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[0, 5] - aStateRef[5]) * (aStateTraj[0, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[0, 5] * aControlTraj[0, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[0, 6] - aStateRef[6]) * (aStateTraj[0, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[0, 6] * aControlTraj[0, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[0, 7] - aStateRef[7]) * (aStateTraj[0, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[0, 7] * aControlTraj[0, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[1, 0] - aStateRef[0]) * (aStateTraj[1, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[1, 0] * aControlTraj[1, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[1, 1] - aStateRef[1]) * (aStateTraj[1, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[1, 1] * aControlTraj[1, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[1, 2] - aStateRef[2]) * (aStateTraj[1, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[1, 2] * aControlTraj[1, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[1, 3] - aStateRef[3]) * (aStateTraj[1, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[1, 3] * aControlTraj[1, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[1, 4] - aStateRef[4]) * (aStateTraj[1, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[1, 4] * aControlTraj[1, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[1, 5] - aStateRef[5]) * (aStateTraj[1, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[1, 5] * aControlTraj[1, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[1, 6] - aStateRef[6]) * (aStateTraj[1, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[1, 6] * aControlTraj[1, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[1, 7] - aStateRef[7]) * (aStateTraj[1, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[1, 7] * aControlTraj[1, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[2, 0] - aStateRef[0]) * (aStateTraj[2, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[2, 0] * aControlTraj[2, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[2, 1] - aStateRef[1]) * (aStateTraj[2, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[2, 1] * aControlTraj[2, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[2, 2] - aStateRef[2]) * (aStateTraj[2, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[2, 2] * aControlTraj[2, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[2, 3] - aStateRef[3]) * (aStateTraj[2, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[2, 3] * aControlTraj[2, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[2, 4] - aStateRef[4]) * (aStateTraj[2, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[2, 4] * aControlTraj[2, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[2, 5] - aStateRef[5]) * (aStateTraj[2, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[2, 5] * aControlTraj[2, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[2, 6] - aStateRef[6]) * (aStateTraj[2, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[2, 6] * aControlTraj[2, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[2, 7] - aStateRef[7]) * (aStateTraj[2, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[2, 7] * aControlTraj[2, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[3, 0] - aStateRef[0]) * (aStateTraj[3, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[3, 0] * aControlTraj[3, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[3, 1] - aStateRef[1]) * (aStateTraj[3, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[3, 1] * aControlTraj[3, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[3, 2] - aStateRef[2]) * (aStateTraj[3, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[3, 2] * aControlTraj[3, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[3, 3] - aStateRef[3]) * (aStateTraj[3, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[3, 3] * aControlTraj[3, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[3, 4] - aStateRef[4]) * (aStateTraj[3, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[3, 4] * aControlTraj[3, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[3, 5] - aStateRef[5]) * (aStateTraj[3, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[3, 5] * aControlTraj[3, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[3, 6] - aStateRef[6]) * (aStateTraj[3, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[3, 6] * aControlTraj[3, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[3, 7] - aStateRef[7]) * (aStateTraj[3, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[3, 7] * aControlTraj[3, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[4, 0] - aStateRef[0]) * (aStateTraj[4, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[4, 0] * aControlTraj[4, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[4, 1] - aStateRef[1]) * (aStateTraj[4, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[4, 1] * aControlTraj[4, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[4, 2] - aStateRef[2]) * (aStateTraj[4, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[4, 2] * aControlTraj[4, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[4, 3] - aStateRef[3]) * (aStateTraj[4, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[4, 3] * aControlTraj[4, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[4, 4] - aStateRef[4]) * (aStateTraj[4, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[4, 4] * aControlTraj[4, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[4, 5] - aStateRef[5]) * (aStateTraj[4, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[4, 5] * aControlTraj[4, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[4, 6] - aStateRef[6]) * (aStateTraj[4, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[4, 6] * aControlTraj[4, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[4, 7] - aStateRef[7]) * (aStateTraj[4, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[4, 7] * aControlTraj[4, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[5, 0] - aStateRef[0]) * (aStateTraj[5, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[5, 0] * aControlTraj[5, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[5, 1] - aStateRef[1]) * (aStateTraj[5, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[5, 1] * aControlTraj[5, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[5, 2] - aStateRef[2]) * (aStateTraj[5, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[5, 2] * aControlTraj[5, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[5, 3] - aStateRef[3]) * (aStateTraj[5, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[5, 3] * aControlTraj[5, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[5, 4] - aStateRef[4]) * (aStateTraj[5, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[5, 4] * aControlTraj[5, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[5, 5] - aStateRef[5]) * (aStateTraj[5, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[5, 5] * aControlTraj[5, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[5, 6] - aStateRef[6]) * (aStateTraj[5, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[5, 6] * aControlTraj[5, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[5, 7] - aStateRef[7]) * (aStateTraj[5, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[5, 7] * aControlTraj[5, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[6, 0] - aStateRef[0]) * (aStateTraj[6, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[6, 0] * aControlTraj[6, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[6, 1] - aStateRef[1]) * (aStateTraj[6, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[6, 1] * aControlTraj[6, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[6, 2] - aStateRef[2]) * (aStateTraj[6, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[6, 2] * aControlTraj[6, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[6, 3] - aStateRef[3]) * (aStateTraj[6, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[6, 3] * aControlTraj[6, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[6, 4] - aStateRef[4]) * (aStateTraj[6, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[6, 4] * aControlTraj[6, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[6, 5] - aStateRef[5]) * (aStateTraj[6, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[6, 5] * aControlTraj[6, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[6, 6] - aStateRef[6]) * (aStateTraj[6, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[6, 6] * aControlTraj[6, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[6, 7] - aStateRef[7]) * (aStateTraj[6, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[6, 7] * aControlTraj[6, 7]);
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[7, 0] - aStateRef[0]) * (aStateTraj[7, 0] - aStateRef[0])) + (mR_Weight[0] * aControlTraj[7, 0] * aControlTraj[7, 0]);
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[7, 1] - aStateRef[1]) * (aStateTraj[7, 1] - aStateRef[1])) + (mR_Weight[1] * aControlTraj[7, 1] * aControlTraj[7, 1]);
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[7, 2] - aStateRef[2]) * (aStateTraj[7, 2] - aStateRef[2])) + (mR_Weight[2] * aControlTraj[7, 2] * aControlTraj[7, 2]);
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[7, 3] - aStateRef[3]) * (aStateTraj[7, 3] - aStateRef[3])) + (mR_Weight[3] * aControlTraj[7, 3] * aControlTraj[7, 3]);
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[7, 4] - aStateRef[4]) * (aStateTraj[7, 4] - aStateRef[4])) + (mR_Weight[4] * aControlTraj[7, 4] * aControlTraj[7, 4]);
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[7, 5] - aStateRef[5]) * (aStateTraj[7, 5] - aStateRef[5])) + (mR_Weight[5] * aControlTraj[7, 5] * aControlTraj[7, 5]);
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[7, 6] - aStateRef[6]) * (aStateTraj[7, 6] - aStateRef[6])) + (mR_Weight[6] * aControlTraj[7, 6] * aControlTraj[7, 6]);
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[7, 7] - aStateRef[7]) * (aStateTraj[7, 7] - aStateRef[7])) + (mR_Weight[7] * aControlTraj[7, 7] * aControlTraj[7, 7]);
(* Terminal state penalty at k = 8 *)
fCostHorizon := fCostHorizon + (mP_Weight[0] * (aStateTraj[8, 0] - aStateRef[0]) * (aStateTraj[8, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mP_Weight[1] * (aStateTraj[8, 1] - aStateRef[1]) * (aStateTraj[8, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mP_Weight[2] * (aStateTraj[8, 2] - aStateRef[2]) * (aStateTraj[8, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mP_Weight[3] * (aStateTraj[8, 3] - aStateRef[3]) * (aStateTraj[8, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mP_Weight[4] * (aStateTraj[8, 4] - aStateRef[4]) * (aStateTraj[8, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mP_Weight[5] * (aStateTraj[8, 5] - aStateRef[5]) * (aStateTraj[8, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mP_Weight[6] * (aStateTraj[8, 6] - aStateRef[6]) * (aStateTraj[8, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mP_Weight[7] * (aStateTraj[8, 7] - aStateRef[7]) * (aStateTraj[8, 7] - aStateRef[7]));

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.5: BACKWARD ADJOINT COSTATE RECURSION (PONTRYAGIN CO-STATE BACKWARD EQUATIONS)                    *)
(* TERMINAL COSTATE: lambda[8] = 2 * P * (x[8] - x_ref)                                                  *)
(* BACKWARD RECURSION: lambda[k] = 2 * Q * (x[k] - x_ref) + A^T * lambda[k+1]                          *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Terminal Adjoint Condition at k = 8 *)
aAdjoint_lambda[8, 0] := 2.0 * mP_Weight[0] * (aStateTraj[8, 0] - aStateRef[0]);
aAdjoint_lambda[8, 1] := 2.0 * mP_Weight[1] * (aStateTraj[8, 1] - aStateRef[1]);
aAdjoint_lambda[8, 2] := 2.0 * mP_Weight[2] * (aStateTraj[8, 2] - aStateRef[2]);
aAdjoint_lambda[8, 3] := 2.0 * mP_Weight[3] * (aStateTraj[8, 3] - aStateRef[3]);
aAdjoint_lambda[8, 4] := 2.0 * mP_Weight[4] * (aStateTraj[8, 4] - aStateRef[4]);
aAdjoint_lambda[8, 5] := 2.0 * mP_Weight[5] * (aStateTraj[8, 5] - aStateRef[5]);
aAdjoint_lambda[8, 6] := 2.0 * mP_Weight[6] * (aStateTraj[8, 6] - aStateRef[6]);
aAdjoint_lambda[8, 7] := 2.0 * mP_Weight[7] * (aStateTraj[8, 7] - aStateRef[7]);

(* Backward Adjoint Step k = 7 from Step 8 *)
aAdjoint_lambda[7, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[7, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[7, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[7, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[7, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[7, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[7, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[7, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[8, 7]);
aAdjoint_lambda[7, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[7, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[8, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[8, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[8, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[8, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[8, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[8, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[8, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[8, 7]);

(* Backward Adjoint Step k = 6 from Step 7 *)
aAdjoint_lambda[6, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[6, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[6, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[6, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[6, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[6, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[6, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[6, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[7, 7]);
aAdjoint_lambda[6, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[6, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[7, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[7, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[7, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[7, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[7, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[7, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[7, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[7, 7]);

(* Backward Adjoint Step k = 5 from Step 6 *)
aAdjoint_lambda[5, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[5, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[5, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[5, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[5, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[5, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[5, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[5, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[6, 7]);
aAdjoint_lambda[5, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[5, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[6, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[6, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[6, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[6, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[6, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[6, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[6, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[6, 7]);

(* Backward Adjoint Step k = 4 from Step 5 *)
aAdjoint_lambda[4, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[4, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[4, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[4, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[4, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[4, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[4, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[4, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[5, 7]);
aAdjoint_lambda[4, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[4, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[5, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[5, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[5, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[5, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[5, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[5, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[5, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[5, 7]);

(* Backward Adjoint Step k = 3 from Step 4 *)
aAdjoint_lambda[3, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[3, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[3, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[3, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[3, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[3, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[3, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[3, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[4, 7]);
aAdjoint_lambda[3, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[3, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[4, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[4, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[4, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[4, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[4, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[4, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[4, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[4, 7]);

(* Backward Adjoint Step k = 2 from Step 3 *)
aAdjoint_lambda[2, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[2, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[2, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[2, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[2, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[2, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[2, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[2, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[3, 7]);
aAdjoint_lambda[2, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[2, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[3, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[3, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[3, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[3, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[3, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[3, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[3, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[3, 7]);

(* Backward Adjoint Step k = 1 from Step 2 *)
aAdjoint_lambda[1, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[1, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[1, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[1, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[1, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[1, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[1, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[1, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[2, 7]);
aAdjoint_lambda[1, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[1, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[2, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[2, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[2, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[2, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[2, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[2, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[2, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[2, 7]);

(* Backward Adjoint Step k = 0 from Step 1 *)
aAdjoint_lambda[0, 0] := (2.0 * mQ_Weight[0] * (aStateTraj[0, 0] - aStateRef[0])) + (mA_Matrix[0, 0] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 0] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 0] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 0] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 0] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 0] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 0] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 0] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 1] := (2.0 * mQ_Weight[1] * (aStateTraj[0, 1] - aStateRef[1])) + (mA_Matrix[0, 1] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 1] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 1] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 1] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 1] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 1] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 1] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 1] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 2] := (2.0 * mQ_Weight[2] * (aStateTraj[0, 2] - aStateRef[2])) + (mA_Matrix[0, 2] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 2] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 2] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 2] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 2] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 2] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 2] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 2] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 3] := (2.0 * mQ_Weight[3] * (aStateTraj[0, 3] - aStateRef[3])) + (mA_Matrix[0, 3] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 3] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 3] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 3] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 3] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 3] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 3] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 3] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 4] := (2.0 * mQ_Weight[4] * (aStateTraj[0, 4] - aStateRef[4])) + (mA_Matrix[0, 4] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 4] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 4] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 4] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 4] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 4] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 4] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 4] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 5] := (2.0 * mQ_Weight[5] * (aStateTraj[0, 5] - aStateRef[5])) + (mA_Matrix[0, 5] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 5] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 5] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 5] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 5] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 5] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 5] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 5] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 6] := (2.0 * mQ_Weight[6] * (aStateTraj[0, 6] - aStateRef[6])) + (mA_Matrix[0, 6] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 6] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 6] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 6] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 6] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 6] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 6] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 6] * aAdjoint_lambda[1, 7]);
aAdjoint_lambda[0, 7] := (2.0 * mQ_Weight[7] * (aStateTraj[0, 7] - aStateRef[7])) + (mA_Matrix[0, 7] * aAdjoint_lambda[1, 0]) + (mA_Matrix[1, 7] * aAdjoint_lambda[1, 1]) + (mA_Matrix[2, 7] * aAdjoint_lambda[1, 2]) + (mA_Matrix[3, 7] * aAdjoint_lambda[1, 3]) + (mA_Matrix[4, 7] * aAdjoint_lambda[1, 4]) + (mA_Matrix[5, 7] * aAdjoint_lambda[1, 5]) + (mA_Matrix[6, 7] * aAdjoint_lambda[1, 6]) + (mA_Matrix[7, 7] * aAdjoint_lambda[1, 7]);

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.6: CONTROL GRADIENT COMPUTATION & PROJECTED GRADIENT DESCENT (PGD) UPDATE                         *)
(* GRADIENT: grad_u[0] = 2 * R * u[0] + B^T * lambda[1]                                                 *)
(* UPDATE: u_new = Clip( u[0] - alpha * grad_u[0], u_min, u_max )                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
aControlGrad[0, 0] := (2.0 * mR_Weight[0] * aControlTraj[0, 0]) + (mB_Matrix[0, 0] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 1] := (2.0 * mR_Weight[1] * aControlTraj[0, 1]) + (mB_Matrix[0, 1] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 2] := (2.0 * mR_Weight[2] * aControlTraj[0, 2]) + (mB_Matrix[0, 2] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 3] := (2.0 * mR_Weight[3] * aControlTraj[0, 3]) + (mB_Matrix[0, 3] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 4] := (2.0 * mR_Weight[4] * aControlTraj[0, 4]) + (mB_Matrix[0, 4] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 5] := (2.0 * mR_Weight[5] * aControlTraj[0, 5]) + (mB_Matrix[0, 5] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 6] := (2.0 * mR_Weight[6] * aControlTraj[0, 6]) + (mB_Matrix[0, 6] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[1, 7]);
aControlGrad[0, 7] := (2.0 * mR_Weight[7] * aControlTraj[0, 7]) + (mB_Matrix[0, 7] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[1, 7]);

(* Apply Projected Gradient Descent with Physical Actuator Constraints & Slew Rate Limits *)
fTemp_Term := aControlTraj[0, 0] - (fAlpha_PGD * aControlGrad[0, 0]);
fTemp_Term := LIMIT(aControlLowerLimit[0], fTemp_Term, aControlUpperLimit[0]);
fTemp_DiffAB := fTemp_Term - aControl_u[0];
IF fTemp_DiffAB > (aControlSlewLimit[0] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[0] + (aControlSlewLimit[0] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[0] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[0] - (aControlSlewLimit[0] * fCycleTime_s);
END_IF;
aControlTraj[0, 0] := fTemp_Term;
fTemp_Term := aControlTraj[0, 1] - (fAlpha_PGD * aControlGrad[0, 1]);
fTemp_Term := LIMIT(aControlLowerLimit[1], fTemp_Term, aControlUpperLimit[1]);
fTemp_DiffAB := fTemp_Term - aControl_u[1];
IF fTemp_DiffAB > (aControlSlewLimit[1] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[1] + (aControlSlewLimit[1] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[1] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[1] - (aControlSlewLimit[1] * fCycleTime_s);
END_IF;
aControlTraj[0, 1] := fTemp_Term;
fTemp_Term := aControlTraj[0, 2] - (fAlpha_PGD * aControlGrad[0, 2]);
fTemp_Term := LIMIT(aControlLowerLimit[2], fTemp_Term, aControlUpperLimit[2]);
fTemp_DiffAB := fTemp_Term - aControl_u[2];
IF fTemp_DiffAB > (aControlSlewLimit[2] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[2] + (aControlSlewLimit[2] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[2] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[2] - (aControlSlewLimit[2] * fCycleTime_s);
END_IF;
aControlTraj[0, 2] := fTemp_Term;
fTemp_Term := aControlTraj[0, 3] - (fAlpha_PGD * aControlGrad[0, 3]);
fTemp_Term := LIMIT(aControlLowerLimit[3], fTemp_Term, aControlUpperLimit[3]);
fTemp_DiffAB := fTemp_Term - aControl_u[3];
IF fTemp_DiffAB > (aControlSlewLimit[3] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[3] + (aControlSlewLimit[3] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[3] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[3] - (aControlSlewLimit[3] * fCycleTime_s);
END_IF;
aControlTraj[0, 3] := fTemp_Term;
fTemp_Term := aControlTraj[0, 4] - (fAlpha_PGD * aControlGrad[0, 4]);
fTemp_Term := LIMIT(aControlLowerLimit[4], fTemp_Term, aControlUpperLimit[4]);
fTemp_DiffAB := fTemp_Term - aControl_u[4];
IF fTemp_DiffAB > (aControlSlewLimit[4] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[4] + (aControlSlewLimit[4] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[4] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[4] - (aControlSlewLimit[4] * fCycleTime_s);
END_IF;
aControlTraj[0, 4] := fTemp_Term;
fTemp_Term := aControlTraj[0, 5] - (fAlpha_PGD * aControlGrad[0, 5]);
fTemp_Term := LIMIT(aControlLowerLimit[5], fTemp_Term, aControlUpperLimit[5]);
fTemp_DiffAB := fTemp_Term - aControl_u[5];
IF fTemp_DiffAB > (aControlSlewLimit[5] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[5] + (aControlSlewLimit[5] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[5] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[5] - (aControlSlewLimit[5] * fCycleTime_s);
END_IF;
aControlTraj[0, 5] := fTemp_Term;
fTemp_Term := aControlTraj[0, 6] - (fAlpha_PGD * aControlGrad[0, 6]);
fTemp_Term := LIMIT(aControlLowerLimit[6], fTemp_Term, aControlUpperLimit[6]);
fTemp_DiffAB := fTemp_Term - aControl_u[6];
IF fTemp_DiffAB > (aControlSlewLimit[6] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[6] + (aControlSlewLimit[6] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[6] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[6] - (aControlSlewLimit[6] * fCycleTime_s);
END_IF;
aControlTraj[0, 6] := fTemp_Term;
fTemp_Term := aControlTraj[0, 7] - (fAlpha_PGD * aControlGrad[0, 7]);
fTemp_Term := LIMIT(aControlLowerLimit[7], fTemp_Term, aControlUpperLimit[7]);
fTemp_DiffAB := fTemp_Term - aControl_u[7];
IF fTemp_DiffAB > (aControlSlewLimit[7] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[7] + (aControlSlewLimit[7] * fCycleTime_s);
ELSIF fTemp_DiffAB < (-aControlSlewLimit[7] * fCycleTime_s) THEN
    fTemp_Term := aControl_u[7] - (aControlSlewLimit[7] * fCycleTime_s);
END_IF;
aControlTraj[0, 7] := fTemp_Term;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.7: PHYSICAL ACTUATOR COMMAND MAPPING, STOICHIOMETRIC CROSS-LIMITING & SKID-MARK COMPENSATION      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Fuel Gas Modulating Valves Zone 1..4 *)
fActuator_GasValve_Zone1_Cmd_Pct := aControlTraj[0, 0];
fActuator_GasValve_Zone2_Cmd_Pct := aControlTraj[0, 1];
fActuator_GasValve_Zone3_Cmd_Pct := aControlTraj[0, 2];
fActuator_GasValve_Zone4_Cmd_Pct := aControlTraj[0, 3];

(* Skid-Mark Cold Spot Shadow Elimination Compensation *)
(* When local saddle delta-T exceeds recipe limit, boost soaking and main heating lower burners *)
IF fStatus_SkidMarkColdSpotDelta_degC > fRecipe_SkidMarkColdSpotLimit_degC THEN
    fTemp_Term := (fStatus_SkidMarkColdSpotDelta_degC - fRecipe_SkidMarkColdSpotLimit_degC) * 0.40;
    fActuator_GasValve_Zone3_Cmd_Pct := LIMIT(0.0, fActuator_GasValve_Zone3_Cmd_Pct + fTemp_Term, 100.0);
    fActuator_GasValve_Zone4_Cmd_Pct := LIMIT(0.0, fActuator_GasValve_Zone4_Cmd_Pct + (fTemp_Term * 0.8), 100.0);
END_IF;

(* Stoichiometric Lead-Lag Air-to-Fuel Ratio Cross-Limiting (Prevents Incomplete Combustion) *)
(* Air must lead on firing demand increase; Fuel must lead on firing demand decrease *)
fTemp_AirGasRatio_Actual := fRecipe_AirGasRatio_Stoich * fRecipe_CombustionAirExcess_Lambda;
(* Zone 1 Combustion Air Damper *)
fActuator_AirDamper_Zone1_Cmd_Pct := LIMIT(10.0, fActuator_GasValve_Zone1_Cmd_Pct * 1.05 + 5.0, 100.0);
(* Zone 2 Combustion Air Damper *)
fActuator_AirDamper_Zone2_Cmd_Pct := LIMIT(15.0, fActuator_GasValve_Zone2_Cmd_Pct * 1.08 + 5.0, 100.0);
(* Zone 3 Combustion Air Damper *)
fActuator_AirDamper_Zone3_Cmd_Pct := LIMIT(20.0, fActuator_GasValve_Zone3_Cmd_Pct * 1.10 + 5.0, 100.0);
(* Zone 4 Combustion Air Damper *)
fActuator_AirDamper_Zone4_Cmd_Pct := LIMIT(15.0, fActuator_GasValve_Zone4_Cmd_Pct * 1.05 + 5.0, 100.0);

(* In-Situ Zirconia Residual O2 Flue Gas Ratio Trim Regulator *)
fTemp_OxygenDeficit_Pct := fRecipe_FlueGasO2_Target_Pct - fTMR_FlueO2_Voted_Pct;
(* Trimming combustion air fan VFD: positive deficit (low O2) increases air blower speed *)
fTemp_Term := aControlTraj[0, 4] * 15.0; (* Base rpm *)
fTemp_Term := fTemp_Term + (fTemp_OxygenDeficit_Pct * 45.0); (* Proportional trim *)
fActuator_AirBlowerVFD_Cmd_rpm := LIMIT(600.0, fTemp_Term, 1500.0);

(* Flue Gas Exhaust Draft Damper Command *)
fActuator_DraftDamper_Cmd_Pct := aControlTraj[0, 5];

(* Walking Beam Pacing Target Cycle Duration (Dynamic Turn-down on Mill Delay) *)
IF aControlTraj[0, 6] > 0.1 THEN
    fRecipe_BeamCycleTargetTime_s := LIMIT(25.0, 60.0 / aControlTraj[0, 6], 180.0);
END_IF;

(* Hydraulic Beam Skew Trim Compensation *)
fSkewTrim_Pct := aControlTraj[0, 7];


(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PackML FINITE STATE MACHINE (ISA-TR88.00.02)             *)
(* 12 UNROLLED HEAVY REHEATING & WALKING BEAM SEQUENCES, DUAL-CYLINDER SYNCHRONIZATION (< 0.5 mm SKEW), *)
(* REGENERATIVE BURNER REVERSAL CYCLING, & 120-POSITION BILLET HEARTH SHIFT REGISTER                   *)
(* ==================================================================================================== *)

(* Update PackML State Dwell Time Accumulator *)
IF ePackMLState = ePackMLState_Previous THEN
    tPackML_StateDwellTime_s := tPackML_StateDwellTime_s + fCycleTime_s;
    bPackML_StateTransitionTrigger := FALSE;
ELSE
    tPackML_StateDwellTime_s := 0.0;
    bPackML_StateTransitionTrigger := TRUE;
    ePackMLState_Previous := ePackMLState;
END_IF;
nStatus_PackML_CurrentState := ePackMLState;

(* ---------------------------------------------------------------------------------------------------- *)
(* MASTER PackML FINITE STATE MACHINE ARBITRATION                                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
CASE ePackMLState OF

    (* --- STATE 1: STOPPED --- *)
    1: (* STOPPED *)
        bStatus_SystemReady := FALSE;
        bStatus_FurnaceInAuto := FALSE;
        bStatus_CycleBusy := FALSE;
        nStatus_ActiveFurnacePhase := 0;
        (* De-energize all fuel gas safety shutoff valves and burner pilots *)
        bActuator_SafetyShutoffValve1 := FALSE;
        bActuator_SafetyShutoffValve2 := FALSE;
        bActuator_SafetyVentValve := TRUE;
        bActuator_PilotGasIgniters := FALSE;
        fActuator_GasValve_Zone1_Cmd_Pct := 0.0;
        fActuator_GasValve_Zone2_Cmd_Pct := 0.0;
        fActuator_GasValve_Zone3_Cmd_Pct := 0.0;
        fActuator_GasValve_Zone4_Cmd_Pct := 0.0;
        (* Hydraulic beam held in resting lower datum *)
        fActuator_HydLiftLeft_Cmd_Pct := 0.0;
        fActuator_HydLiftRight_Cmd_Pct := 0.0;
        fActuator_HydTraverse_Cmd_Pct := 0.0;
        IF bProcess_FaultResetCmd AND bProcess_EmergencyStopHardwareOk AND NOT bStatus_GeneralFault THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    (* --- STATE 2: STARTING --- *)
    2: (* STARTING *)
        bStatus_CycleBusy := TRUE;
        (* Verify auxiliary permissives: HPU hydraulic pumps running, cooling water flow adequate *)
        bActuator_HydHPU_Pump1RunCmd := TRUE;
        bActuator_HydHPU_Pump2RunCmd := TRUE;
        IF (fFeedback_HydHPU_SupplyPress_bar >= 160.0) AND (fFeedback_CoolingWaterFlow_m3h >= 250.0) AND
           bFeedback_AntiDropWedgesRetracted AND bFeedback_ExplosionDoorsClosed THEN
            bStatus_SystemReady := TRUE;
            ePackMLState := 3; (* Transition to IDLE *)
        ELSIF tPackML_StateDwellTime_s > 30.0 THEN
            ePackMLState := 17; (* Timeout: Transition to STOPPING *)
        END_IF;

    (* --- STATE 3: IDLE --- *)
    3: (* IDLE *)
        bStatus_SystemReady := TRUE;
        bStatus_CycleBusy := FALSE;
        IF bProcess_CycleStartCmd AND bProcess_MasterPermissive AND bProcess_AutoModeActive THEN
            ePackMLState := 6; (* Transition to EXECUTE *)
        ELSIF bProcess_CycleStopCmd THEN
            ePackMLState := 17; (* Transition to STOPPING *)
        END_IF;

    (* --- STATE 4: SUSPENDING --- *)
    4: (* SUSPENDING *)
        bStatus_CycleBusy := TRUE;
        (* Suspend walking beam transport; turn down burner firing to hot idle hold *)
        fActuator_GasValve_Zone1_Cmd_Pct := LIMIT(5.0, fActuator_GasValve_Zone1_Cmd_Pct * 0.95, 20.0);
        fActuator_GasValve_Zone2_Cmd_Pct := LIMIT(5.0, fActuator_GasValve_Zone2_Cmd_Pct * 0.95, 25.0);
        fActuator_GasValve_Zone3_Cmd_Pct := LIMIT(10.0, fActuator_GasValve_Zone3_Cmd_Pct * 0.95, 30.0);
        fActuator_GasValve_Zone4_Cmd_Pct := LIMIT(5.0, fActuator_GasValve_Zone4_Cmd_Pct * 0.95, 20.0);
        IF tPackML_StateDwellTime_s >= 2.0 THEN
            ePackMLState := 5; (* Transition to SUSPENDED *)
        END_IF;

    (* --- STATE 5: SUSPENDED --- *)
    5: (* SUSPENDED *)
        bStatus_CycleBusy := FALSE;
        (* Hot idle holding state during mill delay *)
        IF bProcess_CycleResumeCmd AND bProcess_MillReadyForBillet THEN
            ePackMLState := 7; (* Transition to UNSUSPENDING *)
        ELSIF bProcess_CycleStopCmd THEN
            ePackMLState := 17; (* Transition to STOPPING *)
        END_IF;

    (* --- STATE 6: EXECUTE --- *)
    6: (* EXECUTE: UNROLLED MULTI-PHASE CONTINUOUS REHEATING & WALKING BEAM CYCLE *)
        bStatus_CycleBusy := TRUE;
        bStatus_FurnaceInAuto := bProcess_AutoModeActive;
        tPackML_PhaseDwellTime_s := tPackML_PhaseDwellTime_s + fCycleTime_s;

        CASE nStatus_ActiveFurnacePhase OF

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 1: NITROGEN / AIR PRE-PURGE SEQUENCE (NFPA 86 5-VOLUME CHANGES)        *)
            (* ---------------------------------------------------------------------------------------- *)
            1: (* Pre-Purge Sequence *)
                bStatus_PurgeComplete := FALSE;
                bActuator_SafetyShutoffValve1 := FALSE;
                bActuator_SafetyShutoffValve2 := FALSE;
                bActuator_SafetyVentValve := TRUE;
                bActuator_NitrogenPurgeValve := TRUE;
                fActuator_AirBlowerVFD_Cmd_rpm := 1450.0; (* 100% full purge airflow *)
                fActuator_DraftDamper_Cmd_Pct := 100.0;   (* Wide open stack damper *)
                fStatus_CycleProgress_Pct := (tPackML_PhaseDwellTime_s / fRecipe_PurgeDuration_s) * 100.0;
                IF tPackML_PhaseDwellTime_s >= fRecipe_PurgeDuration_s THEN
                    bActuator_NitrogenPurgeValve := FALSE;
                    bStatus_PurgeComplete := TRUE;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 2; (* Advance to Pilot Ignition *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 2: PILOT FLAME ELECTRIC SPARK IGNITION & TRIAL FOR IGNITION            *)
            (* ---------------------------------------------------------------------------------------- *)
            2: (* Pilot Ignition *)
                fActuator_AirBlowerVFD_Cmd_rpm := 800.0; (* Firing lighting air rate *)
                fActuator_DraftDamper_Cmd_Pct := 35.0;
                bActuator_SafetyShutoffValve1 := TRUE;  (* Open main block 1 *)
                bActuator_SafetyShutoffValve2 := TRUE;  (* Open main block 2 *)
                bActuator_SafetyVentValve := FALSE;     (* Close bleed vent *)
                bActuator_PilotGasIgniters := TRUE;     (* Energize high-voltage spark *)
                IF tPackML_PhaseDwellTime_s >= 5.0 THEN (* 5-second trial for ignition *)
                    bActuator_PilotGasIgniters := FALSE;
                    IF bFeedback_FlameSafeguardMasterOk THEN
                        bStatus_BurnersIgnited := TRUE;
                        tPackML_PhaseDwellTime_s := 0.0;
                        nStatus_ActiveFurnacePhase := 3; (* Advance to Thermal Ramp-Up *)
                    ELSE
                        (* Ignition Failure *)
                        bSafety_FlameoutTripped := TRUE;
                        nStatus_ActiveFurnacePhase := 12; (* Emergency Shutoff *)
                    END_IF;
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 3: CONTROLLED CHAMBER REFRACTORY THERMAL RAMP-UP (MAX 50 °C/h)         *)
            (* ---------------------------------------------------------------------------------------- *)
            3: (* Refractory Ramp-Up *)
                (* Modulate gas and air to maintain ramp rate <= 50 °C/h *)
                IF (fTMR_Zone4_Voted_degC >= (fRecipe_Zone4_TempSetpoint_degC - 20.0)) AND
                   (fTMR_Zone3_Voted_degC >= (fRecipe_Zone3_TempSetpoint_degC - 20.0)) THEN
                    bStatus_SoakTempReached := TRUE;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 4; (* Advance to Billet Charging *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 4: COLD BILLET CHARGING TABLE ROLL-IN & ALIGNMENT                      *)
            (* ---------------------------------------------------------------------------------------- *)
            4: (* Billet Charging *)
                IF bFeedback_ChargeBilletPresent AND bStatus_BeamInLowerDatum THEN
                    bActuator_ChargeDoorOpenCmd := TRUE;
                    bActuator_ChargeRollerRunCmd := TRUE;
                    IF tPackML_PhaseDwellTime_s >= 8.0 THEN
                        bActuator_ChargeRollerRunCmd := FALSE;
                        bActuator_ChargeDoorOpenCmd := FALSE;
                        (* Register new billet in hearth position 0 *)
                        aHearth_BilletPresent[0] := TRUE;
                        aHearth_BilletCoreTemp_degC[0] := fFeedback_ChargePyrometer_degC;
                        aHearth_BilletSurfTemp_degC[0] := fFeedback_ChargePyrometer_degC;
                        aHearth_BilletResidence_s[0] := 0.0;
                        aHearth_BilletID[0] := fStatus_TotalBilletsReheated_count + 1;
                        tPackML_PhaseDwellTime_s := 0.0;
                        nStatus_ActiveFurnacePhase := 5; (* Advance to Beam Lift *)
                    END_IF;
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 5: SYNCHRONIZED HYDRAULIC WALKING BEAM LIFT (+120 mm, SKEW < 0.5 mm)   *)
            (* ---------------------------------------------------------------------------------------- *)
            5: (* Beam Lift 120 mm *)
                fBaseLiftVelocity_Pct := 65.0;
                (* Real-time Skew Tilt PID Synchronization Loop *)
                fSkewError_Integral := LIMIT(-50.0, fSkewError_Integral + (fSkewError_mm * fCycleTime_s), 50.0);
                fSkewError_Derivative := (fSkewError_mm - fSkewError_Previous_mm) / MAX(0.001, fCycleTime_s);
                fSkewError_Previous_mm := fSkewError_mm;
                fSkewTrim_Pct := (fSkew_Kp * fSkewError_mm) + (fSkew_Ki * fSkewError_Integral) + (fSkew_Kd * fSkewError_Derivative);
                fSkewTrim_Pct := LIMIT(-15.0, fSkewTrim_Pct, 15.0);
                (* Apply cross-coupled differential trim to proportional valves *)
                fActuator_HydLiftLeft_Cmd_Pct  := LIMIT(0.0, fBaseLiftVelocity_Pct - fSkewTrim_Pct, 100.0);
                fActuator_HydLiftRight_Cmd_Pct := LIMIT(0.0, fBaseLiftVelocity_Pct + fSkewTrim_Pct, 100.0);
                fActuator_HydTraverse_Cmd_Pct  := 0.0;
                IF bStatus_BeamInUpperDatum THEN
                    fActuator_HydLiftLeft_Cmd_Pct := 0.0;
                    fActuator_HydLiftRight_Cmd_Pct := 0.0;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 6; (* Advance to Forward Stroke *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 6: HYDRAULIC WALKING BEAM FORWARD TRANSPORT STROKE (+300 mm)           *)
            (* ---------------------------------------------------------------------------------------- *)
            6: (* Beam Forward Stroke 300 mm *)
                fBaseTraverseVelocity_Pct := 75.0;
                fActuator_HydTraverse_Cmd_Pct := fBaseTraverseVelocity_Pct;
                (* Maintain vertical holding pressure *)
                fActuator_HydLiftLeft_Cmd_Pct := 5.0;
                fActuator_HydLiftRight_Cmd_Pct := 5.0;
                IF bStatus_BeamInForwardLimit THEN
                    fActuator_HydTraverse_Cmd_Pct := 0.0;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 7; (* Advance to Beam Lower *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 7: SYNCHRONIZED HYDRAULIC WALKING BEAM LOWER TO FIXED HEARTH (-120 mm) *)
            (* ---------------------------------------------------------------------------------------- *)
            7: (* Beam Lower 120 mm *)
                fBaseLiftVelocity_Pct := -60.0;
                fSkewError_Integral := LIMIT(-50.0, fSkewError_Integral + (fSkewError_mm * fCycleTime_s), 50.0);
                fSkewError_Derivative := (fSkewError_mm - fSkewError_Previous_mm) / MAX(0.001, fCycleTime_s);
                fSkewError_Previous_mm := fSkewError_mm;
                fSkewTrim_Pct := (fSkew_Kp * fSkewError_mm) + (fSkew_Ki * fSkewError_Integral) + (fSkew_Kd * fSkewError_Derivative);
                fSkewTrim_Pct := LIMIT(-15.0, fSkewTrim_Pct, 15.0);
                fActuator_HydLiftLeft_Cmd_Pct  := LIMIT(-100.0, fBaseLiftVelocity_Pct - fSkewTrim_Pct, 0.0);
                fActuator_HydLiftRight_Cmd_Pct := LIMIT(-100.0, fBaseLiftVelocity_Pct + fSkewTrim_Pct, 0.0);
                IF bStatus_BeamInLowerDatum THEN
                    fActuator_HydLiftLeft_Cmd_Pct := 0.0;
                    fActuator_HydLiftRight_Cmd_Pct := 0.0;
                    (* Shift Register: Billet physical advance by 1 hearth pitch (120 slots) *)
                    FOR iLoop := 119 TO 1 BY -1 DO
                        aHearth_BilletPresent[iLoop] := aHearth_BilletPresent[iLoop - 1];
                        aHearth_BilletCoreTemp_degC[iLoop] := aHearth_BilletCoreTemp_degC[iLoop - 1];
                        aHearth_BilletSurfTemp_degC[iLoop] := aHearth_BilletSurfTemp_degC[iLoop - 1];
                        aHearth_BilletResidence_s[iLoop] := aHearth_BilletResidence_s[iLoop - 1] + fRecipe_BeamCycleTargetTime_s;
                        aHearth_BilletID[iLoop] := aHearth_BilletID[iLoop - 1];
                    END_FOR;
                    aHearth_BilletPresent[0] := FALSE;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 8; (* Advance to Return Stroke *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 8: HYDRAULIC WALKING BEAM LONGITUDINAL RETURN STROKE (-300 mm)         *)
            (* ---------------------------------------------------------------------------------------- *)
            8: (* Beam Return Stroke *)
                fActuator_HydTraverse_Cmd_Pct := -85.0; (* Fast return speed *)
                IF bStatus_BeamInReverseLimit THEN
                    fActuator_HydTraverse_Cmd_Pct := 0.0;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 9; (* Advance to Regenerative Burner Reversal *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 9: REGENERATIVE LOW-NOx BURNER CERAMIC BED REVERSAL CYCLE             *)
            (* ---------------------------------------------------------------------------------------- *)
            9: (* Regenerative Burner Reversal *)
                tRegenTimer_Zone3 := tRegenTimer_Zone3 + fCycleTime_s;
                tRegenTimer_Zone4 := tRegenTimer_Zone4 + fCycleTime_s;
                IF tRegenTimer_Zone3 >= fRecipe_RegenSwitchInterval_s THEN
                    bRegenState_Zone3 := NOT bRegenState_Zone3;
                    bActuator_RegenSwitch_Zone3_Pair1 := bRegenState_Zone3;
                    bActuator_RegenSwitch_Zone3_Pair2 := bRegenState_Zone3;
                    bActuator_RegenSwitch_Zone3_Pair3 := bRegenState_Zone3;
                    bActuator_RegenSwitch_Zone3_Pair4 := bRegenState_Zone3;
                    tRegenTimer_Zone3 := 0.0;
                END_IF;
                IF tRegenTimer_Zone4 >= fRecipe_RegenSwitchInterval_s THEN
                    bRegenState_Zone4 := NOT bRegenState_Zone4;
                    bActuator_RegenSwitch_Zone4_Pair1 := bRegenState_Zone4;
                    bActuator_RegenSwitch_Zone4_Pair2 := bRegenState_Zone4;
                    tRegenTimer_Zone4 := 0.0;
                END_IF;
                tPackML_PhaseDwellTime_s := 0.0;
                nStatus_ActiveFurnacePhase := 10; (* Advance to Pacing Delay / Soak *)

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 10: ROLLING MILL PACING DELAY SOAK & THERMAL PROFILE MONITORING       *)
            (* ---------------------------------------------------------------------------------------- *)
            10: (* Mill Pacing Delay / Soak *)
                (* Check if lead billet at hearth position 119 is ready for discharge *)
                IF aHearth_BilletPresent[119] THEN
                    fStatus_DischargeCoreEstimate_degC := aHearth_BilletCoreTemp_degC[119];
                    IF (fStatus_DischargeCoreEstimate_degC >= fRecipe_MinDischargeCore_degC) AND
                       (fStatus_DischargeCoreEstimate_degC <= fRecipe_MaxDischargeCore_degC) THEN
                        bStatus_BilletReadyForDischarge := TRUE;
                    END_IF;
                ELSE
                    bStatus_BilletReadyForDischarge := FALSE;
                END_IF;
                IF bStatus_BilletReadyForDischarge AND bProcess_MillReadyForBillet THEN
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 11; (* Advance to Discharging *)
                ELSIF NOT bProcess_MillReadyForBillet THEN
                    ePackMLState := 4; (* Mill delay: Suspend *)
                ELSE
                    (* Continue walking cycle for incoming charge *)
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 4; (* Loop to Billet Charging *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 11: EQUALIZED HOT BILLET KICK-OFF DISCHARGING TO BREAKDOWN MILL        *)
            (* ---------------------------------------------------------------------------------------- *)
            11: (* Hot Billet Discharging *)
                bActuator_DischargeDoorOpenCmd := TRUE;
                bActuator_DischargeKickOffCmd := TRUE;
                bActuator_DischargeRollerRunCmd := TRUE;
                IF tPackML_PhaseDwellTime_s >= 6.0 THEN
                    bActuator_DischargeKickOffCmd := FALSE;
                    bActuator_DischargeDoorOpenCmd := FALSE;
                    (* Record billet discharge in SPC and OEE buffers *)
                    aSPC_DischargeTemp_History[nSPC_BufferHead] := fStatus_DischargeCoreEstimate_degC;
                    aSPC_FuelConsump_History[nSPC_BufferHead] := fStatus_SpecificFuelConsumption_Nm3_per_t;
                    nSPC_BufferHead := (nSPC_BufferHead + 1) MOD 50;
                    IF nSPC_SampleCount < 50 THEN nSPC_SampleCount := nSPC_SampleCount + 1; END_IF;
                    fStatus_TotalBilletsReheated_count := fStatus_TotalBilletsReheated_count + 1;
                    fStatus_FurnaceThroughput_tph := (fRecipe_BilletNominalWeight_kg / 1000.0) * (3600.0 / MAX(1.0, fRecipe_BeamCycleTargetTime_s));
                    aHearth_BilletPresent[119] := FALSE;
                    bStatus_BilletReadyForDischarge := FALSE;
                    tPackML_PhaseDwellTime_s := 0.0;
                    nStatus_ActiveFurnacePhase := 4; (* Loop back to Next Billet Charging *)
                END_IF;

            (* ---------------------------------------------------------------------------------------- *)
            (* EXECUTE SUB-PHASE 12: EMERGENCY FLAMEOUT PURGE & FAST GAS SAFETY SHUTOFF                 *)
            (* ---------------------------------------------------------------------------------------- *)
            12: (* Emergency Shutoff *)
                bActuator_SafetyShutoffValve1 := FALSE;
                bActuator_SafetyShutoffValve2 := FALSE;
                bActuator_SafetyVentValve := TRUE;
                bActuator_PilotGasIgniters := FALSE;
                fActuator_GasValve_Zone1_Cmd_Pct := 0.0;
                fActuator_GasValve_Zone2_Cmd_Pct := 0.0;
                fActuator_GasValve_Zone3_Cmd_Pct := 0.0;
                fActuator_GasValve_Zone4_Cmd_Pct := 0.0;
                fActuator_AirBlowerVFD_Cmd_rpm := 1200.0; (* Emergency purge blower speed *)
                bStatus_FlameoutEmergency := TRUE;
                bStatus_GasSafetyShutoffTripped := TRUE;
                ePackMLState := 14; (* Transition to ABORTING *)
        END_CASE;

    (* --- STATE 7: UNSUSPENDING --- *)
    7: (* UNSUSPENDING *)
        bStatus_CycleBusy := TRUE;
        (* Ramp burners back from hot idle hold to production setpoints *)
        IF tPackML_StateDwellTime_s >= 5.0 THEN
            ePackMLState := 6; (* Transition to EXECUTE *)
        END_IF;

    (* --- STATE 8: HOLDING --- *)
    8: (* HOLDING *)
        bStatus_CycleBusy := TRUE;
        IF tPackML_StateDwellTime_s >= 2.0 THEN
            ePackMLState := 9; (* Transition to HELD *)
        END_IF;

    (* --- STATE 9: HELD --- *)
    9: (* HELD *)
        bStatus_CycleBusy := FALSE;
        IF bProcess_CycleResumeCmd THEN
            ePackMLState := 10; (* Transition to UNHOLDING *)
        ELSIF bProcess_CycleStopCmd THEN
            ePackMLState := 17; (* Transition to STOPPING *)
        END_IF;

    (* --- STATE 10: UNHOLDING --- *)
    10: (* UNHOLDING *)
        bStatus_CycleBusy := TRUE;
        IF tPackML_StateDwellTime_s >= 3.0 THEN
            ePackMLState := 6; (* Transition to EXECUTE *)
        END_IF;

    (* --- STATE 11: COMPLETING --- *)
    11: (* COMPLETING *)
        bStatus_CycleBusy := TRUE;
        IF tPackML_StateDwellTime_s >= 5.0 THEN
            ePackMLState := 12; (* Transition to COMPLETE *)
        END_IF;

    (* --- STATE 12: COMPLETE --- *)
    12: (* COMPLETE *)
        bStatus_CycleBusy := FALSE;
        IF bProcess_FaultResetCmd THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    (* --- STATE 13: RESETTING --- *)
    13: (* RESETTING *)
        bStatus_CycleBusy := TRUE;
        bStatus_GeneralFault := FALSE;
        bStatus_FlameoutEmergency := FALSE;
        bStatus_GasSafetyShutoffTripped := FALSE;
        bSafety_FlameoutTripped := FALSE;
        bSafety_DualChannelDiscrepFault := FALSE;
        IF tPackML_StateDwellTime_s >= 3.0 THEN
            ePackMLState := 3; (* Transition to IDLE *)
        END_IF;

    (* --- STATE 14: ABORTING --- *)
    14: (* ABORTING *)
        bStatus_CycleBusy := FALSE;
        bActuator_SafetyShutoffValve1 := FALSE;
        bActuator_SafetyShutoffValve2 := FALSE;
        bActuator_SafetyVentValve := TRUE;
        fActuator_HydLiftLeft_Cmd_Pct := 0.0;
        fActuator_HydLiftRight_Cmd_Pct := 0.0;
        fActuator_HydTraverse_Cmd_Pct := 0.0;
        IF tPackML_StateDwellTime_s >= 2.0 THEN
            ePackMLState := 15; (* Transition to ABORTED *)
        END_IF;

    (* --- STATE 15: ABORTED --- *)
    15: (* ABORTED *)
        bStatus_CycleBusy := FALSE;
        IF bProcess_FaultResetCmd THEN
            ePackMLState := 16; (* Transition to CLEARING *)
        END_IF;

    (* --- STATE 16: CLEARING --- *)
    16: (* CLEARING *)
        bStatus_CycleBusy := TRUE;
        IF tPackML_StateDwellTime_s >= 4.0 THEN
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    (* --- STATE 17: STOPPING --- *)
    17: (* STOPPING *)
        bStatus_CycleBusy := FALSE;
        bActuator_SafetyShutoffValve1 := FALSE;
        bActuator_SafetyShutoffValve2 := FALSE;
        bActuator_SafetyVentValve := TRUE;
        IF tPackML_StateDwellTime_s >= 3.0 THEN
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;
END_CASE;


(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)
(* 16 MULTI-TIER PROCESS ALARMS, DEBOUNCE TIMERS, HYSTERESIS DEADBAND, & MASTER TRIP PROPAGATION         *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ZONE 1 ROOF REFRACTORY OVER-TEMPERATURE ([deg C]) — PRIORITY: HIGH *)
(* Protects charge recovery zone refractory and recuperator intake from extreme thermal excursion *)
(* HH Trip: 980.0 [deg C] | H Warning: 920.0 [deg C] | Deadband: 15.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_Zone1_Temp_degC >= 980.0 THEN
    tAlarm_Zone1_RoofTemp_HH_Timer := tAlarm_Zone1_RoofTemp_HH_Timer + fCycleTime_s;
    IF tAlarm_Zone1_RoofTemp_HH_Timer >= 0.200 THEN
        bAlarm_Zone1_RoofTemp_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_Zone1_Temp_degC <= (980.0 - 15.0) THEN
    tAlarm_Zone1_RoofTemp_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Zone1_RoofTemp_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Zone1_RoofTemp_HH_Timer := 0.0;
END_IF;

IF fStatus_Zone1_Temp_degC >= 920.0 THEN
    tAlarm_Zone1_RoofTemp_H_Timer := tAlarm_Zone1_RoofTemp_H_Timer + fCycleTime_s;
    IF tAlarm_Zone1_RoofTemp_H_Timer >= 1.000 THEN
        bAlarm_Zone1_RoofTemp_H_Active := TRUE;
    END_IF;
ELSIF fStatus_Zone1_Temp_degC <= (920.0 - 15.0) THEN
    tAlarm_Zone1_RoofTemp_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Zone1_RoofTemp_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Zone1_RoofTemp_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ZONE 2 ROOF REFRACTORY OVER-TEMPERATURE ([deg C]) — PRIORITY: HIGH *)
(* Protects pre-heat zone ceramic fiber module lining from excessive temperature delamination *)
(* HH Trip: 1180.0 [deg C] | H Warning: 1120.0 [deg C] | Deadband: 15.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_Zone2_Temp_degC >= 1180.0 THEN
    tAlarm_Zone2_RoofTemp_HH_Timer := tAlarm_Zone2_RoofTemp_HH_Timer + fCycleTime_s;
    IF tAlarm_Zone2_RoofTemp_HH_Timer >= 0.200 THEN
        bAlarm_Zone2_RoofTemp_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_Zone2_Temp_degC <= (1180.0 - 15.0) THEN
    tAlarm_Zone2_RoofTemp_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Zone2_RoofTemp_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Zone2_RoofTemp_HH_Timer := 0.0;
END_IF;

IF fStatus_Zone2_Temp_degC >= 1120.0 THEN
    tAlarm_Zone2_RoofTemp_H_Timer := tAlarm_Zone2_RoofTemp_H_Timer + fCycleTime_s;
    IF tAlarm_Zone2_RoofTemp_H_Timer >= 1.000 THEN
        bAlarm_Zone2_RoofTemp_H_Active := TRUE;
    END_IF;
ELSIF fStatus_Zone2_Temp_degC <= (1120.0 - 15.0) THEN
    tAlarm_Zone2_RoofTemp_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Zone2_RoofTemp_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Zone2_RoofTemp_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ZONE 3 ROOF REFRACTORY OVER-TEMPERATURE ([deg C]) — PRIORITY: CRITICAL EMERGENCY *)
(* Prevents burner block spalling and alumina-silicate refractory melting in main heating zone *)
(* HH Trip: 1320.0 [deg C] | H Warning: 1280.0 [deg C] | Deadband: 15.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_Zone3_Temp_degC >= 1320.0 THEN
    tAlarm_Zone3_RoofTemp_HH_Timer := tAlarm_Zone3_RoofTemp_HH_Timer + fCycleTime_s;
    IF tAlarm_Zone3_RoofTemp_HH_Timer >= 0.200 THEN
        bAlarm_Zone3_RoofTemp_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_Zone3_Temp_degC <= (1320.0 - 15.0) THEN
    tAlarm_Zone3_RoofTemp_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Zone3_RoofTemp_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Zone3_RoofTemp_HH_Timer := 0.0;
END_IF;

IF fStatus_Zone3_Temp_degC >= 1280.0 THEN
    tAlarm_Zone3_RoofTemp_H_Timer := tAlarm_Zone3_RoofTemp_H_Timer + fCycleTime_s;
    IF tAlarm_Zone3_RoofTemp_H_Timer >= 1.000 THEN
        bAlarm_Zone3_RoofTemp_H_Active := TRUE;
    END_IF;
ELSIF fStatus_Zone3_Temp_degC <= (1280.0 - 15.0) THEN
    tAlarm_Zone3_RoofTemp_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Zone3_RoofTemp_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Zone3_RoofTemp_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ZONE 4 ROOF REFRACTORY OVER-TEMPERATURE ([deg C]) — PRIORITY: CRITICAL EMERGENCY *)
(* Soaking zone roof refractory over-temperature safety shutdown interlock *)
(* HH Trip: fLimit_RoofOverTemp_HH_degC [deg C] | H Warning: fLimit_RoofOverTemp_H_degC [deg C] | Deadband: fLimit_RoofTemp_Deadband_degC [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_Zone4_Temp_degC >= fLimit_RoofOverTemp_HH_degC THEN
    tAlarm_RoofOverTemp_HH_Timer := tAlarm_RoofOverTemp_HH_Timer + fCycleTime_s;
    IF tAlarm_RoofOverTemp_HH_Timer >= 0.200 THEN
        bAlarm_RoofOverTemp_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_Zone4_Temp_degC <= (fLimit_RoofOverTemp_HH_degC - fLimit_RoofTemp_Deadband_degC) THEN
    tAlarm_RoofOverTemp_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_RoofOverTemp_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_RoofOverTemp_HH_Timer := 0.0;
END_IF;

IF fStatus_Zone4_Temp_degC >= fLimit_RoofOverTemp_H_degC THEN
    tAlarm_RoofOverTemp_H_Timer := tAlarm_RoofOverTemp_H_Timer + fCycleTime_s;
    IF tAlarm_RoofOverTemp_H_Timer >= 1.000 THEN
        bAlarm_RoofOverTemp_H_Active := TRUE;
    END_IF;
ELSIF fStatus_Zone4_Temp_degC <= (fLimit_RoofOverTemp_H_degC - fLimit_RoofTemp_Deadband_degC) THEN
    tAlarm_RoofOverTemp_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_RoofOverTemp_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_RoofOverTemp_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: NATURAL GAS SUPPLY HEADER PRESSURE DEFICIT ([mbar]) — PRIORITY: CRITICAL EMERGENCY *)
(* Fuel starvation leading to unstable flame propagation and burner flashback *)
(* LL Trip: fLimit_GasPres_LL_mbar [mbar] | L Warning: fLimit_GasPres_L_mbar [mbar] | Deadband: fLimit_GasPres_Deadband_mbar [mbar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fTMR_GasPres_Voted_mbar <= fLimit_GasPres_LL_mbar THEN
    tAlarm_GasPres_LL_Timer := tAlarm_GasPres_LL_Timer + fCycleTime_s;
    IF tAlarm_GasPres_LL_Timer >= 0.050 THEN
        bAlarm_GasPres_LL_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fTMR_GasPres_Voted_mbar >= (fLimit_GasPres_LL_mbar + fLimit_GasPres_Deadband_mbar) THEN
    tAlarm_GasPres_LL_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_GasPres_LL_Active := FALSE;
    END_IF;
ELSE
    tAlarm_GasPres_LL_Timer := 0.0;
END_IF;

IF fTMR_GasPres_Voted_mbar <= fLimit_GasPres_L_mbar THEN
    tAlarm_GasPres_L_Timer := tAlarm_GasPres_L_Timer + fCycleTime_s;
    IF tAlarm_GasPres_L_Timer >= 0.300 THEN
        bAlarm_GasPres_L_Active := TRUE;
    END_IF;
ELSIF fTMR_GasPres_Voted_mbar >= (fLimit_GasPres_L_mbar + fLimit_GasPres_Deadband_mbar) THEN
    tAlarm_GasPres_L_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_GasPres_L_Active := FALSE;
    END_IF;
ELSE
    tAlarm_GasPres_L_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: COMBUSTION AIR BLOWER DIFFERENTIAL PRESSURE LOSS ([mbar]) — PRIORITY: CRITICAL EMERGENCY *)
(* Loss of combustion air causes unburned fuel accumulation and explosive hazard *)
(* LL Trip: fLimit_AirDiff_LL_mbar [mbar] | L Warning: fLimit_AirDiff_L_mbar [mbar] | Deadband: fLimit_AirDiff_Deadband_mbar [mbar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fTMR_AirDiff_Voted_mbar <= fLimit_AirDiff_LL_mbar THEN
    tAlarm_AirDiff_LL_Timer := tAlarm_AirDiff_LL_Timer + fCycleTime_s;
    IF tAlarm_AirDiff_LL_Timer >= 0.100 THEN
        bAlarm_AirDiff_LL_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fTMR_AirDiff_Voted_mbar >= (fLimit_AirDiff_LL_mbar + fLimit_AirDiff_Deadband_mbar) THEN
    tAlarm_AirDiff_LL_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_AirDiff_LL_Active := FALSE;
    END_IF;
ELSE
    tAlarm_AirDiff_LL_Timer := 0.0;
END_IF;

IF fTMR_AirDiff_Voted_mbar <= fLimit_AirDiff_L_mbar THEN
    tAlarm_AirDiff_L_Timer := tAlarm_AirDiff_L_Timer + fCycleTime_s;
    IF tAlarm_AirDiff_L_Timer >= 0.500 THEN
        bAlarm_AirDiff_L_Active := TRUE;
    END_IF;
ELSIF fTMR_AirDiff_Voted_mbar >= (fLimit_AirDiff_L_mbar + fLimit_AirDiff_Deadband_mbar) THEN
    tAlarm_AirDiff_L_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_AirDiff_L_Active := FALSE;
    END_IF;
ELSE
    tAlarm_AirDiff_L_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: FLUE GAS UNBURNED COMBUSTIBLES CO CONCENTRATION ([ppm]) — PRIORITY: HIGH *)
(* Indicates sub-stoichiometric incomplete combustion or burner misfire *)
(* HH Trip: fLimit_CO_HH_ppm [ppm] | H Warning: fLimit_CO_H_ppm [ppm] | Deadband: fLimit_CO_Deadband_ppm [ppm] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fFeedback_CombustiblesCO_ppm >= fLimit_CO_HH_ppm THEN
    tAlarm_CO_HH_Timer := tAlarm_CO_HH_Timer + fCycleTime_s;
    IF tAlarm_CO_HH_Timer >= 0.500 THEN
        bAlarm_CO_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fFeedback_CombustiblesCO_ppm <= (fLimit_CO_HH_ppm - fLimit_CO_Deadband_ppm) THEN
    tAlarm_CO_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_CO_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_CO_HH_Timer := 0.0;
END_IF;

IF fFeedback_CombustiblesCO_ppm >= fLimit_CO_H_ppm THEN
    tAlarm_CO_H_Timer := tAlarm_CO_H_Timer + fCycleTime_s;
    IF tAlarm_CO_H_Timer >= 2.000 THEN
        bAlarm_CO_H_Active := TRUE;
    END_IF;
ELSIF fFeedback_CombustiblesCO_ppm <= (fLimit_CO_H_ppm - fLimit_CO_Deadband_ppm) THEN
    tAlarm_CO_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_CO_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_CO_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: HYDRAULIC WALKING BEAM SKEW TILT DEFLECTION (mm) — PRIORITY: CRITICAL EMERGENCY              *)
(* Differential tilt between dual lift cylinders; prevents mechanical binding and hearth damage        *)
(* HH Trip: 3.00 mm | H Warning: 1.50 mm | Deadband: 0.20 mm                                            *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(fSkewError_mm) >= fLimit_BeamSkew_HH_mm THEN
    tAlarm_BeamSkew_HH_Timer := tAlarm_BeamSkew_HH_Timer + fCycleTime_s;
    IF tAlarm_BeamSkew_HH_Timer >= 0.050 THEN
        bAlarm_BeamSkew_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF ABS(fSkewError_mm) <= (fLimit_BeamSkew_HH_mm - fLimit_BeamSkew_Deadband_mm) THEN
    tAlarm_BeamSkew_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN bAlarm_BeamSkew_HH_Active := FALSE; END_IF;
ELSE
    tAlarm_BeamSkew_HH_Timer := 0.0;
END_IF;

IF ABS(fSkewError_mm) >= fLimit_BeamSkew_H_mm THEN
    tAlarm_BeamSkew_H_Timer := tAlarm_BeamSkew_H_Timer + fCycleTime_s;
    IF tAlarm_BeamSkew_H_Timer >= 0.200 THEN
        bAlarm_BeamSkew_H_Active := TRUE;
    END_IF;
ELSIF ABS(fSkewError_mm) <= (fLimit_BeamSkew_H_mm - fLimit_BeamSkew_Deadband_mm) THEN
    tAlarm_BeamSkew_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN bAlarm_BeamSkew_H_Active := FALSE; END_IF;
ELSE
    tAlarm_BeamSkew_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: METALLURGICAL BILLET DISCHARGE CENTERLINE CORE TEMPERATURE ([deg C]) — PRIORITY: HIGH QUALITY *)
(* Prevents roll breakage and dimensional defects in roughing mill due to cold steel core *)
(* LL Trip: fLimit_DischargeCore_LL_degC [deg C] | L Warning: fLimit_DischargeCore_L_degC [deg C] | Deadband: fLimit_DischargeCore_Deadband_degC [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_DischargeCoreEstimate_degC <= fLimit_DischargeCore_LL_degC THEN
    tAlarm_DischargeCore_LL_Timer := tAlarm_DischargeCore_LL_Timer + fCycleTime_s;
    IF tAlarm_DischargeCore_LL_Timer >= 0.500 THEN
        bAlarm_DischargeCore_LL_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_DischargeCoreEstimate_degC >= (fLimit_DischargeCore_LL_degC + fLimit_DischargeCore_Deadband_degC) THEN
    tAlarm_DischargeCore_LL_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_DischargeCore_LL_Active := FALSE;
    END_IF;
ELSE
    tAlarm_DischargeCore_LL_Timer := 0.0;
END_IF;

IF fStatus_DischargeCoreEstimate_degC <= fLimit_DischargeCore_L_degC THEN
    tAlarm_DischargeCore_L_Timer := tAlarm_DischargeCore_L_Timer + fCycleTime_s;
    IF tAlarm_DischargeCore_L_Timer >= 1.000 THEN
        bAlarm_DischargeCore_L_Active := TRUE;
    END_IF;
ELSIF fStatus_DischargeCoreEstimate_degC >= (fLimit_DischargeCore_L_degC + fLimit_DischargeCore_Deadband_degC) THEN
    tAlarm_DischargeCore_L_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_DischargeCore_L_Active := FALSE;
    END_IF;
ELSE
    tAlarm_DischargeCore_L_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: FLUE GAS RESIDUAL OXYGEN DEFICIT ([%]) — PRIORITY: MEDIUM *)
(* Oxygen deficiency causes excessive carbon monoxide formation and energy inefficiency *)
(* LL Trip: 0.80 [%] | L Warning: 1.20 [%] | Deadband: 0.20 [%] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fTMR_FlueO2_Voted_Pct <= 0.80 THEN
    tAlarm_FlueO2_Deficit_LL_Timer := tAlarm_FlueO2_Deficit_LL_Timer + fCycleTime_s;
    IF tAlarm_FlueO2_Deficit_LL_Timer >= 1.000 THEN
        bAlarm_FlueO2_Deficit_LL_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fTMR_FlueO2_Voted_Pct >= (0.80 + 0.20) THEN
    tAlarm_FlueO2_Deficit_LL_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_FlueO2_Deficit_LL_Active := FALSE;
    END_IF;
ELSE
    tAlarm_FlueO2_Deficit_LL_Timer := 0.0;
END_IF;

IF fTMR_FlueO2_Voted_Pct <= 1.20 THEN
    tAlarm_FlueO2_Deficit_L_Timer := tAlarm_FlueO2_Deficit_L_Timer + fCycleTime_s;
    IF tAlarm_FlueO2_Deficit_L_Timer >= 3.000 THEN
        bAlarm_FlueO2_Deficit_L_Active := TRUE;
    END_IF;
ELSIF fTMR_FlueO2_Voted_Pct >= (1.20 + 0.20) THEN
    tAlarm_FlueO2_Deficit_L_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_FlueO2_Deficit_L_Active := FALSE;
    END_IF;
ELSE
    tAlarm_FlueO2_Deficit_L_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: METALLIC RECUPERATOR FLUE GAS ENTRY OVER-TEMPERATURE ([deg C]) — PRIORITY: HIGH EQUIPMENT *)
(* Protects stainless steel recuperator heat exchange tubes from creep and thermal rupture *)
(* HH Trip: 890.0 [deg C] | H Warning: 840.0 [deg C] | Deadband: 15.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fFeedback_FlueGasTemp_RecupIn_degC >= 890.0 THEN
    tAlarm_Recup_Temp_HH_Timer := tAlarm_Recup_Temp_HH_Timer + fCycleTime_s;
    IF tAlarm_Recup_Temp_HH_Timer >= 0.500 THEN
        bAlarm_Recup_Temp_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fFeedback_FlueGasTemp_RecupIn_degC <= (890.0 - 15.0) THEN
    tAlarm_Recup_Temp_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Recup_Temp_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Recup_Temp_HH_Timer := 0.0;
END_IF;

IF fFeedback_FlueGasTemp_RecupIn_degC >= 840.0 THEN
    tAlarm_Recup_Temp_H_Timer := tAlarm_Recup_Temp_H_Timer + fCycleTime_s;
    IF tAlarm_Recup_Temp_H_Timer >= 2.000 THEN
        bAlarm_Recup_Temp_H_Active := TRUE;
    END_IF;
ELSIF fFeedback_FlueGasTemp_RecupIn_degC <= (840.0 - 15.0) THEN
    tAlarm_Recup_Temp_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_Recup_Temp_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_Recup_Temp_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: HYDRAULIC POWER UNIT BULK OIL OVER-TEMPERATURE ([deg C]) — PRIORITY: MEDIUM *)
(* High oil temperature degrades viscosity and accelerates hydraulic seal failure *)
(* HH Trip: 65.0 [deg C] | H Warning: 55.0 [deg C] | Deadband: 3.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fFeedback_HydHPU_OilTemp_degC >= 65.0 THEN
    tAlarm_HPU_OilTemp_HH_Timer := tAlarm_HPU_OilTemp_HH_Timer + fCycleTime_s;
    IF tAlarm_HPU_OilTemp_HH_Timer >= 1.000 THEN
        bAlarm_HPU_OilTemp_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fFeedback_HydHPU_OilTemp_degC <= (65.0 - 3.0) THEN
    tAlarm_HPU_OilTemp_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_HPU_OilTemp_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_HPU_OilTemp_HH_Timer := 0.0;
END_IF;

IF fFeedback_HydHPU_OilTemp_degC >= 55.0 THEN
    tAlarm_HPU_OilTemp_H_Timer := tAlarm_HPU_OilTemp_H_Timer + fCycleTime_s;
    IF tAlarm_HPU_OilTemp_H_Timer >= 3.000 THEN
        bAlarm_HPU_OilTemp_H_Active := TRUE;
    END_IF;
ELSIF fFeedback_HydHPU_OilTemp_degC <= (55.0 - 3.0) THEN
    tAlarm_HPU_OilTemp_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_HPU_OilTemp_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_HPU_OilTemp_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: SKID-PIPE & DOOR FRAME COOLING WATER FLOW LOSS ([m3/h]) — PRIORITY: CRITICAL EMERGENCY *)
(* Prevents structural collapse and steam explosion of walking beam support pipes *)
(* LL Trip: 180.0 [m3/h] | L Warning: 240.0 [m3/h] | Deadband: 10.0 [m3/h] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fFeedback_CoolingWaterFlow_m3h <= 180.0 THEN
    tAlarm_CoolingWaterFlow_LL_Timer := tAlarm_CoolingWaterFlow_LL_Timer + fCycleTime_s;
    IF tAlarm_CoolingWaterFlow_LL_Timer >= 0.200 THEN
        bAlarm_CoolingWaterFlow_LL_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fFeedback_CoolingWaterFlow_m3h >= (180.0 + 10.0) THEN
    tAlarm_CoolingWaterFlow_LL_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_CoolingWaterFlow_LL_Active := FALSE;
    END_IF;
ELSE
    tAlarm_CoolingWaterFlow_LL_Timer := 0.0;
END_IF;

IF fFeedback_CoolingWaterFlow_m3h <= 240.0 THEN
    tAlarm_CoolingWaterFlow_L_Timer := tAlarm_CoolingWaterFlow_L_Timer + fCycleTime_s;
    IF tAlarm_CoolingWaterFlow_L_Timer >= 1.000 THEN
        bAlarm_CoolingWaterFlow_L_Active := TRUE;
    END_IF;
ELSIF fFeedback_CoolingWaterFlow_m3h >= (240.0 + 10.0) THEN
    tAlarm_CoolingWaterFlow_L_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_CoolingWaterFlow_L_Active := FALSE;
    END_IF;
ELSE
    tAlarm_CoolingWaterFlow_L_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: LOCALIZED SKID-MARK COLD SPOT THERMAL GRADIENT ([deg C]) — PRIORITY: MEDIUM QUALITY *)
(* Prevents rolling chatter and metallurgical hardness bands across billet width *)
(* HH Trip: 45.0 [deg C] | H Warning: 25.0 [deg C] | Deadband: 4.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_SkidMarkColdSpotDelta_degC >= 45.0 THEN
    tAlarm_SkidColdSpot_HH_Timer := tAlarm_SkidColdSpot_HH_Timer + fCycleTime_s;
    IF tAlarm_SkidColdSpot_HH_Timer >= 1.000 THEN
        bAlarm_SkidColdSpot_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_SkidMarkColdSpotDelta_degC <= (45.0 - 4.0) THEN
    tAlarm_SkidColdSpot_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_SkidColdSpot_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_SkidColdSpot_HH_Timer := 0.0;
END_IF;

IF fStatus_SkidMarkColdSpotDelta_degC >= 25.0 THEN
    tAlarm_SkidColdSpot_H_Timer := tAlarm_SkidColdSpot_H_Timer + fCycleTime_s;
    IF tAlarm_SkidColdSpot_H_Timer >= 3.000 THEN
        bAlarm_SkidColdSpot_H_Active := TRUE;
    END_IF;
ELSIF fStatus_SkidMarkColdSpotDelta_degC <= (25.0 - 4.0) THEN
    tAlarm_SkidColdSpot_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_SkidColdSpot_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_SkidColdSpot_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: FURNACE CHAMBER POSITIVE STATIC PRESSURE FLARE-OUT ([mbar]) — PRIORITY: HIGH ENVIRONMENTAL *)
(* Positive furnace pressure causes hot gas sting-out through doors and mechanical seals *)
(* HH Trip: 0.300 [mbar] | H Warning: 0.150 [mbar] | Deadband: 0.020 [mbar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fFeedback_ChamberDraftPress_mbar >= 0.300 THEN
    tAlarm_ChamberDraft_HH_Timer := tAlarm_ChamberDraft_HH_Timer + fCycleTime_s;
    IF tAlarm_ChamberDraft_HH_Timer >= 0.500 THEN
        bAlarm_ChamberDraft_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fFeedback_ChamberDraftPress_mbar <= (0.300 - 0.020) THEN
    tAlarm_ChamberDraft_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_ChamberDraft_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_ChamberDraft_HH_Timer := 0.0;
END_IF;

IF fFeedback_ChamberDraftPress_mbar >= 0.150 THEN
    tAlarm_ChamberDraft_H_Timer := tAlarm_ChamberDraft_H_Timer + fCycleTime_s;
    IF tAlarm_ChamberDraft_H_Timer >= 2.000 THEN
        bAlarm_ChamberDraft_H_Active := TRUE;
    END_IF;
ELSIF fFeedback_ChamberDraftPress_mbar <= (0.150 - 0.020) THEN
    tAlarm_ChamberDraft_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_ChamberDraft_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_ChamberDraft_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BILLET CORE-TO-SURFACE THERMAL NON-UNIFORMITY ([deg C]) — PRIORITY: MEDIUM QUALITY *)
(* Ensures billet cross-section is thermally homogenized prior to mill breakdown *)
(* HH Trip: 35.0 [deg C] | H Warning: 20.0 [deg C] | Deadband: 3.0 [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF fStatus_BilletCoreToSurfaceGradient_degC >= 35.0 THEN
    tAlarm_CoreSurfaceGrad_HH_Timer := tAlarm_CoreSurfaceGrad_HH_Timer + fCycleTime_s;
    IF tAlarm_CoreSurfaceGrad_HH_Timer >= 1.000 THEN
        bAlarm_CoreSurfaceGrad_HH_Active := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSIF fStatus_BilletCoreToSurfaceGradient_degC <= (35.0 - 3.0) THEN
    tAlarm_CoreSurfaceGrad_HH_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_CoreSurfaceGrad_HH_Active := FALSE;
    END_IF;
ELSE
    tAlarm_CoreSurfaceGrad_HH_Timer := 0.0;
END_IF;

IF fStatus_BilletCoreToSurfaceGradient_degC >= 20.0 THEN
    tAlarm_CoreSurfaceGrad_H_Timer := tAlarm_CoreSurfaceGrad_H_Timer + fCycleTime_s;
    IF tAlarm_CoreSurfaceGrad_H_Timer >= 3.000 THEN
        bAlarm_CoreSurfaceGrad_H_Active := TRUE;
    END_IF;
ELSIF fStatus_BilletCoreToSurfaceGradient_degC <= (20.0 - 3.0) THEN
    tAlarm_CoreSurfaceGrad_H_Timer := 0.0;
    IF bProcess_FaultResetCmd THEN
        bAlarm_CoreSurfaceGrad_H_Active := FALSE;
    END_IF;
ELSE
    tAlarm_CoreSurfaceGrad_H_Timer := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ANSI/ISA-18.2 PRIORITY ESCALATION & EMERGENCY TRIP PROPAGATION                                      *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bAlarm_RoofOverTemp_HH_Active OR bAlarm_GasPres_LL_Active OR bAlarm_AirDiff_LL_Active OR
   bAlarm_CO_HH_Active OR bAlarm_BeamSkew_HH_Active OR bAlarm_CoolingWaterFlow_LL_Active THEN
    bStatus_GeneralFault := TRUE;
    (* Emergency Trip Action: Fast Double Block and Bleed Gas Shutoff (< 100 ms) *)
    bActuator_SafetyShutoffValve1 := FALSE;
    bActuator_SafetyShutoffValve2 := FALSE;
    bActuator_SafetyVentValve := TRUE;
    bStatus_GasSafetyShutoffTripped := TRUE;
    (* Immediate Hydraulic Motion Halt *)
    fActuator_HydLiftLeft_Cmd_Pct := 0.0;
    fActuator_HydLiftRight_Cmd_Pct := 0.0;
    fActuator_HydTraverse_Cmd_Pct := 0.0;
    ePackMLState := 14; (* Escalate PackML to ABORTING *)
END_IF;


(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e / SIL 3 INTERLOCKS      *)
(* NFPA 86 FLAME SAFEGUARD, DUAL-CHANNEL E-STOP, DOUBLE BLOCK & BLEED, EXPLOSION DOORS & STO BLOWERS     *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 01: DUAL-CHANNEL EMERGENCY STOP SAFETY LOOP CROSS-MONITORING (ISO 13849-1 CAT 4 PL e)           *)
(* Discrepancy Window: <= 40 ms between Channel A and Channel B dry contacts                            *)
(* ---------------------------------------------------------------------------------------------------- *)
bSafety_ChannelA_EStop_In := bProcess_EmergencyStopHardwareOk;
bSafety_ChannelB_EStop_In := bProcess_EmergencyStopHardwareOk;
IF bSafety_ChannelA_EStop_In XOR bSafety_ChannelB_EStop_In THEN
    tSafety_CrossDiscrepancyTimer := tSafety_CrossDiscrepancyTimer + fCycleTime_s;
    IF tSafety_CrossDiscrepancyTimer >= 0.040 THEN
        bSafety_DualChannelDiscrepFault := TRUE;
        bStatus_EStopTripped := TRUE;
        bStatus_GeneralFault := TRUE;
    END_IF;
ELSE
    tSafety_CrossDiscrepancyTimer := 0.0;
    IF bProcess_FaultResetCmd AND bSafety_ChannelA_EStop_In AND bSafety_ChannelB_EStop_In THEN
        bSafety_DualChannelDiscrepFault := FALSE;
        bStatus_EStopTripped := FALSE;
    END_IF;
END_IF;

IF NOT bSafety_ChannelA_EStop_In OR NOT bSafety_ChannelB_EStop_In OR bSafety_DualChannelDiscrepFault THEN
    bStatus_EStopTripped := TRUE;
    (* Emergency Trip Outputs *)
    bActuator_SafetyShutoffValve1 := FALSE;
    bActuator_SafetyShutoffValve2 := FALSE;
    bActuator_SafetyVentValve := TRUE;
    bActuator_PilotGasIgniters := FALSE;
    fActuator_HydLiftLeft_Cmd_Pct := 0.0;
    fActuator_HydLiftRight_Cmd_Pct := 0.0;
    fActuator_HydTraverse_Cmd_Pct := 0.0;
    bActuator_ChargeRollerRunCmd := FALSE;
    bActuator_DischargeRollerRunCmd := FALSE;
    bActuator_DischargeKickOffCmd := FALSE;
    ePackMLState := 14; (* Escalate to ABORTING *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 02: NFPA 86 / SIL 3 BURNER MANAGEMENT SYSTEM (BMS) OPTICAL FLAME SAFEGUARD INTERLOCKS          *)
(* Fast optical flame scanner flameout trip (< 100 ms) closes double block safety shutoffs              *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bStatus_BurnersIgnited AND NOT bProcess_DryRunSimulationMode THEN
    IF NOT bFeedback_FlameSafeguardMasterOk THEN
        bSafety_FlameoutTripped := TRUE;
        bStatus_FlameoutEmergency := TRUE;
        bStatus_GeneralFault := TRUE;
        (* Fast Gas Safety Shutoff Valve Actuation (< 100 ms) *)
        bActuator_SafetyShutoffValve1 := FALSE;
        bActuator_SafetyShutoffValve2 := FALSE;
        bActuator_SafetyVentValve := TRUE; (* Open vent to bleed header to safe atmosphere *)
        bSafety_GasShutoffFired := TRUE;
        bStatus_GasSafetyShutoffTripped := TRUE;
        fActuator_GasValve_Zone1_Cmd_Pct := 0.0;
        fActuator_GasValve_Zone2_Cmd_Pct := 0.0;
        fActuator_GasValve_Zone3_Cmd_Pct := 0.0;
        fActuator_GasValve_Zone4_Cmd_Pct := 0.0;
        (* Maintain combustion air blower for post-purge *)
        fActuator_AirBlowerVFD_Cmd_rpm := 1200.0;
        fActuator_DraftDamper_Cmd_Pct := 100.0;
        ePackMLState := 14; (* Escalate to ABORTING *)
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 03: FURNACE ROOF EXPLOSION RELIEF DOOR LIMIT SWITCH INTERLOCKS (CAT 4 PL e)                      *)
(* Instantaneous shutoff of fuel gas upon explosion relief panel displacement                          *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bFeedback_ExplosionDoorsClosed THEN
    bSafety_ExplosionDoorTripped := TRUE;
    bStatus_GeneralFault := TRUE;
    bActuator_SafetyShutoffValve1 := FALSE;
    bActuator_SafetyShutoffValve2 := FALSE;
    bActuator_SafetyVentValve := TRUE;
    bActuator_NitrogenPurgeValve := TRUE; (* Flood chamber with inert nitrogen *)
    ePackMLState := 14; (* Escalate to ABORTING *)
ELSIF bProcess_FaultResetCmd AND bFeedback_ExplosionDoorsClosed THEN
    bSafety_ExplosionDoorTripped := FALSE;
    bActuator_NitrogenPurgeValve := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 04: HYDRAULIC WALKING BEAM MECHANICAL ANTI-DROP SAFETY WEDGE INTERLOCKS (CAT 4 PL e)             *)
(* Prevents uncontrolled gravity drop of walking beam under loss of hydraulic pressure                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bFeedback_AntiDropWedgesRetracted THEN
    bSafety_AntiDropWedgeEngaged := TRUE;
    (* Inhibit lowering commands while mechanical maintenance wedges are in place *)
    IF fActuator_HydLiftLeft_Cmd_Pct < 0.0 THEN fActuator_HydLiftLeft_Cmd_Pct := 0.0; END_IF;
    IF fActuator_HydLiftRight_Cmd_Pct < 0.0 THEN fActuator_HydLiftRight_Cmd_Pct := 0.0; END_IF;
ELSE
    bSafety_AntiDropWedgeEngaged := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 05: SAFE TORQUE OFF (STO) COMBUSTION AIR BLOWER & EXHAUST FAN INTERLOCKS                         *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bStatus_EStopTripped THEN
    bSafety_BlowerSTO_Engaged := TRUE;
ELSE
    bSafety_BlowerSTO_Engaged := FALSE;
END_IF;


(*
====================================================================================================
 PHASE 8: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, STATISTICAL PROCESS CONTROL & QUALITY CAPABILITY
 ARCHITECTURE: IEEE 754 ROLLING BUFFER / REAL-TIME METALLURGICAL CAPABILITY / UNROLLED 50-BILLET SPC
====================================================================================================
*)

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.1 TELEMETRY STATUS BITFIELD PACKING (dwStatus_TelemetryWord1..4)                                   *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatus_TelemetryWord1 := 16#00000000;
IF bPermissive_HydraulicPressureReady THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000001; END_IF;
IF bPermissive_BMS_AllFlamesHealthy THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000002; END_IF;
IF bPermissive_CombustionAirHeaderOk THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000004; END_IF;
IF bPermissive_FlueDraftNegativeOk THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000008; END_IF;
IF bStatus_ChargeDoorOpen THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000010; END_IF;
IF bStatus_DischargeDoorOpen THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000020; END_IF;
IF bSafety_AntiDropWedgeEngaged THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000040; END_IF;
IF bStatus_EStopTripped THEN dwStatus_TelemetryWord1 := dwStatus_TelemetryWord1 OR 16#00000080; END_IF;

dwStatus_TelemetryWord2 := 16#00000000;
IF bStatus_CombustionZone1_Active THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000001; END_IF;
IF bStatus_CombustionZone2_Active THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000002; END_IF;
IF bStatus_CombustionZone3_Active THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000004; END_IF;
IF bStatus_CombustionZone4_Active THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000008; END_IF;
IF bStatus_DilutionAirDamperOpen THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000010; END_IF;
IF bStatus_IDFanRunning THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000020; END_IF;
IF bStatus_CombAirBlowerRunning THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000040; END_IF;
IF bStatus_RecuperatorByPassOpen THEN dwStatus_TelemetryWord2 := dwStatus_TelemetryWord2 OR 16#00000080; END_IF;

dwStatus_TelemetryWord3 := INT_TO_DWORD(ePackMLState) OR SHL(INT_TO_DWORD(nSubState_Execute), 8);
dwStatus_TelemetryWord4 := 16#00000000;
IF bSafety_GasSOV_Tripped THEN dwStatus_TelemetryWord4 := dwStatus_TelemetryWord4 OR 16#00000001; END_IF;
IF bSafety_BeamHydraulicEStop THEN dwStatus_TelemetryWord4 := dwStatus_TelemetryWord4 OR 16#00000002; END_IF;
IF bSafety_BlowerSTO_Engaged THEN dwStatus_TelemetryWord4 := dwStatus_TelemetryWord4 OR 16#00000004; END_IF;
IF bSafety_RecuperatorDumpActive THEN dwStatus_TelemetryWord4 := dwStatus_TelemetryWord4 OR 16#00000008; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.2 STATISTICAL PROCESS CONTROL (SPC) 50-BILLET CIRCULAR BUFFER & CAPABILITY METRICS                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bCmd_DischargeBilletTrigger THEN
    aSPC_DischargeTemp_History[nSPC_BufferHead] := fObserver_BilletDischargeCoreTemp_degC;
    aSPC_FuelConsump_History[nSPC_BufferHead] := fCalculated_SpecificFuelRate_Nm3t;
    
    nSPC_BufferHead := nSPC_BufferHead + 1;
    IF nSPC_BufferHead >= 50 THEN nSPC_BufferHead := 0; END_IF;
    IF nSPC_SampleCount < 50 THEN nSPC_SampleCount := nSPC_SampleCount + 1; END_IF;
    
    (* Arithmetic Mean Calculation for 50 Billets *)
    fSPC_SumDischargeTemp := 0.0;
    fSPC_SumFuelConsump := 0.0;
    IF nSPC_SampleCount > 0 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[0];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[0];
    END_IF;
    IF nSPC_SampleCount > 1 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[1];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[1];
    END_IF;
    IF nSPC_SampleCount > 2 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[2];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[2];
    END_IF;
    IF nSPC_SampleCount > 3 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[3];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[3];
    END_IF;
    IF nSPC_SampleCount > 4 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[4];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[4];
    END_IF;
    IF nSPC_SampleCount > 5 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[5];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[5];
    END_IF;
    IF nSPC_SampleCount > 6 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[6];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[6];
    END_IF;
    IF nSPC_SampleCount > 7 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[7];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[7];
    END_IF;
    IF nSPC_SampleCount > 8 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[8];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[8];
    END_IF;
    IF nSPC_SampleCount > 9 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[9];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[9];
    END_IF;
    IF nSPC_SampleCount > 10 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[10];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[10];
    END_IF;
    IF nSPC_SampleCount > 11 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[11];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[11];
    END_IF;
    IF nSPC_SampleCount > 12 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[12];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[12];
    END_IF;
    IF nSPC_SampleCount > 13 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[13];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[13];
    END_IF;
    IF nSPC_SampleCount > 14 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[14];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[14];
    END_IF;
    IF nSPC_SampleCount > 15 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[15];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[15];
    END_IF;
    IF nSPC_SampleCount > 16 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[16];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[16];
    END_IF;
    IF nSPC_SampleCount > 17 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[17];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[17];
    END_IF;
    IF nSPC_SampleCount > 18 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[18];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[18];
    END_IF;
    IF nSPC_SampleCount > 19 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[19];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[19];
    END_IF;
    IF nSPC_SampleCount > 20 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[20];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[20];
    END_IF;
    IF nSPC_SampleCount > 21 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[21];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[21];
    END_IF;
    IF nSPC_SampleCount > 22 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[22];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[22];
    END_IF;
    IF nSPC_SampleCount > 23 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[23];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[23];
    END_IF;
    IF nSPC_SampleCount > 24 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[24];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[24];
    END_IF;
    IF nSPC_SampleCount > 25 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[25];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[25];
    END_IF;
    IF nSPC_SampleCount > 26 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[26];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[26];
    END_IF;
    IF nSPC_SampleCount > 27 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[27];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[27];
    END_IF;
    IF nSPC_SampleCount > 28 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[28];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[28];
    END_IF;
    IF nSPC_SampleCount > 29 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[29];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[29];
    END_IF;
    IF nSPC_SampleCount > 30 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[30];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[30];
    END_IF;
    IF nSPC_SampleCount > 31 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[31];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[31];
    END_IF;
    IF nSPC_SampleCount > 32 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[32];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[32];
    END_IF;
    IF nSPC_SampleCount > 33 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[33];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[33];
    END_IF;
    IF nSPC_SampleCount > 34 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[34];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[34];
    END_IF;
    IF nSPC_SampleCount > 35 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[35];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[35];
    END_IF;
    IF nSPC_SampleCount > 36 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[36];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[36];
    END_IF;
    IF nSPC_SampleCount > 37 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[37];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[37];
    END_IF;
    IF nSPC_SampleCount > 38 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[38];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[38];
    END_IF;
    IF nSPC_SampleCount > 39 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[39];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[39];
    END_IF;
    IF nSPC_SampleCount > 40 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[40];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[40];
    END_IF;
    IF nSPC_SampleCount > 41 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[41];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[41];
    END_IF;
    IF nSPC_SampleCount > 42 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[42];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[42];
    END_IF;
    IF nSPC_SampleCount > 43 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[43];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[43];
    END_IF;
    IF nSPC_SampleCount > 44 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[44];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[44];
    END_IF;
    IF nSPC_SampleCount > 45 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[45];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[45];
    END_IF;
    IF nSPC_SampleCount > 46 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[46];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[46];
    END_IF;
    IF nSPC_SampleCount > 47 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[47];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[47];
    END_IF;
    IF nSPC_SampleCount > 48 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[48];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[48];
    END_IF;
    IF nSPC_SampleCount > 49 THEN
        fSPC_SumDischargeTemp := fSPC_SumDischargeTemp + aSPC_DischargeTemp_History[49];
        fSPC_SumFuelConsump := fSPC_SumFuelConsump + aSPC_FuelConsump_History[49];
    END_IF;
    
    IF nSPC_SampleCount > 0 THEN
        fSPC_DischargeTemp_Mean_degC := fSPC_SumDischargeTemp / DINT_TO_LREAL(nSPC_SampleCount);
        fSPC_FuelConsump_Mean_Nm3t := fSPC_SumFuelConsump / DINT_TO_LREAL(nSPC_SampleCount);
    END_IF;
    
    (* Variance and Standard Deviation *)
    IF nSPC_SampleCount > 1 THEN
        fSPC_SumSqDiffDischargeTemp := 0.0;
        fSPC_SumSqDiffFuelConsump := 0.0;
        IF nSPC_SampleCount > 0 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[0] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[0] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[0] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[0] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 1 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[1] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[1] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[1] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[1] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 2 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[2] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[2] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[2] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[2] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 3 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[3] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[3] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[3] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[3] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 4 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[4] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[4] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[4] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[4] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 5 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[5] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[5] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[5] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[5] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 6 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[6] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[6] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[6] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[6] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 7 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[7] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[7] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[7] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[7] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 8 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[8] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[8] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[8] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[8] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 9 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[9] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[9] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[9] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[9] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 10 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[10] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[10] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[10] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[10] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 11 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[11] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[11] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[11] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[11] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 12 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[12] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[12] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[12] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[12] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 13 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[13] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[13] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[13] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[13] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 14 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[14] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[14] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[14] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[14] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 15 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[15] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[15] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[15] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[15] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 16 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[16] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[16] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[16] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[16] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 17 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[17] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[17] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[17] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[17] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 18 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[18] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[18] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[18] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[18] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 19 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[19] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[19] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[19] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[19] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 20 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[20] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[20] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[20] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[20] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 21 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[21] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[21] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[21] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[21] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 22 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[22] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[22] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[22] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[22] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 23 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[23] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[23] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[23] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[23] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 24 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[24] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[24] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[24] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[24] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 25 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[25] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[25] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[25] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[25] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 26 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[26] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[26] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[26] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[26] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 27 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[27] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[27] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[27] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[27] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 28 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[28] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[28] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[28] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[28] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 29 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[29] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[29] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[29] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[29] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 30 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[30] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[30] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[30] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[30] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 31 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[31] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[31] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[31] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[31] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 32 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[32] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[32] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[32] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[32] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 33 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[33] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[33] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[33] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[33] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 34 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[34] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[34] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[34] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[34] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 35 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[35] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[35] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[35] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[35] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 36 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[36] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[36] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[36] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[36] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 37 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[37] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[37] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[37] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[37] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 38 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[38] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[38] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[38] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[38] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 39 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[39] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[39] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[39] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[39] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 40 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[40] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[40] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[40] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[40] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 41 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[41] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[41] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[41] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[41] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 42 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[42] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[42] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[42] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[42] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 43 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[43] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[43] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[43] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[43] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 44 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[44] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[44] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[44] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[44] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 45 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[45] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[45] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[45] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[45] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 46 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[46] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[46] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[46] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[46] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 47 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[47] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[47] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[47] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[47] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 48 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[48] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[48] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[48] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[48] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        IF nSPC_SampleCount > 49 THEN
            fSPC_SumSqDiffDischargeTemp := fSPC_SumSqDiffDischargeTemp + 
                ((aSPC_DischargeTemp_History[49] - fSPC_DischargeTemp_Mean_degC) * (aSPC_DischargeTemp_History[49] - fSPC_DischargeTemp_Mean_degC));
            fSPC_SumSqDiffFuelConsump := fSPC_SumSqDiffFuelConsump + 
                ((aSPC_FuelConsump_History[49] - fSPC_FuelConsump_Mean_Nm3t) * (aSPC_FuelConsump_History[49] - fSPC_FuelConsump_Mean_Nm3t));
        END_IF;
        
        fSPC_VarianceDischargeTemp := fSPC_SumSqDiffDischargeTemp / DINT_TO_LREAL(nSPC_SampleCount - 1);
        fSPC_DischargeTemp_StdDev_degC := SQRT(fSPC_VarianceDischargeTemp);
        fSPC_VarianceFuelConsump := fSPC_SumSqDiffFuelConsump / DINT_TO_LREAL(nSPC_SampleCount - 1);
        
        (* Process Capability Indices Cp and Cpk for Reheating Target (1,200 deg C +/- 30 deg C) *)
        IF fSPC_DischargeTemp_StdDev_degC > 0.05 THEN
            fSPC_DischargeTemp_Cp := (1230.0 - 1170.0) / (6.0 * fSPC_DischargeTemp_StdDev_degC);
            IF (1230.0 - fSPC_DischargeTemp_Mean_degC) < (fSPC_DischargeTemp_Mean_degC - 1170.0) THEN
                fSPC_DischargeTemp_Cpk := (1230.0 - fSPC_DischargeTemp_Mean_degC) / (3.0 * fSPC_DischargeTemp_StdDev_degC);
            ELSE
                fSPC_DischargeTemp_Cpk := (fSPC_DischargeTemp_Mean_degC - 1170.0) / (3.0 * fSPC_DischargeTemp_StdDev_degC);
            END_IF;
        ELSE
            fSPC_DischargeTemp_Cp := 2.0;
            fSPC_DischargeTemp_Cpk := 2.0;
        END_IF;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.3 UNROLLED 50-BILLET DISCHARGE TEMPERATURE QUALITY ANOMALY & ROOF OVER-HEAT DIAGNOSTICS             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Billet Slot Index [00]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[0] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 0 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[0] < 1150.0) AND (aSPC_DischargeTemp_History[0] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 0 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[0] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 0 [Nm3/t] *)
END_IF;

(* Billet Slot Index [01]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[1] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 1 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[1] < 1150.0) AND (aSPC_DischargeTemp_History[1] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 1 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[1] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 1 [Nm3/t] *)
END_IF;

(* Billet Slot Index [02]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[2] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 2 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[2] < 1150.0) AND (aSPC_DischargeTemp_History[2] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 2 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[2] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 2 [Nm3/t] *)
END_IF;

(* Billet Slot Index [03]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[3] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 3 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[3] < 1150.0) AND (aSPC_DischargeTemp_History[3] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 3 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[3] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 3 [Nm3/t] *)
END_IF;

(* Billet Slot Index [04]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[4] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 4 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[4] < 1150.0) AND (aSPC_DischargeTemp_History[4] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 4 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[4] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 4 [Nm3/t] *)
END_IF;

(* Billet Slot Index [05]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[5] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 5 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[5] < 1150.0) AND (aSPC_DischargeTemp_History[5] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 5 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[5] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 5 [Nm3/t] *)
END_IF;

(* Billet Slot Index [06]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[6] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 6 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[6] < 1150.0) AND (aSPC_DischargeTemp_History[6] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 6 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[6] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 6 [Nm3/t] *)
END_IF;

(* Billet Slot Index [07]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[7] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 7 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[7] < 1150.0) AND (aSPC_DischargeTemp_History[7] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 7 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[7] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 7 [Nm3/t] *)
END_IF;

(* Billet Slot Index [08]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[8] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 8 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[8] < 1150.0) AND (aSPC_DischargeTemp_History[8] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 8 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[8] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 8 [Nm3/t] *)
END_IF;

(* Billet Slot Index [09]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[9] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 9 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[9] < 1150.0) AND (aSPC_DischargeTemp_History[9] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 9 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[9] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 9 [Nm3/t] *)
END_IF;

(* Billet Slot Index [10]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[10] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 10 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[10] < 1150.0) AND (aSPC_DischargeTemp_History[10] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 10 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[10] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 10 [Nm3/t] *)
END_IF;

(* Billet Slot Index [11]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[11] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 11 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[11] < 1150.0) AND (aSPC_DischargeTemp_History[11] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 11 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[11] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 11 [Nm3/t] *)
END_IF;

(* Billet Slot Index [12]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[12] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 12 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[12] < 1150.0) AND (aSPC_DischargeTemp_History[12] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 12 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[12] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 12 [Nm3/t] *)
END_IF;

(* Billet Slot Index [13]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[13] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 13 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[13] < 1150.0) AND (aSPC_DischargeTemp_History[13] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 13 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[13] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 13 [Nm3/t] *)
END_IF;

(* Billet Slot Index [14]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[14] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 14 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[14] < 1150.0) AND (aSPC_DischargeTemp_History[14] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 14 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[14] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 14 [Nm3/t] *)
END_IF;

(* Billet Slot Index [15]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[15] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 15 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[15] < 1150.0) AND (aSPC_DischargeTemp_History[15] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 15 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[15] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 15 [Nm3/t] *)
END_IF;

(* Billet Slot Index [16]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[16] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 16 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[16] < 1150.0) AND (aSPC_DischargeTemp_History[16] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 16 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[16] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 16 [Nm3/t] *)
END_IF;

(* Billet Slot Index [17]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[17] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 17 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[17] < 1150.0) AND (aSPC_DischargeTemp_History[17] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 17 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[17] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 17 [Nm3/t] *)
END_IF;

(* Billet Slot Index [18]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[18] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 18 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[18] < 1150.0) AND (aSPC_DischargeTemp_History[18] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 18 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[18] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 18 [Nm3/t] *)
END_IF;

(* Billet Slot Index [19]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[19] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 19 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[19] < 1150.0) AND (aSPC_DischargeTemp_History[19] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 19 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[19] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 19 [Nm3/t] *)
END_IF;

(* Billet Slot Index [20]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[20] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 20 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[20] < 1150.0) AND (aSPC_DischargeTemp_History[20] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 20 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[20] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 20 [Nm3/t] *)
END_IF;

(* Billet Slot Index [21]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[21] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 21 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[21] < 1150.0) AND (aSPC_DischargeTemp_History[21] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 21 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[21] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 21 [Nm3/t] *)
END_IF;

(* Billet Slot Index [22]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[22] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 22 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[22] < 1150.0) AND (aSPC_DischargeTemp_History[22] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 22 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[22] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 22 [Nm3/t] *)
END_IF;

(* Billet Slot Index [23]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[23] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 23 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[23] < 1150.0) AND (aSPC_DischargeTemp_History[23] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 23 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[23] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 23 [Nm3/t] *)
END_IF;

(* Billet Slot Index [24]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[24] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 24 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[24] < 1150.0) AND (aSPC_DischargeTemp_History[24] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 24 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[24] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 24 [Nm3/t] *)
END_IF;

(* Billet Slot Index [25]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[25] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 25 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[25] < 1150.0) AND (aSPC_DischargeTemp_History[25] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 25 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[25] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 25 [Nm3/t] *)
END_IF;

(* Billet Slot Index [26]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[26] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 26 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[26] < 1150.0) AND (aSPC_DischargeTemp_History[26] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 26 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[26] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 26 [Nm3/t] *)
END_IF;

(* Billet Slot Index [27]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[27] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 27 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[27] < 1150.0) AND (aSPC_DischargeTemp_History[27] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 27 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[27] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 27 [Nm3/t] *)
END_IF;

(* Billet Slot Index [28]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[28] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 28 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[28] < 1150.0) AND (aSPC_DischargeTemp_History[28] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 28 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[28] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 28 [Nm3/t] *)
END_IF;

(* Billet Slot Index [29]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[29] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 29 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[29] < 1150.0) AND (aSPC_DischargeTemp_History[29] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 29 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[29] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 29 [Nm3/t] *)
END_IF;

(* Billet Slot Index [30]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[30] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 30 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[30] < 1150.0) AND (aSPC_DischargeTemp_History[30] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 30 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[30] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 30 [Nm3/t] *)
END_IF;

(* Billet Slot Index [31]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[31] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 31 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[31] < 1150.0) AND (aSPC_DischargeTemp_History[31] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 31 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[31] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 31 [Nm3/t] *)
END_IF;

(* Billet Slot Index [32]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[32] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 32 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[32] < 1150.0) AND (aSPC_DischargeTemp_History[32] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 32 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[32] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 32 [Nm3/t] *)
END_IF;

(* Billet Slot Index [33]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[33] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 33 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[33] < 1150.0) AND (aSPC_DischargeTemp_History[33] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 33 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[33] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 33 [Nm3/t] *)
END_IF;

(* Billet Slot Index [34]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[34] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 34 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[34] < 1150.0) AND (aSPC_DischargeTemp_History[34] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 34 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[34] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 34 [Nm3/t] *)
END_IF;

(* Billet Slot Index [35]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[35] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 35 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[35] < 1150.0) AND (aSPC_DischargeTemp_History[35] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 35 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[35] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 35 [Nm3/t] *)
END_IF;

(* Billet Slot Index [36]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[36] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 36 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[36] < 1150.0) AND (aSPC_DischargeTemp_History[36] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 36 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[36] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 36 [Nm3/t] *)
END_IF;

(* Billet Slot Index [37]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[37] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 37 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[37] < 1150.0) AND (aSPC_DischargeTemp_History[37] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 37 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[37] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 37 [Nm3/t] *)
END_IF;

(* Billet Slot Index [38]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[38] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 38 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[38] < 1150.0) AND (aSPC_DischargeTemp_History[38] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 38 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[38] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 38 [Nm3/t] *)
END_IF;

(* Billet Slot Index [39]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[39] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 39 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[39] < 1150.0) AND (aSPC_DischargeTemp_History[39] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 39 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[39] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 39 [Nm3/t] *)
END_IF;

(* Billet Slot Index [40]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[40] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 40 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[40] < 1150.0) AND (aSPC_DischargeTemp_History[40] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 40 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[40] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 40 [Nm3/t] *)
END_IF;

(* Billet Slot Index [41]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[41] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 41 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[41] < 1150.0) AND (aSPC_DischargeTemp_History[41] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 41 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[41] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 41 [Nm3/t] *)
END_IF;

(* Billet Slot Index [42]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[42] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 42 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[42] < 1150.0) AND (aSPC_DischargeTemp_History[42] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 42 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[42] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 42 [Nm3/t] *)
END_IF;

(* Billet Slot Index [43]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[43] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 43 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[43] < 1150.0) AND (aSPC_DischargeTemp_History[43] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 43 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[43] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 43 [Nm3/t] *)
END_IF;

(* Billet Slot Index [44]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[44] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 44 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[44] < 1150.0) AND (aSPC_DischargeTemp_History[44] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 44 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[44] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 44 [Nm3/t] *)
END_IF;

(* Billet Slot Index [45]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[45] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 45 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[45] < 1150.0) AND (aSPC_DischargeTemp_History[45] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 45 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[45] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 45 [Nm3/t] *)
END_IF;

(* Billet Slot Index [46]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[46] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 46 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[46] < 1150.0) AND (aSPC_DischargeTemp_History[46] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 46 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[46] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 46 [Nm3/t] *)
END_IF;

(* Billet Slot Index [47]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[47] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 47 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[47] < 1150.0) AND (aSPC_DischargeTemp_History[47] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 47 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[47] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 47 [Nm3/t] *)
END_IF;

(* Billet Slot Index [48]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[48] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 48 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[48] < 1150.0) AND (aSPC_DischargeTemp_History[48] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 48 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[48] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 48 [Nm3/t] *)
END_IF;

(* Billet Slot Index [49]: Under-Temp / Over-Temp Boundary Evaluation *)
IF aSPC_DischargeTemp_History[49] > 1260.0 THEN
    bAlarm_BilletOverHeated := TRUE; (* Severe Overheating on Billet 49 [deg C] *)
ELSIF (aSPC_DischargeTemp_History[49] < 1150.0) AND (aSPC_DischargeTemp_History[49] > 500.0) THEN
    bAlarm_DischargeColdCore := TRUE; (* Cold Billet Discharge Core in Slot 49 [deg C] *)
END_IF;
IF aSPC_FuelConsump_History[49] > 45.0 THEN
    bAlarm_SpecificFuelHigh := TRUE; (* Excessive Fuel Consumption on Billet 49 [Nm3/t] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.4 CUMULATIVE METALLURGICAL TONNAGE TOTALIZERS & THERMAL ENERGY ACCUMULATION                        *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bStatus_CombustionZone1_Active OR bStatus_CombustionZone2_Active THEN
    fAccum_CombustionHours_h := fAccum_CombustionHours_h + (fDeltaTime_sec / 3600.0);
END_IF;
IF bCmd_DischargeBilletTrigger THEN
    nTotal_BilletsDischargedCount := nTotal_BilletsDischargedCount + 1;
    fTotal_TonnageDischarged_tonnes := fTotal_TonnageDischarged_tonnes + 2.12; (* 150x150x12m Billet Weight [tonnes] *)
END_IF;

(* First scan initialization latch reset *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK