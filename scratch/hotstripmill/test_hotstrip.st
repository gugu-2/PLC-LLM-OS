FUNCTION_BLOCK FB_Steel_HotStripMill_HydraulicLooperTension
(* ==================================================================================================== *)
(* LUMINA ADVANCED TANDEM HOT STRIP ROLLING MILL CYBER-PHYSICAL AUTOMATION ARCHITECTURE               *)
(* TARGET ASSET: 7-STAND TANDEM HOT STRIP FINISHING MILL (STANDS F1 THROUGH F7)                        *)
(* HIGH-RESPONSE HYDRAULIC LOOPER ARM TORQUE & INTER-STAND SPECIFIC TENSION OBSERVER REGULATION        *)
(* STRIP MATERIAL: 1,200 °C AUSTENITIC CARBON & HSLA STEEL STRIP, FINISHING DELIVERY SPEED UP TO 25 M/S *)
(* STRIP GEOMETRY: ENTRY BAR 35 MM REDUCED TO 1.2 MM FINAL EXIT GAUGE, WIDTH 900 MM TO 2,100 MM        *)
(* HYDRAULIC ACTUATION: LOW-INERTIA SERVO-VALVE CONTROLLED HYDRAULIC LOOPER ARMS (< 15 MS RESPONSE)    *)
(* ROLL PROFILE & FLATNESS: MULTI-ZONE HYDRAULIC ROLL GAP (HGC), WORK ROLL BENDING (WRB) & CVC SHIFT  *)
(* SAFETY SYSTEM: ISO 13849-1 CATEGORY 4 PL e / SIL 3 COBBLE EMERGENCY FLYING CROP SHEAR FAST TRIP     *)
(* ==================================================================================================== *)

VAR_INPUT
    (* ================================================================= *)
    (* 1. OPERATOR SUPERVISORY COMMANDS & MILL SEQUENCE INTERFACES       *)
    (* ================================================================= *)
    bEnable : BOOL;                                             (* Master System Enable Supervisory Command [-] *)
    bReset : BOOL;                                              (* Master System Fault Reset Pushbutton [-] *)
    bEmergencyStop : BOOL;                                      (* Dual-Channel Hardware E-Stop Circuit [0=Trip] [-] *)
    bAutoMode : BOOL;                                           (* Mill Automatic Tandem Rolling Mode Select [-] *)
    bManualMode : BOOL;                                         (* Mill Manual Setup & Maintenance Jog Mode Select [-] *)
    bStartMillThreadSeq : BOOL;                                 (* Transfer Bar Mill Threading Auto Sequence Start [-] *)
    bStopMillSeq : BOOL;                                        (* Tandem Mill Controlled Deceleration & Stop [-] *)
    bAbortCobbleSeq : BOOL;                                     (* Emergency Strip Cobble Abort & Crop Shear Trip [-] *)
    bAcknowledgeAlarms : BOOL;                                  (* ANSI/ISA-18.2 Operator Alarm Acknowledge [-] *)
    bResetLatchedAlarms : BOOL;                                 (* Operator Latched Alarm Reset Pushbutton [-] *)
    bTareLooperAngles : BOOL;                                   (* Zero-Tare Mechanical Datum for Looper Encoders [-] *)
    bCalibrateRollGaps : BOOL;                                  (* Mill Stand Kiss-Pass Hydraulic Zero Calibration [-] *)
    bEnableDynamicWRB : BOOL;                                   (* Dynamic Work Roll Bending Flatness Control Enable [-] *)
    bEnableDynamicCVC : BOOL;                                   (* Continuous Variable Crown Intermediate Shift Enable [-] *)
    bEnableRecedingMPC : BOOL;                                  (* Receding-Horizon Model Predictive Tension Loop Enable [-] *)
    bEnableDecoupledLooper : BOOL;                              (* Looper Angle & Strip Tension Decoupled MIMO Control [-] *)
    bForceManualLooper : BOOL;                                  (* Manual Direct Hydraulic Servo Current Override [-] *)
    bCropShearManualCut : BOOL;                                 (* Manual Operator Flying Crop Shear Fire Command [-] *)
    bWorkRollCoolingAuto : BOOL;                                (* Automatic Multi-Zone Roll Cooling Water Spray Enable [-] *)
    bStripHeadBiteOverride : BOOL;                              (* Force Head Bite Sync Transition in Mill Sequence [-] *)
    bStripTailDropOverride : BOOL;                              (* Force Looper Fast Drop Descent on Tail End [-] *)
    bSimulationMode : BOOL;                                     (* Hardware-in-the-Loop Real-Time Simulator Mode [-] *)
    bCoilerTensionEstablished : BOOL;                           (* Downcoiler Mandrel Strip Grip & Tension Lock Status [-] *)
    bRoughingMillInterlock : BOOL;                              (* Upstream Roughing Mill Transfer Bar Clear Status [-] *)
    bDescalerHeaderActive : BOOL;                               (* High-Pressure 250-bar Hydraulic Descaling Active [-] *)

    (* ================================================================= *)
    (* 2. METALLURGICAL PROCESS SETPOINTS & STEEL PROPERTY INPUTS        *)
    (* ================================================================= *)
    rAusteniteFlowStress_k0 : REAL;                             (* Base Austenite Flow Stress Constant at 1,000 °C [MPa] *)
    rCarbonEquivalent : REAL;                                   (* Steel Chemical Carbon Equivalent CE(IIW) [wt%] *)
    rAusteniteGrainSize : REAL;                                 (* Prior Austenite Mean Grain Size d0 [um] *)
    rDynamicRecrystallizationEnergy : REAL;                     (* Dynamic Recrystallization Activation Energy Q_def [kJ/mol] *)
    rSteelYoungsModulus_Hot : REAL;                             (* High-Temperature Elastic Modulus E at 1,050 °C [GPa] *)
    rSteelPoissonsRatio : REAL;                                 (* High-Temperature Steel Poisson's Ratio nu [-] *)
    rFrictionCoeff_RollBite : REAL;                             (* Roll Bite Hydrodynamic / Oxide Friction Coeff mu [-] *)
    rEntryBarThickness : REAL;                                  (* Incoming Transfer Bar Nominal Head Thickness [mm] *)
    rEntryBarWidth : REAL;                                      (* Incoming Transfer Bar Nominal Body Width [mm] *)
    rTargetExitThickness : REAL;                                (* Finished Strip Target Delivery Gauge h_exit [mm] *)
    rTargetDeliverySpeed : REAL;                                (* Finished Strip Target Delivery Speed v_exit [m/s] *)
    rStripDensity_Hot : REAL;                                   (* Hot Austenitic Steel Volumetric Density rho [kg/m3] *)
    rSteelSpecificHeat_Cp : REAL;                               (* Austenitic Steel Specific Heat Capacity Cp [kJ/kg.K] *)
    rSteelThermalConductivity : REAL;                           (* Austenitic Steel Thermal Conductivity k_th [W/m.K] *)
    rStripStefanBoltzmannConst : REAL;                          (* Stefan-Boltzmann Radiation Constant sigma_sb [W/m2.K4] *)
    rStripSurfaceEmissivity : REAL;                             (* Hot Oxidized Steel Surface Thermal Emissivity eps [-] *)

    (* ================================================================= *)
    (* 3. FINISHING STAND TARGET EXIT GAUGES & NOMINAL ROLL RADII (F1-F7)*)
    (* ================================================================= *)
    rTargetGauge_F1 : REAL;                                 (* Stand F1 Target Exit Strip Gauge h_1 [mm] *)
    rWorkRollRadius_F1 : REAL;                              (* Stand F1 Nominal Work Roll Radius R_1 [mm] *)
    rBackupRollRadius_F1 : REAL;                            (* Stand F1 Nominal Backup Roll Radius R_bu_1 [mm] *)
    rRollCrown_Ground_F1 : REAL;                            (* Stand F1 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F1 : REAL;                          (* Stand F1 Mill Housing Structural Elastic Modulus [kN/mm] *)
    rTargetGauge_F2 : REAL;                                 (* Stand F2 Target Exit Strip Gauge h_2 [mm] *)
    rWorkRollRadius_F2 : REAL;                              (* Stand F2 Nominal Work Roll Radius R_2 [mm] *)
    rBackupRollRadius_F2 : REAL;                            (* Stand F2 Nominal Backup Roll Radius R_bu_2 [mm] *)
    rRollCrown_Ground_F2 : REAL;                            (* Stand F2 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F2 : REAL;                          (* Stand F2 Mill Housing Structural Elastic Modulus [kN/mm] *)
    rTargetGauge_F3 : REAL;                                 (* Stand F3 Target Exit Strip Gauge h_3 [mm] *)
    rWorkRollRadius_F3 : REAL;                              (* Stand F3 Nominal Work Roll Radius R_3 [mm] *)
    rBackupRollRadius_F3 : REAL;                            (* Stand F3 Nominal Backup Roll Radius R_bu_3 [mm] *)
    rRollCrown_Ground_F3 : REAL;                            (* Stand F3 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F3 : REAL;                          (* Stand F3 Mill Housing Structural Elastic Modulus [kN/mm] *)
    rTargetGauge_F4 : REAL;                                 (* Stand F4 Target Exit Strip Gauge h_4 [mm] *)
    rWorkRollRadius_F4 : REAL;                              (* Stand F4 Nominal Work Roll Radius R_4 [mm] *)
    rBackupRollRadius_F4 : REAL;                            (* Stand F4 Nominal Backup Roll Radius R_bu_4 [mm] *)
    rRollCrown_Ground_F4 : REAL;                            (* Stand F4 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F4 : REAL;                          (* Stand F4 Mill Housing Structural Elastic Modulus [kN/mm] *)
    rTargetGauge_F5 : REAL;                                 (* Stand F5 Target Exit Strip Gauge h_5 [mm] *)
    rWorkRollRadius_F5 : REAL;                              (* Stand F5 Nominal Work Roll Radius R_5 [mm] *)
    rBackupRollRadius_F5 : REAL;                            (* Stand F5 Nominal Backup Roll Radius R_bu_5 [mm] *)
    rRollCrown_Ground_F5 : REAL;                            (* Stand F5 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F5 : REAL;                          (* Stand F5 Mill Housing Structural Elastic Modulus [kN/mm] *)
    rTargetGauge_F6 : REAL;                                 (* Stand F6 Target Exit Strip Gauge h_6 [mm] *)
    rWorkRollRadius_F6 : REAL;                              (* Stand F6 Nominal Work Roll Radius R_6 [mm] *)
    rBackupRollRadius_F6 : REAL;                            (* Stand F6 Nominal Backup Roll Radius R_bu_6 [mm] *)
    rRollCrown_Ground_F6 : REAL;                            (* Stand F6 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F6 : REAL;                          (* Stand F6 Mill Housing Structural Elastic Modulus [kN/mm] *)
    rTargetGauge_F7 : REAL;                                 (* Stand F7 Target Exit Strip Gauge h_7 [mm] *)
    rWorkRollRadius_F7 : REAL;                              (* Stand F7 Nominal Work Roll Radius R_7 [mm] *)
    rBackupRollRadius_F7 : REAL;                            (* Stand F7 Nominal Backup Roll Radius R_bu_7 [mm] *)
    rRollCrown_Ground_F7 : REAL;                            (* Stand F7 Cold Ground Initial Work Roll Crown [um] *)
    rNominalMillModulus_F7 : REAL;                          (* Stand F7 Mill Housing Structural Elastic Modulus [kN/mm] *)

    (* ================================================================= *)
    (* 4. INTER-STAND LOOPER SETPOINTS & TARGET SPECIFIC TENSIONS (L1-L6)*)
    (* ================================================================= *)
    rLooperAngle_SP_L1 : REAL;                              (* Looper L1 (Stands F1-F2) Target Operating Angle theta [deg] *)
    rSpecificTension_SP_L1 : REAL;                          (* Looper L1 Target Strip Specific Inter-Stand Tension sigma [MPa] *)
    rLooperArmLength_L1 : REAL;                             (* Looper L1 Mechanical Arm Radius From Pivot to Roll Axis [mm] *)
    rLooperRollMass_L1 : REAL;                              (* Looper L1 Total Roller + Bearings Assembled Mass [kg] *)
    rLooperArmInertia_L1 : REAL;                            (* Looper L1 Polar Moment of Inertia Around Pivot J_zz [kg.m2] *)
    rInterStandDistance_L1 : REAL;                          (* Physical Centerline Distance Between Stands F1 and F2 [mm] *)
    rPassLineOffset_L1 : REAL;                              (* Mechanical Pass Line Height Above Looper Pivot Axis [mm] *)
    rLooperAngle_SP_L2 : REAL;                              (* Looper L2 (Stands F2-F3) Target Operating Angle theta [deg] *)
    rSpecificTension_SP_L2 : REAL;                          (* Looper L2 Target Strip Specific Inter-Stand Tension sigma [MPa] *)
    rLooperArmLength_L2 : REAL;                             (* Looper L2 Mechanical Arm Radius From Pivot to Roll Axis [mm] *)
    rLooperRollMass_L2 : REAL;                              (* Looper L2 Total Roller + Bearings Assembled Mass [kg] *)
    rLooperArmInertia_L2 : REAL;                            (* Looper L2 Polar Moment of Inertia Around Pivot J_zz [kg.m2] *)
    rInterStandDistance_L2 : REAL;                          (* Physical Centerline Distance Between Stands F2 and F3 [mm] *)
    rPassLineOffset_L2 : REAL;                              (* Mechanical Pass Line Height Above Looper Pivot Axis [mm] *)
    rLooperAngle_SP_L3 : REAL;                              (* Looper L3 (Stands F3-F4) Target Operating Angle theta [deg] *)
    rSpecificTension_SP_L3 : REAL;                          (* Looper L3 Target Strip Specific Inter-Stand Tension sigma [MPa] *)
    rLooperArmLength_L3 : REAL;                             (* Looper L3 Mechanical Arm Radius From Pivot to Roll Axis [mm] *)
    rLooperRollMass_L3 : REAL;                              (* Looper L3 Total Roller + Bearings Assembled Mass [kg] *)
    rLooperArmInertia_L3 : REAL;                            (* Looper L3 Polar Moment of Inertia Around Pivot J_zz [kg.m2] *)
    rInterStandDistance_L3 : REAL;                          (* Physical Centerline Distance Between Stands F3 and F4 [mm] *)
    rPassLineOffset_L3 : REAL;                              (* Mechanical Pass Line Height Above Looper Pivot Axis [mm] *)
    rLooperAngle_SP_L4 : REAL;                              (* Looper L4 (Stands F4-F5) Target Operating Angle theta [deg] *)
    rSpecificTension_SP_L4 : REAL;                          (* Looper L4 Target Strip Specific Inter-Stand Tension sigma [MPa] *)
    rLooperArmLength_L4 : REAL;                             (* Looper L4 Mechanical Arm Radius From Pivot to Roll Axis [mm] *)
    rLooperRollMass_L4 : REAL;                              (* Looper L4 Total Roller + Bearings Assembled Mass [kg] *)
    rLooperArmInertia_L4 : REAL;                            (* Looper L4 Polar Moment of Inertia Around Pivot J_zz [kg.m2] *)
    rInterStandDistance_L4 : REAL;                          (* Physical Centerline Distance Between Stands F4 and F5 [mm] *)
    rPassLineOffset_L4 : REAL;                              (* Mechanical Pass Line Height Above Looper Pivot Axis [mm] *)
    rLooperAngle_SP_L5 : REAL;                              (* Looper L5 (Stands F5-F6) Target Operating Angle theta [deg] *)
    rSpecificTension_SP_L5 : REAL;                          (* Looper L5 Target Strip Specific Inter-Stand Tension sigma [MPa] *)
    rLooperArmLength_L5 : REAL;                             (* Looper L5 Mechanical Arm Radius From Pivot to Roll Axis [mm] *)
    rLooperRollMass_L5 : REAL;                              (* Looper L5 Total Roller + Bearings Assembled Mass [kg] *)
    rLooperArmInertia_L5 : REAL;                            (* Looper L5 Polar Moment of Inertia Around Pivot J_zz [kg.m2] *)
    rInterStandDistance_L5 : REAL;                          (* Physical Centerline Distance Between Stands F5 and F6 [mm] *)
    rPassLineOffset_L5 : REAL;                              (* Mechanical Pass Line Height Above Looper Pivot Axis [mm] *)
    rLooperAngle_SP_L6 : REAL;                              (* Looper L6 (Stands F6-F7) Target Operating Angle theta [deg] *)
    rSpecificTension_SP_L6 : REAL;                          (* Looper L6 Target Strip Specific Inter-Stand Tension sigma [MPa] *)
    rLooperArmLength_L6 : REAL;                             (* Looper L6 Mechanical Arm Radius From Pivot to Roll Axis [mm] *)
    rLooperRollMass_L6 : REAL;                              (* Looper L6 Total Roller + Bearings Assembled Mass [kg] *)
    rLooperArmInertia_L6 : REAL;                            (* Looper L6 Polar Moment of Inertia Around Pivot J_zz [kg.m2] *)
    rInterStandDistance_L6 : REAL;                          (* Physical Centerline Distance Between Stands F6 and F7 [mm] *)
    rPassLineOffset_L6 : REAL;                              (* Mechanical Pass Line Height Above Looper Pivot Axis [mm] *)

    (* ================================================================= *)
    (* 5. STAND MAIN DRIVE SPEED & TORQUE OPERATING INPUTS (F1-F7)       *)
    (* ================================================================= *)
    rMainDriveSpeed_SP_F1 : REAL;                           (* Stand F1 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F1 : REAL;                                   (* Stand F1 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F1 : REAL;                             (* Stand F1 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F1 : REAL;                            (* Stand F1 Main Drive Rated Continuous Torque [kN.m] *)
    rMainDriveSpeed_SP_F2 : REAL;                           (* Stand F2 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F2 : REAL;                                   (* Stand F2 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F2 : REAL;                             (* Stand F2 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F2 : REAL;                            (* Stand F2 Main Drive Rated Continuous Torque [kN.m] *)
    rMainDriveSpeed_SP_F3 : REAL;                           (* Stand F3 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F3 : REAL;                                   (* Stand F3 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F3 : REAL;                             (* Stand F3 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F3 : REAL;                            (* Stand F3 Main Drive Rated Continuous Torque [kN.m] *)
    rMainDriveSpeed_SP_F4 : REAL;                           (* Stand F4 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F4 : REAL;                                   (* Stand F4 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F4 : REAL;                             (* Stand F4 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F4 : REAL;                            (* Stand F4 Main Drive Rated Continuous Torque [kN.m] *)
    rMainDriveSpeed_SP_F5 : REAL;                           (* Stand F5 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F5 : REAL;                                   (* Stand F5 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F5 : REAL;                             (* Stand F5 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F5 : REAL;                            (* Stand F5 Main Drive Rated Continuous Torque [kN.m] *)
    rMainDriveSpeed_SP_F6 : REAL;                           (* Stand F6 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F6 : REAL;                                   (* Stand F6 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F6 : REAL;                             (* Stand F6 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F6 : REAL;                            (* Stand F6 Main Drive Rated Continuous Torque [kN.m] *)
    rMainDriveSpeed_SP_F7 : REAL;                           (* Stand F7 Main Drive Base Rotational Speed Setpoint [rpm] *)
    rGearRatio_F7 : REAL;                                   (* Stand F7 Main Reduction Pinion Gearbox Ratio [-] *)
    rMotorRatedPower_F7 : REAL;                             (* Stand F7 Main DC/AC Drive Motor Rated Shaft Power [kW] *)
    rMotorRatedTorque_F7 : REAL;                            (* Stand F7 Main Drive Rated Continuous Torque [kN.m] *)

    (* ================================================================= *)
    (* 6. HYDRAULIC GAP (HGC), BENDING (WRB) & CVC PROFILE SETPOINTS     *)
    (* ================================================================= *)
    rRollGapBase_SP_F1 : REAL;                              (* Stand F1 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F1 : REAL;                             (* Stand F1 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F1 : REAL;                                (* Stand F1 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F1 : REAL;                     (* Stand F1 Work Roll Top/Bottom Cooling Water Flow [l/min] *)
    rRollGapBase_SP_F2 : REAL;                              (* Stand F2 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F2 : REAL;                             (* Stand F2 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F2 : REAL;                                (* Stand F2 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F2 : REAL;                     (* Stand F2 Work Roll Top/Bottom Cooling Water Flow [l/min] *)
    rRollGapBase_SP_F3 : REAL;                              (* Stand F3 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F3 : REAL;                             (* Stand F3 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F3 : REAL;                                (* Stand F3 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F3 : REAL;                     (* Stand F3 Work Roll Top/Bottom Cooling Water Flow [l/min] *)
    rRollGapBase_SP_F4 : REAL;                              (* Stand F4 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F4 : REAL;                             (* Stand F4 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F4 : REAL;                                (* Stand F4 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F4 : REAL;                     (* Stand F4 Work Roll Top/Bottom Cooling Water Flow [l/min] *)
    rRollGapBase_SP_F5 : REAL;                              (* Stand F5 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F5 : REAL;                             (* Stand F5 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F5 : REAL;                                (* Stand F5 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F5 : REAL;                     (* Stand F5 Work Roll Top/Bottom Cooling Water Flow [l/min] *)
    rRollGapBase_SP_F6 : REAL;                              (* Stand F6 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F6 : REAL;                             (* Stand F6 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F6 : REAL;                                (* Stand F6 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F6 : REAL;                     (* Stand F6 Work Roll Top/Bottom Cooling Water Flow [l/min] *)
    rRollGapBase_SP_F7 : REAL;                              (* Stand F7 Hydraulic Gap Control (HGC) Base Position [mm] *)
    rWRB_Pressure_SP_F7 : REAL;                             (* Stand F7 Work Roll Bending (WRB) Hydraulic Setpoint [bar] *)
    rCVC_Shift_SP_F7 : REAL;                                (* Stand F7 Continuous Variable Crown Intermediate Shift [mm] *)
    rWorkRollCooling_Flow_SP_F7 : REAL;                     (* Stand F7 Work Roll Top/Bottom Cooling Water Flow [l/min] *)

    (* ================================================================= *)
    (* 7. HYDRAULIC RING MAIN FLUID SUPPLY & SYSTEM PRESSURE SENSORS     *)
    (* ================================================================= *)
    rHydraulicSupply_Press : REAL;                              (* 280-bar Servo Ring Main High-Pressure Supply Header [bar] *)
    rHydraulicReturn_Press : REAL;                              (* Low-Pressure Tank Return Header Pressure [bar] *)
    rHydraulicFluid_Temp : REAL;                                (* HFC Synthetic Water-Glycol Hydraulic Oil Temperature [deg C] *)
    rHydraulicAccumulator_Press : REAL;                         (* Bladder Accumulator Bank Pre-Charge Dynamic Pressure [bar] *)
    rWorkRollCooling_SupplyPress : REAL;                        (* High-Volume Mill Stand Roll Cooling Water Header [bar] *)
    rWorkRollCooling_SupplyTemp : REAL;                         (* Recirculated Industrial Clarified Cooling Water Temp [deg C] *)

    (* ================================================================= *)
    (* 8. RAW SENSOR CHANNELS — 39 SENSOR TRIADS FOR 2oo3 TMR VOTING     *)
    (* ================================================================= *)
    (* 8.1 Looper Angular Position Resolvers/Encoders: 6 loopers x 3 ch = 18 ch *)
    rLooperAngle_L1_Ch1 : REAL;                             (* Looper L1 Absolute Resolver Angle Channel 1 [deg] *)
    rLooperAngle_L1_Ch2 : REAL;                             (* Looper L1 Optical Rotary Encoder Angle Channel 2 [deg] *)
    rLooperAngle_L1_Ch3 : REAL;                             (* Looper L1 Redundant Angular SSI Sensor Channel 3 [deg] *)
    rLooperAngle_L2_Ch1 : REAL;                             (* Looper L2 Absolute Resolver Angle Channel 1 [deg] *)
    rLooperAngle_L2_Ch2 : REAL;                             (* Looper L2 Optical Rotary Encoder Angle Channel 2 [deg] *)
    rLooperAngle_L2_Ch3 : REAL;                             (* Looper L2 Redundant Angular SSI Sensor Channel 3 [deg] *)
    rLooperAngle_L3_Ch1 : REAL;                             (* Looper L3 Absolute Resolver Angle Channel 1 [deg] *)
    rLooperAngle_L3_Ch2 : REAL;                             (* Looper L3 Optical Rotary Encoder Angle Channel 2 [deg] *)
    rLooperAngle_L3_Ch3 : REAL;                             (* Looper L3 Redundant Angular SSI Sensor Channel 3 [deg] *)
    rLooperAngle_L4_Ch1 : REAL;                             (* Looper L4 Absolute Resolver Angle Channel 1 [deg] *)
    rLooperAngle_L4_Ch2 : REAL;                             (* Looper L4 Optical Rotary Encoder Angle Channel 2 [deg] *)
    rLooperAngle_L4_Ch3 : REAL;                             (* Looper L4 Redundant Angular SSI Sensor Channel 3 [deg] *)
    rLooperAngle_L5_Ch1 : REAL;                             (* Looper L5 Absolute Resolver Angle Channel 1 [deg] *)
    rLooperAngle_L5_Ch2 : REAL;                             (* Looper L5 Optical Rotary Encoder Angle Channel 2 [deg] *)
    rLooperAngle_L5_Ch3 : REAL;                             (* Looper L5 Redundant Angular SSI Sensor Channel 3 [deg] *)
    rLooperAngle_L6_Ch1 : REAL;                             (* Looper L6 Absolute Resolver Angle Channel 1 [deg] *)
    rLooperAngle_L6_Ch2 : REAL;                             (* Looper L6 Optical Rotary Encoder Angle Channel 2 [deg] *)
    rLooperAngle_L6_Ch3 : REAL;                             (* Looper L6 Redundant Angular SSI Sensor Channel 3 [deg] *)

    (* 8.2 Looper Hydraulic Cylinder Differential Pressure: 6 loopers x 3 ch = 18 ch *)
    rLooperDiffPress_L1_Ch1 : REAL;                         (* Looper L1 Cylinder Delta-P Transducer Channel 1 [bar] *)
    rLooperDiffPress_L1_Ch2 : REAL;                         (* Looper L1 Cylinder Delta-P Transducer Channel 2 [bar] *)
    rLooperDiffPress_L1_Ch3 : REAL;                         (* Looper L1 Cylinder Delta-P Transducer Channel 3 [bar] *)
    rLooperDiffPress_L2_Ch1 : REAL;                         (* Looper L2 Cylinder Delta-P Transducer Channel 1 [bar] *)
    rLooperDiffPress_L2_Ch2 : REAL;                         (* Looper L2 Cylinder Delta-P Transducer Channel 2 [bar] *)
    rLooperDiffPress_L2_Ch3 : REAL;                         (* Looper L2 Cylinder Delta-P Transducer Channel 3 [bar] *)
    rLooperDiffPress_L3_Ch1 : REAL;                         (* Looper L3 Cylinder Delta-P Transducer Channel 1 [bar] *)
    rLooperDiffPress_L3_Ch2 : REAL;                         (* Looper L3 Cylinder Delta-P Transducer Channel 2 [bar] *)
    rLooperDiffPress_L3_Ch3 : REAL;                         (* Looper L3 Cylinder Delta-P Transducer Channel 3 [bar] *)
    rLooperDiffPress_L4_Ch1 : REAL;                         (* Looper L4 Cylinder Delta-P Transducer Channel 1 [bar] *)
    rLooperDiffPress_L4_Ch2 : REAL;                         (* Looper L4 Cylinder Delta-P Transducer Channel 2 [bar] *)
    rLooperDiffPress_L4_Ch3 : REAL;                         (* Looper L4 Cylinder Delta-P Transducer Channel 3 [bar] *)
    rLooperDiffPress_L5_Ch1 : REAL;                         (* Looper L5 Cylinder Delta-P Transducer Channel 1 [bar] *)
    rLooperDiffPress_L5_Ch2 : REAL;                         (* Looper L5 Cylinder Delta-P Transducer Channel 2 [bar] *)
    rLooperDiffPress_L5_Ch3 : REAL;                         (* Looper L5 Cylinder Delta-P Transducer Channel 3 [bar] *)
    rLooperDiffPress_L6_Ch1 : REAL;                         (* Looper L6 Cylinder Delta-P Transducer Channel 1 [bar] *)
    rLooperDiffPress_L6_Ch2 : REAL;                         (* Looper L6 Cylinder Delta-P Transducer Channel 2 [bar] *)
    rLooperDiffPress_L6_Ch3 : REAL;                         (* Looper L6 Cylinder Delta-P Transducer Channel 3 [bar] *)

    (* 8.3 Stand Main Drive Motor Torque Estimators: 7 stands x 3 ch = 21 ch *)
    rStandTorque_F1_Ch1 : REAL;                             (* Stand F1 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F1_Ch2 : REAL;                             (* Stand F1 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F1_Ch3 : REAL;                             (* Stand F1 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)
    rStandTorque_F2_Ch1 : REAL;                             (* Stand F2 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F2_Ch2 : REAL;                             (* Stand F2 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F2_Ch3 : REAL;                             (* Stand F2 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)
    rStandTorque_F3_Ch1 : REAL;                             (* Stand F3 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F3_Ch2 : REAL;                             (* Stand F3 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F3_Ch3 : REAL;                             (* Stand F3 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)
    rStandTorque_F4_Ch1 : REAL;                             (* Stand F4 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F4_Ch2 : REAL;                             (* Stand F4 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F4_Ch3 : REAL;                             (* Stand F4 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)
    rStandTorque_F5_Ch1 : REAL;                             (* Stand F5 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F5_Ch2 : REAL;                             (* Stand F5 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F5_Ch3 : REAL;                             (* Stand F5 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)
    rStandTorque_F6_Ch1 : REAL;                             (* Stand F6 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F6_Ch2 : REAL;                             (* Stand F6 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F6_Ch3 : REAL;                             (* Stand F6 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)
    rStandTorque_F7_Ch1 : REAL;                             (* Stand F7 Drive VFD Inverter Torque Observer Ch1 [kN.m] *)
    rStandTorque_F7_Ch2 : REAL;                             (* Stand F7 Drive Armature Current Torque Est Ch2 [kN.m] *)
    rStandTorque_F7_Ch3 : REAL;                             (* Stand F7 Spindle Dynamic Strain Gauge Telemetry Ch3 [kN.m] *)

    (* 8.4 Inter-Stand Optical Pyrometers: 6 zones x 3 ch = 18 ch *)
    rStripTemp_Z1_Ch1 : REAL;                               (* Zone Z1 (Stands F1-F2) Optical Pyrometer Head 1 [deg C] *)
    rStripTemp_Z1_Ch2 : REAL;                               (* Zone Z1 (Stands F1-F2) Dual-Wavelength Pyrometer 2 [deg C] *)
    rStripTemp_Z1_Ch3 : REAL;                               (* Zone Z1 (Stands F1-F2) Redundant Fiber-Optic Pyrometer 3 [deg C] *)
    rStripTemp_Z2_Ch1 : REAL;                               (* Zone Z2 (Stands F2-F3) Optical Pyrometer Head 1 [deg C] *)
    rStripTemp_Z2_Ch2 : REAL;                               (* Zone Z2 (Stands F2-F3) Dual-Wavelength Pyrometer 2 [deg C] *)
    rStripTemp_Z2_Ch3 : REAL;                               (* Zone Z2 (Stands F2-F3) Redundant Fiber-Optic Pyrometer 3 [deg C] *)
    rStripTemp_Z3_Ch1 : REAL;                               (* Zone Z3 (Stands F3-F4) Optical Pyrometer Head 1 [deg C] *)
    rStripTemp_Z3_Ch2 : REAL;                               (* Zone Z3 (Stands F3-F4) Dual-Wavelength Pyrometer 2 [deg C] *)
    rStripTemp_Z3_Ch3 : REAL;                               (* Zone Z3 (Stands F3-F4) Redundant Fiber-Optic Pyrometer 3 [deg C] *)
    rStripTemp_Z4_Ch1 : REAL;                               (* Zone Z4 (Stands F4-F5) Optical Pyrometer Head 1 [deg C] *)
    rStripTemp_Z4_Ch2 : REAL;                               (* Zone Z4 (Stands F4-F5) Dual-Wavelength Pyrometer 2 [deg C] *)
    rStripTemp_Z4_Ch3 : REAL;                               (* Zone Z4 (Stands F4-F5) Redundant Fiber-Optic Pyrometer 3 [deg C] *)
    rStripTemp_Z5_Ch1 : REAL;                               (* Zone Z5 (Stands F5-F6) Optical Pyrometer Head 1 [deg C] *)
    rStripTemp_Z5_Ch2 : REAL;                               (* Zone Z5 (Stands F5-F6) Dual-Wavelength Pyrometer 2 [deg C] *)
    rStripTemp_Z5_Ch3 : REAL;                               (* Zone Z5 (Stands F5-F6) Redundant Fiber-Optic Pyrometer 3 [deg C] *)
    rStripTemp_Z6_Ch1 : REAL;                               (* Zone Z6 (Stands F6-F7) Optical Pyrometer Head 1 [deg C] *)
    rStripTemp_Z6_Ch2 : REAL;                               (* Zone Z6 (Stands F6-F7) Dual-Wavelength Pyrometer 2 [deg C] *)
    rStripTemp_Z6_Ch3 : REAL;                               (* Zone Z6 (Stands F6-F7) Redundant Fiber-Optic Pyrometer 3 [deg C] *)

    (* 8.5 Mill Roll Force Load Cells: 7 stands x 3 ch = 21 ch *)
    rRollForce_F1_Ch1 : REAL;                               (* Stand F1 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F1_Ch2 : REAL;                               (* Stand F1 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F1_Ch3 : REAL;                               (* Stand F1 Housing Top Pressure Transducer Channel 3 [kN] *)
    rRollForce_F2_Ch1 : REAL;                               (* Stand F2 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F2_Ch2 : REAL;                               (* Stand F2 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F2_Ch3 : REAL;                               (* Stand F2 Housing Top Pressure Transducer Channel 3 [kN] *)
    rRollForce_F3_Ch1 : REAL;                               (* Stand F3 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F3_Ch2 : REAL;                               (* Stand F3 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F3_Ch3 : REAL;                               (* Stand F3 Housing Top Pressure Transducer Channel 3 [kN] *)
    rRollForce_F4_Ch1 : REAL;                               (* Stand F4 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F4_Ch2 : REAL;                               (* Stand F4 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F4_Ch3 : REAL;                               (* Stand F4 Housing Top Pressure Transducer Channel 3 [kN] *)
    rRollForce_F5_Ch1 : REAL;                               (* Stand F5 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F5_Ch2 : REAL;                               (* Stand F5 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F5_Ch3 : REAL;                               (* Stand F5 Housing Top Pressure Transducer Channel 3 [kN] *)
    rRollForce_F6_Ch1 : REAL;                               (* Stand F6 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F6_Ch2 : REAL;                               (* Stand F6 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F6_Ch3 : REAL;                               (* Stand F6 Housing Top Pressure Transducer Channel 3 [kN] *)
    rRollForce_F7_Ch1 : REAL;                               (* Stand F7 Drive-Side Load Cell Triad Channel 1 [kN] *)
    rRollForce_F7_Ch2 : REAL;                               (* Stand F7 Operator-Side Load Cell Triad Channel 2 [kN] *)
    rRollForce_F7_Ch3 : REAL;                               (* Stand F7 Housing Top Pressure Transducer Channel 3 [kN] *)

    (* 8.6 Work Roll Bending Pressure Triads: 7 stands x 3 ch = 21 ch *)
    rWRB_Press_F1_Ch1 : REAL;                               (* Stand F1 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F1_Ch2 : REAL;                               (* Stand F1 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F1_Ch3 : REAL;                               (* Stand F1 Work Roll Bending Return Pressure Ch3 [bar] *)
    rWRB_Press_F2_Ch1 : REAL;                               (* Stand F2 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F2_Ch2 : REAL;                               (* Stand F2 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F2_Ch3 : REAL;                               (* Stand F2 Work Roll Bending Return Pressure Ch3 [bar] *)
    rWRB_Press_F3_Ch1 : REAL;                               (* Stand F3 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F3_Ch2 : REAL;                               (* Stand F3 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F3_Ch3 : REAL;                               (* Stand F3 Work Roll Bending Return Pressure Ch3 [bar] *)
    rWRB_Press_F4_Ch1 : REAL;                               (* Stand F4 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F4_Ch2 : REAL;                               (* Stand F4 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F4_Ch3 : REAL;                               (* Stand F4 Work Roll Bending Return Pressure Ch3 [bar] *)
    rWRB_Press_F5_Ch1 : REAL;                               (* Stand F5 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F5_Ch2 : REAL;                               (* Stand F5 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F5_Ch3 : REAL;                               (* Stand F5 Work Roll Bending Return Pressure Ch3 [bar] *)
    rWRB_Press_F6_Ch1 : REAL;                               (* Stand F6 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F6_Ch2 : REAL;                               (* Stand F6 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F6_Ch3 : REAL;                               (* Stand F6 Work Roll Bending Return Pressure Ch3 [bar] *)
    rWRB_Press_F7_Ch1 : REAL;                               (* Stand F7 Work Roll Bending Block A Pressure Ch1 [bar] *)
    rWRB_Press_F7_Ch2 : REAL;                               (* Stand F7 Work Roll Bending Block B Pressure Ch2 [bar] *)
    rWRB_Press_F7_Ch3 : REAL;                               (* Stand F7 Work Roll Bending Return Pressure Ch3 [bar] *)

    (* ================================================================= *)
    (* 9. ISO 13849-1 SAFETY SENSOR HARDWARE DUAL CHANNELS               *)
    (* ================================================================= *)
    bSafetyGate_MillEnclosure_ChA : BOOL;                       (* Finishing Stand Safety Fence Interlock Channel A [0=Open] [-] *)
    bSafetyGate_MillEnclosure_ChB : BOOL;                       (* Finishing Stand Safety Fence Interlock Channel B [0=Open] [-] *)
    bCropShear_ArmSafety_ChA : BOOL;                            (* Flying Crop Shear Blast Guard Arm Interlock Ch A [-] *)
    bCropShear_ArmSafety_ChB : BOOL;                            (* Flying Crop Shear Blast Guard Arm Interlock Ch B [-] *)
    bCobbleDetector_Laser_ChA : BOOL;                           (* Inter-Stand Optical Cobble Laser Curtain Ch A [0=Cobble] [-] *)
    bCobbleDetector_Laser_ChB : BOOL;                           (* Inter-Stand Optical Cobble Laser Curtain Ch B [0=Cobble] [-] *)
    bDrive_STO_Status_ChA : BOOL;                               (* Stand Main Drives Hardware STO Contactor Ch A [-] *)
    bDrive_STO_Status_ChB : BOOL;                               (* Stand Main Drives Hardware STO Contactor Ch B [-] *)
    bLooperDumpValve_Feedback_ChA : BOOL;                       (* Emergency Looper Fast Gravity Dump Feedback Ch A [-] *)
    bLooperDumpValve_Feedback_ChB : BOOL;                       (* Emergency Looper Fast Gravity Dump Feedback Ch B [-] *)
END_VAR

VAR_OUTPUT
    (* ================================================================= *)
    (* 1. STAND SPEED TRIM COMMANDS FOR MASS-FLOW BALANCE (F1-F7)        *)
    (* ================================================================= *)
    rSpeedTrim_F1 : REAL;                                   (* Stand F1 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F1 : REAL;                           (* Stand F1 Drive Torque Demand Reference [kN.m] *)
    rSpeedTrim_F2 : REAL;                                   (* Stand F2 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F2 : REAL;                           (* Stand F2 Drive Torque Demand Reference [kN.m] *)
    rSpeedTrim_F3 : REAL;                                   (* Stand F3 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F3 : REAL;                           (* Stand F3 Drive Torque Demand Reference [kN.m] *)
    rSpeedTrim_F4 : REAL;                                   (* Stand F4 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F4 : REAL;                           (* Stand F4 Drive Torque Demand Reference [kN.m] *)
    rSpeedTrim_F5 : REAL;                                   (* Stand F5 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F5 : REAL;                           (* Stand F5 Drive Torque Demand Reference [kN.m] *)
    rSpeedTrim_F6 : REAL;                                   (* Stand F6 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F6 : REAL;                           (* Stand F6 Drive Torque Demand Reference [kN.m] *)
    rSpeedTrim_F7 : REAL;                                   (* Stand F7 Dynamic Main Drive Speed Trim Correction [m/s] *)
    rMotorTorqueDemand_F7 : REAL;                           (* Stand F7 Drive Torque Demand Reference [kN.m] *)

    (* ================================================================= *)
    (* 2. HYDRAULIC LOOPER SERVO VALVE CURRENT COMMANDS (L1-L6)          *)
    (* ================================================================= *)
    rLooperServoCurrent_L1 : REAL;                          (* Looper L1 Moog High-Response Proportional Valve Current [mA] *)
    rLooperHydraulicTorque_L1 : REAL;                       (* Looper L1 Commanded Net Cylinder Torque Output [kN.m] *)
    rLooperServoCurrent_L2 : REAL;                          (* Looper L2 Moog High-Response Proportional Valve Current [mA] *)
    rLooperHydraulicTorque_L2 : REAL;                       (* Looper L2 Commanded Net Cylinder Torque Output [kN.m] *)
    rLooperServoCurrent_L3 : REAL;                          (* Looper L3 Moog High-Response Proportional Valve Current [mA] *)
    rLooperHydraulicTorque_L3 : REAL;                       (* Looper L3 Commanded Net Cylinder Torque Output [kN.m] *)
    rLooperServoCurrent_L4 : REAL;                          (* Looper L4 Moog High-Response Proportional Valve Current [mA] *)
    rLooperHydraulicTorque_L4 : REAL;                       (* Looper L4 Commanded Net Cylinder Torque Output [kN.m] *)
    rLooperServoCurrent_L5 : REAL;                          (* Looper L5 Moog High-Response Proportional Valve Current [mA] *)
    rLooperHydraulicTorque_L5 : REAL;                       (* Looper L5 Commanded Net Cylinder Torque Output [kN.m] *)
    rLooperServoCurrent_L6 : REAL;                          (* Looper L6 Moog High-Response Proportional Valve Current [mA] *)
    rLooperHydraulicTorque_L6 : REAL;                       (* Looper L6 Commanded Net Cylinder Torque Output [kN.m] *)

    (* ================================================================= *)
    (* 3. HYDRAULIC GAP (HGC), WRB & CVC PROFILE TRIM OUTPUTS (F1-F7)    *)
    (* ================================================================= *)
    rRollGapTrim_F1 : REAL;                                 (* Stand F1 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F1 : REAL;                            (* Stand F1 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F1 : REAL;                            (* Stand F1 Intermediate Continuous Variable Crown Shifting [mA] *)
    rRollGapTrim_F2 : REAL;                                 (* Stand F2 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F2 : REAL;                            (* Stand F2 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F2 : REAL;                            (* Stand F2 Intermediate Continuous Variable Crown Shifting [mA] *)
    rRollGapTrim_F3 : REAL;                                 (* Stand F3 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F3 : REAL;                            (* Stand F3 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F3 : REAL;                            (* Stand F3 Intermediate Continuous Variable Crown Shifting [mA] *)
    rRollGapTrim_F4 : REAL;                                 (* Stand F4 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F4 : REAL;                            (* Stand F4 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F4 : REAL;                            (* Stand F4 Intermediate Continuous Variable Crown Shifting [mA] *)
    rRollGapTrim_F5 : REAL;                                 (* Stand F5 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F5 : REAL;                            (* Stand F5 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F5 : REAL;                            (* Stand F5 Intermediate Continuous Variable Crown Shifting [mA] *)
    rRollGapTrim_F6 : REAL;                                 (* Stand F6 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F6 : REAL;                            (* Stand F6 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F6 : REAL;                            (* Stand F6 Intermediate Continuous Variable Crown Shifting [mA] *)
    rRollGapTrim_F7 : REAL;                                 (* Stand F7 Dynamic Hydraulic Roll Gap AGC Adjustment [um] *)
    rWRB_ServoCurrent_F7 : REAL;                            (* Stand F7 Work Roll Bending Proportional Valve Command [mA] *)
    rCVC_ServoCurrent_F7 : REAL;                            (* Stand F7 Intermediate Continuous Variable Crown Shifting [mA] *)

    (* ================================================================= *)
    (* 4. CYBER-PHYSICAL OBSERVED PROCESS VARIABLES                      *)
    (* ================================================================= *)
    rObsSpecificTension_L1 : REAL;                          (* Observed Strip Inter-Stand Specific Tension sigma [MPa] *)
    rObsStripTotalTension_L1 : REAL;                        (* Observed Total Strip Longitudinal Tension T_total [kN] *)
    rObsLooperContactForce_L1 : REAL;                       (* Observed Looper Roller Dynamic Contact Force F_strip [kN] *)
    rObsLooperAngle_L1 : REAL;                              (* Validated Looper Operating Angular Position theta [deg] *)
    rObsLooperOmega_L1 : REAL;                              (* Observed Looper Arm Angular Velocity omega [deg/s] *)
    rObsStripTemp_Z1 : REAL;                                (* Validated Inter-Stand Strip Surface Pyrometer Temp [deg C] *)
    rObsSpecificTension_L2 : REAL;                          (* Observed Strip Inter-Stand Specific Tension sigma [MPa] *)
    rObsStripTotalTension_L2 : REAL;                        (* Observed Total Strip Longitudinal Tension T_total [kN] *)
    rObsLooperContactForce_L2 : REAL;                       (* Observed Looper Roller Dynamic Contact Force F_strip [kN] *)
    rObsLooperAngle_L2 : REAL;                              (* Validated Looper Operating Angular Position theta [deg] *)
    rObsLooperOmega_L2 : REAL;                              (* Observed Looper Arm Angular Velocity omega [deg/s] *)
    rObsStripTemp_Z2 : REAL;                                (* Validated Inter-Stand Strip Surface Pyrometer Temp [deg C] *)
    rObsSpecificTension_L3 : REAL;                          (* Observed Strip Inter-Stand Specific Tension sigma [MPa] *)
    rObsStripTotalTension_L3 : REAL;                        (* Observed Total Strip Longitudinal Tension T_total [kN] *)
    rObsLooperContactForce_L3 : REAL;                       (* Observed Looper Roller Dynamic Contact Force F_strip [kN] *)
    rObsLooperAngle_L3 : REAL;                              (* Validated Looper Operating Angular Position theta [deg] *)
    rObsLooperOmega_L3 : REAL;                              (* Observed Looper Arm Angular Velocity omega [deg/s] *)
    rObsStripTemp_Z3 : REAL;                                (* Validated Inter-Stand Strip Surface Pyrometer Temp [deg C] *)
    rObsSpecificTension_L4 : REAL;                          (* Observed Strip Inter-Stand Specific Tension sigma [MPa] *)
    rObsStripTotalTension_L4 : REAL;                        (* Observed Total Strip Longitudinal Tension T_total [kN] *)
    rObsLooperContactForce_L4 : REAL;                       (* Observed Looper Roller Dynamic Contact Force F_strip [kN] *)
    rObsLooperAngle_L4 : REAL;                              (* Validated Looper Operating Angular Position theta [deg] *)
    rObsLooperOmega_L4 : REAL;                              (* Observed Looper Arm Angular Velocity omega [deg/s] *)
    rObsStripTemp_Z4 : REAL;                                (* Validated Inter-Stand Strip Surface Pyrometer Temp [deg C] *)
    rObsSpecificTension_L5 : REAL;                          (* Observed Strip Inter-Stand Specific Tension sigma [MPa] *)
    rObsStripTotalTension_L5 : REAL;                        (* Observed Total Strip Longitudinal Tension T_total [kN] *)
    rObsLooperContactForce_L5 : REAL;                       (* Observed Looper Roller Dynamic Contact Force F_strip [kN] *)
    rObsLooperAngle_L5 : REAL;                              (* Validated Looper Operating Angular Position theta [deg] *)
    rObsLooperOmega_L5 : REAL;                              (* Observed Looper Arm Angular Velocity omega [deg/s] *)
    rObsStripTemp_Z5 : REAL;                                (* Validated Inter-Stand Strip Surface Pyrometer Temp [deg C] *)
    rObsSpecificTension_L6 : REAL;                          (* Observed Strip Inter-Stand Specific Tension sigma [MPa] *)
    rObsStripTotalTension_L6 : REAL;                        (* Observed Total Strip Longitudinal Tension T_total [kN] *)
    rObsLooperContactForce_L6 : REAL;                       (* Observed Looper Roller Dynamic Contact Force F_strip [kN] *)
    rObsLooperAngle_L6 : REAL;                              (* Validated Looper Operating Angular Position theta [deg] *)
    rObsLooperOmega_L6 : REAL;                              (* Observed Looper Arm Angular Velocity omega [deg/s] *)
    rObsStripTemp_Z6 : REAL;                                (* Validated Inter-Stand Strip Surface Pyrometer Temp [deg C] *)
    rForwardSlip_F1 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_1 [-] *)
    rObsRollForce_F1 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_1 [kN] *)
    rThermalCrown_F1 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_1 [um] *)
    rExitStripSpeed_F1 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_1 [m/s] *)
    rForwardSlip_F2 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_2 [-] *)
    rObsRollForce_F2 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_2 [kN] *)
    rThermalCrown_F2 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_2 [um] *)
    rExitStripSpeed_F2 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_2 [m/s] *)
    rForwardSlip_F3 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_3 [-] *)
    rObsRollForce_F3 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_3 [kN] *)
    rThermalCrown_F3 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_3 [um] *)
    rExitStripSpeed_F3 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_3 [m/s] *)
    rForwardSlip_F4 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_4 [-] *)
    rObsRollForce_F4 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_4 [kN] *)
    rThermalCrown_F4 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_4 [um] *)
    rExitStripSpeed_F4 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_4 [m/s] *)
    rForwardSlip_F5 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_5 [-] *)
    rObsRollForce_F5 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_5 [kN] *)
    rThermalCrown_F5 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_5 [um] *)
    rExitStripSpeed_F5 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_5 [m/s] *)
    rForwardSlip_F6 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_6 [-] *)
    rObsRollForce_F6 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_6 [kN] *)
    rThermalCrown_F6 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_6 [um] *)
    rExitStripSpeed_F6 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_6 [m/s] *)
    rForwardSlip_F7 : REAL;                                 (* Calculated Bland-Ford-Ellis Forward Slip Ratio f_7 [-] *)
    rObsRollForce_F7 : REAL;                                (* Validated Total Dynamic Roll Separating Force P_7 [kN] *)
    rThermalCrown_F7 : REAL;                                (* Calculated Work Roll Thermal Crown Expansion C_th_7 [um] *)
    rExitStripSpeed_F7 : REAL;                              (* Calculated Exit Strip Longitudinal Speed v_out_7 [m/s] *)

    (* ================================================================= *)
    (* 5. SAFETY INSTRUMENTED TRIP OUTPUTS (ISO 13849-1 CAT 4 PL e)      *)
    (* ================================================================= *)
    bCropShearFire_CMD : BOOL;                                  (* Cobble Emergency Flying Crop Shear Fast Pyrotechnic Trip [-] *)
    bFinishingMill_STO_Trip : BOOL;                             (* Finishing Mill Stands F1-F7 Safe Torque Off Master Trip [-] *)
    bRollGapFastOpen_AllStands : BOOL;                          (* Emergency 25 mm Roll Gap Fast Hydraulic Dump Cylinder Trip [-] *)
    bLooperEmergencyDump_L1 : BOOL;                         (* Looper L1 Gravity Drop Fast Cartridge Dump Valve Trip [-] *)
    bLooperEmergencyDump_L2 : BOOL;                         (* Looper L2 Gravity Drop Fast Cartridge Dump Valve Trip [-] *)
    bLooperEmergencyDump_L3 : BOOL;                         (* Looper L3 Gravity Drop Fast Cartridge Dump Valve Trip [-] *)
    bLooperEmergencyDump_L4 : BOOL;                         (* Looper L4 Gravity Drop Fast Cartridge Dump Valve Trip [-] *)
    bLooperEmergencyDump_L5 : BOOL;                         (* Looper L5 Gravity Drop Fast Cartridge Dump Valve Trip [-] *)
    bLooperEmergencyDump_L6 : BOOL;                         (* Looper L6 Gravity Drop Fast Cartridge Dump Valve Trip [-] *)

    (* ================================================================= *)
    (* 6. TELEMETRY, PACKML FSM & SPC PROCESS CAPABILITY OUTPUTS         *)
    (* ================================================================= *)
    ePackMLState_Out : INT;                                     (* Current Deterministic PackML Finite State Machine State [-] *)
    eRollingPhase_Out : INT;                                    (* Current Active Mill Rolling Execution Sub-Phase [-] *)
    rDeliveryGauge_Mean_mm : REAL;                              (* Rolling 50-Coil Exit Gauge Statistical Mean [mm] *)
    rDeliveryGauge_StdDev_mm : REAL;                            (* Rolling 50-Coil Exit Gauge Standard Deviation [mm] *)
    rCp_GaugeCapability : REAL;                                 (* Strip Exit Gauge Process Potential Index Cp [-] *)
    rCpk_GaugeCapability : REAL;                                (* Strip Exit Gauge Process Capability Index Cpk [-] *)
    rTensionStability_Index : REAL;                             (* Composite Inter-Stand Specific Tension Stability [%] *)
    rMillOEE_Availability_Pct : REAL;                           (* Finishing Mill Operational Availability Index [%] *)
    rMillOEE_Performance_Pct : REAL;                            (* Finishing Mill Mass Flow Rate Performance Index [%] *)
    rMillOEE_Quality_Pct : REAL;                                (* Strip Dimensional Tolerance Quality Yield Index [%] *)
    rMillOEE_Overall_Pct : REAL;                                (* Total Overall Equipment Effectiveness OEE Composite [%] *)
    dwStatusWord1 : DWORD;                                      (* 32-Bit Industrial Telemetry Status Register 1 [bitfield] *)
    dwStatusWord2 : DWORD;                                      (* 32-Bit Industrial Telemetry Status Register 2 [bitfield] *)
    dwStatusWord3 : DWORD;                                      (* 32-Bit Industrial Telemetry Status Register 3 [bitfield] *)
    dwStatusWord4 : DWORD;                                      (* 32-Bit Industrial Telemetry Status Register 4 [bitfield] *)
    dwAlarmWord1 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 1 [bitfield] *)
    dwAlarmWord2 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 2 [bitfield] *)
    dwAlarmWord3 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 3 [bitfield] *)
    dwAlarmWord4 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 4 [bitfield] *)
    dwAlarmWord5 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 5 [bitfield] *)
    dwAlarmWord6 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 6 [bitfield] *)
    dwAlarmWord7 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 7 [bitfield] *)
    dwAlarmWord8 : DWORD;                                   (* ANSI/ISA-18.2 Process Alarm Status Register 8 [bitfield] *)
    dwSafetyStatusWord : DWORD;                                 (* ISO 13849-1 Category 4 Safety SIF Status Register [bitfield] *)
END_VAR

VAR
    (* ================================================================= *)
    (* 1. INTERNAL CONSTANTS & CONVERSION FACTORS                        *)
    (* ================================================================= *)
    rPI : REAL := 3.141592653589793;                            (* Archimedes Mathematical Constant Pi [-] *)
    rDegToRad : REAL := 0.017453292519943;                      (* Degrees to Radians Angular Conversion Constant [rad/deg] *)
    rRadToDeg : REAL := 57.29577951308232;                      (* Radians to Degrees Angular Conversion Constant [deg/rad] *)
    rGravitationalAcc : REAL := 9.80665;                        (* Standard Acceleration Due to Earth Gravity g [m/s2] *)
    rSamplingTime_Ts : REAL := 0.002;                           (* Discrete Mill Automation Task Scan Period Ts (2 ms) [s] *)
    rSamplingTime_Inv : REAL := 500.0;                          (* Inverse Discrete Scan Task Frequency 1/Ts [Hz] *)

    (* ================================================================= *)
    (* 2. 2oo3 TMR SENSOR VOTING STRUCTURES ACROSS 39 SENSOR TRIADS      *)
    (* ================================================================= *)
    (* Looper L1 Angular Position TMR *)
    rTMR_LooperAngle_L1_Mid : REAL;                          (* Looper L1 Voted Angular Position [deg] *)
    rTMR_LooperAngle_L1_Prev : REAL;                         (* Looper L1 Previous Angular Position For Slew Limiting [deg] *)
    bTMR_LooperAngle_L1_Ch1_OK : BOOL := TRUE;               (* Looper L1 Resolver Channel 1 Health Status [-] *)
    bTMR_LooperAngle_L1_Ch2_OK : BOOL := TRUE;               (* Looper L1 Optical Channel 2 Health Status [-] *)
    bTMR_LooperAngle_L1_Ch3_OK : BOOL := TRUE;               (* Looper L1 SSI Channel 3 Health Status [-] *)
    bTMR_LooperAngle_L1_Degraded : BOOL;                     (* Looper L1 Operating on 1oo2 Degraded Mode [-] *)
    bTMR_LooperAngle_L1_Fault : BOOL;                        (* Looper L1 Position Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Angle_L1_Ch1 : DINT;                   (* Looper L1 Ch1 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L1_Ch2 : DINT;                   (* Looper L1 Ch2 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L1_Ch3 : DINT;                   (* Looper L1 Ch3 Discrepancy Debounce Scan Ticks [ticks] *)
    (* Looper L2 Angular Position TMR *)
    rTMR_LooperAngle_L2_Mid : REAL;                          (* Looper L2 Voted Angular Position [deg] *)
    rTMR_LooperAngle_L2_Prev : REAL;                         (* Looper L2 Previous Angular Position For Slew Limiting [deg] *)
    bTMR_LooperAngle_L2_Ch1_OK : BOOL := TRUE;               (* Looper L2 Resolver Channel 1 Health Status [-] *)
    bTMR_LooperAngle_L2_Ch2_OK : BOOL := TRUE;               (* Looper L2 Optical Channel 2 Health Status [-] *)
    bTMR_LooperAngle_L2_Ch3_OK : BOOL := TRUE;               (* Looper L2 SSI Channel 3 Health Status [-] *)
    bTMR_LooperAngle_L2_Degraded : BOOL;                     (* Looper L2 Operating on 1oo2 Degraded Mode [-] *)
    bTMR_LooperAngle_L2_Fault : BOOL;                        (* Looper L2 Position Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Angle_L2_Ch1 : DINT;                   (* Looper L2 Ch1 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L2_Ch2 : DINT;                   (* Looper L2 Ch2 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L2_Ch3 : DINT;                   (* Looper L2 Ch3 Discrepancy Debounce Scan Ticks [ticks] *)
    (* Looper L3 Angular Position TMR *)
    rTMR_LooperAngle_L3_Mid : REAL;                          (* Looper L3 Voted Angular Position [deg] *)
    rTMR_LooperAngle_L3_Prev : REAL;                         (* Looper L3 Previous Angular Position For Slew Limiting [deg] *)
    bTMR_LooperAngle_L3_Ch1_OK : BOOL := TRUE;               (* Looper L3 Resolver Channel 1 Health Status [-] *)
    bTMR_LooperAngle_L3_Ch2_OK : BOOL := TRUE;               (* Looper L3 Optical Channel 2 Health Status [-] *)
    bTMR_LooperAngle_L3_Ch3_OK : BOOL := TRUE;               (* Looper L3 SSI Channel 3 Health Status [-] *)
    bTMR_LooperAngle_L3_Degraded : BOOL;                     (* Looper L3 Operating on 1oo2 Degraded Mode [-] *)
    bTMR_LooperAngle_L3_Fault : BOOL;                        (* Looper L3 Position Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Angle_L3_Ch1 : DINT;                   (* Looper L3 Ch1 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L3_Ch2 : DINT;                   (* Looper L3 Ch2 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L3_Ch3 : DINT;                   (* Looper L3 Ch3 Discrepancy Debounce Scan Ticks [ticks] *)
    (* Looper L4 Angular Position TMR *)
    rTMR_LooperAngle_L4_Mid : REAL;                          (* Looper L4 Voted Angular Position [deg] *)
    rTMR_LooperAngle_L4_Prev : REAL;                         (* Looper L4 Previous Angular Position For Slew Limiting [deg] *)
    bTMR_LooperAngle_L4_Ch1_OK : BOOL := TRUE;               (* Looper L4 Resolver Channel 1 Health Status [-] *)
    bTMR_LooperAngle_L4_Ch2_OK : BOOL := TRUE;               (* Looper L4 Optical Channel 2 Health Status [-] *)
    bTMR_LooperAngle_L4_Ch3_OK : BOOL := TRUE;               (* Looper L4 SSI Channel 3 Health Status [-] *)
    bTMR_LooperAngle_L4_Degraded : BOOL;                     (* Looper L4 Operating on 1oo2 Degraded Mode [-] *)
    bTMR_LooperAngle_L4_Fault : BOOL;                        (* Looper L4 Position Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Angle_L4_Ch1 : DINT;                   (* Looper L4 Ch1 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L4_Ch2 : DINT;                   (* Looper L4 Ch2 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L4_Ch3 : DINT;                   (* Looper L4 Ch3 Discrepancy Debounce Scan Ticks [ticks] *)
    (* Looper L5 Angular Position TMR *)
    rTMR_LooperAngle_L5_Mid : REAL;                          (* Looper L5 Voted Angular Position [deg] *)
    rTMR_LooperAngle_L5_Prev : REAL;                         (* Looper L5 Previous Angular Position For Slew Limiting [deg] *)
    bTMR_LooperAngle_L5_Ch1_OK : BOOL := TRUE;               (* Looper L5 Resolver Channel 1 Health Status [-] *)
    bTMR_LooperAngle_L5_Ch2_OK : BOOL := TRUE;               (* Looper L5 Optical Channel 2 Health Status [-] *)
    bTMR_LooperAngle_L5_Ch3_OK : BOOL := TRUE;               (* Looper L5 SSI Channel 3 Health Status [-] *)
    bTMR_LooperAngle_L5_Degraded : BOOL;                     (* Looper L5 Operating on 1oo2 Degraded Mode [-] *)
    bTMR_LooperAngle_L5_Fault : BOOL;                        (* Looper L5 Position Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Angle_L5_Ch1 : DINT;                   (* Looper L5 Ch1 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L5_Ch2 : DINT;                   (* Looper L5 Ch2 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L5_Ch3 : DINT;                   (* Looper L5 Ch3 Discrepancy Debounce Scan Ticks [ticks] *)
    (* Looper L6 Angular Position TMR *)
    rTMR_LooperAngle_L6_Mid : REAL;                          (* Looper L6 Voted Angular Position [deg] *)
    rTMR_LooperAngle_L6_Prev : REAL;                         (* Looper L6 Previous Angular Position For Slew Limiting [deg] *)
    bTMR_LooperAngle_L6_Ch1_OK : BOOL := TRUE;               (* Looper L6 Resolver Channel 1 Health Status [-] *)
    bTMR_LooperAngle_L6_Ch2_OK : BOOL := TRUE;               (* Looper L6 Optical Channel 2 Health Status [-] *)
    bTMR_LooperAngle_L6_Ch3_OK : BOOL := TRUE;               (* Looper L6 SSI Channel 3 Health Status [-] *)
    bTMR_LooperAngle_L6_Degraded : BOOL;                     (* Looper L6 Operating on 1oo2 Degraded Mode [-] *)
    bTMR_LooperAngle_L6_Fault : BOOL;                        (* Looper L6 Position Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Angle_L6_Ch1 : DINT;                   (* Looper L6 Ch1 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L6_Ch2 : DINT;                   (* Looper L6 Ch2 Discrepancy Debounce Scan Ticks [ticks] *)
    nDiscrepancyTimer_Angle_L6_Ch3 : DINT;                   (* Looper L6 Ch3 Discrepancy Debounce Scan Ticks [ticks] *)

    (* Looper L1 Differential Pressure TMR *)
    rTMR_LooperPress_L1_Mid : REAL;                          (* Looper L1 Voted Cylinder Differential Pressure [bar] *)
    rTMR_LooperPress_L1_Prev : REAL;                         (* Looper L1 Previous Cylinder Delta-P For Slew Limiting [bar] *)
    bTMR_LooperPress_L1_Ch1_OK : BOOL := TRUE;               (* Looper L1 Press Ch1 Health Status [-] *)
    bTMR_LooperPress_L1_Ch2_OK : BOOL := TRUE;               (* Looper L1 Press Ch2 Health Status [-] *)
    bTMR_LooperPress_L1_Ch3_OK : BOOL := TRUE;               (* Looper L1 Press Ch3 Health Status [-] *)
    bTMR_LooperPress_L1_Degraded : BOOL;                     (* Looper L1 Cylinder Delta-P 1oo2 Degraded Mode [-] *)
    bTMR_LooperPress_L1_Fault : BOOL;                        (* Looper L1 Cylinder Delta-P Triad Total Fault [-] *)
    nDiscrepancyTimer_Press_L1_Ch1 : DINT;                   (* Looper L1 Press Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L1_Ch2 : DINT;                   (* Looper L1 Press Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L1_Ch3 : DINT;                   (* Looper L1 Press Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Looper L2 Differential Pressure TMR *)
    rTMR_LooperPress_L2_Mid : REAL;                          (* Looper L2 Voted Cylinder Differential Pressure [bar] *)
    rTMR_LooperPress_L2_Prev : REAL;                         (* Looper L2 Previous Cylinder Delta-P For Slew Limiting [bar] *)
    bTMR_LooperPress_L2_Ch1_OK : BOOL := TRUE;               (* Looper L2 Press Ch1 Health Status [-] *)
    bTMR_LooperPress_L2_Ch2_OK : BOOL := TRUE;               (* Looper L2 Press Ch2 Health Status [-] *)
    bTMR_LooperPress_L2_Ch3_OK : BOOL := TRUE;               (* Looper L2 Press Ch3 Health Status [-] *)
    bTMR_LooperPress_L2_Degraded : BOOL;                     (* Looper L2 Cylinder Delta-P 1oo2 Degraded Mode [-] *)
    bTMR_LooperPress_L2_Fault : BOOL;                        (* Looper L2 Cylinder Delta-P Triad Total Fault [-] *)
    nDiscrepancyTimer_Press_L2_Ch1 : DINT;                   (* Looper L2 Press Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L2_Ch2 : DINT;                   (* Looper L2 Press Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L2_Ch3 : DINT;                   (* Looper L2 Press Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Looper L3 Differential Pressure TMR *)
    rTMR_LooperPress_L3_Mid : REAL;                          (* Looper L3 Voted Cylinder Differential Pressure [bar] *)
    rTMR_LooperPress_L3_Prev : REAL;                         (* Looper L3 Previous Cylinder Delta-P For Slew Limiting [bar] *)
    bTMR_LooperPress_L3_Ch1_OK : BOOL := TRUE;               (* Looper L3 Press Ch1 Health Status [-] *)
    bTMR_LooperPress_L3_Ch2_OK : BOOL := TRUE;               (* Looper L3 Press Ch2 Health Status [-] *)
    bTMR_LooperPress_L3_Ch3_OK : BOOL := TRUE;               (* Looper L3 Press Ch3 Health Status [-] *)
    bTMR_LooperPress_L3_Degraded : BOOL;                     (* Looper L3 Cylinder Delta-P 1oo2 Degraded Mode [-] *)
    bTMR_LooperPress_L3_Fault : BOOL;                        (* Looper L3 Cylinder Delta-P Triad Total Fault [-] *)
    nDiscrepancyTimer_Press_L3_Ch1 : DINT;                   (* Looper L3 Press Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L3_Ch2 : DINT;                   (* Looper L3 Press Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L3_Ch3 : DINT;                   (* Looper L3 Press Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Looper L4 Differential Pressure TMR *)
    rTMR_LooperPress_L4_Mid : REAL;                          (* Looper L4 Voted Cylinder Differential Pressure [bar] *)
    rTMR_LooperPress_L4_Prev : REAL;                         (* Looper L4 Previous Cylinder Delta-P For Slew Limiting [bar] *)
    bTMR_LooperPress_L4_Ch1_OK : BOOL := TRUE;               (* Looper L4 Press Ch1 Health Status [-] *)
    bTMR_LooperPress_L4_Ch2_OK : BOOL := TRUE;               (* Looper L4 Press Ch2 Health Status [-] *)
    bTMR_LooperPress_L4_Ch3_OK : BOOL := TRUE;               (* Looper L4 Press Ch3 Health Status [-] *)
    bTMR_LooperPress_L4_Degraded : BOOL;                     (* Looper L4 Cylinder Delta-P 1oo2 Degraded Mode [-] *)
    bTMR_LooperPress_L4_Fault : BOOL;                        (* Looper L4 Cylinder Delta-P Triad Total Fault [-] *)
    nDiscrepancyTimer_Press_L4_Ch1 : DINT;                   (* Looper L4 Press Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L4_Ch2 : DINT;                   (* Looper L4 Press Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L4_Ch3 : DINT;                   (* Looper L4 Press Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Looper L5 Differential Pressure TMR *)
    rTMR_LooperPress_L5_Mid : REAL;                          (* Looper L5 Voted Cylinder Differential Pressure [bar] *)
    rTMR_LooperPress_L5_Prev : REAL;                         (* Looper L5 Previous Cylinder Delta-P For Slew Limiting [bar] *)
    bTMR_LooperPress_L5_Ch1_OK : BOOL := TRUE;               (* Looper L5 Press Ch1 Health Status [-] *)
    bTMR_LooperPress_L5_Ch2_OK : BOOL := TRUE;               (* Looper L5 Press Ch2 Health Status [-] *)
    bTMR_LooperPress_L5_Ch3_OK : BOOL := TRUE;               (* Looper L5 Press Ch3 Health Status [-] *)
    bTMR_LooperPress_L5_Degraded : BOOL;                     (* Looper L5 Cylinder Delta-P 1oo2 Degraded Mode [-] *)
    bTMR_LooperPress_L5_Fault : BOOL;                        (* Looper L5 Cylinder Delta-P Triad Total Fault [-] *)
    nDiscrepancyTimer_Press_L5_Ch1 : DINT;                   (* Looper L5 Press Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L5_Ch2 : DINT;                   (* Looper L5 Press Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L5_Ch3 : DINT;                   (* Looper L5 Press Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Looper L6 Differential Pressure TMR *)
    rTMR_LooperPress_L6_Mid : REAL;                          (* Looper L6 Voted Cylinder Differential Pressure [bar] *)
    rTMR_LooperPress_L6_Prev : REAL;                         (* Looper L6 Previous Cylinder Delta-P For Slew Limiting [bar] *)
    bTMR_LooperPress_L6_Ch1_OK : BOOL := TRUE;               (* Looper L6 Press Ch1 Health Status [-] *)
    bTMR_LooperPress_L6_Ch2_OK : BOOL := TRUE;               (* Looper L6 Press Ch2 Health Status [-] *)
    bTMR_LooperPress_L6_Ch3_OK : BOOL := TRUE;               (* Looper L6 Press Ch3 Health Status [-] *)
    bTMR_LooperPress_L6_Degraded : BOOL;                     (* Looper L6 Cylinder Delta-P 1oo2 Degraded Mode [-] *)
    bTMR_LooperPress_L6_Fault : BOOL;                        (* Looper L6 Cylinder Delta-P Triad Total Fault [-] *)
    nDiscrepancyTimer_Press_L6_Ch1 : DINT;                   (* Looper L6 Press Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L6_Ch2 : DINT;                   (* Looper L6 Press Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Press_L6_Ch3 : DINT;                   (* Looper L6 Press Ch3 Discrepancy Debounce Ticks [ticks] *)

    (* Stand F1 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F1_Mid : REAL;                          (* Stand F1 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F1_Prev : REAL;                         (* Stand F1 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F1_Ch1_OK : BOOL := TRUE;               (* Stand F1 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F1_Ch2_OK : BOOL := TRUE;               (* Stand F1 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F1_Ch3_OK : BOOL := TRUE;               (* Stand F1 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F1_Degraded : BOOL;                     (* Stand F1 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F1_Fault : BOOL;                        (* Stand F1 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F1_Ch1 : DINT;                  (* Stand F1 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F1_Ch2 : DINT;                  (* Stand F1 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F1_Ch3 : DINT;                  (* Stand F1 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Stand F2 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F2_Mid : REAL;                          (* Stand F2 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F2_Prev : REAL;                         (* Stand F2 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F2_Ch1_OK : BOOL := TRUE;               (* Stand F2 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F2_Ch2_OK : BOOL := TRUE;               (* Stand F2 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F2_Ch3_OK : BOOL := TRUE;               (* Stand F2 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F2_Degraded : BOOL;                     (* Stand F2 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F2_Fault : BOOL;                        (* Stand F2 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F2_Ch1 : DINT;                  (* Stand F2 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F2_Ch2 : DINT;                  (* Stand F2 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F2_Ch3 : DINT;                  (* Stand F2 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Stand F3 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F3_Mid : REAL;                          (* Stand F3 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F3_Prev : REAL;                         (* Stand F3 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F3_Ch1_OK : BOOL := TRUE;               (* Stand F3 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F3_Ch2_OK : BOOL := TRUE;               (* Stand F3 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F3_Ch3_OK : BOOL := TRUE;               (* Stand F3 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F3_Degraded : BOOL;                     (* Stand F3 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F3_Fault : BOOL;                        (* Stand F3 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F3_Ch1 : DINT;                  (* Stand F3 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F3_Ch2 : DINT;                  (* Stand F3 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F3_Ch3 : DINT;                  (* Stand F3 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Stand F4 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F4_Mid : REAL;                          (* Stand F4 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F4_Prev : REAL;                         (* Stand F4 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F4_Ch1_OK : BOOL := TRUE;               (* Stand F4 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F4_Ch2_OK : BOOL := TRUE;               (* Stand F4 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F4_Ch3_OK : BOOL := TRUE;               (* Stand F4 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F4_Degraded : BOOL;                     (* Stand F4 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F4_Fault : BOOL;                        (* Stand F4 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F4_Ch1 : DINT;                  (* Stand F4 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F4_Ch2 : DINT;                  (* Stand F4 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F4_Ch3 : DINT;                  (* Stand F4 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Stand F5 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F5_Mid : REAL;                          (* Stand F5 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F5_Prev : REAL;                         (* Stand F5 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F5_Ch1_OK : BOOL := TRUE;               (* Stand F5 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F5_Ch2_OK : BOOL := TRUE;               (* Stand F5 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F5_Ch3_OK : BOOL := TRUE;               (* Stand F5 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F5_Degraded : BOOL;                     (* Stand F5 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F5_Fault : BOOL;                        (* Stand F5 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F5_Ch1 : DINT;                  (* Stand F5 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F5_Ch2 : DINT;                  (* Stand F5 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F5_Ch3 : DINT;                  (* Stand F5 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Stand F6 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F6_Mid : REAL;                          (* Stand F6 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F6_Prev : REAL;                         (* Stand F6 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F6_Ch1_OK : BOOL := TRUE;               (* Stand F6 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F6_Ch2_OK : BOOL := TRUE;               (* Stand F6 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F6_Ch3_OK : BOOL := TRUE;               (* Stand F6 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F6_Degraded : BOOL;                     (* Stand F6 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F6_Fault : BOOL;                        (* Stand F6 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F6_Ch1 : DINT;                  (* Stand F6 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F6_Ch2 : DINT;                  (* Stand F6 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F6_Ch3 : DINT;                  (* Stand F6 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Stand F7 Main Drive Motor Torque TMR *)
    rTMR_StandTorque_F7_Mid : REAL;                          (* Stand F7 Voted Main Motor Torque [kN.m] *)
    rTMR_StandTorque_F7_Prev : REAL;                         (* Stand F7 Previous Voted Torque For Slew Limiting [kN.m] *)
    bTMR_StandTorque_F7_Ch1_OK : BOOL := TRUE;               (* Stand F7 Torque Ch1 Health Status [-] *)
    bTMR_StandTorque_F7_Ch2_OK : BOOL := TRUE;               (* Stand F7 Torque Ch2 Health Status [-] *)
    bTMR_StandTorque_F7_Ch3_OK : BOOL := TRUE;               (* Stand F7 Torque Ch3 Health Status [-] *)
    bTMR_StandTorque_F7_Degraded : BOOL;                     (* Stand F7 Torque 1oo2 Degraded Mode [-] *)
    bTMR_StandTorque_F7_Fault : BOOL;                        (* Stand F7 Torque Triad Total Discrepancy Fault [-] *)
    nDiscrepancyTimer_Torque_F7_Ch1 : DINT;                  (* Stand F7 Torque Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F7_Ch2 : DINT;                  (* Stand F7 Torque Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Torque_F7_Ch3 : DINT;                  (* Stand F7 Torque Ch3 Discrepancy Debounce Ticks [ticks] *)

    (* Inter-Stand Zone Z1 Strip Optical Pyrometer TMR *)
    rTMR_StripTemp_Z1_Mid : REAL;                            (* Zone Z1 Voted Strip Temperature [deg C] *)
    rTMR_StripTemp_Z1_Prev : REAL;                           (* Zone Z1 Previous Temperature For Slew Limiting [deg C] *)
    bTMR_StripTemp_Z1_Ch1_OK : BOOL := TRUE;                 (* Zone Z1 Pyrometer Ch1 Health Status [-] *)
    bTMR_StripTemp_Z1_Ch2_OK : BOOL := TRUE;                 (* Zone Z1 Pyrometer Ch2 Health Status [-] *)
    bTMR_StripTemp_Z1_Ch3_OK : BOOL := TRUE;                 (* Zone Z1 Pyrometer Ch3 Health Status [-] *)
    bTMR_StripTemp_Z1_Degraded : BOOL;                       (* Zone Z1 Pyrometer 1oo2 Degraded Mode [-] *)
    bTMR_StripTemp_Z1_Fault : BOOL;                          (* Zone Z1 Pyrometer Triad Total Fault [-] *)
    nDiscrepancyTimer_Temp_Z1_Ch1 : DINT;                    (* Zone Z1 Pyrometer Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z1_Ch2 : DINT;                    (* Zone Z1 Pyrometer Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z1_Ch3 : DINT;                    (* Zone Z1 Pyrometer Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Inter-Stand Zone Z2 Strip Optical Pyrometer TMR *)
    rTMR_StripTemp_Z2_Mid : REAL;                            (* Zone Z2 Voted Strip Temperature [deg C] *)
    rTMR_StripTemp_Z2_Prev : REAL;                           (* Zone Z2 Previous Temperature For Slew Limiting [deg C] *)
    bTMR_StripTemp_Z2_Ch1_OK : BOOL := TRUE;                 (* Zone Z2 Pyrometer Ch1 Health Status [-] *)
    bTMR_StripTemp_Z2_Ch2_OK : BOOL := TRUE;                 (* Zone Z2 Pyrometer Ch2 Health Status [-] *)
    bTMR_StripTemp_Z2_Ch3_OK : BOOL := TRUE;                 (* Zone Z2 Pyrometer Ch3 Health Status [-] *)
    bTMR_StripTemp_Z2_Degraded : BOOL;                       (* Zone Z2 Pyrometer 1oo2 Degraded Mode [-] *)
    bTMR_StripTemp_Z2_Fault : BOOL;                          (* Zone Z2 Pyrometer Triad Total Fault [-] *)
    nDiscrepancyTimer_Temp_Z2_Ch1 : DINT;                    (* Zone Z2 Pyrometer Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z2_Ch2 : DINT;                    (* Zone Z2 Pyrometer Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z2_Ch3 : DINT;                    (* Zone Z2 Pyrometer Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Inter-Stand Zone Z3 Strip Optical Pyrometer TMR *)
    rTMR_StripTemp_Z3_Mid : REAL;                            (* Zone Z3 Voted Strip Temperature [deg C] *)
    rTMR_StripTemp_Z3_Prev : REAL;                           (* Zone Z3 Previous Temperature For Slew Limiting [deg C] *)
    bTMR_StripTemp_Z3_Ch1_OK : BOOL := TRUE;                 (* Zone Z3 Pyrometer Ch1 Health Status [-] *)
    bTMR_StripTemp_Z3_Ch2_OK : BOOL := TRUE;                 (* Zone Z3 Pyrometer Ch2 Health Status [-] *)
    bTMR_StripTemp_Z3_Ch3_OK : BOOL := TRUE;                 (* Zone Z3 Pyrometer Ch3 Health Status [-] *)
    bTMR_StripTemp_Z3_Degraded : BOOL;                       (* Zone Z3 Pyrometer 1oo2 Degraded Mode [-] *)
    bTMR_StripTemp_Z3_Fault : BOOL;                          (* Zone Z3 Pyrometer Triad Total Fault [-] *)
    nDiscrepancyTimer_Temp_Z3_Ch1 : DINT;                    (* Zone Z3 Pyrometer Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z3_Ch2 : DINT;                    (* Zone Z3 Pyrometer Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z3_Ch3 : DINT;                    (* Zone Z3 Pyrometer Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Inter-Stand Zone Z4 Strip Optical Pyrometer TMR *)
    rTMR_StripTemp_Z4_Mid : REAL;                            (* Zone Z4 Voted Strip Temperature [deg C] *)
    rTMR_StripTemp_Z4_Prev : REAL;                           (* Zone Z4 Previous Temperature For Slew Limiting [deg C] *)
    bTMR_StripTemp_Z4_Ch1_OK : BOOL := TRUE;                 (* Zone Z4 Pyrometer Ch1 Health Status [-] *)
    bTMR_StripTemp_Z4_Ch2_OK : BOOL := TRUE;                 (* Zone Z4 Pyrometer Ch2 Health Status [-] *)
    bTMR_StripTemp_Z4_Ch3_OK : BOOL := TRUE;                 (* Zone Z4 Pyrometer Ch3 Health Status [-] *)
    bTMR_StripTemp_Z4_Degraded : BOOL;                       (* Zone Z4 Pyrometer 1oo2 Degraded Mode [-] *)
    bTMR_StripTemp_Z4_Fault : BOOL;                          (* Zone Z4 Pyrometer Triad Total Fault [-] *)
    nDiscrepancyTimer_Temp_Z4_Ch1 : DINT;                    (* Zone Z4 Pyrometer Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z4_Ch2 : DINT;                    (* Zone Z4 Pyrometer Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z4_Ch3 : DINT;                    (* Zone Z4 Pyrometer Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Inter-Stand Zone Z5 Strip Optical Pyrometer TMR *)
    rTMR_StripTemp_Z5_Mid : REAL;                            (* Zone Z5 Voted Strip Temperature [deg C] *)
    rTMR_StripTemp_Z5_Prev : REAL;                           (* Zone Z5 Previous Temperature For Slew Limiting [deg C] *)
    bTMR_StripTemp_Z5_Ch1_OK : BOOL := TRUE;                 (* Zone Z5 Pyrometer Ch1 Health Status [-] *)
    bTMR_StripTemp_Z5_Ch2_OK : BOOL := TRUE;                 (* Zone Z5 Pyrometer Ch2 Health Status [-] *)
    bTMR_StripTemp_Z5_Ch3_OK : BOOL := TRUE;                 (* Zone Z5 Pyrometer Ch3 Health Status [-] *)
    bTMR_StripTemp_Z5_Degraded : BOOL;                       (* Zone Z5 Pyrometer 1oo2 Degraded Mode [-] *)
    bTMR_StripTemp_Z5_Fault : BOOL;                          (* Zone Z5 Pyrometer Triad Total Fault [-] *)
    nDiscrepancyTimer_Temp_Z5_Ch1 : DINT;                    (* Zone Z5 Pyrometer Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z5_Ch2 : DINT;                    (* Zone Z5 Pyrometer Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z5_Ch3 : DINT;                    (* Zone Z5 Pyrometer Ch3 Discrepancy Debounce Ticks [ticks] *)
    (* Inter-Stand Zone Z6 Strip Optical Pyrometer TMR *)
    rTMR_StripTemp_Z6_Mid : REAL;                            (* Zone Z6 Voted Strip Temperature [deg C] *)
    rTMR_StripTemp_Z6_Prev : REAL;                           (* Zone Z6 Previous Temperature For Slew Limiting [deg C] *)
    bTMR_StripTemp_Z6_Ch1_OK : BOOL := TRUE;                 (* Zone Z6 Pyrometer Ch1 Health Status [-] *)
    bTMR_StripTemp_Z6_Ch2_OK : BOOL := TRUE;                 (* Zone Z6 Pyrometer Ch2 Health Status [-] *)
    bTMR_StripTemp_Z6_Ch3_OK : BOOL := TRUE;                 (* Zone Z6 Pyrometer Ch3 Health Status [-] *)
    bTMR_StripTemp_Z6_Degraded : BOOL;                       (* Zone Z6 Pyrometer 1oo2 Degraded Mode [-] *)
    bTMR_StripTemp_Z6_Fault : BOOL;                          (* Zone Z6 Pyrometer Triad Total Fault [-] *)
    nDiscrepancyTimer_Temp_Z6_Ch1 : DINT;                    (* Zone Z6 Pyrometer Ch1 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z6_Ch2 : DINT;                    (* Zone Z6 Pyrometer Ch2 Discrepancy Debounce Ticks [ticks] *)
    nDiscrepancyTimer_Temp_Z6_Ch3 : DINT;                    (* Zone Z6 Pyrometer Ch3 Discrepancy Debounce Ticks [ticks] *)

    (* Stand F1 Roll Force Load Cell TMR *)
    rTMR_RollForce_F1_Mid : REAL;                            (* Stand F1 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F1_Prev : REAL;                           (* Stand F1 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F1_Ch1_OK : BOOL := TRUE;                 (* Stand F1 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F1_Ch2_OK : BOOL := TRUE;                 (* Stand F1 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F1_Ch3_OK : BOOL := TRUE;                 (* Stand F1 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F1_Degraded : BOOL;                       (* Stand F1 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F1_Fault : BOOL;                          (* Stand F1 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F1_Ch1 : DINT;                   (* Stand F1 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F1_Ch2 : DINT;                   (* Stand F1 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F1_Ch3 : DINT;                   (* Stand F1 Load Cell Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F2 Roll Force Load Cell TMR *)
    rTMR_RollForce_F2_Mid : REAL;                            (* Stand F2 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F2_Prev : REAL;                           (* Stand F2 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F2_Ch1_OK : BOOL := TRUE;                 (* Stand F2 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F2_Ch2_OK : BOOL := TRUE;                 (* Stand F2 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F2_Ch3_OK : BOOL := TRUE;                 (* Stand F2 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F2_Degraded : BOOL;                       (* Stand F2 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F2_Fault : BOOL;                          (* Stand F2 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F2_Ch1 : DINT;                   (* Stand F2 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F2_Ch2 : DINT;                   (* Stand F2 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F2_Ch3 : DINT;                   (* Stand F2 Load Cell Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F3 Roll Force Load Cell TMR *)
    rTMR_RollForce_F3_Mid : REAL;                            (* Stand F3 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F3_Prev : REAL;                           (* Stand F3 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F3_Ch1_OK : BOOL := TRUE;                 (* Stand F3 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F3_Ch2_OK : BOOL := TRUE;                 (* Stand F3 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F3_Ch3_OK : BOOL := TRUE;                 (* Stand F3 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F3_Degraded : BOOL;                       (* Stand F3 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F3_Fault : BOOL;                          (* Stand F3 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F3_Ch1 : DINT;                   (* Stand F3 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F3_Ch2 : DINT;                   (* Stand F3 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F3_Ch3 : DINT;                   (* Stand F3 Load Cell Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F4 Roll Force Load Cell TMR *)
    rTMR_RollForce_F4_Mid : REAL;                            (* Stand F4 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F4_Prev : REAL;                           (* Stand F4 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F4_Ch1_OK : BOOL := TRUE;                 (* Stand F4 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F4_Ch2_OK : BOOL := TRUE;                 (* Stand F4 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F4_Ch3_OK : BOOL := TRUE;                 (* Stand F4 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F4_Degraded : BOOL;                       (* Stand F4 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F4_Fault : BOOL;                          (* Stand F4 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F4_Ch1 : DINT;                   (* Stand F4 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F4_Ch2 : DINT;                   (* Stand F4 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F4_Ch3 : DINT;                   (* Stand F4 Load Cell Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F5 Roll Force Load Cell TMR *)
    rTMR_RollForce_F5_Mid : REAL;                            (* Stand F5 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F5_Prev : REAL;                           (* Stand F5 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F5_Ch1_OK : BOOL := TRUE;                 (* Stand F5 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F5_Ch2_OK : BOOL := TRUE;                 (* Stand F5 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F5_Ch3_OK : BOOL := TRUE;                 (* Stand F5 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F5_Degraded : BOOL;                       (* Stand F5 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F5_Fault : BOOL;                          (* Stand F5 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F5_Ch1 : DINT;                   (* Stand F5 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F5_Ch2 : DINT;                   (* Stand F5 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F5_Ch3 : DINT;                   (* Stand F5 Load Cell Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F6 Roll Force Load Cell TMR *)
    rTMR_RollForce_F6_Mid : REAL;                            (* Stand F6 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F6_Prev : REAL;                           (* Stand F6 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F6_Ch1_OK : BOOL := TRUE;                 (* Stand F6 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F6_Ch2_OK : BOOL := TRUE;                 (* Stand F6 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F6_Ch3_OK : BOOL := TRUE;                 (* Stand F6 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F6_Degraded : BOOL;                       (* Stand F6 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F6_Fault : BOOL;                          (* Stand F6 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F6_Ch1 : DINT;                   (* Stand F6 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F6_Ch2 : DINT;                   (* Stand F6 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F6_Ch3 : DINT;                   (* Stand F6 Load Cell Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F7 Roll Force Load Cell TMR *)
    rTMR_RollForce_F7_Mid : REAL;                            (* Stand F7 Voted Roll Separating Force [kN] *)
    rTMR_RollForce_F7_Prev : REAL;                           (* Stand F7 Previous Roll Force For Slew Limiting [kN] *)
    bTMR_RollForce_F7_Ch1_OK : BOOL := TRUE;                 (* Stand F7 Load Cell Ch1 Health Status [-] *)
    bTMR_RollForce_F7_Ch2_OK : BOOL := TRUE;                 (* Stand F7 Load Cell Ch2 Health Status [-] *)
    bTMR_RollForce_F7_Ch3_OK : BOOL := TRUE;                 (* Stand F7 Load Cell Ch3 Health Status [-] *)
    bTMR_RollForce_F7_Degraded : BOOL;                       (* Stand F7 Load Cell 1oo2 Degraded Mode [-] *)
    bTMR_RollForce_F7_Fault : BOOL;                          (* Stand F7 Load Cell Triad Total Fault [-] *)
    nDiscrepancyTimer_Force_F7_Ch1 : DINT;                   (* Stand F7 Load Cell Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F7_Ch2 : DINT;                   (* Stand F7 Load Cell Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_Force_F7_Ch3 : DINT;                   (* Stand F7 Load Cell Ch3 Discrepancy Ticks [ticks] *)

    (* Stand F1 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F1_Mid : REAL;                            (* Stand F1 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F1_Prev : REAL;                           (* Stand F1 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F1_Ch1_OK : BOOL := TRUE;                 (* Stand F1 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F1_Ch2_OK : BOOL := TRUE;                 (* Stand F1 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F1_Ch3_OK : BOOL := TRUE;                 (* Stand F1 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F1_Degraded : BOOL;                       (* Stand F1 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F1_Fault : BOOL;                          (* Stand F1 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F1_Ch1 : DINT;                     (* Stand F1 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F1_Ch2 : DINT;                     (* Stand F1 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F1_Ch3 : DINT;                     (* Stand F1 WRB Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F2 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F2_Mid : REAL;                            (* Stand F2 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F2_Prev : REAL;                           (* Stand F2 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F2_Ch1_OK : BOOL := TRUE;                 (* Stand F2 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F2_Ch2_OK : BOOL := TRUE;                 (* Stand F2 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F2_Ch3_OK : BOOL := TRUE;                 (* Stand F2 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F2_Degraded : BOOL;                       (* Stand F2 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F2_Fault : BOOL;                          (* Stand F2 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F2_Ch1 : DINT;                     (* Stand F2 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F2_Ch2 : DINT;                     (* Stand F2 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F2_Ch3 : DINT;                     (* Stand F2 WRB Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F3 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F3_Mid : REAL;                            (* Stand F3 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F3_Prev : REAL;                           (* Stand F3 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F3_Ch1_OK : BOOL := TRUE;                 (* Stand F3 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F3_Ch2_OK : BOOL := TRUE;                 (* Stand F3 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F3_Ch3_OK : BOOL := TRUE;                 (* Stand F3 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F3_Degraded : BOOL;                       (* Stand F3 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F3_Fault : BOOL;                          (* Stand F3 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F3_Ch1 : DINT;                     (* Stand F3 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F3_Ch2 : DINT;                     (* Stand F3 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F3_Ch3 : DINT;                     (* Stand F3 WRB Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F4 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F4_Mid : REAL;                            (* Stand F4 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F4_Prev : REAL;                           (* Stand F4 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F4_Ch1_OK : BOOL := TRUE;                 (* Stand F4 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F4_Ch2_OK : BOOL := TRUE;                 (* Stand F4 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F4_Ch3_OK : BOOL := TRUE;                 (* Stand F4 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F4_Degraded : BOOL;                       (* Stand F4 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F4_Fault : BOOL;                          (* Stand F4 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F4_Ch1 : DINT;                     (* Stand F4 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F4_Ch2 : DINT;                     (* Stand F4 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F4_Ch3 : DINT;                     (* Stand F4 WRB Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F5 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F5_Mid : REAL;                            (* Stand F5 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F5_Prev : REAL;                           (* Stand F5 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F5_Ch1_OK : BOOL := TRUE;                 (* Stand F5 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F5_Ch2_OK : BOOL := TRUE;                 (* Stand F5 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F5_Ch3_OK : BOOL := TRUE;                 (* Stand F5 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F5_Degraded : BOOL;                       (* Stand F5 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F5_Fault : BOOL;                          (* Stand F5 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F5_Ch1 : DINT;                     (* Stand F5 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F5_Ch2 : DINT;                     (* Stand F5 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F5_Ch3 : DINT;                     (* Stand F5 WRB Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F6 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F6_Mid : REAL;                            (* Stand F6 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F6_Prev : REAL;                           (* Stand F6 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F6_Ch1_OK : BOOL := TRUE;                 (* Stand F6 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F6_Ch2_OK : BOOL := TRUE;                 (* Stand F6 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F6_Ch3_OK : BOOL := TRUE;                 (* Stand F6 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F6_Degraded : BOOL;                       (* Stand F6 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F6_Fault : BOOL;                          (* Stand F6 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F6_Ch1 : DINT;                     (* Stand F6 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F6_Ch2 : DINT;                     (* Stand F6 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F6_Ch3 : DINT;                     (* Stand F6 WRB Ch3 Discrepancy Ticks [ticks] *)
    (* Stand F7 Work Roll Bending Pressure TMR *)
    rTMR_WRB_Press_F7_Mid : REAL;                            (* Stand F7 Voted Work Roll Bending Pressure [bar] *)
    rTMR_WRB_Press_F7_Prev : REAL;                           (* Stand F7 Previous WRB Pressure For Slew Limiting [bar] *)
    bTMR_WRB_Press_F7_Ch1_OK : BOOL := TRUE;                 (* Stand F7 WRB Pressure Ch1 Health Status [-] *)
    bTMR_WRB_Press_F7_Ch2_OK : BOOL := TRUE;                 (* Stand F7 WRB Pressure Ch2 Health Status [-] *)
    bTMR_WRB_Press_F7_Ch3_OK : BOOL := TRUE;                 (* Stand F7 WRB Pressure Ch3 Health Status [-] *)
    bTMR_WRB_Press_F7_Degraded : BOOL;                       (* Stand F7 WRB Pressure 1oo2 Degraded Mode [-] *)
    bTMR_WRB_Press_F7_Fault : BOOL;                          (* Stand F7 WRB Pressure Triad Total Fault [-] *)
    nDiscrepancyTimer_WRB_F7_Ch1 : DINT;                     (* Stand F7 WRB Ch1 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F7_Ch2 : DINT;                     (* Stand F7 WRB Ch2 Discrepancy Ticks [ticks] *)
    nDiscrepancyTimer_WRB_F7_Ch3 : DINT;                     (* Stand F7 WRB Ch3 Discrepancy Ticks [ticks] *)

    (* ================================================================= *)
    (* 3. DISCRETE 8x8 STATE-SPACE SYSTEM MATRICES & OBSERVER ARRAYS     *)
    (* ================================================================= *)
    (* Looper L1 8x8 State-Space Dynamics Arrays *)
    aState_A_L1 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L1 Discrete State Transition Matrix A [8x8] [-] *)
    aState_B_L1 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L1 Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C_L1 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L1 Discrete Output Matrix C [8x8] [-] *)
    aState_D_L1 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L1 Direct Feedthrough Matrix D [8x4] [-] *)
    x_State_L1 : ARRAY[1..8] OF REAL;                       (* Looper L1 State Vector x[k]: [theta, omega, sigma, v_in, v_out, def, Cth, T] [-] *)
    x_StateNext_L1 : ARRAY[1..8] OF REAL;                   (* Looper L1 State Vector x[k+1] [-] *)
    y_Output_L1 : ARRAY[1..8] OF REAL;                      (* Looper L1 Observed Measurement Vector y[k] [-] *)
    u_Input_L1 : ARRAY[1..4] OF REAL;                       (* Looper L1 Control Input Vector: [i_Moog, dv_trim, dGap, dWRB] [-] *)
    u_Input_Prev_L1 : ARRAY[1..4] OF REAL;                  (* Looper L1 Previous Control Input Vector u[k-1] [-] *)
    (* Looper L2 8x8 State-Space Dynamics Arrays *)
    aState_A_L2 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L2 Discrete State Transition Matrix A [8x8] [-] *)
    aState_B_L2 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L2 Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C_L2 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L2 Discrete Output Matrix C [8x8] [-] *)
    aState_D_L2 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L2 Direct Feedthrough Matrix D [8x4] [-] *)
    x_State_L2 : ARRAY[1..8] OF REAL;                       (* Looper L2 State Vector x[k]: [theta, omega, sigma, v_in, v_out, def, Cth, T] [-] *)
    x_StateNext_L2 : ARRAY[1..8] OF REAL;                   (* Looper L2 State Vector x[k+1] [-] *)
    y_Output_L2 : ARRAY[1..8] OF REAL;                      (* Looper L2 Observed Measurement Vector y[k] [-] *)
    u_Input_L2 : ARRAY[1..4] OF REAL;                       (* Looper L2 Control Input Vector: [i_Moog, dv_trim, dGap, dWRB] [-] *)
    u_Input_Prev_L2 : ARRAY[1..4] OF REAL;                  (* Looper L2 Previous Control Input Vector u[k-1] [-] *)
    (* Looper L3 8x8 State-Space Dynamics Arrays *)
    aState_A_L3 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L3 Discrete State Transition Matrix A [8x8] [-] *)
    aState_B_L3 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L3 Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C_L3 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L3 Discrete Output Matrix C [8x8] [-] *)
    aState_D_L3 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L3 Direct Feedthrough Matrix D [8x4] [-] *)
    x_State_L3 : ARRAY[1..8] OF REAL;                       (* Looper L3 State Vector x[k]: [theta, omega, sigma, v_in, v_out, def, Cth, T] [-] *)
    x_StateNext_L3 : ARRAY[1..8] OF REAL;                   (* Looper L3 State Vector x[k+1] [-] *)
    y_Output_L3 : ARRAY[1..8] OF REAL;                      (* Looper L3 Observed Measurement Vector y[k] [-] *)
    u_Input_L3 : ARRAY[1..4] OF REAL;                       (* Looper L3 Control Input Vector: [i_Moog, dv_trim, dGap, dWRB] [-] *)
    u_Input_Prev_L3 : ARRAY[1..4] OF REAL;                  (* Looper L3 Previous Control Input Vector u[k-1] [-] *)
    (* Looper L4 8x8 State-Space Dynamics Arrays *)
    aState_A_L4 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L4 Discrete State Transition Matrix A [8x8] [-] *)
    aState_B_L4 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L4 Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C_L4 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L4 Discrete Output Matrix C [8x8] [-] *)
    aState_D_L4 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L4 Direct Feedthrough Matrix D [8x4] [-] *)
    x_State_L4 : ARRAY[1..8] OF REAL;                       (* Looper L4 State Vector x[k]: [theta, omega, sigma, v_in, v_out, def, Cth, T] [-] *)
    x_StateNext_L4 : ARRAY[1..8] OF REAL;                   (* Looper L4 State Vector x[k+1] [-] *)
    y_Output_L4 : ARRAY[1..8] OF REAL;                      (* Looper L4 Observed Measurement Vector y[k] [-] *)
    u_Input_L4 : ARRAY[1..4] OF REAL;                       (* Looper L4 Control Input Vector: [i_Moog, dv_trim, dGap, dWRB] [-] *)
    u_Input_Prev_L4 : ARRAY[1..4] OF REAL;                  (* Looper L4 Previous Control Input Vector u[k-1] [-] *)
    (* Looper L5 8x8 State-Space Dynamics Arrays *)
    aState_A_L5 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L5 Discrete State Transition Matrix A [8x8] [-] *)
    aState_B_L5 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L5 Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C_L5 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L5 Discrete Output Matrix C [8x8] [-] *)
    aState_D_L5 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L5 Direct Feedthrough Matrix D [8x4] [-] *)
    x_State_L5 : ARRAY[1..8] OF REAL;                       (* Looper L5 State Vector x[k]: [theta, omega, sigma, v_in, v_out, def, Cth, T] [-] *)
    x_StateNext_L5 : ARRAY[1..8] OF REAL;                   (* Looper L5 State Vector x[k+1] [-] *)
    y_Output_L5 : ARRAY[1..8] OF REAL;                      (* Looper L5 Observed Measurement Vector y[k] [-] *)
    u_Input_L5 : ARRAY[1..4] OF REAL;                       (* Looper L5 Control Input Vector: [i_Moog, dv_trim, dGap, dWRB] [-] *)
    u_Input_Prev_L5 : ARRAY[1..4] OF REAL;                  (* Looper L5 Previous Control Input Vector u[k-1] [-] *)
    (* Looper L6 8x8 State-Space Dynamics Arrays *)
    aState_A_L6 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L6 Discrete State Transition Matrix A [8x8] [-] *)
    aState_B_L6 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L6 Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C_L6 : ARRAY[1..8, 1..8] OF REAL;                (* Looper L6 Discrete Output Matrix C [8x8] [-] *)
    aState_D_L6 : ARRAY[1..8, 1..4] OF REAL;                (* Looper L6 Direct Feedthrough Matrix D [8x4] [-] *)
    x_State_L6 : ARRAY[1..8] OF REAL;                       (* Looper L6 State Vector x[k]: [theta, omega, sigma, v_in, v_out, def, Cth, T] [-] *)
    x_StateNext_L6 : ARRAY[1..8] OF REAL;                   (* Looper L6 State Vector x[k+1] [-] *)
    y_Output_L6 : ARRAY[1..8] OF REAL;                      (* Looper L6 Observed Measurement Vector y[k] [-] *)
    u_Input_L6 : ARRAY[1..4] OF REAL;                       (* Looper L6 Control Input Vector: [i_Moog, dv_trim, dGap, dWRB] [-] *)
    u_Input_Prev_L6 : ARRAY[1..4] OF REAL;                  (* Looper L6 Previous Control Input Vector u[k-1] [-] *)

    (* ================================================================= *)
    (* 4. MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 ARRAYS & WEIGHTS    *)
    (* ================================================================= *)
    rMPC_StepSize : REAL := 0.0125;                             (* Projected Gradient Descent Learning Rate Step Size [-] *)
    (* Looper L1 MPC Trajectory & Multiplier Arrays *)
    x_Ref_L1 : ARRAY[1..8] OF REAL;                         (* Looper L1 Dynamic Target Reference Trajectory [-] *)
    x_Pred_L1 : ARRAY[0..8, 1..8] OF REAL;                  (* Looper L1 Forward State Predictions across N=8 [-] *)
    u_Pred_L1 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L1 Control Candidate Trajectory across N=8 [-] *)
    lambda_Costate_L1 : ARRAY[0..8, 1..8] OF REAL;           (* Looper L1 Backward Adjoint Costate Multipliers [-] *)
    grad_U_L1 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L1 Projected Cost Functional Gradients [-] *)
    aQ_Diag_L1 : ARRAY[1..8] OF REAL;                       (* Looper L1 State Error Quadratic Penalty Diagonal Q [-] *)
    aR_Diag_L1 : ARRAY[1..4] OF REAL;                       (* Looper L1 Control Effort Quadratic Penalty Diagonal R [-] *)
    aP_Diag_L1 : ARRAY[1..8] OF REAL;                       (* Looper L1 Terminal State Quadratic Penalty Diagonal P [-] *)
    aR_Rate_L1 : ARRAY[1..4] OF REAL;                       (* Looper L1 Actuator Slew Rate Quadratic Penalty R_rate [-] *)
    (* Looper L2 MPC Trajectory & Multiplier Arrays *)
    x_Ref_L2 : ARRAY[1..8] OF REAL;                         (* Looper L2 Dynamic Target Reference Trajectory [-] *)
    x_Pred_L2 : ARRAY[0..8, 1..8] OF REAL;                  (* Looper L2 Forward State Predictions across N=8 [-] *)
    u_Pred_L2 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L2 Control Candidate Trajectory across N=8 [-] *)
    lambda_Costate_L2 : ARRAY[0..8, 1..8] OF REAL;           (* Looper L2 Backward Adjoint Costate Multipliers [-] *)
    grad_U_L2 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L2 Projected Cost Functional Gradients [-] *)
    aQ_Diag_L2 : ARRAY[1..8] OF REAL;                       (* Looper L2 State Error Quadratic Penalty Diagonal Q [-] *)
    aR_Diag_L2 : ARRAY[1..4] OF REAL;                       (* Looper L2 Control Effort Quadratic Penalty Diagonal R [-] *)
    aP_Diag_L2 : ARRAY[1..8] OF REAL;                       (* Looper L2 Terminal State Quadratic Penalty Diagonal P [-] *)
    aR_Rate_L2 : ARRAY[1..4] OF REAL;                       (* Looper L2 Actuator Slew Rate Quadratic Penalty R_rate [-] *)
    (* Looper L3 MPC Trajectory & Multiplier Arrays *)
    x_Ref_L3 : ARRAY[1..8] OF REAL;                         (* Looper L3 Dynamic Target Reference Trajectory [-] *)
    x_Pred_L3 : ARRAY[0..8, 1..8] OF REAL;                  (* Looper L3 Forward State Predictions across N=8 [-] *)
    u_Pred_L3 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L3 Control Candidate Trajectory across N=8 [-] *)
    lambda_Costate_L3 : ARRAY[0..8, 1..8] OF REAL;           (* Looper L3 Backward Adjoint Costate Multipliers [-] *)
    grad_U_L3 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L3 Projected Cost Functional Gradients [-] *)
    aQ_Diag_L3 : ARRAY[1..8] OF REAL;                       (* Looper L3 State Error Quadratic Penalty Diagonal Q [-] *)
    aR_Diag_L3 : ARRAY[1..4] OF REAL;                       (* Looper L3 Control Effort Quadratic Penalty Diagonal R [-] *)
    aP_Diag_L3 : ARRAY[1..8] OF REAL;                       (* Looper L3 Terminal State Quadratic Penalty Diagonal P [-] *)
    aR_Rate_L3 : ARRAY[1..4] OF REAL;                       (* Looper L3 Actuator Slew Rate Quadratic Penalty R_rate [-] *)
    (* Looper L4 MPC Trajectory & Multiplier Arrays *)
    x_Ref_L4 : ARRAY[1..8] OF REAL;                         (* Looper L4 Dynamic Target Reference Trajectory [-] *)
    x_Pred_L4 : ARRAY[0..8, 1..8] OF REAL;                  (* Looper L4 Forward State Predictions across N=8 [-] *)
    u_Pred_L4 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L4 Control Candidate Trajectory across N=8 [-] *)
    lambda_Costate_L4 : ARRAY[0..8, 1..8] OF REAL;           (* Looper L4 Backward Adjoint Costate Multipliers [-] *)
    grad_U_L4 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L4 Projected Cost Functional Gradients [-] *)
    aQ_Diag_L4 : ARRAY[1..8] OF REAL;                       (* Looper L4 State Error Quadratic Penalty Diagonal Q [-] *)
    aR_Diag_L4 : ARRAY[1..4] OF REAL;                       (* Looper L4 Control Effort Quadratic Penalty Diagonal R [-] *)
    aP_Diag_L4 : ARRAY[1..8] OF REAL;                       (* Looper L4 Terminal State Quadratic Penalty Diagonal P [-] *)
    aR_Rate_L4 : ARRAY[1..4] OF REAL;                       (* Looper L4 Actuator Slew Rate Quadratic Penalty R_rate [-] *)
    (* Looper L5 MPC Trajectory & Multiplier Arrays *)
    x_Ref_L5 : ARRAY[1..8] OF REAL;                         (* Looper L5 Dynamic Target Reference Trajectory [-] *)
    x_Pred_L5 : ARRAY[0..8, 1..8] OF REAL;                  (* Looper L5 Forward State Predictions across N=8 [-] *)
    u_Pred_L5 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L5 Control Candidate Trajectory across N=8 [-] *)
    lambda_Costate_L5 : ARRAY[0..8, 1..8] OF REAL;           (* Looper L5 Backward Adjoint Costate Multipliers [-] *)
    grad_U_L5 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L5 Projected Cost Functional Gradients [-] *)
    aQ_Diag_L5 : ARRAY[1..8] OF REAL;                       (* Looper L5 State Error Quadratic Penalty Diagonal Q [-] *)
    aR_Diag_L5 : ARRAY[1..4] OF REAL;                       (* Looper L5 Control Effort Quadratic Penalty Diagonal R [-] *)
    aP_Diag_L5 : ARRAY[1..8] OF REAL;                       (* Looper L5 Terminal State Quadratic Penalty Diagonal P [-] *)
    aR_Rate_L5 : ARRAY[1..4] OF REAL;                       (* Looper L5 Actuator Slew Rate Quadratic Penalty R_rate [-] *)
    (* Looper L6 MPC Trajectory & Multiplier Arrays *)
    x_Ref_L6 : ARRAY[1..8] OF REAL;                         (* Looper L6 Dynamic Target Reference Trajectory [-] *)
    x_Pred_L6 : ARRAY[0..8, 1..8] OF REAL;                  (* Looper L6 Forward State Predictions across N=8 [-] *)
    u_Pred_L6 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L6 Control Candidate Trajectory across N=8 [-] *)
    lambda_Costate_L6 : ARRAY[0..8, 1..8] OF REAL;           (* Looper L6 Backward Adjoint Costate Multipliers [-] *)
    grad_U_L6 : ARRAY[0..8, 1..4] OF REAL;                  (* Looper L6 Projected Cost Functional Gradients [-] *)
    aQ_Diag_L6 : ARRAY[1..8] OF REAL;                       (* Looper L6 State Error Quadratic Penalty Diagonal Q [-] *)
    aR_Diag_L6 : ARRAY[1..4] OF REAL;                       (* Looper L6 Control Effort Quadratic Penalty Diagonal R [-] *)
    aP_Diag_L6 : ARRAY[1..8] OF REAL;                       (* Looper L6 Terminal State Quadratic Penalty Diagonal P [-] *)
    aR_Rate_L6 : ARRAY[1..4] OF REAL;                       (* Looper L6 Actuator Slew Rate Quadratic Penalty R_rate [-] *)

    (* ================================================================= *)
    (* 5. ROLLING MILL FIRST-PRINCIPLES CYBER-PHYSICAL VARIABLES         *)
    (* ================================================================= *)
    (* Stand F1 Rolling Model Internal Variables *)
    rFlattenedRadius_F1 : REAL;                             (* Stand F1 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F1 : REAL;                              (* Stand F1 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F1 : REAL;                               (* Stand F1 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F1 : REAL;                                (* Stand F1 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F1 : REAL;                                (* Stand F1 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F1 : REAL;                            (* Stand F1 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F1 : REAL;                                 (* Stand F1 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F1 : REAL;                           (* Stand F1 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F1 : REAL;                               (* Stand F1 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F1 : REAL;                                    (* Stand F1 Volumetric Mass Flow Rate w*h*v [m3/s] *)
    (* Stand F2 Rolling Model Internal Variables *)
    rFlattenedRadius_F2 : REAL;                             (* Stand F2 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F2 : REAL;                              (* Stand F2 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F2 : REAL;                               (* Stand F2 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F2 : REAL;                                (* Stand F2 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F2 : REAL;                                (* Stand F2 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F2 : REAL;                            (* Stand F2 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F2 : REAL;                                 (* Stand F2 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F2 : REAL;                           (* Stand F2 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F2 : REAL;                               (* Stand F2 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F2 : REAL;                                    (* Stand F2 Volumetric Mass Flow Rate w*h*v [m3/s] *)
    (* Stand F3 Rolling Model Internal Variables *)
    rFlattenedRadius_F3 : REAL;                             (* Stand F3 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F3 : REAL;                              (* Stand F3 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F3 : REAL;                               (* Stand F3 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F3 : REAL;                                (* Stand F3 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F3 : REAL;                                (* Stand F3 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F3 : REAL;                            (* Stand F3 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F3 : REAL;                                 (* Stand F3 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F3 : REAL;                           (* Stand F3 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F3 : REAL;                               (* Stand F3 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F3 : REAL;                                    (* Stand F3 Volumetric Mass Flow Rate w*h*v [m3/s] *)
    (* Stand F4 Rolling Model Internal Variables *)
    rFlattenedRadius_F4 : REAL;                             (* Stand F4 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F4 : REAL;                              (* Stand F4 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F4 : REAL;                               (* Stand F4 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F4 : REAL;                                (* Stand F4 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F4 : REAL;                                (* Stand F4 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F4 : REAL;                            (* Stand F4 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F4 : REAL;                                 (* Stand F4 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F4 : REAL;                           (* Stand F4 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F4 : REAL;                               (* Stand F4 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F4 : REAL;                                    (* Stand F4 Volumetric Mass Flow Rate w*h*v [m3/s] *)
    (* Stand F5 Rolling Model Internal Variables *)
    rFlattenedRadius_F5 : REAL;                             (* Stand F5 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F5 : REAL;                              (* Stand F5 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F5 : REAL;                               (* Stand F5 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F5 : REAL;                                (* Stand F5 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F5 : REAL;                                (* Stand F5 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F5 : REAL;                            (* Stand F5 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F5 : REAL;                                 (* Stand F5 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F5 : REAL;                           (* Stand F5 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F5 : REAL;                               (* Stand F5 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F5 : REAL;                                    (* Stand F5 Volumetric Mass Flow Rate w*h*v [m3/s] *)
    (* Stand F6 Rolling Model Internal Variables *)
    rFlattenedRadius_F6 : REAL;                             (* Stand F6 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F6 : REAL;                              (* Stand F6 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F6 : REAL;                               (* Stand F6 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F6 : REAL;                                (* Stand F6 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F6 : REAL;                                (* Stand F6 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F6 : REAL;                            (* Stand F6 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F6 : REAL;                                 (* Stand F6 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F6 : REAL;                           (* Stand F6 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F6 : REAL;                               (* Stand F6 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F6 : REAL;                                    (* Stand F6 Volumetric Mass Flow Rate w*h*v [m3/s] *)
    (* Stand F7 Rolling Model Internal Variables *)
    rFlattenedRadius_F7 : REAL;                             (* Stand F7 Hitchcock Flattened Work Roll Radius R' [mm] *)
    rMeanFlowStress_F7 : REAL;                              (* Stand F7 Temperature/Strain-Dependent Mean Flow Stress k_fm [MPa] *)
    rSimsFactor_Qp_F7 : REAL;                               (* Stand F7 Sims Geometrical Roll Pressure Factor Q_p [-] *)
    rDraft_DeltaH_F7 : REAL;                                (* Stand F7 Absolute Gauge Draft Delta-h = h_in - h_out [mm] *)
    rNeutralAngle_F7 : REAL;                                (* Stand F7 Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
    rForwardSlip_Calc_F7 : REAL;                            (* Stand F7 Calculated Forward Slip Ratio f_calc [-] *)
    rMillStretch_F7 : REAL;                                 (* Stand F7 Mill Housing Elastic Stretch S_mill = P/M [mm] *)
    rThermalCrown_Calc_F7 : REAL;                           (* Stand F7 Work Roll Thermal Crown Expansion [um] *)
    rRollWearCrown_F7 : REAL;                               (* Stand F7 Work Roll Mechanical Abrasion Wear Crown [um] *)
    rMassFlow_F7 : REAL;                                    (* Stand F7 Volumetric Mass Flow Rate w*h*v [m3/s] *)

    (* Looper L1 Torque Balance & Geometry Internal Variables *)
    rLooperLiftHeight_L1 : REAL;                            (* Looper L1 Vertical Lift Height Above Passline [mm] *)
    rStripWrapAngle_Entry_L1 : REAL;                        (* Looper L1 Upstream Strip Wrap Angle alpha_1 [rad] *)
    rStripWrapAngle_Exit_L1 : REAL;                         (* Looper L1 Downstream Strip Wrap Angle alpha_2 [rad] *)
    rTorque_Cyl_L1 : REAL;                                  (* Looper L1 Hydraulic Cylinder Generated Torque [kN.m] *)
    rTorque_Tare_L1 : REAL;                                 (* Looper L1 Mechanical Arm & Roll Gravity Tare Torque [kN.m] *)
    rTorque_Strip_L1 : REAL;                                (* Looper L1 Strip Tension Vertical Reaction Torque [kN.m] *)
    rTorque_Bend_L1 : REAL;                                 (* Looper L1 Strip Plastic Bending Resistance Torque [kN.m] *)
    rTorque_Fric_L1 : REAL;                                 (* Looper L1 Pivot Bearing & Cylinder Friction Torque [kN.m] *)
    rObservedTension_Raw_L1 : REAL;                         (* Looper L1 Unfiltered Inverted Specific Tension [MPa] *)
    (* Looper L2 Torque Balance & Geometry Internal Variables *)
    rLooperLiftHeight_L2 : REAL;                            (* Looper L2 Vertical Lift Height Above Passline [mm] *)
    rStripWrapAngle_Entry_L2 : REAL;                        (* Looper L2 Upstream Strip Wrap Angle alpha_1 [rad] *)
    rStripWrapAngle_Exit_L2 : REAL;                         (* Looper L2 Downstream Strip Wrap Angle alpha_2 [rad] *)
    rTorque_Cyl_L2 : REAL;                                  (* Looper L2 Hydraulic Cylinder Generated Torque [kN.m] *)
    rTorque_Tare_L2 : REAL;                                 (* Looper L2 Mechanical Arm & Roll Gravity Tare Torque [kN.m] *)
    rTorque_Strip_L2 : REAL;                                (* Looper L2 Strip Tension Vertical Reaction Torque [kN.m] *)
    rTorque_Bend_L2 : REAL;                                 (* Looper L2 Strip Plastic Bending Resistance Torque [kN.m] *)
    rTorque_Fric_L2 : REAL;                                 (* Looper L2 Pivot Bearing & Cylinder Friction Torque [kN.m] *)
    rObservedTension_Raw_L2 : REAL;                         (* Looper L2 Unfiltered Inverted Specific Tension [MPa] *)
    (* Looper L3 Torque Balance & Geometry Internal Variables *)
    rLooperLiftHeight_L3 : REAL;                            (* Looper L3 Vertical Lift Height Above Passline [mm] *)
    rStripWrapAngle_Entry_L3 : REAL;                        (* Looper L3 Upstream Strip Wrap Angle alpha_1 [rad] *)
    rStripWrapAngle_Exit_L3 : REAL;                         (* Looper L3 Downstream Strip Wrap Angle alpha_2 [rad] *)
    rTorque_Cyl_L3 : REAL;                                  (* Looper L3 Hydraulic Cylinder Generated Torque [kN.m] *)
    rTorque_Tare_L3 : REAL;                                 (* Looper L3 Mechanical Arm & Roll Gravity Tare Torque [kN.m] *)
    rTorque_Strip_L3 : REAL;                                (* Looper L3 Strip Tension Vertical Reaction Torque [kN.m] *)
    rTorque_Bend_L3 : REAL;                                 (* Looper L3 Strip Plastic Bending Resistance Torque [kN.m] *)
    rTorque_Fric_L3 : REAL;                                 (* Looper L3 Pivot Bearing & Cylinder Friction Torque [kN.m] *)
    rObservedTension_Raw_L3 : REAL;                         (* Looper L3 Unfiltered Inverted Specific Tension [MPa] *)
    (* Looper L4 Torque Balance & Geometry Internal Variables *)
    rLooperLiftHeight_L4 : REAL;                            (* Looper L4 Vertical Lift Height Above Passline [mm] *)
    rStripWrapAngle_Entry_L4 : REAL;                        (* Looper L4 Upstream Strip Wrap Angle alpha_1 [rad] *)
    rStripWrapAngle_Exit_L4 : REAL;                         (* Looper L4 Downstream Strip Wrap Angle alpha_2 [rad] *)
    rTorque_Cyl_L4 : REAL;                                  (* Looper L4 Hydraulic Cylinder Generated Torque [kN.m] *)
    rTorque_Tare_L4 : REAL;                                 (* Looper L4 Mechanical Arm & Roll Gravity Tare Torque [kN.m] *)
    rTorque_Strip_L4 : REAL;                                (* Looper L4 Strip Tension Vertical Reaction Torque [kN.m] *)
    rTorque_Bend_L4 : REAL;                                 (* Looper L4 Strip Plastic Bending Resistance Torque [kN.m] *)
    rTorque_Fric_L4 : REAL;                                 (* Looper L4 Pivot Bearing & Cylinder Friction Torque [kN.m] *)
    rObservedTension_Raw_L4 : REAL;                         (* Looper L4 Unfiltered Inverted Specific Tension [MPa] *)
    (* Looper L5 Torque Balance & Geometry Internal Variables *)
    rLooperLiftHeight_L5 : REAL;                            (* Looper L5 Vertical Lift Height Above Passline [mm] *)
    rStripWrapAngle_Entry_L5 : REAL;                        (* Looper L5 Upstream Strip Wrap Angle alpha_1 [rad] *)
    rStripWrapAngle_Exit_L5 : REAL;                         (* Looper L5 Downstream Strip Wrap Angle alpha_2 [rad] *)
    rTorque_Cyl_L5 : REAL;                                  (* Looper L5 Hydraulic Cylinder Generated Torque [kN.m] *)
    rTorque_Tare_L5 : REAL;                                 (* Looper L5 Mechanical Arm & Roll Gravity Tare Torque [kN.m] *)
    rTorque_Strip_L5 : REAL;                                (* Looper L5 Strip Tension Vertical Reaction Torque [kN.m] *)
    rTorque_Bend_L5 : REAL;                                 (* Looper L5 Strip Plastic Bending Resistance Torque [kN.m] *)
    rTorque_Fric_L5 : REAL;                                 (* Looper L5 Pivot Bearing & Cylinder Friction Torque [kN.m] *)
    rObservedTension_Raw_L5 : REAL;                         (* Looper L5 Unfiltered Inverted Specific Tension [MPa] *)
    (* Looper L6 Torque Balance & Geometry Internal Variables *)
    rLooperLiftHeight_L6 : REAL;                            (* Looper L6 Vertical Lift Height Above Passline [mm] *)
    rStripWrapAngle_Entry_L6 : REAL;                        (* Looper L6 Upstream Strip Wrap Angle alpha_1 [rad] *)
    rStripWrapAngle_Exit_L6 : REAL;                         (* Looper L6 Downstream Strip Wrap Angle alpha_2 [rad] *)
    rTorque_Cyl_L6 : REAL;                                  (* Looper L6 Hydraulic Cylinder Generated Torque [kN.m] *)
    rTorque_Tare_L6 : REAL;                                 (* Looper L6 Mechanical Arm & Roll Gravity Tare Torque [kN.m] *)
    rTorque_Strip_L6 : REAL;                                (* Looper L6 Strip Tension Vertical Reaction Torque [kN.m] *)
    rTorque_Bend_L6 : REAL;                                 (* Looper L6 Strip Plastic Bending Resistance Torque [kN.m] *)
    rTorque_Fric_L6 : REAL;                                 (* Looper L6 Pivot Bearing & Cylinder Friction Torque [kN.m] *)
    rObservedTension_Raw_L6 : REAL;                         (* Looper L6 Unfiltered Inverted Specific Tension [MPa] *)

    (* ================================================================= *)
    (* 6. FINITE STATE MACHINE (PACKML & MILL ROLLING SUB-PHASES)        *)
    (* ================================================================= *)
    nPackML_State : INT := 0;                                   (* Master PackML State Register (0=Stopped..16=Aborted) [-] *)
    nRollingPhase : INT := 0;                                   (* Active Finishing Mill Rolling Sub-Phase (0..12) [-] *)
    nStateTimer_Ticks : DINT;                                   (* Current PackML State Dwell Duration [ticks] *)
    nPhaseTimer_Ticks : DINT;                                   (* Current Mill Rolling Phase Dwell Duration [ticks] *)
    bStateInitDone : BOOL;                                      (* PackML State First-Scan Initializer Flag [-] *)
    bPhaseInitDone : BOOL;                                      (* Rolling Phase First-Scan Initializer Flag [-] *)
    bStripPresent_F1 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F1 [-] *)
    bStripTailExit_F1 : BOOL;                               (* Strip Tail End Cleared Stand F1 Roll Bite [-] *)
    bStripPresent_F2 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F2 [-] *)
    bStripTailExit_F2 : BOOL;                               (* Strip Tail End Cleared Stand F2 Roll Bite [-] *)
    bStripPresent_F3 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F3 [-] *)
    bStripTailExit_F3 : BOOL;                               (* Strip Tail End Cleared Stand F3 Roll Bite [-] *)
    bStripPresent_F4 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F4 [-] *)
    bStripTailExit_F4 : BOOL;                               (* Strip Tail End Cleared Stand F4 Roll Bite [-] *)
    bStripPresent_F5 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F5 [-] *)
    bStripTailExit_F5 : BOOL;                               (* Strip Tail End Cleared Stand F5 Roll Bite [-] *)
    bStripPresent_F6 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F6 [-] *)
    bStripTailExit_F6 : BOOL;                               (* Strip Tail End Cleared Stand F6 Roll Bite [-] *)
    bStripPresent_F7 : BOOL;                                (* Hot Metal Detector (HMD) Strip Bite at Stand F7 [-] *)
    bStripTailExit_F7 : BOOL;                               (* Strip Tail End Cleared Stand F7 Roll Bite [-] *)

    (* ================================================================= *)
    (* 7. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM STATES & TIMERS         *)
    (* ================================================================= *)
    (* Looper L1 Specific Tension Alarms *)
    bAlarm_Tension_HH_L1 : BOOL;                             (* Specific Tension High-High Alarm (> 45 MPa) [-] *)
    bAlarm_Tension_H_L1 : BOOL;                              (* Specific Tension High Advisory (> 38 MPa) [-] *)
    bAlarm_Tension_L_L1 : BOOL;                              (* Specific Tension Low Advisory (< 10 MPa) [-] *)
    bAlarm_Tension_LL_L1 : BOOL;                             (* Specific Tension Low-Low Collapse (< 5 MPa) [-] *)
    nAlarmTimer_Tension_HH_L1 : DINT;                        (* Tension HH Debounce Ticks [ticks] *)
    nAlarmTimer_Tension_LL_L1 : DINT;                        (* Tension LL Debounce Ticks [ticks] *)
    bAlarmLatched_Tension_L1 : BOOL;                         (* Tension Critical Trip Latched State [-] *)
    bAlarmAck_Tension_L1 : BOOL;                             (* Tension Alarm Operator Acknowledged Flag [-] *)
    (* Looper L2 Specific Tension Alarms *)
    bAlarm_Tension_HH_L2 : BOOL;                             (* Specific Tension High-High Alarm (> 45 MPa) [-] *)
    bAlarm_Tension_H_L2 : BOOL;                              (* Specific Tension High Advisory (> 38 MPa) [-] *)
    bAlarm_Tension_L_L2 : BOOL;                              (* Specific Tension Low Advisory (< 10 MPa) [-] *)
    bAlarm_Tension_LL_L2 : BOOL;                             (* Specific Tension Low-Low Collapse (< 5 MPa) [-] *)
    nAlarmTimer_Tension_HH_L2 : DINT;                        (* Tension HH Debounce Ticks [ticks] *)
    nAlarmTimer_Tension_LL_L2 : DINT;                        (* Tension LL Debounce Ticks [ticks] *)
    bAlarmLatched_Tension_L2 : BOOL;                         (* Tension Critical Trip Latched State [-] *)
    bAlarmAck_Tension_L2 : BOOL;                             (* Tension Alarm Operator Acknowledged Flag [-] *)
    (* Looper L3 Specific Tension Alarms *)
    bAlarm_Tension_HH_L3 : BOOL;                             (* Specific Tension High-High Alarm (> 45 MPa) [-] *)
    bAlarm_Tension_H_L3 : BOOL;                              (* Specific Tension High Advisory (> 38 MPa) [-] *)
    bAlarm_Tension_L_L3 : BOOL;                              (* Specific Tension Low Advisory (< 10 MPa) [-] *)
    bAlarm_Tension_LL_L3 : BOOL;                             (* Specific Tension Low-Low Collapse (< 5 MPa) [-] *)
    nAlarmTimer_Tension_HH_L3 : DINT;                        (* Tension HH Debounce Ticks [ticks] *)
    nAlarmTimer_Tension_LL_L3 : DINT;                        (* Tension LL Debounce Ticks [ticks] *)
    bAlarmLatched_Tension_L3 : BOOL;                         (* Tension Critical Trip Latched State [-] *)
    bAlarmAck_Tension_L3 : BOOL;                             (* Tension Alarm Operator Acknowledged Flag [-] *)
    (* Looper L4 Specific Tension Alarms *)
    bAlarm_Tension_HH_L4 : BOOL;                             (* Specific Tension High-High Alarm (> 45 MPa) [-] *)
    bAlarm_Tension_H_L4 : BOOL;                              (* Specific Tension High Advisory (> 38 MPa) [-] *)
    bAlarm_Tension_L_L4 : BOOL;                              (* Specific Tension Low Advisory (< 10 MPa) [-] *)
    bAlarm_Tension_LL_L4 : BOOL;                             (* Specific Tension Low-Low Collapse (< 5 MPa) [-] *)
    nAlarmTimer_Tension_HH_L4 : DINT;                        (* Tension HH Debounce Ticks [ticks] *)
    nAlarmTimer_Tension_LL_L4 : DINT;                        (* Tension LL Debounce Ticks [ticks] *)
    bAlarmLatched_Tension_L4 : BOOL;                         (* Tension Critical Trip Latched State [-] *)
    bAlarmAck_Tension_L4 : BOOL;                             (* Tension Alarm Operator Acknowledged Flag [-] *)
    (* Looper L5 Specific Tension Alarms *)
    bAlarm_Tension_HH_L5 : BOOL;                             (* Specific Tension High-High Alarm (> 45 MPa) [-] *)
    bAlarm_Tension_H_L5 : BOOL;                              (* Specific Tension High Advisory (> 38 MPa) [-] *)
    bAlarm_Tension_L_L5 : BOOL;                              (* Specific Tension Low Advisory (< 10 MPa) [-] *)
    bAlarm_Tension_LL_L5 : BOOL;                             (* Specific Tension Low-Low Collapse (< 5 MPa) [-] *)
    nAlarmTimer_Tension_HH_L5 : DINT;                        (* Tension HH Debounce Ticks [ticks] *)
    nAlarmTimer_Tension_LL_L5 : DINT;                        (* Tension LL Debounce Ticks [ticks] *)
    bAlarmLatched_Tension_L5 : BOOL;                         (* Tension Critical Trip Latched State [-] *)
    bAlarmAck_Tension_L5 : BOOL;                             (* Tension Alarm Operator Acknowledged Flag [-] *)
    (* Looper L6 Specific Tension Alarms *)
    bAlarm_Tension_HH_L6 : BOOL;                             (* Specific Tension High-High Alarm (> 45 MPa) [-] *)
    bAlarm_Tension_H_L6 : BOOL;                              (* Specific Tension High Advisory (> 38 MPa) [-] *)
    bAlarm_Tension_L_L6 : BOOL;                              (* Specific Tension Low Advisory (< 10 MPa) [-] *)
    bAlarm_Tension_LL_L6 : BOOL;                             (* Specific Tension Low-Low Collapse (< 5 MPa) [-] *)
    nAlarmTimer_Tension_HH_L6 : DINT;                        (* Tension HH Debounce Ticks [ticks] *)
    nAlarmTimer_Tension_LL_L6 : DINT;                        (* Tension LL Debounce Ticks [ticks] *)
    bAlarmLatched_Tension_L6 : BOOL;                         (* Tension Critical Trip Latched State [-] *)
    bAlarmAck_Tension_L6 : BOOL;                             (* Tension Alarm Operator Acknowledged Flag [-] *)

    (* Stand F1 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F1 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F1 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F1 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F1 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F1 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F1 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F1 : BOOL;                           (* Stand F1 Overload Latched Trip [-] *)
    (* Stand F2 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F2 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F2 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F2 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F2 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F2 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F2 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F2 : BOOL;                           (* Stand F2 Overload Latched Trip [-] *)
    (* Stand F3 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F3 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F3 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F3 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F3 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F3 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F3 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F3 : BOOL;                           (* Stand F3 Overload Latched Trip [-] *)
    (* Stand F4 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F4 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F4 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F4 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F4 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F4 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F4 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F4 : BOOL;                           (* Stand F4 Overload Latched Trip [-] *)
    (* Stand F5 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F5 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F5 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F5 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F5 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F5 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F5 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F5 : BOOL;                           (* Stand F5 Overload Latched Trip [-] *)
    (* Stand F6 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F6 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F6 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F6 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F6 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F6 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F6 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F6 : BOOL;                           (* Stand F6 Overload Latched Trip [-] *)
    (* Stand F7 Roll Force & Motor Alarms *)
    bAlarm_RollForce_HH_F7 : BOOL;                           (* Roll Force High-High Critical Overload (> 35 MN) [-] *)
    bAlarm_RollForce_H_F7 : BOOL;                            (* Roll Force High Warning (> 30 MN) [-] *)
    bAlarm_MotorTorque_HH_F7 : BOOL;                         (* Motor Torque High-High Overload (> 125% Rated) [-] *)
    bAlarm_MotorTorque_H_F7 : BOOL;                          (* Motor Torque High Warning (> 110% Rated) [-] *)
    nAlarmTimer_RollForce_F7 : DINT;                         (* Roll Force Overload Debounce Ticks [ticks] *)
    nAlarmTimer_MotorTorque_F7 : DINT;                       (* Motor Torque Overload Debounce Ticks [ticks] *)
    bAlarmLatched_Stand_F7 : BOOL;                           (* Stand F7 Overload Latched Trip [-] *)

    (* Hydraulic Ring Main Alarms *)
    bAlarm_HydSupply_LL : BOOL;                                 (* 280-bar Servo Ring Main Supply Low-Low (< 220 bar) [-] *)
    bAlarm_HydSupply_L : BOOL;                                  (* 280-bar Servo Ring Main Supply Low Warning (< 250 bar) [-] *)
    bAlarm_HydReturn_H : BOOL;                                  (* Return Line Backpressure High (> 15 bar) [-] *)
    bAlarm_HydOilTemp_H : BOOL;                                 (* Hydraulic Fluid Over-Temperature (> 55 °C) [-] *)
    nAlarmTimer_HydSupply_LL : DINT;                            (* Hydraulic Supply Pressure Debounce Ticks [ticks] *)
    bAlarmLatched_Hydraulic : BOOL;                             (* Hydraulic Ring Main Critical Latched Trip [-] *)

    (* Cobble & Width Necking Alarms *)
    bAlarm_CobbleNecking_Z1 : BOOL;                          (* Zone Z1 Strip Width Necking Cobble Trip (> 25 mm) [-] *)
    bAlarm_LooperAngleRunaway_L1 : BOOL;                     (* Looper L1 Angle Runaway / Strip Separation Trip [-] *)
    nAlarmTimer_Cobble_Z1 : DINT;                            (* Cobble Detection Debounce Ticks [ticks] *)
    bAlarm_CobbleNecking_Z2 : BOOL;                          (* Zone Z2 Strip Width Necking Cobble Trip (> 25 mm) [-] *)
    bAlarm_LooperAngleRunaway_L2 : BOOL;                     (* Looper L2 Angle Runaway / Strip Separation Trip [-] *)
    nAlarmTimer_Cobble_Z2 : DINT;                            (* Cobble Detection Debounce Ticks [ticks] *)
    bAlarm_CobbleNecking_Z3 : BOOL;                          (* Zone Z3 Strip Width Necking Cobble Trip (> 25 mm) [-] *)
    bAlarm_LooperAngleRunaway_L3 : BOOL;                     (* Looper L3 Angle Runaway / Strip Separation Trip [-] *)
    nAlarmTimer_Cobble_Z3 : DINT;                            (* Cobble Detection Debounce Ticks [ticks] *)
    bAlarm_CobbleNecking_Z4 : BOOL;                          (* Zone Z4 Strip Width Necking Cobble Trip (> 25 mm) [-] *)
    bAlarm_LooperAngleRunaway_L4 : BOOL;                     (* Looper L4 Angle Runaway / Strip Separation Trip [-] *)
    nAlarmTimer_Cobble_Z4 : DINT;                            (* Cobble Detection Debounce Ticks [ticks] *)
    bAlarm_CobbleNecking_Z5 : BOOL;                          (* Zone Z5 Strip Width Necking Cobble Trip (> 25 mm) [-] *)
    bAlarm_LooperAngleRunaway_L5 : BOOL;                     (* Looper L5 Angle Runaway / Strip Separation Trip [-] *)
    nAlarmTimer_Cobble_Z5 : DINT;                            (* Cobble Detection Debounce Ticks [ticks] *)
    bAlarm_CobbleNecking_Z6 : BOOL;                          (* Zone Z6 Strip Width Necking Cobble Trip (> 25 mm) [-] *)
    bAlarm_LooperAngleRunaway_L6 : BOOL;                     (* Looper L6 Angle Runaway / Strip Separation Trip [-] *)
    nAlarmTimer_Cobble_Z6 : DINT;                            (* Cobble Detection Debounce Ticks [ticks] *)

    (* ================================================================= *)
    (* 8. ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM INTERNAL REGISTERS   *)
    (* ================================================================= *)
    bSafetyCircuit_Healthy : BOOL;                              (* All Redundant Safety Channels De-Energized Healthy [-] *)
    bDiscrepancy_EStop : BOOL;                                  (* E-Stop Dual-Channel Discrepancy Fault [-] *)
    bDiscrepancy_GateEnclosure : BOOL;                          (* Safety Gate Dual-Channel Discrepancy Fault [-] *)
    bDiscrepancy_CropShear : BOOL;                              (* Crop Shear Guard Dual-Channel Discrepancy Fault [-] *)
    bDiscrepancy_CobbleDetector : BOOL;                         (* Cobble Detector Dual-Channel Discrepancy Fault [-] *)
    bDiscrepancy_DriveSTO : BOOL;                               (* Drive STO Contactor Dual-Channel Discrepancy Fault [-] *)
    nDiscrepancyTimer_EStop : DINT;                             (* E-Stop Discrepancy Timer [ticks] *)
    nDiscrepancyTimer_Gate : DINT;                              (* Safety Gate Discrepancy Timer [ticks] *)
    nDiscrepancyTimer_CropShear : DINT;                         (* Crop Shear Discrepancy Timer [ticks] *)
    nDiscrepancyTimer_Cobble : DINT;                            (* Cobble Detector Discrepancy Timer [ticks] *)
    nDiscrepancyTimer_STO : DINT;                               (* Drive STO Discrepancy Timer [ticks] *)
    bSafetyLatched_Trip : BOOL;                                 (* ISO 13849-1 Master Safety Trip Latched [-] *)
    bPulseTest_Running : BOOL;                                  (* Dynamic Microsecond Pulse Test Active [-] *)
    nPulseTest_Counter : DINT;                                  (* Dynamic Pulse Test Scan Tick Counter [ticks] *)

    (* ================================================================= *)
    (* 9. STATISTICAL PROCESS CONTROL (SPC) 50-COIL CIRCULAR BUFFERS     *)
    (* ================================================================= *)
    anGaugeBuffer : ARRAY[1..50] OF REAL;                       (* 50-Coil Exit Thickness Deviation History [mm] *)
    anTensionDevBuffer : ARRAY[1..50] OF REAL;                  (* 50-Coil Inter-Stand Specific Tension Deviation [MPa] *)
    nSPC_BufferIndex : INT := 1;                                (* Circular Buffer Insertion Index (1..50) [-] *)
    nSPC_TotalSamples : DINT := 0;                              (* Total Processed Coil Data Samples [-] *)
    rWelford_Mean : REAL := 0.0;                                (* Welford Running Mean Accumulator [mm] *)
    rWelford_M2 : REAL := 0.0;                                  (* Welford Running Sum of Squared Differences [mm2] *)
    rGaugeUSL : REAL := 0.050;                                  (* Upper Specification Limit For Strip Gauge (+50 um) [mm] *)
    rGaugeLSL : REAL := -0.050;                                 (* Lower Specification Limit For Strip Gauge (-50 um) [mm] *)

    (* ================================================================= *)
    (* 10. MILL OPERATIONAL AVAILABILITY & OEE ACCUMULATORS              *)
    (* ================================================================= *)
    nTotalRunTicks : DINT := 0;                                 (* Total Rolling In-Production Duration [ticks] *)
    nTotalDowntimeTicks : DINT := 0;                            (* Total Unscheduled Mill Delay & Stoppage Duration [ticks] *)
    rTotalRolledTonnage : REAL := 0.0;                          (* Cumulative Hot Rolled Strip Coils Mass [metric tons] *)
    rPrimeRolledTonnage : REAL := 0.0;                          (* Cumulative In-Tolerance Prime Quality Strip Mass [tons] *)
    rNominalMillThroughput_tph : REAL := 850.0;                 (* Rated Finishing Mill Rolling Production Rate [tons/h] *)
    nLoopIndex_i : INT;                                         (* General Purpose Iteration Loop Variable i [-] *)
    nLoopIndex_j : INT;                                         (* General Purpose Iteration Loop Variable j [-] *)
    rTempCalc_Var1 : REAL;                                      (* Intermediate Mathematical Scratchpad Variable 1 [-] *)
    rTempCalc_Var2 : REAL;                                      (* Intermediate Mathematical Scratchpad Variable 2 [-] *)
    rTempCalc_Var3 : REAL;                                      (* Intermediate Mathematical Scratchpad Variable 3 [-] *)
    rTempCalc_Var4 : REAL;                                      (* Intermediate Mathematical Scratchpad Variable 4 [-] *)
END_VAR


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* Architectural Standard: IEC 61508 SIL 3 / ISO 13849-1 Cat 4 Fault-Tolerant Redundancy               *)
(* 39 Sensor Triads: 6 Looper Angles, 6 Looper Pressures, 7 Drive Torques, 6 Pyrometers, 7 Roll Forces, 7 WRB Pressures *)
(* ==================================================================================================== *)

(* ==================================================================================================== *)
(* SECTION 1.1: LOOPER ANGULAR POSITION RESOLVER/ENCODER TRIADS (L1 THROUGH L6)                        *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L1 Angular Position [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperAngle_L1_Ch1 - rLooperAngle_L1_Ch2) > 1.2 THEN nDiscrepancyTimer_Angle_L1_Ch1 := nDiscrepancyTimer_Angle_L1_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Angle_L1_Ch1 > 0 THEN nDiscrepancyTimer_Angle_L1_Ch1 := nDiscrepancyTimer_Angle_L1_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L1_Ch2 - rLooperAngle_L1_Ch3) > 1.2 THEN nDiscrepancyTimer_Angle_L1_Ch2 := nDiscrepancyTimer_Angle_L1_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Angle_L1_Ch2 > 0 THEN nDiscrepancyTimer_Angle_L1_Ch2 := nDiscrepancyTimer_Angle_L1_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L1_Ch3 - rLooperAngle_L1_Ch1) > 1.2 THEN nDiscrepancyTimer_Angle_L1_Ch3 := nDiscrepancyTimer_Angle_L1_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Angle_L1_Ch3 > 0 THEN nDiscrepancyTimer_Angle_L1_Ch3 := nDiscrepancyTimer_Angle_L1_Ch3 - 1; END_IF; END_IF;
bTMR_LooperAngle_L1_Ch1_OK := NOT (nDiscrepancyTimer_Angle_L1_Ch1 > 40 AND nDiscrepancyTimer_Angle_L1_Ch3 > 40);
bTMR_LooperAngle_L1_Ch2_OK := NOT (nDiscrepancyTimer_Angle_L1_Ch1 > 40 AND nDiscrepancyTimer_Angle_L1_Ch2 > 40);
bTMR_LooperAngle_L1_Ch3_OK := NOT (nDiscrepancyTimer_Angle_L1_Ch2 > 40 AND nDiscrepancyTimer_Angle_L1_Ch3 > 40);
IF bTMR_LooperAngle_L1_Ch1_OK AND bTMR_LooperAngle_L1_Ch2_OK AND bTMR_LooperAngle_L1_Ch3_OK THEN
    bTMR_LooperAngle_L1_Degraded := FALSE; bTMR_LooperAngle_L1_Fault := FALSE;
    IF (rLooperAngle_L1_Ch1 >= rLooperAngle_L1_Ch2 AND rLooperAngle_L1_Ch1 <= rLooperAngle_L1_Ch3) OR (rLooperAngle_L1_Ch1 >= rLooperAngle_L1_Ch3 AND rLooperAngle_L1_Ch1 <= rLooperAngle_L1_Ch2) THEN
        rTMR_LooperAngle_L1_Mid := rLooperAngle_L1_Ch1;
    ELSIF (rLooperAngle_L1_Ch2 >= rLooperAngle_L1_Ch1 AND rLooperAngle_L1_Ch2 <= rLooperAngle_L1_Ch3) OR (rLooperAngle_L1_Ch2 >= rLooperAngle_L1_Ch3 AND rLooperAngle_L1_Ch2 <= rLooperAngle_L1_Ch1) THEN
        rTMR_LooperAngle_L1_Mid := rLooperAngle_L1_Ch2;
    ELSE
        rTMR_LooperAngle_L1_Mid := rLooperAngle_L1_Ch3;
    END_IF;
ELSIF bTMR_LooperAngle_L1_Ch1_OK AND bTMR_LooperAngle_L1_Ch2_OK THEN
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := FALSE; rTMR_LooperAngle_L1_Mid := 0.5 * (rLooperAngle_L1_Ch1 + rLooperAngle_L1_Ch2);
ELSIF bTMR_LooperAngle_L1_Ch2_OK AND bTMR_LooperAngle_L1_Ch3_OK THEN
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := FALSE; rTMR_LooperAngle_L1_Mid := 0.5 * (rLooperAngle_L1_Ch2 + rLooperAngle_L1_Ch3);
ELSIF bTMR_LooperAngle_L1_Ch1_OK AND bTMR_LooperAngle_L1_Ch3_OK THEN
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := FALSE; rTMR_LooperAngle_L1_Mid := 0.5 * (rLooperAngle_L1_Ch1 + rLooperAngle_L1_Ch3);
ELSIF bTMR_LooperAngle_L1_Ch1_OK THEN
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := FALSE; rTMR_LooperAngle_L1_Mid := rLooperAngle_L1_Ch1;
ELSIF bTMR_LooperAngle_L1_Ch2_OK THEN
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := FALSE; rTMR_LooperAngle_L1_Mid := rLooperAngle_L1_Ch2;
ELSIF bTMR_LooperAngle_L1_Ch3_OK THEN
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := FALSE; rTMR_LooperAngle_L1_Mid := rLooperAngle_L1_Ch3;
ELSE
    bTMR_LooperAngle_L1_Degraded := TRUE; bTMR_LooperAngle_L1_Fault := TRUE; rTMR_LooperAngle_L1_Mid := rTMR_LooperAngle_L1_Prev;
END_IF;
IF (rTMR_LooperAngle_L1_Mid - rTMR_LooperAngle_L1_Prev) > 2.5 THEN rTMR_LooperAngle_L1_Mid := rTMR_LooperAngle_L1_Prev + 2.5;
ELSIF (rTMR_LooperAngle_L1_Mid - rTMR_LooperAngle_L1_Prev) < -2.5 THEN rTMR_LooperAngle_L1_Mid := rTMR_LooperAngle_L1_Prev - 2.5; END_IF;
rTMR_LooperAngle_L1_Prev := rTMR_LooperAngle_L1_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L2 Angular Position [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperAngle_L2_Ch1 - rLooperAngle_L2_Ch2) > 1.2 THEN nDiscrepancyTimer_Angle_L2_Ch1 := nDiscrepancyTimer_Angle_L2_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Angle_L2_Ch1 > 0 THEN nDiscrepancyTimer_Angle_L2_Ch1 := nDiscrepancyTimer_Angle_L2_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L2_Ch2 - rLooperAngle_L2_Ch3) > 1.2 THEN nDiscrepancyTimer_Angle_L2_Ch2 := nDiscrepancyTimer_Angle_L2_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Angle_L2_Ch2 > 0 THEN nDiscrepancyTimer_Angle_L2_Ch2 := nDiscrepancyTimer_Angle_L2_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L2_Ch3 - rLooperAngle_L2_Ch1) > 1.2 THEN nDiscrepancyTimer_Angle_L2_Ch3 := nDiscrepancyTimer_Angle_L2_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Angle_L2_Ch3 > 0 THEN nDiscrepancyTimer_Angle_L2_Ch3 := nDiscrepancyTimer_Angle_L2_Ch3 - 1; END_IF; END_IF;
bTMR_LooperAngle_L2_Ch1_OK := NOT (nDiscrepancyTimer_Angle_L2_Ch1 > 40 AND nDiscrepancyTimer_Angle_L2_Ch3 > 40);
bTMR_LooperAngle_L2_Ch2_OK := NOT (nDiscrepancyTimer_Angle_L2_Ch1 > 40 AND nDiscrepancyTimer_Angle_L2_Ch2 > 40);
bTMR_LooperAngle_L2_Ch3_OK := NOT (nDiscrepancyTimer_Angle_L2_Ch2 > 40 AND nDiscrepancyTimer_Angle_L2_Ch3 > 40);
IF bTMR_LooperAngle_L2_Ch1_OK AND bTMR_LooperAngle_L2_Ch2_OK AND bTMR_LooperAngle_L2_Ch3_OK THEN
    bTMR_LooperAngle_L2_Degraded := FALSE; bTMR_LooperAngle_L2_Fault := FALSE;
    IF (rLooperAngle_L2_Ch1 >= rLooperAngle_L2_Ch2 AND rLooperAngle_L2_Ch1 <= rLooperAngle_L2_Ch3) OR (rLooperAngle_L2_Ch1 >= rLooperAngle_L2_Ch3 AND rLooperAngle_L2_Ch1 <= rLooperAngle_L2_Ch2) THEN
        rTMR_LooperAngle_L2_Mid := rLooperAngle_L2_Ch1;
    ELSIF (rLooperAngle_L2_Ch2 >= rLooperAngle_L2_Ch1 AND rLooperAngle_L2_Ch2 <= rLooperAngle_L2_Ch3) OR (rLooperAngle_L2_Ch2 >= rLooperAngle_L2_Ch3 AND rLooperAngle_L2_Ch2 <= rLooperAngle_L2_Ch1) THEN
        rTMR_LooperAngle_L2_Mid := rLooperAngle_L2_Ch2;
    ELSE
        rTMR_LooperAngle_L2_Mid := rLooperAngle_L2_Ch3;
    END_IF;
ELSIF bTMR_LooperAngle_L2_Ch1_OK AND bTMR_LooperAngle_L2_Ch2_OK THEN
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := FALSE; rTMR_LooperAngle_L2_Mid := 0.5 * (rLooperAngle_L2_Ch1 + rLooperAngle_L2_Ch2);
ELSIF bTMR_LooperAngle_L2_Ch2_OK AND bTMR_LooperAngle_L2_Ch3_OK THEN
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := FALSE; rTMR_LooperAngle_L2_Mid := 0.5 * (rLooperAngle_L2_Ch2 + rLooperAngle_L2_Ch3);
ELSIF bTMR_LooperAngle_L2_Ch1_OK AND bTMR_LooperAngle_L2_Ch3_OK THEN
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := FALSE; rTMR_LooperAngle_L2_Mid := 0.5 * (rLooperAngle_L2_Ch1 + rLooperAngle_L2_Ch3);
ELSIF bTMR_LooperAngle_L2_Ch1_OK THEN
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := FALSE; rTMR_LooperAngle_L2_Mid := rLooperAngle_L2_Ch1;
ELSIF bTMR_LooperAngle_L2_Ch2_OK THEN
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := FALSE; rTMR_LooperAngle_L2_Mid := rLooperAngle_L2_Ch2;
ELSIF bTMR_LooperAngle_L2_Ch3_OK THEN
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := FALSE; rTMR_LooperAngle_L2_Mid := rLooperAngle_L2_Ch3;
ELSE
    bTMR_LooperAngle_L2_Degraded := TRUE; bTMR_LooperAngle_L2_Fault := TRUE; rTMR_LooperAngle_L2_Mid := rTMR_LooperAngle_L2_Prev;
END_IF;
IF (rTMR_LooperAngle_L2_Mid - rTMR_LooperAngle_L2_Prev) > 2.5 THEN rTMR_LooperAngle_L2_Mid := rTMR_LooperAngle_L2_Prev + 2.5;
ELSIF (rTMR_LooperAngle_L2_Mid - rTMR_LooperAngle_L2_Prev) < -2.5 THEN rTMR_LooperAngle_L2_Mid := rTMR_LooperAngle_L2_Prev - 2.5; END_IF;
rTMR_LooperAngle_L2_Prev := rTMR_LooperAngle_L2_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L3 Angular Position [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperAngle_L3_Ch1 - rLooperAngle_L3_Ch2) > 1.2 THEN nDiscrepancyTimer_Angle_L3_Ch1 := nDiscrepancyTimer_Angle_L3_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Angle_L3_Ch1 > 0 THEN nDiscrepancyTimer_Angle_L3_Ch1 := nDiscrepancyTimer_Angle_L3_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L3_Ch2 - rLooperAngle_L3_Ch3) > 1.2 THEN nDiscrepancyTimer_Angle_L3_Ch2 := nDiscrepancyTimer_Angle_L3_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Angle_L3_Ch2 > 0 THEN nDiscrepancyTimer_Angle_L3_Ch2 := nDiscrepancyTimer_Angle_L3_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L3_Ch3 - rLooperAngle_L3_Ch1) > 1.2 THEN nDiscrepancyTimer_Angle_L3_Ch3 := nDiscrepancyTimer_Angle_L3_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Angle_L3_Ch3 > 0 THEN nDiscrepancyTimer_Angle_L3_Ch3 := nDiscrepancyTimer_Angle_L3_Ch3 - 1; END_IF; END_IF;
bTMR_LooperAngle_L3_Ch1_OK := NOT (nDiscrepancyTimer_Angle_L3_Ch1 > 40 AND nDiscrepancyTimer_Angle_L3_Ch3 > 40);
bTMR_LooperAngle_L3_Ch2_OK := NOT (nDiscrepancyTimer_Angle_L3_Ch1 > 40 AND nDiscrepancyTimer_Angle_L3_Ch2 > 40);
bTMR_LooperAngle_L3_Ch3_OK := NOT (nDiscrepancyTimer_Angle_L3_Ch2 > 40 AND nDiscrepancyTimer_Angle_L3_Ch3 > 40);
IF bTMR_LooperAngle_L3_Ch1_OK AND bTMR_LooperAngle_L3_Ch2_OK AND bTMR_LooperAngle_L3_Ch3_OK THEN
    bTMR_LooperAngle_L3_Degraded := FALSE; bTMR_LooperAngle_L3_Fault := FALSE;
    IF (rLooperAngle_L3_Ch1 >= rLooperAngle_L3_Ch2 AND rLooperAngle_L3_Ch1 <= rLooperAngle_L3_Ch3) OR (rLooperAngle_L3_Ch1 >= rLooperAngle_L3_Ch3 AND rLooperAngle_L3_Ch1 <= rLooperAngle_L3_Ch2) THEN
        rTMR_LooperAngle_L3_Mid := rLooperAngle_L3_Ch1;
    ELSIF (rLooperAngle_L3_Ch2 >= rLooperAngle_L3_Ch1 AND rLooperAngle_L3_Ch2 <= rLooperAngle_L3_Ch3) OR (rLooperAngle_L3_Ch2 >= rLooperAngle_L3_Ch3 AND rLooperAngle_L3_Ch2 <= rLooperAngle_L3_Ch1) THEN
        rTMR_LooperAngle_L3_Mid := rLooperAngle_L3_Ch2;
    ELSE
        rTMR_LooperAngle_L3_Mid := rLooperAngle_L3_Ch3;
    END_IF;
ELSIF bTMR_LooperAngle_L3_Ch1_OK AND bTMR_LooperAngle_L3_Ch2_OK THEN
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := FALSE; rTMR_LooperAngle_L3_Mid := 0.5 * (rLooperAngle_L3_Ch1 + rLooperAngle_L3_Ch2);
ELSIF bTMR_LooperAngle_L3_Ch2_OK AND bTMR_LooperAngle_L3_Ch3_OK THEN
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := FALSE; rTMR_LooperAngle_L3_Mid := 0.5 * (rLooperAngle_L3_Ch2 + rLooperAngle_L3_Ch3);
ELSIF bTMR_LooperAngle_L3_Ch1_OK AND bTMR_LooperAngle_L3_Ch3_OK THEN
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := FALSE; rTMR_LooperAngle_L3_Mid := 0.5 * (rLooperAngle_L3_Ch1 + rLooperAngle_L3_Ch3);
ELSIF bTMR_LooperAngle_L3_Ch1_OK THEN
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := FALSE; rTMR_LooperAngle_L3_Mid := rLooperAngle_L3_Ch1;
ELSIF bTMR_LooperAngle_L3_Ch2_OK THEN
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := FALSE; rTMR_LooperAngle_L3_Mid := rLooperAngle_L3_Ch2;
ELSIF bTMR_LooperAngle_L3_Ch3_OK THEN
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := FALSE; rTMR_LooperAngle_L3_Mid := rLooperAngle_L3_Ch3;
ELSE
    bTMR_LooperAngle_L3_Degraded := TRUE; bTMR_LooperAngle_L3_Fault := TRUE; rTMR_LooperAngle_L3_Mid := rTMR_LooperAngle_L3_Prev;
END_IF;
IF (rTMR_LooperAngle_L3_Mid - rTMR_LooperAngle_L3_Prev) > 2.5 THEN rTMR_LooperAngle_L3_Mid := rTMR_LooperAngle_L3_Prev + 2.5;
ELSIF (rTMR_LooperAngle_L3_Mid - rTMR_LooperAngle_L3_Prev) < -2.5 THEN rTMR_LooperAngle_L3_Mid := rTMR_LooperAngle_L3_Prev - 2.5; END_IF;
rTMR_LooperAngle_L3_Prev := rTMR_LooperAngle_L3_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L4 Angular Position [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperAngle_L4_Ch1 - rLooperAngle_L4_Ch2) > 1.2 THEN nDiscrepancyTimer_Angle_L4_Ch1 := nDiscrepancyTimer_Angle_L4_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Angle_L4_Ch1 > 0 THEN nDiscrepancyTimer_Angle_L4_Ch1 := nDiscrepancyTimer_Angle_L4_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L4_Ch2 - rLooperAngle_L4_Ch3) > 1.2 THEN nDiscrepancyTimer_Angle_L4_Ch2 := nDiscrepancyTimer_Angle_L4_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Angle_L4_Ch2 > 0 THEN nDiscrepancyTimer_Angle_L4_Ch2 := nDiscrepancyTimer_Angle_L4_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L4_Ch3 - rLooperAngle_L4_Ch1) > 1.2 THEN nDiscrepancyTimer_Angle_L4_Ch3 := nDiscrepancyTimer_Angle_L4_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Angle_L4_Ch3 > 0 THEN nDiscrepancyTimer_Angle_L4_Ch3 := nDiscrepancyTimer_Angle_L4_Ch3 - 1; END_IF; END_IF;
bTMR_LooperAngle_L4_Ch1_OK := NOT (nDiscrepancyTimer_Angle_L4_Ch1 > 40 AND nDiscrepancyTimer_Angle_L4_Ch3 > 40);
bTMR_LooperAngle_L4_Ch2_OK := NOT (nDiscrepancyTimer_Angle_L4_Ch1 > 40 AND nDiscrepancyTimer_Angle_L4_Ch2 > 40);
bTMR_LooperAngle_L4_Ch3_OK := NOT (nDiscrepancyTimer_Angle_L4_Ch2 > 40 AND nDiscrepancyTimer_Angle_L4_Ch3 > 40);
IF bTMR_LooperAngle_L4_Ch1_OK AND bTMR_LooperAngle_L4_Ch2_OK AND bTMR_LooperAngle_L4_Ch3_OK THEN
    bTMR_LooperAngle_L4_Degraded := FALSE; bTMR_LooperAngle_L4_Fault := FALSE;
    IF (rLooperAngle_L4_Ch1 >= rLooperAngle_L4_Ch2 AND rLooperAngle_L4_Ch1 <= rLooperAngle_L4_Ch3) OR (rLooperAngle_L4_Ch1 >= rLooperAngle_L4_Ch3 AND rLooperAngle_L4_Ch1 <= rLooperAngle_L4_Ch2) THEN
        rTMR_LooperAngle_L4_Mid := rLooperAngle_L4_Ch1;
    ELSIF (rLooperAngle_L4_Ch2 >= rLooperAngle_L4_Ch1 AND rLooperAngle_L4_Ch2 <= rLooperAngle_L4_Ch3) OR (rLooperAngle_L4_Ch2 >= rLooperAngle_L4_Ch3 AND rLooperAngle_L4_Ch2 <= rLooperAngle_L4_Ch1) THEN
        rTMR_LooperAngle_L4_Mid := rLooperAngle_L4_Ch2;
    ELSE
        rTMR_LooperAngle_L4_Mid := rLooperAngle_L4_Ch3;
    END_IF;
ELSIF bTMR_LooperAngle_L4_Ch1_OK AND bTMR_LooperAngle_L4_Ch2_OK THEN
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := FALSE; rTMR_LooperAngle_L4_Mid := 0.5 * (rLooperAngle_L4_Ch1 + rLooperAngle_L4_Ch2);
ELSIF bTMR_LooperAngle_L4_Ch2_OK AND bTMR_LooperAngle_L4_Ch3_OK THEN
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := FALSE; rTMR_LooperAngle_L4_Mid := 0.5 * (rLooperAngle_L4_Ch2 + rLooperAngle_L4_Ch3);
ELSIF bTMR_LooperAngle_L4_Ch1_OK AND bTMR_LooperAngle_L4_Ch3_OK THEN
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := FALSE; rTMR_LooperAngle_L4_Mid := 0.5 * (rLooperAngle_L4_Ch1 + rLooperAngle_L4_Ch3);
ELSIF bTMR_LooperAngle_L4_Ch1_OK THEN
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := FALSE; rTMR_LooperAngle_L4_Mid := rLooperAngle_L4_Ch1;
ELSIF bTMR_LooperAngle_L4_Ch2_OK THEN
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := FALSE; rTMR_LooperAngle_L4_Mid := rLooperAngle_L4_Ch2;
ELSIF bTMR_LooperAngle_L4_Ch3_OK THEN
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := FALSE; rTMR_LooperAngle_L4_Mid := rLooperAngle_L4_Ch3;
ELSE
    bTMR_LooperAngle_L4_Degraded := TRUE; bTMR_LooperAngle_L4_Fault := TRUE; rTMR_LooperAngle_L4_Mid := rTMR_LooperAngle_L4_Prev;
END_IF;
IF (rTMR_LooperAngle_L4_Mid - rTMR_LooperAngle_L4_Prev) > 2.5 THEN rTMR_LooperAngle_L4_Mid := rTMR_LooperAngle_L4_Prev + 2.5;
ELSIF (rTMR_LooperAngle_L4_Mid - rTMR_LooperAngle_L4_Prev) < -2.5 THEN rTMR_LooperAngle_L4_Mid := rTMR_LooperAngle_L4_Prev - 2.5; END_IF;
rTMR_LooperAngle_L4_Prev := rTMR_LooperAngle_L4_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L5 Angular Position [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperAngle_L5_Ch1 - rLooperAngle_L5_Ch2) > 1.2 THEN nDiscrepancyTimer_Angle_L5_Ch1 := nDiscrepancyTimer_Angle_L5_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Angle_L5_Ch1 > 0 THEN nDiscrepancyTimer_Angle_L5_Ch1 := nDiscrepancyTimer_Angle_L5_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L5_Ch2 - rLooperAngle_L5_Ch3) > 1.2 THEN nDiscrepancyTimer_Angle_L5_Ch2 := nDiscrepancyTimer_Angle_L5_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Angle_L5_Ch2 > 0 THEN nDiscrepancyTimer_Angle_L5_Ch2 := nDiscrepancyTimer_Angle_L5_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L5_Ch3 - rLooperAngle_L5_Ch1) > 1.2 THEN nDiscrepancyTimer_Angle_L5_Ch3 := nDiscrepancyTimer_Angle_L5_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Angle_L5_Ch3 > 0 THEN nDiscrepancyTimer_Angle_L5_Ch3 := nDiscrepancyTimer_Angle_L5_Ch3 - 1; END_IF; END_IF;
bTMR_LooperAngle_L5_Ch1_OK := NOT (nDiscrepancyTimer_Angle_L5_Ch1 > 40 AND nDiscrepancyTimer_Angle_L5_Ch3 > 40);
bTMR_LooperAngle_L5_Ch2_OK := NOT (nDiscrepancyTimer_Angle_L5_Ch1 > 40 AND nDiscrepancyTimer_Angle_L5_Ch2 > 40);
bTMR_LooperAngle_L5_Ch3_OK := NOT (nDiscrepancyTimer_Angle_L5_Ch2 > 40 AND nDiscrepancyTimer_Angle_L5_Ch3 > 40);
IF bTMR_LooperAngle_L5_Ch1_OK AND bTMR_LooperAngle_L5_Ch2_OK AND bTMR_LooperAngle_L5_Ch3_OK THEN
    bTMR_LooperAngle_L5_Degraded := FALSE; bTMR_LooperAngle_L5_Fault := FALSE;
    IF (rLooperAngle_L5_Ch1 >= rLooperAngle_L5_Ch2 AND rLooperAngle_L5_Ch1 <= rLooperAngle_L5_Ch3) OR (rLooperAngle_L5_Ch1 >= rLooperAngle_L5_Ch3 AND rLooperAngle_L5_Ch1 <= rLooperAngle_L5_Ch2) THEN
        rTMR_LooperAngle_L5_Mid := rLooperAngle_L5_Ch1;
    ELSIF (rLooperAngle_L5_Ch2 >= rLooperAngle_L5_Ch1 AND rLooperAngle_L5_Ch2 <= rLooperAngle_L5_Ch3) OR (rLooperAngle_L5_Ch2 >= rLooperAngle_L5_Ch3 AND rLooperAngle_L5_Ch2 <= rLooperAngle_L5_Ch1) THEN
        rTMR_LooperAngle_L5_Mid := rLooperAngle_L5_Ch2;
    ELSE
        rTMR_LooperAngle_L5_Mid := rLooperAngle_L5_Ch3;
    END_IF;
ELSIF bTMR_LooperAngle_L5_Ch1_OK AND bTMR_LooperAngle_L5_Ch2_OK THEN
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := FALSE; rTMR_LooperAngle_L5_Mid := 0.5 * (rLooperAngle_L5_Ch1 + rLooperAngle_L5_Ch2);
ELSIF bTMR_LooperAngle_L5_Ch2_OK AND bTMR_LooperAngle_L5_Ch3_OK THEN
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := FALSE; rTMR_LooperAngle_L5_Mid := 0.5 * (rLooperAngle_L5_Ch2 + rLooperAngle_L5_Ch3);
ELSIF bTMR_LooperAngle_L5_Ch1_OK AND bTMR_LooperAngle_L5_Ch3_OK THEN
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := FALSE; rTMR_LooperAngle_L5_Mid := 0.5 * (rLooperAngle_L5_Ch1 + rLooperAngle_L5_Ch3);
ELSIF bTMR_LooperAngle_L5_Ch1_OK THEN
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := FALSE; rTMR_LooperAngle_L5_Mid := rLooperAngle_L5_Ch1;
ELSIF bTMR_LooperAngle_L5_Ch2_OK THEN
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := FALSE; rTMR_LooperAngle_L5_Mid := rLooperAngle_L5_Ch2;
ELSIF bTMR_LooperAngle_L5_Ch3_OK THEN
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := FALSE; rTMR_LooperAngle_L5_Mid := rLooperAngle_L5_Ch3;
ELSE
    bTMR_LooperAngle_L5_Degraded := TRUE; bTMR_LooperAngle_L5_Fault := TRUE; rTMR_LooperAngle_L5_Mid := rTMR_LooperAngle_L5_Prev;
END_IF;
IF (rTMR_LooperAngle_L5_Mid - rTMR_LooperAngle_L5_Prev) > 2.5 THEN rTMR_LooperAngle_L5_Mid := rTMR_LooperAngle_L5_Prev + 2.5;
ELSIF (rTMR_LooperAngle_L5_Mid - rTMR_LooperAngle_L5_Prev) < -2.5 THEN rTMR_LooperAngle_L5_Mid := rTMR_LooperAngle_L5_Prev - 2.5; END_IF;
rTMR_LooperAngle_L5_Prev := rTMR_LooperAngle_L5_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L6 Angular Position [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperAngle_L6_Ch1 - rLooperAngle_L6_Ch2) > 1.2 THEN nDiscrepancyTimer_Angle_L6_Ch1 := nDiscrepancyTimer_Angle_L6_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Angle_L6_Ch1 > 0 THEN nDiscrepancyTimer_Angle_L6_Ch1 := nDiscrepancyTimer_Angle_L6_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L6_Ch2 - rLooperAngle_L6_Ch3) > 1.2 THEN nDiscrepancyTimer_Angle_L6_Ch2 := nDiscrepancyTimer_Angle_L6_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Angle_L6_Ch2 > 0 THEN nDiscrepancyTimer_Angle_L6_Ch2 := nDiscrepancyTimer_Angle_L6_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperAngle_L6_Ch3 - rLooperAngle_L6_Ch1) > 1.2 THEN nDiscrepancyTimer_Angle_L6_Ch3 := nDiscrepancyTimer_Angle_L6_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Angle_L6_Ch3 > 0 THEN nDiscrepancyTimer_Angle_L6_Ch3 := nDiscrepancyTimer_Angle_L6_Ch3 - 1; END_IF; END_IF;
bTMR_LooperAngle_L6_Ch1_OK := NOT (nDiscrepancyTimer_Angle_L6_Ch1 > 40 AND nDiscrepancyTimer_Angle_L6_Ch3 > 40);
bTMR_LooperAngle_L6_Ch2_OK := NOT (nDiscrepancyTimer_Angle_L6_Ch1 > 40 AND nDiscrepancyTimer_Angle_L6_Ch2 > 40);
bTMR_LooperAngle_L6_Ch3_OK := NOT (nDiscrepancyTimer_Angle_L6_Ch2 > 40 AND nDiscrepancyTimer_Angle_L6_Ch3 > 40);
IF bTMR_LooperAngle_L6_Ch1_OK AND bTMR_LooperAngle_L6_Ch2_OK AND bTMR_LooperAngle_L6_Ch3_OK THEN
    bTMR_LooperAngle_L6_Degraded := FALSE; bTMR_LooperAngle_L6_Fault := FALSE;
    IF (rLooperAngle_L6_Ch1 >= rLooperAngle_L6_Ch2 AND rLooperAngle_L6_Ch1 <= rLooperAngle_L6_Ch3) OR (rLooperAngle_L6_Ch1 >= rLooperAngle_L6_Ch3 AND rLooperAngle_L6_Ch1 <= rLooperAngle_L6_Ch2) THEN
        rTMR_LooperAngle_L6_Mid := rLooperAngle_L6_Ch1;
    ELSIF (rLooperAngle_L6_Ch2 >= rLooperAngle_L6_Ch1 AND rLooperAngle_L6_Ch2 <= rLooperAngle_L6_Ch3) OR (rLooperAngle_L6_Ch2 >= rLooperAngle_L6_Ch3 AND rLooperAngle_L6_Ch2 <= rLooperAngle_L6_Ch1) THEN
        rTMR_LooperAngle_L6_Mid := rLooperAngle_L6_Ch2;
    ELSE
        rTMR_LooperAngle_L6_Mid := rLooperAngle_L6_Ch3;
    END_IF;
ELSIF bTMR_LooperAngle_L6_Ch1_OK AND bTMR_LooperAngle_L6_Ch2_OK THEN
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := FALSE; rTMR_LooperAngle_L6_Mid := 0.5 * (rLooperAngle_L6_Ch1 + rLooperAngle_L6_Ch2);
ELSIF bTMR_LooperAngle_L6_Ch2_OK AND bTMR_LooperAngle_L6_Ch3_OK THEN
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := FALSE; rTMR_LooperAngle_L6_Mid := 0.5 * (rLooperAngle_L6_Ch2 + rLooperAngle_L6_Ch3);
ELSIF bTMR_LooperAngle_L6_Ch1_OK AND bTMR_LooperAngle_L6_Ch3_OK THEN
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := FALSE; rTMR_LooperAngle_L6_Mid := 0.5 * (rLooperAngle_L6_Ch1 + rLooperAngle_L6_Ch3);
ELSIF bTMR_LooperAngle_L6_Ch1_OK THEN
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := FALSE; rTMR_LooperAngle_L6_Mid := rLooperAngle_L6_Ch1;
ELSIF bTMR_LooperAngle_L6_Ch2_OK THEN
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := FALSE; rTMR_LooperAngle_L6_Mid := rLooperAngle_L6_Ch2;
ELSIF bTMR_LooperAngle_L6_Ch3_OK THEN
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := FALSE; rTMR_LooperAngle_L6_Mid := rLooperAngle_L6_Ch3;
ELSE
    bTMR_LooperAngle_L6_Degraded := TRUE; bTMR_LooperAngle_L6_Fault := TRUE; rTMR_LooperAngle_L6_Mid := rTMR_LooperAngle_L6_Prev;
END_IF;
IF (rTMR_LooperAngle_L6_Mid - rTMR_LooperAngle_L6_Prev) > 2.5 THEN rTMR_LooperAngle_L6_Mid := rTMR_LooperAngle_L6_Prev + 2.5;
ELSIF (rTMR_LooperAngle_L6_Mid - rTMR_LooperAngle_L6_Prev) < -2.5 THEN rTMR_LooperAngle_L6_Mid := rTMR_LooperAngle_L6_Prev - 2.5; END_IF;
rTMR_LooperAngle_L6_Prev := rTMR_LooperAngle_L6_Mid;

(* ==================================================================================================== *)
(* SECTION 1.2: LOOPER CYLINDER DIFFERENTIAL PRESSURE TRANSDUCER TRIADS (L1 THROUGH L6)                *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L1 Cylinder Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperDiffPress_L1_Ch1 - rLooperDiffPress_L1_Ch2) > 5.5 THEN nDiscrepancyTimer_Press_L1_Ch1 := nDiscrepancyTimer_Press_L1_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Press_L1_Ch1 > 0 THEN nDiscrepancyTimer_Press_L1_Ch1 := nDiscrepancyTimer_Press_L1_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L1_Ch2 - rLooperDiffPress_L1_Ch3) > 5.5 THEN nDiscrepancyTimer_Press_L1_Ch2 := nDiscrepancyTimer_Press_L1_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Press_L1_Ch2 > 0 THEN nDiscrepancyTimer_Press_L1_Ch2 := nDiscrepancyTimer_Press_L1_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L1_Ch3 - rLooperDiffPress_L1_Ch1) > 5.5 THEN nDiscrepancyTimer_Press_L1_Ch3 := nDiscrepancyTimer_Press_L1_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Press_L1_Ch3 > 0 THEN nDiscrepancyTimer_Press_L1_Ch3 := nDiscrepancyTimer_Press_L1_Ch3 - 1; END_IF; END_IF;
bTMR_LooperPress_L1_Ch1_OK := NOT (nDiscrepancyTimer_Press_L1_Ch1 > 30 AND nDiscrepancyTimer_Press_L1_Ch3 > 30);
bTMR_LooperPress_L1_Ch2_OK := NOT (nDiscrepancyTimer_Press_L1_Ch1 > 30 AND nDiscrepancyTimer_Press_L1_Ch2 > 30);
bTMR_LooperPress_L1_Ch3_OK := NOT (nDiscrepancyTimer_Press_L1_Ch2 > 30 AND nDiscrepancyTimer_Press_L1_Ch3 > 30);
IF bTMR_LooperPress_L1_Ch1_OK AND bTMR_LooperPress_L1_Ch2_OK AND bTMR_LooperPress_L1_Ch3_OK THEN
    bTMR_LooperPress_L1_Degraded := FALSE; bTMR_LooperPress_L1_Fault := FALSE;
    IF (rLooperDiffPress_L1_Ch1 >= rLooperDiffPress_L1_Ch2 AND rLooperDiffPress_L1_Ch1 <= rLooperDiffPress_L1_Ch3) OR (rLooperDiffPress_L1_Ch1 >= rLooperDiffPress_L1_Ch3 AND rLooperDiffPress_L1_Ch1 <= rLooperDiffPress_L1_Ch2) THEN
        rTMR_LooperPress_L1_Mid := rLooperDiffPress_L1_Ch1;
    ELSIF (rLooperDiffPress_L1_Ch2 >= rLooperDiffPress_L1_Ch1 AND rLooperDiffPress_L1_Ch2 <= rLooperDiffPress_L1_Ch3) OR (rLooperDiffPress_L1_Ch2 >= rLooperDiffPress_L1_Ch3 AND rLooperDiffPress_L1_Ch2 <= rLooperDiffPress_L1_Ch1) THEN
        rTMR_LooperPress_L1_Mid := rLooperDiffPress_L1_Ch2;
    ELSE
        rTMR_LooperPress_L1_Mid := rLooperDiffPress_L1_Ch3;
    END_IF;
ELSIF bTMR_LooperPress_L1_Ch1_OK AND bTMR_LooperPress_L1_Ch2_OK THEN
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := FALSE; rTMR_LooperPress_L1_Mid := 0.5 * (rLooperDiffPress_L1_Ch1 + rLooperDiffPress_L1_Ch2);
ELSIF bTMR_LooperPress_L1_Ch2_OK AND bTMR_LooperPress_L1_Ch3_OK THEN
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := FALSE; rTMR_LooperPress_L1_Mid := 0.5 * (rLooperDiffPress_L1_Ch2 + rLooperDiffPress_L1_Ch3);
ELSIF bTMR_LooperPress_L1_Ch1_OK AND bTMR_LooperPress_L1_Ch3_OK THEN
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := FALSE; rTMR_LooperPress_L1_Mid := 0.5 * (rLooperDiffPress_L1_Ch1 + rLooperDiffPress_L1_Ch3);
ELSIF bTMR_LooperPress_L1_Ch1_OK THEN
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := FALSE; rTMR_LooperPress_L1_Mid := rLooperDiffPress_L1_Ch1;
ELSIF bTMR_LooperPress_L1_Ch2_OK THEN
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := FALSE; rTMR_LooperPress_L1_Mid := rLooperDiffPress_L1_Ch2;
ELSIF bTMR_LooperPress_L1_Ch3_OK THEN
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := FALSE; rTMR_LooperPress_L1_Mid := rLooperDiffPress_L1_Ch3;
ELSE
    bTMR_LooperPress_L1_Degraded := TRUE; bTMR_LooperPress_L1_Fault := TRUE; rTMR_LooperPress_L1_Mid := rTMR_LooperPress_L1_Prev;
END_IF;
IF (rTMR_LooperPress_L1_Mid - rTMR_LooperPress_L1_Prev) > 15.0 THEN rTMR_LooperPress_L1_Mid := rTMR_LooperPress_L1_Prev + 15.0;
ELSIF (rTMR_LooperPress_L1_Mid - rTMR_LooperPress_L1_Prev) < -15.0 THEN rTMR_LooperPress_L1_Mid := rTMR_LooperPress_L1_Prev - 15.0; END_IF;
rTMR_LooperPress_L1_Prev := rTMR_LooperPress_L1_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L2 Cylinder Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperDiffPress_L2_Ch1 - rLooperDiffPress_L2_Ch2) > 5.5 THEN nDiscrepancyTimer_Press_L2_Ch1 := nDiscrepancyTimer_Press_L2_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Press_L2_Ch1 > 0 THEN nDiscrepancyTimer_Press_L2_Ch1 := nDiscrepancyTimer_Press_L2_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L2_Ch2 - rLooperDiffPress_L2_Ch3) > 5.5 THEN nDiscrepancyTimer_Press_L2_Ch2 := nDiscrepancyTimer_Press_L2_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Press_L2_Ch2 > 0 THEN nDiscrepancyTimer_Press_L2_Ch2 := nDiscrepancyTimer_Press_L2_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L2_Ch3 - rLooperDiffPress_L2_Ch1) > 5.5 THEN nDiscrepancyTimer_Press_L2_Ch3 := nDiscrepancyTimer_Press_L2_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Press_L2_Ch3 > 0 THEN nDiscrepancyTimer_Press_L2_Ch3 := nDiscrepancyTimer_Press_L2_Ch3 - 1; END_IF; END_IF;
bTMR_LooperPress_L2_Ch1_OK := NOT (nDiscrepancyTimer_Press_L2_Ch1 > 30 AND nDiscrepancyTimer_Press_L2_Ch3 > 30);
bTMR_LooperPress_L2_Ch2_OK := NOT (nDiscrepancyTimer_Press_L2_Ch1 > 30 AND nDiscrepancyTimer_Press_L2_Ch2 > 30);
bTMR_LooperPress_L2_Ch3_OK := NOT (nDiscrepancyTimer_Press_L2_Ch2 > 30 AND nDiscrepancyTimer_Press_L2_Ch3 > 30);
IF bTMR_LooperPress_L2_Ch1_OK AND bTMR_LooperPress_L2_Ch2_OK AND bTMR_LooperPress_L2_Ch3_OK THEN
    bTMR_LooperPress_L2_Degraded := FALSE; bTMR_LooperPress_L2_Fault := FALSE;
    IF (rLooperDiffPress_L2_Ch1 >= rLooperDiffPress_L2_Ch2 AND rLooperDiffPress_L2_Ch1 <= rLooperDiffPress_L2_Ch3) OR (rLooperDiffPress_L2_Ch1 >= rLooperDiffPress_L2_Ch3 AND rLooperDiffPress_L2_Ch1 <= rLooperDiffPress_L2_Ch2) THEN
        rTMR_LooperPress_L2_Mid := rLooperDiffPress_L2_Ch1;
    ELSIF (rLooperDiffPress_L2_Ch2 >= rLooperDiffPress_L2_Ch1 AND rLooperDiffPress_L2_Ch2 <= rLooperDiffPress_L2_Ch3) OR (rLooperDiffPress_L2_Ch2 >= rLooperDiffPress_L2_Ch3 AND rLooperDiffPress_L2_Ch2 <= rLooperDiffPress_L2_Ch1) THEN
        rTMR_LooperPress_L2_Mid := rLooperDiffPress_L2_Ch2;
    ELSE
        rTMR_LooperPress_L2_Mid := rLooperDiffPress_L2_Ch3;
    END_IF;
ELSIF bTMR_LooperPress_L2_Ch1_OK AND bTMR_LooperPress_L2_Ch2_OK THEN
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := FALSE; rTMR_LooperPress_L2_Mid := 0.5 * (rLooperDiffPress_L2_Ch1 + rLooperDiffPress_L2_Ch2);
ELSIF bTMR_LooperPress_L2_Ch2_OK AND bTMR_LooperPress_L2_Ch3_OK THEN
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := FALSE; rTMR_LooperPress_L2_Mid := 0.5 * (rLooperDiffPress_L2_Ch2 + rLooperDiffPress_L2_Ch3);
ELSIF bTMR_LooperPress_L2_Ch1_OK AND bTMR_LooperPress_L2_Ch3_OK THEN
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := FALSE; rTMR_LooperPress_L2_Mid := 0.5 * (rLooperDiffPress_L2_Ch1 + rLooperDiffPress_L2_Ch3);
ELSIF bTMR_LooperPress_L2_Ch1_OK THEN
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := FALSE; rTMR_LooperPress_L2_Mid := rLooperDiffPress_L2_Ch1;
ELSIF bTMR_LooperPress_L2_Ch2_OK THEN
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := FALSE; rTMR_LooperPress_L2_Mid := rLooperDiffPress_L2_Ch2;
ELSIF bTMR_LooperPress_L2_Ch3_OK THEN
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := FALSE; rTMR_LooperPress_L2_Mid := rLooperDiffPress_L2_Ch3;
ELSE
    bTMR_LooperPress_L2_Degraded := TRUE; bTMR_LooperPress_L2_Fault := TRUE; rTMR_LooperPress_L2_Mid := rTMR_LooperPress_L2_Prev;
END_IF;
IF (rTMR_LooperPress_L2_Mid - rTMR_LooperPress_L2_Prev) > 15.0 THEN rTMR_LooperPress_L2_Mid := rTMR_LooperPress_L2_Prev + 15.0;
ELSIF (rTMR_LooperPress_L2_Mid - rTMR_LooperPress_L2_Prev) < -15.0 THEN rTMR_LooperPress_L2_Mid := rTMR_LooperPress_L2_Prev - 15.0; END_IF;
rTMR_LooperPress_L2_Prev := rTMR_LooperPress_L2_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L3 Cylinder Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperDiffPress_L3_Ch1 - rLooperDiffPress_L3_Ch2) > 5.5 THEN nDiscrepancyTimer_Press_L3_Ch1 := nDiscrepancyTimer_Press_L3_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Press_L3_Ch1 > 0 THEN nDiscrepancyTimer_Press_L3_Ch1 := nDiscrepancyTimer_Press_L3_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L3_Ch2 - rLooperDiffPress_L3_Ch3) > 5.5 THEN nDiscrepancyTimer_Press_L3_Ch2 := nDiscrepancyTimer_Press_L3_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Press_L3_Ch2 > 0 THEN nDiscrepancyTimer_Press_L3_Ch2 := nDiscrepancyTimer_Press_L3_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L3_Ch3 - rLooperDiffPress_L3_Ch1) > 5.5 THEN nDiscrepancyTimer_Press_L3_Ch3 := nDiscrepancyTimer_Press_L3_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Press_L3_Ch3 > 0 THEN nDiscrepancyTimer_Press_L3_Ch3 := nDiscrepancyTimer_Press_L3_Ch3 - 1; END_IF; END_IF;
bTMR_LooperPress_L3_Ch1_OK := NOT (nDiscrepancyTimer_Press_L3_Ch1 > 30 AND nDiscrepancyTimer_Press_L3_Ch3 > 30);
bTMR_LooperPress_L3_Ch2_OK := NOT (nDiscrepancyTimer_Press_L3_Ch1 > 30 AND nDiscrepancyTimer_Press_L3_Ch2 > 30);
bTMR_LooperPress_L3_Ch3_OK := NOT (nDiscrepancyTimer_Press_L3_Ch2 > 30 AND nDiscrepancyTimer_Press_L3_Ch3 > 30);
IF bTMR_LooperPress_L3_Ch1_OK AND bTMR_LooperPress_L3_Ch2_OK AND bTMR_LooperPress_L3_Ch3_OK THEN
    bTMR_LooperPress_L3_Degraded := FALSE; bTMR_LooperPress_L3_Fault := FALSE;
    IF (rLooperDiffPress_L3_Ch1 >= rLooperDiffPress_L3_Ch2 AND rLooperDiffPress_L3_Ch1 <= rLooperDiffPress_L3_Ch3) OR (rLooperDiffPress_L3_Ch1 >= rLooperDiffPress_L3_Ch3 AND rLooperDiffPress_L3_Ch1 <= rLooperDiffPress_L3_Ch2) THEN
        rTMR_LooperPress_L3_Mid := rLooperDiffPress_L3_Ch1;
    ELSIF (rLooperDiffPress_L3_Ch2 >= rLooperDiffPress_L3_Ch1 AND rLooperDiffPress_L3_Ch2 <= rLooperDiffPress_L3_Ch3) OR (rLooperDiffPress_L3_Ch2 >= rLooperDiffPress_L3_Ch3 AND rLooperDiffPress_L3_Ch2 <= rLooperDiffPress_L3_Ch1) THEN
        rTMR_LooperPress_L3_Mid := rLooperDiffPress_L3_Ch2;
    ELSE
        rTMR_LooperPress_L3_Mid := rLooperDiffPress_L3_Ch3;
    END_IF;
ELSIF bTMR_LooperPress_L3_Ch1_OK AND bTMR_LooperPress_L3_Ch2_OK THEN
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := FALSE; rTMR_LooperPress_L3_Mid := 0.5 * (rLooperDiffPress_L3_Ch1 + rLooperDiffPress_L3_Ch2);
ELSIF bTMR_LooperPress_L3_Ch2_OK AND bTMR_LooperPress_L3_Ch3_OK THEN
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := FALSE; rTMR_LooperPress_L3_Mid := 0.5 * (rLooperDiffPress_L3_Ch2 + rLooperDiffPress_L3_Ch3);
ELSIF bTMR_LooperPress_L3_Ch1_OK AND bTMR_LooperPress_L3_Ch3_OK THEN
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := FALSE; rTMR_LooperPress_L3_Mid := 0.5 * (rLooperDiffPress_L3_Ch1 + rLooperDiffPress_L3_Ch3);
ELSIF bTMR_LooperPress_L3_Ch1_OK THEN
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := FALSE; rTMR_LooperPress_L3_Mid := rLooperDiffPress_L3_Ch1;
ELSIF bTMR_LooperPress_L3_Ch2_OK THEN
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := FALSE; rTMR_LooperPress_L3_Mid := rLooperDiffPress_L3_Ch2;
ELSIF bTMR_LooperPress_L3_Ch3_OK THEN
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := FALSE; rTMR_LooperPress_L3_Mid := rLooperDiffPress_L3_Ch3;
ELSE
    bTMR_LooperPress_L3_Degraded := TRUE; bTMR_LooperPress_L3_Fault := TRUE; rTMR_LooperPress_L3_Mid := rTMR_LooperPress_L3_Prev;
END_IF;
IF (rTMR_LooperPress_L3_Mid - rTMR_LooperPress_L3_Prev) > 15.0 THEN rTMR_LooperPress_L3_Mid := rTMR_LooperPress_L3_Prev + 15.0;
ELSIF (rTMR_LooperPress_L3_Mid - rTMR_LooperPress_L3_Prev) < -15.0 THEN rTMR_LooperPress_L3_Mid := rTMR_LooperPress_L3_Prev - 15.0; END_IF;
rTMR_LooperPress_L3_Prev := rTMR_LooperPress_L3_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L4 Cylinder Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperDiffPress_L4_Ch1 - rLooperDiffPress_L4_Ch2) > 5.5 THEN nDiscrepancyTimer_Press_L4_Ch1 := nDiscrepancyTimer_Press_L4_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Press_L4_Ch1 > 0 THEN nDiscrepancyTimer_Press_L4_Ch1 := nDiscrepancyTimer_Press_L4_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L4_Ch2 - rLooperDiffPress_L4_Ch3) > 5.5 THEN nDiscrepancyTimer_Press_L4_Ch2 := nDiscrepancyTimer_Press_L4_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Press_L4_Ch2 > 0 THEN nDiscrepancyTimer_Press_L4_Ch2 := nDiscrepancyTimer_Press_L4_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L4_Ch3 - rLooperDiffPress_L4_Ch1) > 5.5 THEN nDiscrepancyTimer_Press_L4_Ch3 := nDiscrepancyTimer_Press_L4_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Press_L4_Ch3 > 0 THEN nDiscrepancyTimer_Press_L4_Ch3 := nDiscrepancyTimer_Press_L4_Ch3 - 1; END_IF; END_IF;
bTMR_LooperPress_L4_Ch1_OK := NOT (nDiscrepancyTimer_Press_L4_Ch1 > 30 AND nDiscrepancyTimer_Press_L4_Ch3 > 30);
bTMR_LooperPress_L4_Ch2_OK := NOT (nDiscrepancyTimer_Press_L4_Ch1 > 30 AND nDiscrepancyTimer_Press_L4_Ch2 > 30);
bTMR_LooperPress_L4_Ch3_OK := NOT (nDiscrepancyTimer_Press_L4_Ch2 > 30 AND nDiscrepancyTimer_Press_L4_Ch3 > 30);
IF bTMR_LooperPress_L4_Ch1_OK AND bTMR_LooperPress_L4_Ch2_OK AND bTMR_LooperPress_L4_Ch3_OK THEN
    bTMR_LooperPress_L4_Degraded := FALSE; bTMR_LooperPress_L4_Fault := FALSE;
    IF (rLooperDiffPress_L4_Ch1 >= rLooperDiffPress_L4_Ch2 AND rLooperDiffPress_L4_Ch1 <= rLooperDiffPress_L4_Ch3) OR (rLooperDiffPress_L4_Ch1 >= rLooperDiffPress_L4_Ch3 AND rLooperDiffPress_L4_Ch1 <= rLooperDiffPress_L4_Ch2) THEN
        rTMR_LooperPress_L4_Mid := rLooperDiffPress_L4_Ch1;
    ELSIF (rLooperDiffPress_L4_Ch2 >= rLooperDiffPress_L4_Ch1 AND rLooperDiffPress_L4_Ch2 <= rLooperDiffPress_L4_Ch3) OR (rLooperDiffPress_L4_Ch2 >= rLooperDiffPress_L4_Ch3 AND rLooperDiffPress_L4_Ch2 <= rLooperDiffPress_L4_Ch1) THEN
        rTMR_LooperPress_L4_Mid := rLooperDiffPress_L4_Ch2;
    ELSE
        rTMR_LooperPress_L4_Mid := rLooperDiffPress_L4_Ch3;
    END_IF;
ELSIF bTMR_LooperPress_L4_Ch1_OK AND bTMR_LooperPress_L4_Ch2_OK THEN
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := FALSE; rTMR_LooperPress_L4_Mid := 0.5 * (rLooperDiffPress_L4_Ch1 + rLooperDiffPress_L4_Ch2);
ELSIF bTMR_LooperPress_L4_Ch2_OK AND bTMR_LooperPress_L4_Ch3_OK THEN
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := FALSE; rTMR_LooperPress_L4_Mid := 0.5 * (rLooperDiffPress_L4_Ch2 + rLooperDiffPress_L4_Ch3);
ELSIF bTMR_LooperPress_L4_Ch1_OK AND bTMR_LooperPress_L4_Ch3_OK THEN
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := FALSE; rTMR_LooperPress_L4_Mid := 0.5 * (rLooperDiffPress_L4_Ch1 + rLooperDiffPress_L4_Ch3);
ELSIF bTMR_LooperPress_L4_Ch1_OK THEN
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := FALSE; rTMR_LooperPress_L4_Mid := rLooperDiffPress_L4_Ch1;
ELSIF bTMR_LooperPress_L4_Ch2_OK THEN
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := FALSE; rTMR_LooperPress_L4_Mid := rLooperDiffPress_L4_Ch2;
ELSIF bTMR_LooperPress_L4_Ch3_OK THEN
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := FALSE; rTMR_LooperPress_L4_Mid := rLooperDiffPress_L4_Ch3;
ELSE
    bTMR_LooperPress_L4_Degraded := TRUE; bTMR_LooperPress_L4_Fault := TRUE; rTMR_LooperPress_L4_Mid := rTMR_LooperPress_L4_Prev;
END_IF;
IF (rTMR_LooperPress_L4_Mid - rTMR_LooperPress_L4_Prev) > 15.0 THEN rTMR_LooperPress_L4_Mid := rTMR_LooperPress_L4_Prev + 15.0;
ELSIF (rTMR_LooperPress_L4_Mid - rTMR_LooperPress_L4_Prev) < -15.0 THEN rTMR_LooperPress_L4_Mid := rTMR_LooperPress_L4_Prev - 15.0; END_IF;
rTMR_LooperPress_L4_Prev := rTMR_LooperPress_L4_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L5 Cylinder Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperDiffPress_L5_Ch1 - rLooperDiffPress_L5_Ch2) > 5.5 THEN nDiscrepancyTimer_Press_L5_Ch1 := nDiscrepancyTimer_Press_L5_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Press_L5_Ch1 > 0 THEN nDiscrepancyTimer_Press_L5_Ch1 := nDiscrepancyTimer_Press_L5_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L5_Ch2 - rLooperDiffPress_L5_Ch3) > 5.5 THEN nDiscrepancyTimer_Press_L5_Ch2 := nDiscrepancyTimer_Press_L5_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Press_L5_Ch2 > 0 THEN nDiscrepancyTimer_Press_L5_Ch2 := nDiscrepancyTimer_Press_L5_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L5_Ch3 - rLooperDiffPress_L5_Ch1) > 5.5 THEN nDiscrepancyTimer_Press_L5_Ch3 := nDiscrepancyTimer_Press_L5_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Press_L5_Ch3 > 0 THEN nDiscrepancyTimer_Press_L5_Ch3 := nDiscrepancyTimer_Press_L5_Ch3 - 1; END_IF; END_IF;
bTMR_LooperPress_L5_Ch1_OK := NOT (nDiscrepancyTimer_Press_L5_Ch1 > 30 AND nDiscrepancyTimer_Press_L5_Ch3 > 30);
bTMR_LooperPress_L5_Ch2_OK := NOT (nDiscrepancyTimer_Press_L5_Ch1 > 30 AND nDiscrepancyTimer_Press_L5_Ch2 > 30);
bTMR_LooperPress_L5_Ch3_OK := NOT (nDiscrepancyTimer_Press_L5_Ch2 > 30 AND nDiscrepancyTimer_Press_L5_Ch3 > 30);
IF bTMR_LooperPress_L5_Ch1_OK AND bTMR_LooperPress_L5_Ch2_OK AND bTMR_LooperPress_L5_Ch3_OK THEN
    bTMR_LooperPress_L5_Degraded := FALSE; bTMR_LooperPress_L5_Fault := FALSE;
    IF (rLooperDiffPress_L5_Ch1 >= rLooperDiffPress_L5_Ch2 AND rLooperDiffPress_L5_Ch1 <= rLooperDiffPress_L5_Ch3) OR (rLooperDiffPress_L5_Ch1 >= rLooperDiffPress_L5_Ch3 AND rLooperDiffPress_L5_Ch1 <= rLooperDiffPress_L5_Ch2) THEN
        rTMR_LooperPress_L5_Mid := rLooperDiffPress_L5_Ch1;
    ELSIF (rLooperDiffPress_L5_Ch2 >= rLooperDiffPress_L5_Ch1 AND rLooperDiffPress_L5_Ch2 <= rLooperDiffPress_L5_Ch3) OR (rLooperDiffPress_L5_Ch2 >= rLooperDiffPress_L5_Ch3 AND rLooperDiffPress_L5_Ch2 <= rLooperDiffPress_L5_Ch1) THEN
        rTMR_LooperPress_L5_Mid := rLooperDiffPress_L5_Ch2;
    ELSE
        rTMR_LooperPress_L5_Mid := rLooperDiffPress_L5_Ch3;
    END_IF;
ELSIF bTMR_LooperPress_L5_Ch1_OK AND bTMR_LooperPress_L5_Ch2_OK THEN
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := FALSE; rTMR_LooperPress_L5_Mid := 0.5 * (rLooperDiffPress_L5_Ch1 + rLooperDiffPress_L5_Ch2);
ELSIF bTMR_LooperPress_L5_Ch2_OK AND bTMR_LooperPress_L5_Ch3_OK THEN
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := FALSE; rTMR_LooperPress_L5_Mid := 0.5 * (rLooperDiffPress_L5_Ch2 + rLooperDiffPress_L5_Ch3);
ELSIF bTMR_LooperPress_L5_Ch1_OK AND bTMR_LooperPress_L5_Ch3_OK THEN
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := FALSE; rTMR_LooperPress_L5_Mid := 0.5 * (rLooperDiffPress_L5_Ch1 + rLooperDiffPress_L5_Ch3);
ELSIF bTMR_LooperPress_L5_Ch1_OK THEN
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := FALSE; rTMR_LooperPress_L5_Mid := rLooperDiffPress_L5_Ch1;
ELSIF bTMR_LooperPress_L5_Ch2_OK THEN
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := FALSE; rTMR_LooperPress_L5_Mid := rLooperDiffPress_L5_Ch2;
ELSIF bTMR_LooperPress_L5_Ch3_OK THEN
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := FALSE; rTMR_LooperPress_L5_Mid := rLooperDiffPress_L5_Ch3;
ELSE
    bTMR_LooperPress_L5_Degraded := TRUE; bTMR_LooperPress_L5_Fault := TRUE; rTMR_LooperPress_L5_Mid := rTMR_LooperPress_L5_Prev;
END_IF;
IF (rTMR_LooperPress_L5_Mid - rTMR_LooperPress_L5_Prev) > 15.0 THEN rTMR_LooperPress_L5_Mid := rTMR_LooperPress_L5_Prev + 15.0;
ELSIF (rTMR_LooperPress_L5_Mid - rTMR_LooperPress_L5_Prev) < -15.0 THEN rTMR_LooperPress_L5_Mid := rTMR_LooperPress_L5_Prev - 15.0; END_IF;
rTMR_LooperPress_L5_Prev := rTMR_LooperPress_L5_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Looper L6 Cylinder Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rLooperDiffPress_L6_Ch1 - rLooperDiffPress_L6_Ch2) > 5.5 THEN nDiscrepancyTimer_Press_L6_Ch1 := nDiscrepancyTimer_Press_L6_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Press_L6_Ch1 > 0 THEN nDiscrepancyTimer_Press_L6_Ch1 := nDiscrepancyTimer_Press_L6_Ch1 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L6_Ch2 - rLooperDiffPress_L6_Ch3) > 5.5 THEN nDiscrepancyTimer_Press_L6_Ch2 := nDiscrepancyTimer_Press_L6_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Press_L6_Ch2 > 0 THEN nDiscrepancyTimer_Press_L6_Ch2 := nDiscrepancyTimer_Press_L6_Ch2 - 1; END_IF; END_IF;
IF ABS(rLooperDiffPress_L6_Ch3 - rLooperDiffPress_L6_Ch1) > 5.5 THEN nDiscrepancyTimer_Press_L6_Ch3 := nDiscrepancyTimer_Press_L6_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Press_L6_Ch3 > 0 THEN nDiscrepancyTimer_Press_L6_Ch3 := nDiscrepancyTimer_Press_L6_Ch3 - 1; END_IF; END_IF;
bTMR_LooperPress_L6_Ch1_OK := NOT (nDiscrepancyTimer_Press_L6_Ch1 > 30 AND nDiscrepancyTimer_Press_L6_Ch3 > 30);
bTMR_LooperPress_L6_Ch2_OK := NOT (nDiscrepancyTimer_Press_L6_Ch1 > 30 AND nDiscrepancyTimer_Press_L6_Ch2 > 30);
bTMR_LooperPress_L6_Ch3_OK := NOT (nDiscrepancyTimer_Press_L6_Ch2 > 30 AND nDiscrepancyTimer_Press_L6_Ch3 > 30);
IF bTMR_LooperPress_L6_Ch1_OK AND bTMR_LooperPress_L6_Ch2_OK AND bTMR_LooperPress_L6_Ch3_OK THEN
    bTMR_LooperPress_L6_Degraded := FALSE; bTMR_LooperPress_L6_Fault := FALSE;
    IF (rLooperDiffPress_L6_Ch1 >= rLooperDiffPress_L6_Ch2 AND rLooperDiffPress_L6_Ch1 <= rLooperDiffPress_L6_Ch3) OR (rLooperDiffPress_L6_Ch1 >= rLooperDiffPress_L6_Ch3 AND rLooperDiffPress_L6_Ch1 <= rLooperDiffPress_L6_Ch2) THEN
        rTMR_LooperPress_L6_Mid := rLooperDiffPress_L6_Ch1;
    ELSIF (rLooperDiffPress_L6_Ch2 >= rLooperDiffPress_L6_Ch1 AND rLooperDiffPress_L6_Ch2 <= rLooperDiffPress_L6_Ch3) OR (rLooperDiffPress_L6_Ch2 >= rLooperDiffPress_L6_Ch3 AND rLooperDiffPress_L6_Ch2 <= rLooperDiffPress_L6_Ch1) THEN
        rTMR_LooperPress_L6_Mid := rLooperDiffPress_L6_Ch2;
    ELSE
        rTMR_LooperPress_L6_Mid := rLooperDiffPress_L6_Ch3;
    END_IF;
ELSIF bTMR_LooperPress_L6_Ch1_OK AND bTMR_LooperPress_L6_Ch2_OK THEN
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := FALSE; rTMR_LooperPress_L6_Mid := 0.5 * (rLooperDiffPress_L6_Ch1 + rLooperDiffPress_L6_Ch2);
ELSIF bTMR_LooperPress_L6_Ch2_OK AND bTMR_LooperPress_L6_Ch3_OK THEN
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := FALSE; rTMR_LooperPress_L6_Mid := 0.5 * (rLooperDiffPress_L6_Ch2 + rLooperDiffPress_L6_Ch3);
ELSIF bTMR_LooperPress_L6_Ch1_OK AND bTMR_LooperPress_L6_Ch3_OK THEN
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := FALSE; rTMR_LooperPress_L6_Mid := 0.5 * (rLooperDiffPress_L6_Ch1 + rLooperDiffPress_L6_Ch3);
ELSIF bTMR_LooperPress_L6_Ch1_OK THEN
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := FALSE; rTMR_LooperPress_L6_Mid := rLooperDiffPress_L6_Ch1;
ELSIF bTMR_LooperPress_L6_Ch2_OK THEN
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := FALSE; rTMR_LooperPress_L6_Mid := rLooperDiffPress_L6_Ch2;
ELSIF bTMR_LooperPress_L6_Ch3_OK THEN
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := FALSE; rTMR_LooperPress_L6_Mid := rLooperDiffPress_L6_Ch3;
ELSE
    bTMR_LooperPress_L6_Degraded := TRUE; bTMR_LooperPress_L6_Fault := TRUE; rTMR_LooperPress_L6_Mid := rTMR_LooperPress_L6_Prev;
END_IF;
IF (rTMR_LooperPress_L6_Mid - rTMR_LooperPress_L6_Prev) > 15.0 THEN rTMR_LooperPress_L6_Mid := rTMR_LooperPress_L6_Prev + 15.0;
ELSIF (rTMR_LooperPress_L6_Mid - rTMR_LooperPress_L6_Prev) < -15.0 THEN rTMR_LooperPress_L6_Mid := rTMR_LooperPress_L6_Prev - 15.0; END_IF;
rTMR_LooperPress_L6_Prev := rTMR_LooperPress_L6_Mid;

(* ==================================================================================================== *)
(* SECTION 1.3: STAND MAIN DRIVE MOTOR TORQUE ESTIMATOR TRIADS (F1 THROUGH F7)                         *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F1 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F1_Ch1 - rStandTorque_F1_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F1_Ch1 := nDiscrepancyTimer_Torque_F1_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F1_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F1_Ch1 := nDiscrepancyTimer_Torque_F1_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F1_Ch2 - rStandTorque_F1_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F1_Ch2 := nDiscrepancyTimer_Torque_F1_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F1_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F1_Ch2 := nDiscrepancyTimer_Torque_F1_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F1_Ch3 - rStandTorque_F1_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F1_Ch3 := nDiscrepancyTimer_Torque_F1_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F1_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F1_Ch3 := nDiscrepancyTimer_Torque_F1_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F1_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F1_Ch1 > 35 AND nDiscrepancyTimer_Torque_F1_Ch3 > 35);
bTMR_StandTorque_F1_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F1_Ch1 > 35 AND nDiscrepancyTimer_Torque_F1_Ch2 > 35);
bTMR_StandTorque_F1_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F1_Ch2 > 35 AND nDiscrepancyTimer_Torque_F1_Ch3 > 35);
IF bTMR_StandTorque_F1_Ch1_OK AND bTMR_StandTorque_F1_Ch2_OK AND bTMR_StandTorque_F1_Ch3_OK THEN
    bTMR_StandTorque_F1_Degraded := FALSE; bTMR_StandTorque_F1_Fault := FALSE;
    IF (rStandTorque_F1_Ch1 >= rStandTorque_F1_Ch2 AND rStandTorque_F1_Ch1 <= rStandTorque_F1_Ch3) OR (rStandTorque_F1_Ch1 >= rStandTorque_F1_Ch3 AND rStandTorque_F1_Ch1 <= rStandTorque_F1_Ch2) THEN
        rTMR_StandTorque_F1_Mid := rStandTorque_F1_Ch1;
    ELSIF (rStandTorque_F1_Ch2 >= rStandTorque_F1_Ch1 AND rStandTorque_F1_Ch2 <= rStandTorque_F1_Ch3) OR (rStandTorque_F1_Ch2 >= rStandTorque_F1_Ch3 AND rStandTorque_F1_Ch2 <= rStandTorque_F1_Ch1) THEN
        rTMR_StandTorque_F1_Mid := rStandTorque_F1_Ch2;
    ELSE
        rTMR_StandTorque_F1_Mid := rStandTorque_F1_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F1_Ch1_OK AND bTMR_StandTorque_F1_Ch2_OK THEN
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := FALSE; rTMR_StandTorque_F1_Mid := 0.5 * (rStandTorque_F1_Ch1 + rStandTorque_F1_Ch2);
ELSIF bTMR_StandTorque_F1_Ch2_OK AND bTMR_StandTorque_F1_Ch3_OK THEN
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := FALSE; rTMR_StandTorque_F1_Mid := 0.5 * (rStandTorque_F1_Ch2 + rStandTorque_F1_Ch3);
ELSIF bTMR_StandTorque_F1_Ch1_OK AND bTMR_StandTorque_F1_Ch3_OK THEN
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := FALSE; rTMR_StandTorque_F1_Mid := 0.5 * (rStandTorque_F1_Ch1 + rStandTorque_F1_Ch3);
ELSIF bTMR_StandTorque_F1_Ch1_OK THEN
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := FALSE; rTMR_StandTorque_F1_Mid := rStandTorque_F1_Ch1;
ELSIF bTMR_StandTorque_F1_Ch2_OK THEN
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := FALSE; rTMR_StandTorque_F1_Mid := rStandTorque_F1_Ch2;
ELSIF bTMR_StandTorque_F1_Ch3_OK THEN
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := FALSE; rTMR_StandTorque_F1_Mid := rStandTorque_F1_Ch3;
ELSE
    bTMR_StandTorque_F1_Degraded := TRUE; bTMR_StandTorque_F1_Fault := TRUE; rTMR_StandTorque_F1_Mid := rTMR_StandTorque_F1_Prev;
END_IF;
IF (rTMR_StandTorque_F1_Mid - rTMR_StandTorque_F1_Prev) > 25.0 THEN rTMR_StandTorque_F1_Mid := rTMR_StandTorque_F1_Prev + 25.0;
ELSIF (rTMR_StandTorque_F1_Mid - rTMR_StandTorque_F1_Prev) < -25.0 THEN rTMR_StandTorque_F1_Mid := rTMR_StandTorque_F1_Prev - 25.0; END_IF;
rTMR_StandTorque_F1_Prev := rTMR_StandTorque_F1_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F2 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F2_Ch1 - rStandTorque_F2_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F2_Ch1 := nDiscrepancyTimer_Torque_F2_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F2_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F2_Ch1 := nDiscrepancyTimer_Torque_F2_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F2_Ch2 - rStandTorque_F2_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F2_Ch2 := nDiscrepancyTimer_Torque_F2_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F2_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F2_Ch2 := nDiscrepancyTimer_Torque_F2_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F2_Ch3 - rStandTorque_F2_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F2_Ch3 := nDiscrepancyTimer_Torque_F2_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F2_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F2_Ch3 := nDiscrepancyTimer_Torque_F2_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F2_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F2_Ch1 > 35 AND nDiscrepancyTimer_Torque_F2_Ch3 > 35);
bTMR_StandTorque_F2_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F2_Ch1 > 35 AND nDiscrepancyTimer_Torque_F2_Ch2 > 35);
bTMR_StandTorque_F2_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F2_Ch2 > 35 AND nDiscrepancyTimer_Torque_F2_Ch3 > 35);
IF bTMR_StandTorque_F2_Ch1_OK AND bTMR_StandTorque_F2_Ch2_OK AND bTMR_StandTorque_F2_Ch3_OK THEN
    bTMR_StandTorque_F2_Degraded := FALSE; bTMR_StandTorque_F2_Fault := FALSE;
    IF (rStandTorque_F2_Ch1 >= rStandTorque_F2_Ch2 AND rStandTorque_F2_Ch1 <= rStandTorque_F2_Ch3) OR (rStandTorque_F2_Ch1 >= rStandTorque_F2_Ch3 AND rStandTorque_F2_Ch1 <= rStandTorque_F2_Ch2) THEN
        rTMR_StandTorque_F2_Mid := rStandTorque_F2_Ch1;
    ELSIF (rStandTorque_F2_Ch2 >= rStandTorque_F2_Ch1 AND rStandTorque_F2_Ch2 <= rStandTorque_F2_Ch3) OR (rStandTorque_F2_Ch2 >= rStandTorque_F2_Ch3 AND rStandTorque_F2_Ch2 <= rStandTorque_F2_Ch1) THEN
        rTMR_StandTorque_F2_Mid := rStandTorque_F2_Ch2;
    ELSE
        rTMR_StandTorque_F2_Mid := rStandTorque_F2_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F2_Ch1_OK AND bTMR_StandTorque_F2_Ch2_OK THEN
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := FALSE; rTMR_StandTorque_F2_Mid := 0.5 * (rStandTorque_F2_Ch1 + rStandTorque_F2_Ch2);
ELSIF bTMR_StandTorque_F2_Ch2_OK AND bTMR_StandTorque_F2_Ch3_OK THEN
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := FALSE; rTMR_StandTorque_F2_Mid := 0.5 * (rStandTorque_F2_Ch2 + rStandTorque_F2_Ch3);
ELSIF bTMR_StandTorque_F2_Ch1_OK AND bTMR_StandTorque_F2_Ch3_OK THEN
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := FALSE; rTMR_StandTorque_F2_Mid := 0.5 * (rStandTorque_F2_Ch1 + rStandTorque_F2_Ch3);
ELSIF bTMR_StandTorque_F2_Ch1_OK THEN
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := FALSE; rTMR_StandTorque_F2_Mid := rStandTorque_F2_Ch1;
ELSIF bTMR_StandTorque_F2_Ch2_OK THEN
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := FALSE; rTMR_StandTorque_F2_Mid := rStandTorque_F2_Ch2;
ELSIF bTMR_StandTorque_F2_Ch3_OK THEN
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := FALSE; rTMR_StandTorque_F2_Mid := rStandTorque_F2_Ch3;
ELSE
    bTMR_StandTorque_F2_Degraded := TRUE; bTMR_StandTorque_F2_Fault := TRUE; rTMR_StandTorque_F2_Mid := rTMR_StandTorque_F2_Prev;
END_IF;
IF (rTMR_StandTorque_F2_Mid - rTMR_StandTorque_F2_Prev) > 25.0 THEN rTMR_StandTorque_F2_Mid := rTMR_StandTorque_F2_Prev + 25.0;
ELSIF (rTMR_StandTorque_F2_Mid - rTMR_StandTorque_F2_Prev) < -25.0 THEN rTMR_StandTorque_F2_Mid := rTMR_StandTorque_F2_Prev - 25.0; END_IF;
rTMR_StandTorque_F2_Prev := rTMR_StandTorque_F2_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F3 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F3_Ch1 - rStandTorque_F3_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F3_Ch1 := nDiscrepancyTimer_Torque_F3_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F3_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F3_Ch1 := nDiscrepancyTimer_Torque_F3_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F3_Ch2 - rStandTorque_F3_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F3_Ch2 := nDiscrepancyTimer_Torque_F3_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F3_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F3_Ch2 := nDiscrepancyTimer_Torque_F3_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F3_Ch3 - rStandTorque_F3_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F3_Ch3 := nDiscrepancyTimer_Torque_F3_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F3_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F3_Ch3 := nDiscrepancyTimer_Torque_F3_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F3_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F3_Ch1 > 35 AND nDiscrepancyTimer_Torque_F3_Ch3 > 35);
bTMR_StandTorque_F3_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F3_Ch1 > 35 AND nDiscrepancyTimer_Torque_F3_Ch2 > 35);
bTMR_StandTorque_F3_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F3_Ch2 > 35 AND nDiscrepancyTimer_Torque_F3_Ch3 > 35);
IF bTMR_StandTorque_F3_Ch1_OK AND bTMR_StandTorque_F3_Ch2_OK AND bTMR_StandTorque_F3_Ch3_OK THEN
    bTMR_StandTorque_F3_Degraded := FALSE; bTMR_StandTorque_F3_Fault := FALSE;
    IF (rStandTorque_F3_Ch1 >= rStandTorque_F3_Ch2 AND rStandTorque_F3_Ch1 <= rStandTorque_F3_Ch3) OR (rStandTorque_F3_Ch1 >= rStandTorque_F3_Ch3 AND rStandTorque_F3_Ch1 <= rStandTorque_F3_Ch2) THEN
        rTMR_StandTorque_F3_Mid := rStandTorque_F3_Ch1;
    ELSIF (rStandTorque_F3_Ch2 >= rStandTorque_F3_Ch1 AND rStandTorque_F3_Ch2 <= rStandTorque_F3_Ch3) OR (rStandTorque_F3_Ch2 >= rStandTorque_F3_Ch3 AND rStandTorque_F3_Ch2 <= rStandTorque_F3_Ch1) THEN
        rTMR_StandTorque_F3_Mid := rStandTorque_F3_Ch2;
    ELSE
        rTMR_StandTorque_F3_Mid := rStandTorque_F3_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F3_Ch1_OK AND bTMR_StandTorque_F3_Ch2_OK THEN
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := FALSE; rTMR_StandTorque_F3_Mid := 0.5 * (rStandTorque_F3_Ch1 + rStandTorque_F3_Ch2);
ELSIF bTMR_StandTorque_F3_Ch2_OK AND bTMR_StandTorque_F3_Ch3_OK THEN
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := FALSE; rTMR_StandTorque_F3_Mid := 0.5 * (rStandTorque_F3_Ch2 + rStandTorque_F3_Ch3);
ELSIF bTMR_StandTorque_F3_Ch1_OK AND bTMR_StandTorque_F3_Ch3_OK THEN
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := FALSE; rTMR_StandTorque_F3_Mid := 0.5 * (rStandTorque_F3_Ch1 + rStandTorque_F3_Ch3);
ELSIF bTMR_StandTorque_F3_Ch1_OK THEN
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := FALSE; rTMR_StandTorque_F3_Mid := rStandTorque_F3_Ch1;
ELSIF bTMR_StandTorque_F3_Ch2_OK THEN
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := FALSE; rTMR_StandTorque_F3_Mid := rStandTorque_F3_Ch2;
ELSIF bTMR_StandTorque_F3_Ch3_OK THEN
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := FALSE; rTMR_StandTorque_F3_Mid := rStandTorque_F3_Ch3;
ELSE
    bTMR_StandTorque_F3_Degraded := TRUE; bTMR_StandTorque_F3_Fault := TRUE; rTMR_StandTorque_F3_Mid := rTMR_StandTorque_F3_Prev;
END_IF;
IF (rTMR_StandTorque_F3_Mid - rTMR_StandTorque_F3_Prev) > 25.0 THEN rTMR_StandTorque_F3_Mid := rTMR_StandTorque_F3_Prev + 25.0;
ELSIF (rTMR_StandTorque_F3_Mid - rTMR_StandTorque_F3_Prev) < -25.0 THEN rTMR_StandTorque_F3_Mid := rTMR_StandTorque_F3_Prev - 25.0; END_IF;
rTMR_StandTorque_F3_Prev := rTMR_StandTorque_F3_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F4 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F4_Ch1 - rStandTorque_F4_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F4_Ch1 := nDiscrepancyTimer_Torque_F4_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F4_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F4_Ch1 := nDiscrepancyTimer_Torque_F4_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F4_Ch2 - rStandTorque_F4_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F4_Ch2 := nDiscrepancyTimer_Torque_F4_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F4_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F4_Ch2 := nDiscrepancyTimer_Torque_F4_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F4_Ch3 - rStandTorque_F4_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F4_Ch3 := nDiscrepancyTimer_Torque_F4_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F4_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F4_Ch3 := nDiscrepancyTimer_Torque_F4_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F4_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F4_Ch1 > 35 AND nDiscrepancyTimer_Torque_F4_Ch3 > 35);
bTMR_StandTorque_F4_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F4_Ch1 > 35 AND nDiscrepancyTimer_Torque_F4_Ch2 > 35);
bTMR_StandTorque_F4_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F4_Ch2 > 35 AND nDiscrepancyTimer_Torque_F4_Ch3 > 35);
IF bTMR_StandTorque_F4_Ch1_OK AND bTMR_StandTorque_F4_Ch2_OK AND bTMR_StandTorque_F4_Ch3_OK THEN
    bTMR_StandTorque_F4_Degraded := FALSE; bTMR_StandTorque_F4_Fault := FALSE;
    IF (rStandTorque_F4_Ch1 >= rStandTorque_F4_Ch2 AND rStandTorque_F4_Ch1 <= rStandTorque_F4_Ch3) OR (rStandTorque_F4_Ch1 >= rStandTorque_F4_Ch3 AND rStandTorque_F4_Ch1 <= rStandTorque_F4_Ch2) THEN
        rTMR_StandTorque_F4_Mid := rStandTorque_F4_Ch1;
    ELSIF (rStandTorque_F4_Ch2 >= rStandTorque_F4_Ch1 AND rStandTorque_F4_Ch2 <= rStandTorque_F4_Ch3) OR (rStandTorque_F4_Ch2 >= rStandTorque_F4_Ch3 AND rStandTorque_F4_Ch2 <= rStandTorque_F4_Ch1) THEN
        rTMR_StandTorque_F4_Mid := rStandTorque_F4_Ch2;
    ELSE
        rTMR_StandTorque_F4_Mid := rStandTorque_F4_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F4_Ch1_OK AND bTMR_StandTorque_F4_Ch2_OK THEN
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := FALSE; rTMR_StandTorque_F4_Mid := 0.5 * (rStandTorque_F4_Ch1 + rStandTorque_F4_Ch2);
ELSIF bTMR_StandTorque_F4_Ch2_OK AND bTMR_StandTorque_F4_Ch3_OK THEN
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := FALSE; rTMR_StandTorque_F4_Mid := 0.5 * (rStandTorque_F4_Ch2 + rStandTorque_F4_Ch3);
ELSIF bTMR_StandTorque_F4_Ch1_OK AND bTMR_StandTorque_F4_Ch3_OK THEN
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := FALSE; rTMR_StandTorque_F4_Mid := 0.5 * (rStandTorque_F4_Ch1 + rStandTorque_F4_Ch3);
ELSIF bTMR_StandTorque_F4_Ch1_OK THEN
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := FALSE; rTMR_StandTorque_F4_Mid := rStandTorque_F4_Ch1;
ELSIF bTMR_StandTorque_F4_Ch2_OK THEN
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := FALSE; rTMR_StandTorque_F4_Mid := rStandTorque_F4_Ch2;
ELSIF bTMR_StandTorque_F4_Ch3_OK THEN
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := FALSE; rTMR_StandTorque_F4_Mid := rStandTorque_F4_Ch3;
ELSE
    bTMR_StandTorque_F4_Degraded := TRUE; bTMR_StandTorque_F4_Fault := TRUE; rTMR_StandTorque_F4_Mid := rTMR_StandTorque_F4_Prev;
END_IF;
IF (rTMR_StandTorque_F4_Mid - rTMR_StandTorque_F4_Prev) > 25.0 THEN rTMR_StandTorque_F4_Mid := rTMR_StandTorque_F4_Prev + 25.0;
ELSIF (rTMR_StandTorque_F4_Mid - rTMR_StandTorque_F4_Prev) < -25.0 THEN rTMR_StandTorque_F4_Mid := rTMR_StandTorque_F4_Prev - 25.0; END_IF;
rTMR_StandTorque_F4_Prev := rTMR_StandTorque_F4_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F5 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F5_Ch1 - rStandTorque_F5_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F5_Ch1 := nDiscrepancyTimer_Torque_F5_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F5_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F5_Ch1 := nDiscrepancyTimer_Torque_F5_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F5_Ch2 - rStandTorque_F5_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F5_Ch2 := nDiscrepancyTimer_Torque_F5_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F5_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F5_Ch2 := nDiscrepancyTimer_Torque_F5_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F5_Ch3 - rStandTorque_F5_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F5_Ch3 := nDiscrepancyTimer_Torque_F5_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F5_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F5_Ch3 := nDiscrepancyTimer_Torque_F5_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F5_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F5_Ch1 > 35 AND nDiscrepancyTimer_Torque_F5_Ch3 > 35);
bTMR_StandTorque_F5_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F5_Ch1 > 35 AND nDiscrepancyTimer_Torque_F5_Ch2 > 35);
bTMR_StandTorque_F5_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F5_Ch2 > 35 AND nDiscrepancyTimer_Torque_F5_Ch3 > 35);
IF bTMR_StandTorque_F5_Ch1_OK AND bTMR_StandTorque_F5_Ch2_OK AND bTMR_StandTorque_F5_Ch3_OK THEN
    bTMR_StandTorque_F5_Degraded := FALSE; bTMR_StandTorque_F5_Fault := FALSE;
    IF (rStandTorque_F5_Ch1 >= rStandTorque_F5_Ch2 AND rStandTorque_F5_Ch1 <= rStandTorque_F5_Ch3) OR (rStandTorque_F5_Ch1 >= rStandTorque_F5_Ch3 AND rStandTorque_F5_Ch1 <= rStandTorque_F5_Ch2) THEN
        rTMR_StandTorque_F5_Mid := rStandTorque_F5_Ch1;
    ELSIF (rStandTorque_F5_Ch2 >= rStandTorque_F5_Ch1 AND rStandTorque_F5_Ch2 <= rStandTorque_F5_Ch3) OR (rStandTorque_F5_Ch2 >= rStandTorque_F5_Ch3 AND rStandTorque_F5_Ch2 <= rStandTorque_F5_Ch1) THEN
        rTMR_StandTorque_F5_Mid := rStandTorque_F5_Ch2;
    ELSE
        rTMR_StandTorque_F5_Mid := rStandTorque_F5_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F5_Ch1_OK AND bTMR_StandTorque_F5_Ch2_OK THEN
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := FALSE; rTMR_StandTorque_F5_Mid := 0.5 * (rStandTorque_F5_Ch1 + rStandTorque_F5_Ch2);
ELSIF bTMR_StandTorque_F5_Ch2_OK AND bTMR_StandTorque_F5_Ch3_OK THEN
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := FALSE; rTMR_StandTorque_F5_Mid := 0.5 * (rStandTorque_F5_Ch2 + rStandTorque_F5_Ch3);
ELSIF bTMR_StandTorque_F5_Ch1_OK AND bTMR_StandTorque_F5_Ch3_OK THEN
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := FALSE; rTMR_StandTorque_F5_Mid := 0.5 * (rStandTorque_F5_Ch1 + rStandTorque_F5_Ch3);
ELSIF bTMR_StandTorque_F5_Ch1_OK THEN
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := FALSE; rTMR_StandTorque_F5_Mid := rStandTorque_F5_Ch1;
ELSIF bTMR_StandTorque_F5_Ch2_OK THEN
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := FALSE; rTMR_StandTorque_F5_Mid := rStandTorque_F5_Ch2;
ELSIF bTMR_StandTorque_F5_Ch3_OK THEN
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := FALSE; rTMR_StandTorque_F5_Mid := rStandTorque_F5_Ch3;
ELSE
    bTMR_StandTorque_F5_Degraded := TRUE; bTMR_StandTorque_F5_Fault := TRUE; rTMR_StandTorque_F5_Mid := rTMR_StandTorque_F5_Prev;
END_IF;
IF (rTMR_StandTorque_F5_Mid - rTMR_StandTorque_F5_Prev) > 25.0 THEN rTMR_StandTorque_F5_Mid := rTMR_StandTorque_F5_Prev + 25.0;
ELSIF (rTMR_StandTorque_F5_Mid - rTMR_StandTorque_F5_Prev) < -25.0 THEN rTMR_StandTorque_F5_Mid := rTMR_StandTorque_F5_Prev - 25.0; END_IF;
rTMR_StandTorque_F5_Prev := rTMR_StandTorque_F5_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F6 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F6_Ch1 - rStandTorque_F6_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F6_Ch1 := nDiscrepancyTimer_Torque_F6_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F6_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F6_Ch1 := nDiscrepancyTimer_Torque_F6_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F6_Ch2 - rStandTorque_F6_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F6_Ch2 := nDiscrepancyTimer_Torque_F6_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F6_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F6_Ch2 := nDiscrepancyTimer_Torque_F6_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F6_Ch3 - rStandTorque_F6_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F6_Ch3 := nDiscrepancyTimer_Torque_F6_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F6_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F6_Ch3 := nDiscrepancyTimer_Torque_F6_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F6_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F6_Ch1 > 35 AND nDiscrepancyTimer_Torque_F6_Ch3 > 35);
bTMR_StandTorque_F6_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F6_Ch1 > 35 AND nDiscrepancyTimer_Torque_F6_Ch2 > 35);
bTMR_StandTorque_F6_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F6_Ch2 > 35 AND nDiscrepancyTimer_Torque_F6_Ch3 > 35);
IF bTMR_StandTorque_F6_Ch1_OK AND bTMR_StandTorque_F6_Ch2_OK AND bTMR_StandTorque_F6_Ch3_OK THEN
    bTMR_StandTorque_F6_Degraded := FALSE; bTMR_StandTorque_F6_Fault := FALSE;
    IF (rStandTorque_F6_Ch1 >= rStandTorque_F6_Ch2 AND rStandTorque_F6_Ch1 <= rStandTorque_F6_Ch3) OR (rStandTorque_F6_Ch1 >= rStandTorque_F6_Ch3 AND rStandTorque_F6_Ch1 <= rStandTorque_F6_Ch2) THEN
        rTMR_StandTorque_F6_Mid := rStandTorque_F6_Ch1;
    ELSIF (rStandTorque_F6_Ch2 >= rStandTorque_F6_Ch1 AND rStandTorque_F6_Ch2 <= rStandTorque_F6_Ch3) OR (rStandTorque_F6_Ch2 >= rStandTorque_F6_Ch3 AND rStandTorque_F6_Ch2 <= rStandTorque_F6_Ch1) THEN
        rTMR_StandTorque_F6_Mid := rStandTorque_F6_Ch2;
    ELSE
        rTMR_StandTorque_F6_Mid := rStandTorque_F6_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F6_Ch1_OK AND bTMR_StandTorque_F6_Ch2_OK THEN
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := FALSE; rTMR_StandTorque_F6_Mid := 0.5 * (rStandTorque_F6_Ch1 + rStandTorque_F6_Ch2);
ELSIF bTMR_StandTorque_F6_Ch2_OK AND bTMR_StandTorque_F6_Ch3_OK THEN
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := FALSE; rTMR_StandTorque_F6_Mid := 0.5 * (rStandTorque_F6_Ch2 + rStandTorque_F6_Ch3);
ELSIF bTMR_StandTorque_F6_Ch1_OK AND bTMR_StandTorque_F6_Ch3_OK THEN
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := FALSE; rTMR_StandTorque_F6_Mid := 0.5 * (rStandTorque_F6_Ch1 + rStandTorque_F6_Ch3);
ELSIF bTMR_StandTorque_F6_Ch1_OK THEN
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := FALSE; rTMR_StandTorque_F6_Mid := rStandTorque_F6_Ch1;
ELSIF bTMR_StandTorque_F6_Ch2_OK THEN
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := FALSE; rTMR_StandTorque_F6_Mid := rStandTorque_F6_Ch2;
ELSIF bTMR_StandTorque_F6_Ch3_OK THEN
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := FALSE; rTMR_StandTorque_F6_Mid := rStandTorque_F6_Ch3;
ELSE
    bTMR_StandTorque_F6_Degraded := TRUE; bTMR_StandTorque_F6_Fault := TRUE; rTMR_StandTorque_F6_Mid := rTMR_StandTorque_F6_Prev;
END_IF;
IF (rTMR_StandTorque_F6_Mid - rTMR_StandTorque_F6_Prev) > 25.0 THEN rTMR_StandTorque_F6_Mid := rTMR_StandTorque_F6_Prev + 25.0;
ELSIF (rTMR_StandTorque_F6_Mid - rTMR_StandTorque_F6_Prev) < -25.0 THEN rTMR_StandTorque_F6_Mid := rTMR_StandTorque_F6_Prev - 25.0; END_IF;
rTMR_StandTorque_F6_Prev := rTMR_StandTorque_F6_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F7 Main Drive Motor Torque [kN.m] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStandTorque_F7_Ch1 - rStandTorque_F7_Ch2) > 12.0 THEN nDiscrepancyTimer_Torque_F7_Ch1 := nDiscrepancyTimer_Torque_F7_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Torque_F7_Ch1 > 0 THEN nDiscrepancyTimer_Torque_F7_Ch1 := nDiscrepancyTimer_Torque_F7_Ch1 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F7_Ch2 - rStandTorque_F7_Ch3) > 12.0 THEN nDiscrepancyTimer_Torque_F7_Ch2 := nDiscrepancyTimer_Torque_F7_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Torque_F7_Ch2 > 0 THEN nDiscrepancyTimer_Torque_F7_Ch2 := nDiscrepancyTimer_Torque_F7_Ch2 - 1; END_IF; END_IF;
IF ABS(rStandTorque_F7_Ch3 - rStandTorque_F7_Ch1) > 12.0 THEN nDiscrepancyTimer_Torque_F7_Ch3 := nDiscrepancyTimer_Torque_F7_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Torque_F7_Ch3 > 0 THEN nDiscrepancyTimer_Torque_F7_Ch3 := nDiscrepancyTimer_Torque_F7_Ch3 - 1; END_IF; END_IF;
bTMR_StandTorque_F7_Ch1_OK := NOT (nDiscrepancyTimer_Torque_F7_Ch1 > 35 AND nDiscrepancyTimer_Torque_F7_Ch3 > 35);
bTMR_StandTorque_F7_Ch2_OK := NOT (nDiscrepancyTimer_Torque_F7_Ch1 > 35 AND nDiscrepancyTimer_Torque_F7_Ch2 > 35);
bTMR_StandTorque_F7_Ch3_OK := NOT (nDiscrepancyTimer_Torque_F7_Ch2 > 35 AND nDiscrepancyTimer_Torque_F7_Ch3 > 35);
IF bTMR_StandTorque_F7_Ch1_OK AND bTMR_StandTorque_F7_Ch2_OK AND bTMR_StandTorque_F7_Ch3_OK THEN
    bTMR_StandTorque_F7_Degraded := FALSE; bTMR_StandTorque_F7_Fault := FALSE;
    IF (rStandTorque_F7_Ch1 >= rStandTorque_F7_Ch2 AND rStandTorque_F7_Ch1 <= rStandTorque_F7_Ch3) OR (rStandTorque_F7_Ch1 >= rStandTorque_F7_Ch3 AND rStandTorque_F7_Ch1 <= rStandTorque_F7_Ch2) THEN
        rTMR_StandTorque_F7_Mid := rStandTorque_F7_Ch1;
    ELSIF (rStandTorque_F7_Ch2 >= rStandTorque_F7_Ch1 AND rStandTorque_F7_Ch2 <= rStandTorque_F7_Ch3) OR (rStandTorque_F7_Ch2 >= rStandTorque_F7_Ch3 AND rStandTorque_F7_Ch2 <= rStandTorque_F7_Ch1) THEN
        rTMR_StandTorque_F7_Mid := rStandTorque_F7_Ch2;
    ELSE
        rTMR_StandTorque_F7_Mid := rStandTorque_F7_Ch3;
    END_IF;
ELSIF bTMR_StandTorque_F7_Ch1_OK AND bTMR_StandTorque_F7_Ch2_OK THEN
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := FALSE; rTMR_StandTorque_F7_Mid := 0.5 * (rStandTorque_F7_Ch1 + rStandTorque_F7_Ch2);
ELSIF bTMR_StandTorque_F7_Ch2_OK AND bTMR_StandTorque_F7_Ch3_OK THEN
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := FALSE; rTMR_StandTorque_F7_Mid := 0.5 * (rStandTorque_F7_Ch2 + rStandTorque_F7_Ch3);
ELSIF bTMR_StandTorque_F7_Ch1_OK AND bTMR_StandTorque_F7_Ch3_OK THEN
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := FALSE; rTMR_StandTorque_F7_Mid := 0.5 * (rStandTorque_F7_Ch1 + rStandTorque_F7_Ch3);
ELSIF bTMR_StandTorque_F7_Ch1_OK THEN
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := FALSE; rTMR_StandTorque_F7_Mid := rStandTorque_F7_Ch1;
ELSIF bTMR_StandTorque_F7_Ch2_OK THEN
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := FALSE; rTMR_StandTorque_F7_Mid := rStandTorque_F7_Ch2;
ELSIF bTMR_StandTorque_F7_Ch3_OK THEN
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := FALSE; rTMR_StandTorque_F7_Mid := rStandTorque_F7_Ch3;
ELSE
    bTMR_StandTorque_F7_Degraded := TRUE; bTMR_StandTorque_F7_Fault := TRUE; rTMR_StandTorque_F7_Mid := rTMR_StandTorque_F7_Prev;
END_IF;
IF (rTMR_StandTorque_F7_Mid - rTMR_StandTorque_F7_Prev) > 25.0 THEN rTMR_StandTorque_F7_Mid := rTMR_StandTorque_F7_Prev + 25.0;
ELSIF (rTMR_StandTorque_F7_Mid - rTMR_StandTorque_F7_Prev) < -25.0 THEN rTMR_StandTorque_F7_Mid := rTMR_StandTorque_F7_Prev - 25.0; END_IF;
rTMR_StandTorque_F7_Prev := rTMR_StandTorque_F7_Mid;

(* ==================================================================================================== *)
(* SECTION 1.4: INTER-STAND STRIP OPTICAL PYROMETER TEMPERATURE TRIADS (Z1 THROUGH Z6)                 *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Zone Z1 Strip Optical Pyrometer Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStripTemp_Z1_Ch1 - rStripTemp_Z1_Ch2) > 15.0 THEN nDiscrepancyTimer_Temp_Z1_Ch1 := nDiscrepancyTimer_Temp_Z1_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z1_Ch1 > 0 THEN nDiscrepancyTimer_Temp_Z1_Ch1 := nDiscrepancyTimer_Temp_Z1_Ch1 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z1_Ch2 - rStripTemp_Z1_Ch3) > 15.0 THEN nDiscrepancyTimer_Temp_Z1_Ch2 := nDiscrepancyTimer_Temp_Z1_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z1_Ch2 > 0 THEN nDiscrepancyTimer_Temp_Z1_Ch2 := nDiscrepancyTimer_Temp_Z1_Ch2 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z1_Ch3 - rStripTemp_Z1_Ch1) > 15.0 THEN nDiscrepancyTimer_Temp_Z1_Ch3 := nDiscrepancyTimer_Temp_Z1_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z1_Ch3 > 0 THEN nDiscrepancyTimer_Temp_Z1_Ch3 := nDiscrepancyTimer_Temp_Z1_Ch3 - 1; END_IF; END_IF;
bTMR_StripTemp_Z1_Ch1_OK := NOT (nDiscrepancyTimer_Temp_Z1_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z1_Ch3 > 40);
bTMR_StripTemp_Z1_Ch2_OK := NOT (nDiscrepancyTimer_Temp_Z1_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z1_Ch2 > 40);
bTMR_StripTemp_Z1_Ch3_OK := NOT (nDiscrepancyTimer_Temp_Z1_Ch2 > 40 AND nDiscrepancyTimer_Temp_Z1_Ch3 > 40);
IF bTMR_StripTemp_Z1_Ch1_OK AND bTMR_StripTemp_Z1_Ch2_OK AND bTMR_StripTemp_Z1_Ch3_OK THEN
    bTMR_StripTemp_Z1_Degraded := FALSE; bTMR_StripTemp_Z1_Fault := FALSE;
    IF (rStripTemp_Z1_Ch1 >= rStripTemp_Z1_Ch2 AND rStripTemp_Z1_Ch1 <= rStripTemp_Z1_Ch3) OR (rStripTemp_Z1_Ch1 >= rStripTemp_Z1_Ch3 AND rStripTemp_Z1_Ch1 <= rStripTemp_Z1_Ch2) THEN
        rTMR_StripTemp_Z1_Mid := rStripTemp_Z1_Ch1;
    ELSIF (rStripTemp_Z1_Ch2 >= rStripTemp_Z1_Ch1 AND rStripTemp_Z1_Ch2 <= rStripTemp_Z1_Ch3) OR (rStripTemp_Z1_Ch2 >= rStripTemp_Z1_Ch3 AND rStripTemp_Z1_Ch2 <= rStripTemp_Z1_Ch1) THEN
        rTMR_StripTemp_Z1_Mid := rStripTemp_Z1_Ch2;
    ELSE
        rTMR_StripTemp_Z1_Mid := rStripTemp_Z1_Ch3;
    END_IF;
ELSIF bTMR_StripTemp_Z1_Ch1_OK AND bTMR_StripTemp_Z1_Ch2_OK THEN
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := FALSE; rTMR_StripTemp_Z1_Mid := 0.5 * (rStripTemp_Z1_Ch1 + rStripTemp_Z1_Ch2);
ELSIF bTMR_StripTemp_Z1_Ch2_OK AND bTMR_StripTemp_Z1_Ch3_OK THEN
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := FALSE; rTMR_StripTemp_Z1_Mid := 0.5 * (rStripTemp_Z1_Ch2 + rStripTemp_Z1_Ch3);
ELSIF bTMR_StripTemp_Z1_Ch1_OK AND bTMR_StripTemp_Z1_Ch3_OK THEN
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := FALSE; rTMR_StripTemp_Z1_Mid := 0.5 * (rStripTemp_Z1_Ch1 + rStripTemp_Z1_Ch3);
ELSIF bTMR_StripTemp_Z1_Ch1_OK THEN
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := FALSE; rTMR_StripTemp_Z1_Mid := rStripTemp_Z1_Ch1;
ELSIF bTMR_StripTemp_Z1_Ch2_OK THEN
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := FALSE; rTMR_StripTemp_Z1_Mid := rStripTemp_Z1_Ch2;
ELSIF bTMR_StripTemp_Z1_Ch3_OK THEN
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := FALSE; rTMR_StripTemp_Z1_Mid := rStripTemp_Z1_Ch3;
ELSE
    bTMR_StripTemp_Z1_Degraded := TRUE; bTMR_StripTemp_Z1_Fault := TRUE; rTMR_StripTemp_Z1_Mid := rTMR_StripTemp_Z1_Prev;
END_IF;
IF (rTMR_StripTemp_Z1_Mid - rTMR_StripTemp_Z1_Prev) > 30.0 THEN rTMR_StripTemp_Z1_Mid := rTMR_StripTemp_Z1_Prev + 30.0;
ELSIF (rTMR_StripTemp_Z1_Mid - rTMR_StripTemp_Z1_Prev) < -30.0 THEN rTMR_StripTemp_Z1_Mid := rTMR_StripTemp_Z1_Prev - 30.0; END_IF;
rTMR_StripTemp_Z1_Prev := rTMR_StripTemp_Z1_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Zone Z2 Strip Optical Pyrometer Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStripTemp_Z2_Ch1 - rStripTemp_Z2_Ch2) > 15.0 THEN nDiscrepancyTimer_Temp_Z2_Ch1 := nDiscrepancyTimer_Temp_Z2_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z2_Ch1 > 0 THEN nDiscrepancyTimer_Temp_Z2_Ch1 := nDiscrepancyTimer_Temp_Z2_Ch1 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z2_Ch2 - rStripTemp_Z2_Ch3) > 15.0 THEN nDiscrepancyTimer_Temp_Z2_Ch2 := nDiscrepancyTimer_Temp_Z2_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z2_Ch2 > 0 THEN nDiscrepancyTimer_Temp_Z2_Ch2 := nDiscrepancyTimer_Temp_Z2_Ch2 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z2_Ch3 - rStripTemp_Z2_Ch1) > 15.0 THEN nDiscrepancyTimer_Temp_Z2_Ch3 := nDiscrepancyTimer_Temp_Z2_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z2_Ch3 > 0 THEN nDiscrepancyTimer_Temp_Z2_Ch3 := nDiscrepancyTimer_Temp_Z2_Ch3 - 1; END_IF; END_IF;
bTMR_StripTemp_Z2_Ch1_OK := NOT (nDiscrepancyTimer_Temp_Z2_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z2_Ch3 > 40);
bTMR_StripTemp_Z2_Ch2_OK := NOT (nDiscrepancyTimer_Temp_Z2_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z2_Ch2 > 40);
bTMR_StripTemp_Z2_Ch3_OK := NOT (nDiscrepancyTimer_Temp_Z2_Ch2 > 40 AND nDiscrepancyTimer_Temp_Z2_Ch3 > 40);
IF bTMR_StripTemp_Z2_Ch1_OK AND bTMR_StripTemp_Z2_Ch2_OK AND bTMR_StripTemp_Z2_Ch3_OK THEN
    bTMR_StripTemp_Z2_Degraded := FALSE; bTMR_StripTemp_Z2_Fault := FALSE;
    IF (rStripTemp_Z2_Ch1 >= rStripTemp_Z2_Ch2 AND rStripTemp_Z2_Ch1 <= rStripTemp_Z2_Ch3) OR (rStripTemp_Z2_Ch1 >= rStripTemp_Z2_Ch3 AND rStripTemp_Z2_Ch1 <= rStripTemp_Z2_Ch2) THEN
        rTMR_StripTemp_Z2_Mid := rStripTemp_Z2_Ch1;
    ELSIF (rStripTemp_Z2_Ch2 >= rStripTemp_Z2_Ch1 AND rStripTemp_Z2_Ch2 <= rStripTemp_Z2_Ch3) OR (rStripTemp_Z2_Ch2 >= rStripTemp_Z2_Ch3 AND rStripTemp_Z2_Ch2 <= rStripTemp_Z2_Ch1) THEN
        rTMR_StripTemp_Z2_Mid := rStripTemp_Z2_Ch2;
    ELSE
        rTMR_StripTemp_Z2_Mid := rStripTemp_Z2_Ch3;
    END_IF;
ELSIF bTMR_StripTemp_Z2_Ch1_OK AND bTMR_StripTemp_Z2_Ch2_OK THEN
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := FALSE; rTMR_StripTemp_Z2_Mid := 0.5 * (rStripTemp_Z2_Ch1 + rStripTemp_Z2_Ch2);
ELSIF bTMR_StripTemp_Z2_Ch2_OK AND bTMR_StripTemp_Z2_Ch3_OK THEN
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := FALSE; rTMR_StripTemp_Z2_Mid := 0.5 * (rStripTemp_Z2_Ch2 + rStripTemp_Z2_Ch3);
ELSIF bTMR_StripTemp_Z2_Ch1_OK AND bTMR_StripTemp_Z2_Ch3_OK THEN
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := FALSE; rTMR_StripTemp_Z2_Mid := 0.5 * (rStripTemp_Z2_Ch1 + rStripTemp_Z2_Ch3);
ELSIF bTMR_StripTemp_Z2_Ch1_OK THEN
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := FALSE; rTMR_StripTemp_Z2_Mid := rStripTemp_Z2_Ch1;
ELSIF bTMR_StripTemp_Z2_Ch2_OK THEN
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := FALSE; rTMR_StripTemp_Z2_Mid := rStripTemp_Z2_Ch2;
ELSIF bTMR_StripTemp_Z2_Ch3_OK THEN
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := FALSE; rTMR_StripTemp_Z2_Mid := rStripTemp_Z2_Ch3;
ELSE
    bTMR_StripTemp_Z2_Degraded := TRUE; bTMR_StripTemp_Z2_Fault := TRUE; rTMR_StripTemp_Z2_Mid := rTMR_StripTemp_Z2_Prev;
END_IF;
IF (rTMR_StripTemp_Z2_Mid - rTMR_StripTemp_Z2_Prev) > 30.0 THEN rTMR_StripTemp_Z2_Mid := rTMR_StripTemp_Z2_Prev + 30.0;
ELSIF (rTMR_StripTemp_Z2_Mid - rTMR_StripTemp_Z2_Prev) < -30.0 THEN rTMR_StripTemp_Z2_Mid := rTMR_StripTemp_Z2_Prev - 30.0; END_IF;
rTMR_StripTemp_Z2_Prev := rTMR_StripTemp_Z2_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Zone Z3 Strip Optical Pyrometer Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStripTemp_Z3_Ch1 - rStripTemp_Z3_Ch2) > 15.0 THEN nDiscrepancyTimer_Temp_Z3_Ch1 := nDiscrepancyTimer_Temp_Z3_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z3_Ch1 > 0 THEN nDiscrepancyTimer_Temp_Z3_Ch1 := nDiscrepancyTimer_Temp_Z3_Ch1 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z3_Ch2 - rStripTemp_Z3_Ch3) > 15.0 THEN nDiscrepancyTimer_Temp_Z3_Ch2 := nDiscrepancyTimer_Temp_Z3_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z3_Ch2 > 0 THEN nDiscrepancyTimer_Temp_Z3_Ch2 := nDiscrepancyTimer_Temp_Z3_Ch2 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z3_Ch3 - rStripTemp_Z3_Ch1) > 15.0 THEN nDiscrepancyTimer_Temp_Z3_Ch3 := nDiscrepancyTimer_Temp_Z3_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z3_Ch3 > 0 THEN nDiscrepancyTimer_Temp_Z3_Ch3 := nDiscrepancyTimer_Temp_Z3_Ch3 - 1; END_IF; END_IF;
bTMR_StripTemp_Z3_Ch1_OK := NOT (nDiscrepancyTimer_Temp_Z3_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z3_Ch3 > 40);
bTMR_StripTemp_Z3_Ch2_OK := NOT (nDiscrepancyTimer_Temp_Z3_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z3_Ch2 > 40);
bTMR_StripTemp_Z3_Ch3_OK := NOT (nDiscrepancyTimer_Temp_Z3_Ch2 > 40 AND nDiscrepancyTimer_Temp_Z3_Ch3 > 40);
IF bTMR_StripTemp_Z3_Ch1_OK AND bTMR_StripTemp_Z3_Ch2_OK AND bTMR_StripTemp_Z3_Ch3_OK THEN
    bTMR_StripTemp_Z3_Degraded := FALSE; bTMR_StripTemp_Z3_Fault := FALSE;
    IF (rStripTemp_Z3_Ch1 >= rStripTemp_Z3_Ch2 AND rStripTemp_Z3_Ch1 <= rStripTemp_Z3_Ch3) OR (rStripTemp_Z3_Ch1 >= rStripTemp_Z3_Ch3 AND rStripTemp_Z3_Ch1 <= rStripTemp_Z3_Ch2) THEN
        rTMR_StripTemp_Z3_Mid := rStripTemp_Z3_Ch1;
    ELSIF (rStripTemp_Z3_Ch2 >= rStripTemp_Z3_Ch1 AND rStripTemp_Z3_Ch2 <= rStripTemp_Z3_Ch3) OR (rStripTemp_Z3_Ch2 >= rStripTemp_Z3_Ch3 AND rStripTemp_Z3_Ch2 <= rStripTemp_Z3_Ch1) THEN
        rTMR_StripTemp_Z3_Mid := rStripTemp_Z3_Ch2;
    ELSE
        rTMR_StripTemp_Z3_Mid := rStripTemp_Z3_Ch3;
    END_IF;
ELSIF bTMR_StripTemp_Z3_Ch1_OK AND bTMR_StripTemp_Z3_Ch2_OK THEN
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := FALSE; rTMR_StripTemp_Z3_Mid := 0.5 * (rStripTemp_Z3_Ch1 + rStripTemp_Z3_Ch2);
ELSIF bTMR_StripTemp_Z3_Ch2_OK AND bTMR_StripTemp_Z3_Ch3_OK THEN
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := FALSE; rTMR_StripTemp_Z3_Mid := 0.5 * (rStripTemp_Z3_Ch2 + rStripTemp_Z3_Ch3);
ELSIF bTMR_StripTemp_Z3_Ch1_OK AND bTMR_StripTemp_Z3_Ch3_OK THEN
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := FALSE; rTMR_StripTemp_Z3_Mid := 0.5 * (rStripTemp_Z3_Ch1 + rStripTemp_Z3_Ch3);
ELSIF bTMR_StripTemp_Z3_Ch1_OK THEN
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := FALSE; rTMR_StripTemp_Z3_Mid := rStripTemp_Z3_Ch1;
ELSIF bTMR_StripTemp_Z3_Ch2_OK THEN
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := FALSE; rTMR_StripTemp_Z3_Mid := rStripTemp_Z3_Ch2;
ELSIF bTMR_StripTemp_Z3_Ch3_OK THEN
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := FALSE; rTMR_StripTemp_Z3_Mid := rStripTemp_Z3_Ch3;
ELSE
    bTMR_StripTemp_Z3_Degraded := TRUE; bTMR_StripTemp_Z3_Fault := TRUE; rTMR_StripTemp_Z3_Mid := rTMR_StripTemp_Z3_Prev;
END_IF;
IF (rTMR_StripTemp_Z3_Mid - rTMR_StripTemp_Z3_Prev) > 30.0 THEN rTMR_StripTemp_Z3_Mid := rTMR_StripTemp_Z3_Prev + 30.0;
ELSIF (rTMR_StripTemp_Z3_Mid - rTMR_StripTemp_Z3_Prev) < -30.0 THEN rTMR_StripTemp_Z3_Mid := rTMR_StripTemp_Z3_Prev - 30.0; END_IF;
rTMR_StripTemp_Z3_Prev := rTMR_StripTemp_Z3_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Zone Z4 Strip Optical Pyrometer Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStripTemp_Z4_Ch1 - rStripTemp_Z4_Ch2) > 15.0 THEN nDiscrepancyTimer_Temp_Z4_Ch1 := nDiscrepancyTimer_Temp_Z4_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z4_Ch1 > 0 THEN nDiscrepancyTimer_Temp_Z4_Ch1 := nDiscrepancyTimer_Temp_Z4_Ch1 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z4_Ch2 - rStripTemp_Z4_Ch3) > 15.0 THEN nDiscrepancyTimer_Temp_Z4_Ch2 := nDiscrepancyTimer_Temp_Z4_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z4_Ch2 > 0 THEN nDiscrepancyTimer_Temp_Z4_Ch2 := nDiscrepancyTimer_Temp_Z4_Ch2 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z4_Ch3 - rStripTemp_Z4_Ch1) > 15.0 THEN nDiscrepancyTimer_Temp_Z4_Ch3 := nDiscrepancyTimer_Temp_Z4_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z4_Ch3 > 0 THEN nDiscrepancyTimer_Temp_Z4_Ch3 := nDiscrepancyTimer_Temp_Z4_Ch3 - 1; END_IF; END_IF;
bTMR_StripTemp_Z4_Ch1_OK := NOT (nDiscrepancyTimer_Temp_Z4_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z4_Ch3 > 40);
bTMR_StripTemp_Z4_Ch2_OK := NOT (nDiscrepancyTimer_Temp_Z4_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z4_Ch2 > 40);
bTMR_StripTemp_Z4_Ch3_OK := NOT (nDiscrepancyTimer_Temp_Z4_Ch2 > 40 AND nDiscrepancyTimer_Temp_Z4_Ch3 > 40);
IF bTMR_StripTemp_Z4_Ch1_OK AND bTMR_StripTemp_Z4_Ch2_OK AND bTMR_StripTemp_Z4_Ch3_OK THEN
    bTMR_StripTemp_Z4_Degraded := FALSE; bTMR_StripTemp_Z4_Fault := FALSE;
    IF (rStripTemp_Z4_Ch1 >= rStripTemp_Z4_Ch2 AND rStripTemp_Z4_Ch1 <= rStripTemp_Z4_Ch3) OR (rStripTemp_Z4_Ch1 >= rStripTemp_Z4_Ch3 AND rStripTemp_Z4_Ch1 <= rStripTemp_Z4_Ch2) THEN
        rTMR_StripTemp_Z4_Mid := rStripTemp_Z4_Ch1;
    ELSIF (rStripTemp_Z4_Ch2 >= rStripTemp_Z4_Ch1 AND rStripTemp_Z4_Ch2 <= rStripTemp_Z4_Ch3) OR (rStripTemp_Z4_Ch2 >= rStripTemp_Z4_Ch3 AND rStripTemp_Z4_Ch2 <= rStripTemp_Z4_Ch1) THEN
        rTMR_StripTemp_Z4_Mid := rStripTemp_Z4_Ch2;
    ELSE
        rTMR_StripTemp_Z4_Mid := rStripTemp_Z4_Ch3;
    END_IF;
ELSIF bTMR_StripTemp_Z4_Ch1_OK AND bTMR_StripTemp_Z4_Ch2_OK THEN
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := FALSE; rTMR_StripTemp_Z4_Mid := 0.5 * (rStripTemp_Z4_Ch1 + rStripTemp_Z4_Ch2);
ELSIF bTMR_StripTemp_Z4_Ch2_OK AND bTMR_StripTemp_Z4_Ch3_OK THEN
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := FALSE; rTMR_StripTemp_Z4_Mid := 0.5 * (rStripTemp_Z4_Ch2 + rStripTemp_Z4_Ch3);
ELSIF bTMR_StripTemp_Z4_Ch1_OK AND bTMR_StripTemp_Z4_Ch3_OK THEN
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := FALSE; rTMR_StripTemp_Z4_Mid := 0.5 * (rStripTemp_Z4_Ch1 + rStripTemp_Z4_Ch3);
ELSIF bTMR_StripTemp_Z4_Ch1_OK THEN
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := FALSE; rTMR_StripTemp_Z4_Mid := rStripTemp_Z4_Ch1;
ELSIF bTMR_StripTemp_Z4_Ch2_OK THEN
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := FALSE; rTMR_StripTemp_Z4_Mid := rStripTemp_Z4_Ch2;
ELSIF bTMR_StripTemp_Z4_Ch3_OK THEN
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := FALSE; rTMR_StripTemp_Z4_Mid := rStripTemp_Z4_Ch3;
ELSE
    bTMR_StripTemp_Z4_Degraded := TRUE; bTMR_StripTemp_Z4_Fault := TRUE; rTMR_StripTemp_Z4_Mid := rTMR_StripTemp_Z4_Prev;
END_IF;
IF (rTMR_StripTemp_Z4_Mid - rTMR_StripTemp_Z4_Prev) > 30.0 THEN rTMR_StripTemp_Z4_Mid := rTMR_StripTemp_Z4_Prev + 30.0;
ELSIF (rTMR_StripTemp_Z4_Mid - rTMR_StripTemp_Z4_Prev) < -30.0 THEN rTMR_StripTemp_Z4_Mid := rTMR_StripTemp_Z4_Prev - 30.0; END_IF;
rTMR_StripTemp_Z4_Prev := rTMR_StripTemp_Z4_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Zone Z5 Strip Optical Pyrometer Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStripTemp_Z5_Ch1 - rStripTemp_Z5_Ch2) > 15.0 THEN nDiscrepancyTimer_Temp_Z5_Ch1 := nDiscrepancyTimer_Temp_Z5_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z5_Ch1 > 0 THEN nDiscrepancyTimer_Temp_Z5_Ch1 := nDiscrepancyTimer_Temp_Z5_Ch1 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z5_Ch2 - rStripTemp_Z5_Ch3) > 15.0 THEN nDiscrepancyTimer_Temp_Z5_Ch2 := nDiscrepancyTimer_Temp_Z5_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z5_Ch2 > 0 THEN nDiscrepancyTimer_Temp_Z5_Ch2 := nDiscrepancyTimer_Temp_Z5_Ch2 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z5_Ch3 - rStripTemp_Z5_Ch1) > 15.0 THEN nDiscrepancyTimer_Temp_Z5_Ch3 := nDiscrepancyTimer_Temp_Z5_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z5_Ch3 > 0 THEN nDiscrepancyTimer_Temp_Z5_Ch3 := nDiscrepancyTimer_Temp_Z5_Ch3 - 1; END_IF; END_IF;
bTMR_StripTemp_Z5_Ch1_OK := NOT (nDiscrepancyTimer_Temp_Z5_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z5_Ch3 > 40);
bTMR_StripTemp_Z5_Ch2_OK := NOT (nDiscrepancyTimer_Temp_Z5_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z5_Ch2 > 40);
bTMR_StripTemp_Z5_Ch3_OK := NOT (nDiscrepancyTimer_Temp_Z5_Ch2 > 40 AND nDiscrepancyTimer_Temp_Z5_Ch3 > 40);
IF bTMR_StripTemp_Z5_Ch1_OK AND bTMR_StripTemp_Z5_Ch2_OK AND bTMR_StripTemp_Z5_Ch3_OK THEN
    bTMR_StripTemp_Z5_Degraded := FALSE; bTMR_StripTemp_Z5_Fault := FALSE;
    IF (rStripTemp_Z5_Ch1 >= rStripTemp_Z5_Ch2 AND rStripTemp_Z5_Ch1 <= rStripTemp_Z5_Ch3) OR (rStripTemp_Z5_Ch1 >= rStripTemp_Z5_Ch3 AND rStripTemp_Z5_Ch1 <= rStripTemp_Z5_Ch2) THEN
        rTMR_StripTemp_Z5_Mid := rStripTemp_Z5_Ch1;
    ELSIF (rStripTemp_Z5_Ch2 >= rStripTemp_Z5_Ch1 AND rStripTemp_Z5_Ch2 <= rStripTemp_Z5_Ch3) OR (rStripTemp_Z5_Ch2 >= rStripTemp_Z5_Ch3 AND rStripTemp_Z5_Ch2 <= rStripTemp_Z5_Ch1) THEN
        rTMR_StripTemp_Z5_Mid := rStripTemp_Z5_Ch2;
    ELSE
        rTMR_StripTemp_Z5_Mid := rStripTemp_Z5_Ch3;
    END_IF;
ELSIF bTMR_StripTemp_Z5_Ch1_OK AND bTMR_StripTemp_Z5_Ch2_OK THEN
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := FALSE; rTMR_StripTemp_Z5_Mid := 0.5 * (rStripTemp_Z5_Ch1 + rStripTemp_Z5_Ch2);
ELSIF bTMR_StripTemp_Z5_Ch2_OK AND bTMR_StripTemp_Z5_Ch3_OK THEN
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := FALSE; rTMR_StripTemp_Z5_Mid := 0.5 * (rStripTemp_Z5_Ch2 + rStripTemp_Z5_Ch3);
ELSIF bTMR_StripTemp_Z5_Ch1_OK AND bTMR_StripTemp_Z5_Ch3_OK THEN
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := FALSE; rTMR_StripTemp_Z5_Mid := 0.5 * (rStripTemp_Z5_Ch1 + rStripTemp_Z5_Ch3);
ELSIF bTMR_StripTemp_Z5_Ch1_OK THEN
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := FALSE; rTMR_StripTemp_Z5_Mid := rStripTemp_Z5_Ch1;
ELSIF bTMR_StripTemp_Z5_Ch2_OK THEN
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := FALSE; rTMR_StripTemp_Z5_Mid := rStripTemp_Z5_Ch2;
ELSIF bTMR_StripTemp_Z5_Ch3_OK THEN
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := FALSE; rTMR_StripTemp_Z5_Mid := rStripTemp_Z5_Ch3;
ELSE
    bTMR_StripTemp_Z5_Degraded := TRUE; bTMR_StripTemp_Z5_Fault := TRUE; rTMR_StripTemp_Z5_Mid := rTMR_StripTemp_Z5_Prev;
END_IF;
IF (rTMR_StripTemp_Z5_Mid - rTMR_StripTemp_Z5_Prev) > 30.0 THEN rTMR_StripTemp_Z5_Mid := rTMR_StripTemp_Z5_Prev + 30.0;
ELSIF (rTMR_StripTemp_Z5_Mid - rTMR_StripTemp_Z5_Prev) < -30.0 THEN rTMR_StripTemp_Z5_Mid := rTMR_StripTemp_Z5_Prev - 30.0; END_IF;
rTMR_StripTemp_Z5_Prev := rTMR_StripTemp_Z5_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Zone Z6 Strip Optical Pyrometer Temperature [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rStripTemp_Z6_Ch1 - rStripTemp_Z6_Ch2) > 15.0 THEN nDiscrepancyTimer_Temp_Z6_Ch1 := nDiscrepancyTimer_Temp_Z6_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z6_Ch1 > 0 THEN nDiscrepancyTimer_Temp_Z6_Ch1 := nDiscrepancyTimer_Temp_Z6_Ch1 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z6_Ch2 - rStripTemp_Z6_Ch3) > 15.0 THEN nDiscrepancyTimer_Temp_Z6_Ch2 := nDiscrepancyTimer_Temp_Z6_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z6_Ch2 > 0 THEN nDiscrepancyTimer_Temp_Z6_Ch2 := nDiscrepancyTimer_Temp_Z6_Ch2 - 1; END_IF; END_IF;
IF ABS(rStripTemp_Z6_Ch3 - rStripTemp_Z6_Ch1) > 15.0 THEN nDiscrepancyTimer_Temp_Z6_Ch3 := nDiscrepancyTimer_Temp_Z6_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Temp_Z6_Ch3 > 0 THEN nDiscrepancyTimer_Temp_Z6_Ch3 := nDiscrepancyTimer_Temp_Z6_Ch3 - 1; END_IF; END_IF;
bTMR_StripTemp_Z6_Ch1_OK := NOT (nDiscrepancyTimer_Temp_Z6_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z6_Ch3 > 40);
bTMR_StripTemp_Z6_Ch2_OK := NOT (nDiscrepancyTimer_Temp_Z6_Ch1 > 40 AND nDiscrepancyTimer_Temp_Z6_Ch2 > 40);
bTMR_StripTemp_Z6_Ch3_OK := NOT (nDiscrepancyTimer_Temp_Z6_Ch2 > 40 AND nDiscrepancyTimer_Temp_Z6_Ch3 > 40);
IF bTMR_StripTemp_Z6_Ch1_OK AND bTMR_StripTemp_Z6_Ch2_OK AND bTMR_StripTemp_Z6_Ch3_OK THEN
    bTMR_StripTemp_Z6_Degraded := FALSE; bTMR_StripTemp_Z6_Fault := FALSE;
    IF (rStripTemp_Z6_Ch1 >= rStripTemp_Z6_Ch2 AND rStripTemp_Z6_Ch1 <= rStripTemp_Z6_Ch3) OR (rStripTemp_Z6_Ch1 >= rStripTemp_Z6_Ch3 AND rStripTemp_Z6_Ch1 <= rStripTemp_Z6_Ch2) THEN
        rTMR_StripTemp_Z6_Mid := rStripTemp_Z6_Ch1;
    ELSIF (rStripTemp_Z6_Ch2 >= rStripTemp_Z6_Ch1 AND rStripTemp_Z6_Ch2 <= rStripTemp_Z6_Ch3) OR (rStripTemp_Z6_Ch2 >= rStripTemp_Z6_Ch3 AND rStripTemp_Z6_Ch2 <= rStripTemp_Z6_Ch1) THEN
        rTMR_StripTemp_Z6_Mid := rStripTemp_Z6_Ch2;
    ELSE
        rTMR_StripTemp_Z6_Mid := rStripTemp_Z6_Ch3;
    END_IF;
ELSIF bTMR_StripTemp_Z6_Ch1_OK AND bTMR_StripTemp_Z6_Ch2_OK THEN
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := FALSE; rTMR_StripTemp_Z6_Mid := 0.5 * (rStripTemp_Z6_Ch1 + rStripTemp_Z6_Ch2);
ELSIF bTMR_StripTemp_Z6_Ch2_OK AND bTMR_StripTemp_Z6_Ch3_OK THEN
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := FALSE; rTMR_StripTemp_Z6_Mid := 0.5 * (rStripTemp_Z6_Ch2 + rStripTemp_Z6_Ch3);
ELSIF bTMR_StripTemp_Z6_Ch1_OK AND bTMR_StripTemp_Z6_Ch3_OK THEN
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := FALSE; rTMR_StripTemp_Z6_Mid := 0.5 * (rStripTemp_Z6_Ch1 + rStripTemp_Z6_Ch3);
ELSIF bTMR_StripTemp_Z6_Ch1_OK THEN
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := FALSE; rTMR_StripTemp_Z6_Mid := rStripTemp_Z6_Ch1;
ELSIF bTMR_StripTemp_Z6_Ch2_OK THEN
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := FALSE; rTMR_StripTemp_Z6_Mid := rStripTemp_Z6_Ch2;
ELSIF bTMR_StripTemp_Z6_Ch3_OK THEN
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := FALSE; rTMR_StripTemp_Z6_Mid := rStripTemp_Z6_Ch3;
ELSE
    bTMR_StripTemp_Z6_Degraded := TRUE; bTMR_StripTemp_Z6_Fault := TRUE; rTMR_StripTemp_Z6_Mid := rTMR_StripTemp_Z6_Prev;
END_IF;
IF (rTMR_StripTemp_Z6_Mid - rTMR_StripTemp_Z6_Prev) > 30.0 THEN rTMR_StripTemp_Z6_Mid := rTMR_StripTemp_Z6_Prev + 30.0;
ELSIF (rTMR_StripTemp_Z6_Mid - rTMR_StripTemp_Z6_Prev) < -30.0 THEN rTMR_StripTemp_Z6_Mid := rTMR_StripTemp_Z6_Prev - 30.0; END_IF;
rTMR_StripTemp_Z6_Prev := rTMR_StripTemp_Z6_Mid;

(* ==================================================================================================== *)
(* SECTION 1.5: STAND ROLL SEPARATING FORCE LOAD CELL TRIADS (F1 THROUGH F7)                           *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F1 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F1_Ch1 - rRollForce_F1_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F1_Ch1 := nDiscrepancyTimer_Force_F1_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F1_Ch1 > 0 THEN nDiscrepancyTimer_Force_F1_Ch1 := nDiscrepancyTimer_Force_F1_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F1_Ch2 - rRollForce_F1_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F1_Ch2 := nDiscrepancyTimer_Force_F1_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F1_Ch2 > 0 THEN nDiscrepancyTimer_Force_F1_Ch2 := nDiscrepancyTimer_Force_F1_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F1_Ch3 - rRollForce_F1_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F1_Ch3 := nDiscrepancyTimer_Force_F1_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F1_Ch3 > 0 THEN nDiscrepancyTimer_Force_F1_Ch3 := nDiscrepancyTimer_Force_F1_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F1_Ch1_OK := NOT (nDiscrepancyTimer_Force_F1_Ch1 > 25 AND nDiscrepancyTimer_Force_F1_Ch3 > 25);
bTMR_RollForce_F1_Ch2_OK := NOT (nDiscrepancyTimer_Force_F1_Ch1 > 25 AND nDiscrepancyTimer_Force_F1_Ch2 > 25);
bTMR_RollForce_F1_Ch3_OK := NOT (nDiscrepancyTimer_Force_F1_Ch2 > 25 AND nDiscrepancyTimer_Force_F1_Ch3 > 25);
IF bTMR_RollForce_F1_Ch1_OK AND bTMR_RollForce_F1_Ch2_OK AND bTMR_RollForce_F1_Ch3_OK THEN
    bTMR_RollForce_F1_Degraded := FALSE; bTMR_RollForce_F1_Fault := FALSE;
    IF (rRollForce_F1_Ch1 >= rRollForce_F1_Ch2 AND rRollForce_F1_Ch1 <= rRollForce_F1_Ch3) OR (rRollForce_F1_Ch1 >= rRollForce_F1_Ch3 AND rRollForce_F1_Ch1 <= rRollForce_F1_Ch2) THEN
        rTMR_RollForce_F1_Mid := rRollForce_F1_Ch1;
    ELSIF (rRollForce_F1_Ch2 >= rRollForce_F1_Ch1 AND rRollForce_F1_Ch2 <= rRollForce_F1_Ch3) OR (rRollForce_F1_Ch2 >= rRollForce_F1_Ch3 AND rRollForce_F1_Ch2 <= rRollForce_F1_Ch1) THEN
        rTMR_RollForce_F1_Mid := rRollForce_F1_Ch2;
    ELSE
        rTMR_RollForce_F1_Mid := rRollForce_F1_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F1_Ch1_OK AND bTMR_RollForce_F1_Ch2_OK THEN
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := FALSE; rTMR_RollForce_F1_Mid := 0.5 * (rRollForce_F1_Ch1 + rRollForce_F1_Ch2);
ELSIF bTMR_RollForce_F1_Ch2_OK AND bTMR_RollForce_F1_Ch3_OK THEN
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := FALSE; rTMR_RollForce_F1_Mid := 0.5 * (rRollForce_F1_Ch2 + rRollForce_F1_Ch3);
ELSIF bTMR_RollForce_F1_Ch1_OK AND bTMR_RollForce_F1_Ch3_OK THEN
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := FALSE; rTMR_RollForce_F1_Mid := 0.5 * (rRollForce_F1_Ch1 + rRollForce_F1_Ch3);
ELSIF bTMR_RollForce_F1_Ch1_OK THEN
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := FALSE; rTMR_RollForce_F1_Mid := rRollForce_F1_Ch1;
ELSIF bTMR_RollForce_F1_Ch2_OK THEN
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := FALSE; rTMR_RollForce_F1_Mid := rRollForce_F1_Ch2;
ELSIF bTMR_RollForce_F1_Ch3_OK THEN
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := FALSE; rTMR_RollForce_F1_Mid := rRollForce_F1_Ch3;
ELSE
    bTMR_RollForce_F1_Degraded := TRUE; bTMR_RollForce_F1_Fault := TRUE; rTMR_RollForce_F1_Mid := rTMR_RollForce_F1_Prev;
END_IF;
IF (rTMR_RollForce_F1_Mid - rTMR_RollForce_F1_Prev) > 1200.0 THEN rTMR_RollForce_F1_Mid := rTMR_RollForce_F1_Prev + 1200.0;
ELSIF (rTMR_RollForce_F1_Mid - rTMR_RollForce_F1_Prev) < -1200.0 THEN rTMR_RollForce_F1_Mid := rTMR_RollForce_F1_Prev - 1200.0; END_IF;
rTMR_RollForce_F1_Prev := rTMR_RollForce_F1_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F2 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F2_Ch1 - rRollForce_F2_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F2_Ch1 := nDiscrepancyTimer_Force_F2_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F2_Ch1 > 0 THEN nDiscrepancyTimer_Force_F2_Ch1 := nDiscrepancyTimer_Force_F2_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F2_Ch2 - rRollForce_F2_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F2_Ch2 := nDiscrepancyTimer_Force_F2_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F2_Ch2 > 0 THEN nDiscrepancyTimer_Force_F2_Ch2 := nDiscrepancyTimer_Force_F2_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F2_Ch3 - rRollForce_F2_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F2_Ch3 := nDiscrepancyTimer_Force_F2_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F2_Ch3 > 0 THEN nDiscrepancyTimer_Force_F2_Ch3 := nDiscrepancyTimer_Force_F2_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F2_Ch1_OK := NOT (nDiscrepancyTimer_Force_F2_Ch1 > 25 AND nDiscrepancyTimer_Force_F2_Ch3 > 25);
bTMR_RollForce_F2_Ch2_OK := NOT (nDiscrepancyTimer_Force_F2_Ch1 > 25 AND nDiscrepancyTimer_Force_F2_Ch2 > 25);
bTMR_RollForce_F2_Ch3_OK := NOT (nDiscrepancyTimer_Force_F2_Ch2 > 25 AND nDiscrepancyTimer_Force_F2_Ch3 > 25);
IF bTMR_RollForce_F2_Ch1_OK AND bTMR_RollForce_F2_Ch2_OK AND bTMR_RollForce_F2_Ch3_OK THEN
    bTMR_RollForce_F2_Degraded := FALSE; bTMR_RollForce_F2_Fault := FALSE;
    IF (rRollForce_F2_Ch1 >= rRollForce_F2_Ch2 AND rRollForce_F2_Ch1 <= rRollForce_F2_Ch3) OR (rRollForce_F2_Ch1 >= rRollForce_F2_Ch3 AND rRollForce_F2_Ch1 <= rRollForce_F2_Ch2) THEN
        rTMR_RollForce_F2_Mid := rRollForce_F2_Ch1;
    ELSIF (rRollForce_F2_Ch2 >= rRollForce_F2_Ch1 AND rRollForce_F2_Ch2 <= rRollForce_F2_Ch3) OR (rRollForce_F2_Ch2 >= rRollForce_F2_Ch3 AND rRollForce_F2_Ch2 <= rRollForce_F2_Ch1) THEN
        rTMR_RollForce_F2_Mid := rRollForce_F2_Ch2;
    ELSE
        rTMR_RollForce_F2_Mid := rRollForce_F2_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F2_Ch1_OK AND bTMR_RollForce_F2_Ch2_OK THEN
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := FALSE; rTMR_RollForce_F2_Mid := 0.5 * (rRollForce_F2_Ch1 + rRollForce_F2_Ch2);
ELSIF bTMR_RollForce_F2_Ch2_OK AND bTMR_RollForce_F2_Ch3_OK THEN
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := FALSE; rTMR_RollForce_F2_Mid := 0.5 * (rRollForce_F2_Ch2 + rRollForce_F2_Ch3);
ELSIF bTMR_RollForce_F2_Ch1_OK AND bTMR_RollForce_F2_Ch3_OK THEN
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := FALSE; rTMR_RollForce_F2_Mid := 0.5 * (rRollForce_F2_Ch1 + rRollForce_F2_Ch3);
ELSIF bTMR_RollForce_F2_Ch1_OK THEN
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := FALSE; rTMR_RollForce_F2_Mid := rRollForce_F2_Ch1;
ELSIF bTMR_RollForce_F2_Ch2_OK THEN
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := FALSE; rTMR_RollForce_F2_Mid := rRollForce_F2_Ch2;
ELSIF bTMR_RollForce_F2_Ch3_OK THEN
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := FALSE; rTMR_RollForce_F2_Mid := rRollForce_F2_Ch3;
ELSE
    bTMR_RollForce_F2_Degraded := TRUE; bTMR_RollForce_F2_Fault := TRUE; rTMR_RollForce_F2_Mid := rTMR_RollForce_F2_Prev;
END_IF;
IF (rTMR_RollForce_F2_Mid - rTMR_RollForce_F2_Prev) > 1200.0 THEN rTMR_RollForce_F2_Mid := rTMR_RollForce_F2_Prev + 1200.0;
ELSIF (rTMR_RollForce_F2_Mid - rTMR_RollForce_F2_Prev) < -1200.0 THEN rTMR_RollForce_F2_Mid := rTMR_RollForce_F2_Prev - 1200.0; END_IF;
rTMR_RollForce_F2_Prev := rTMR_RollForce_F2_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F3 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F3_Ch1 - rRollForce_F3_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F3_Ch1 := nDiscrepancyTimer_Force_F3_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F3_Ch1 > 0 THEN nDiscrepancyTimer_Force_F3_Ch1 := nDiscrepancyTimer_Force_F3_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F3_Ch2 - rRollForce_F3_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F3_Ch2 := nDiscrepancyTimer_Force_F3_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F3_Ch2 > 0 THEN nDiscrepancyTimer_Force_F3_Ch2 := nDiscrepancyTimer_Force_F3_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F3_Ch3 - rRollForce_F3_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F3_Ch3 := nDiscrepancyTimer_Force_F3_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F3_Ch3 > 0 THEN nDiscrepancyTimer_Force_F3_Ch3 := nDiscrepancyTimer_Force_F3_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F3_Ch1_OK := NOT (nDiscrepancyTimer_Force_F3_Ch1 > 25 AND nDiscrepancyTimer_Force_F3_Ch3 > 25);
bTMR_RollForce_F3_Ch2_OK := NOT (nDiscrepancyTimer_Force_F3_Ch1 > 25 AND nDiscrepancyTimer_Force_F3_Ch2 > 25);
bTMR_RollForce_F3_Ch3_OK := NOT (nDiscrepancyTimer_Force_F3_Ch2 > 25 AND nDiscrepancyTimer_Force_F3_Ch3 > 25);
IF bTMR_RollForce_F3_Ch1_OK AND bTMR_RollForce_F3_Ch2_OK AND bTMR_RollForce_F3_Ch3_OK THEN
    bTMR_RollForce_F3_Degraded := FALSE; bTMR_RollForce_F3_Fault := FALSE;
    IF (rRollForce_F3_Ch1 >= rRollForce_F3_Ch2 AND rRollForce_F3_Ch1 <= rRollForce_F3_Ch3) OR (rRollForce_F3_Ch1 >= rRollForce_F3_Ch3 AND rRollForce_F3_Ch1 <= rRollForce_F3_Ch2) THEN
        rTMR_RollForce_F3_Mid := rRollForce_F3_Ch1;
    ELSIF (rRollForce_F3_Ch2 >= rRollForce_F3_Ch1 AND rRollForce_F3_Ch2 <= rRollForce_F3_Ch3) OR (rRollForce_F3_Ch2 >= rRollForce_F3_Ch3 AND rRollForce_F3_Ch2 <= rRollForce_F3_Ch1) THEN
        rTMR_RollForce_F3_Mid := rRollForce_F3_Ch2;
    ELSE
        rTMR_RollForce_F3_Mid := rRollForce_F3_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F3_Ch1_OK AND bTMR_RollForce_F3_Ch2_OK THEN
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := FALSE; rTMR_RollForce_F3_Mid := 0.5 * (rRollForce_F3_Ch1 + rRollForce_F3_Ch2);
ELSIF bTMR_RollForce_F3_Ch2_OK AND bTMR_RollForce_F3_Ch3_OK THEN
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := FALSE; rTMR_RollForce_F3_Mid := 0.5 * (rRollForce_F3_Ch2 + rRollForce_F3_Ch3);
ELSIF bTMR_RollForce_F3_Ch1_OK AND bTMR_RollForce_F3_Ch3_OK THEN
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := FALSE; rTMR_RollForce_F3_Mid := 0.5 * (rRollForce_F3_Ch1 + rRollForce_F3_Ch3);
ELSIF bTMR_RollForce_F3_Ch1_OK THEN
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := FALSE; rTMR_RollForce_F3_Mid := rRollForce_F3_Ch1;
ELSIF bTMR_RollForce_F3_Ch2_OK THEN
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := FALSE; rTMR_RollForce_F3_Mid := rRollForce_F3_Ch2;
ELSIF bTMR_RollForce_F3_Ch3_OK THEN
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := FALSE; rTMR_RollForce_F3_Mid := rRollForce_F3_Ch3;
ELSE
    bTMR_RollForce_F3_Degraded := TRUE; bTMR_RollForce_F3_Fault := TRUE; rTMR_RollForce_F3_Mid := rTMR_RollForce_F3_Prev;
END_IF;
IF (rTMR_RollForce_F3_Mid - rTMR_RollForce_F3_Prev) > 1200.0 THEN rTMR_RollForce_F3_Mid := rTMR_RollForce_F3_Prev + 1200.0;
ELSIF (rTMR_RollForce_F3_Mid - rTMR_RollForce_F3_Prev) < -1200.0 THEN rTMR_RollForce_F3_Mid := rTMR_RollForce_F3_Prev - 1200.0; END_IF;
rTMR_RollForce_F3_Prev := rTMR_RollForce_F3_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F4 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F4_Ch1 - rRollForce_F4_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F4_Ch1 := nDiscrepancyTimer_Force_F4_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F4_Ch1 > 0 THEN nDiscrepancyTimer_Force_F4_Ch1 := nDiscrepancyTimer_Force_F4_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F4_Ch2 - rRollForce_F4_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F4_Ch2 := nDiscrepancyTimer_Force_F4_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F4_Ch2 > 0 THEN nDiscrepancyTimer_Force_F4_Ch2 := nDiscrepancyTimer_Force_F4_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F4_Ch3 - rRollForce_F4_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F4_Ch3 := nDiscrepancyTimer_Force_F4_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F4_Ch3 > 0 THEN nDiscrepancyTimer_Force_F4_Ch3 := nDiscrepancyTimer_Force_F4_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F4_Ch1_OK := NOT (nDiscrepancyTimer_Force_F4_Ch1 > 25 AND nDiscrepancyTimer_Force_F4_Ch3 > 25);
bTMR_RollForce_F4_Ch2_OK := NOT (nDiscrepancyTimer_Force_F4_Ch1 > 25 AND nDiscrepancyTimer_Force_F4_Ch2 > 25);
bTMR_RollForce_F4_Ch3_OK := NOT (nDiscrepancyTimer_Force_F4_Ch2 > 25 AND nDiscrepancyTimer_Force_F4_Ch3 > 25);
IF bTMR_RollForce_F4_Ch1_OK AND bTMR_RollForce_F4_Ch2_OK AND bTMR_RollForce_F4_Ch3_OK THEN
    bTMR_RollForce_F4_Degraded := FALSE; bTMR_RollForce_F4_Fault := FALSE;
    IF (rRollForce_F4_Ch1 >= rRollForce_F4_Ch2 AND rRollForce_F4_Ch1 <= rRollForce_F4_Ch3) OR (rRollForce_F4_Ch1 >= rRollForce_F4_Ch3 AND rRollForce_F4_Ch1 <= rRollForce_F4_Ch2) THEN
        rTMR_RollForce_F4_Mid := rRollForce_F4_Ch1;
    ELSIF (rRollForce_F4_Ch2 >= rRollForce_F4_Ch1 AND rRollForce_F4_Ch2 <= rRollForce_F4_Ch3) OR (rRollForce_F4_Ch2 >= rRollForce_F4_Ch3 AND rRollForce_F4_Ch2 <= rRollForce_F4_Ch1) THEN
        rTMR_RollForce_F4_Mid := rRollForce_F4_Ch2;
    ELSE
        rTMR_RollForce_F4_Mid := rRollForce_F4_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F4_Ch1_OK AND bTMR_RollForce_F4_Ch2_OK THEN
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := FALSE; rTMR_RollForce_F4_Mid := 0.5 * (rRollForce_F4_Ch1 + rRollForce_F4_Ch2);
ELSIF bTMR_RollForce_F4_Ch2_OK AND bTMR_RollForce_F4_Ch3_OK THEN
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := FALSE; rTMR_RollForce_F4_Mid := 0.5 * (rRollForce_F4_Ch2 + rRollForce_F4_Ch3);
ELSIF bTMR_RollForce_F4_Ch1_OK AND bTMR_RollForce_F4_Ch3_OK THEN
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := FALSE; rTMR_RollForce_F4_Mid := 0.5 * (rRollForce_F4_Ch1 + rRollForce_F4_Ch3);
ELSIF bTMR_RollForce_F4_Ch1_OK THEN
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := FALSE; rTMR_RollForce_F4_Mid := rRollForce_F4_Ch1;
ELSIF bTMR_RollForce_F4_Ch2_OK THEN
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := FALSE; rTMR_RollForce_F4_Mid := rRollForce_F4_Ch2;
ELSIF bTMR_RollForce_F4_Ch3_OK THEN
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := FALSE; rTMR_RollForce_F4_Mid := rRollForce_F4_Ch3;
ELSE
    bTMR_RollForce_F4_Degraded := TRUE; bTMR_RollForce_F4_Fault := TRUE; rTMR_RollForce_F4_Mid := rTMR_RollForce_F4_Prev;
END_IF;
IF (rTMR_RollForce_F4_Mid - rTMR_RollForce_F4_Prev) > 1200.0 THEN rTMR_RollForce_F4_Mid := rTMR_RollForce_F4_Prev + 1200.0;
ELSIF (rTMR_RollForce_F4_Mid - rTMR_RollForce_F4_Prev) < -1200.0 THEN rTMR_RollForce_F4_Mid := rTMR_RollForce_F4_Prev - 1200.0; END_IF;
rTMR_RollForce_F4_Prev := rTMR_RollForce_F4_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F5 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F5_Ch1 - rRollForce_F5_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F5_Ch1 := nDiscrepancyTimer_Force_F5_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F5_Ch1 > 0 THEN nDiscrepancyTimer_Force_F5_Ch1 := nDiscrepancyTimer_Force_F5_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F5_Ch2 - rRollForce_F5_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F5_Ch2 := nDiscrepancyTimer_Force_F5_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F5_Ch2 > 0 THEN nDiscrepancyTimer_Force_F5_Ch2 := nDiscrepancyTimer_Force_F5_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F5_Ch3 - rRollForce_F5_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F5_Ch3 := nDiscrepancyTimer_Force_F5_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F5_Ch3 > 0 THEN nDiscrepancyTimer_Force_F5_Ch3 := nDiscrepancyTimer_Force_F5_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F5_Ch1_OK := NOT (nDiscrepancyTimer_Force_F5_Ch1 > 25 AND nDiscrepancyTimer_Force_F5_Ch3 > 25);
bTMR_RollForce_F5_Ch2_OK := NOT (nDiscrepancyTimer_Force_F5_Ch1 > 25 AND nDiscrepancyTimer_Force_F5_Ch2 > 25);
bTMR_RollForce_F5_Ch3_OK := NOT (nDiscrepancyTimer_Force_F5_Ch2 > 25 AND nDiscrepancyTimer_Force_F5_Ch3 > 25);
IF bTMR_RollForce_F5_Ch1_OK AND bTMR_RollForce_F5_Ch2_OK AND bTMR_RollForce_F5_Ch3_OK THEN
    bTMR_RollForce_F5_Degraded := FALSE; bTMR_RollForce_F5_Fault := FALSE;
    IF (rRollForce_F5_Ch1 >= rRollForce_F5_Ch2 AND rRollForce_F5_Ch1 <= rRollForce_F5_Ch3) OR (rRollForce_F5_Ch1 >= rRollForce_F5_Ch3 AND rRollForce_F5_Ch1 <= rRollForce_F5_Ch2) THEN
        rTMR_RollForce_F5_Mid := rRollForce_F5_Ch1;
    ELSIF (rRollForce_F5_Ch2 >= rRollForce_F5_Ch1 AND rRollForce_F5_Ch2 <= rRollForce_F5_Ch3) OR (rRollForce_F5_Ch2 >= rRollForce_F5_Ch3 AND rRollForce_F5_Ch2 <= rRollForce_F5_Ch1) THEN
        rTMR_RollForce_F5_Mid := rRollForce_F5_Ch2;
    ELSE
        rTMR_RollForce_F5_Mid := rRollForce_F5_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F5_Ch1_OK AND bTMR_RollForce_F5_Ch2_OK THEN
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := FALSE; rTMR_RollForce_F5_Mid := 0.5 * (rRollForce_F5_Ch1 + rRollForce_F5_Ch2);
ELSIF bTMR_RollForce_F5_Ch2_OK AND bTMR_RollForce_F5_Ch3_OK THEN
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := FALSE; rTMR_RollForce_F5_Mid := 0.5 * (rRollForce_F5_Ch2 + rRollForce_F5_Ch3);
ELSIF bTMR_RollForce_F5_Ch1_OK AND bTMR_RollForce_F5_Ch3_OK THEN
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := FALSE; rTMR_RollForce_F5_Mid := 0.5 * (rRollForce_F5_Ch1 + rRollForce_F5_Ch3);
ELSIF bTMR_RollForce_F5_Ch1_OK THEN
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := FALSE; rTMR_RollForce_F5_Mid := rRollForce_F5_Ch1;
ELSIF bTMR_RollForce_F5_Ch2_OK THEN
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := FALSE; rTMR_RollForce_F5_Mid := rRollForce_F5_Ch2;
ELSIF bTMR_RollForce_F5_Ch3_OK THEN
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := FALSE; rTMR_RollForce_F5_Mid := rRollForce_F5_Ch3;
ELSE
    bTMR_RollForce_F5_Degraded := TRUE; bTMR_RollForce_F5_Fault := TRUE; rTMR_RollForce_F5_Mid := rTMR_RollForce_F5_Prev;
END_IF;
IF (rTMR_RollForce_F5_Mid - rTMR_RollForce_F5_Prev) > 1200.0 THEN rTMR_RollForce_F5_Mid := rTMR_RollForce_F5_Prev + 1200.0;
ELSIF (rTMR_RollForce_F5_Mid - rTMR_RollForce_F5_Prev) < -1200.0 THEN rTMR_RollForce_F5_Mid := rTMR_RollForce_F5_Prev - 1200.0; END_IF;
rTMR_RollForce_F5_Prev := rTMR_RollForce_F5_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F6 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F6_Ch1 - rRollForce_F6_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F6_Ch1 := nDiscrepancyTimer_Force_F6_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F6_Ch1 > 0 THEN nDiscrepancyTimer_Force_F6_Ch1 := nDiscrepancyTimer_Force_F6_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F6_Ch2 - rRollForce_F6_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F6_Ch2 := nDiscrepancyTimer_Force_F6_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F6_Ch2 > 0 THEN nDiscrepancyTimer_Force_F6_Ch2 := nDiscrepancyTimer_Force_F6_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F6_Ch3 - rRollForce_F6_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F6_Ch3 := nDiscrepancyTimer_Force_F6_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F6_Ch3 > 0 THEN nDiscrepancyTimer_Force_F6_Ch3 := nDiscrepancyTimer_Force_F6_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F6_Ch1_OK := NOT (nDiscrepancyTimer_Force_F6_Ch1 > 25 AND nDiscrepancyTimer_Force_F6_Ch3 > 25);
bTMR_RollForce_F6_Ch2_OK := NOT (nDiscrepancyTimer_Force_F6_Ch1 > 25 AND nDiscrepancyTimer_Force_F6_Ch2 > 25);
bTMR_RollForce_F6_Ch3_OK := NOT (nDiscrepancyTimer_Force_F6_Ch2 > 25 AND nDiscrepancyTimer_Force_F6_Ch3 > 25);
IF bTMR_RollForce_F6_Ch1_OK AND bTMR_RollForce_F6_Ch2_OK AND bTMR_RollForce_F6_Ch3_OK THEN
    bTMR_RollForce_F6_Degraded := FALSE; bTMR_RollForce_F6_Fault := FALSE;
    IF (rRollForce_F6_Ch1 >= rRollForce_F6_Ch2 AND rRollForce_F6_Ch1 <= rRollForce_F6_Ch3) OR (rRollForce_F6_Ch1 >= rRollForce_F6_Ch3 AND rRollForce_F6_Ch1 <= rRollForce_F6_Ch2) THEN
        rTMR_RollForce_F6_Mid := rRollForce_F6_Ch1;
    ELSIF (rRollForce_F6_Ch2 >= rRollForce_F6_Ch1 AND rRollForce_F6_Ch2 <= rRollForce_F6_Ch3) OR (rRollForce_F6_Ch2 >= rRollForce_F6_Ch3 AND rRollForce_F6_Ch2 <= rRollForce_F6_Ch1) THEN
        rTMR_RollForce_F6_Mid := rRollForce_F6_Ch2;
    ELSE
        rTMR_RollForce_F6_Mid := rRollForce_F6_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F6_Ch1_OK AND bTMR_RollForce_F6_Ch2_OK THEN
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := FALSE; rTMR_RollForce_F6_Mid := 0.5 * (rRollForce_F6_Ch1 + rRollForce_F6_Ch2);
ELSIF bTMR_RollForce_F6_Ch2_OK AND bTMR_RollForce_F6_Ch3_OK THEN
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := FALSE; rTMR_RollForce_F6_Mid := 0.5 * (rRollForce_F6_Ch2 + rRollForce_F6_Ch3);
ELSIF bTMR_RollForce_F6_Ch1_OK AND bTMR_RollForce_F6_Ch3_OK THEN
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := FALSE; rTMR_RollForce_F6_Mid := 0.5 * (rRollForce_F6_Ch1 + rRollForce_F6_Ch3);
ELSIF bTMR_RollForce_F6_Ch1_OK THEN
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := FALSE; rTMR_RollForce_F6_Mid := rRollForce_F6_Ch1;
ELSIF bTMR_RollForce_F6_Ch2_OK THEN
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := FALSE; rTMR_RollForce_F6_Mid := rRollForce_F6_Ch2;
ELSIF bTMR_RollForce_F6_Ch3_OK THEN
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := FALSE; rTMR_RollForce_F6_Mid := rRollForce_F6_Ch3;
ELSE
    bTMR_RollForce_F6_Degraded := TRUE; bTMR_RollForce_F6_Fault := TRUE; rTMR_RollForce_F6_Mid := rTMR_RollForce_F6_Prev;
END_IF;
IF (rTMR_RollForce_F6_Mid - rTMR_RollForce_F6_Prev) > 1200.0 THEN rTMR_RollForce_F6_Mid := rTMR_RollForce_F6_Prev + 1200.0;
ELSIF (rTMR_RollForce_F6_Mid - rTMR_RollForce_F6_Prev) < -1200.0 THEN rTMR_RollForce_F6_Mid := rTMR_RollForce_F6_Prev - 1200.0; END_IF;
rTMR_RollForce_F6_Prev := rTMR_RollForce_F6_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F7 Roll Separating Force [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rRollForce_F7_Ch1 - rRollForce_F7_Ch2) > 450.0 THEN nDiscrepancyTimer_Force_F7_Ch1 := nDiscrepancyTimer_Force_F7_Ch1 + 1;
ELSE IF nDiscrepancyTimer_Force_F7_Ch1 > 0 THEN nDiscrepancyTimer_Force_F7_Ch1 := nDiscrepancyTimer_Force_F7_Ch1 - 1; END_IF; END_IF;
IF ABS(rRollForce_F7_Ch2 - rRollForce_F7_Ch3) > 450.0 THEN nDiscrepancyTimer_Force_F7_Ch2 := nDiscrepancyTimer_Force_F7_Ch2 + 1;
ELSE IF nDiscrepancyTimer_Force_F7_Ch2 > 0 THEN nDiscrepancyTimer_Force_F7_Ch2 := nDiscrepancyTimer_Force_F7_Ch2 - 1; END_IF; END_IF;
IF ABS(rRollForce_F7_Ch3 - rRollForce_F7_Ch1) > 450.0 THEN nDiscrepancyTimer_Force_F7_Ch3 := nDiscrepancyTimer_Force_F7_Ch3 + 1;
ELSE IF nDiscrepancyTimer_Force_F7_Ch3 > 0 THEN nDiscrepancyTimer_Force_F7_Ch3 := nDiscrepancyTimer_Force_F7_Ch3 - 1; END_IF; END_IF;
bTMR_RollForce_F7_Ch1_OK := NOT (nDiscrepancyTimer_Force_F7_Ch1 > 25 AND nDiscrepancyTimer_Force_F7_Ch3 > 25);
bTMR_RollForce_F7_Ch2_OK := NOT (nDiscrepancyTimer_Force_F7_Ch1 > 25 AND nDiscrepancyTimer_Force_F7_Ch2 > 25);
bTMR_RollForce_F7_Ch3_OK := NOT (nDiscrepancyTimer_Force_F7_Ch2 > 25 AND nDiscrepancyTimer_Force_F7_Ch3 > 25);
IF bTMR_RollForce_F7_Ch1_OK AND bTMR_RollForce_F7_Ch2_OK AND bTMR_RollForce_F7_Ch3_OK THEN
    bTMR_RollForce_F7_Degraded := FALSE; bTMR_RollForce_F7_Fault := FALSE;
    IF (rRollForce_F7_Ch1 >= rRollForce_F7_Ch2 AND rRollForce_F7_Ch1 <= rRollForce_F7_Ch3) OR (rRollForce_F7_Ch1 >= rRollForce_F7_Ch3 AND rRollForce_F7_Ch1 <= rRollForce_F7_Ch2) THEN
        rTMR_RollForce_F7_Mid := rRollForce_F7_Ch1;
    ELSIF (rRollForce_F7_Ch2 >= rRollForce_F7_Ch1 AND rRollForce_F7_Ch2 <= rRollForce_F7_Ch3) OR (rRollForce_F7_Ch2 >= rRollForce_F7_Ch3 AND rRollForce_F7_Ch2 <= rRollForce_F7_Ch1) THEN
        rTMR_RollForce_F7_Mid := rRollForce_F7_Ch2;
    ELSE
        rTMR_RollForce_F7_Mid := rRollForce_F7_Ch3;
    END_IF;
ELSIF bTMR_RollForce_F7_Ch1_OK AND bTMR_RollForce_F7_Ch2_OK THEN
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := FALSE; rTMR_RollForce_F7_Mid := 0.5 * (rRollForce_F7_Ch1 + rRollForce_F7_Ch2);
ELSIF bTMR_RollForce_F7_Ch2_OK AND bTMR_RollForce_F7_Ch3_OK THEN
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := FALSE; rTMR_RollForce_F7_Mid := 0.5 * (rRollForce_F7_Ch2 + rRollForce_F7_Ch3);
ELSIF bTMR_RollForce_F7_Ch1_OK AND bTMR_RollForce_F7_Ch3_OK THEN
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := FALSE; rTMR_RollForce_F7_Mid := 0.5 * (rRollForce_F7_Ch1 + rRollForce_F7_Ch3);
ELSIF bTMR_RollForce_F7_Ch1_OK THEN
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := FALSE; rTMR_RollForce_F7_Mid := rRollForce_F7_Ch1;
ELSIF bTMR_RollForce_F7_Ch2_OK THEN
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := FALSE; rTMR_RollForce_F7_Mid := rRollForce_F7_Ch2;
ELSIF bTMR_RollForce_F7_Ch3_OK THEN
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := FALSE; rTMR_RollForce_F7_Mid := rRollForce_F7_Ch3;
ELSE
    bTMR_RollForce_F7_Degraded := TRUE; bTMR_RollForce_F7_Fault := TRUE; rTMR_RollForce_F7_Mid := rTMR_RollForce_F7_Prev;
END_IF;
IF (rTMR_RollForce_F7_Mid - rTMR_RollForce_F7_Prev) > 1200.0 THEN rTMR_RollForce_F7_Mid := rTMR_RollForce_F7_Prev + 1200.0;
ELSIF (rTMR_RollForce_F7_Mid - rTMR_RollForce_F7_Prev) < -1200.0 THEN rTMR_RollForce_F7_Mid := rTMR_RollForce_F7_Prev - 1200.0; END_IF;
rTMR_RollForce_F7_Prev := rTMR_RollForce_F7_Mid;

(* ==================================================================================================== *)
(* SECTION 1.6: WORK ROLL BENDING HYDRAULIC PRESSURE TRIADS (F1 THROUGH F7)                            *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F1 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F1_Ch1 - rWRB_Press_F1_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F1_Ch1 := nDiscrepancyTimer_WRB_F1_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F1_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F1_Ch1 := nDiscrepancyTimer_WRB_F1_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F1_Ch2 - rWRB_Press_F1_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F1_Ch2 := nDiscrepancyTimer_WRB_F1_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F1_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F1_Ch2 := nDiscrepancyTimer_WRB_F1_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F1_Ch3 - rWRB_Press_F1_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F1_Ch3 := nDiscrepancyTimer_WRB_F1_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F1_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F1_Ch3 := nDiscrepancyTimer_WRB_F1_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F1_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F1_Ch1 > 30 AND nDiscrepancyTimer_WRB_F1_Ch3 > 30);
bTMR_WRB_Press_F1_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F1_Ch1 > 30 AND nDiscrepancyTimer_WRB_F1_Ch2 > 30);
bTMR_WRB_Press_F1_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F1_Ch2 > 30 AND nDiscrepancyTimer_WRB_F1_Ch3 > 30);
IF bTMR_WRB_Press_F1_Ch1_OK AND bTMR_WRB_Press_F1_Ch2_OK AND bTMR_WRB_Press_F1_Ch3_OK THEN
    bTMR_WRB_Press_F1_Degraded := FALSE; bTMR_WRB_Press_F1_Fault := FALSE;
    IF (rWRB_Press_F1_Ch1 >= rWRB_Press_F1_Ch2 AND rWRB_Press_F1_Ch1 <= rWRB_Press_F1_Ch3) OR (rWRB_Press_F1_Ch1 >= rWRB_Press_F1_Ch3 AND rWRB_Press_F1_Ch1 <= rWRB_Press_F1_Ch2) THEN
        rTMR_WRB_Press_F1_Mid := rWRB_Press_F1_Ch1;
    ELSIF (rWRB_Press_F1_Ch2 >= rWRB_Press_F1_Ch1 AND rWRB_Press_F1_Ch2 <= rWRB_Press_F1_Ch3) OR (rWRB_Press_F1_Ch2 >= rWRB_Press_F1_Ch3 AND rWRB_Press_F1_Ch2 <= rWRB_Press_F1_Ch1) THEN
        rTMR_WRB_Press_F1_Mid := rWRB_Press_F1_Ch2;
    ELSE
        rTMR_WRB_Press_F1_Mid := rWRB_Press_F1_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F1_Ch1_OK AND bTMR_WRB_Press_F1_Ch2_OK THEN
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := FALSE; rTMR_WRB_Press_F1_Mid := 0.5 * (rWRB_Press_F1_Ch1 + rWRB_Press_F1_Ch2);
ELSIF bTMR_WRB_Press_F1_Ch2_OK AND bTMR_WRB_Press_F1_Ch3_OK THEN
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := FALSE; rTMR_WRB_Press_F1_Mid := 0.5 * (rWRB_Press_F1_Ch2 + rWRB_Press_F1_Ch3);
ELSIF bTMR_WRB_Press_F1_Ch1_OK AND bTMR_WRB_Press_F1_Ch3_OK THEN
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := FALSE; rTMR_WRB_Press_F1_Mid := 0.5 * (rWRB_Press_F1_Ch1 + rWRB_Press_F1_Ch3);
ELSIF bTMR_WRB_Press_F1_Ch1_OK THEN
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := FALSE; rTMR_WRB_Press_F1_Mid := rWRB_Press_F1_Ch1;
ELSIF bTMR_WRB_Press_F1_Ch2_OK THEN
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := FALSE; rTMR_WRB_Press_F1_Mid := rWRB_Press_F1_Ch2;
ELSIF bTMR_WRB_Press_F1_Ch3_OK THEN
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := FALSE; rTMR_WRB_Press_F1_Mid := rWRB_Press_F1_Ch3;
ELSE
    bTMR_WRB_Press_F1_Degraded := TRUE; bTMR_WRB_Press_F1_Fault := TRUE; rTMR_WRB_Press_F1_Mid := rTMR_WRB_Press_F1_Prev;
END_IF;
IF (rTMR_WRB_Press_F1_Mid - rTMR_WRB_Press_F1_Prev) > 20.0 THEN rTMR_WRB_Press_F1_Mid := rTMR_WRB_Press_F1_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F1_Mid - rTMR_WRB_Press_F1_Prev) < -20.0 THEN rTMR_WRB_Press_F1_Mid := rTMR_WRB_Press_F1_Prev - 20.0; END_IF;
rTMR_WRB_Press_F1_Prev := rTMR_WRB_Press_F1_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F2 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F2_Ch1 - rWRB_Press_F2_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F2_Ch1 := nDiscrepancyTimer_WRB_F2_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F2_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F2_Ch1 := nDiscrepancyTimer_WRB_F2_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F2_Ch2 - rWRB_Press_F2_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F2_Ch2 := nDiscrepancyTimer_WRB_F2_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F2_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F2_Ch2 := nDiscrepancyTimer_WRB_F2_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F2_Ch3 - rWRB_Press_F2_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F2_Ch3 := nDiscrepancyTimer_WRB_F2_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F2_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F2_Ch3 := nDiscrepancyTimer_WRB_F2_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F2_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F2_Ch1 > 30 AND nDiscrepancyTimer_WRB_F2_Ch3 > 30);
bTMR_WRB_Press_F2_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F2_Ch1 > 30 AND nDiscrepancyTimer_WRB_F2_Ch2 > 30);
bTMR_WRB_Press_F2_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F2_Ch2 > 30 AND nDiscrepancyTimer_WRB_F2_Ch3 > 30);
IF bTMR_WRB_Press_F2_Ch1_OK AND bTMR_WRB_Press_F2_Ch2_OK AND bTMR_WRB_Press_F2_Ch3_OK THEN
    bTMR_WRB_Press_F2_Degraded := FALSE; bTMR_WRB_Press_F2_Fault := FALSE;
    IF (rWRB_Press_F2_Ch1 >= rWRB_Press_F2_Ch2 AND rWRB_Press_F2_Ch1 <= rWRB_Press_F2_Ch3) OR (rWRB_Press_F2_Ch1 >= rWRB_Press_F2_Ch3 AND rWRB_Press_F2_Ch1 <= rWRB_Press_F2_Ch2) THEN
        rTMR_WRB_Press_F2_Mid := rWRB_Press_F2_Ch1;
    ELSIF (rWRB_Press_F2_Ch2 >= rWRB_Press_F2_Ch1 AND rWRB_Press_F2_Ch2 <= rWRB_Press_F2_Ch3) OR (rWRB_Press_F2_Ch2 >= rWRB_Press_F2_Ch3 AND rWRB_Press_F2_Ch2 <= rWRB_Press_F2_Ch1) THEN
        rTMR_WRB_Press_F2_Mid := rWRB_Press_F2_Ch2;
    ELSE
        rTMR_WRB_Press_F2_Mid := rWRB_Press_F2_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F2_Ch1_OK AND bTMR_WRB_Press_F2_Ch2_OK THEN
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := FALSE; rTMR_WRB_Press_F2_Mid := 0.5 * (rWRB_Press_F2_Ch1 + rWRB_Press_F2_Ch2);
ELSIF bTMR_WRB_Press_F2_Ch2_OK AND bTMR_WRB_Press_F2_Ch3_OK THEN
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := FALSE; rTMR_WRB_Press_F2_Mid := 0.5 * (rWRB_Press_F2_Ch2 + rWRB_Press_F2_Ch3);
ELSIF bTMR_WRB_Press_F2_Ch1_OK AND bTMR_WRB_Press_F2_Ch3_OK THEN
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := FALSE; rTMR_WRB_Press_F2_Mid := 0.5 * (rWRB_Press_F2_Ch1 + rWRB_Press_F2_Ch3);
ELSIF bTMR_WRB_Press_F2_Ch1_OK THEN
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := FALSE; rTMR_WRB_Press_F2_Mid := rWRB_Press_F2_Ch1;
ELSIF bTMR_WRB_Press_F2_Ch2_OK THEN
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := FALSE; rTMR_WRB_Press_F2_Mid := rWRB_Press_F2_Ch2;
ELSIF bTMR_WRB_Press_F2_Ch3_OK THEN
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := FALSE; rTMR_WRB_Press_F2_Mid := rWRB_Press_F2_Ch3;
ELSE
    bTMR_WRB_Press_F2_Degraded := TRUE; bTMR_WRB_Press_F2_Fault := TRUE; rTMR_WRB_Press_F2_Mid := rTMR_WRB_Press_F2_Prev;
END_IF;
IF (rTMR_WRB_Press_F2_Mid - rTMR_WRB_Press_F2_Prev) > 20.0 THEN rTMR_WRB_Press_F2_Mid := rTMR_WRB_Press_F2_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F2_Mid - rTMR_WRB_Press_F2_Prev) < -20.0 THEN rTMR_WRB_Press_F2_Mid := rTMR_WRB_Press_F2_Prev - 20.0; END_IF;
rTMR_WRB_Press_F2_Prev := rTMR_WRB_Press_F2_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F3 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F3_Ch1 - rWRB_Press_F3_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F3_Ch1 := nDiscrepancyTimer_WRB_F3_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F3_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F3_Ch1 := nDiscrepancyTimer_WRB_F3_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F3_Ch2 - rWRB_Press_F3_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F3_Ch2 := nDiscrepancyTimer_WRB_F3_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F3_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F3_Ch2 := nDiscrepancyTimer_WRB_F3_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F3_Ch3 - rWRB_Press_F3_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F3_Ch3 := nDiscrepancyTimer_WRB_F3_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F3_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F3_Ch3 := nDiscrepancyTimer_WRB_F3_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F3_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F3_Ch1 > 30 AND nDiscrepancyTimer_WRB_F3_Ch3 > 30);
bTMR_WRB_Press_F3_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F3_Ch1 > 30 AND nDiscrepancyTimer_WRB_F3_Ch2 > 30);
bTMR_WRB_Press_F3_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F3_Ch2 > 30 AND nDiscrepancyTimer_WRB_F3_Ch3 > 30);
IF bTMR_WRB_Press_F3_Ch1_OK AND bTMR_WRB_Press_F3_Ch2_OK AND bTMR_WRB_Press_F3_Ch3_OK THEN
    bTMR_WRB_Press_F3_Degraded := FALSE; bTMR_WRB_Press_F3_Fault := FALSE;
    IF (rWRB_Press_F3_Ch1 >= rWRB_Press_F3_Ch2 AND rWRB_Press_F3_Ch1 <= rWRB_Press_F3_Ch3) OR (rWRB_Press_F3_Ch1 >= rWRB_Press_F3_Ch3 AND rWRB_Press_F3_Ch1 <= rWRB_Press_F3_Ch2) THEN
        rTMR_WRB_Press_F3_Mid := rWRB_Press_F3_Ch1;
    ELSIF (rWRB_Press_F3_Ch2 >= rWRB_Press_F3_Ch1 AND rWRB_Press_F3_Ch2 <= rWRB_Press_F3_Ch3) OR (rWRB_Press_F3_Ch2 >= rWRB_Press_F3_Ch3 AND rWRB_Press_F3_Ch2 <= rWRB_Press_F3_Ch1) THEN
        rTMR_WRB_Press_F3_Mid := rWRB_Press_F3_Ch2;
    ELSE
        rTMR_WRB_Press_F3_Mid := rWRB_Press_F3_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F3_Ch1_OK AND bTMR_WRB_Press_F3_Ch2_OK THEN
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := FALSE; rTMR_WRB_Press_F3_Mid := 0.5 * (rWRB_Press_F3_Ch1 + rWRB_Press_F3_Ch2);
ELSIF bTMR_WRB_Press_F3_Ch2_OK AND bTMR_WRB_Press_F3_Ch3_OK THEN
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := FALSE; rTMR_WRB_Press_F3_Mid := 0.5 * (rWRB_Press_F3_Ch2 + rWRB_Press_F3_Ch3);
ELSIF bTMR_WRB_Press_F3_Ch1_OK AND bTMR_WRB_Press_F3_Ch3_OK THEN
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := FALSE; rTMR_WRB_Press_F3_Mid := 0.5 * (rWRB_Press_F3_Ch1 + rWRB_Press_F3_Ch3);
ELSIF bTMR_WRB_Press_F3_Ch1_OK THEN
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := FALSE; rTMR_WRB_Press_F3_Mid := rWRB_Press_F3_Ch1;
ELSIF bTMR_WRB_Press_F3_Ch2_OK THEN
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := FALSE; rTMR_WRB_Press_F3_Mid := rWRB_Press_F3_Ch2;
ELSIF bTMR_WRB_Press_F3_Ch3_OK THEN
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := FALSE; rTMR_WRB_Press_F3_Mid := rWRB_Press_F3_Ch3;
ELSE
    bTMR_WRB_Press_F3_Degraded := TRUE; bTMR_WRB_Press_F3_Fault := TRUE; rTMR_WRB_Press_F3_Mid := rTMR_WRB_Press_F3_Prev;
END_IF;
IF (rTMR_WRB_Press_F3_Mid - rTMR_WRB_Press_F3_Prev) > 20.0 THEN rTMR_WRB_Press_F3_Mid := rTMR_WRB_Press_F3_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F3_Mid - rTMR_WRB_Press_F3_Prev) < -20.0 THEN rTMR_WRB_Press_F3_Mid := rTMR_WRB_Press_F3_Prev - 20.0; END_IF;
rTMR_WRB_Press_F3_Prev := rTMR_WRB_Press_F3_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F4 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F4_Ch1 - rWRB_Press_F4_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F4_Ch1 := nDiscrepancyTimer_WRB_F4_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F4_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F4_Ch1 := nDiscrepancyTimer_WRB_F4_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F4_Ch2 - rWRB_Press_F4_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F4_Ch2 := nDiscrepancyTimer_WRB_F4_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F4_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F4_Ch2 := nDiscrepancyTimer_WRB_F4_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F4_Ch3 - rWRB_Press_F4_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F4_Ch3 := nDiscrepancyTimer_WRB_F4_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F4_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F4_Ch3 := nDiscrepancyTimer_WRB_F4_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F4_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F4_Ch1 > 30 AND nDiscrepancyTimer_WRB_F4_Ch3 > 30);
bTMR_WRB_Press_F4_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F4_Ch1 > 30 AND nDiscrepancyTimer_WRB_F4_Ch2 > 30);
bTMR_WRB_Press_F4_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F4_Ch2 > 30 AND nDiscrepancyTimer_WRB_F4_Ch3 > 30);
IF bTMR_WRB_Press_F4_Ch1_OK AND bTMR_WRB_Press_F4_Ch2_OK AND bTMR_WRB_Press_F4_Ch3_OK THEN
    bTMR_WRB_Press_F4_Degraded := FALSE; bTMR_WRB_Press_F4_Fault := FALSE;
    IF (rWRB_Press_F4_Ch1 >= rWRB_Press_F4_Ch2 AND rWRB_Press_F4_Ch1 <= rWRB_Press_F4_Ch3) OR (rWRB_Press_F4_Ch1 >= rWRB_Press_F4_Ch3 AND rWRB_Press_F4_Ch1 <= rWRB_Press_F4_Ch2) THEN
        rTMR_WRB_Press_F4_Mid := rWRB_Press_F4_Ch1;
    ELSIF (rWRB_Press_F4_Ch2 >= rWRB_Press_F4_Ch1 AND rWRB_Press_F4_Ch2 <= rWRB_Press_F4_Ch3) OR (rWRB_Press_F4_Ch2 >= rWRB_Press_F4_Ch3 AND rWRB_Press_F4_Ch2 <= rWRB_Press_F4_Ch1) THEN
        rTMR_WRB_Press_F4_Mid := rWRB_Press_F4_Ch2;
    ELSE
        rTMR_WRB_Press_F4_Mid := rWRB_Press_F4_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F4_Ch1_OK AND bTMR_WRB_Press_F4_Ch2_OK THEN
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := FALSE; rTMR_WRB_Press_F4_Mid := 0.5 * (rWRB_Press_F4_Ch1 + rWRB_Press_F4_Ch2);
ELSIF bTMR_WRB_Press_F4_Ch2_OK AND bTMR_WRB_Press_F4_Ch3_OK THEN
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := FALSE; rTMR_WRB_Press_F4_Mid := 0.5 * (rWRB_Press_F4_Ch2 + rWRB_Press_F4_Ch3);
ELSIF bTMR_WRB_Press_F4_Ch1_OK AND bTMR_WRB_Press_F4_Ch3_OK THEN
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := FALSE; rTMR_WRB_Press_F4_Mid := 0.5 * (rWRB_Press_F4_Ch1 + rWRB_Press_F4_Ch3);
ELSIF bTMR_WRB_Press_F4_Ch1_OK THEN
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := FALSE; rTMR_WRB_Press_F4_Mid := rWRB_Press_F4_Ch1;
ELSIF bTMR_WRB_Press_F4_Ch2_OK THEN
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := FALSE; rTMR_WRB_Press_F4_Mid := rWRB_Press_F4_Ch2;
ELSIF bTMR_WRB_Press_F4_Ch3_OK THEN
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := FALSE; rTMR_WRB_Press_F4_Mid := rWRB_Press_F4_Ch3;
ELSE
    bTMR_WRB_Press_F4_Degraded := TRUE; bTMR_WRB_Press_F4_Fault := TRUE; rTMR_WRB_Press_F4_Mid := rTMR_WRB_Press_F4_Prev;
END_IF;
IF (rTMR_WRB_Press_F4_Mid - rTMR_WRB_Press_F4_Prev) > 20.0 THEN rTMR_WRB_Press_F4_Mid := rTMR_WRB_Press_F4_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F4_Mid - rTMR_WRB_Press_F4_Prev) < -20.0 THEN rTMR_WRB_Press_F4_Mid := rTMR_WRB_Press_F4_Prev - 20.0; END_IF;
rTMR_WRB_Press_F4_Prev := rTMR_WRB_Press_F4_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F5 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F5_Ch1 - rWRB_Press_F5_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F5_Ch1 := nDiscrepancyTimer_WRB_F5_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F5_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F5_Ch1 := nDiscrepancyTimer_WRB_F5_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F5_Ch2 - rWRB_Press_F5_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F5_Ch2 := nDiscrepancyTimer_WRB_F5_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F5_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F5_Ch2 := nDiscrepancyTimer_WRB_F5_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F5_Ch3 - rWRB_Press_F5_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F5_Ch3 := nDiscrepancyTimer_WRB_F5_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F5_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F5_Ch3 := nDiscrepancyTimer_WRB_F5_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F5_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F5_Ch1 > 30 AND nDiscrepancyTimer_WRB_F5_Ch3 > 30);
bTMR_WRB_Press_F5_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F5_Ch1 > 30 AND nDiscrepancyTimer_WRB_F5_Ch2 > 30);
bTMR_WRB_Press_F5_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F5_Ch2 > 30 AND nDiscrepancyTimer_WRB_F5_Ch3 > 30);
IF bTMR_WRB_Press_F5_Ch1_OK AND bTMR_WRB_Press_F5_Ch2_OK AND bTMR_WRB_Press_F5_Ch3_OK THEN
    bTMR_WRB_Press_F5_Degraded := FALSE; bTMR_WRB_Press_F5_Fault := FALSE;
    IF (rWRB_Press_F5_Ch1 >= rWRB_Press_F5_Ch2 AND rWRB_Press_F5_Ch1 <= rWRB_Press_F5_Ch3) OR (rWRB_Press_F5_Ch1 >= rWRB_Press_F5_Ch3 AND rWRB_Press_F5_Ch1 <= rWRB_Press_F5_Ch2) THEN
        rTMR_WRB_Press_F5_Mid := rWRB_Press_F5_Ch1;
    ELSIF (rWRB_Press_F5_Ch2 >= rWRB_Press_F5_Ch1 AND rWRB_Press_F5_Ch2 <= rWRB_Press_F5_Ch3) OR (rWRB_Press_F5_Ch2 >= rWRB_Press_F5_Ch3 AND rWRB_Press_F5_Ch2 <= rWRB_Press_F5_Ch1) THEN
        rTMR_WRB_Press_F5_Mid := rWRB_Press_F5_Ch2;
    ELSE
        rTMR_WRB_Press_F5_Mid := rWRB_Press_F5_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F5_Ch1_OK AND bTMR_WRB_Press_F5_Ch2_OK THEN
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := FALSE; rTMR_WRB_Press_F5_Mid := 0.5 * (rWRB_Press_F5_Ch1 + rWRB_Press_F5_Ch2);
ELSIF bTMR_WRB_Press_F5_Ch2_OK AND bTMR_WRB_Press_F5_Ch3_OK THEN
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := FALSE; rTMR_WRB_Press_F5_Mid := 0.5 * (rWRB_Press_F5_Ch2 + rWRB_Press_F5_Ch3);
ELSIF bTMR_WRB_Press_F5_Ch1_OK AND bTMR_WRB_Press_F5_Ch3_OK THEN
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := FALSE; rTMR_WRB_Press_F5_Mid := 0.5 * (rWRB_Press_F5_Ch1 + rWRB_Press_F5_Ch3);
ELSIF bTMR_WRB_Press_F5_Ch1_OK THEN
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := FALSE; rTMR_WRB_Press_F5_Mid := rWRB_Press_F5_Ch1;
ELSIF bTMR_WRB_Press_F5_Ch2_OK THEN
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := FALSE; rTMR_WRB_Press_F5_Mid := rWRB_Press_F5_Ch2;
ELSIF bTMR_WRB_Press_F5_Ch3_OK THEN
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := FALSE; rTMR_WRB_Press_F5_Mid := rWRB_Press_F5_Ch3;
ELSE
    bTMR_WRB_Press_F5_Degraded := TRUE; bTMR_WRB_Press_F5_Fault := TRUE; rTMR_WRB_Press_F5_Mid := rTMR_WRB_Press_F5_Prev;
END_IF;
IF (rTMR_WRB_Press_F5_Mid - rTMR_WRB_Press_F5_Prev) > 20.0 THEN rTMR_WRB_Press_F5_Mid := rTMR_WRB_Press_F5_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F5_Mid - rTMR_WRB_Press_F5_Prev) < -20.0 THEN rTMR_WRB_Press_F5_Mid := rTMR_WRB_Press_F5_Prev - 20.0; END_IF;
rTMR_WRB_Press_F5_Prev := rTMR_WRB_Press_F5_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F6 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F6_Ch1 - rWRB_Press_F6_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F6_Ch1 := nDiscrepancyTimer_WRB_F6_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F6_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F6_Ch1 := nDiscrepancyTimer_WRB_F6_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F6_Ch2 - rWRB_Press_F6_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F6_Ch2 := nDiscrepancyTimer_WRB_F6_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F6_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F6_Ch2 := nDiscrepancyTimer_WRB_F6_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F6_Ch3 - rWRB_Press_F6_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F6_Ch3 := nDiscrepancyTimer_WRB_F6_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F6_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F6_Ch3 := nDiscrepancyTimer_WRB_F6_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F6_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F6_Ch1 > 30 AND nDiscrepancyTimer_WRB_F6_Ch3 > 30);
bTMR_WRB_Press_F6_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F6_Ch1 > 30 AND nDiscrepancyTimer_WRB_F6_Ch2 > 30);
bTMR_WRB_Press_F6_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F6_Ch2 > 30 AND nDiscrepancyTimer_WRB_F6_Ch3 > 30);
IF bTMR_WRB_Press_F6_Ch1_OK AND bTMR_WRB_Press_F6_Ch2_OK AND bTMR_WRB_Press_F6_Ch3_OK THEN
    bTMR_WRB_Press_F6_Degraded := FALSE; bTMR_WRB_Press_F6_Fault := FALSE;
    IF (rWRB_Press_F6_Ch1 >= rWRB_Press_F6_Ch2 AND rWRB_Press_F6_Ch1 <= rWRB_Press_F6_Ch3) OR (rWRB_Press_F6_Ch1 >= rWRB_Press_F6_Ch3 AND rWRB_Press_F6_Ch1 <= rWRB_Press_F6_Ch2) THEN
        rTMR_WRB_Press_F6_Mid := rWRB_Press_F6_Ch1;
    ELSIF (rWRB_Press_F6_Ch2 >= rWRB_Press_F6_Ch1 AND rWRB_Press_F6_Ch2 <= rWRB_Press_F6_Ch3) OR (rWRB_Press_F6_Ch2 >= rWRB_Press_F6_Ch3 AND rWRB_Press_F6_Ch2 <= rWRB_Press_F6_Ch1) THEN
        rTMR_WRB_Press_F6_Mid := rWRB_Press_F6_Ch2;
    ELSE
        rTMR_WRB_Press_F6_Mid := rWRB_Press_F6_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F6_Ch1_OK AND bTMR_WRB_Press_F6_Ch2_OK THEN
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := FALSE; rTMR_WRB_Press_F6_Mid := 0.5 * (rWRB_Press_F6_Ch1 + rWRB_Press_F6_Ch2);
ELSIF bTMR_WRB_Press_F6_Ch2_OK AND bTMR_WRB_Press_F6_Ch3_OK THEN
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := FALSE; rTMR_WRB_Press_F6_Mid := 0.5 * (rWRB_Press_F6_Ch2 + rWRB_Press_F6_Ch3);
ELSIF bTMR_WRB_Press_F6_Ch1_OK AND bTMR_WRB_Press_F6_Ch3_OK THEN
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := FALSE; rTMR_WRB_Press_F6_Mid := 0.5 * (rWRB_Press_F6_Ch1 + rWRB_Press_F6_Ch3);
ELSIF bTMR_WRB_Press_F6_Ch1_OK THEN
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := FALSE; rTMR_WRB_Press_F6_Mid := rWRB_Press_F6_Ch1;
ELSIF bTMR_WRB_Press_F6_Ch2_OK THEN
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := FALSE; rTMR_WRB_Press_F6_Mid := rWRB_Press_F6_Ch2;
ELSIF bTMR_WRB_Press_F6_Ch3_OK THEN
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := FALSE; rTMR_WRB_Press_F6_Mid := rWRB_Press_F6_Ch3;
ELSE
    bTMR_WRB_Press_F6_Degraded := TRUE; bTMR_WRB_Press_F6_Fault := TRUE; rTMR_WRB_Press_F6_Mid := rTMR_WRB_Press_F6_Prev;
END_IF;
IF (rTMR_WRB_Press_F6_Mid - rTMR_WRB_Press_F6_Prev) > 20.0 THEN rTMR_WRB_Press_F6_Mid := rTMR_WRB_Press_F6_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F6_Mid - rTMR_WRB_Press_F6_Prev) < -20.0 THEN rTMR_WRB_Press_F6_Mid := rTMR_WRB_Press_F6_Prev - 20.0; END_IF;
rTMR_WRB_Press_F6_Prev := rTMR_WRB_Press_F6_Mid;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR Sensor Voting: Stand F7 Work Roll Bending Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ABS(rWRB_Press_F7_Ch1 - rWRB_Press_F7_Ch2) > 6.0 THEN nDiscrepancyTimer_WRB_F7_Ch1 := nDiscrepancyTimer_WRB_F7_Ch1 + 1;
ELSE IF nDiscrepancyTimer_WRB_F7_Ch1 > 0 THEN nDiscrepancyTimer_WRB_F7_Ch1 := nDiscrepancyTimer_WRB_F7_Ch1 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F7_Ch2 - rWRB_Press_F7_Ch3) > 6.0 THEN nDiscrepancyTimer_WRB_F7_Ch2 := nDiscrepancyTimer_WRB_F7_Ch2 + 1;
ELSE IF nDiscrepancyTimer_WRB_F7_Ch2 > 0 THEN nDiscrepancyTimer_WRB_F7_Ch2 := nDiscrepancyTimer_WRB_F7_Ch2 - 1; END_IF; END_IF;
IF ABS(rWRB_Press_F7_Ch3 - rWRB_Press_F7_Ch1) > 6.0 THEN nDiscrepancyTimer_WRB_F7_Ch3 := nDiscrepancyTimer_WRB_F7_Ch3 + 1;
ELSE IF nDiscrepancyTimer_WRB_F7_Ch3 > 0 THEN nDiscrepancyTimer_WRB_F7_Ch3 := nDiscrepancyTimer_WRB_F7_Ch3 - 1; END_IF; END_IF;
bTMR_WRB_Press_F7_Ch1_OK := NOT (nDiscrepancyTimer_WRB_F7_Ch1 > 30 AND nDiscrepancyTimer_WRB_F7_Ch3 > 30);
bTMR_WRB_Press_F7_Ch2_OK := NOT (nDiscrepancyTimer_WRB_F7_Ch1 > 30 AND nDiscrepancyTimer_WRB_F7_Ch2 > 30);
bTMR_WRB_Press_F7_Ch3_OK := NOT (nDiscrepancyTimer_WRB_F7_Ch2 > 30 AND nDiscrepancyTimer_WRB_F7_Ch3 > 30);
IF bTMR_WRB_Press_F7_Ch1_OK AND bTMR_WRB_Press_F7_Ch2_OK AND bTMR_WRB_Press_F7_Ch3_OK THEN
    bTMR_WRB_Press_F7_Degraded := FALSE; bTMR_WRB_Press_F7_Fault := FALSE;
    IF (rWRB_Press_F7_Ch1 >= rWRB_Press_F7_Ch2 AND rWRB_Press_F7_Ch1 <= rWRB_Press_F7_Ch3) OR (rWRB_Press_F7_Ch1 >= rWRB_Press_F7_Ch3 AND rWRB_Press_F7_Ch1 <= rWRB_Press_F7_Ch2) THEN
        rTMR_WRB_Press_F7_Mid := rWRB_Press_F7_Ch1;
    ELSIF (rWRB_Press_F7_Ch2 >= rWRB_Press_F7_Ch1 AND rWRB_Press_F7_Ch2 <= rWRB_Press_F7_Ch3) OR (rWRB_Press_F7_Ch2 >= rWRB_Press_F7_Ch3 AND rWRB_Press_F7_Ch2 <= rWRB_Press_F7_Ch1) THEN
        rTMR_WRB_Press_F7_Mid := rWRB_Press_F7_Ch2;
    ELSE
        rTMR_WRB_Press_F7_Mid := rWRB_Press_F7_Ch3;
    END_IF;
ELSIF bTMR_WRB_Press_F7_Ch1_OK AND bTMR_WRB_Press_F7_Ch2_OK THEN
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := FALSE; rTMR_WRB_Press_F7_Mid := 0.5 * (rWRB_Press_F7_Ch1 + rWRB_Press_F7_Ch2);
ELSIF bTMR_WRB_Press_F7_Ch2_OK AND bTMR_WRB_Press_F7_Ch3_OK THEN
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := FALSE; rTMR_WRB_Press_F7_Mid := 0.5 * (rWRB_Press_F7_Ch2 + rWRB_Press_F7_Ch3);
ELSIF bTMR_WRB_Press_F7_Ch1_OK AND bTMR_WRB_Press_F7_Ch3_OK THEN
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := FALSE; rTMR_WRB_Press_F7_Mid := 0.5 * (rWRB_Press_F7_Ch1 + rWRB_Press_F7_Ch3);
ELSIF bTMR_WRB_Press_F7_Ch1_OK THEN
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := FALSE; rTMR_WRB_Press_F7_Mid := rWRB_Press_F7_Ch1;
ELSIF bTMR_WRB_Press_F7_Ch2_OK THEN
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := FALSE; rTMR_WRB_Press_F7_Mid := rWRB_Press_F7_Ch2;
ELSIF bTMR_WRB_Press_F7_Ch3_OK THEN
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := FALSE; rTMR_WRB_Press_F7_Mid := rWRB_Press_F7_Ch3;
ELSE
    bTMR_WRB_Press_F7_Degraded := TRUE; bTMR_WRB_Press_F7_Fault := TRUE; rTMR_WRB_Press_F7_Mid := rTMR_WRB_Press_F7_Prev;
END_IF;
IF (rTMR_WRB_Press_F7_Mid - rTMR_WRB_Press_F7_Prev) > 20.0 THEN rTMR_WRB_Press_F7_Mid := rTMR_WRB_Press_F7_Prev + 20.0;
ELSIF (rTMR_WRB_Press_F7_Mid - rTMR_WRB_Press_F7_Prev) < -20.0 THEN rTMR_WRB_Press_F7_Mid := rTMR_WRB_Press_F7_Prev - 20.0; END_IF;
rTMR_WRB_Press_F7_Prev := rTMR_WRB_Press_F7_Mid;


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & METALLURGICAL OBSERVERS           *)
(* Discrete Propagation: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k]                        *)
(* Rolling Physics: Sims Hot Rolling Force, Bland-Ford-Ellis Neutral Angle & Forward Slip,               *)
(* Hitchcock Flattened Roll Radius, Karman Strip Differential Equilibrium, Dynamic Looper Torque Balance*)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.1 STATE-SPACE MATRICES INITIALIZATION FOR LOOPERS L1 THROUGH L6                                    *)
(* 8 States: [theta (rad), omega (rad/s), sigma (MPa), v_in (m/s), v_out (m/s), dGap (um), Cth, T]    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Looper L1 State Transition Matrix A *)
aState_A_L1[1, 1] := 1.0; aState_A_L1[1, 2] := rSamplingTime_Ts; aState_A_L1[1, 3] := -0.00012; aState_A_L1[1, 4] := 0.0; aState_A_L1[1, 5] := 0.0; aState_A_L1[1, 6] := 0.0; aState_A_L1[1, 7] := 0.0; aState_A_L1[1, 8] := 0.0;
aState_A_L1[2, 1] := -18.5 * rSamplingTime_Ts; aState_A_L1[2, 2] := 1.0 - 4.2 * rSamplingTime_Ts; aState_A_L1[2, 3] := -0.45 * rSamplingTime_Ts; aState_A_L1[2, 4] := 0.0; aState_A_L1[2, 5] := 0.0; aState_A_L1[2, 6] := 0.0; aState_A_L1[2, 7] := 0.0; aState_A_L1[2, 8] := 0.0;
aState_A_L1[3, 1] := 125.0 * rSamplingTime_Ts; aState_A_L1[3, 2] := 18.0 * rSamplingTime_Ts; aState_A_L1[3, 3] := 1.0 - 0.85 * rSamplingTime_Ts; aState_A_L1[3, 4] := -8.5 * rSamplingTime_Ts; aState_A_L1[3, 5] := 8.5 * rSamplingTime_Ts; aState_A_L1[3, 6] := 0.0; aState_A_L1[3, 7] := 0.0; aState_A_L1[3, 8] := -0.02 * rSamplingTime_Ts;
aState_A_L1[4, 1] := 0.0; aState_A_L1[4, 2] := 0.0; aState_A_L1[4, 3] := 0.015 * rSamplingTime_Ts; aState_A_L1[4, 4] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L1[4, 5] := 0.0; aState_A_L1[4, 6] := -0.005 * rSamplingTime_Ts; aState_A_L1[4, 7] := 0.0; aState_A_L1[4, 8] := 0.0;
aState_A_L1[5, 1] := 0.0; aState_A_L1[5, 2] := 0.0; aState_A_L1[5, 3] := -0.012 * rSamplingTime_Ts; aState_A_L1[5, 4] := 0.0; aState_A_L1[5, 5] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L1[5, 6] := 0.004 * rSamplingTime_Ts; aState_A_L1[5, 7] := 0.0; aState_A_L1[5, 8] := 0.0;
aState_A_L1[6, 1] := 0.0; aState_A_L1[6, 2] := 0.0; aState_A_L1[6, 3] := 0.0; aState_A_L1[6, 4] := 0.0; aState_A_L1[6, 5] := 0.0; aState_A_L1[6, 6] := 1.0 - 15.0 * rSamplingTime_Ts; aState_A_L1[6, 7] := 0.05 * rSamplingTime_Ts; aState_A_L1[6, 8] := 0.0;
aState_A_L1[7, 1] := 0.0; aState_A_L1[7, 2] := 0.0; aState_A_L1[7, 3] := 0.0; aState_A_L1[7, 4] := 0.0; aState_A_L1[7, 5] := 0.0; aState_A_L1[7, 6] := 0.0; aState_A_L1[7, 7] := 1.0 - 0.005 * rSamplingTime_Ts; aState_A_L1[7, 8] := 0.0008 * rSamplingTime_Ts;
aState_A_L1[8, 1] := 0.0; aState_A_L1[8, 2] := 0.0; aState_A_L1[8, 3] := 0.0; aState_A_L1[8, 4] := 0.0; aState_A_L1[8, 5] := 0.0; aState_A_L1[8, 6] := 0.0; aState_A_L1[8, 7] := 0.0; aState_A_L1[8, 8] := 1.0 - 0.045 * rSamplingTime_Ts;
(* Looper L1 Input Coupling Matrix B *)
aState_B_L1[1, 1] := 0.0; aState_B_L1[1, 2] := 0.0; aState_B_L1[1, 3] := 0.0; aState_B_L1[1, 4] := 0.0;
aState_B_L1[2, 1] := 0.32 * rSamplingTime_Ts; aState_B_L1[2, 2] := 0.0; aState_B_L1[2, 3] := 0.0; aState_B_L1[2, 4] := 0.0;
aState_B_L1[3, 1] := 0.08 * rSamplingTime_Ts; aState_B_L1[3, 2] := 24.5 * rSamplingTime_Ts; aState_B_L1[3, 3] := 0.0; aState_B_L1[3, 4] := 0.0;
aState_B_L1[4, 1] := 0.0; aState_B_L1[4, 2] := 1.0 * rSamplingTime_Ts; aState_B_L1[4, 3] := 0.0; aState_B_L1[4, 4] := 0.0;
aState_B_L1[5, 1] := 0.0; aState_B_L1[5, 2] := 0.0; aState_B_L1[5, 3] := 0.02 * rSamplingTime_Ts; aState_B_L1[5, 4] := 0.0;
aState_B_L1[6, 1] := 0.0; aState_B_L1[6, 2] := 0.0; aState_B_L1[6, 3] := 1.25 * rSamplingTime_Ts; aState_B_L1[6, 4] := 0.05 * rSamplingTime_Ts;
aState_B_L1[7, 1] := 0.0; aState_B_L1[7, 2] := 0.0; aState_B_L1[7, 3] := 0.0; aState_B_L1[7, 4] := 0.0;
aState_B_L1[8, 1] := 0.0; aState_B_L1[8, 2] := 0.0; aState_B_L1[8, 3] := 0.0; aState_B_L1[8, 4] := 0.0;
(* Looper L1 Output Matrix C & Direct D *)
aState_C_L1[1, 1] := 1.0;
aState_C_L1[2, 2] := 1.0;
aState_C_L1[3, 3] := 1.0;
aState_C_L1[4, 4] := 1.0;
aState_C_L1[5, 5] := 1.0;
aState_C_L1[6, 6] := 1.0;
aState_C_L1[7, 7] := 1.0;
aState_C_L1[8, 8] := 1.0;

(* Looper L2 State Transition Matrix A *)
aState_A_L2[1, 1] := 1.0; aState_A_L2[1, 2] := rSamplingTime_Ts; aState_A_L2[1, 3] := -0.00012; aState_A_L2[1, 4] := 0.0; aState_A_L2[1, 5] := 0.0; aState_A_L2[1, 6] := 0.0; aState_A_L2[1, 7] := 0.0; aState_A_L2[1, 8] := 0.0;
aState_A_L2[2, 1] := -18.5 * rSamplingTime_Ts; aState_A_L2[2, 2] := 1.0 - 4.2 * rSamplingTime_Ts; aState_A_L2[2, 3] := -0.45 * rSamplingTime_Ts; aState_A_L2[2, 4] := 0.0; aState_A_L2[2, 5] := 0.0; aState_A_L2[2, 6] := 0.0; aState_A_L2[2, 7] := 0.0; aState_A_L2[2, 8] := 0.0;
aState_A_L2[3, 1] := 125.0 * rSamplingTime_Ts; aState_A_L2[3, 2] := 18.0 * rSamplingTime_Ts; aState_A_L2[3, 3] := 1.0 - 0.85 * rSamplingTime_Ts; aState_A_L2[3, 4] := -8.5 * rSamplingTime_Ts; aState_A_L2[3, 5] := 8.5 * rSamplingTime_Ts; aState_A_L2[3, 6] := 0.0; aState_A_L2[3, 7] := 0.0; aState_A_L2[3, 8] := -0.02 * rSamplingTime_Ts;
aState_A_L2[4, 1] := 0.0; aState_A_L2[4, 2] := 0.0; aState_A_L2[4, 3] := 0.015 * rSamplingTime_Ts; aState_A_L2[4, 4] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L2[4, 5] := 0.0; aState_A_L2[4, 6] := -0.005 * rSamplingTime_Ts; aState_A_L2[4, 7] := 0.0; aState_A_L2[4, 8] := 0.0;
aState_A_L2[5, 1] := 0.0; aState_A_L2[5, 2] := 0.0; aState_A_L2[5, 3] := -0.012 * rSamplingTime_Ts; aState_A_L2[5, 4] := 0.0; aState_A_L2[5, 5] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L2[5, 6] := 0.004 * rSamplingTime_Ts; aState_A_L2[5, 7] := 0.0; aState_A_L2[5, 8] := 0.0;
aState_A_L2[6, 1] := 0.0; aState_A_L2[6, 2] := 0.0; aState_A_L2[6, 3] := 0.0; aState_A_L2[6, 4] := 0.0; aState_A_L2[6, 5] := 0.0; aState_A_L2[6, 6] := 1.0 - 15.0 * rSamplingTime_Ts; aState_A_L2[6, 7] := 0.05 * rSamplingTime_Ts; aState_A_L2[6, 8] := 0.0;
aState_A_L2[7, 1] := 0.0; aState_A_L2[7, 2] := 0.0; aState_A_L2[7, 3] := 0.0; aState_A_L2[7, 4] := 0.0; aState_A_L2[7, 5] := 0.0; aState_A_L2[7, 6] := 0.0; aState_A_L2[7, 7] := 1.0 - 0.005 * rSamplingTime_Ts; aState_A_L2[7, 8] := 0.0008 * rSamplingTime_Ts;
aState_A_L2[8, 1] := 0.0; aState_A_L2[8, 2] := 0.0; aState_A_L2[8, 3] := 0.0; aState_A_L2[8, 4] := 0.0; aState_A_L2[8, 5] := 0.0; aState_A_L2[8, 6] := 0.0; aState_A_L2[8, 7] := 0.0; aState_A_L2[8, 8] := 1.0 - 0.045 * rSamplingTime_Ts;
(* Looper L2 Input Coupling Matrix B *)
aState_B_L2[1, 1] := 0.0; aState_B_L2[1, 2] := 0.0; aState_B_L2[1, 3] := 0.0; aState_B_L2[1, 4] := 0.0;
aState_B_L2[2, 1] := 0.32 * rSamplingTime_Ts; aState_B_L2[2, 2] := 0.0; aState_B_L2[2, 3] := 0.0; aState_B_L2[2, 4] := 0.0;
aState_B_L2[3, 1] := 0.08 * rSamplingTime_Ts; aState_B_L2[3, 2] := 24.5 * rSamplingTime_Ts; aState_B_L2[3, 3] := 0.0; aState_B_L2[3, 4] := 0.0;
aState_B_L2[4, 1] := 0.0; aState_B_L2[4, 2] := 1.0 * rSamplingTime_Ts; aState_B_L2[4, 3] := 0.0; aState_B_L2[4, 4] := 0.0;
aState_B_L2[5, 1] := 0.0; aState_B_L2[5, 2] := 0.0; aState_B_L2[5, 3] := 0.02 * rSamplingTime_Ts; aState_B_L2[5, 4] := 0.0;
aState_B_L2[6, 1] := 0.0; aState_B_L2[6, 2] := 0.0; aState_B_L2[6, 3] := 1.25 * rSamplingTime_Ts; aState_B_L2[6, 4] := 0.05 * rSamplingTime_Ts;
aState_B_L2[7, 1] := 0.0; aState_B_L2[7, 2] := 0.0; aState_B_L2[7, 3] := 0.0; aState_B_L2[7, 4] := 0.0;
aState_B_L2[8, 1] := 0.0; aState_B_L2[8, 2] := 0.0; aState_B_L2[8, 3] := 0.0; aState_B_L2[8, 4] := 0.0;
(* Looper L2 Output Matrix C & Direct D *)
aState_C_L2[1, 1] := 1.0;
aState_C_L2[2, 2] := 1.0;
aState_C_L2[3, 3] := 1.0;
aState_C_L2[4, 4] := 1.0;
aState_C_L2[5, 5] := 1.0;
aState_C_L2[6, 6] := 1.0;
aState_C_L2[7, 7] := 1.0;
aState_C_L2[8, 8] := 1.0;

(* Looper L3 State Transition Matrix A *)
aState_A_L3[1, 1] := 1.0; aState_A_L3[1, 2] := rSamplingTime_Ts; aState_A_L3[1, 3] := -0.00012; aState_A_L3[1, 4] := 0.0; aState_A_L3[1, 5] := 0.0; aState_A_L3[1, 6] := 0.0; aState_A_L3[1, 7] := 0.0; aState_A_L3[1, 8] := 0.0;
aState_A_L3[2, 1] := -18.5 * rSamplingTime_Ts; aState_A_L3[2, 2] := 1.0 - 4.2 * rSamplingTime_Ts; aState_A_L3[2, 3] := -0.45 * rSamplingTime_Ts; aState_A_L3[2, 4] := 0.0; aState_A_L3[2, 5] := 0.0; aState_A_L3[2, 6] := 0.0; aState_A_L3[2, 7] := 0.0; aState_A_L3[2, 8] := 0.0;
aState_A_L3[3, 1] := 125.0 * rSamplingTime_Ts; aState_A_L3[3, 2] := 18.0 * rSamplingTime_Ts; aState_A_L3[3, 3] := 1.0 - 0.85 * rSamplingTime_Ts; aState_A_L3[3, 4] := -8.5 * rSamplingTime_Ts; aState_A_L3[3, 5] := 8.5 * rSamplingTime_Ts; aState_A_L3[3, 6] := 0.0; aState_A_L3[3, 7] := 0.0; aState_A_L3[3, 8] := -0.02 * rSamplingTime_Ts;
aState_A_L3[4, 1] := 0.0; aState_A_L3[4, 2] := 0.0; aState_A_L3[4, 3] := 0.015 * rSamplingTime_Ts; aState_A_L3[4, 4] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L3[4, 5] := 0.0; aState_A_L3[4, 6] := -0.005 * rSamplingTime_Ts; aState_A_L3[4, 7] := 0.0; aState_A_L3[4, 8] := 0.0;
aState_A_L3[5, 1] := 0.0; aState_A_L3[5, 2] := 0.0; aState_A_L3[5, 3] := -0.012 * rSamplingTime_Ts; aState_A_L3[5, 4] := 0.0; aState_A_L3[5, 5] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L3[5, 6] := 0.004 * rSamplingTime_Ts; aState_A_L3[5, 7] := 0.0; aState_A_L3[5, 8] := 0.0;
aState_A_L3[6, 1] := 0.0; aState_A_L3[6, 2] := 0.0; aState_A_L3[6, 3] := 0.0; aState_A_L3[6, 4] := 0.0; aState_A_L3[6, 5] := 0.0; aState_A_L3[6, 6] := 1.0 - 15.0 * rSamplingTime_Ts; aState_A_L3[6, 7] := 0.05 * rSamplingTime_Ts; aState_A_L3[6, 8] := 0.0;
aState_A_L3[7, 1] := 0.0; aState_A_L3[7, 2] := 0.0; aState_A_L3[7, 3] := 0.0; aState_A_L3[7, 4] := 0.0; aState_A_L3[7, 5] := 0.0; aState_A_L3[7, 6] := 0.0; aState_A_L3[7, 7] := 1.0 - 0.005 * rSamplingTime_Ts; aState_A_L3[7, 8] := 0.0008 * rSamplingTime_Ts;
aState_A_L3[8, 1] := 0.0; aState_A_L3[8, 2] := 0.0; aState_A_L3[8, 3] := 0.0; aState_A_L3[8, 4] := 0.0; aState_A_L3[8, 5] := 0.0; aState_A_L3[8, 6] := 0.0; aState_A_L3[8, 7] := 0.0; aState_A_L3[8, 8] := 1.0 - 0.045 * rSamplingTime_Ts;
(* Looper L3 Input Coupling Matrix B *)
aState_B_L3[1, 1] := 0.0; aState_B_L3[1, 2] := 0.0; aState_B_L3[1, 3] := 0.0; aState_B_L3[1, 4] := 0.0;
aState_B_L3[2, 1] := 0.32 * rSamplingTime_Ts; aState_B_L3[2, 2] := 0.0; aState_B_L3[2, 3] := 0.0; aState_B_L3[2, 4] := 0.0;
aState_B_L3[3, 1] := 0.08 * rSamplingTime_Ts; aState_B_L3[3, 2] := 24.5 * rSamplingTime_Ts; aState_B_L3[3, 3] := 0.0; aState_B_L3[3, 4] := 0.0;
aState_B_L3[4, 1] := 0.0; aState_B_L3[4, 2] := 1.0 * rSamplingTime_Ts; aState_B_L3[4, 3] := 0.0; aState_B_L3[4, 4] := 0.0;
aState_B_L3[5, 1] := 0.0; aState_B_L3[5, 2] := 0.0; aState_B_L3[5, 3] := 0.02 * rSamplingTime_Ts; aState_B_L3[5, 4] := 0.0;
aState_B_L3[6, 1] := 0.0; aState_B_L3[6, 2] := 0.0; aState_B_L3[6, 3] := 1.25 * rSamplingTime_Ts; aState_B_L3[6, 4] := 0.05 * rSamplingTime_Ts;
aState_B_L3[7, 1] := 0.0; aState_B_L3[7, 2] := 0.0; aState_B_L3[7, 3] := 0.0; aState_B_L3[7, 4] := 0.0;
aState_B_L3[8, 1] := 0.0; aState_B_L3[8, 2] := 0.0; aState_B_L3[8, 3] := 0.0; aState_B_L3[8, 4] := 0.0;
(* Looper L3 Output Matrix C & Direct D *)
aState_C_L3[1, 1] := 1.0;
aState_C_L3[2, 2] := 1.0;
aState_C_L3[3, 3] := 1.0;
aState_C_L3[4, 4] := 1.0;
aState_C_L3[5, 5] := 1.0;
aState_C_L3[6, 6] := 1.0;
aState_C_L3[7, 7] := 1.0;
aState_C_L3[8, 8] := 1.0;

(* Looper L4 State Transition Matrix A *)
aState_A_L4[1, 1] := 1.0; aState_A_L4[1, 2] := rSamplingTime_Ts; aState_A_L4[1, 3] := -0.00012; aState_A_L4[1, 4] := 0.0; aState_A_L4[1, 5] := 0.0; aState_A_L4[1, 6] := 0.0; aState_A_L4[1, 7] := 0.0; aState_A_L4[1, 8] := 0.0;
aState_A_L4[2, 1] := -18.5 * rSamplingTime_Ts; aState_A_L4[2, 2] := 1.0 - 4.2 * rSamplingTime_Ts; aState_A_L4[2, 3] := -0.45 * rSamplingTime_Ts; aState_A_L4[2, 4] := 0.0; aState_A_L4[2, 5] := 0.0; aState_A_L4[2, 6] := 0.0; aState_A_L4[2, 7] := 0.0; aState_A_L4[2, 8] := 0.0;
aState_A_L4[3, 1] := 125.0 * rSamplingTime_Ts; aState_A_L4[3, 2] := 18.0 * rSamplingTime_Ts; aState_A_L4[3, 3] := 1.0 - 0.85 * rSamplingTime_Ts; aState_A_L4[3, 4] := -8.5 * rSamplingTime_Ts; aState_A_L4[3, 5] := 8.5 * rSamplingTime_Ts; aState_A_L4[3, 6] := 0.0; aState_A_L4[3, 7] := 0.0; aState_A_L4[3, 8] := -0.02 * rSamplingTime_Ts;
aState_A_L4[4, 1] := 0.0; aState_A_L4[4, 2] := 0.0; aState_A_L4[4, 3] := 0.015 * rSamplingTime_Ts; aState_A_L4[4, 4] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L4[4, 5] := 0.0; aState_A_L4[4, 6] := -0.005 * rSamplingTime_Ts; aState_A_L4[4, 7] := 0.0; aState_A_L4[4, 8] := 0.0;
aState_A_L4[5, 1] := 0.0; aState_A_L4[5, 2] := 0.0; aState_A_L4[5, 3] := -0.012 * rSamplingTime_Ts; aState_A_L4[5, 4] := 0.0; aState_A_L4[5, 5] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L4[5, 6] := 0.004 * rSamplingTime_Ts; aState_A_L4[5, 7] := 0.0; aState_A_L4[5, 8] := 0.0;
aState_A_L4[6, 1] := 0.0; aState_A_L4[6, 2] := 0.0; aState_A_L4[6, 3] := 0.0; aState_A_L4[6, 4] := 0.0; aState_A_L4[6, 5] := 0.0; aState_A_L4[6, 6] := 1.0 - 15.0 * rSamplingTime_Ts; aState_A_L4[6, 7] := 0.05 * rSamplingTime_Ts; aState_A_L4[6, 8] := 0.0;
aState_A_L4[7, 1] := 0.0; aState_A_L4[7, 2] := 0.0; aState_A_L4[7, 3] := 0.0; aState_A_L4[7, 4] := 0.0; aState_A_L4[7, 5] := 0.0; aState_A_L4[7, 6] := 0.0; aState_A_L4[7, 7] := 1.0 - 0.005 * rSamplingTime_Ts; aState_A_L4[7, 8] := 0.0008 * rSamplingTime_Ts;
aState_A_L4[8, 1] := 0.0; aState_A_L4[8, 2] := 0.0; aState_A_L4[8, 3] := 0.0; aState_A_L4[8, 4] := 0.0; aState_A_L4[8, 5] := 0.0; aState_A_L4[8, 6] := 0.0; aState_A_L4[8, 7] := 0.0; aState_A_L4[8, 8] := 1.0 - 0.045 * rSamplingTime_Ts;
(* Looper L4 Input Coupling Matrix B *)
aState_B_L4[1, 1] := 0.0; aState_B_L4[1, 2] := 0.0; aState_B_L4[1, 3] := 0.0; aState_B_L4[1, 4] := 0.0;
aState_B_L4[2, 1] := 0.32 * rSamplingTime_Ts; aState_B_L4[2, 2] := 0.0; aState_B_L4[2, 3] := 0.0; aState_B_L4[2, 4] := 0.0;
aState_B_L4[3, 1] := 0.08 * rSamplingTime_Ts; aState_B_L4[3, 2] := 24.5 * rSamplingTime_Ts; aState_B_L4[3, 3] := 0.0; aState_B_L4[3, 4] := 0.0;
aState_B_L4[4, 1] := 0.0; aState_B_L4[4, 2] := 1.0 * rSamplingTime_Ts; aState_B_L4[4, 3] := 0.0; aState_B_L4[4, 4] := 0.0;
aState_B_L4[5, 1] := 0.0; aState_B_L4[5, 2] := 0.0; aState_B_L4[5, 3] := 0.02 * rSamplingTime_Ts; aState_B_L4[5, 4] := 0.0;
aState_B_L4[6, 1] := 0.0; aState_B_L4[6, 2] := 0.0; aState_B_L4[6, 3] := 1.25 * rSamplingTime_Ts; aState_B_L4[6, 4] := 0.05 * rSamplingTime_Ts;
aState_B_L4[7, 1] := 0.0; aState_B_L4[7, 2] := 0.0; aState_B_L4[7, 3] := 0.0; aState_B_L4[7, 4] := 0.0;
aState_B_L4[8, 1] := 0.0; aState_B_L4[8, 2] := 0.0; aState_B_L4[8, 3] := 0.0; aState_B_L4[8, 4] := 0.0;
(* Looper L4 Output Matrix C & Direct D *)
aState_C_L4[1, 1] := 1.0;
aState_C_L4[2, 2] := 1.0;
aState_C_L4[3, 3] := 1.0;
aState_C_L4[4, 4] := 1.0;
aState_C_L4[5, 5] := 1.0;
aState_C_L4[6, 6] := 1.0;
aState_C_L4[7, 7] := 1.0;
aState_C_L4[8, 8] := 1.0;

(* Looper L5 State Transition Matrix A *)
aState_A_L5[1, 1] := 1.0; aState_A_L5[1, 2] := rSamplingTime_Ts; aState_A_L5[1, 3] := -0.00012; aState_A_L5[1, 4] := 0.0; aState_A_L5[1, 5] := 0.0; aState_A_L5[1, 6] := 0.0; aState_A_L5[1, 7] := 0.0; aState_A_L5[1, 8] := 0.0;
aState_A_L5[2, 1] := -18.5 * rSamplingTime_Ts; aState_A_L5[2, 2] := 1.0 - 4.2 * rSamplingTime_Ts; aState_A_L5[2, 3] := -0.45 * rSamplingTime_Ts; aState_A_L5[2, 4] := 0.0; aState_A_L5[2, 5] := 0.0; aState_A_L5[2, 6] := 0.0; aState_A_L5[2, 7] := 0.0; aState_A_L5[2, 8] := 0.0;
aState_A_L5[3, 1] := 125.0 * rSamplingTime_Ts; aState_A_L5[3, 2] := 18.0 * rSamplingTime_Ts; aState_A_L5[3, 3] := 1.0 - 0.85 * rSamplingTime_Ts; aState_A_L5[3, 4] := -8.5 * rSamplingTime_Ts; aState_A_L5[3, 5] := 8.5 * rSamplingTime_Ts; aState_A_L5[3, 6] := 0.0; aState_A_L5[3, 7] := 0.0; aState_A_L5[3, 8] := -0.02 * rSamplingTime_Ts;
aState_A_L5[4, 1] := 0.0; aState_A_L5[4, 2] := 0.0; aState_A_L5[4, 3] := 0.015 * rSamplingTime_Ts; aState_A_L5[4, 4] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L5[4, 5] := 0.0; aState_A_L5[4, 6] := -0.005 * rSamplingTime_Ts; aState_A_L5[4, 7] := 0.0; aState_A_L5[4, 8] := 0.0;
aState_A_L5[5, 1] := 0.0; aState_A_L5[5, 2] := 0.0; aState_A_L5[5, 3] := -0.012 * rSamplingTime_Ts; aState_A_L5[5, 4] := 0.0; aState_A_L5[5, 5] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L5[5, 6] := 0.004 * rSamplingTime_Ts; aState_A_L5[5, 7] := 0.0; aState_A_L5[5, 8] := 0.0;
aState_A_L5[6, 1] := 0.0; aState_A_L5[6, 2] := 0.0; aState_A_L5[6, 3] := 0.0; aState_A_L5[6, 4] := 0.0; aState_A_L5[6, 5] := 0.0; aState_A_L5[6, 6] := 1.0 - 15.0 * rSamplingTime_Ts; aState_A_L5[6, 7] := 0.05 * rSamplingTime_Ts; aState_A_L5[6, 8] := 0.0;
aState_A_L5[7, 1] := 0.0; aState_A_L5[7, 2] := 0.0; aState_A_L5[7, 3] := 0.0; aState_A_L5[7, 4] := 0.0; aState_A_L5[7, 5] := 0.0; aState_A_L5[7, 6] := 0.0; aState_A_L5[7, 7] := 1.0 - 0.005 * rSamplingTime_Ts; aState_A_L5[7, 8] := 0.0008 * rSamplingTime_Ts;
aState_A_L5[8, 1] := 0.0; aState_A_L5[8, 2] := 0.0; aState_A_L5[8, 3] := 0.0; aState_A_L5[8, 4] := 0.0; aState_A_L5[8, 5] := 0.0; aState_A_L5[8, 6] := 0.0; aState_A_L5[8, 7] := 0.0; aState_A_L5[8, 8] := 1.0 - 0.045 * rSamplingTime_Ts;
(* Looper L5 Input Coupling Matrix B *)
aState_B_L5[1, 1] := 0.0; aState_B_L5[1, 2] := 0.0; aState_B_L5[1, 3] := 0.0; aState_B_L5[1, 4] := 0.0;
aState_B_L5[2, 1] := 0.32 * rSamplingTime_Ts; aState_B_L5[2, 2] := 0.0; aState_B_L5[2, 3] := 0.0; aState_B_L5[2, 4] := 0.0;
aState_B_L5[3, 1] := 0.08 * rSamplingTime_Ts; aState_B_L5[3, 2] := 24.5 * rSamplingTime_Ts; aState_B_L5[3, 3] := 0.0; aState_B_L5[3, 4] := 0.0;
aState_B_L5[4, 1] := 0.0; aState_B_L5[4, 2] := 1.0 * rSamplingTime_Ts; aState_B_L5[4, 3] := 0.0; aState_B_L5[4, 4] := 0.0;
aState_B_L5[5, 1] := 0.0; aState_B_L5[5, 2] := 0.0; aState_B_L5[5, 3] := 0.02 * rSamplingTime_Ts; aState_B_L5[5, 4] := 0.0;
aState_B_L5[6, 1] := 0.0; aState_B_L5[6, 2] := 0.0; aState_B_L5[6, 3] := 1.25 * rSamplingTime_Ts; aState_B_L5[6, 4] := 0.05 * rSamplingTime_Ts;
aState_B_L5[7, 1] := 0.0; aState_B_L5[7, 2] := 0.0; aState_B_L5[7, 3] := 0.0; aState_B_L5[7, 4] := 0.0;
aState_B_L5[8, 1] := 0.0; aState_B_L5[8, 2] := 0.0; aState_B_L5[8, 3] := 0.0; aState_B_L5[8, 4] := 0.0;
(* Looper L5 Output Matrix C & Direct D *)
aState_C_L5[1, 1] := 1.0;
aState_C_L5[2, 2] := 1.0;
aState_C_L5[3, 3] := 1.0;
aState_C_L5[4, 4] := 1.0;
aState_C_L5[5, 5] := 1.0;
aState_C_L5[6, 6] := 1.0;
aState_C_L5[7, 7] := 1.0;
aState_C_L5[8, 8] := 1.0;

(* Looper L6 State Transition Matrix A *)
aState_A_L6[1, 1] := 1.0; aState_A_L6[1, 2] := rSamplingTime_Ts; aState_A_L6[1, 3] := -0.00012; aState_A_L6[1, 4] := 0.0; aState_A_L6[1, 5] := 0.0; aState_A_L6[1, 6] := 0.0; aState_A_L6[1, 7] := 0.0; aState_A_L6[1, 8] := 0.0;
aState_A_L6[2, 1] := -18.5 * rSamplingTime_Ts; aState_A_L6[2, 2] := 1.0 - 4.2 * rSamplingTime_Ts; aState_A_L6[2, 3] := -0.45 * rSamplingTime_Ts; aState_A_L6[2, 4] := 0.0; aState_A_L6[2, 5] := 0.0; aState_A_L6[2, 6] := 0.0; aState_A_L6[2, 7] := 0.0; aState_A_L6[2, 8] := 0.0;
aState_A_L6[3, 1] := 125.0 * rSamplingTime_Ts; aState_A_L6[3, 2] := 18.0 * rSamplingTime_Ts; aState_A_L6[3, 3] := 1.0 - 0.85 * rSamplingTime_Ts; aState_A_L6[3, 4] := -8.5 * rSamplingTime_Ts; aState_A_L6[3, 5] := 8.5 * rSamplingTime_Ts; aState_A_L6[3, 6] := 0.0; aState_A_L6[3, 7] := 0.0; aState_A_L6[3, 8] := -0.02 * rSamplingTime_Ts;
aState_A_L6[4, 1] := 0.0; aState_A_L6[4, 2] := 0.0; aState_A_L6[4, 3] := 0.015 * rSamplingTime_Ts; aState_A_L6[4, 4] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L6[4, 5] := 0.0; aState_A_L6[4, 6] := -0.005 * rSamplingTime_Ts; aState_A_L6[4, 7] := 0.0; aState_A_L6[4, 8] := 0.0;
aState_A_L6[5, 1] := 0.0; aState_A_L6[5, 2] := 0.0; aState_A_L6[5, 3] := -0.012 * rSamplingTime_Ts; aState_A_L6[5, 4] := 0.0; aState_A_L6[5, 5] := 1.0 - 2.5 * rSamplingTime_Ts; aState_A_L6[5, 6] := 0.004 * rSamplingTime_Ts; aState_A_L6[5, 7] := 0.0; aState_A_L6[5, 8] := 0.0;
aState_A_L6[6, 1] := 0.0; aState_A_L6[6, 2] := 0.0; aState_A_L6[6, 3] := 0.0; aState_A_L6[6, 4] := 0.0; aState_A_L6[6, 5] := 0.0; aState_A_L6[6, 6] := 1.0 - 15.0 * rSamplingTime_Ts; aState_A_L6[6, 7] := 0.05 * rSamplingTime_Ts; aState_A_L6[6, 8] := 0.0;
aState_A_L6[7, 1] := 0.0; aState_A_L6[7, 2] := 0.0; aState_A_L6[7, 3] := 0.0; aState_A_L6[7, 4] := 0.0; aState_A_L6[7, 5] := 0.0; aState_A_L6[7, 6] := 0.0; aState_A_L6[7, 7] := 1.0 - 0.005 * rSamplingTime_Ts; aState_A_L6[7, 8] := 0.0008 * rSamplingTime_Ts;
aState_A_L6[8, 1] := 0.0; aState_A_L6[8, 2] := 0.0; aState_A_L6[8, 3] := 0.0; aState_A_L6[8, 4] := 0.0; aState_A_L6[8, 5] := 0.0; aState_A_L6[8, 6] := 0.0; aState_A_L6[8, 7] := 0.0; aState_A_L6[8, 8] := 1.0 - 0.045 * rSamplingTime_Ts;
(* Looper L6 Input Coupling Matrix B *)
aState_B_L6[1, 1] := 0.0; aState_B_L6[1, 2] := 0.0; aState_B_L6[1, 3] := 0.0; aState_B_L6[1, 4] := 0.0;
aState_B_L6[2, 1] := 0.32 * rSamplingTime_Ts; aState_B_L6[2, 2] := 0.0; aState_B_L6[2, 3] := 0.0; aState_B_L6[2, 4] := 0.0;
aState_B_L6[3, 1] := 0.08 * rSamplingTime_Ts; aState_B_L6[3, 2] := 24.5 * rSamplingTime_Ts; aState_B_L6[3, 3] := 0.0; aState_B_L6[3, 4] := 0.0;
aState_B_L6[4, 1] := 0.0; aState_B_L6[4, 2] := 1.0 * rSamplingTime_Ts; aState_B_L6[4, 3] := 0.0; aState_B_L6[4, 4] := 0.0;
aState_B_L6[5, 1] := 0.0; aState_B_L6[5, 2] := 0.0; aState_B_L6[5, 3] := 0.02 * rSamplingTime_Ts; aState_B_L6[5, 4] := 0.0;
aState_B_L6[6, 1] := 0.0; aState_B_L6[6, 2] := 0.0; aState_B_L6[6, 3] := 1.25 * rSamplingTime_Ts; aState_B_L6[6, 4] := 0.05 * rSamplingTime_Ts;
aState_B_L6[7, 1] := 0.0; aState_B_L6[7, 2] := 0.0; aState_B_L6[7, 3] := 0.0; aState_B_L6[7, 4] := 0.0;
aState_B_L6[8, 1] := 0.0; aState_B_L6[8, 2] := 0.0; aState_B_L6[8, 3] := 0.0; aState_B_L6[8, 4] := 0.0;
(* Looper L6 Output Matrix C & Direct D *)
aState_C_L6[1, 1] := 1.0;
aState_C_L6[2, 2] := 1.0;
aState_C_L6[3, 3] := 1.0;
aState_C_L6[4, 4] := 1.0;
aState_C_L6[5, 5] := 1.0;
aState_C_L6[6, 6] := 1.0;
aState_C_L6[7, 7] := 1.0;
aState_C_L6[8, 8] := 1.0;

(* ==================================================================================================== *)
(* 2.2 ROLLING MILL METALLURGICAL MODELS ACROSS FINISHING STANDS F1 THROUGH F7                          *)
(* ==================================================================================================== *)
(* Stand F1 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F1 := rEntryBarThickness - rTargetGauge_F1;
IF rDraft_DeltaH_F1 < 0.1 THEN rDraft_DeltaH_F1 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F1 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z1_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F1 < 45.0 THEN rMeanFlowStress_F1 := 45.0; END_IF;
IF rMeanFlowStress_F1 > 380.0 THEN rMeanFlowStress_F1 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F1 := rWorkRollRadius_F1 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F1_Mid / (rEntryBarWidth * rDraft_DeltaH_F1 * 0.001)));
IF rFlattenedRadius_F1 < rWorkRollRadius_F1 THEN rFlattenedRadius_F1 := rWorkRollRadius_F1; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F1 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F1 / rDraft_DeltaH_F1) * ATAN(SQRT(rDraft_DeltaH_F1 / rTargetGauge_F1)) - 0.25 * (rFlattenedRadius_F1 / rDraft_DeltaH_F1) * LN((rTargetGauge_F1 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F1) / (rTargetGauge_F1 + rDraft_DeltaH_F1));
IF rSimsFactor_Qp_F1 < 1.0 THEN rSimsFactor_Qp_F1 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F1 := SQRT(rTargetGauge_F1 / rFlattenedRadius_F1) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F1 / rFlattenedRadius_F1) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F1 + rDraft_DeltaH_F1) / rTargetGauge_F1)));
IF rNeutralAngle_F1 < 0.001 THEN rNeutralAngle_F1 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F1 := (rFlattenedRadius_F1 / rTargetGauge_F1) * (1.0 - COS(rNeutralAngle_F1));
IF rForwardSlip_Calc_F1 < 0.005 THEN rForwardSlip_Calc_F1 := 0.005; END_IF;
IF rForwardSlip_Calc_F1 > 0.12 THEN rForwardSlip_Calc_F1 := 0.12; END_IF;
rForwardSlip_F1 := rForwardSlip_Calc_F1;
(* Stand F1 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F1 := (rMainDriveSpeed_SP_F1 * 0.10471975 * rWorkRollRadius_F1 * 0.001) * (1.0 + rForwardSlip_F1) + rSpeedTrim_F1;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F1 := (rEntryBarWidth * 0.001) * (rTargetGauge_F1 * 0.001) * rExitStripSpeed_F1;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F1 := rTMR_RollForce_F1_Mid / rNominalMillModulus_F1;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F1 := rThermalCrown_Calc_F1 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F1_Mid * 0.001 * rExitStripSpeed_F1 - 0.008 * rWorkRollCooling_Flow_SP_F1 * (rThermalCrown_Calc_F1 - 25.0));
IF rThermalCrown_Calc_F1 < 0.0 THEN rThermalCrown_Calc_F1 := 0.0; END_IF;
IF rThermalCrown_Calc_F1 > 250.0 THEN rThermalCrown_Calc_F1 := 250.0; END_IF;
rThermalCrown_F1 := rThermalCrown_Calc_F1;
rObsRollForce_F1 := rTMR_RollForce_F1_Mid;

(* Stand F2 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F2 := rTargetGauge_F1 - rTargetGauge_F2;
IF rDraft_DeltaH_F2 < 0.1 THEN rDraft_DeltaH_F2 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F2 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z2_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F2 < 45.0 THEN rMeanFlowStress_F2 := 45.0; END_IF;
IF rMeanFlowStress_F2 > 380.0 THEN rMeanFlowStress_F2 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F2 := rWorkRollRadius_F2 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F2_Mid / (rEntryBarWidth * rDraft_DeltaH_F2 * 0.001)));
IF rFlattenedRadius_F2 < rWorkRollRadius_F2 THEN rFlattenedRadius_F2 := rWorkRollRadius_F2; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F2 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F2 / rDraft_DeltaH_F2) * ATAN(SQRT(rDraft_DeltaH_F2 / rTargetGauge_F2)) - 0.25 * (rFlattenedRadius_F2 / rDraft_DeltaH_F2) * LN((rTargetGauge_F2 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F2) / (rTargetGauge_F2 + rDraft_DeltaH_F2));
IF rSimsFactor_Qp_F2 < 1.0 THEN rSimsFactor_Qp_F2 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F2 := SQRT(rTargetGauge_F2 / rFlattenedRadius_F2) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F2 / rFlattenedRadius_F2) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F2 + rDraft_DeltaH_F2) / rTargetGauge_F2)));
IF rNeutralAngle_F2 < 0.001 THEN rNeutralAngle_F2 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F2 := (rFlattenedRadius_F2 / rTargetGauge_F2) * (1.0 - COS(rNeutralAngle_F2));
IF rForwardSlip_Calc_F2 < 0.005 THEN rForwardSlip_Calc_F2 := 0.005; END_IF;
IF rForwardSlip_Calc_F2 > 0.12 THEN rForwardSlip_Calc_F2 := 0.12; END_IF;
rForwardSlip_F2 := rForwardSlip_Calc_F2;
(* Stand F2 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F2 := (rMainDriveSpeed_SP_F2 * 0.10471975 * rWorkRollRadius_F2 * 0.001) * (1.0 + rForwardSlip_F2) + rSpeedTrim_F2;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F2 := (rEntryBarWidth * 0.001) * (rTargetGauge_F2 * 0.001) * rExitStripSpeed_F2;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F2 := rTMR_RollForce_F2_Mid / rNominalMillModulus_F2;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F2 := rThermalCrown_Calc_F2 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F2_Mid * 0.001 * rExitStripSpeed_F2 - 0.008 * rWorkRollCooling_Flow_SP_F2 * (rThermalCrown_Calc_F2 - 25.0));
IF rThermalCrown_Calc_F2 < 0.0 THEN rThermalCrown_Calc_F2 := 0.0; END_IF;
IF rThermalCrown_Calc_F2 > 250.0 THEN rThermalCrown_Calc_F2 := 250.0; END_IF;
rThermalCrown_F2 := rThermalCrown_Calc_F2;
rObsRollForce_F2 := rTMR_RollForce_F2_Mid;

(* Stand F3 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F3 := rTargetGauge_F2 - rTargetGauge_F3;
IF rDraft_DeltaH_F3 < 0.1 THEN rDraft_DeltaH_F3 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F3 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z3_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F3 < 45.0 THEN rMeanFlowStress_F3 := 45.0; END_IF;
IF rMeanFlowStress_F3 > 380.0 THEN rMeanFlowStress_F3 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F3 := rWorkRollRadius_F3 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F3_Mid / (rEntryBarWidth * rDraft_DeltaH_F3 * 0.001)));
IF rFlattenedRadius_F3 < rWorkRollRadius_F3 THEN rFlattenedRadius_F3 := rWorkRollRadius_F3; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F3 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F3 / rDraft_DeltaH_F3) * ATAN(SQRT(rDraft_DeltaH_F3 / rTargetGauge_F3)) - 0.25 * (rFlattenedRadius_F3 / rDraft_DeltaH_F3) * LN((rTargetGauge_F3 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F3) / (rTargetGauge_F3 + rDraft_DeltaH_F3));
IF rSimsFactor_Qp_F3 < 1.0 THEN rSimsFactor_Qp_F3 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F3 := SQRT(rTargetGauge_F3 / rFlattenedRadius_F3) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F3 / rFlattenedRadius_F3) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F3 + rDraft_DeltaH_F3) / rTargetGauge_F3)));
IF rNeutralAngle_F3 < 0.001 THEN rNeutralAngle_F3 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F3 := (rFlattenedRadius_F3 / rTargetGauge_F3) * (1.0 - COS(rNeutralAngle_F3));
IF rForwardSlip_Calc_F3 < 0.005 THEN rForwardSlip_Calc_F3 := 0.005; END_IF;
IF rForwardSlip_Calc_F3 > 0.12 THEN rForwardSlip_Calc_F3 := 0.12; END_IF;
rForwardSlip_F3 := rForwardSlip_Calc_F3;
(* Stand F3 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F3 := (rMainDriveSpeed_SP_F3 * 0.10471975 * rWorkRollRadius_F3 * 0.001) * (1.0 + rForwardSlip_F3) + rSpeedTrim_F3;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F3 := (rEntryBarWidth * 0.001) * (rTargetGauge_F3 * 0.001) * rExitStripSpeed_F3;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F3 := rTMR_RollForce_F3_Mid / rNominalMillModulus_F3;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F3 := rThermalCrown_Calc_F3 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F3_Mid * 0.001 * rExitStripSpeed_F3 - 0.008 * rWorkRollCooling_Flow_SP_F3 * (rThermalCrown_Calc_F3 - 25.0));
IF rThermalCrown_Calc_F3 < 0.0 THEN rThermalCrown_Calc_F3 := 0.0; END_IF;
IF rThermalCrown_Calc_F3 > 250.0 THEN rThermalCrown_Calc_F3 := 250.0; END_IF;
rThermalCrown_F3 := rThermalCrown_Calc_F3;
rObsRollForce_F3 := rTMR_RollForce_F3_Mid;

(* Stand F4 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F4 := rTargetGauge_F3 - rTargetGauge_F4;
IF rDraft_DeltaH_F4 < 0.1 THEN rDraft_DeltaH_F4 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F4 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z4_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F4 < 45.0 THEN rMeanFlowStress_F4 := 45.0; END_IF;
IF rMeanFlowStress_F4 > 380.0 THEN rMeanFlowStress_F4 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F4 := rWorkRollRadius_F4 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F4_Mid / (rEntryBarWidth * rDraft_DeltaH_F4 * 0.001)));
IF rFlattenedRadius_F4 < rWorkRollRadius_F4 THEN rFlattenedRadius_F4 := rWorkRollRadius_F4; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F4 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F4 / rDraft_DeltaH_F4) * ATAN(SQRT(rDraft_DeltaH_F4 / rTargetGauge_F4)) - 0.25 * (rFlattenedRadius_F4 / rDraft_DeltaH_F4) * LN((rTargetGauge_F4 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F4) / (rTargetGauge_F4 + rDraft_DeltaH_F4));
IF rSimsFactor_Qp_F4 < 1.0 THEN rSimsFactor_Qp_F4 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F4 := SQRT(rTargetGauge_F4 / rFlattenedRadius_F4) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F4 / rFlattenedRadius_F4) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F4 + rDraft_DeltaH_F4) / rTargetGauge_F4)));
IF rNeutralAngle_F4 < 0.001 THEN rNeutralAngle_F4 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F4 := (rFlattenedRadius_F4 / rTargetGauge_F4) * (1.0 - COS(rNeutralAngle_F4));
IF rForwardSlip_Calc_F4 < 0.005 THEN rForwardSlip_Calc_F4 := 0.005; END_IF;
IF rForwardSlip_Calc_F4 > 0.12 THEN rForwardSlip_Calc_F4 := 0.12; END_IF;
rForwardSlip_F4 := rForwardSlip_Calc_F4;
(* Stand F4 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F4 := (rMainDriveSpeed_SP_F4 * 0.10471975 * rWorkRollRadius_F4 * 0.001) * (1.0 + rForwardSlip_F4) + rSpeedTrim_F4;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F4 := (rEntryBarWidth * 0.001) * (rTargetGauge_F4 * 0.001) * rExitStripSpeed_F4;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F4 := rTMR_RollForce_F4_Mid / rNominalMillModulus_F4;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F4 := rThermalCrown_Calc_F4 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F4_Mid * 0.001 * rExitStripSpeed_F4 - 0.008 * rWorkRollCooling_Flow_SP_F4 * (rThermalCrown_Calc_F4 - 25.0));
IF rThermalCrown_Calc_F4 < 0.0 THEN rThermalCrown_Calc_F4 := 0.0; END_IF;
IF rThermalCrown_Calc_F4 > 250.0 THEN rThermalCrown_Calc_F4 := 250.0; END_IF;
rThermalCrown_F4 := rThermalCrown_Calc_F4;
rObsRollForce_F4 := rTMR_RollForce_F4_Mid;

(* Stand F5 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F5 := rTargetGauge_F4 - rTargetGauge_F5;
IF rDraft_DeltaH_F5 < 0.1 THEN rDraft_DeltaH_F5 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F5 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z5_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F5 < 45.0 THEN rMeanFlowStress_F5 := 45.0; END_IF;
IF rMeanFlowStress_F5 > 380.0 THEN rMeanFlowStress_F5 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F5 := rWorkRollRadius_F5 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F5_Mid / (rEntryBarWidth * rDraft_DeltaH_F5 * 0.001)));
IF rFlattenedRadius_F5 < rWorkRollRadius_F5 THEN rFlattenedRadius_F5 := rWorkRollRadius_F5; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F5 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F5 / rDraft_DeltaH_F5) * ATAN(SQRT(rDraft_DeltaH_F5 / rTargetGauge_F5)) - 0.25 * (rFlattenedRadius_F5 / rDraft_DeltaH_F5) * LN((rTargetGauge_F5 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F5) / (rTargetGauge_F5 + rDraft_DeltaH_F5));
IF rSimsFactor_Qp_F5 < 1.0 THEN rSimsFactor_Qp_F5 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F5 := SQRT(rTargetGauge_F5 / rFlattenedRadius_F5) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F5 / rFlattenedRadius_F5) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F5 + rDraft_DeltaH_F5) / rTargetGauge_F5)));
IF rNeutralAngle_F5 < 0.001 THEN rNeutralAngle_F5 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F5 := (rFlattenedRadius_F5 / rTargetGauge_F5) * (1.0 - COS(rNeutralAngle_F5));
IF rForwardSlip_Calc_F5 < 0.005 THEN rForwardSlip_Calc_F5 := 0.005; END_IF;
IF rForwardSlip_Calc_F5 > 0.12 THEN rForwardSlip_Calc_F5 := 0.12; END_IF;
rForwardSlip_F5 := rForwardSlip_Calc_F5;
(* Stand F5 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F5 := (rMainDriveSpeed_SP_F5 * 0.10471975 * rWorkRollRadius_F5 * 0.001) * (1.0 + rForwardSlip_F5) + rSpeedTrim_F5;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F5 := (rEntryBarWidth * 0.001) * (rTargetGauge_F5 * 0.001) * rExitStripSpeed_F5;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F5 := rTMR_RollForce_F5_Mid / rNominalMillModulus_F5;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F5 := rThermalCrown_Calc_F5 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F5_Mid * 0.001 * rExitStripSpeed_F5 - 0.008 * rWorkRollCooling_Flow_SP_F5 * (rThermalCrown_Calc_F5 - 25.0));
IF rThermalCrown_Calc_F5 < 0.0 THEN rThermalCrown_Calc_F5 := 0.0; END_IF;
IF rThermalCrown_Calc_F5 > 250.0 THEN rThermalCrown_Calc_F5 := 250.0; END_IF;
rThermalCrown_F5 := rThermalCrown_Calc_F5;
rObsRollForce_F5 := rTMR_RollForce_F5_Mid;

(* Stand F6 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F6 := rTargetGauge_F5 - rTargetGauge_F6;
IF rDraft_DeltaH_F6 < 0.1 THEN rDraft_DeltaH_F6 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F6 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z6_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F6 < 45.0 THEN rMeanFlowStress_F6 := 45.0; END_IF;
IF rMeanFlowStress_F6 > 380.0 THEN rMeanFlowStress_F6 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F6 := rWorkRollRadius_F6 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F6_Mid / (rEntryBarWidth * rDraft_DeltaH_F6 * 0.001)));
IF rFlattenedRadius_F6 < rWorkRollRadius_F6 THEN rFlattenedRadius_F6 := rWorkRollRadius_F6; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F6 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F6 / rDraft_DeltaH_F6) * ATAN(SQRT(rDraft_DeltaH_F6 / rTargetGauge_F6)) - 0.25 * (rFlattenedRadius_F6 / rDraft_DeltaH_F6) * LN((rTargetGauge_F6 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F6) / (rTargetGauge_F6 + rDraft_DeltaH_F6));
IF rSimsFactor_Qp_F6 < 1.0 THEN rSimsFactor_Qp_F6 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F6 := SQRT(rTargetGauge_F6 / rFlattenedRadius_F6) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F6 / rFlattenedRadius_F6) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F6 + rDraft_DeltaH_F6) / rTargetGauge_F6)));
IF rNeutralAngle_F6 < 0.001 THEN rNeutralAngle_F6 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F6 := (rFlattenedRadius_F6 / rTargetGauge_F6) * (1.0 - COS(rNeutralAngle_F6));
IF rForwardSlip_Calc_F6 < 0.005 THEN rForwardSlip_Calc_F6 := 0.005; END_IF;
IF rForwardSlip_Calc_F6 > 0.12 THEN rForwardSlip_Calc_F6 := 0.12; END_IF;
rForwardSlip_F6 := rForwardSlip_Calc_F6;
(* Stand F6 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F6 := (rMainDriveSpeed_SP_F6 * 0.10471975 * rWorkRollRadius_F6 * 0.001) * (1.0 + rForwardSlip_F6) + rSpeedTrim_F6;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F6 := (rEntryBarWidth * 0.001) * (rTargetGauge_F6 * 0.001) * rExitStripSpeed_F6;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F6 := rTMR_RollForce_F6_Mid / rNominalMillModulus_F6;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F6 := rThermalCrown_Calc_F6 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F6_Mid * 0.001 * rExitStripSpeed_F6 - 0.008 * rWorkRollCooling_Flow_SP_F6 * (rThermalCrown_Calc_F6 - 25.0));
IF rThermalCrown_Calc_F6 < 0.0 THEN rThermalCrown_Calc_F6 := 0.0; END_IF;
IF rThermalCrown_Calc_F6 > 250.0 THEN rThermalCrown_Calc_F6 := 250.0; END_IF;
rThermalCrown_F6 := rThermalCrown_Calc_F6;
rObsRollForce_F6 := rTMR_RollForce_F6_Mid;

(* Stand F7 Metallurgy & Roll Bite Kinetics *)
rDraft_DeltaH_F7 := rTargetGauge_F6 - rTargetGauge_F7;
IF rDraft_DeltaH_F7 < 0.1 THEN rDraft_DeltaH_F7 := 0.1; END_IF;
(* Mean Austenitic Flow Stress k_fm [MPa] using Shida/Hensel-Spittel Model *)
rMeanFlowStress_F7 := rAusteniteFlowStress_k0 * EXP(rDynamicRecrystallizationEnergy / (8.314 * (rTMR_StripTemp_Z6_Mid + 273.15))) * (1.0 + 0.15 * rCarbonEquivalent);
IF rMeanFlowStress_F7 < 45.0 THEN rMeanFlowStress_F7 := 45.0; END_IF;
IF rMeanFlowStress_F7 > 380.0 THEN rMeanFlowStress_F7 := 380.0; END_IF;
(* Hitchcock Elastic Roll Flattening Radius R' [mm] *)
rFlattenedRadius_F7 := rWorkRollRadius_F7 * (1.0 + (16.0 * (1.0 - rSteelPoissonsRatio * rSteelPoissonsRatio) / (rPI * rSteelYoungsModulus_Hot * 1000.0)) * (rTMR_RollForce_F7_Mid / (rEntryBarWidth * rDraft_DeltaH_F7 * 0.001)));
IF rFlattenedRadius_F7 < rWorkRollRadius_F7 THEN rFlattenedRadius_F7 := rWorkRollRadius_F7; END_IF;
(* Sims Geometrical Roll Pressure Factor Q_p *)
rSimsFactor_Qp_F7 := 0.785398 + 0.5 * SQRT(rFlattenedRadius_F7 / rDraft_DeltaH_F7) * ATAN(SQRT(rDraft_DeltaH_F7 / rTargetGauge_F7)) - 0.25 * (rFlattenedRadius_F7 / rDraft_DeltaH_F7) * LN((rTargetGauge_F7 + rFrictionCoeff_RollBite * rFrictionCoeff_RollBite * rFlattenedRadius_F7) / (rTargetGauge_F7 + rDraft_DeltaH_F7));
IF rSimsFactor_Qp_F7 < 1.0 THEN rSimsFactor_Qp_F7 := 1.0; END_IF;
(* Bland-Ford-Ellis Roll Bite Neutral Angle phi_n [rad] *)
rNeutralAngle_F7 := SQRT(rTargetGauge_F7 / rFlattenedRadius_F7) * TAN(0.5 * (0.5 * SQRT(rDraft_DeltaH_F7 / rFlattenedRadius_F7) - (1.0 / (2.0 * rFrictionCoeff_RollBite)) * LN((rTargetGauge_F7 + rDraft_DeltaH_F7) / rTargetGauge_F7)));
IF rNeutralAngle_F7 < 0.001 THEN rNeutralAngle_F7 := 0.001; END_IF;
(* Calculated Forward Slip Ratio f_calc [-] *)
rForwardSlip_Calc_F7 := (rFlattenedRadius_F7 / rTargetGauge_F7) * (1.0 - COS(rNeutralAngle_F7));
IF rForwardSlip_Calc_F7 < 0.005 THEN rForwardSlip_Calc_F7 := 0.005; END_IF;
IF rForwardSlip_Calc_F7 > 0.12 THEN rForwardSlip_Calc_F7 := 0.12; END_IF;
rForwardSlip_F7 := rForwardSlip_Calc_F7;
(* Stand F7 Exit Strip Longitudinal Speed [m/s] *)
rExitStripSpeed_F7 := (rMainDriveSpeed_SP_F7 * 0.10471975 * rWorkRollRadius_F7 * 0.001) * (1.0 + rForwardSlip_F7) + rSpeedTrim_F7;
(* Volumetric Mass Flow Rate w * h * v [m3/s] *)
rMassFlow_F7 := (rEntryBarWidth * 0.001) * (rTargetGauge_F7 * 0.001) * rExitStripSpeed_F7;
(* Mill Housing Elastic Stretch S_mill = P / M [mm] *)
rMillStretch_F7 := rTMR_RollForce_F7_Mid / rNominalMillModulus_F7;
(* Work Roll Thermal Crown Dynamic Expansion C_th [um] *)
rThermalCrown_Calc_F7 := rThermalCrown_Calc_F7 + rSamplingTime_Ts * (0.012 * rTMR_RollForce_F7_Mid * 0.001 * rExitStripSpeed_F7 - 0.008 * rWorkRollCooling_Flow_SP_F7 * (rThermalCrown_Calc_F7 - 25.0));
IF rThermalCrown_Calc_F7 < 0.0 THEN rThermalCrown_Calc_F7 := 0.0; END_IF;
IF rThermalCrown_Calc_F7 > 250.0 THEN rThermalCrown_Calc_F7 := 250.0; END_IF;
rThermalCrown_F7 := rThermalCrown_Calc_F7;
rObsRollForce_F7 := rTMR_RollForce_F7_Mid;

(* ==================================================================================================== *)
(* 2.3 LOOPER TORQUE BALANCE & INTER-STAND SPECIFIC TENSION OBSERVER (LOOPERS L1 THROUGH L6)            *)
(* Dynamic Torque Balance: J * d(omega)/dt = M_cyl - M_tare - M_bend - M_fric - M_strip                 *)
(* Specific Tension Inversion: sigma = T / (w * h) [MPa]                                                *)
(* ==================================================================================================== *)
(* Looper L1 Geometry & Torque Reconstruction *)
rObsLooperAngle_L1 := rTMR_LooperAngle_L1_Mid;
rTempCalc_Var1 := rObsLooperAngle_L1 * rDegToRad;
rLooperLiftHeight_L1 := rLooperArmLength_L1 * SIN(rTempCalc_Var1) - rPassLineOffset_L1;
IF rLooperLiftHeight_L1 < 0.0 THEN rLooperLiftHeight_L1 := 0.0; END_IF;
rStripWrapAngle_Entry_L1 := ATAN(rLooperLiftHeight_L1 / (0.5 * rInterStandDistance_L1));
rStripWrapAngle_Exit_L1 := ATAN(rLooperLiftHeight_L1 / (0.5 * rInterStandDistance_L1));
(* Cylinder Hydraulic Driving Torque M_cyl [kN.m] *)
rTorque_Cyl_L1 := (rTMR_LooperPress_L1_Mid * 100.0) * (0.015) * (rLooperArmLength_L1 * 0.001 * COS(rTempCalc_Var1)) * 0.1;
(* Mechanical Tare Gravity Torque M_tare [kN.m] *)
rTorque_Tare_L1 := (rLooperRollMass_L1 * rGravitationalAcc * (rLooperArmLength_L1 * 0.001) * COS(rTempCalc_Var1)) * 0.001;
(* Strip Plastic Bending Resistance Torque M_bend [kN.m] *)
rTorque_Bend_L1 := (rEntryBarWidth * rTargetGauge_F1 * rTargetGauge_F1 * rMeanFlowStress_F1 / (4.0 * 250.0)) * (rLooperArmLength_L1 * 0.001) * 0.000001;
(* Pivot Friction Torque M_fric [kN.m] *)
rTorque_Fric_L1 := 0.035 * (ABS(rTorque_Cyl_L1) + 1.2);
(* Net Strip Longitudinal Reaction Torque M_strip [kN.m] *)
rTorque_Strip_L1 := rTorque_Cyl_L1 - rTorque_Tare_L1 - rTorque_Bend_L1 - rTorque_Fric_L1;
IF rTorque_Strip_L1 < 0.05 THEN rTorque_Strip_L1 := 0.05; END_IF;
(* Invert for Strip Total Tension T_total [kN] *)
rTempCalc_Var2 := SIN(rStripWrapAngle_Entry_L1) + SIN(rStripWrapAngle_Exit_L1);
IF rTempCalc_Var2 < 0.02 THEN rTempCalc_Var2 := 0.02; END_IF;
rObsStripTotalTension_L1 := rTorque_Strip_L1 / ((rLooperArmLength_L1 * 0.001) * rTempCalc_Var2);
IF rObsStripTotalTension_L1 < 1.0 THEN rObsStripTotalTension_L1 := 1.0; END_IF;
(* Specific Inter-Stand Tension sigma = T / (w * h) [MPa] *)
rObservedTension_Raw_L1 := (rObsStripTotalTension_L1 * 1000.0) / (rEntryBarWidth * rTargetGauge_F1);
(* First-Order Low-Pass Filter on Observed Tension *)
rObsSpecificTension_L1 := rObsSpecificTension_L1 + 0.15 * (rObservedTension_Raw_L1 - rObsSpecificTension_L1);
rObsLooperContactForce_L1 := rObsStripTotalTension_L1 * rTempCalc_Var2;
rObsStripTemp_Z1 := rTMR_StripTemp_Z1_Mid;
rObsLooperOmega_L1 := (rObsLooperAngle_L1 - rTMR_LooperAngle_L1_Prev) * rSamplingTime_Inv;

(* Looper L2 Geometry & Torque Reconstruction *)
rObsLooperAngle_L2 := rTMR_LooperAngle_L2_Mid;
rTempCalc_Var1 := rObsLooperAngle_L2 * rDegToRad;
rLooperLiftHeight_L2 := rLooperArmLength_L2 * SIN(rTempCalc_Var1) - rPassLineOffset_L2;
IF rLooperLiftHeight_L2 < 0.0 THEN rLooperLiftHeight_L2 := 0.0; END_IF;
rStripWrapAngle_Entry_L2 := ATAN(rLooperLiftHeight_L2 / (0.5 * rInterStandDistance_L2));
rStripWrapAngle_Exit_L2 := ATAN(rLooperLiftHeight_L2 / (0.5 * rInterStandDistance_L2));
(* Cylinder Hydraulic Driving Torque M_cyl [kN.m] *)
rTorque_Cyl_L2 := (rTMR_LooperPress_L2_Mid * 100.0) * (0.015) * (rLooperArmLength_L2 * 0.001 * COS(rTempCalc_Var1)) * 0.1;
(* Mechanical Tare Gravity Torque M_tare [kN.m] *)
rTorque_Tare_L2 := (rLooperRollMass_L2 * rGravitationalAcc * (rLooperArmLength_L2 * 0.001) * COS(rTempCalc_Var1)) * 0.001;
(* Strip Plastic Bending Resistance Torque M_bend [kN.m] *)
rTorque_Bend_L2 := (rEntryBarWidth * rTargetGauge_F2 * rTargetGauge_F2 * rMeanFlowStress_F2 / (4.0 * 250.0)) * (rLooperArmLength_L2 * 0.001) * 0.000001;
(* Pivot Friction Torque M_fric [kN.m] *)
rTorque_Fric_L2 := 0.035 * (ABS(rTorque_Cyl_L2) + 1.2);
(* Net Strip Longitudinal Reaction Torque M_strip [kN.m] *)
rTorque_Strip_L2 := rTorque_Cyl_L2 - rTorque_Tare_L2 - rTorque_Bend_L2 - rTorque_Fric_L2;
IF rTorque_Strip_L2 < 0.05 THEN rTorque_Strip_L2 := 0.05; END_IF;
(* Invert for Strip Total Tension T_total [kN] *)
rTempCalc_Var2 := SIN(rStripWrapAngle_Entry_L2) + SIN(rStripWrapAngle_Exit_L2);
IF rTempCalc_Var2 < 0.02 THEN rTempCalc_Var2 := 0.02; END_IF;
rObsStripTotalTension_L2 := rTorque_Strip_L2 / ((rLooperArmLength_L2 * 0.001) * rTempCalc_Var2);
IF rObsStripTotalTension_L2 < 1.0 THEN rObsStripTotalTension_L2 := 1.0; END_IF;
(* Specific Inter-Stand Tension sigma = T / (w * h) [MPa] *)
rObservedTension_Raw_L2 := (rObsStripTotalTension_L2 * 1000.0) / (rEntryBarWidth * rTargetGauge_F2);
(* First-Order Low-Pass Filter on Observed Tension *)
rObsSpecificTension_L2 := rObsSpecificTension_L2 + 0.15 * (rObservedTension_Raw_L2 - rObsSpecificTension_L2);
rObsLooperContactForce_L2 := rObsStripTotalTension_L2 * rTempCalc_Var2;
rObsStripTemp_Z2 := rTMR_StripTemp_Z2_Mid;
rObsLooperOmega_L2 := (rObsLooperAngle_L2 - rTMR_LooperAngle_L2_Prev) * rSamplingTime_Inv;

(* Looper L3 Geometry & Torque Reconstruction *)
rObsLooperAngle_L3 := rTMR_LooperAngle_L3_Mid;
rTempCalc_Var1 := rObsLooperAngle_L3 * rDegToRad;
rLooperLiftHeight_L3 := rLooperArmLength_L3 * SIN(rTempCalc_Var1) - rPassLineOffset_L3;
IF rLooperLiftHeight_L3 < 0.0 THEN rLooperLiftHeight_L3 := 0.0; END_IF;
rStripWrapAngle_Entry_L3 := ATAN(rLooperLiftHeight_L3 / (0.5 * rInterStandDistance_L3));
rStripWrapAngle_Exit_L3 := ATAN(rLooperLiftHeight_L3 / (0.5 * rInterStandDistance_L3));
(* Cylinder Hydraulic Driving Torque M_cyl [kN.m] *)
rTorque_Cyl_L3 := (rTMR_LooperPress_L3_Mid * 100.0) * (0.015) * (rLooperArmLength_L3 * 0.001 * COS(rTempCalc_Var1)) * 0.1;
(* Mechanical Tare Gravity Torque M_tare [kN.m] *)
rTorque_Tare_L3 := (rLooperRollMass_L3 * rGravitationalAcc * (rLooperArmLength_L3 * 0.001) * COS(rTempCalc_Var1)) * 0.001;
(* Strip Plastic Bending Resistance Torque M_bend [kN.m] *)
rTorque_Bend_L3 := (rEntryBarWidth * rTargetGauge_F3 * rTargetGauge_F3 * rMeanFlowStress_F3 / (4.0 * 250.0)) * (rLooperArmLength_L3 * 0.001) * 0.000001;
(* Pivot Friction Torque M_fric [kN.m] *)
rTorque_Fric_L3 := 0.035 * (ABS(rTorque_Cyl_L3) + 1.2);
(* Net Strip Longitudinal Reaction Torque M_strip [kN.m] *)
rTorque_Strip_L3 := rTorque_Cyl_L3 - rTorque_Tare_L3 - rTorque_Bend_L3 - rTorque_Fric_L3;
IF rTorque_Strip_L3 < 0.05 THEN rTorque_Strip_L3 := 0.05; END_IF;
(* Invert for Strip Total Tension T_total [kN] *)
rTempCalc_Var2 := SIN(rStripWrapAngle_Entry_L3) + SIN(rStripWrapAngle_Exit_L3);
IF rTempCalc_Var2 < 0.02 THEN rTempCalc_Var2 := 0.02; END_IF;
rObsStripTotalTension_L3 := rTorque_Strip_L3 / ((rLooperArmLength_L3 * 0.001) * rTempCalc_Var2);
IF rObsStripTotalTension_L3 < 1.0 THEN rObsStripTotalTension_L3 := 1.0; END_IF;
(* Specific Inter-Stand Tension sigma = T / (w * h) [MPa] *)
rObservedTension_Raw_L3 := (rObsStripTotalTension_L3 * 1000.0) / (rEntryBarWidth * rTargetGauge_F3);
(* First-Order Low-Pass Filter on Observed Tension *)
rObsSpecificTension_L3 := rObsSpecificTension_L3 + 0.15 * (rObservedTension_Raw_L3 - rObsSpecificTension_L3);
rObsLooperContactForce_L3 := rObsStripTotalTension_L3 * rTempCalc_Var2;
rObsStripTemp_Z3 := rTMR_StripTemp_Z3_Mid;
rObsLooperOmega_L3 := (rObsLooperAngle_L3 - rTMR_LooperAngle_L3_Prev) * rSamplingTime_Inv;

(* Looper L4 Geometry & Torque Reconstruction *)
rObsLooperAngle_L4 := rTMR_LooperAngle_L4_Mid;
rTempCalc_Var1 := rObsLooperAngle_L4 * rDegToRad;
rLooperLiftHeight_L4 := rLooperArmLength_L4 * SIN(rTempCalc_Var1) - rPassLineOffset_L4;
IF rLooperLiftHeight_L4 < 0.0 THEN rLooperLiftHeight_L4 := 0.0; END_IF;
rStripWrapAngle_Entry_L4 := ATAN(rLooperLiftHeight_L4 / (0.5 * rInterStandDistance_L4));
rStripWrapAngle_Exit_L4 := ATAN(rLooperLiftHeight_L4 / (0.5 * rInterStandDistance_L4));
(* Cylinder Hydraulic Driving Torque M_cyl [kN.m] *)
rTorque_Cyl_L4 := (rTMR_LooperPress_L4_Mid * 100.0) * (0.015) * (rLooperArmLength_L4 * 0.001 * COS(rTempCalc_Var1)) * 0.1;
(* Mechanical Tare Gravity Torque M_tare [kN.m] *)
rTorque_Tare_L4 := (rLooperRollMass_L4 * rGravitationalAcc * (rLooperArmLength_L4 * 0.001) * COS(rTempCalc_Var1)) * 0.001;
(* Strip Plastic Bending Resistance Torque M_bend [kN.m] *)
rTorque_Bend_L4 := (rEntryBarWidth * rTargetGauge_F4 * rTargetGauge_F4 * rMeanFlowStress_F4 / (4.0 * 250.0)) * (rLooperArmLength_L4 * 0.001) * 0.000001;
(* Pivot Friction Torque M_fric [kN.m] *)
rTorque_Fric_L4 := 0.035 * (ABS(rTorque_Cyl_L4) + 1.2);
(* Net Strip Longitudinal Reaction Torque M_strip [kN.m] *)
rTorque_Strip_L4 := rTorque_Cyl_L4 - rTorque_Tare_L4 - rTorque_Bend_L4 - rTorque_Fric_L4;
IF rTorque_Strip_L4 < 0.05 THEN rTorque_Strip_L4 := 0.05; END_IF;
(* Invert for Strip Total Tension T_total [kN] *)
rTempCalc_Var2 := SIN(rStripWrapAngle_Entry_L4) + SIN(rStripWrapAngle_Exit_L4);
IF rTempCalc_Var2 < 0.02 THEN rTempCalc_Var2 := 0.02; END_IF;
rObsStripTotalTension_L4 := rTorque_Strip_L4 / ((rLooperArmLength_L4 * 0.001) * rTempCalc_Var2);
IF rObsStripTotalTension_L4 < 1.0 THEN rObsStripTotalTension_L4 := 1.0; END_IF;
(* Specific Inter-Stand Tension sigma = T / (w * h) [MPa] *)
rObservedTension_Raw_L4 := (rObsStripTotalTension_L4 * 1000.0) / (rEntryBarWidth * rTargetGauge_F4);
(* First-Order Low-Pass Filter on Observed Tension *)
rObsSpecificTension_L4 := rObsSpecificTension_L4 + 0.15 * (rObservedTension_Raw_L4 - rObsSpecificTension_L4);
rObsLooperContactForce_L4 := rObsStripTotalTension_L4 * rTempCalc_Var2;
rObsStripTemp_Z4 := rTMR_StripTemp_Z4_Mid;
rObsLooperOmega_L4 := (rObsLooperAngle_L4 - rTMR_LooperAngle_L4_Prev) * rSamplingTime_Inv;

(* Looper L5 Geometry & Torque Reconstruction *)
rObsLooperAngle_L5 := rTMR_LooperAngle_L5_Mid;
rTempCalc_Var1 := rObsLooperAngle_L5 * rDegToRad;
rLooperLiftHeight_L5 := rLooperArmLength_L5 * SIN(rTempCalc_Var1) - rPassLineOffset_L5;
IF rLooperLiftHeight_L5 < 0.0 THEN rLooperLiftHeight_L5 := 0.0; END_IF;
rStripWrapAngle_Entry_L5 := ATAN(rLooperLiftHeight_L5 / (0.5 * rInterStandDistance_L5));
rStripWrapAngle_Exit_L5 := ATAN(rLooperLiftHeight_L5 / (0.5 * rInterStandDistance_L5));
(* Cylinder Hydraulic Driving Torque M_cyl [kN.m] *)
rTorque_Cyl_L5 := (rTMR_LooperPress_L5_Mid * 100.0) * (0.015) * (rLooperArmLength_L5 * 0.001 * COS(rTempCalc_Var1)) * 0.1;
(* Mechanical Tare Gravity Torque M_tare [kN.m] *)
rTorque_Tare_L5 := (rLooperRollMass_L5 * rGravitationalAcc * (rLooperArmLength_L5 * 0.001) * COS(rTempCalc_Var1)) * 0.001;
(* Strip Plastic Bending Resistance Torque M_bend [kN.m] *)
rTorque_Bend_L5 := (rEntryBarWidth * rTargetGauge_F5 * rTargetGauge_F5 * rMeanFlowStress_F5 / (4.0 * 250.0)) * (rLooperArmLength_L5 * 0.001) * 0.000001;
(* Pivot Friction Torque M_fric [kN.m] *)
rTorque_Fric_L5 := 0.035 * (ABS(rTorque_Cyl_L5) + 1.2);
(* Net Strip Longitudinal Reaction Torque M_strip [kN.m] *)
rTorque_Strip_L5 := rTorque_Cyl_L5 - rTorque_Tare_L5 - rTorque_Bend_L5 - rTorque_Fric_L5;
IF rTorque_Strip_L5 < 0.05 THEN rTorque_Strip_L5 := 0.05; END_IF;
(* Invert for Strip Total Tension T_total [kN] *)
rTempCalc_Var2 := SIN(rStripWrapAngle_Entry_L5) + SIN(rStripWrapAngle_Exit_L5);
IF rTempCalc_Var2 < 0.02 THEN rTempCalc_Var2 := 0.02; END_IF;
rObsStripTotalTension_L5 := rTorque_Strip_L5 / ((rLooperArmLength_L5 * 0.001) * rTempCalc_Var2);
IF rObsStripTotalTension_L5 < 1.0 THEN rObsStripTotalTension_L5 := 1.0; END_IF;
(* Specific Inter-Stand Tension sigma = T / (w * h) [MPa] *)
rObservedTension_Raw_L5 := (rObsStripTotalTension_L5 * 1000.0) / (rEntryBarWidth * rTargetGauge_F5);
(* First-Order Low-Pass Filter on Observed Tension *)
rObsSpecificTension_L5 := rObsSpecificTension_L5 + 0.15 * (rObservedTension_Raw_L5 - rObsSpecificTension_L5);
rObsLooperContactForce_L5 := rObsStripTotalTension_L5 * rTempCalc_Var2;
rObsStripTemp_Z5 := rTMR_StripTemp_Z5_Mid;
rObsLooperOmega_L5 := (rObsLooperAngle_L5 - rTMR_LooperAngle_L5_Prev) * rSamplingTime_Inv;

(* Looper L6 Geometry & Torque Reconstruction *)
rObsLooperAngle_L6 := rTMR_LooperAngle_L6_Mid;
rTempCalc_Var1 := rObsLooperAngle_L6 * rDegToRad;
rLooperLiftHeight_L6 := rLooperArmLength_L6 * SIN(rTempCalc_Var1) - rPassLineOffset_L6;
IF rLooperLiftHeight_L6 < 0.0 THEN rLooperLiftHeight_L6 := 0.0; END_IF;
rStripWrapAngle_Entry_L6 := ATAN(rLooperLiftHeight_L6 / (0.5 * rInterStandDistance_L6));
rStripWrapAngle_Exit_L6 := ATAN(rLooperLiftHeight_L6 / (0.5 * rInterStandDistance_L6));
(* Cylinder Hydraulic Driving Torque M_cyl [kN.m] *)
rTorque_Cyl_L6 := (rTMR_LooperPress_L6_Mid * 100.0) * (0.015) * (rLooperArmLength_L6 * 0.001 * COS(rTempCalc_Var1)) * 0.1;
(* Mechanical Tare Gravity Torque M_tare [kN.m] *)
rTorque_Tare_L6 := (rLooperRollMass_L6 * rGravitationalAcc * (rLooperArmLength_L6 * 0.001) * COS(rTempCalc_Var1)) * 0.001;
(* Strip Plastic Bending Resistance Torque M_bend [kN.m] *)
rTorque_Bend_L6 := (rEntryBarWidth * rTargetGauge_F6 * rTargetGauge_F6 * rMeanFlowStress_F6 / (4.0 * 250.0)) * (rLooperArmLength_L6 * 0.001) * 0.000001;
(* Pivot Friction Torque M_fric [kN.m] *)
rTorque_Fric_L6 := 0.035 * (ABS(rTorque_Cyl_L6) + 1.2);
(* Net Strip Longitudinal Reaction Torque M_strip [kN.m] *)
rTorque_Strip_L6 := rTorque_Cyl_L6 - rTorque_Tare_L6 - rTorque_Bend_L6 - rTorque_Fric_L6;
IF rTorque_Strip_L6 < 0.05 THEN rTorque_Strip_L6 := 0.05; END_IF;
(* Invert for Strip Total Tension T_total [kN] *)
rTempCalc_Var2 := SIN(rStripWrapAngle_Entry_L6) + SIN(rStripWrapAngle_Exit_L6);
IF rTempCalc_Var2 < 0.02 THEN rTempCalc_Var2 := 0.02; END_IF;
rObsStripTotalTension_L6 := rTorque_Strip_L6 / ((rLooperArmLength_L6 * 0.001) * rTempCalc_Var2);
IF rObsStripTotalTension_L6 < 1.0 THEN rObsStripTotalTension_L6 := 1.0; END_IF;
(* Specific Inter-Stand Tension sigma = T / (w * h) [MPa] *)
rObservedTension_Raw_L6 := (rObsStripTotalTension_L6 * 1000.0) / (rEntryBarWidth * rTargetGauge_F6);
(* First-Order Low-Pass Filter on Observed Tension *)
rObsSpecificTension_L6 := rObsSpecificTension_L6 + 0.15 * (rObservedTension_Raw_L6 - rObsSpecificTension_L6);
rObsLooperContactForce_L6 := rObsStripTotalTension_L6 * rTempCalc_Var2;
rObsStripTemp_Z6 := rTMR_StripTemp_Z6_Mid;
rObsLooperOmega_L6 := (rObsLooperAngle_L6 - rTMR_LooperAngle_L6_Prev) * rSamplingTime_Inv;

(* ==================================================================================================== *)
(* 2.4 DISCRETE STATE PROPAGATION x[k+1] = A * x[k] + B * u[k] FOR LOOPERS L1 THROUGH L6               *)
(* ==================================================================================================== *)
(* Looper L1 State Vector Update *)
x_State_L1[1] := rObsLooperAngle_L1 * rDegToRad;
x_State_L1[2] := rObsLooperOmega_L1 * rDegToRad;
x_State_L1[3] := rObsSpecificTension_L1;
x_State_L1[4] := rExitStripSpeed_F1;
x_State_L1[5] := rExitStripSpeed_F2;
x_State_L1[6] := rRollGapTrim_F1;
x_State_L1[7] := rThermalCrown_F1;
x_State_L1[8] := rObsStripTemp_Z1;
u_Input_L1[1] := rLooperServoCurrent_L1;
u_Input_L1[2] := rSpeedTrim_F1;
u_Input_L1[3] := rRollGapTrim_F1;
u_Input_L1[4] := rWRB_ServoCurrent_F1;
x_StateNext_L1[1] := (aState_A_L1[1, 1] * x_State_L1[1] + aState_A_L1[1, 2] * x_State_L1[2] + aState_A_L1[1, 3] * x_State_L1[3] + aState_A_L1[1, 4] * x_State_L1[4] + aState_A_L1[1, 5] * x_State_L1[5] + aState_A_L1[1, 6] * x_State_L1[6] + aState_A_L1[1, 7] * x_State_L1[7] + aState_A_L1[1, 8] * x_State_L1[8]) + (aState_B_L1[1, 1] * u_Input_L1[1] + aState_B_L1[1, 2] * u_Input_L1[2] + aState_B_L1[1, 3] * u_Input_L1[3] + aState_B_L1[1, 4] * u_Input_L1[4]);
x_StateNext_L1[2] := (aState_A_L1[2, 1] * x_State_L1[1] + aState_A_L1[2, 2] * x_State_L1[2] + aState_A_L1[2, 3] * x_State_L1[3] + aState_A_L1[2, 4] * x_State_L1[4] + aState_A_L1[2, 5] * x_State_L1[5] + aState_A_L1[2, 6] * x_State_L1[6] + aState_A_L1[2, 7] * x_State_L1[7] + aState_A_L1[2, 8] * x_State_L1[8]) + (aState_B_L1[2, 1] * u_Input_L1[1] + aState_B_L1[2, 2] * u_Input_L1[2] + aState_B_L1[2, 3] * u_Input_L1[3] + aState_B_L1[2, 4] * u_Input_L1[4]);
x_StateNext_L1[3] := (aState_A_L1[3, 1] * x_State_L1[1] + aState_A_L1[3, 2] * x_State_L1[2] + aState_A_L1[3, 3] * x_State_L1[3] + aState_A_L1[3, 4] * x_State_L1[4] + aState_A_L1[3, 5] * x_State_L1[5] + aState_A_L1[3, 6] * x_State_L1[6] + aState_A_L1[3, 7] * x_State_L1[7] + aState_A_L1[3, 8] * x_State_L1[8]) + (aState_B_L1[3, 1] * u_Input_L1[1] + aState_B_L1[3, 2] * u_Input_L1[2] + aState_B_L1[3, 3] * u_Input_L1[3] + aState_B_L1[3, 4] * u_Input_L1[4]);
x_StateNext_L1[4] := (aState_A_L1[4, 1] * x_State_L1[1] + aState_A_L1[4, 2] * x_State_L1[2] + aState_A_L1[4, 3] * x_State_L1[3] + aState_A_L1[4, 4] * x_State_L1[4] + aState_A_L1[4, 5] * x_State_L1[5] + aState_A_L1[4, 6] * x_State_L1[6] + aState_A_L1[4, 7] * x_State_L1[7] + aState_A_L1[4, 8] * x_State_L1[8]) + (aState_B_L1[4, 1] * u_Input_L1[1] + aState_B_L1[4, 2] * u_Input_L1[2] + aState_B_L1[4, 3] * u_Input_L1[3] + aState_B_L1[4, 4] * u_Input_L1[4]);
x_StateNext_L1[5] := (aState_A_L1[5, 1] * x_State_L1[1] + aState_A_L1[5, 2] * x_State_L1[2] + aState_A_L1[5, 3] * x_State_L1[3] + aState_A_L1[5, 4] * x_State_L1[4] + aState_A_L1[5, 5] * x_State_L1[5] + aState_A_L1[5, 6] * x_State_L1[6] + aState_A_L1[5, 7] * x_State_L1[7] + aState_A_L1[5, 8] * x_State_L1[8]) + (aState_B_L1[5, 1] * u_Input_L1[1] + aState_B_L1[5, 2] * u_Input_L1[2] + aState_B_L1[5, 3] * u_Input_L1[3] + aState_B_L1[5, 4] * u_Input_L1[4]);
x_StateNext_L1[6] := (aState_A_L1[6, 1] * x_State_L1[1] + aState_A_L1[6, 2] * x_State_L1[2] + aState_A_L1[6, 3] * x_State_L1[3] + aState_A_L1[6, 4] * x_State_L1[4] + aState_A_L1[6, 5] * x_State_L1[5] + aState_A_L1[6, 6] * x_State_L1[6] + aState_A_L1[6, 7] * x_State_L1[7] + aState_A_L1[6, 8] * x_State_L1[8]) + (aState_B_L1[6, 1] * u_Input_L1[1] + aState_B_L1[6, 2] * u_Input_L1[2] + aState_B_L1[6, 3] * u_Input_L1[3] + aState_B_L1[6, 4] * u_Input_L1[4]);
x_StateNext_L1[7] := (aState_A_L1[7, 1] * x_State_L1[1] + aState_A_L1[7, 2] * x_State_L1[2] + aState_A_L1[7, 3] * x_State_L1[3] + aState_A_L1[7, 4] * x_State_L1[4] + aState_A_L1[7, 5] * x_State_L1[5] + aState_A_L1[7, 6] * x_State_L1[6] + aState_A_L1[7, 7] * x_State_L1[7] + aState_A_L1[7, 8] * x_State_L1[8]) + (aState_B_L1[7, 1] * u_Input_L1[1] + aState_B_L1[7, 2] * u_Input_L1[2] + aState_B_L1[7, 3] * u_Input_L1[3] + aState_B_L1[7, 4] * u_Input_L1[4]);
x_StateNext_L1[8] := (aState_A_L1[8, 1] * x_State_L1[1] + aState_A_L1[8, 2] * x_State_L1[2] + aState_A_L1[8, 3] * x_State_L1[3] + aState_A_L1[8, 4] * x_State_L1[4] + aState_A_L1[8, 5] * x_State_L1[5] + aState_A_L1[8, 6] * x_State_L1[6] + aState_A_L1[8, 7] * x_State_L1[7] + aState_A_L1[8, 8] * x_State_L1[8]) + (aState_B_L1[8, 1] * u_Input_L1[1] + aState_B_L1[8, 2] * u_Input_L1[2] + aState_B_L1[8, 3] * u_Input_L1[3] + aState_B_L1[8, 4] * u_Input_L1[4]);

(* Looper L2 State Vector Update *)
x_State_L2[1] := rObsLooperAngle_L2 * rDegToRad;
x_State_L2[2] := rObsLooperOmega_L2 * rDegToRad;
x_State_L2[3] := rObsSpecificTension_L2;
x_State_L2[4] := rExitStripSpeed_F2;
x_State_L2[5] := rExitStripSpeed_F3;
x_State_L2[6] := rRollGapTrim_F2;
x_State_L2[7] := rThermalCrown_F2;
x_State_L2[8] := rObsStripTemp_Z2;
u_Input_L2[1] := rLooperServoCurrent_L2;
u_Input_L2[2] := rSpeedTrim_F2;
u_Input_L2[3] := rRollGapTrim_F2;
u_Input_L2[4] := rWRB_ServoCurrent_F2;
x_StateNext_L2[1] := (aState_A_L2[1, 1] * x_State_L2[1] + aState_A_L2[1, 2] * x_State_L2[2] + aState_A_L2[1, 3] * x_State_L2[3] + aState_A_L2[1, 4] * x_State_L2[4] + aState_A_L2[1, 5] * x_State_L2[5] + aState_A_L2[1, 6] * x_State_L2[6] + aState_A_L2[1, 7] * x_State_L2[7] + aState_A_L2[1, 8] * x_State_L2[8]) + (aState_B_L2[1, 1] * u_Input_L2[1] + aState_B_L2[1, 2] * u_Input_L2[2] + aState_B_L2[1, 3] * u_Input_L2[3] + aState_B_L2[1, 4] * u_Input_L2[4]);
x_StateNext_L2[2] := (aState_A_L2[2, 1] * x_State_L2[1] + aState_A_L2[2, 2] * x_State_L2[2] + aState_A_L2[2, 3] * x_State_L2[3] + aState_A_L2[2, 4] * x_State_L2[4] + aState_A_L2[2, 5] * x_State_L2[5] + aState_A_L2[2, 6] * x_State_L2[6] + aState_A_L2[2, 7] * x_State_L2[7] + aState_A_L2[2, 8] * x_State_L2[8]) + (aState_B_L2[2, 1] * u_Input_L2[1] + aState_B_L2[2, 2] * u_Input_L2[2] + aState_B_L2[2, 3] * u_Input_L2[3] + aState_B_L2[2, 4] * u_Input_L2[4]);
x_StateNext_L2[3] := (aState_A_L2[3, 1] * x_State_L2[1] + aState_A_L2[3, 2] * x_State_L2[2] + aState_A_L2[3, 3] * x_State_L2[3] + aState_A_L2[3, 4] * x_State_L2[4] + aState_A_L2[3, 5] * x_State_L2[5] + aState_A_L2[3, 6] * x_State_L2[6] + aState_A_L2[3, 7] * x_State_L2[7] + aState_A_L2[3, 8] * x_State_L2[8]) + (aState_B_L2[3, 1] * u_Input_L2[1] + aState_B_L2[3, 2] * u_Input_L2[2] + aState_B_L2[3, 3] * u_Input_L2[3] + aState_B_L2[3, 4] * u_Input_L2[4]);
x_StateNext_L2[4] := (aState_A_L2[4, 1] * x_State_L2[1] + aState_A_L2[4, 2] * x_State_L2[2] + aState_A_L2[4, 3] * x_State_L2[3] + aState_A_L2[4, 4] * x_State_L2[4] + aState_A_L2[4, 5] * x_State_L2[5] + aState_A_L2[4, 6] * x_State_L2[6] + aState_A_L2[4, 7] * x_State_L2[7] + aState_A_L2[4, 8] * x_State_L2[8]) + (aState_B_L2[4, 1] * u_Input_L2[1] + aState_B_L2[4, 2] * u_Input_L2[2] + aState_B_L2[4, 3] * u_Input_L2[3] + aState_B_L2[4, 4] * u_Input_L2[4]);
x_StateNext_L2[5] := (aState_A_L2[5, 1] * x_State_L2[1] + aState_A_L2[5, 2] * x_State_L2[2] + aState_A_L2[5, 3] * x_State_L2[3] + aState_A_L2[5, 4] * x_State_L2[4] + aState_A_L2[5, 5] * x_State_L2[5] + aState_A_L2[5, 6] * x_State_L2[6] + aState_A_L2[5, 7] * x_State_L2[7] + aState_A_L2[5, 8] * x_State_L2[8]) + (aState_B_L2[5, 1] * u_Input_L2[1] + aState_B_L2[5, 2] * u_Input_L2[2] + aState_B_L2[5, 3] * u_Input_L2[3] + aState_B_L2[5, 4] * u_Input_L2[4]);
x_StateNext_L2[6] := (aState_A_L2[6, 1] * x_State_L2[1] + aState_A_L2[6, 2] * x_State_L2[2] + aState_A_L2[6, 3] * x_State_L2[3] + aState_A_L2[6, 4] * x_State_L2[4] + aState_A_L2[6, 5] * x_State_L2[5] + aState_A_L2[6, 6] * x_State_L2[6] + aState_A_L2[6, 7] * x_State_L2[7] + aState_A_L2[6, 8] * x_State_L2[8]) + (aState_B_L2[6, 1] * u_Input_L2[1] + aState_B_L2[6, 2] * u_Input_L2[2] + aState_B_L2[6, 3] * u_Input_L2[3] + aState_B_L2[6, 4] * u_Input_L2[4]);
x_StateNext_L2[7] := (aState_A_L2[7, 1] * x_State_L2[1] + aState_A_L2[7, 2] * x_State_L2[2] + aState_A_L2[7, 3] * x_State_L2[3] + aState_A_L2[7, 4] * x_State_L2[4] + aState_A_L2[7, 5] * x_State_L2[5] + aState_A_L2[7, 6] * x_State_L2[6] + aState_A_L2[7, 7] * x_State_L2[7] + aState_A_L2[7, 8] * x_State_L2[8]) + (aState_B_L2[7, 1] * u_Input_L2[1] + aState_B_L2[7, 2] * u_Input_L2[2] + aState_B_L2[7, 3] * u_Input_L2[3] + aState_B_L2[7, 4] * u_Input_L2[4]);
x_StateNext_L2[8] := (aState_A_L2[8, 1] * x_State_L2[1] + aState_A_L2[8, 2] * x_State_L2[2] + aState_A_L2[8, 3] * x_State_L2[3] + aState_A_L2[8, 4] * x_State_L2[4] + aState_A_L2[8, 5] * x_State_L2[5] + aState_A_L2[8, 6] * x_State_L2[6] + aState_A_L2[8, 7] * x_State_L2[7] + aState_A_L2[8, 8] * x_State_L2[8]) + (aState_B_L2[8, 1] * u_Input_L2[1] + aState_B_L2[8, 2] * u_Input_L2[2] + aState_B_L2[8, 3] * u_Input_L2[3] + aState_B_L2[8, 4] * u_Input_L2[4]);

(* Looper L3 State Vector Update *)
x_State_L3[1] := rObsLooperAngle_L3 * rDegToRad;
x_State_L3[2] := rObsLooperOmega_L3 * rDegToRad;
x_State_L3[3] := rObsSpecificTension_L3;
x_State_L3[4] := rExitStripSpeed_F3;
x_State_L3[5] := rExitStripSpeed_F4;
x_State_L3[6] := rRollGapTrim_F3;
x_State_L3[7] := rThermalCrown_F3;
x_State_L3[8] := rObsStripTemp_Z3;
u_Input_L3[1] := rLooperServoCurrent_L3;
u_Input_L3[2] := rSpeedTrim_F3;
u_Input_L3[3] := rRollGapTrim_F3;
u_Input_L3[4] := rWRB_ServoCurrent_F3;
x_StateNext_L3[1] := (aState_A_L3[1, 1] * x_State_L3[1] + aState_A_L3[1, 2] * x_State_L3[2] + aState_A_L3[1, 3] * x_State_L3[3] + aState_A_L3[1, 4] * x_State_L3[4] + aState_A_L3[1, 5] * x_State_L3[5] + aState_A_L3[1, 6] * x_State_L3[6] + aState_A_L3[1, 7] * x_State_L3[7] + aState_A_L3[1, 8] * x_State_L3[8]) + (aState_B_L3[1, 1] * u_Input_L3[1] + aState_B_L3[1, 2] * u_Input_L3[2] + aState_B_L3[1, 3] * u_Input_L3[3] + aState_B_L3[1, 4] * u_Input_L3[4]);
x_StateNext_L3[2] := (aState_A_L3[2, 1] * x_State_L3[1] + aState_A_L3[2, 2] * x_State_L3[2] + aState_A_L3[2, 3] * x_State_L3[3] + aState_A_L3[2, 4] * x_State_L3[4] + aState_A_L3[2, 5] * x_State_L3[5] + aState_A_L3[2, 6] * x_State_L3[6] + aState_A_L3[2, 7] * x_State_L3[7] + aState_A_L3[2, 8] * x_State_L3[8]) + (aState_B_L3[2, 1] * u_Input_L3[1] + aState_B_L3[2, 2] * u_Input_L3[2] + aState_B_L3[2, 3] * u_Input_L3[3] + aState_B_L3[2, 4] * u_Input_L3[4]);
x_StateNext_L3[3] := (aState_A_L3[3, 1] * x_State_L3[1] + aState_A_L3[3, 2] * x_State_L3[2] + aState_A_L3[3, 3] * x_State_L3[3] + aState_A_L3[3, 4] * x_State_L3[4] + aState_A_L3[3, 5] * x_State_L3[5] + aState_A_L3[3, 6] * x_State_L3[6] + aState_A_L3[3, 7] * x_State_L3[7] + aState_A_L3[3, 8] * x_State_L3[8]) + (aState_B_L3[3, 1] * u_Input_L3[1] + aState_B_L3[3, 2] * u_Input_L3[2] + aState_B_L3[3, 3] * u_Input_L3[3] + aState_B_L3[3, 4] * u_Input_L3[4]);
x_StateNext_L3[4] := (aState_A_L3[4, 1] * x_State_L3[1] + aState_A_L3[4, 2] * x_State_L3[2] + aState_A_L3[4, 3] * x_State_L3[3] + aState_A_L3[4, 4] * x_State_L3[4] + aState_A_L3[4, 5] * x_State_L3[5] + aState_A_L3[4, 6] * x_State_L3[6] + aState_A_L3[4, 7] * x_State_L3[7] + aState_A_L3[4, 8] * x_State_L3[8]) + (aState_B_L3[4, 1] * u_Input_L3[1] + aState_B_L3[4, 2] * u_Input_L3[2] + aState_B_L3[4, 3] * u_Input_L3[3] + aState_B_L3[4, 4] * u_Input_L3[4]);
x_StateNext_L3[5] := (aState_A_L3[5, 1] * x_State_L3[1] + aState_A_L3[5, 2] * x_State_L3[2] + aState_A_L3[5, 3] * x_State_L3[3] + aState_A_L3[5, 4] * x_State_L3[4] + aState_A_L3[5, 5] * x_State_L3[5] + aState_A_L3[5, 6] * x_State_L3[6] + aState_A_L3[5, 7] * x_State_L3[7] + aState_A_L3[5, 8] * x_State_L3[8]) + (aState_B_L3[5, 1] * u_Input_L3[1] + aState_B_L3[5, 2] * u_Input_L3[2] + aState_B_L3[5, 3] * u_Input_L3[3] + aState_B_L3[5, 4] * u_Input_L3[4]);
x_StateNext_L3[6] := (aState_A_L3[6, 1] * x_State_L3[1] + aState_A_L3[6, 2] * x_State_L3[2] + aState_A_L3[6, 3] * x_State_L3[3] + aState_A_L3[6, 4] * x_State_L3[4] + aState_A_L3[6, 5] * x_State_L3[5] + aState_A_L3[6, 6] * x_State_L3[6] + aState_A_L3[6, 7] * x_State_L3[7] + aState_A_L3[6, 8] * x_State_L3[8]) + (aState_B_L3[6, 1] * u_Input_L3[1] + aState_B_L3[6, 2] * u_Input_L3[2] + aState_B_L3[6, 3] * u_Input_L3[3] + aState_B_L3[6, 4] * u_Input_L3[4]);
x_StateNext_L3[7] := (aState_A_L3[7, 1] * x_State_L3[1] + aState_A_L3[7, 2] * x_State_L3[2] + aState_A_L3[7, 3] * x_State_L3[3] + aState_A_L3[7, 4] * x_State_L3[4] + aState_A_L3[7, 5] * x_State_L3[5] + aState_A_L3[7, 6] * x_State_L3[6] + aState_A_L3[7, 7] * x_State_L3[7] + aState_A_L3[7, 8] * x_State_L3[8]) + (aState_B_L3[7, 1] * u_Input_L3[1] + aState_B_L3[7, 2] * u_Input_L3[2] + aState_B_L3[7, 3] * u_Input_L3[3] + aState_B_L3[7, 4] * u_Input_L3[4]);
x_StateNext_L3[8] := (aState_A_L3[8, 1] * x_State_L3[1] + aState_A_L3[8, 2] * x_State_L3[2] + aState_A_L3[8, 3] * x_State_L3[3] + aState_A_L3[8, 4] * x_State_L3[4] + aState_A_L3[8, 5] * x_State_L3[5] + aState_A_L3[8, 6] * x_State_L3[6] + aState_A_L3[8, 7] * x_State_L3[7] + aState_A_L3[8, 8] * x_State_L3[8]) + (aState_B_L3[8, 1] * u_Input_L3[1] + aState_B_L3[8, 2] * u_Input_L3[2] + aState_B_L3[8, 3] * u_Input_L3[3] + aState_B_L3[8, 4] * u_Input_L3[4]);

(* Looper L4 State Vector Update *)
x_State_L4[1] := rObsLooperAngle_L4 * rDegToRad;
x_State_L4[2] := rObsLooperOmega_L4 * rDegToRad;
x_State_L4[3] := rObsSpecificTension_L4;
x_State_L4[4] := rExitStripSpeed_F4;
x_State_L4[5] := rExitStripSpeed_F5;
x_State_L4[6] := rRollGapTrim_F4;
x_State_L4[7] := rThermalCrown_F4;
x_State_L4[8] := rObsStripTemp_Z4;
u_Input_L4[1] := rLooperServoCurrent_L4;
u_Input_L4[2] := rSpeedTrim_F4;
u_Input_L4[3] := rRollGapTrim_F4;
u_Input_L4[4] := rWRB_ServoCurrent_F4;
x_StateNext_L4[1] := (aState_A_L4[1, 1] * x_State_L4[1] + aState_A_L4[1, 2] * x_State_L4[2] + aState_A_L4[1, 3] * x_State_L4[3] + aState_A_L4[1, 4] * x_State_L4[4] + aState_A_L4[1, 5] * x_State_L4[5] + aState_A_L4[1, 6] * x_State_L4[6] + aState_A_L4[1, 7] * x_State_L4[7] + aState_A_L4[1, 8] * x_State_L4[8]) + (aState_B_L4[1, 1] * u_Input_L4[1] + aState_B_L4[1, 2] * u_Input_L4[2] + aState_B_L4[1, 3] * u_Input_L4[3] + aState_B_L4[1, 4] * u_Input_L4[4]);
x_StateNext_L4[2] := (aState_A_L4[2, 1] * x_State_L4[1] + aState_A_L4[2, 2] * x_State_L4[2] + aState_A_L4[2, 3] * x_State_L4[3] + aState_A_L4[2, 4] * x_State_L4[4] + aState_A_L4[2, 5] * x_State_L4[5] + aState_A_L4[2, 6] * x_State_L4[6] + aState_A_L4[2, 7] * x_State_L4[7] + aState_A_L4[2, 8] * x_State_L4[8]) + (aState_B_L4[2, 1] * u_Input_L4[1] + aState_B_L4[2, 2] * u_Input_L4[2] + aState_B_L4[2, 3] * u_Input_L4[3] + aState_B_L4[2, 4] * u_Input_L4[4]);
x_StateNext_L4[3] := (aState_A_L4[3, 1] * x_State_L4[1] + aState_A_L4[3, 2] * x_State_L4[2] + aState_A_L4[3, 3] * x_State_L4[3] + aState_A_L4[3, 4] * x_State_L4[4] + aState_A_L4[3, 5] * x_State_L4[5] + aState_A_L4[3, 6] * x_State_L4[6] + aState_A_L4[3, 7] * x_State_L4[7] + aState_A_L4[3, 8] * x_State_L4[8]) + (aState_B_L4[3, 1] * u_Input_L4[1] + aState_B_L4[3, 2] * u_Input_L4[2] + aState_B_L4[3, 3] * u_Input_L4[3] + aState_B_L4[3, 4] * u_Input_L4[4]);
x_StateNext_L4[4] := (aState_A_L4[4, 1] * x_State_L4[1] + aState_A_L4[4, 2] * x_State_L4[2] + aState_A_L4[4, 3] * x_State_L4[3] + aState_A_L4[4, 4] * x_State_L4[4] + aState_A_L4[4, 5] * x_State_L4[5] + aState_A_L4[4, 6] * x_State_L4[6] + aState_A_L4[4, 7] * x_State_L4[7] + aState_A_L4[4, 8] * x_State_L4[8]) + (aState_B_L4[4, 1] * u_Input_L4[1] + aState_B_L4[4, 2] * u_Input_L4[2] + aState_B_L4[4, 3] * u_Input_L4[3] + aState_B_L4[4, 4] * u_Input_L4[4]);
x_StateNext_L4[5] := (aState_A_L4[5, 1] * x_State_L4[1] + aState_A_L4[5, 2] * x_State_L4[2] + aState_A_L4[5, 3] * x_State_L4[3] + aState_A_L4[5, 4] * x_State_L4[4] + aState_A_L4[5, 5] * x_State_L4[5] + aState_A_L4[5, 6] * x_State_L4[6] + aState_A_L4[5, 7] * x_State_L4[7] + aState_A_L4[5, 8] * x_State_L4[8]) + (aState_B_L4[5, 1] * u_Input_L4[1] + aState_B_L4[5, 2] * u_Input_L4[2] + aState_B_L4[5, 3] * u_Input_L4[3] + aState_B_L4[5, 4] * u_Input_L4[4]);
x_StateNext_L4[6] := (aState_A_L4[6, 1] * x_State_L4[1] + aState_A_L4[6, 2] * x_State_L4[2] + aState_A_L4[6, 3] * x_State_L4[3] + aState_A_L4[6, 4] * x_State_L4[4] + aState_A_L4[6, 5] * x_State_L4[5] + aState_A_L4[6, 6] * x_State_L4[6] + aState_A_L4[6, 7] * x_State_L4[7] + aState_A_L4[6, 8] * x_State_L4[8]) + (aState_B_L4[6, 1] * u_Input_L4[1] + aState_B_L4[6, 2] * u_Input_L4[2] + aState_B_L4[6, 3] * u_Input_L4[3] + aState_B_L4[6, 4] * u_Input_L4[4]);
x_StateNext_L4[7] := (aState_A_L4[7, 1] * x_State_L4[1] + aState_A_L4[7, 2] * x_State_L4[2] + aState_A_L4[7, 3] * x_State_L4[3] + aState_A_L4[7, 4] * x_State_L4[4] + aState_A_L4[7, 5] * x_State_L4[5] + aState_A_L4[7, 6] * x_State_L4[6] + aState_A_L4[7, 7] * x_State_L4[7] + aState_A_L4[7, 8] * x_State_L4[8]) + (aState_B_L4[7, 1] * u_Input_L4[1] + aState_B_L4[7, 2] * u_Input_L4[2] + aState_B_L4[7, 3] * u_Input_L4[3] + aState_B_L4[7, 4] * u_Input_L4[4]);
x_StateNext_L4[8] := (aState_A_L4[8, 1] * x_State_L4[1] + aState_A_L4[8, 2] * x_State_L4[2] + aState_A_L4[8, 3] * x_State_L4[3] + aState_A_L4[8, 4] * x_State_L4[4] + aState_A_L4[8, 5] * x_State_L4[5] + aState_A_L4[8, 6] * x_State_L4[6] + aState_A_L4[8, 7] * x_State_L4[7] + aState_A_L4[8, 8] * x_State_L4[8]) + (aState_B_L4[8, 1] * u_Input_L4[1] + aState_B_L4[8, 2] * u_Input_L4[2] + aState_B_L4[8, 3] * u_Input_L4[3] + aState_B_L4[8, 4] * u_Input_L4[4]);

(* Looper L5 State Vector Update *)
x_State_L5[1] := rObsLooperAngle_L5 * rDegToRad;
x_State_L5[2] := rObsLooperOmega_L5 * rDegToRad;
x_State_L5[3] := rObsSpecificTension_L5;
x_State_L5[4] := rExitStripSpeed_F5;
x_State_L5[5] := rExitStripSpeed_F6;
x_State_L5[6] := rRollGapTrim_F5;
x_State_L5[7] := rThermalCrown_F5;
x_State_L5[8] := rObsStripTemp_Z5;
u_Input_L5[1] := rLooperServoCurrent_L5;
u_Input_L5[2] := rSpeedTrim_F5;
u_Input_L5[3] := rRollGapTrim_F5;
u_Input_L5[4] := rWRB_ServoCurrent_F5;
x_StateNext_L5[1] := (aState_A_L5[1, 1] * x_State_L5[1] + aState_A_L5[1, 2] * x_State_L5[2] + aState_A_L5[1, 3] * x_State_L5[3] + aState_A_L5[1, 4] * x_State_L5[4] + aState_A_L5[1, 5] * x_State_L5[5] + aState_A_L5[1, 6] * x_State_L5[6] + aState_A_L5[1, 7] * x_State_L5[7] + aState_A_L5[1, 8] * x_State_L5[8]) + (aState_B_L5[1, 1] * u_Input_L5[1] + aState_B_L5[1, 2] * u_Input_L5[2] + aState_B_L5[1, 3] * u_Input_L5[3] + aState_B_L5[1, 4] * u_Input_L5[4]);
x_StateNext_L5[2] := (aState_A_L5[2, 1] * x_State_L5[1] + aState_A_L5[2, 2] * x_State_L5[2] + aState_A_L5[2, 3] * x_State_L5[3] + aState_A_L5[2, 4] * x_State_L5[4] + aState_A_L5[2, 5] * x_State_L5[5] + aState_A_L5[2, 6] * x_State_L5[6] + aState_A_L5[2, 7] * x_State_L5[7] + aState_A_L5[2, 8] * x_State_L5[8]) + (aState_B_L5[2, 1] * u_Input_L5[1] + aState_B_L5[2, 2] * u_Input_L5[2] + aState_B_L5[2, 3] * u_Input_L5[3] + aState_B_L5[2, 4] * u_Input_L5[4]);
x_StateNext_L5[3] := (aState_A_L5[3, 1] * x_State_L5[1] + aState_A_L5[3, 2] * x_State_L5[2] + aState_A_L5[3, 3] * x_State_L5[3] + aState_A_L5[3, 4] * x_State_L5[4] + aState_A_L5[3, 5] * x_State_L5[5] + aState_A_L5[3, 6] * x_State_L5[6] + aState_A_L5[3, 7] * x_State_L5[7] + aState_A_L5[3, 8] * x_State_L5[8]) + (aState_B_L5[3, 1] * u_Input_L5[1] + aState_B_L5[3, 2] * u_Input_L5[2] + aState_B_L5[3, 3] * u_Input_L5[3] + aState_B_L5[3, 4] * u_Input_L5[4]);
x_StateNext_L5[4] := (aState_A_L5[4, 1] * x_State_L5[1] + aState_A_L5[4, 2] * x_State_L5[2] + aState_A_L5[4, 3] * x_State_L5[3] + aState_A_L5[4, 4] * x_State_L5[4] + aState_A_L5[4, 5] * x_State_L5[5] + aState_A_L5[4, 6] * x_State_L5[6] + aState_A_L5[4, 7] * x_State_L5[7] + aState_A_L5[4, 8] * x_State_L5[8]) + (aState_B_L5[4, 1] * u_Input_L5[1] + aState_B_L5[4, 2] * u_Input_L5[2] + aState_B_L5[4, 3] * u_Input_L5[3] + aState_B_L5[4, 4] * u_Input_L5[4]);
x_StateNext_L5[5] := (aState_A_L5[5, 1] * x_State_L5[1] + aState_A_L5[5, 2] * x_State_L5[2] + aState_A_L5[5, 3] * x_State_L5[3] + aState_A_L5[5, 4] * x_State_L5[4] + aState_A_L5[5, 5] * x_State_L5[5] + aState_A_L5[5, 6] * x_State_L5[6] + aState_A_L5[5, 7] * x_State_L5[7] + aState_A_L5[5, 8] * x_State_L5[8]) + (aState_B_L5[5, 1] * u_Input_L5[1] + aState_B_L5[5, 2] * u_Input_L5[2] + aState_B_L5[5, 3] * u_Input_L5[3] + aState_B_L5[5, 4] * u_Input_L5[4]);
x_StateNext_L5[6] := (aState_A_L5[6, 1] * x_State_L5[1] + aState_A_L5[6, 2] * x_State_L5[2] + aState_A_L5[6, 3] * x_State_L5[3] + aState_A_L5[6, 4] * x_State_L5[4] + aState_A_L5[6, 5] * x_State_L5[5] + aState_A_L5[6, 6] * x_State_L5[6] + aState_A_L5[6, 7] * x_State_L5[7] + aState_A_L5[6, 8] * x_State_L5[8]) + (aState_B_L5[6, 1] * u_Input_L5[1] + aState_B_L5[6, 2] * u_Input_L5[2] + aState_B_L5[6, 3] * u_Input_L5[3] + aState_B_L5[6, 4] * u_Input_L5[4]);
x_StateNext_L5[7] := (aState_A_L5[7, 1] * x_State_L5[1] + aState_A_L5[7, 2] * x_State_L5[2] + aState_A_L5[7, 3] * x_State_L5[3] + aState_A_L5[7, 4] * x_State_L5[4] + aState_A_L5[7, 5] * x_State_L5[5] + aState_A_L5[7, 6] * x_State_L5[6] + aState_A_L5[7, 7] * x_State_L5[7] + aState_A_L5[7, 8] * x_State_L5[8]) + (aState_B_L5[7, 1] * u_Input_L5[1] + aState_B_L5[7, 2] * u_Input_L5[2] + aState_B_L5[7, 3] * u_Input_L5[3] + aState_B_L5[7, 4] * u_Input_L5[4]);
x_StateNext_L5[8] := (aState_A_L5[8, 1] * x_State_L5[1] + aState_A_L5[8, 2] * x_State_L5[2] + aState_A_L5[8, 3] * x_State_L5[3] + aState_A_L5[8, 4] * x_State_L5[4] + aState_A_L5[8, 5] * x_State_L5[5] + aState_A_L5[8, 6] * x_State_L5[6] + aState_A_L5[8, 7] * x_State_L5[7] + aState_A_L5[8, 8] * x_State_L5[8]) + (aState_B_L5[8, 1] * u_Input_L5[1] + aState_B_L5[8, 2] * u_Input_L5[2] + aState_B_L5[8, 3] * u_Input_L5[3] + aState_B_L5[8, 4] * u_Input_L5[4]);

(* Looper L6 State Vector Update *)
x_State_L6[1] := rObsLooperAngle_L6 * rDegToRad;
x_State_L6[2] := rObsLooperOmega_L6 * rDegToRad;
x_State_L6[3] := rObsSpecificTension_L6;
x_State_L6[4] := rExitStripSpeed_F6;
x_State_L6[5] := rExitStripSpeed_F7;
x_State_L6[6] := rRollGapTrim_F6;
x_State_L6[7] := rThermalCrown_F6;
x_State_L6[8] := rObsStripTemp_Z6;
u_Input_L6[1] := rLooperServoCurrent_L6;
u_Input_L6[2] := rSpeedTrim_F6;
u_Input_L6[3] := rRollGapTrim_F6;
u_Input_L6[4] := rWRB_ServoCurrent_F6;
x_StateNext_L6[1] := (aState_A_L6[1, 1] * x_State_L6[1] + aState_A_L6[1, 2] * x_State_L6[2] + aState_A_L6[1, 3] * x_State_L6[3] + aState_A_L6[1, 4] * x_State_L6[4] + aState_A_L6[1, 5] * x_State_L6[5] + aState_A_L6[1, 6] * x_State_L6[6] + aState_A_L6[1, 7] * x_State_L6[7] + aState_A_L6[1, 8] * x_State_L6[8]) + (aState_B_L6[1, 1] * u_Input_L6[1] + aState_B_L6[1, 2] * u_Input_L6[2] + aState_B_L6[1, 3] * u_Input_L6[3] + aState_B_L6[1, 4] * u_Input_L6[4]);
x_StateNext_L6[2] := (aState_A_L6[2, 1] * x_State_L6[1] + aState_A_L6[2, 2] * x_State_L6[2] + aState_A_L6[2, 3] * x_State_L6[3] + aState_A_L6[2, 4] * x_State_L6[4] + aState_A_L6[2, 5] * x_State_L6[5] + aState_A_L6[2, 6] * x_State_L6[6] + aState_A_L6[2, 7] * x_State_L6[7] + aState_A_L6[2, 8] * x_State_L6[8]) + (aState_B_L6[2, 1] * u_Input_L6[1] + aState_B_L6[2, 2] * u_Input_L6[2] + aState_B_L6[2, 3] * u_Input_L6[3] + aState_B_L6[2, 4] * u_Input_L6[4]);
x_StateNext_L6[3] := (aState_A_L6[3, 1] * x_State_L6[1] + aState_A_L6[3, 2] * x_State_L6[2] + aState_A_L6[3, 3] * x_State_L6[3] + aState_A_L6[3, 4] * x_State_L6[4] + aState_A_L6[3, 5] * x_State_L6[5] + aState_A_L6[3, 6] * x_State_L6[6] + aState_A_L6[3, 7] * x_State_L6[7] + aState_A_L6[3, 8] * x_State_L6[8]) + (aState_B_L6[3, 1] * u_Input_L6[1] + aState_B_L6[3, 2] * u_Input_L6[2] + aState_B_L6[3, 3] * u_Input_L6[3] + aState_B_L6[3, 4] * u_Input_L6[4]);
x_StateNext_L6[4] := (aState_A_L6[4, 1] * x_State_L6[1] + aState_A_L6[4, 2] * x_State_L6[2] + aState_A_L6[4, 3] * x_State_L6[3] + aState_A_L6[4, 4] * x_State_L6[4] + aState_A_L6[4, 5] * x_State_L6[5] + aState_A_L6[4, 6] * x_State_L6[6] + aState_A_L6[4, 7] * x_State_L6[7] + aState_A_L6[4, 8] * x_State_L6[8]) + (aState_B_L6[4, 1] * u_Input_L6[1] + aState_B_L6[4, 2] * u_Input_L6[2] + aState_B_L6[4, 3] * u_Input_L6[3] + aState_B_L6[4, 4] * u_Input_L6[4]);
x_StateNext_L6[5] := (aState_A_L6[5, 1] * x_State_L6[1] + aState_A_L6[5, 2] * x_State_L6[2] + aState_A_L6[5, 3] * x_State_L6[3] + aState_A_L6[5, 4] * x_State_L6[4] + aState_A_L6[5, 5] * x_State_L6[5] + aState_A_L6[5, 6] * x_State_L6[6] + aState_A_L6[5, 7] * x_State_L6[7] + aState_A_L6[5, 8] * x_State_L6[8]) + (aState_B_L6[5, 1] * u_Input_L6[1] + aState_B_L6[5, 2] * u_Input_L6[2] + aState_B_L6[5, 3] * u_Input_L6[3] + aState_B_L6[5, 4] * u_Input_L6[4]);
x_StateNext_L6[6] := (aState_A_L6[6, 1] * x_State_L6[1] + aState_A_L6[6, 2] * x_State_L6[2] + aState_A_L6[6, 3] * x_State_L6[3] + aState_A_L6[6, 4] * x_State_L6[4] + aState_A_L6[6, 5] * x_State_L6[5] + aState_A_L6[6, 6] * x_State_L6[6] + aState_A_L6[6, 7] * x_State_L6[7] + aState_A_L6[6, 8] * x_State_L6[8]) + (aState_B_L6[6, 1] * u_Input_L6[1] + aState_B_L6[6, 2] * u_Input_L6[2] + aState_B_L6[6, 3] * u_Input_L6[3] + aState_B_L6[6, 4] * u_Input_L6[4]);
x_StateNext_L6[7] := (aState_A_L6[7, 1] * x_State_L6[1] + aState_A_L6[7, 2] * x_State_L6[2] + aState_A_L6[7, 3] * x_State_L6[3] + aState_A_L6[7, 4] * x_State_L6[4] + aState_A_L6[7, 5] * x_State_L6[5] + aState_A_L6[7, 6] * x_State_L6[6] + aState_A_L6[7, 7] * x_State_L6[7] + aState_A_L6[7, 8] * x_State_L6[8]) + (aState_B_L6[7, 1] * u_Input_L6[1] + aState_B_L6[7, 2] * u_Input_L6[2] + aState_B_L6[7, 3] * u_Input_L6[3] + aState_B_L6[7, 4] * u_Input_L6[4]);
x_StateNext_L6[8] := (aState_A_L6[8, 1] * x_State_L6[1] + aState_A_L6[8, 2] * x_State_L6[2] + aState_A_L6[8, 3] * x_State_L6[3] + aState_A_L6[8, 4] * x_State_L6[4] + aState_A_L6[8, 5] * x_State_L6[5] + aState_A_L6[8, 6] * x_State_L6[6] + aState_A_L6[8, 7] * x_State_L6[7] + aState_A_L6[8, 8] * x_State_L6[8]) + (aState_B_L6[8, 1] * u_Input_L6[1] + aState_B_L6[8, 2] * u_Input_L6[2] + aState_B_L6[8, 3] * u_Input_L6[3] + aState_B_L6[8, 4] * u_Input_L6[4]);


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* Horizon N=8, Forward Trajectories, Adjoint Backward Costate Recursion, Projected Gradient Descent     *)
(* Multi-Actuator Coordination: Looper Moog Servo, Main Drive Speed Trim, Roll Gap HGC, WRB Bending    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.1 LOOPER L1 RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F1-F2)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Dynamic Reference Target Trajectory x_Ref_L1 *)
x_Ref_L1[1] := rLooperAngle_SP_L1 * rDegToRad;
x_Ref_L1[2] := 0.0;
x_Ref_L1[3] := rSpecificTension_SP_L1;
x_Ref_L1[4] := rTargetDeliverySpeed;
x_Ref_L1[5] := rTargetDeliverySpeed;
x_Ref_L1[6] := 0.0;
x_Ref_L1[7] := 45.0;
x_Ref_L1[8] := 950.0;
aQ_Diag_L1[1] := 45.0; aQ_Diag_L1[2] := 15.0; aQ_Diag_L1[3] := 85.0; aQ_Diag_L1[4] := 25.0;
aQ_Diag_L1[5] := 25.0; aQ_Diag_L1[6] := 10.0; aQ_Diag_L1[7] := 5.0; aQ_Diag_L1[8] := 2.0;
aR_Diag_L1[1] := 0.12; aR_Diag_L1[2] := 0.45; aR_Diag_L1[3] := 0.20; aR_Diag_L1[4] := 0.08;
aR_Rate_L1[1] := 0.25; aR_Rate_L1[2] := 0.85; aR_Rate_L1[3] := 0.40; aR_Rate_L1[4] := 0.15;
aP_Diag_L1[1] := 120.0; aP_Diag_L1[2] := 40.0; aP_Diag_L1[3] := 220.0; aP_Diag_L1[4] := 60.0;
aP_Diag_L1[5] := 60.0; aP_Diag_L1[6] := 25.0; aP_Diag_L1[7] := 12.0; aP_Diag_L1[8] := 5.0;
FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L1[0, nLoopIndex_j] := x_State_L1[nLoopIndex_j]; END_FOR;
FOR nLoopIndex_i := 0 TO 7 DO
    u_Pred_L1[nLoopIndex_i, 1] := u_Input_L1[1];
    u_Pred_L1[nLoopIndex_i, 2] := u_Input_L1[2];
    u_Pred_L1[nLoopIndex_i, 3] := u_Input_L1[3];
    u_Pred_L1[nLoopIndex_i, 4] := u_Input_L1[4];
END_FOR;
(* 2. Forward State Trajectory Predictions across Horizon N=8 *)
FOR nLoopIndex_i := 0 TO 7 DO
    x_Pred_L1[nLoopIndex_i + 1, 1] := aState_A_L1[1, 1]*x_Pred_L1[nLoopIndex_i, 1] + aState_A_L1[1, 2]*x_Pred_L1[nLoopIndex_i, 2] + aState_A_L1[1, 3]*x_Pred_L1[nLoopIndex_i, 3];
    x_Pred_L1[nLoopIndex_i + 1, 2] := aState_A_L1[2, 1]*x_Pred_L1[nLoopIndex_i, 1] + aState_A_L1[2, 2]*x_Pred_L1[nLoopIndex_i, 2] + aState_A_L1[2, 3]*x_Pred_L1[nLoopIndex_i, 3] + aState_B_L1[2, 1]*u_Pred_L1[nLoopIndex_i, 1];
    x_Pred_L1[nLoopIndex_i + 1, 3] := aState_A_L1[3, 1]*x_Pred_L1[nLoopIndex_i, 1] + aState_A_L1[3, 2]*x_Pred_L1[nLoopIndex_i, 2] + aState_A_L1[3, 3]*x_Pred_L1[nLoopIndex_i, 3] + aState_A_L1[3, 4]*x_Pred_L1[nLoopIndex_i, 4] + aState_A_L1[3, 5]*x_Pred_L1[nLoopIndex_i, 5] + aState_B_L1[3, 2]*u_Pred_L1[nLoopIndex_i, 2];
    x_Pred_L1[nLoopIndex_i + 1, 4] := aState_A_L1[4, 4]*x_Pred_L1[nLoopIndex_i, 4] + aState_B_L1[4, 2]*u_Pred_L1[nLoopIndex_i, 2];
    x_Pred_L1[nLoopIndex_i + 1, 5] := aState_A_L1[5, 5]*x_Pred_L1[nLoopIndex_i, 5] + aState_B_L1[5, 3]*u_Pred_L1[nLoopIndex_i, 3];
    x_Pred_L1[nLoopIndex_i + 1, 6] := aState_A_L1[6, 6]*x_Pred_L1[nLoopIndex_i, 6] + aState_B_L1[6, 3]*u_Pred_L1[nLoopIndex_i, 3] + aState_B_L1[6, 4]*u_Pred_L1[nLoopIndex_i, 4];
    x_Pred_L1[nLoopIndex_i + 1, 7] := aState_A_L1[7, 7]*x_Pred_L1[nLoopIndex_i, 7];
    x_Pred_L1[nLoopIndex_i + 1, 8] := aState_A_L1[8, 8]*x_Pred_L1[nLoopIndex_i, 8];
END_FOR;
(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate_L1[8, 1] := aP_Diag_L1[1] * (x_Pred_L1[8, 1] - x_Ref_L1[1]);
lambda_Costate_L1[8, 2] := aP_Diag_L1[2] * (x_Pred_L1[8, 2] - x_Ref_L1[2]);
lambda_Costate_L1[8, 3] := aP_Diag_L1[3] * (x_Pred_L1[8, 3] - x_Ref_L1[3]);
lambda_Costate_L1[8, 4] := aP_Diag_L1[4] * (x_Pred_L1[8, 4] - x_Ref_L1[4]);
lambda_Costate_L1[8, 5] := aP_Diag_L1[5] * (x_Pred_L1[8, 5] - x_Ref_L1[5]);
lambda_Costate_L1[8, 6] := aP_Diag_L1[6] * (x_Pred_L1[8, 6] - x_Ref_L1[6]);
lambda_Costate_L1[8, 7] := aP_Diag_L1[7] * (x_Pred_L1[8, 7] - x_Ref_L1[7]);
lambda_Costate_L1[8, 8] := aP_Diag_L1[8] * (x_Pred_L1[8, 8] - x_Ref_L1[8]);
(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)
FOR nLoopIndex_i := 7 TO 0 BY -1 DO
    lambda_Costate_L1[nLoopIndex_i, 1] := aQ_Diag_L1[1] * (x_Pred_L1[nLoopIndex_i, 1] - x_Ref_L1[1]) + aState_A_L1[1, 1] * lambda_Costate_L1[nLoopIndex_i + 1, 1];
    lambda_Costate_L1[nLoopIndex_i, 2] := aQ_Diag_L1[2] * (x_Pred_L1[nLoopIndex_i, 2] - x_Ref_L1[2]) + aState_A_L1[2, 2] * lambda_Costate_L1[nLoopIndex_i + 1, 2];
    lambda_Costate_L1[nLoopIndex_i, 3] := aQ_Diag_L1[3] * (x_Pred_L1[nLoopIndex_i, 3] - x_Ref_L1[3]) + aState_A_L1[3, 3] * lambda_Costate_L1[nLoopIndex_i + 1, 3];
    lambda_Costate_L1[nLoopIndex_i, 4] := aQ_Diag_L1[4] * (x_Pred_L1[nLoopIndex_i, 4] - x_Ref_L1[4]) + aState_A_L1[4, 4] * lambda_Costate_L1[nLoopIndex_i + 1, 4];
    lambda_Costate_L1[nLoopIndex_i, 5] := aQ_Diag_L1[5] * (x_Pred_L1[nLoopIndex_i, 5] - x_Ref_L1[5]) + aState_A_L1[5, 5] * lambda_Costate_L1[nLoopIndex_i + 1, 5];
    lambda_Costate_L1[nLoopIndex_i, 6] := aQ_Diag_L1[6] * (x_Pred_L1[nLoopIndex_i, 6] - x_Ref_L1[6]) + aState_A_L1[6, 6] * lambda_Costate_L1[nLoopIndex_i + 1, 6];
    lambda_Costate_L1[nLoopIndex_i, 7] := aQ_Diag_L1[7] * (x_Pred_L1[nLoopIndex_i, 7] - x_Ref_L1[7]) + aState_A_L1[7, 7] * lambda_Costate_L1[nLoopIndex_i + 1, 7];
    lambda_Costate_L1[nLoopIndex_i, 8] := aQ_Diag_L1[8] * (x_Pred_L1[nLoopIndex_i, 8] - x_Ref_L1[8]) + aState_A_L1[8, 8] * lambda_Costate_L1[nLoopIndex_i + 1, 8];
END_FOR;
(* 5. Projected Gradient Descent Updates with Slew Limiting *)
FOR nLoopIndex_i := 0 TO 7 DO
    grad_U_L1[nLoopIndex_i, 1] := aState_B_L1[2, 1] * lambda_Costate_L1[nLoopIndex_i + 1, 2] + aR_Diag_L1[1] * u_Pred_L1[nLoopIndex_i, 1];
    grad_U_L1[nLoopIndex_i, 2] := aState_B_L1[3, 2] * lambda_Costate_L1[nLoopIndex_i + 1, 3] + aR_Diag_L1[2] * u_Pred_L1[nLoopIndex_i, 2];
    grad_U_L1[nLoopIndex_i, 3] := aState_B_L1[6, 3] * lambda_Costate_L1[nLoopIndex_i + 1, 6] + aR_Diag_L1[3] * u_Pred_L1[nLoopIndex_i, 3];
    grad_U_L1[nLoopIndex_i, 4] := aState_B_L1[6, 4] * lambda_Costate_L1[nLoopIndex_i + 1, 6] + aR_Diag_L1[4] * u_Pred_L1[nLoopIndex_i, 4];
    u_Pred_L1[nLoopIndex_i, 1] := u_Pred_L1[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L1[nLoopIndex_i, 1];
    u_Pred_L1[nLoopIndex_i, 2] := u_Pred_L1[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L1[nLoopIndex_i, 2];
    u_Pred_L1[nLoopIndex_i, 3] := u_Pred_L1[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L1[nLoopIndex_i, 3];
    u_Pred_L1[nLoopIndex_i, 4] := u_Pred_L1[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L1[nLoopIndex_i, 4];
    IF u_Pred_L1[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L1[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L1[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L1[nLoopIndex_i, 1] := -100.0; END_IF;
    IF u_Pred_L1[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L1[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L1[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L1[nLoopIndex_i, 2] := -2.5; END_IF;
    IF u_Pred_L1[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L1[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L1[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L1[nLoopIndex_i, 3] := -250.0; END_IF;
    IF u_Pred_L1[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L1[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L1[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L1[nLoopIndex_i, 4] := -50.0; END_IF;
END_FOR;
(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)
IF bEnableRecedingMPC AND bAutoMode THEN
    rLooperServoCurrent_L1 := u_Pred_L1[0, 1];
    rSpeedTrim_F1 := u_Pred_L1[0, 2];
    rRollGapTrim_F1 := u_Pred_L1[0, 3];
    rWRB_ServoCurrent_F1 := u_Pred_L1[0, 4];
ELSE
    rLooperServoCurrent_L1 := 0.0;
    rSpeedTrim_F1 := 0.0;
    rRollGapTrim_F1 := 0.0;
    rWRB_ServoCurrent_F1 := 0.0;
END_IF;
u_Input_Prev_L1[1] := rLooperServoCurrent_L1;
u_Input_Prev_L1[2] := rSpeedTrim_F1;
u_Input_Prev_L1[3] := rRollGapTrim_F1;
u_Input_Prev_L1[4] := rWRB_ServoCurrent_F1;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.2 LOOPER L2 RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F2-F3)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Dynamic Reference Target Trajectory x_Ref_L2 *)
x_Ref_L2[1] := rLooperAngle_SP_L2 * rDegToRad;
x_Ref_L2[2] := 0.0;
x_Ref_L2[3] := rSpecificTension_SP_L2;
x_Ref_L2[4] := rTargetDeliverySpeed;
x_Ref_L2[5] := rTargetDeliverySpeed;
x_Ref_L2[6] := 0.0;
x_Ref_L2[7] := 45.0;
x_Ref_L2[8] := 950.0;
aQ_Diag_L2[1] := 45.0; aQ_Diag_L2[2] := 15.0; aQ_Diag_L2[3] := 85.0; aQ_Diag_L2[4] := 25.0;
aQ_Diag_L2[5] := 25.0; aQ_Diag_L2[6] := 10.0; aQ_Diag_L2[7] := 5.0; aQ_Diag_L2[8] := 2.0;
aR_Diag_L2[1] := 0.12; aR_Diag_L2[2] := 0.45; aR_Diag_L2[3] := 0.20; aR_Diag_L2[4] := 0.08;
aR_Rate_L2[1] := 0.25; aR_Rate_L2[2] := 0.85; aR_Rate_L2[3] := 0.40; aR_Rate_L2[4] := 0.15;
aP_Diag_L2[1] := 120.0; aP_Diag_L2[2] := 40.0; aP_Diag_L2[3] := 220.0; aP_Diag_L2[4] := 60.0;
aP_Diag_L2[5] := 60.0; aP_Diag_L2[6] := 25.0; aP_Diag_L2[7] := 12.0; aP_Diag_L2[8] := 5.0;
FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L2[0, nLoopIndex_j] := x_State_L2[nLoopIndex_j]; END_FOR;
FOR nLoopIndex_i := 0 TO 7 DO
    u_Pred_L2[nLoopIndex_i, 1] := u_Input_L2[1];
    u_Pred_L2[nLoopIndex_i, 2] := u_Input_L2[2];
    u_Pred_L2[nLoopIndex_i, 3] := u_Input_L2[3];
    u_Pred_L2[nLoopIndex_i, 4] := u_Input_L2[4];
END_FOR;
(* 2. Forward State Trajectory Predictions across Horizon N=8 *)
FOR nLoopIndex_i := 0 TO 7 DO
    x_Pred_L2[nLoopIndex_i + 1, 1] := aState_A_L2[1, 1]*x_Pred_L2[nLoopIndex_i, 1] + aState_A_L2[1, 2]*x_Pred_L2[nLoopIndex_i, 2] + aState_A_L2[1, 3]*x_Pred_L2[nLoopIndex_i, 3];
    x_Pred_L2[nLoopIndex_i + 1, 2] := aState_A_L2[2, 1]*x_Pred_L2[nLoopIndex_i, 1] + aState_A_L2[2, 2]*x_Pred_L2[nLoopIndex_i, 2] + aState_A_L2[2, 3]*x_Pred_L2[nLoopIndex_i, 3] + aState_B_L2[2, 1]*u_Pred_L2[nLoopIndex_i, 1];
    x_Pred_L2[nLoopIndex_i + 1, 3] := aState_A_L2[3, 1]*x_Pred_L2[nLoopIndex_i, 1] + aState_A_L2[3, 2]*x_Pred_L2[nLoopIndex_i, 2] + aState_A_L2[3, 3]*x_Pred_L2[nLoopIndex_i, 3] + aState_A_L2[3, 4]*x_Pred_L2[nLoopIndex_i, 4] + aState_A_L2[3, 5]*x_Pred_L2[nLoopIndex_i, 5] + aState_B_L2[3, 2]*u_Pred_L2[nLoopIndex_i, 2];
    x_Pred_L2[nLoopIndex_i + 1, 4] := aState_A_L2[4, 4]*x_Pred_L2[nLoopIndex_i, 4] + aState_B_L2[4, 2]*u_Pred_L2[nLoopIndex_i, 2];
    x_Pred_L2[nLoopIndex_i + 1, 5] := aState_A_L2[5, 5]*x_Pred_L2[nLoopIndex_i, 5] + aState_B_L2[5, 3]*u_Pred_L2[nLoopIndex_i, 3];
    x_Pred_L2[nLoopIndex_i + 1, 6] := aState_A_L2[6, 6]*x_Pred_L2[nLoopIndex_i, 6] + aState_B_L2[6, 3]*u_Pred_L2[nLoopIndex_i, 3] + aState_B_L2[6, 4]*u_Pred_L2[nLoopIndex_i, 4];
    x_Pred_L2[nLoopIndex_i + 1, 7] := aState_A_L2[7, 7]*x_Pred_L2[nLoopIndex_i, 7];
    x_Pred_L2[nLoopIndex_i + 1, 8] := aState_A_L2[8, 8]*x_Pred_L2[nLoopIndex_i, 8];
END_FOR;
(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate_L2[8, 1] := aP_Diag_L2[1] * (x_Pred_L2[8, 1] - x_Ref_L2[1]);
lambda_Costate_L2[8, 2] := aP_Diag_L2[2] * (x_Pred_L2[8, 2] - x_Ref_L2[2]);
lambda_Costate_L2[8, 3] := aP_Diag_L2[3] * (x_Pred_L2[8, 3] - x_Ref_L2[3]);
lambda_Costate_L2[8, 4] := aP_Diag_L2[4] * (x_Pred_L2[8, 4] - x_Ref_L2[4]);
lambda_Costate_L2[8, 5] := aP_Diag_L2[5] * (x_Pred_L2[8, 5] - x_Ref_L2[5]);
lambda_Costate_L2[8, 6] := aP_Diag_L2[6] * (x_Pred_L2[8, 6] - x_Ref_L2[6]);
lambda_Costate_L2[8, 7] := aP_Diag_L2[7] * (x_Pred_L2[8, 7] - x_Ref_L2[7]);
lambda_Costate_L2[8, 8] := aP_Diag_L2[8] * (x_Pred_L2[8, 8] - x_Ref_L2[8]);
(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)
FOR nLoopIndex_i := 7 TO 0 BY -1 DO
    lambda_Costate_L2[nLoopIndex_i, 1] := aQ_Diag_L2[1] * (x_Pred_L2[nLoopIndex_i, 1] - x_Ref_L2[1]) + aState_A_L2[1, 1] * lambda_Costate_L2[nLoopIndex_i + 1, 1];
    lambda_Costate_L2[nLoopIndex_i, 2] := aQ_Diag_L2[2] * (x_Pred_L2[nLoopIndex_i, 2] - x_Ref_L2[2]) + aState_A_L2[2, 2] * lambda_Costate_L2[nLoopIndex_i + 1, 2];
    lambda_Costate_L2[nLoopIndex_i, 3] := aQ_Diag_L2[3] * (x_Pred_L2[nLoopIndex_i, 3] - x_Ref_L2[3]) + aState_A_L2[3, 3] * lambda_Costate_L2[nLoopIndex_i + 1, 3];
    lambda_Costate_L2[nLoopIndex_i, 4] := aQ_Diag_L2[4] * (x_Pred_L2[nLoopIndex_i, 4] - x_Ref_L2[4]) + aState_A_L2[4, 4] * lambda_Costate_L2[nLoopIndex_i + 1, 4];
    lambda_Costate_L2[nLoopIndex_i, 5] := aQ_Diag_L2[5] * (x_Pred_L2[nLoopIndex_i, 5] - x_Ref_L2[5]) + aState_A_L2[5, 5] * lambda_Costate_L2[nLoopIndex_i + 1, 5];
    lambda_Costate_L2[nLoopIndex_i, 6] := aQ_Diag_L2[6] * (x_Pred_L2[nLoopIndex_i, 6] - x_Ref_L2[6]) + aState_A_L2[6, 6] * lambda_Costate_L2[nLoopIndex_i + 1, 6];
    lambda_Costate_L2[nLoopIndex_i, 7] := aQ_Diag_L2[7] * (x_Pred_L2[nLoopIndex_i, 7] - x_Ref_L2[7]) + aState_A_L2[7, 7] * lambda_Costate_L2[nLoopIndex_i + 1, 7];
    lambda_Costate_L2[nLoopIndex_i, 8] := aQ_Diag_L2[8] * (x_Pred_L2[nLoopIndex_i, 8] - x_Ref_L2[8]) + aState_A_L2[8, 8] * lambda_Costate_L2[nLoopIndex_i + 1, 8];
END_FOR;
(* 5. Projected Gradient Descent Updates with Slew Limiting *)
FOR nLoopIndex_i := 0 TO 7 DO
    grad_U_L2[nLoopIndex_i, 1] := aState_B_L2[2, 1] * lambda_Costate_L2[nLoopIndex_i + 1, 2] + aR_Diag_L2[1] * u_Pred_L2[nLoopIndex_i, 1];
    grad_U_L2[nLoopIndex_i, 2] := aState_B_L2[3, 2] * lambda_Costate_L2[nLoopIndex_i + 1, 3] + aR_Diag_L2[2] * u_Pred_L2[nLoopIndex_i, 2];
    grad_U_L2[nLoopIndex_i, 3] := aState_B_L2[6, 3] * lambda_Costate_L2[nLoopIndex_i + 1, 6] + aR_Diag_L2[3] * u_Pred_L2[nLoopIndex_i, 3];
    grad_U_L2[nLoopIndex_i, 4] := aState_B_L2[6, 4] * lambda_Costate_L2[nLoopIndex_i + 1, 6] + aR_Diag_L2[4] * u_Pred_L2[nLoopIndex_i, 4];
    u_Pred_L2[nLoopIndex_i, 1] := u_Pred_L2[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L2[nLoopIndex_i, 1];
    u_Pred_L2[nLoopIndex_i, 2] := u_Pred_L2[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L2[nLoopIndex_i, 2];
    u_Pred_L2[nLoopIndex_i, 3] := u_Pred_L2[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L2[nLoopIndex_i, 3];
    u_Pred_L2[nLoopIndex_i, 4] := u_Pred_L2[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L2[nLoopIndex_i, 4];
    IF u_Pred_L2[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L2[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L2[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L2[nLoopIndex_i, 1] := -100.0; END_IF;
    IF u_Pred_L2[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L2[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L2[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L2[nLoopIndex_i, 2] := -2.5; END_IF;
    IF u_Pred_L2[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L2[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L2[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L2[nLoopIndex_i, 3] := -250.0; END_IF;
    IF u_Pred_L2[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L2[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L2[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L2[nLoopIndex_i, 4] := -50.0; END_IF;
END_FOR;
(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)
IF bEnableRecedingMPC AND bAutoMode THEN
    rLooperServoCurrent_L2 := u_Pred_L2[0, 1];
    rSpeedTrim_F2 := u_Pred_L2[0, 2];
    rRollGapTrim_F2 := u_Pred_L2[0, 3];
    rWRB_ServoCurrent_F2 := u_Pred_L2[0, 4];
ELSE
    rLooperServoCurrent_L2 := 0.0;
    rSpeedTrim_F2 := 0.0;
    rRollGapTrim_F2 := 0.0;
    rWRB_ServoCurrent_F2 := 0.0;
END_IF;
u_Input_Prev_L2[1] := rLooperServoCurrent_L2;
u_Input_Prev_L2[2] := rSpeedTrim_F2;
u_Input_Prev_L2[3] := rRollGapTrim_F2;
u_Input_Prev_L2[4] := rWRB_ServoCurrent_F2;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.3 LOOPER L3 RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F3-F4)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Dynamic Reference Target Trajectory x_Ref_L3 *)
x_Ref_L3[1] := rLooperAngle_SP_L3 * rDegToRad;
x_Ref_L3[2] := 0.0;
x_Ref_L3[3] := rSpecificTension_SP_L3;
x_Ref_L3[4] := rTargetDeliverySpeed;
x_Ref_L3[5] := rTargetDeliverySpeed;
x_Ref_L3[6] := 0.0;
x_Ref_L3[7] := 45.0;
x_Ref_L3[8] := 950.0;
aQ_Diag_L3[1] := 45.0; aQ_Diag_L3[2] := 15.0; aQ_Diag_L3[3] := 85.0; aQ_Diag_L3[4] := 25.0;
aQ_Diag_L3[5] := 25.0; aQ_Diag_L3[6] := 10.0; aQ_Diag_L3[7] := 5.0; aQ_Diag_L3[8] := 2.0;
aR_Diag_L3[1] := 0.12; aR_Diag_L3[2] := 0.45; aR_Diag_L3[3] := 0.20; aR_Diag_L3[4] := 0.08;
aR_Rate_L3[1] := 0.25; aR_Rate_L3[2] := 0.85; aR_Rate_L3[3] := 0.40; aR_Rate_L3[4] := 0.15;
aP_Diag_L3[1] := 120.0; aP_Diag_L3[2] := 40.0; aP_Diag_L3[3] := 220.0; aP_Diag_L3[4] := 60.0;
aP_Diag_L3[5] := 60.0; aP_Diag_L3[6] := 25.0; aP_Diag_L3[7] := 12.0; aP_Diag_L3[8] := 5.0;
FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L3[0, nLoopIndex_j] := x_State_L3[nLoopIndex_j]; END_FOR;
FOR nLoopIndex_i := 0 TO 7 DO
    u_Pred_L3[nLoopIndex_i, 1] := u_Input_L3[1];
    u_Pred_L3[nLoopIndex_i, 2] := u_Input_L3[2];
    u_Pred_L3[nLoopIndex_i, 3] := u_Input_L3[3];
    u_Pred_L3[nLoopIndex_i, 4] := u_Input_L3[4];
END_FOR;
(* 2. Forward State Trajectory Predictions across Horizon N=8 *)
FOR nLoopIndex_i := 0 TO 7 DO
    x_Pred_L3[nLoopIndex_i + 1, 1] := aState_A_L3[1, 1]*x_Pred_L3[nLoopIndex_i, 1] + aState_A_L3[1, 2]*x_Pred_L3[nLoopIndex_i, 2] + aState_A_L3[1, 3]*x_Pred_L3[nLoopIndex_i, 3];
    x_Pred_L3[nLoopIndex_i + 1, 2] := aState_A_L3[2, 1]*x_Pred_L3[nLoopIndex_i, 1] + aState_A_L3[2, 2]*x_Pred_L3[nLoopIndex_i, 2] + aState_A_L3[2, 3]*x_Pred_L3[nLoopIndex_i, 3] + aState_B_L3[2, 1]*u_Pred_L3[nLoopIndex_i, 1];
    x_Pred_L3[nLoopIndex_i + 1, 3] := aState_A_L3[3, 1]*x_Pred_L3[nLoopIndex_i, 1] + aState_A_L3[3, 2]*x_Pred_L3[nLoopIndex_i, 2] + aState_A_L3[3, 3]*x_Pred_L3[nLoopIndex_i, 3] + aState_A_L3[3, 4]*x_Pred_L3[nLoopIndex_i, 4] + aState_A_L3[3, 5]*x_Pred_L3[nLoopIndex_i, 5] + aState_B_L3[3, 2]*u_Pred_L3[nLoopIndex_i, 2];
    x_Pred_L3[nLoopIndex_i + 1, 4] := aState_A_L3[4, 4]*x_Pred_L3[nLoopIndex_i, 4] + aState_B_L3[4, 2]*u_Pred_L3[nLoopIndex_i, 2];
    x_Pred_L3[nLoopIndex_i + 1, 5] := aState_A_L3[5, 5]*x_Pred_L3[nLoopIndex_i, 5] + aState_B_L3[5, 3]*u_Pred_L3[nLoopIndex_i, 3];
    x_Pred_L3[nLoopIndex_i + 1, 6] := aState_A_L3[6, 6]*x_Pred_L3[nLoopIndex_i, 6] + aState_B_L3[6, 3]*u_Pred_L3[nLoopIndex_i, 3] + aState_B_L3[6, 4]*u_Pred_L3[nLoopIndex_i, 4];
    x_Pred_L3[nLoopIndex_i + 1, 7] := aState_A_L3[7, 7]*x_Pred_L3[nLoopIndex_i, 7];
    x_Pred_L3[nLoopIndex_i + 1, 8] := aState_A_L3[8, 8]*x_Pred_L3[nLoopIndex_i, 8];
END_FOR;
(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate_L3[8, 1] := aP_Diag_L3[1] * (x_Pred_L3[8, 1] - x_Ref_L3[1]);
lambda_Costate_L3[8, 2] := aP_Diag_L3[2] * (x_Pred_L3[8, 2] - x_Ref_L3[2]);
lambda_Costate_L3[8, 3] := aP_Diag_L3[3] * (x_Pred_L3[8, 3] - x_Ref_L3[3]);
lambda_Costate_L3[8, 4] := aP_Diag_L3[4] * (x_Pred_L3[8, 4] - x_Ref_L3[4]);
lambda_Costate_L3[8, 5] := aP_Diag_L3[5] * (x_Pred_L3[8, 5] - x_Ref_L3[5]);
lambda_Costate_L3[8, 6] := aP_Diag_L3[6] * (x_Pred_L3[8, 6] - x_Ref_L3[6]);
lambda_Costate_L3[8, 7] := aP_Diag_L3[7] * (x_Pred_L3[8, 7] - x_Ref_L3[7]);
lambda_Costate_L3[8, 8] := aP_Diag_L3[8] * (x_Pred_L3[8, 8] - x_Ref_L3[8]);
(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)
FOR nLoopIndex_i := 7 TO 0 BY -1 DO
    lambda_Costate_L3[nLoopIndex_i, 1] := aQ_Diag_L3[1] * (x_Pred_L3[nLoopIndex_i, 1] - x_Ref_L3[1]) + aState_A_L3[1, 1] * lambda_Costate_L3[nLoopIndex_i + 1, 1];
    lambda_Costate_L3[nLoopIndex_i, 2] := aQ_Diag_L3[2] * (x_Pred_L3[nLoopIndex_i, 2] - x_Ref_L3[2]) + aState_A_L3[2, 2] * lambda_Costate_L3[nLoopIndex_i + 1, 2];
    lambda_Costate_L3[nLoopIndex_i, 3] := aQ_Diag_L3[3] * (x_Pred_L3[nLoopIndex_i, 3] - x_Ref_L3[3]) + aState_A_L3[3, 3] * lambda_Costate_L3[nLoopIndex_i + 1, 3];
    lambda_Costate_L3[nLoopIndex_i, 4] := aQ_Diag_L3[4] * (x_Pred_L3[nLoopIndex_i, 4] - x_Ref_L3[4]) + aState_A_L3[4, 4] * lambda_Costate_L3[nLoopIndex_i + 1, 4];
    lambda_Costate_L3[nLoopIndex_i, 5] := aQ_Diag_L3[5] * (x_Pred_L3[nLoopIndex_i, 5] - x_Ref_L3[5]) + aState_A_L3[5, 5] * lambda_Costate_L3[nLoopIndex_i + 1, 5];
    lambda_Costate_L3[nLoopIndex_i, 6] := aQ_Diag_L3[6] * (x_Pred_L3[nLoopIndex_i, 6] - x_Ref_L3[6]) + aState_A_L3[6, 6] * lambda_Costate_L3[nLoopIndex_i + 1, 6];
    lambda_Costate_L3[nLoopIndex_i, 7] := aQ_Diag_L3[7] * (x_Pred_L3[nLoopIndex_i, 7] - x_Ref_L3[7]) + aState_A_L3[7, 7] * lambda_Costate_L3[nLoopIndex_i + 1, 7];
    lambda_Costate_L3[nLoopIndex_i, 8] := aQ_Diag_L3[8] * (x_Pred_L3[nLoopIndex_i, 8] - x_Ref_L3[8]) + aState_A_L3[8, 8] * lambda_Costate_L3[nLoopIndex_i + 1, 8];
END_FOR;
(* 5. Projected Gradient Descent Updates with Slew Limiting *)
FOR nLoopIndex_i := 0 TO 7 DO
    grad_U_L3[nLoopIndex_i, 1] := aState_B_L3[2, 1] * lambda_Costate_L3[nLoopIndex_i + 1, 2] + aR_Diag_L3[1] * u_Pred_L3[nLoopIndex_i, 1];
    grad_U_L3[nLoopIndex_i, 2] := aState_B_L3[3, 2] * lambda_Costate_L3[nLoopIndex_i + 1, 3] + aR_Diag_L3[2] * u_Pred_L3[nLoopIndex_i, 2];
    grad_U_L3[nLoopIndex_i, 3] := aState_B_L3[6, 3] * lambda_Costate_L3[nLoopIndex_i + 1, 6] + aR_Diag_L3[3] * u_Pred_L3[nLoopIndex_i, 3];
    grad_U_L3[nLoopIndex_i, 4] := aState_B_L3[6, 4] * lambda_Costate_L3[nLoopIndex_i + 1, 6] + aR_Diag_L3[4] * u_Pred_L3[nLoopIndex_i, 4];
    u_Pred_L3[nLoopIndex_i, 1] := u_Pred_L3[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L3[nLoopIndex_i, 1];
    u_Pred_L3[nLoopIndex_i, 2] := u_Pred_L3[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L3[nLoopIndex_i, 2];
    u_Pred_L3[nLoopIndex_i, 3] := u_Pred_L3[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L3[nLoopIndex_i, 3];
    u_Pred_L3[nLoopIndex_i, 4] := u_Pred_L3[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L3[nLoopIndex_i, 4];
    IF u_Pred_L3[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L3[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L3[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L3[nLoopIndex_i, 1] := -100.0; END_IF;
    IF u_Pred_L3[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L3[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L3[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L3[nLoopIndex_i, 2] := -2.5; END_IF;
    IF u_Pred_L3[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L3[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L3[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L3[nLoopIndex_i, 3] := -250.0; END_IF;
    IF u_Pred_L3[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L3[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L3[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L3[nLoopIndex_i, 4] := -50.0; END_IF;
END_FOR;
(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)
IF bEnableRecedingMPC AND bAutoMode THEN
    rLooperServoCurrent_L3 := u_Pred_L3[0, 1];
    rSpeedTrim_F3 := u_Pred_L3[0, 2];
    rRollGapTrim_F3 := u_Pred_L3[0, 3];
    rWRB_ServoCurrent_F3 := u_Pred_L3[0, 4];
ELSE
    rLooperServoCurrent_L3 := 0.0;
    rSpeedTrim_F3 := 0.0;
    rRollGapTrim_F3 := 0.0;
    rWRB_ServoCurrent_F3 := 0.0;
END_IF;
u_Input_Prev_L3[1] := rLooperServoCurrent_L3;
u_Input_Prev_L3[2] := rSpeedTrim_F3;
u_Input_Prev_L3[3] := rRollGapTrim_F3;
u_Input_Prev_L3[4] := rWRB_ServoCurrent_F3;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.4 LOOPER L4 RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F4-F5)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Dynamic Reference Target Trajectory x_Ref_L4 *)
x_Ref_L4[1] := rLooperAngle_SP_L4 * rDegToRad;
x_Ref_L4[2] := 0.0;
x_Ref_L4[3] := rSpecificTension_SP_L4;
x_Ref_L4[4] := rTargetDeliverySpeed;
x_Ref_L4[5] := rTargetDeliverySpeed;
x_Ref_L4[6] := 0.0;
x_Ref_L4[7] := 45.0;
x_Ref_L4[8] := 950.0;
aQ_Diag_L4[1] := 45.0; aQ_Diag_L4[2] := 15.0; aQ_Diag_L4[3] := 85.0; aQ_Diag_L4[4] := 25.0;
aQ_Diag_L4[5] := 25.0; aQ_Diag_L4[6] := 10.0; aQ_Diag_L4[7] := 5.0; aQ_Diag_L4[8] := 2.0;
aR_Diag_L4[1] := 0.12; aR_Diag_L4[2] := 0.45; aR_Diag_L4[3] := 0.20; aR_Diag_L4[4] := 0.08;
aR_Rate_L4[1] := 0.25; aR_Rate_L4[2] := 0.85; aR_Rate_L4[3] := 0.40; aR_Rate_L4[4] := 0.15;
aP_Diag_L4[1] := 120.0; aP_Diag_L4[2] := 40.0; aP_Diag_L4[3] := 220.0; aP_Diag_L4[4] := 60.0;
aP_Diag_L4[5] := 60.0; aP_Diag_L4[6] := 25.0; aP_Diag_L4[7] := 12.0; aP_Diag_L4[8] := 5.0;
FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L4[0, nLoopIndex_j] := x_State_L4[nLoopIndex_j]; END_FOR;
FOR nLoopIndex_i := 0 TO 7 DO
    u_Pred_L4[nLoopIndex_i, 1] := u_Input_L4[1];
    u_Pred_L4[nLoopIndex_i, 2] := u_Input_L4[2];
    u_Pred_L4[nLoopIndex_i, 3] := u_Input_L4[3];
    u_Pred_L4[nLoopIndex_i, 4] := u_Input_L4[4];
END_FOR;
(* 2. Forward State Trajectory Predictions across Horizon N=8 *)
FOR nLoopIndex_i := 0 TO 7 DO
    x_Pred_L4[nLoopIndex_i + 1, 1] := aState_A_L4[1, 1]*x_Pred_L4[nLoopIndex_i, 1] + aState_A_L4[1, 2]*x_Pred_L4[nLoopIndex_i, 2] + aState_A_L4[1, 3]*x_Pred_L4[nLoopIndex_i, 3];
    x_Pred_L4[nLoopIndex_i + 1, 2] := aState_A_L4[2, 1]*x_Pred_L4[nLoopIndex_i, 1] + aState_A_L4[2, 2]*x_Pred_L4[nLoopIndex_i, 2] + aState_A_L4[2, 3]*x_Pred_L4[nLoopIndex_i, 3] + aState_B_L4[2, 1]*u_Pred_L4[nLoopIndex_i, 1];
    x_Pred_L4[nLoopIndex_i + 1, 3] := aState_A_L4[3, 1]*x_Pred_L4[nLoopIndex_i, 1] + aState_A_L4[3, 2]*x_Pred_L4[nLoopIndex_i, 2] + aState_A_L4[3, 3]*x_Pred_L4[nLoopIndex_i, 3] + aState_A_L4[3, 4]*x_Pred_L4[nLoopIndex_i, 4] + aState_A_L4[3, 5]*x_Pred_L4[nLoopIndex_i, 5] + aState_B_L4[3, 2]*u_Pred_L4[nLoopIndex_i, 2];
    x_Pred_L4[nLoopIndex_i + 1, 4] := aState_A_L4[4, 4]*x_Pred_L4[nLoopIndex_i, 4] + aState_B_L4[4, 2]*u_Pred_L4[nLoopIndex_i, 2];
    x_Pred_L4[nLoopIndex_i + 1, 5] := aState_A_L4[5, 5]*x_Pred_L4[nLoopIndex_i, 5] + aState_B_L4[5, 3]*u_Pred_L4[nLoopIndex_i, 3];
    x_Pred_L4[nLoopIndex_i + 1, 6] := aState_A_L4[6, 6]*x_Pred_L4[nLoopIndex_i, 6] + aState_B_L4[6, 3]*u_Pred_L4[nLoopIndex_i, 3] + aState_B_L4[6, 4]*u_Pred_L4[nLoopIndex_i, 4];
    x_Pred_L4[nLoopIndex_i + 1, 7] := aState_A_L4[7, 7]*x_Pred_L4[nLoopIndex_i, 7];
    x_Pred_L4[nLoopIndex_i + 1, 8] := aState_A_L4[8, 8]*x_Pred_L4[nLoopIndex_i, 8];
END_FOR;
(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate_L4[8, 1] := aP_Diag_L4[1] * (x_Pred_L4[8, 1] - x_Ref_L4[1]);
lambda_Costate_L4[8, 2] := aP_Diag_L4[2] * (x_Pred_L4[8, 2] - x_Ref_L4[2]);
lambda_Costate_L4[8, 3] := aP_Diag_L4[3] * (x_Pred_L4[8, 3] - x_Ref_L4[3]);
lambda_Costate_L4[8, 4] := aP_Diag_L4[4] * (x_Pred_L4[8, 4] - x_Ref_L4[4]);
lambda_Costate_L4[8, 5] := aP_Diag_L4[5] * (x_Pred_L4[8, 5] - x_Ref_L4[5]);
lambda_Costate_L4[8, 6] := aP_Diag_L4[6] * (x_Pred_L4[8, 6] - x_Ref_L4[6]);
lambda_Costate_L4[8, 7] := aP_Diag_L4[7] * (x_Pred_L4[8, 7] - x_Ref_L4[7]);
lambda_Costate_L4[8, 8] := aP_Diag_L4[8] * (x_Pred_L4[8, 8] - x_Ref_L4[8]);
(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)
FOR nLoopIndex_i := 7 TO 0 BY -1 DO
    lambda_Costate_L4[nLoopIndex_i, 1] := aQ_Diag_L4[1] * (x_Pred_L4[nLoopIndex_i, 1] - x_Ref_L4[1]) + aState_A_L4[1, 1] * lambda_Costate_L4[nLoopIndex_i + 1, 1];
    lambda_Costate_L4[nLoopIndex_i, 2] := aQ_Diag_L4[2] * (x_Pred_L4[nLoopIndex_i, 2] - x_Ref_L4[2]) + aState_A_L4[2, 2] * lambda_Costate_L4[nLoopIndex_i + 1, 2];
    lambda_Costate_L4[nLoopIndex_i, 3] := aQ_Diag_L4[3] * (x_Pred_L4[nLoopIndex_i, 3] - x_Ref_L4[3]) + aState_A_L4[3, 3] * lambda_Costate_L4[nLoopIndex_i + 1, 3];
    lambda_Costate_L4[nLoopIndex_i, 4] := aQ_Diag_L4[4] * (x_Pred_L4[nLoopIndex_i, 4] - x_Ref_L4[4]) + aState_A_L4[4, 4] * lambda_Costate_L4[nLoopIndex_i + 1, 4];
    lambda_Costate_L4[nLoopIndex_i, 5] := aQ_Diag_L4[5] * (x_Pred_L4[nLoopIndex_i, 5] - x_Ref_L4[5]) + aState_A_L4[5, 5] * lambda_Costate_L4[nLoopIndex_i + 1, 5];
    lambda_Costate_L4[nLoopIndex_i, 6] := aQ_Diag_L4[6] * (x_Pred_L4[nLoopIndex_i, 6] - x_Ref_L4[6]) + aState_A_L4[6, 6] * lambda_Costate_L4[nLoopIndex_i + 1, 6];
    lambda_Costate_L4[nLoopIndex_i, 7] := aQ_Diag_L4[7] * (x_Pred_L4[nLoopIndex_i, 7] - x_Ref_L4[7]) + aState_A_L4[7, 7] * lambda_Costate_L4[nLoopIndex_i + 1, 7];
    lambda_Costate_L4[nLoopIndex_i, 8] := aQ_Diag_L4[8] * (x_Pred_L4[nLoopIndex_i, 8] - x_Ref_L4[8]) + aState_A_L4[8, 8] * lambda_Costate_L4[nLoopIndex_i + 1, 8];
END_FOR;
(* 5. Projected Gradient Descent Updates with Slew Limiting *)
FOR nLoopIndex_i := 0 TO 7 DO
    grad_U_L4[nLoopIndex_i, 1] := aState_B_L4[2, 1] * lambda_Costate_L4[nLoopIndex_i + 1, 2] + aR_Diag_L4[1] * u_Pred_L4[nLoopIndex_i, 1];
    grad_U_L4[nLoopIndex_i, 2] := aState_B_L4[3, 2] * lambda_Costate_L4[nLoopIndex_i + 1, 3] + aR_Diag_L4[2] * u_Pred_L4[nLoopIndex_i, 2];
    grad_U_L4[nLoopIndex_i, 3] := aState_B_L4[6, 3] * lambda_Costate_L4[nLoopIndex_i + 1, 6] + aR_Diag_L4[3] * u_Pred_L4[nLoopIndex_i, 3];
    grad_U_L4[nLoopIndex_i, 4] := aState_B_L4[6, 4] * lambda_Costate_L4[nLoopIndex_i + 1, 6] + aR_Diag_L4[4] * u_Pred_L4[nLoopIndex_i, 4];
    u_Pred_L4[nLoopIndex_i, 1] := u_Pred_L4[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L4[nLoopIndex_i, 1];
    u_Pred_L4[nLoopIndex_i, 2] := u_Pred_L4[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L4[nLoopIndex_i, 2];
    u_Pred_L4[nLoopIndex_i, 3] := u_Pred_L4[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L4[nLoopIndex_i, 3];
    u_Pred_L4[nLoopIndex_i, 4] := u_Pred_L4[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L4[nLoopIndex_i, 4];
    IF u_Pred_L4[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L4[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L4[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L4[nLoopIndex_i, 1] := -100.0; END_IF;
    IF u_Pred_L4[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L4[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L4[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L4[nLoopIndex_i, 2] := -2.5; END_IF;
    IF u_Pred_L4[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L4[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L4[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L4[nLoopIndex_i, 3] := -250.0; END_IF;
    IF u_Pred_L4[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L4[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L4[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L4[nLoopIndex_i, 4] := -50.0; END_IF;
END_FOR;
(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)
IF bEnableRecedingMPC AND bAutoMode THEN
    rLooperServoCurrent_L4 := u_Pred_L4[0, 1];
    rSpeedTrim_F4 := u_Pred_L4[0, 2];
    rRollGapTrim_F4 := u_Pred_L4[0, 3];
    rWRB_ServoCurrent_F4 := u_Pred_L4[0, 4];
ELSE
    rLooperServoCurrent_L4 := 0.0;
    rSpeedTrim_F4 := 0.0;
    rRollGapTrim_F4 := 0.0;
    rWRB_ServoCurrent_F4 := 0.0;
END_IF;
u_Input_Prev_L4[1] := rLooperServoCurrent_L4;
u_Input_Prev_L4[2] := rSpeedTrim_F4;
u_Input_Prev_L4[3] := rRollGapTrim_F4;
u_Input_Prev_L4[4] := rWRB_ServoCurrent_F4;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.5 LOOPER L5 RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F5-F6)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Dynamic Reference Target Trajectory x_Ref_L5 *)
x_Ref_L5[1] := rLooperAngle_SP_L5 * rDegToRad;
x_Ref_L5[2] := 0.0;
x_Ref_L5[3] := rSpecificTension_SP_L5;
x_Ref_L5[4] := rTargetDeliverySpeed;
x_Ref_L5[5] := rTargetDeliverySpeed;
x_Ref_L5[6] := 0.0;
x_Ref_L5[7] := 45.0;
x_Ref_L5[8] := 950.0;
aQ_Diag_L5[1] := 45.0; aQ_Diag_L5[2] := 15.0; aQ_Diag_L5[3] := 85.0; aQ_Diag_L5[4] := 25.0;
aQ_Diag_L5[5] := 25.0; aQ_Diag_L5[6] := 10.0; aQ_Diag_L5[7] := 5.0; aQ_Diag_L5[8] := 2.0;
aR_Diag_L5[1] := 0.12; aR_Diag_L5[2] := 0.45; aR_Diag_L5[3] := 0.20; aR_Diag_L5[4] := 0.08;
aR_Rate_L5[1] := 0.25; aR_Rate_L5[2] := 0.85; aR_Rate_L5[3] := 0.40; aR_Rate_L5[4] := 0.15;
aP_Diag_L5[1] := 120.0; aP_Diag_L5[2] := 40.0; aP_Diag_L5[3] := 220.0; aP_Diag_L5[4] := 60.0;
aP_Diag_L5[5] := 60.0; aP_Diag_L5[6] := 25.0; aP_Diag_L5[7] := 12.0; aP_Diag_L5[8] := 5.0;
FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L5[0, nLoopIndex_j] := x_State_L5[nLoopIndex_j]; END_FOR;
FOR nLoopIndex_i := 0 TO 7 DO
    u_Pred_L5[nLoopIndex_i, 1] := u_Input_L5[1];
    u_Pred_L5[nLoopIndex_i, 2] := u_Input_L5[2];
    u_Pred_L5[nLoopIndex_i, 3] := u_Input_L5[3];
    u_Pred_L5[nLoopIndex_i, 4] := u_Input_L5[4];
END_FOR;
(* 2. Forward State Trajectory Predictions across Horizon N=8 *)
FOR nLoopIndex_i := 0 TO 7 DO
    x_Pred_L5[nLoopIndex_i + 1, 1] := aState_A_L5[1, 1]*x_Pred_L5[nLoopIndex_i, 1] + aState_A_L5[1, 2]*x_Pred_L5[nLoopIndex_i, 2] + aState_A_L5[1, 3]*x_Pred_L5[nLoopIndex_i, 3];
    x_Pred_L5[nLoopIndex_i + 1, 2] := aState_A_L5[2, 1]*x_Pred_L5[nLoopIndex_i, 1] + aState_A_L5[2, 2]*x_Pred_L5[nLoopIndex_i, 2] + aState_A_L5[2, 3]*x_Pred_L5[nLoopIndex_i, 3] + aState_B_L5[2, 1]*u_Pred_L5[nLoopIndex_i, 1];
    x_Pred_L5[nLoopIndex_i + 1, 3] := aState_A_L5[3, 1]*x_Pred_L5[nLoopIndex_i, 1] + aState_A_L5[3, 2]*x_Pred_L5[nLoopIndex_i, 2] + aState_A_L5[3, 3]*x_Pred_L5[nLoopIndex_i, 3] + aState_A_L5[3, 4]*x_Pred_L5[nLoopIndex_i, 4] + aState_A_L5[3, 5]*x_Pred_L5[nLoopIndex_i, 5] + aState_B_L5[3, 2]*u_Pred_L5[nLoopIndex_i, 2];
    x_Pred_L5[nLoopIndex_i + 1, 4] := aState_A_L5[4, 4]*x_Pred_L5[nLoopIndex_i, 4] + aState_B_L5[4, 2]*u_Pred_L5[nLoopIndex_i, 2];
    x_Pred_L5[nLoopIndex_i + 1, 5] := aState_A_L5[5, 5]*x_Pred_L5[nLoopIndex_i, 5] + aState_B_L5[5, 3]*u_Pred_L5[nLoopIndex_i, 3];
    x_Pred_L5[nLoopIndex_i + 1, 6] := aState_A_L5[6, 6]*x_Pred_L5[nLoopIndex_i, 6] + aState_B_L5[6, 3]*u_Pred_L5[nLoopIndex_i, 3] + aState_B_L5[6, 4]*u_Pred_L5[nLoopIndex_i, 4];
    x_Pred_L5[nLoopIndex_i + 1, 7] := aState_A_L5[7, 7]*x_Pred_L5[nLoopIndex_i, 7];
    x_Pred_L5[nLoopIndex_i + 1, 8] := aState_A_L5[8, 8]*x_Pred_L5[nLoopIndex_i, 8];
END_FOR;
(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate_L5[8, 1] := aP_Diag_L5[1] * (x_Pred_L5[8, 1] - x_Ref_L5[1]);
lambda_Costate_L5[8, 2] := aP_Diag_L5[2] * (x_Pred_L5[8, 2] - x_Ref_L5[2]);
lambda_Costate_L5[8, 3] := aP_Diag_L5[3] * (x_Pred_L5[8, 3] - x_Ref_L5[3]);
lambda_Costate_L5[8, 4] := aP_Diag_L5[4] * (x_Pred_L5[8, 4] - x_Ref_L5[4]);
lambda_Costate_L5[8, 5] := aP_Diag_L5[5] * (x_Pred_L5[8, 5] - x_Ref_L5[5]);
lambda_Costate_L5[8, 6] := aP_Diag_L5[6] * (x_Pred_L5[8, 6] - x_Ref_L5[6]);
lambda_Costate_L5[8, 7] := aP_Diag_L5[7] * (x_Pred_L5[8, 7] - x_Ref_L5[7]);
lambda_Costate_L5[8, 8] := aP_Diag_L5[8] * (x_Pred_L5[8, 8] - x_Ref_L5[8]);
(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)
FOR nLoopIndex_i := 7 TO 0 BY -1 DO
    lambda_Costate_L5[nLoopIndex_i, 1] := aQ_Diag_L5[1] * (x_Pred_L5[nLoopIndex_i, 1] - x_Ref_L5[1]) + aState_A_L5[1, 1] * lambda_Costate_L5[nLoopIndex_i + 1, 1];
    lambda_Costate_L5[nLoopIndex_i, 2] := aQ_Diag_L5[2] * (x_Pred_L5[nLoopIndex_i, 2] - x_Ref_L5[2]) + aState_A_L5[2, 2] * lambda_Costate_L5[nLoopIndex_i + 1, 2];
    lambda_Costate_L5[nLoopIndex_i, 3] := aQ_Diag_L5[3] * (x_Pred_L5[nLoopIndex_i, 3] - x_Ref_L5[3]) + aState_A_L5[3, 3] * lambda_Costate_L5[nLoopIndex_i + 1, 3];
    lambda_Costate_L5[nLoopIndex_i, 4] := aQ_Diag_L5[4] * (x_Pred_L5[nLoopIndex_i, 4] - x_Ref_L5[4]) + aState_A_L5[4, 4] * lambda_Costate_L5[nLoopIndex_i + 1, 4];
    lambda_Costate_L5[nLoopIndex_i, 5] := aQ_Diag_L5[5] * (x_Pred_L5[nLoopIndex_i, 5] - x_Ref_L5[5]) + aState_A_L5[5, 5] * lambda_Costate_L5[nLoopIndex_i + 1, 5];
    lambda_Costate_L5[nLoopIndex_i, 6] := aQ_Diag_L5[6] * (x_Pred_L5[nLoopIndex_i, 6] - x_Ref_L5[6]) + aState_A_L5[6, 6] * lambda_Costate_L5[nLoopIndex_i + 1, 6];
    lambda_Costate_L5[nLoopIndex_i, 7] := aQ_Diag_L5[7] * (x_Pred_L5[nLoopIndex_i, 7] - x_Ref_L5[7]) + aState_A_L5[7, 7] * lambda_Costate_L5[nLoopIndex_i + 1, 7];
    lambda_Costate_L5[nLoopIndex_i, 8] := aQ_Diag_L5[8] * (x_Pred_L5[nLoopIndex_i, 8] - x_Ref_L5[8]) + aState_A_L5[8, 8] * lambda_Costate_L5[nLoopIndex_i + 1, 8];
END_FOR;
(* 5. Projected Gradient Descent Updates with Slew Limiting *)
FOR nLoopIndex_i := 0 TO 7 DO
    grad_U_L5[nLoopIndex_i, 1] := aState_B_L5[2, 1] * lambda_Costate_L5[nLoopIndex_i + 1, 2] + aR_Diag_L5[1] * u_Pred_L5[nLoopIndex_i, 1];
    grad_U_L5[nLoopIndex_i, 2] := aState_B_L5[3, 2] * lambda_Costate_L5[nLoopIndex_i + 1, 3] + aR_Diag_L5[2] * u_Pred_L5[nLoopIndex_i, 2];
    grad_U_L5[nLoopIndex_i, 3] := aState_B_L5[6, 3] * lambda_Costate_L5[nLoopIndex_i + 1, 6] + aR_Diag_L5[3] * u_Pred_L5[nLoopIndex_i, 3];
    grad_U_L5[nLoopIndex_i, 4] := aState_B_L5[6, 4] * lambda_Costate_L5[nLoopIndex_i + 1, 6] + aR_Diag_L5[4] * u_Pred_L5[nLoopIndex_i, 4];
    u_Pred_L5[nLoopIndex_i, 1] := u_Pred_L5[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L5[nLoopIndex_i, 1];
    u_Pred_L5[nLoopIndex_i, 2] := u_Pred_L5[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L5[nLoopIndex_i, 2];
    u_Pred_L5[nLoopIndex_i, 3] := u_Pred_L5[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L5[nLoopIndex_i, 3];
    u_Pred_L5[nLoopIndex_i, 4] := u_Pred_L5[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L5[nLoopIndex_i, 4];
    IF u_Pred_L5[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L5[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L5[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L5[nLoopIndex_i, 1] := -100.0; END_IF;
    IF u_Pred_L5[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L5[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L5[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L5[nLoopIndex_i, 2] := -2.5; END_IF;
    IF u_Pred_L5[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L5[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L5[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L5[nLoopIndex_i, 3] := -250.0; END_IF;
    IF u_Pred_L5[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L5[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L5[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L5[nLoopIndex_i, 4] := -50.0; END_IF;
END_FOR;
(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)
IF bEnableRecedingMPC AND bAutoMode THEN
    rLooperServoCurrent_L5 := u_Pred_L5[0, 1];
    rSpeedTrim_F5 := u_Pred_L5[0, 2];
    rRollGapTrim_F5 := u_Pred_L5[0, 3];
    rWRB_ServoCurrent_F5 := u_Pred_L5[0, 4];
ELSE
    rLooperServoCurrent_L5 := 0.0;
    rSpeedTrim_F5 := 0.0;
    rRollGapTrim_F5 := 0.0;
    rWRB_ServoCurrent_F5 := 0.0;
END_IF;
u_Input_Prev_L5[1] := rLooperServoCurrent_L5;
u_Input_Prev_L5[2] := rSpeedTrim_F5;
u_Input_Prev_L5[3] := rRollGapTrim_F5;
u_Input_Prev_L5[4] := rWRB_ServoCurrent_F5;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.6 LOOPER L6 RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F6-F7)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Dynamic Reference Target Trajectory x_Ref_L6 *)
x_Ref_L6[1] := rLooperAngle_SP_L6 * rDegToRad;
x_Ref_L6[2] := 0.0;
x_Ref_L6[3] := rSpecificTension_SP_L6;
x_Ref_L6[4] := rTargetDeliverySpeed;
x_Ref_L6[5] := rTargetDeliverySpeed;
x_Ref_L6[6] := 0.0;
x_Ref_L6[7] := 45.0;
x_Ref_L6[8] := 950.0;
aQ_Diag_L6[1] := 45.0; aQ_Diag_L6[2] := 15.0; aQ_Diag_L6[3] := 85.0; aQ_Diag_L6[4] := 25.0;
aQ_Diag_L6[5] := 25.0; aQ_Diag_L6[6] := 10.0; aQ_Diag_L6[7] := 5.0; aQ_Diag_L6[8] := 2.0;
aR_Diag_L6[1] := 0.12; aR_Diag_L6[2] := 0.45; aR_Diag_L6[3] := 0.20; aR_Diag_L6[4] := 0.08;
aR_Rate_L6[1] := 0.25; aR_Rate_L6[2] := 0.85; aR_Rate_L6[3] := 0.40; aR_Rate_L6[4] := 0.15;
aP_Diag_L6[1] := 120.0; aP_Diag_L6[2] := 40.0; aP_Diag_L6[3] := 220.0; aP_Diag_L6[4] := 60.0;
aP_Diag_L6[5] := 60.0; aP_Diag_L6[6] := 25.0; aP_Diag_L6[7] := 12.0; aP_Diag_L6[8] := 5.0;
FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L6[0, nLoopIndex_j] := x_State_L6[nLoopIndex_j]; END_FOR;
FOR nLoopIndex_i := 0 TO 7 DO
    u_Pred_L6[nLoopIndex_i, 1] := u_Input_L6[1];
    u_Pred_L6[nLoopIndex_i, 2] := u_Input_L6[2];
    u_Pred_L6[nLoopIndex_i, 3] := u_Input_L6[3];
    u_Pred_L6[nLoopIndex_i, 4] := u_Input_L6[4];
END_FOR;
(* 2. Forward State Trajectory Predictions across Horizon N=8 *)
FOR nLoopIndex_i := 0 TO 7 DO
    x_Pred_L6[nLoopIndex_i + 1, 1] := aState_A_L6[1, 1]*x_Pred_L6[nLoopIndex_i, 1] + aState_A_L6[1, 2]*x_Pred_L6[nLoopIndex_i, 2] + aState_A_L6[1, 3]*x_Pred_L6[nLoopIndex_i, 3];
    x_Pred_L6[nLoopIndex_i + 1, 2] := aState_A_L6[2, 1]*x_Pred_L6[nLoopIndex_i, 1] + aState_A_L6[2, 2]*x_Pred_L6[nLoopIndex_i, 2] + aState_A_L6[2, 3]*x_Pred_L6[nLoopIndex_i, 3] + aState_B_L6[2, 1]*u_Pred_L6[nLoopIndex_i, 1];
    x_Pred_L6[nLoopIndex_i + 1, 3] := aState_A_L6[3, 1]*x_Pred_L6[nLoopIndex_i, 1] + aState_A_L6[3, 2]*x_Pred_L6[nLoopIndex_i, 2] + aState_A_L6[3, 3]*x_Pred_L6[nLoopIndex_i, 3] + aState_A_L6[3, 4]*x_Pred_L6[nLoopIndex_i, 4] + aState_A_L6[3, 5]*x_Pred_L6[nLoopIndex_i, 5] + aState_B_L6[3, 2]*u_Pred_L6[nLoopIndex_i, 2];
    x_Pred_L6[nLoopIndex_i + 1, 4] := aState_A_L6[4, 4]*x_Pred_L6[nLoopIndex_i, 4] + aState_B_L6[4, 2]*u_Pred_L6[nLoopIndex_i, 2];
    x_Pred_L6[nLoopIndex_i + 1, 5] := aState_A_L6[5, 5]*x_Pred_L6[nLoopIndex_i, 5] + aState_B_L6[5, 3]*u_Pred_L6[nLoopIndex_i, 3];
    x_Pred_L6[nLoopIndex_i + 1, 6] := aState_A_L6[6, 6]*x_Pred_L6[nLoopIndex_i, 6] + aState_B_L6[6, 3]*u_Pred_L6[nLoopIndex_i, 3] + aState_B_L6[6, 4]*u_Pred_L6[nLoopIndex_i, 4];
    x_Pred_L6[nLoopIndex_i + 1, 7] := aState_A_L6[7, 7]*x_Pred_L6[nLoopIndex_i, 7];
    x_Pred_L6[nLoopIndex_i + 1, 8] := aState_A_L6[8, 8]*x_Pred_L6[nLoopIndex_i, 8];
END_FOR;
(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate_L6[8, 1] := aP_Diag_L6[1] * (x_Pred_L6[8, 1] - x_Ref_L6[1]);
lambda_Costate_L6[8, 2] := aP_Diag_L6[2] * (x_Pred_L6[8, 2] - x_Ref_L6[2]);
lambda_Costate_L6[8, 3] := aP_Diag_L6[3] * (x_Pred_L6[8, 3] - x_Ref_L6[3]);
lambda_Costate_L6[8, 4] := aP_Diag_L6[4] * (x_Pred_L6[8, 4] - x_Ref_L6[4]);
lambda_Costate_L6[8, 5] := aP_Diag_L6[5] * (x_Pred_L6[8, 5] - x_Ref_L6[5]);
lambda_Costate_L6[8, 6] := aP_Diag_L6[6] * (x_Pred_L6[8, 6] - x_Ref_L6[6]);
lambda_Costate_L6[8, 7] := aP_Diag_L6[7] * (x_Pred_L6[8, 7] - x_Ref_L6[7]);
lambda_Costate_L6[8, 8] := aP_Diag_L6[8] * (x_Pred_L6[8, 8] - x_Ref_L6[8]);
(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)
FOR nLoopIndex_i := 7 TO 0 BY -1 DO
    lambda_Costate_L6[nLoopIndex_i, 1] := aQ_Diag_L6[1] * (x_Pred_L6[nLoopIndex_i, 1] - x_Ref_L6[1]) + aState_A_L6[1, 1] * lambda_Costate_L6[nLoopIndex_i + 1, 1];
    lambda_Costate_L6[nLoopIndex_i, 2] := aQ_Diag_L6[2] * (x_Pred_L6[nLoopIndex_i, 2] - x_Ref_L6[2]) + aState_A_L6[2, 2] * lambda_Costate_L6[nLoopIndex_i + 1, 2];
    lambda_Costate_L6[nLoopIndex_i, 3] := aQ_Diag_L6[3] * (x_Pred_L6[nLoopIndex_i, 3] - x_Ref_L6[3]) + aState_A_L6[3, 3] * lambda_Costate_L6[nLoopIndex_i + 1, 3];
    lambda_Costate_L6[nLoopIndex_i, 4] := aQ_Diag_L6[4] * (x_Pred_L6[nLoopIndex_i, 4] - x_Ref_L6[4]) + aState_A_L6[4, 4] * lambda_Costate_L6[nLoopIndex_i + 1, 4];
    lambda_Costate_L6[nLoopIndex_i, 5] := aQ_Diag_L6[5] * (x_Pred_L6[nLoopIndex_i, 5] - x_Ref_L6[5]) + aState_A_L6[5, 5] * lambda_Costate_L6[nLoopIndex_i + 1, 5];
    lambda_Costate_L6[nLoopIndex_i, 6] := aQ_Diag_L6[6] * (x_Pred_L6[nLoopIndex_i, 6] - x_Ref_L6[6]) + aState_A_L6[6, 6] * lambda_Costate_L6[nLoopIndex_i + 1, 6];
    lambda_Costate_L6[nLoopIndex_i, 7] := aQ_Diag_L6[7] * (x_Pred_L6[nLoopIndex_i, 7] - x_Ref_L6[7]) + aState_A_L6[7, 7] * lambda_Costate_L6[nLoopIndex_i + 1, 7];
    lambda_Costate_L6[nLoopIndex_i, 8] := aQ_Diag_L6[8] * (x_Pred_L6[nLoopIndex_i, 8] - x_Ref_L6[8]) + aState_A_L6[8, 8] * lambda_Costate_L6[nLoopIndex_i + 1, 8];
END_FOR;
(* 5. Projected Gradient Descent Updates with Slew Limiting *)
FOR nLoopIndex_i := 0 TO 7 DO
    grad_U_L6[nLoopIndex_i, 1] := aState_B_L6[2, 1] * lambda_Costate_L6[nLoopIndex_i + 1, 2] + aR_Diag_L6[1] * u_Pred_L6[nLoopIndex_i, 1];
    grad_U_L6[nLoopIndex_i, 2] := aState_B_L6[3, 2] * lambda_Costate_L6[nLoopIndex_i + 1, 3] + aR_Diag_L6[2] * u_Pred_L6[nLoopIndex_i, 2];
    grad_U_L6[nLoopIndex_i, 3] := aState_B_L6[6, 3] * lambda_Costate_L6[nLoopIndex_i + 1, 6] + aR_Diag_L6[3] * u_Pred_L6[nLoopIndex_i, 3];
    grad_U_L6[nLoopIndex_i, 4] := aState_B_L6[6, 4] * lambda_Costate_L6[nLoopIndex_i + 1, 6] + aR_Diag_L6[4] * u_Pred_L6[nLoopIndex_i, 4];
    u_Pred_L6[nLoopIndex_i, 1] := u_Pred_L6[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L6[nLoopIndex_i, 1];
    u_Pred_L6[nLoopIndex_i, 2] := u_Pred_L6[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L6[nLoopIndex_i, 2];
    u_Pred_L6[nLoopIndex_i, 3] := u_Pred_L6[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L6[nLoopIndex_i, 3];
    u_Pred_L6[nLoopIndex_i, 4] := u_Pred_L6[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L6[nLoopIndex_i, 4];
    IF u_Pred_L6[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L6[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L6[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L6[nLoopIndex_i, 1] := -100.0; END_IF;
    IF u_Pred_L6[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L6[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L6[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L6[nLoopIndex_i, 2] := -2.5; END_IF;
    IF u_Pred_L6[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L6[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L6[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L6[nLoopIndex_i, 3] := -250.0; END_IF;
    IF u_Pred_L6[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L6[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L6[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L6[nLoopIndex_i, 4] := -50.0; END_IF;
END_FOR;
(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)
IF bEnableRecedingMPC AND bAutoMode THEN
    rLooperServoCurrent_L6 := u_Pred_L6[0, 1];
    rSpeedTrim_F6 := u_Pred_L6[0, 2];
    rRollGapTrim_F6 := u_Pred_L6[0, 3];
    rWRB_ServoCurrent_F6 := u_Pred_L6[0, 4];
ELSE
    rLooperServoCurrent_L6 := 0.0;
    rSpeedTrim_F6 := 0.0;
    rRollGapTrim_F6 := 0.0;
    rWRB_ServoCurrent_F6 := 0.0;
END_IF;
u_Input_Prev_L6[1] := rLooperServoCurrent_L6;
u_Input_Prev_L6[2] := rSpeedTrim_F6;
u_Input_Prev_L6[3] := rRollGapTrim_F6;
u_Input_Prev_L6[4] := rWRB_ServoCurrent_F6;


(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                               *)
(* Incorporates 12 Unrolled Continuous Rolling Execution Sub-Phases under PML_EXECUTE                   *)
(* Architectural Standard: OMAC PackML / ISA-TR88.00.02 Industrial State Model                          *)
(* ==================================================================================================== *)

nStateTimer_Ticks := nStateTimer_Ticks + 1;
nPhaseTimer_Ticks := nPhaseTimer_Ticks + 1;
ePackMLState_Out := nPackML_State;
eRollingPhase_Out := nRollingPhase;

CASE nPackML_State OF
    0: (* PML_STOPPED: Mill Stationary, All Loopers Lowered to Mechanical Stops (-5 deg) *)
        rSpeedTrim_F1 := 0.0; rSpeedTrim_F2 := 0.0; rSpeedTrim_F3 := 0.0; rSpeedTrim_F4 := 0.0; rSpeedTrim_F5 := 0.0; rSpeedTrim_F6 := 0.0; rSpeedTrim_F7 := 0.0;
        rRollGapTrim_F1 := 0.0; rRollGapTrim_F2 := 0.0; rRollGapTrim_F3 := 0.0; rRollGapTrim_F4 := 0.0; rRollGapTrim_F5 := 0.0; rRollGapTrim_F6 := 0.0; rRollGapTrim_F7 := 0.0;
        rWRB_ServoCurrent_F1 := 0.0; rWRB_ServoCurrent_F2 := 0.0; rWRB_ServoCurrent_F3 := 0.0; rWRB_ServoCurrent_F4 := 0.0; rWRB_ServoCurrent_F5 := 0.0; rWRB_ServoCurrent_F6 := 0.0; rWRB_ServoCurrent_F7 := 0.0;
        rLooperServoCurrent_L1 := -15.0; rLooperServoCurrent_L2 := -15.0; rLooperServoCurrent_L3 := -15.0; rLooperServoCurrent_L4 := -15.0; rLooperServoCurrent_L5 := -15.0; rLooperServoCurrent_L6 := -15.0;
        IF bReset AND NOT bEmergencyStop THEN
            nPackML_State := 12; (* Transition to RESETTING *)
            nStateTimer_Ticks := 0;
        END_IF;
    1: (* PML_STARTING: Pressurizing 280-bar Servo Ring Main & Checking Lubrication Headers *)
        IF rHydraulicSupply_Press > 240.0 AND rWorkRollCooling_SupplyPress > 8.0 THEN
            nPackML_State := 2; (* Transition to IDLE *)
            nStateTimer_Ticks := 0;
        ELSIF nStateTimer_Ticks > 2500 THEN
            nPackML_State := 15; (* Aborting on Hydraulic Timeout *)
            nStateTimer_Ticks := 0;
        END_IF;
    2: (* PML_IDLE: Stands at Base Threading Speed, Waiting for Incoming Transfer Bar *)
        IF bStartMillThreadSeq AND bAutoMode AND bRoughingMillInterlock THEN
            nPackML_State := 9; (* Transition to EXECUTE *)
            nRollingPhase := 0; (* Start at Stand Zeroing *)
            nStateTimer_Ticks := 0;
            nPhaseTimer_Ticks := 0;
        ELSIF bStopMillSeq THEN
            nPackML_State := 13; (* Transition to STOPPING *)
            nStateTimer_Ticks := 0;
        END_IF;
    3: (* PML_SUSPENDING: Decelerating Tandem Mill to Creep Speed Due to Downstream Bottleneck *)
        IF nStateTimer_Ticks > 500 THEN
            nPackML_State := 4; (* Transition to SUSPENDED *)
            nStateTimer_Ticks := 0;
        END_IF;
    4: (* PML_SUSPENDED: Mill Running in Idle Creep Mode *)
        IF NOT bDescalerHeaderActive AND bAutoMode THEN
            nPackML_State := 5; (* Transition to UNSUSPENDING *)
            nStateTimer_Ticks := 0;
        END_IF;
    5: (* PML_UNSUSPENDING: Accelerating Stands Back to Rolling Base Speed *)
        IF nStateTimer_Ticks > 500 THEN
            nPackML_State := 9; (* Return to EXECUTE *)
            nStateTimer_Ticks := 0;
        END_IF;
    6: (* PML_HOLDING: Holding Mill Roll Gaps & Speed Profile on Operator Pause *)
        IF nStateTimer_Ticks > 250 THEN
            nPackML_State := 7; (* Transition to HELD *)
            nStateTimer_Ticks := 0;
        END_IF;
    7: (* PML_HELD: Static Hold State *)
        IF bReset THEN
            nPackML_State := 8; (* Transition to UNHOLDING *)
            nStateTimer_Ticks := 0;
        END_IF;
    8: (* PML_UNHOLDING: Restoring Dynamic Closed-Loop Regulation *)
        IF nStateTimer_Ticks > 250 THEN
            nPackML_State := 9; (* Return to EXECUTE *)
            nStateTimer_Ticks := 0;
        END_IF;
    9: (* PML_EXECUTE: Active Hot Strip Tandem Rolling Master Phase *)
        CASE nRollingPhase OF
            0: (* PHASE 0: Stand Zero Kiss-Pass Calibration & Housing Pre-Stressing *)
                IF bCalibrateRollGaps THEN
                    rRollGapTrim_F1 := 0.0; rRollGapTrim_F2 := 0.0; rRollGapTrim_F3 := 0.0; rRollGapTrim_F4 := 0.0; rRollGapTrim_F5 := 0.0; rRollGapTrim_F6 := 0.0; rRollGapTrim_F7 := 0.0;
                    nRollingPhase := 1; nPhaseTimer_Ticks := 0;
                ELSIF nPhaseTimer_Ticks > 100 THEN
                    nRollingPhase := 1; nPhaseTimer_Ticks := 0;
                END_IF;
            1: (* PHASE 1: Inter-Stand Loopers Lowered to Mechanical Home Datum (-5 deg) *)
                rLooperServoCurrent_L1 := -10.0; rLooperServoCurrent_L2 := -10.0; rLooperServoCurrent_L3 := -10.0; rLooperServoCurrent_L4 := -10.0; rLooperServoCurrent_L5 := -10.0; rLooperServoCurrent_L6 := -10.0;
                IF rTMR_LooperAngle_L1_Mid < 0.5 AND rTMR_LooperAngle_L2_Mid < 0.5 THEN
                    nRollingPhase := 2; nPhaseTimer_Ticks := 0;
                END_IF;
            2: (* PHASE 2: Transfer Bar Head Bite Impact Sync across Stands F1-F7 *)
                bStripPresent_F1 := rTMR_RollForce_F1_Mid > 2500.0;
                bStripPresent_F2 := rTMR_RollForce_F2_Mid > 2500.0;
                bStripPresent_F3 := rTMR_RollForce_F3_Mid > 2500.0;
                bStripPresent_F4 := rTMR_RollForce_F4_Mid > 2500.0;
                bStripPresent_F5 := rTMR_RollForce_F5_Mid > 2500.0;
                bStripPresent_F6 := rTMR_RollForce_F6_Mid > 2500.0;
                bStripPresent_F7 := rTMR_RollForce_F7_Mid > 2500.0;
                IF bStripPresent_F1 AND bStripPresent_F2 THEN
                    nRollingPhase := 3; nPhaseTimer_Ticks := 0;
                END_IF;
            3: (* PHASE 3: Looper Soft-Touch Pre-Elevation (< 15 ms Dynamic Lift) *)
                rLooperServoCurrent_L1 := 25.0; (* Soft raise pulse *)
                IF rTMR_LooperAngle_L1_Mid > (rLooperAngle_SP_L1 * 0.4) THEN
                    nRollingPhase := 4; nPhaseTimer_Ticks := 0;
                END_IF;
            4: (* PHASE 4: Inter-Stand Specific Tension Closed-Loop Handshake *)
                IF rObsSpecificTension_L1 > 8.0 AND rObsSpecificTension_L1 < 35.0 THEN
                    nRollingPhase := 5; nPhaseTimer_Ticks := 0;
                ELSIF nPhaseTimer_Ticks > 250 THEN
                    nRollingPhase := 5; nPhaseTimer_Ticks := 0;
                END_IF;
            5: (* PHASE 5: Steady-State Tandem High-Speed Rolling up to 25 m/s *)
                IF bEnableRecedingMPC THEN
                    (* MPC handles speed trims and looper current *)
                END_IF;
                IF bStripTailExit_F1 THEN
                    nRollingPhase := 8; nPhaseTimer_Ticks := 0; (* Tail drop preparation *)
                ELSIF bAbortCobbleSeq THEN
                    nRollingPhase := 11; nPhaseTimer_Ticks := 0; (* Cobble trip *)
                END_IF;
            6: (* PHASE 6: Dynamic Automatic Gauge Control (AGC) Mass-Flow Compensation *)
                nRollingPhase := 5; (* Continuous sub-phase in steady rolling *)
            7: (* PHASE 7: Dynamic Work Roll Bending (WRB) & CVC Intermediate Shifting *)
                nRollingPhase := 5; (* Continuous sub-phase in steady rolling *)
            8: (* PHASE 8: Strip Tail Exit Tracking & Looper Fast Drop Anticipation *)
                IF rTMR_RollForce_F1_Mid < 1500.0 THEN bStripTailExit_F1 := TRUE; END_IF;
                IF bStripTailExit_F1 THEN
                    nRollingPhase := 9; nPhaseTimer_Ticks := 0;
                END_IF;
            9: (* PHASE 9: Ultra-Fast Looper Drop (< 50 ms Descent to Avoid Tail Slap) *)
                rLooperServoCurrent_L1 := -60.0; (* Full downward force *)
                IF rTMR_RollForce_F2_Mid < 1500.0 THEN
                    bStripTailExit_F2 := TRUE;
                    rLooperServoCurrent_L2 := -60.0;
                END_IF;
                IF rTMR_RollForce_F7_Mid < 1500.0 THEN
                    bStripTailExit_F7 := TRUE;
                    nRollingPhase := 10; nPhaseTimer_Ticks := 0;
                END_IF;
            10: (* PHASE 10: Work Roll Cooling Water Flush & Runout Table Transfer *)
                IF nPhaseTimer_Ticks > 200 THEN
                    nPackML_State := 10; (* Transition to COMPLETING *)
                    nStateTimer_Ticks := 0;
                END_IF;
            11: (* PHASE 11: Emergency Strip Cobble Abort & Fast Flying Crop Shear Trip *)
                bCropShearFire_CMD := TRUE;
                bRollGapFastOpen_AllStands := TRUE;
                bFinishingMill_STO_Trip := TRUE;
                nPackML_State := 15; (* Transition to ABORTING *)
                nStateTimer_Ticks := 0;
            ELSE
                nRollingPhase := 0;
        END_CASE;
    10: (* PML_COMPLETING: Strip Tail Cleared F7, Downcoiler Completed Mandrel Coiling *)
        IF nStateTimer_Ticks > 150 THEN
            nPackML_State := 11; (* Transition to COMPLETE *)
            nStateTimer_Ticks := 0;
        END_IF;
    11: (* PML_COMPLETE: Coil Production Cycle Finished, Telemetry Logged *)
        IF bReset THEN
            nPackML_State := 12; (* Transition to RESETTING *)
            nStateTimer_Ticks := 0;
        END_IF;
    12: (* PML_RESETTING: Zeroing Offsets, Resetting Integrators & Fault Latches *)
        bCropShearFire_CMD := FALSE;
        bRollGapFastOpen_AllStands := FALSE;
        bFinishingMill_STO_Trip := FALSE;
        bStripTailExit_F1 := FALSE; bStripTailExit_F2 := FALSE; bStripTailExit_F3 := FALSE;
        bStripTailExit_F4 := FALSE; bStripTailExit_F5 := FALSE; bStripTailExit_F6 := FALSE; bStripTailExit_F7 := FALSE;
        IF nStateTimer_Ticks > 200 THEN
            nPackML_State := 2; (* Return to IDLE *)
            nStateTimer_Ticks := 0;
        END_IF;
    13: (* PML_STOPPING: Controlled Tandem Deceleration to Stop *)
        IF nStateTimer_Ticks > 500 THEN
            nPackML_State := 0; (* Transition to STOPPED *)
            nStateTimer_Ticks := 0;
        END_IF;
    14: (* PML_CLEARING: Operator Clearing Inter-Stand Scrap *)
        IF bReset THEN
            nPackML_State := 0; (* Return to STOPPED *)
            nStateTimer_Ticks := 0;
        END_IF;
    15: (* PML_ABORTING: High-Speed Mill Emergency Shutdown Execution *)
        bFinishingMill_STO_Trip := TRUE;
        bRollGapFastOpen_AllStands := TRUE;
        bLooperEmergencyDump_L1 := TRUE; bLooperEmergencyDump_L2 := TRUE; bLooperEmergencyDump_L3 := TRUE;
        bLooperEmergencyDump_L4 := TRUE; bLooperEmergencyDump_L5 := TRUE; bLooperEmergencyDump_L6 := TRUE;
        IF nStateTimer_Ticks > 100 THEN
            nPackML_State := 16; (* Transition to ABORTED *)
            nStateTimer_Ticks := 0;
        END_IF;
    16: (* PML_ABORTED: Mill Fully Halted in Safe De-Energized State *)
        IF bReset AND NOT bEmergencyStop THEN
            nPackML_State := 14; (* Transition to CLEARING *)
            nStateTimer_Ticks := 0;
        END_IF;
    ELSE
        nPackML_State := 0; (* Fail-safe fallback to STOPPED *)
END_CASE;


(* ==================================================================================================== *)
(* PHASE 6: ANSI/ISA-18.2 PROCESS ALARMS, ISO 13849-1 SAFETY FUNCTIONS, 32-BIT TELEMETRY & SPC        *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.1 ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM LOGIC (HH, H, L, LL) FOR INTER-STAND LOOPERS & STANDS     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Looper L1 Specific Tension Supervision [MPa] *)
IF rEst_Tension_L1 > 45.0 THEN
    bAlarm_Tension_HH_L1 := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)
    bAlarmLatched_Tension_L1 := TRUE;
ELSIF rEst_Tension_L1 > 38.0 THEN
    bAlarm_Tension_H_L1 := TRUE; (* Specific Tension High Advisory Warning [MPa] *)
ELSIF (rEst_Tension_L1 < 5.0) AND bStripPresent_L1 THEN
    bAlarm_Tension_LL_L1 := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)
    bAlarmLatched_Tension_L1 := TRUE;
ELSIF (rEst_Tension_L1 < 10.0) AND bStripPresent_L1 THEN
    bAlarm_Tension_L_L1 := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)
ELSE
    bAlarm_Tension_HH_L1 := FALSE;
    bAlarm_Tension_H_L1 := FALSE;
    bAlarm_Tension_L_L1 := FALSE;
    bAlarm_Tension_LL_L1 := FALSE;
END_IF;

(* Looper L2 Specific Tension Supervision [MPa] *)
IF rEst_Tension_L2 > 45.0 THEN
    bAlarm_Tension_HH_L2 := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)
    bAlarmLatched_Tension_L2 := TRUE;
ELSIF rEst_Tension_L2 > 38.0 THEN
    bAlarm_Tension_H_L2 := TRUE; (* Specific Tension High Advisory Warning [MPa] *)
ELSIF (rEst_Tension_L2 < 5.0) AND bStripPresent_L2 THEN
    bAlarm_Tension_LL_L2 := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)
    bAlarmLatched_Tension_L2 := TRUE;
ELSIF (rEst_Tension_L2 < 10.0) AND bStripPresent_L2 THEN
    bAlarm_Tension_L_L2 := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)
ELSE
    bAlarm_Tension_HH_L2 := FALSE;
    bAlarm_Tension_H_L2 := FALSE;
    bAlarm_Tension_L_L2 := FALSE;
    bAlarm_Tension_LL_L2 := FALSE;
END_IF;

(* Looper L3 Specific Tension Supervision [MPa] *)
IF rEst_Tension_L3 > 45.0 THEN
    bAlarm_Tension_HH_L3 := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)
    bAlarmLatched_Tension_L3 := TRUE;
ELSIF rEst_Tension_L3 > 38.0 THEN
    bAlarm_Tension_H_L3 := TRUE; (* Specific Tension High Advisory Warning [MPa] *)
ELSIF (rEst_Tension_L3 < 5.0) AND bStripPresent_L3 THEN
    bAlarm_Tension_LL_L3 := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)
    bAlarmLatched_Tension_L3 := TRUE;
ELSIF (rEst_Tension_L3 < 10.0) AND bStripPresent_L3 THEN
    bAlarm_Tension_L_L3 := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)
ELSE
    bAlarm_Tension_HH_L3 := FALSE;
    bAlarm_Tension_H_L3 := FALSE;
    bAlarm_Tension_L_L3 := FALSE;
    bAlarm_Tension_LL_L3 := FALSE;
END_IF;

(* Looper L4 Specific Tension Supervision [MPa] *)
IF rEst_Tension_L4 > 45.0 THEN
    bAlarm_Tension_HH_L4 := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)
    bAlarmLatched_Tension_L4 := TRUE;
ELSIF rEst_Tension_L4 > 38.0 THEN
    bAlarm_Tension_H_L4 := TRUE; (* Specific Tension High Advisory Warning [MPa] *)
ELSIF (rEst_Tension_L4 < 5.0) AND bStripPresent_L4 THEN
    bAlarm_Tension_LL_L4 := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)
    bAlarmLatched_Tension_L4 := TRUE;
ELSIF (rEst_Tension_L4 < 10.0) AND bStripPresent_L4 THEN
    bAlarm_Tension_L_L4 := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)
ELSE
    bAlarm_Tension_HH_L4 := FALSE;
    bAlarm_Tension_H_L4 := FALSE;
    bAlarm_Tension_L_L4 := FALSE;
    bAlarm_Tension_LL_L4 := FALSE;
END_IF;

(* Looper L5 Specific Tension Supervision [MPa] *)
IF rEst_Tension_L5 > 45.0 THEN
    bAlarm_Tension_HH_L5 := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)
    bAlarmLatched_Tension_L5 := TRUE;
ELSIF rEst_Tension_L5 > 38.0 THEN
    bAlarm_Tension_H_L5 := TRUE; (* Specific Tension High Advisory Warning [MPa] *)
ELSIF (rEst_Tension_L5 < 5.0) AND bStripPresent_L5 THEN
    bAlarm_Tension_LL_L5 := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)
    bAlarmLatched_Tension_L5 := TRUE;
ELSIF (rEst_Tension_L5 < 10.0) AND bStripPresent_L5 THEN
    bAlarm_Tension_L_L5 := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)
ELSE
    bAlarm_Tension_HH_L5 := FALSE;
    bAlarm_Tension_H_L5 := FALSE;
    bAlarm_Tension_L_L5 := FALSE;
    bAlarm_Tension_LL_L5 := FALSE;
END_IF;

(* Looper L6 Specific Tension Supervision [MPa] *)
IF rEst_Tension_L6 > 45.0 THEN
    bAlarm_Tension_HH_L6 := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)
    bAlarmLatched_Tension_L6 := TRUE;
ELSIF rEst_Tension_L6 > 38.0 THEN
    bAlarm_Tension_H_L6 := TRUE; (* Specific Tension High Advisory Warning [MPa] *)
ELSIF (rEst_Tension_L6 < 5.0) AND bStripPresent_L6 THEN
    bAlarm_Tension_LL_L6 := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)
    bAlarmLatched_Tension_L6 := TRUE;
ELSIF (rEst_Tension_L6 < 10.0) AND bStripPresent_L6 THEN
    bAlarm_Tension_L_L6 := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)
ELSE
    bAlarm_Tension_HH_L6 := FALSE;
    bAlarm_Tension_H_L6 := FALSE;
    bAlarm_Tension_L_L6 := FALSE;
    bAlarm_Tension_LL_L6 := FALSE;
END_IF;

(* Finishing Stand F1 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F1_MN > 35.0 THEN
    bAlarm_RollForce_HH_F1 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F1 := TRUE;
ELSIF rVoted_RollForce_F1_MN > 30.0 THEN
    bAlarm_RollForce_H_F1 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F1 := FALSE;
    bAlarm_RollForce_H_F1 := FALSE;
END_IF;
IF rMainDriveTorque_F1_kNm > (1.25 * rRatedTorque_F1_kNm) THEN
    bAlarm_MotorTorque_HH_F1 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F1_kNm > (1.10 * rRatedTorque_F1_kNm) THEN
    bAlarm_MotorTorque_H_F1 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F1 := FALSE;
    bAlarm_MotorTorque_H_F1 := FALSE;
END_IF;

(* Finishing Stand F2 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F2_MN > 35.0 THEN
    bAlarm_RollForce_HH_F2 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F2 := TRUE;
ELSIF rVoted_RollForce_F2_MN > 30.0 THEN
    bAlarm_RollForce_H_F2 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F2 := FALSE;
    bAlarm_RollForce_H_F2 := FALSE;
END_IF;
IF rMainDriveTorque_F2_kNm > (1.25 * rRatedTorque_F2_kNm) THEN
    bAlarm_MotorTorque_HH_F2 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F2_kNm > (1.10 * rRatedTorque_F2_kNm) THEN
    bAlarm_MotorTorque_H_F2 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F2 := FALSE;
    bAlarm_MotorTorque_H_F2 := FALSE;
END_IF;

(* Finishing Stand F3 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F3_MN > 35.0 THEN
    bAlarm_RollForce_HH_F3 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F3 := TRUE;
ELSIF rVoted_RollForce_F3_MN > 30.0 THEN
    bAlarm_RollForce_H_F3 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F3 := FALSE;
    bAlarm_RollForce_H_F3 := FALSE;
END_IF;
IF rMainDriveTorque_F3_kNm > (1.25 * rRatedTorque_F3_kNm) THEN
    bAlarm_MotorTorque_HH_F3 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F3_kNm > (1.10 * rRatedTorque_F3_kNm) THEN
    bAlarm_MotorTorque_H_F3 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F3 := FALSE;
    bAlarm_MotorTorque_H_F3 := FALSE;
END_IF;

(* Finishing Stand F4 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F4_MN > 35.0 THEN
    bAlarm_RollForce_HH_F4 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F4 := TRUE;
ELSIF rVoted_RollForce_F4_MN > 30.0 THEN
    bAlarm_RollForce_H_F4 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F4 := FALSE;
    bAlarm_RollForce_H_F4 := FALSE;
END_IF;
IF rMainDriveTorque_F4_kNm > (1.25 * rRatedTorque_F4_kNm) THEN
    bAlarm_MotorTorque_HH_F4 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F4_kNm > (1.10 * rRatedTorque_F4_kNm) THEN
    bAlarm_MotorTorque_H_F4 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F4 := FALSE;
    bAlarm_MotorTorque_H_F4 := FALSE;
END_IF;

(* Finishing Stand F5 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F5_MN > 35.0 THEN
    bAlarm_RollForce_HH_F5 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F5 := TRUE;
ELSIF rVoted_RollForce_F5_MN > 30.0 THEN
    bAlarm_RollForce_H_F5 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F5 := FALSE;
    bAlarm_RollForce_H_F5 := FALSE;
END_IF;
IF rMainDriveTorque_F5_kNm > (1.25 * rRatedTorque_F5_kNm) THEN
    bAlarm_MotorTorque_HH_F5 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F5_kNm > (1.10 * rRatedTorque_F5_kNm) THEN
    bAlarm_MotorTorque_H_F5 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F5 := FALSE;
    bAlarm_MotorTorque_H_F5 := FALSE;
END_IF;

(* Finishing Stand F6 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F6_MN > 35.0 THEN
    bAlarm_RollForce_HH_F6 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F6 := TRUE;
ELSIF rVoted_RollForce_F6_MN > 30.0 THEN
    bAlarm_RollForce_H_F6 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F6 := FALSE;
    bAlarm_RollForce_H_F6 := FALSE;
END_IF;
IF rMainDriveTorque_F6_kNm > (1.25 * rRatedTorque_F6_kNm) THEN
    bAlarm_MotorTorque_HH_F6 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F6_kNm > (1.10 * rRatedTorque_F6_kNm) THEN
    bAlarm_MotorTorque_H_F6 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F6 := FALSE;
    bAlarm_MotorTorque_H_F6 := FALSE;
END_IF;

(* Finishing Stand F7 Roll Separating Force & Motor Torque Supervision *)
IF rVoted_RollForce_F7_MN > 35.0 THEN
    bAlarm_RollForce_HH_F7 := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)
    bAlarmLatched_Stand_F7 := TRUE;
ELSIF rVoted_RollForce_F7_MN > 30.0 THEN
    bAlarm_RollForce_H_F7 := TRUE; (* Roll Force High Advisory Warning [MN] *)
ELSE
    bAlarm_RollForce_HH_F7 := FALSE;
    bAlarm_RollForce_H_F7 := FALSE;
END_IF;
IF rMainDriveTorque_F7_kNm > (1.25 * rRatedTorque_F7_kNm) THEN
    bAlarm_MotorTorque_HH_F7 := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)
ELSIF rMainDriveTorque_F7_kNm > (1.10 * rRatedTorque_F7_kNm) THEN
    bAlarm_MotorTorque_H_F7 := TRUE; (* Main Motor Torque High Warning [kNm] *)
ELSE
    bAlarm_MotorTorque_HH_F7 := FALSE;
    bAlarm_MotorTorque_H_F7 := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.2 ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED SYSTEMS (SIS)                           *)
(* ---------------------------------------------------------------------------------------------------- *)
bSafetyCircuit_Healthy := bSafetyGate_MillEnclosure_ChA AND bSafetyGate_MillEnclosure_ChB AND NOT bEmergencyStop;
IF NOT bSafetyCircuit_Healthy THEN
    bSafetyLatched_Trip := TRUE;
    bFastDump_LooperHydraulics := TRUE; (* De-energize servo pilot block to lower all loopers *)
    bMainDrive_SafeTorqueOff := TRUE; (* Fire Safe Torque Off to all finishing stand VFDs *)
ELSE
    bFastDump_LooperHydraulics := FALSE;
    bMainDrive_SafeTorqueOff := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.3 32-BIT INDUSTRIAL TELEMETRY BITFIELD ENCODING (dwStatusWord1..4 & dwAlarmWord1..8)               *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := INT_TO_DWORD(nPackML_State) OR SHL(INT_TO_DWORD(nSubState_CoilPhase), 8);
IF bMillRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;
IF bStripThreaded THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;
IF bLooperRegulationActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF;
IF bSafetyCircuit_Healthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF;

dwStatusWord2 := 16#00000000;
IF bStripPresent_L1 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bLooperRaised_L1 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF bStripPresent_L2 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bLooperRaised_L2 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;
IF bStripPresent_L3 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bLooperRaised_L3 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF bStripPresent_L4 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bLooperRaised_L4 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;
IF bStripPresent_L5 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bLooperRaised_L5 THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;
IF bStripPresent_L6 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bLooperRaised_L6 THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF;

dwStatusWord3 := 16#00000000;
IF bStandThreaded_F1 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bStandThreaded_F2 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bStandThreaded_F3 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bStandThreaded_F4 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bStandThreaded_F5 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF bStandThreaded_F6 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF bStandThreaded_F7 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;

dwStatusWord4 := 16#00000000;
IF bHydraulicRingMain_PressOK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bInterstandDescaling_Active THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bSideGuidePosition_Locked THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bWorkRollBending_PressOK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;

dwAlarmWord1 := 16#00000000;
dwAlarmWord2 := 16#00000000;
dwAlarmWord3 := 16#00000000;
dwAlarmWord4 := 16#00000000;
dwAlarmWord5 := 16#00000000;
dwAlarmWord6 := 16#00000000;
dwAlarmWord7 := 16#00000000;
dwAlarmWord8 := 16#00000000;
IF bAlarm_Tension_HH_L1 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_Tension_LL_L1 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_Tension_HH_L2 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_Tension_LL_L2 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_Tension_HH_L3 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_Tension_LL_L3 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_Tension_HH_L4 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_Tension_LL_L4 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bAlarm_Tension_HH_L5 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_Tension_LL_L5 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF bAlarm_Tension_HH_L6 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_Tension_LL_L6 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF bAlarm_RollForce_HH_F1 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF bAlarm_MotorTorque_HH_F1 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF bAlarm_RollForce_HH_F2 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;
IF bAlarm_MotorTorque_HH_F2 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;
IF bAlarm_RollForce_HH_F3 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;
IF bAlarm_MotorTorque_HH_F3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;
IF bAlarm_RollForce_HH_F4 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF;
IF bAlarm_MotorTorque_HH_F4 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF;
IF bAlarm_RollForce_HH_F5 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; END_IF;
IF bAlarm_MotorTorque_HH_F5 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; END_IF;
IF bAlarm_RollForce_HH_F6 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; END_IF;
IF bAlarm_MotorTorque_HH_F6 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF;
IF bAlarm_RollForce_HH_F7 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; END_IF;
IF bAlarm_MotorTorque_HH_F7 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.4 STATISTICAL PROCESS CONTROL (SPC) 50-COIL CIRCULAR QUALITY BUFFER & CAPABILITY Cpk               *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bCoilTailOutTrigger THEN
    anGaugeBuffer[nSPC_BufferIndex] := rExitGaugeDeviation_mm;
    anTensionDevBuffer[nSPC_BufferIndex] := rTensionDeviationAvg_MPa;
    
    nSPC_BufferIndex := nSPC_BufferIndex + 1;
    IF nSPC_BufferIndex > 50 THEN nSPC_BufferIndex := 1; END_IF;
    IF nSPC_TotalSamples < 50 THEN nSPC_TotalSamples := nSPC_TotalSamples + 1; END_IF;
    
    (* Compute Arithmetic Mean & Welford Variance for Exit Gauge *)
    rWelford_Mean := 0.0;
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[1];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[2];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[3];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[4];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[5];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[6];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[7];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[8];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[9];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[10];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[11];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[12];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[13];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[14];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[15];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[16];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[17];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[18];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[19];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[20];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[21];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[22];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[23];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[24];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[25];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[26];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[27];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[28];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[29];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[30];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[31];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[32];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[33];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[34];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[35];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[36];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[37];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[38];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[39];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[40];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[41];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[42];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[43];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[44];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[45];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[46];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[47];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[48];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[49];
    rWelford_Mean := rWelford_Mean + anGaugeBuffer[50];
    rWelford_Mean := rWelford_Mean / 50.0;
    
    rWelford_M2 := 0.0;
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[1] - rWelford_Mean) * (anGaugeBuffer[1] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[2] - rWelford_Mean) * (anGaugeBuffer[2] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[3] - rWelford_Mean) * (anGaugeBuffer[3] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[4] - rWelford_Mean) * (anGaugeBuffer[4] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[5] - rWelford_Mean) * (anGaugeBuffer[5] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[6] - rWelford_Mean) * (anGaugeBuffer[6] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[7] - rWelford_Mean) * (anGaugeBuffer[7] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[8] - rWelford_Mean) * (anGaugeBuffer[8] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[9] - rWelford_Mean) * (anGaugeBuffer[9] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[10] - rWelford_Mean) * (anGaugeBuffer[10] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[11] - rWelford_Mean) * (anGaugeBuffer[11] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[12] - rWelford_Mean) * (anGaugeBuffer[12] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[13] - rWelford_Mean) * (anGaugeBuffer[13] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[14] - rWelford_Mean) * (anGaugeBuffer[14] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[15] - rWelford_Mean) * (anGaugeBuffer[15] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[16] - rWelford_Mean) * (anGaugeBuffer[16] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[17] - rWelford_Mean) * (anGaugeBuffer[17] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[18] - rWelford_Mean) * (anGaugeBuffer[18] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[19] - rWelford_Mean) * (anGaugeBuffer[19] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[20] - rWelford_Mean) * (anGaugeBuffer[20] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[21] - rWelford_Mean) * (anGaugeBuffer[21] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[22] - rWelford_Mean) * (anGaugeBuffer[22] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[23] - rWelford_Mean) * (anGaugeBuffer[23] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[24] - rWelford_Mean) * (anGaugeBuffer[24] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[25] - rWelford_Mean) * (anGaugeBuffer[25] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[26] - rWelford_Mean) * (anGaugeBuffer[26] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[27] - rWelford_Mean) * (anGaugeBuffer[27] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[28] - rWelford_Mean) * (anGaugeBuffer[28] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[29] - rWelford_Mean) * (anGaugeBuffer[29] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[30] - rWelford_Mean) * (anGaugeBuffer[30] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[31] - rWelford_Mean) * (anGaugeBuffer[31] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[32] - rWelford_Mean) * (anGaugeBuffer[32] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[33] - rWelford_Mean) * (anGaugeBuffer[33] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[34] - rWelford_Mean) * (anGaugeBuffer[34] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[35] - rWelford_Mean) * (anGaugeBuffer[35] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[36] - rWelford_Mean) * (anGaugeBuffer[36] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[37] - rWelford_Mean) * (anGaugeBuffer[37] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[38] - rWelford_Mean) * (anGaugeBuffer[38] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[39] - rWelford_Mean) * (anGaugeBuffer[39] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[40] - rWelford_Mean) * (anGaugeBuffer[40] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[41] - rWelford_Mean) * (anGaugeBuffer[41] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[42] - rWelford_Mean) * (anGaugeBuffer[42] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[43] - rWelford_Mean) * (anGaugeBuffer[43] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[44] - rWelford_Mean) * (anGaugeBuffer[44] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[45] - rWelford_Mean) * (anGaugeBuffer[45] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[46] - rWelford_Mean) * (anGaugeBuffer[46] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[47] - rWelford_Mean) * (anGaugeBuffer[47] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[48] - rWelford_Mean) * (anGaugeBuffer[48] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[49] - rWelford_Mean) * (anGaugeBuffer[49] - rWelford_Mean));
    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[50] - rWelford_Mean) * (anGaugeBuffer[50] - rWelford_Mean));
    
    IF rWelford_M2 > 0.000001 THEN
        rStdDev_Gauge := SQRT(rWelford_M2 / 49.0);
        rCpk_GaugeCapability := (rGaugeUSL - ABS(rWelford_Mean)) / (3.0 * rStdDev_Gauge);
    ELSE
        rCpk_GaugeCapability := 2.0;
    END_IF;
    IF rCpk_GaugeCapability < 0.0 THEN rCpk_GaugeCapability := 0.0; END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.5 PRODUCTION COIL TOTALIZERS & FIRST SCAN INITIALIZATION RESET                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bCoilTailOutTrigger THEN
    nTotalCoilsRolled := nTotalCoilsRolled + 1;
    rTotalTonnageRolled_tonnes := rTotalTonnageRolled_tonnes + 28.5; (* 28.5 t Average Coil Weight *)
END_IF;
IF bMillRunning THEN
    rMillOperatingHours_h := rMillOperatingHours_h + (rDeltaTime_sec / 3600.0);
END_IF;

(* Clear first scan initialization latch *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK