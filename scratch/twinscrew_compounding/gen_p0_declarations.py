"""gen_p0_declarations.py: Function Block Header, VAR_INPUT, VAR_OUTPUT, and VAR declarations
for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.
"""

from common_helpers import banner, section_comment


def build_declarations() -> str:
    lines = []
    lines.append("FUNCTION_BLOCK FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer\n")
    lines.append(banner(
        "LUMINA CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE — V7 MAX-PERSONA REFERENCE ARCHITECTURE",
        "Domain: Plastics & Polymer Processing — High-Torque Co-Rotating Twin-Screw Compounding & Underwater Pelletizer\n"
        "   Asset : 12-Barrel Co-Rotating Twin-Screw Extruder (1,200 rpm PM Drive, 15.5 Nm/cm3 Specific Torque),\n"
        "           6 Gravimetric Loss-in-Weight Multi-Component Feeders with Dynamic Screw Decoupling,\n"
        "           12 Electric Heater / Closed-Loop Softened Water Cooling Barrel Zones with Deep-Well Melt TCs,\n"
        "           Dual Multi-Stage High-Vacuum Degassing Ports (Zones 7 & 10),\n"
        "           Positive Displacement Melt Gear Pump Pressure Cascade (Suction/Discharge Loop),\n"
        "           Continuous Dual-Piston Hydraulic Screen Changer with Bump-Less Pre-Fill Indexing,\n"
        "           Multi-Blade Rotary Underwater Die-Face Pelletizer with Tempered Water Loop & Spin Dryer.\n"
        "   Control: 8x8 State-Space Luenberger Observer + N=8 Receding Horizon MPC with Projected Gradient Descent\n"
        "           + 6-Triad 2oo3 TMR Sensor Voting + 17-State PackML FSM + ANSI/ISA-18.2 Alarms + Cat 4 PL e SIF + 50-Batch SPC"
    ))

    # =========================================================================
    # VAR_INPUT (Minimum 25 typed physical inputs with SI units in brackets)
    # =========================================================================
    lines.append("VAR_INPUT\n")
    lines.append(section_comment("1. System Timing, Supervisory Watchdog & PackML Operator Commands"))
    lines.append("    rCycleTime_s                 : REAL := 0.020;       (* Deterministic PLC scan period [s] *)\n")
    lines.append("    dwSystemHeartbeat_In         : DWORD := 0;          (* Supervisory SCADA / MES watchdog heartbeat [counts] *)\n")
    lines.append("    bCmdStart                    : BOOL := FALSE;       (* PackML start production command [bool] *)\n")
    lines.append("    bCmdStop                     : BOOL := FALSE;       (* PackML controlled ramp-down stop command [bool] *)\n")
    lines.append("    bCmdHold                     : BOOL := FALSE;       (* PackML process hold / turndown command [bool] *)\n")
    lines.append("    bCmdUnhold                   : BOOL := FALSE;       (* PackML resume from hold command [bool] *)\n")
    lines.append("    bCmdSuspend                  : BOOL := FALSE;       (* PackML downstream pellet dryer suspend command [bool] *)\n")
    lines.append("    bCmdUnsuspend                : BOOL := FALSE;       (* PackML resume from suspend command [bool] *)\n")
    lines.append("    bCmdReset                    : BOOL := FALSE;       (* PackML reset from STOPPED/COMPLETE to IDLE [bool] *)\n")
    lines.append("    bCmdClear                    : BOOL := FALSE;       (* PackML clear fault from ABORTED [bool] *)\n")
    lines.append("    bCmdAbort                    : BOOL := FALSE;       (* PackML immediate abort request [bool] *)\n")
    lines.append("    bCmdComplete                 : BOOL := FALSE;       (* PackML batch lot order complete command [bool] *)\n")
    lines.append("    bCmdAlarmAckAll              : BOOL := FALSE;       (* ISA-18.2 operator global alarm acknowledge [bool] *)\n")
    lines.append("    bCmdAlarmShelveHigh          : BOOL := FALSE;       (* ISA-18.2 temporary high-priority alarm shelve [bool] *)\n")
    lines.append("    bEnableMPC                   : BOOL := TRUE;        (* Enable N=8 Receding Horizon MPC supervisory trim [bool] *)\n")
    lines.append("    bEnableGearPumpCascade       : BOOL := TRUE;        (* Enable melt gear pump suction/discharge cascade [bool] *)\n")
    lines.append("    bEnableDynamicDecoupling     : BOOL := TRUE;        (* Enable 6-feeder dynamic screw speed decoupling [bool] *)\n")

    lines.append("\n" + section_comment("2. Recipe Production Targets & Physical Bounds"))
    lines.append("    rSP_TotalThroughput_kgh      : REAL := 4500.0;      (* Master compounding mass throughput setpoint [kg/h] *)\n")
    lines.append("    rSP_ScrewSpeedNominal_rpm    : REAL := 650.0;       (* Nominal twin-screw main drive speed setpoint [rpm] *)\n")
    lines.append("    rSP_MeltTempTarget_degC      : REAL := 245.0;       (* Die adapter target melt temperature [deg C] *)\n")
    lines.append("    rSP_MeltPumpSuctionPress_bar : REAL := 35.0;        (* Positive displacement melt pump suction pressure SP [bar] *)\n")
    lines.append("    rSP_MeltPumpDischargePress_bar: REAL := 220.0;      (* Positive displacement melt pump discharge pressure SP [bar] *)\n")
    lines.append("    rSP_DiePressureMax_bar       : REAL := 280.0;       (* Maximum allowable die plate melt pressure [bar] *)\n")
    lines.append("    rSP_SpecificTorqueMax_Nmcm3  : REAL := 15.5;        (* Maximum rated specific torque density limit [Nm/cm3] *)\n")

    lines.append("\n" + section_comment("3. 6 Gravimetric Loss-in-Weight Feeder Formulation Recipe Ratios"))
    lines.append("    rSP_FeederRatio_1_BaseResin_pct    : REAL := 55.0;   (* Feeder 1 primary polymer resin mass ratio [%] *)\n")
    lines.append("    rSP_FeederRatio_2_Masterbatch_pct  : REAL := 3.5;    (* Feeder 2 color/UV/functional masterbatch ratio [%] *)\n")
    lines.append("    rSP_FeederRatio_3_GlassFiber_pct   : REAL := 25.0;   (* Feeder 3 reinforcing glass fiber roving/chopped ratio [%] *)\n")
    lines.append("    rSP_FeederRatio_4_MineralFiller_pct: REAL := 10.0;   (* Feeder 4 mineral filler (Talc/CaCO3) mass ratio [%] *)\n")
    lines.append("    rSP_FeederRatio_5_ImpactMod_pct    : REAL := 4.5;    (* Feeder 5 impact modifier / elastomer mass ratio [%] *)\n")
    lines.append("    rSP_FeederRatio_6_LiquidAdd_pct    : REAL := 2.0;    (* Feeder 6 liquid stabilizer/peroxide injection ratio [%] *)\n")

    lines.append("\n" + section_comment("4. Devolatilization, Underwater Pelletizer & Rheology Parameters"))
    lines.append("    rSP_VacStage1_mbar           : REAL := 250.0;       (* Stage-1 coarse vacuum degassing vent setpoint [mbar] *)\n")
    lines.append("    rSP_VacStage2_mbar           : REAL := 20.0;        (* Stage-2 high-vacuum degassing dome setpoint [mbar] *)\n")
    lines.append("    rSP_PelletWaterTemp_degC     : REAL := 58.0;        (* Tempered pelletizer process water temperature setpoint [deg C] *)\n")
    lines.append("    rSP_PelletWaterFlow_m3h      : REAL := 95.0;        (* Tempered pelletizer water circulation flow setpoint [m3/h] *)\n")
    lines.append("    rSP_KnifeSpeed_rpm           : REAL := 2850.0;      (* Rotary underwater pelletizer cutter hub speed setpoint [rpm] *)\n")
    lines.append("    rSP_KnifeHydAdvance_bar      : REAL := 18.5;        (* Die-face knife hydraulic blade contact advance pressure SP [bar] *)\n")
    lines.append("    rSP_ScreenChangerMaxDiff_bar : REAL := 45.0;        (* Screen changer differential pressure indexing threshold [bar] *)\n")
    lines.append("    rRecipe_ZeroShearVisc_Pas    : REAL := 1450.0;      (* Polymer zero-shear reference viscosity at T_ref [Pa*s] *)\n")
    lines.append("    rRecipe_PowerLawIndex_n      : REAL := 0.38;        (* Polymer Cross-Carreau power-law shear index [-] *)\n")
    lines.append("    rRecipe_CrossRelaxTime_s     : REAL := 0.085;       (* Cross model relaxation time constant [s] *)\n")
    lines.append("    rRecipe_ActivationEnergy_kJ  : REAL := 48.5;        (* Arrhenius melt viscosity activation energy [kJ/mol] *)\n")

    lines.append("\n" + section_comment("5. 12 Independent Barrel Zone Thermal Setpoints [deg C]"))
    default_temps = [45.0, 165.0, 205.0, 225.0, 235.0, 240.0, 240.0, 238.0, 235.0, 235.0, 240.0, 245.0]
    for z in range(1, 13):
        lines.append(f"    rSP_ZoneTemp_{z:02d}_degC          : REAL := {default_temps[z-1]:.1f};       (* Barrel zone {z:02d} thermal setpoint [deg C] *)\n")

    lines.append("\n" + section_comment("6. 2oo3 TMR Redundant Sensor Triads (6 Triads x 3 Channels = 18 Inputs)"))
    lines.append("    (* Triad 1: Melt Pump Suction Pressure Triad [bar] *)\n")
    lines.append("    rAI_SuctionPress_ChA_bar     : REAL := 0.0;         (* TMR1 Melt pump suction pressure transmitter Ch-A [bar] *)\n")
    lines.append("    rAI_SuctionPress_ChB_bar     : REAL := 0.0;         (* TMR1 Melt pump suction pressure transmitter Ch-B [bar] *)\n")
    lines.append("    rAI_SuctionPress_ChC_bar     : REAL := 0.0;         (* TMR1 Melt pump suction pressure transmitter Ch-C [bar] *)\n")
    lines.append("    (* Triad 2: Melt Pump Discharge / Die Plate Pressure Triad [bar] *)\n")
    lines.append("    rAI_DiePress_ChA_bar         : REAL := 0.0;         (* TMR2 Die melt pressure transmitter Ch-A [bar] *)\n")
    lines.append("    rAI_DiePress_ChB_bar         : REAL := 0.0;         (* TMR2 Die melt pressure transmitter Ch-B [bar] *)\n")
    lines.append("    rAI_DiePress_ChC_bar         : REAL := 0.0;         (* TMR2 Die melt pressure transmitter Ch-C [bar] *)\n")
    lines.append("    (* Triad 3: Twin-Screw Main Drive Specific Torque Triad [Nm/cm3] *)\n")
    lines.append("    rAI_SpecTorque_ChA_Nmcm3     : REAL := 0.0;         (* TMR3 Main drive specific torque Ch-A [Nm/cm3] *)\n")
    lines.append("    rAI_SpecTorque_ChB_Nmcm3     : REAL := 0.0;         (* TMR3 Main drive specific torque Ch-B [Nm/cm3] *)\n")
    lines.append("    rAI_SpecTorque_ChC_Nmcm3     : REAL := 0.0;         (* TMR3 Main drive specific torque Ch-C [Nm/cm3] *)\n")
    lines.append("    (* Triad 4: Barrel Zone 11 / Adapter Melt Temperature Triad [deg C] *)\n")
    lines.append("    rAI_MeltTemp_ChA_degC        : REAL := 230.0;       (* TMR4 Die adapter melt TC probe Ch-A [deg C] *)\n")
    lines.append("    rAI_MeltTemp_ChB_degC        : REAL := 230.0;       (* TMR4 Die adapter melt TC probe Ch-B [deg C] *)\n")
    lines.append("    rAI_MeltTemp_ChC_degC        : REAL := 230.0;       (* TMR4 Die adapter melt TC probe Ch-C [deg C] *)\n")
    lines.append("    (* Triad 5: Pelletizer Tempered Water Flow Triad [m3/h] *)\n")
    lines.append("    rAI_PelletFlow_ChA_m3h       : REAL := 0.0;         (* TMR5 Pelletizer water mag-meter Ch-A [m3/h] *)\n")
    lines.append("    rAI_PelletFlow_ChB_m3h       : REAL := 0.0;         (* TMR5 Pelletizer water mag-meter Ch-B [m3/h] *)\n")
    lines.append("    rAI_PelletFlow_ChC_m3h       : REAL := 0.0;         (* TMR5 Pelletizer water mag-meter Ch-C [m3/h] *)\n")
    lines.append("    (* Triad 6: High-Vacuum Stage-2 Dome Pressure Triad [mbar] *)\n")
    lines.append("    rAI_VacStage2_ChA_mbar       : REAL := 1013.0;      (* TMR6 Stage-2 vacuum dome sensor Ch-A [mbar] *)\n")
    lines.append("    rAI_VacStage2_ChB_mbar       : REAL := 1013.0;      (* TMR6 Stage-2 vacuum dome sensor Ch-B [mbar] *)\n")
    lines.append("    rAI_VacStage2_ChC_mbar       : REAL := 1013.0;      (* TMR6 Stage-2 vacuum dome sensor Ch-C [mbar] *)\n")

    lines.append("\n" + section_comment("7. 1,200 rpm Main Drive, Gearbox & Barrel Field Sensor Inputs"))
    lines.append("    rAI_ScrewSpeed_rpm           : REAL := 0.0;         (* Extruder screw drive shaft encoder feedback [rpm] *)\n")
    lines.append("    rAI_MotorPower_kW            : REAL := 0.0;         (* Permanent magnet synchronous drive active power [kW] *)\n")
    lines.append("    rAI_MotorCurrent_A           : REAL := 0.0;         (* Stator phase RMS current feedback [A] *)\n")
    lines.append("    rAI_MotorTorque_Nm           : REAL := 0.0;         (* Motor shaft mechanical electromagnetic torque [Nm] *)\n")
    lines.append("    rAI_MotorTemp_degC           : REAL := 55.0;        (* PM motor stator winding RTD temperature [deg C] *)\n")
    lines.append("    rAI_GearboxOilTemp_degC      : REAL := 42.0;        (* Split-torque reduction gearbox sump oil temp [deg C] *)\n")
    lines.append("    rAI_GearboxOilPress_bar      : REAL := 3.8;         (* Gearbox forced-lubrication header oil pressure [bar] *)\n")
    lines.append("    rAI_GearboxThrustTemp_degC   : REAL := 48.0;        (* Tandem axial screw thrust bearing temperature [deg C] *)\n")
    lines.append("    rAI_GearboxVib_mms           : REAL := 1.4;         (* Gearbox casing triaxial RMS vibration velocity [mm/s] *)\n")
    lines.append("    rAI_CoolWaterHeader_bar      : REAL := 6.5;         (* Softened barrel cooling water supply pressure [bar] *)\n")
    lines.append("    rAI_CoolWaterSupply_degC     : REAL := 28.0;        (* Softened barrel cooling water supply temperature [deg C] *)\n")
    lines.append("    rAI_CoolWaterReturn_degC     : REAL := 38.0;        (* Softened barrel cooling water common return temp [deg C] *)\n")

    lines.append("\n" + section_comment("8. 12 Barrel Zones Field Temperature & Current Feedback"))
    for z in range(1, 13):
        lines.append(f"    rAI_ZoneTemp_{z:02d}_degC          : REAL := 220.0;       (* Barrel zone {z:02d} deep-well thermocouple [deg C] *)\n")
        lines.append(f"    rAI_ZoneHeaterCurr_{z:02d}_A      : REAL := 0.0;         (* Barrel zone {z:02d} cast-aluminum heater current [A] *)\n")

    lines.append("\n" + section_comment("9. 6 Gravimetric Loss-in-Weight Feeder Sensor Inputs"))
    feeder_tags = [
        (1, "BaseResin", "Primary base polymer resin (e.g. PA66/PBT/PP)"),
        (2, "Masterbatch", "Color / UV / processing aid masterbatch pellets"),
        (3, "GlassFiber", "Chopped strands / roving side-stuffer glass fiber"),
        (4, "MineralFiller", "Mineral filler (Talc / Calcium Carbonate powder)"),
        (5, "ImpactMod", "Impact modifier / elastomer toughening pellets"),
        (6, "LiquidAdd", "Liquid stabilizer / organic peroxide injection pump"),
    ]
    for f_idx, f_name, f_desc in feeder_tags:
        lines.append(f"    (* Feeder {f_idx}: {f_name} - {f_desc} *)\n")
        lines.append(f"    rAI_Feeder{f_idx}_{f_name}_Weight_kg   : REAL := 250.0;   (* Feeder {f_idx} load-cell net mass inventory [kg] *)\n")
        lines.append(f"    rAI_Feeder{f_idx}_{f_name}_Speed_rpm   : REAL := 0.0;     (* Feeder {f_idx} dosing screw encoder speed [rpm] *)\n")
        lines.append(f"    bDI_Feeder{f_idx}_{f_name}_RefillAct   : BOOL := FALSE;   (* Feeder {f_idx} pneumatic refill gate active [bool] *)\n")
        lines.append(f"    bDI_Feeder{f_idx}_{f_name}_Ready       : BOOL := TRUE;    (* Feeder {f_idx} servo controller healthy & ready [bool] *)\n")

    lines.append("\n" + section_comment("10. Melt Gear Pump, Continuous Screen Changer & Vacuum Sensors"))
    lines.append("    rAI_GearPumpSpeed_rpm        : REAL := 0.0;         (* Positive displacement melt pump shaft speed [rpm] *)\n")
    lines.append("    rAI_GearPumpDriveTorque_Nm   : REAL := 0.0;         (* Melt gear pump drive motor torque feedback [Nm] *)\n")
    lines.append("    rAI_GearPumpInletMeltTemp_degC:REAL := 240.0;       (* Melt pump suction melt thermocouple [deg C] *)\n")
    lines.append("    rAI_GearPumpBearingDiffPress_bar:REAL:= 14.5;       (* Melt pump journal bearing lubrication delta-P [bar] *)\n")
    lines.append("    rAI_ScreenChangerDiff_bar    : REAL := 12.0;        (* Hydraulic dual-piston screen changer delta-P [bar] *)\n")
    lines.append("    rAI_ScreenCavityA_Press_bar  : REAL := 220.0;       (* Screen changer cavity A upstream melt pressure [bar] *)\n")
    lines.append("    rAI_ScreenCavityB_Press_bar  : REAL := 220.0;       (* Screen changer cavity B upstream melt pressure [bar] *)\n")
    lines.append("    bDI_ScreenPistonA_Home       : BOOL := TRUE;        (* Screen changer hydraulic piston A home position [bool] *)\n")
    lines.append("    bDI_ScreenPistonB_Home       : BOOL := TRUE;        (* Screen changer hydraulic piston B home position [bool] *)\n")
    lines.append("    bDI_ScreenPreFill_Complete   : BOOL := TRUE;        (* Screen changer cavity pre-fill / de-gas complete [bool] *)\n")
    lines.append("    rAI_VacStage1_Press_mbar     : REAL := 1013.0;      (* Stage-1 coarse vacuum degassing vent pressure [mbar] *)\n")
    lines.append("    rAI_VacVent1_PolymerLvl_pct  : REAL := 0.0;         (* Stage-1 vent stuffer optical melt rise level [%] *)\n")
    lines.append("    rAI_VacVent2_PolymerLvl_pct  : REAL := 0.0;         (* Stage-2 vent dome optical melt foam rise level [%] *)\n")
    lines.append("    rAI_VacGas_LEL_pct           : REAL := 0.0;         (* Vacuum off-gas combustible hydrocarbon LEL [%] *)\n")
    lines.append("    rAI_VacGas_O2_pct            : REAL := 0.5;         (* Vacuum degassing dome oxygen analyzer concentration [%] *)\n")

    lines.append("\n" + section_comment("11. Underwater Pelletizer Cutting Chamber & Process Water Loop"))
    lines.append("    rAI_DiePlateTemp_degC        : REAL := 242.0;       (* Heated die plate cartridge/oil temperature [deg C] *)\n")
    lines.append("    rAI_PelletWaterSupply_bar    : REAL := 3.2;         (* Pelletizer water loop inlet manifold pressure [bar] *)\n")
    lines.append("    rAI_PelletChamber_bar        : REAL := 1.85;        (* Underwater cutting chamber internal static pressure [bar] *)\n")
    lines.append("    rAI_PelletWaterTemp_degC     : REAL := 57.5;        (* Cutting chamber tempered water slurry temperature [deg C] *)\n")
    lines.append("    rAI_KnifeSpeed_rpm           : REAL := 0.0;         (* Pelletizer cutter hub shaft encoder speed [rpm] *)\n")
    lines.append("    rAI_KnifeCurrent_A           : REAL := 0.0;         (* Pelletizer cutter servo drive motor current [A] *)\n")
    lines.append("    rAI_KnifeHydPress_bar        : REAL := 0.0;         (* Hydraulic axial knife advance cylinder pressure [bar] *)\n")
    lines.append("    rAI_CentrifugeDryerVib_mms   : REAL := 1.2;         (* Centrifugal spin dryer housing RMS vibration [mm/s] *)\n")
    lines.append("    bDI_DiverterPos_Pelletize    : BOOL := FALSE;       (* Melt diverter valve position: die & pelletizer [bool] *)\n")
    lines.append("    bDI_DiverterPos_Purge        : BOOL := TRUE;        (* Melt diverter valve position: floor purge drain [bool] *)\n")
    lines.append("    bDI_PelletHoodClosed         : BOOL := TRUE;        (* Cutting chamber hydraulic lock / clamp closed switch [bool] *)\n")

    lines.append("\n" + section_comment("12. ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Interlock Inputs"))
    lines.append("    bSI_EStop_ChA                : BOOL := TRUE;        (* Hardware Emergency Stop pushbutton contact A [bool] *)\n")
    lines.append("    bSI_EStop_ChB                : BOOL := TRUE;        (* Hardware Emergency Stop pushbutton contact B [bool] *)\n")
    lines.append("    bSI_GuardLock_ChA            : BOOL := TRUE;        (* Extruder barrel / pelletizer safety guard lock A [bool] *)\n")
    lines.append("    bSI_GuardLock_ChB            : BOOL := TRUE;        (* Extruder barrel / pelletizer safety guard lock B [bool] *)\n")
    lines.append("    bSI_RuptureDiscIntact_ChA    : BOOL := TRUE;        (* Die plate overpressure rupture disc sensor A [bool] *)\n")
    lines.append("    bSI_RuptureDiscIntact_ChB    : BOOL := TRUE;        (* Die plate overpressure rupture disc sensor B [bool] *)\n")
    lines.append("    bSI_DriveSTO_FeedbackA       : BOOL := FALSE;       (* Main drive Safe Torque Off EDM feedback A [bool] *)\n")
    lines.append("    bSI_DriveSTO_FeedbackB       : BOOL := FALSE;       (* Main drive Safe Torque Off EDM feedback B [bool] *)\n")
    lines.append("    bSI_MeltPumpSTO_FeedbackA    : BOOL := FALSE;       (* Melt pump drive Safe Torque Off EDM feedback A [bool] *)\n")
    lines.append("    bSI_MeltPumpSTO_FeedbackB    : BOOL := FALSE;       (* Melt pump drive Safe Torque Off EDM feedback B [bool] *)\n")
    lines.append("    bSI_SafetyResetPulse         : BOOL := FALSE;       (* Supervised operator safety reset pushbutton [bool] *)\n")
    lines.append("END_VAR\n\n")

    # =========================================================================
    # VAR_OUTPUT (Actuators, alarms & telemetry)
    # =========================================================================
    lines.append("VAR_OUTPUT\n")
    lines.append(section_comment("1. Main Twin-Screw Drive & 6 Gravimetric Feeder Actuator Commands"))
    lines.append("    rAO_ScrewSpeedSP_rpm         : REAL := 0.0;         (* Twin-screw main drive VFD speed command [rpm] *)\n")
    lines.append("    rAO_ScrewTorqueLimit_pct     : REAL := 100.0;       (* Main drive dynamic torque clamp limit [%] *)\n")
    lines.append("    bDO_MainDriveEnable          : BOOL := FALSE;       (* Main extruder PM drive run permissive [bool] *)\n")
    lines.append("    bDO_GearboxLubePumpRun       : BOOL := FALSE;       (* Split-torque gearbox oil lubrication pump [bool] *)\n")
    for f_idx, f_name, f_desc in feeder_tags:
        lines.append(f"    rAO_Feeder{f_idx}_{f_name}_Cmd_pct     : REAL := 0.0;     (* Feeder {f_idx} {f_name} metering screw speed [%] *)\n")
        lines.append(f"    bDO_Feeder{f_idx}_{f_name}_RefillGate  : BOOL := FALSE;   (* Feeder {f_idx} {f_name} pneumatic refill gate cmd [bool] *)\n")

    lines.append("\n" + section_comment("2. Melt Gear Pump & Continuous Screen Changer Commands"))
    lines.append("    rAO_MeltPumpSpeedSP_rpm      : REAL := 0.0;         (* Positive displacement melt gear pump speed cmd [rpm] *)\n")
    lines.append("    bDO_MeltPumpEnable           : BOOL := FALSE;       (* Melt gear pump servo drive run permissive [bool] *)\n")
    lines.append("    bDO_ScreenChanger_IndexCmd   : BOOL := FALSE;       (* Screen changer hydraulic piston shift advance [bool] *)\n")
    lines.append("    bDO_ScreenChanger_PreFillCmd : BOOL := FALSE;       (* Screen changer cavity pre-fill / vent valve cmd [bool] *)\n")

    lines.append("\n" + section_comment("3. 12-Zone Barrel Electric Heating SSR & Softened Water Solenoids"))
    for z in range(1, 13):
        lines.append(f"    rAO_ZoneHeatDuty_{z:02d}_pct      : REAL := 0.0;         (* Barrel zone {z:02d} heater SSR duty cycle [%] *)\n")
        lines.append(f"    rAO_ZoneCoolDuty_{z:02d}_pct      : REAL := 0.0;         (* Barrel zone {z:02d} cooling water solenoid duty [%] *)\n")
        lines.append(f"    bDO_ZoneCoolSolenoid_{z:02d}      : BOOL := FALSE;       (* Barrel zone {z:02d} HP cooling water solenoid pulse [bool] *)\n")

    lines.append("\n" + section_comment("4. Vacuum Devolatilization & Underwater Pelletizer Commands"))
    lines.append("    rAO_VacStage1_PumpVFD_pct    : REAL := 0.0;         (* Stage-1 liquid-ring vacuum pump VFD cmd [%] *)\n")
    lines.append("    rAO_VacStage2_RootsVFD_pct   : REAL := 0.0;         (* Stage-2 Roots booster + backing pump VFD cmd [%] *)\n")
    lines.append("    rAO_VacStage2_BleedValve_pct : REAL := 100.0;       (* Stage-2 vacuum proportional atmospheric bleed [%] *)\n")
    lines.append("    bDO_VacN2PurgeValve          : BOOL := FALSE;       (* Devolatilization dome emergency N2 inerting valve [bool] *)\n")
    lines.append("    rAO_PelletWaterPumpVFD_pct   : REAL := 0.0;         (* Tempered water circulation pump VFD cmd [%] *)\n")
    lines.append("    rAO_PelletHXCoolingValve_pct : REAL := 0.0;         (* Plate heat exchanger glycol cooling valve [%] *)\n")
    lines.append("    rAO_PelletBypassValve_pct    : REAL := 100.0;       (* Cutting chamber water bypass control valve [%] *)\n")
    lines.append("    rAO_KnifeSpeedSP_rpm         : REAL := 0.0;         (* Underwater pelletizer cutter hub speed cmd [rpm] *)\n")
    lines.append("    rAO_KnifeHydAdvance_bar      : REAL := 0.0;         (* Proportional hydraulic knife contact pressure [bar] *)\n")
    lines.append("    bDO_DiverterCmd_Pelletize    : BOOL := FALSE;       (* Melt diverter valve: route melt to die face [bool] *)\n")
    lines.append("    bDO_DiverterCmd_Purge        : BOOL := TRUE;        (* Melt diverter valve: safe purge to floor chute [bool] *)\n")

    lines.append("\n" + section_comment("5. Cyber-Physical State Estimates, Viscosity & Rheological Telemetry"))
    lines.append("    rEst_MeltPumpSuction_bar     : REAL := 0.0;         (* 2oo3 voted melt gear pump inlet suction press [bar] *)\n")
    lines.append("    rEst_DiePressure_bar         : REAL := 0.0;         (* 2oo3 + Observer fused die plate melt pressure [bar] *)\n")
    lines.append("    rEst_SpecTorque_Nmcm3        : REAL := 0.0;         (* 2oo3 fused screw shaft specific torque density [Nm/cm3] *)\n")
    lines.append("    rEst_MeltTemp_degC           : REAL := 230.0;       (* 2oo3 + Observer fused die adapter melt temp [deg C] *)\n")
    lines.append("    rEst_MeltViscosity_Pas       : REAL := 0.0;         (* Online Cross-Carreau apparent dynamic viscosity [Pa*s] *)\n")
    lines.append("    rEst_SpecificEnergy_kWhkg    : REAL := 0.0;         (* Specific Mechanical Energy (SME) consumption [kWh/kg] *)\n")
    lines.append("    rEst_TotalThroughput_kgh     : REAL := 0.0;         (* Summed gravimetric feeder active mass throughput [kg/h] *)\n")
    lines.append("    rEst_CavitationIndex         : REAL := 10.0;        (* Underwater pelletizer sigma cavitation margin index [-] *)\n")
    lines.append("    rEst_NPSH_Margin_m           : REAL := 15.0;        (* Tempered process water circulation pump NPSH margin [m] *)\n")
    lines.append("    rEst_OnlineMFI_g10min        : REAL := 12.0;        (* Inferred standard ASTM D1238 Melt Flow Index [g/10min] *)\n")
    lines.append("    rEst_PelletMass_mg           : REAL := 28.0;        (* Estimated single polymer pellet dry mass [mg] *)\n")
    lines.append("    rMPC_ObjectiveCost_J         : REAL := 0.0;         (* Real-time N=8 receding-horizon MPC quadratic cost [-] *)\n")

    lines.append("\n" + section_comment("6. PackML Status, Alarms, Safety Interlocks & 50-Batch SPC Cpk"))
    lines.append("    ePackMLState                 : INT := 2;            (* Current PackML ISA-TR88 state identifier [enum] *)\n")
    lines.append("    iStartingSubStep             : INT := 0;            (* PackML STARTING sequence progression sub-step [step] *)\n")
    lines.append("    bSafetyHealthy_PLe           : BOOL := FALSE;       (* ISO 13849-1 Cat 4 / PL e master permissive healthy [bool] *)\n")
    lines.append("    bDO_SafeTorqueOff_Release    : BOOL := FALSE;       (* Dual-channel STO safety release command [bool] *)\n")
    lines.append("    bAlarmActive_Critical        : BOOL := FALSE;       (* ISA-18.2 Priority 1 critical alarm latched [bool] *)\n")
    lines.append("    bAlarmActive_High            : BOOL := FALSE;       (* ISA-18.2 Priority 2 high alarm active [bool] *)\n")
    lines.append("    rSPC_DiePress_Mean_bar       : REAL := 0.0;         (* 50-batch rolling die melt pressure mean [bar] *)\n")
    lines.append("    rSPC_DiePress_Cpk            : REAL := 0.0;         (* 50-batch rolling die pressure capability Cpk [-] *)\n")
    lines.append("    rSPC_SME_Mean_kWhkg          : REAL := 0.0;         (* 50-batch rolling SME energy consumption mean [kWh/kg] *)\n")
    lines.append("    rSPC_SME_Cpk                 : REAL := 0.0;         (* 50-batch rolling SME process capability Cpk [-] *)\n")
    lines.append("    rSPC_Throughput_Mean_kgh     : REAL := 0.0;         (* 50-batch rolling throughput flow mean [kg/h] *)\n")
    lines.append("    rSPC_Throughput_Cpk          : REAL := 0.0;         (* 50-batch rolling throughput capability Cpk [-] *)\n")
    lines.append("    rSPC_Viscosity_Mean_Pas      : REAL := 0.0;         (* 50-batch rolling melt viscosity mean [Pa*s] *)\n")
    lines.append("    rSPC_Viscosity_Cpk           : REAL := 0.0;         (* 50-batch rolling melt viscosity capability Cpk [-] *)\n")
    lines.append("    rKPI_CumulativeMass_kg       : REAL := 0.0;         (* Total accumulated compounded polymer mass [kg] *)\n")
    lines.append("    rKPI_OEE_Overall_pct         : REAL := 0.0;         (* Extrusion line Overall Equipment Effectiveness [%] *)\n")
    lines.append("    dwStatusWord                 : DWORD := 0;          (* 32-bit packed operating & PackML status register [bits] *)\n")
    lines.append("    dwAlarmWord1                 : DWORD := 0;          (* 32-bit packed ISA-18.2 zone & process alarms [bits] *)\n")
    lines.append("    dwAlarmWord2                 : DWORD := 0;          (* 32-bit packed feeder, vacuum & pelletizer alarms [bits] *)\n")
    lines.append("    dwSafetyInterlockWord        : DWORD := 0;          (* 32-bit packed Cat 4 PL e SIF safety diagnostics [bits] *)\n")
    lines.append("    dwTMRDiagWord                : DWORD := 0;          (* 32-bit packed 2oo3 voting discrepancy & health word [bits] *)\n")
    lines.append("    dwPLCWatchdog_Out            : DWORD := 0;          (* Monotonic PLC telemetry heartbeat echo counter [counts] *)\n")
    lines.append("END_VAR\n\n")

    # =========================================================================
    # VAR (Internal cyber-physical state-space, MPC matrices, timers & buffers)
    # =========================================================================
    lines.append("VAR\n")
    lines.append(section_comment("Internal Execution Guards & Time Step"))
    lines.append("    bInitComplete                : BOOL := FALSE;       (* First scan deterministic initialization flag *)\n")
    lines.append("    rDt                          : REAL := 0.020;       (* Clamped PLC execution delta time [s] *)\n")
    lines.append("    rTempCalc1                   : REAL := 0.0;         (* High-speed scratch calculation variable 1 *)\n")
    lines.append("    rTempCalc2                   : REAL := 0.0;         (* High-speed scratch calculation variable 2 *)\n")
    lines.append("    rTempCalc3                   : REAL := 0.0;         (* High-speed scratch calculation variable 3 *)\n")
    lines.append("    rTempCalc4                   : REAL := 0.0;         (* High-speed scratch calculation variable 4 *)\n")
    lines.append("    iLoopA                       : INT := 0;            (* Internal matrix row loop index *)\n")
    lines.append("    iLoopB                       : INT := 0;            (* Internal matrix column loop index *)\n")
    lines.append("    iLoopC                       : INT := 0;            (* Internal horizon step loop index *)\n")

    lines.append("\n" + section_comment("8x8 Discrete State-Space Cyber-Physical Model (Ts = 20 ms)"))
    lines.append("    matA                         : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A *)\n")
    lines.append("    matB                         : ARRAY[1..8, 1..8] OF REAL; (* Discrete input coupling matrix B *)\n")
    lines.append("    matC                         : ARRAY[1..8, 1..8] OF REAL; (* Observation measurement matrix C *)\n")
    lines.append("    matD                         : ARRAY[1..8, 1..8] OF REAL; (* Direct feedthrough matrix D *)\n")
    lines.append("    matL_Obs                     : ARRAY[1..8, 1..8] OF REAL; (* Luenberger observer innovation gain L *)\n")
    lines.append("    vecX_Hat                     : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector x_hat *)\n")
    lines.append("    vecX_Ref                     : ARRAY[1..8] OF REAL;       (* Target setpoint state vector x_ref *)\n")
    lines.append("    vecY_Hat                     : ARRAY[1..8] OF REAL;       (* Model-predicted output observation vector *)\n")
    lines.append("    vecY_Meas                    : ARRAY[1..8] OF REAL;       (* Actual measured process sensor vector *)\n")
    lines.append("    vecObsErr                    : ARRAY[1..8] OF REAL;       (* Innovation error residual (y - y_hat) *)\n")

    lines.append("\n" + section_comment("Unrolled N=8 Receding Horizon MPC Matrices & Buffers"))
    lines.append("    matX_Horizon                 : ARRAY[1..8, 1..8] OF REAL; (* Forward simulated state horizon x[k+1..k+8] *)\n")
    lines.append("    matU_Horizon                 : ARRAY[1..8, 1..8] OF REAL; (* Receding horizon control trajectory u[k..k+7] *)\n")
    lines.append("    matLam_Horizon               : ARRAY[1..8, 1..8] OF REAL; (* Adjoint backward co-state trajectory lambda *)\n")
    lines.append("    matGradU                     : ARRAY[1..8, 1..8] OF REAL; (* Projected cost gradient dJ/du *)\n")
    lines.append("    vecQ_Weight                  : ARRAY[1..8] OF REAL;       (* Diagonal state error penalty weights Q *)\n")
    lines.append("    vecR_Weight                  : ARRAY[1..8] OF REAL;       (* Diagonal actuator effort penalty weights R *)\n")
    lines.append("    vecS_SlewWeight              : ARRAY[1..8] OF REAL;       (* Actuator slew-rate penalty weights S *)\n")
    lines.append("    vecP_TermWeight              : ARRAY[1..8] OF REAL;       (* Terminal state cost weights P *)\n")
    lines.append("    vecU_Min                     : ARRAY[1..8] OF REAL;       (* Lower actuator saturation constraints *)\n")
    lines.append("    vecU_Max                     : ARRAY[1..8] OF REAL;       (* Upper actuator saturation constraints *)\n")
    lines.append("    vecDU_Max                    : ARRAY[1..8] OF REAL;       (* Maximum allowable actuator slew per scan *)\n")
    lines.append("    vecU_Prev                    : ARRAY[1..8] OF REAL;       (* Last applied actuator vector u[k-1] *)\n")
    lines.append("    rMPC_StepAlpha               : REAL := 0.045;             (* PGD gradient descent step length alpha *)\n")

    lines.append("\n" + section_comment("6 Triad 2oo3 TMR Voting Structures & Timers"))
    for t_idx in range(1, 7):
        t_names = [
            "Melt Pump Suction Pressure Triad [bar]",
            "Die Plate Melt Pressure Triad [bar]",
            "Screw Specific Torque Triad [Nm/cm3]",
            "Barrel Zone 11 Melt Temp Triad [deg C]",
            "Pelletizer Water Circulation Flow Triad [m3/h]",
            "Stage-2 High-Vacuum Dome Pressure Triad [mbar]"
        ][t_idx - 1]
        lines.append(f"    (* TMR Triad {t_idx}: {t_names} *)\n")
        lines.append(f"    rTMR{t_idx}_Voted             : REAL := 0.0;               (* Voted median/degraded value *)\n")
        lines.append(f"    bTMR{t_idx}_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)\n")
        lines.append(f"    bTMR{t_idx}_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)\n")
        lines.append(f"    bTMR{t_idx}_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)\n")
        lines.append(f"    rTMR{t_idx}_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)\n")
        lines.append(f"    rTMR{t_idx}_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)\n")
        lines.append(f"    rTMR{t_idx}_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)\n")
        lines.append(f"    iTMR{t_idx}_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)\n")

    lines.append("\n" + section_comment("12 Barrel Zones Split-Range PID Internal States"))
    lines.append("    rPWMTimer_s                  : REAL := 0.0;               (* 5-second master PWM window timer [s] *)\n")
    for z in range(1, 13):
        lines.append(f"    rZ{z:02d}_Err                 : REAL := 0.0;               (* Zone {z:02d} control error [deg C] *)\n")
        lines.append(f"    rZ{z:02d}_ErrPrev             : REAL := 0.0;               (* Zone {z:02d} previous error for derivative *)\n")
        lines.append(f"    rZ{z:02d}_Integ               : REAL := 0.0;               (* Zone {z:02d} anti-windup integrator accumulator *)\n")
        lines.append(f"    rZ{z:02d}_DerivFilt           : REAL := 0.0;               (* Zone {z:02d} low-pass filtered derivative *)\n")
        lines.append(f"    rZ{z:02d}_OutSplit            : REAL := 0.0;               (* Zone {z:02d} raw split-range PID effort [-100..100] *)\n")
        lines.append(f"    rZ{z:02d}_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone {z:02d} cooling solenoid minimum on-timer [s] *)\n")

    lines.append("\n" + section_comment("6 Gravimetric Loss-in-Weight Feeder Internal Control States"))
    for f_idx in range(1, 7):
        lines.append(f"    rF{f_idx}_TargetFlow_kgh      : REAL := 0.0;               (* Feeder {f_idx} recipe-calculated target mass flow [kg/h] *)\n")
        lines.append(f"    rF{f_idx}_WeightPrev_kg       : REAL := 250.0;             (* Feeder {f_idx} last cycle weight for dM/dt [kg] *)\n")
        lines.append(f"    rF{f_idx}_FlowFilt_kgh        : REAL := 0.0;               (* Feeder {f_idx} low-pass filtered actual mass flow [kg/h] *)\n")
        lines.append(f"    rF{f_idx}_PID_Integ           : REAL := 0.0;               (* Feeder {f_idx} PID integrator [pct] *)\n")
        lines.append(f"    rF{f_idx}_PID_ErrPrev         : REAL := 0.0;               (* Feeder {f_idx} PID previous error [kg/h] *)\n")
        lines.append(f"    rF{f_idx}_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder {f_idx} volumetric hold memorized speed [%] *)\n")
        lines.append(f"    rF{f_idx}_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder {f_idx} dynamic screw acceleration feedforward trim [%] *)\n")

    lines.append("\n" + section_comment("Melt Gear Pump Cascade & Screen Changer Hydraulic Internal States"))
    lines.append("    rMeltPump_SuctionInteg       : REAL := 0.0;               (* Melt pump suction pressure cascade integrator *)\n")
    lines.append("    rMeltPump_DischargeInteg     : REAL := 0.0;               (* Melt pump discharge pressure cascade integrator *)\n")
    lines.append("    rMeltPump_SpeedTrim_rpm      : REAL := 0.0;               (* Cascade trim added to nominal melt pump speed *)\n")
    lines.append("    rScrew_SpeedTrimFromPump_rpm : REAL := 0.0;               (* Extruder screw speed trim from suction loop *)\n")
    lines.append("    rScreenIndexCooldown_s       : REAL := 0.0;               (* Screen changer auto-index cooldown lockout timer [s] *)\n")
    lines.append("    rScreenPreFillTimer_s        : REAL := 0.0;               (* Screen changer cavity pre-fill / vent timer [s] *)\n")
    lines.append("    bScreenIndexingActive        : BOOL := FALSE;             (* Screen changer piston translation in progress *)\n")

    lines.append("\n" + section_comment("Vacuum Devolatilization & Underwater Pelletizer Internal Loops"))
    lines.append("    rVac1_Integ                  : REAL := 0.0;               (* Stage-1 vacuum pressure PID integrator *)\n")
    lines.append("    rVac2_Integ                  : REAL := 0.0;               (* Stage-2 vacuum pressure PID integrator *)\n")
    lines.append("    rPelletFlow_Integ            : REAL := 0.0;               (* Pelletizer process water flow PID integrator *)\n")
    lines.append("    rPelletTemp_Integ            : REAL := 0.0;               (* Plate heat exchanger temperature PID integrator *)\n")
    lines.append("    rKnifeHyd_Integ              : REAL := 0.0;               (* Hydraulic knife contact pressure PID integrator *)\n")
    lines.append("    rKnifeWearHours_h            : REAL := 0.0;               (* Cumulative cutting blade engagement run hours [h] *)\n")

    lines.append("\n" + section_comment("PackML FSM Timers & Startup Sub-Sequence Progression"))
    lines.append("    rStateDwellTime_s            : REAL := 0.0;               (* Dwell time accumulator in active PackML state [s] *)\n")
    lines.append("    rSubStepTimer_s              : REAL := 0.0;               (* Sub-step transition timer during STARTING/STOPPING [s] *)\n")
    lines.append("    rColdSlugTorquePeak_Nmcm3    : REAL := 0.0;               (* Peak torque measured during breakaway slug check *)\n")
    lines.append("    bBreakawayPassed             : BOOL := FALSE;             (* Cold-slug unseat breakaway test verified healthy *)\n")
    lines.append("    rPurgeToDieDwell_s           : REAL := 0.0;               (* Diverter valve transition soak timer [s] *)\n")

    lines.append("\n" + section_comment("ANSI/ISA-18.2 Process Alarms Internal Flags & Timers (32 Multi-Tier Channels)"))
    lines.append("    rAlarmShelveTimer_s          : REAL := 0.0;               (* Master ISA-18.2 15-minute alarm shelve timer [s] *)\n")

    alarm_tags = (
        [f"Zone{z:02d}Temp" for z in range(1, 13)] +
        [f"Feeder{f}Flow" for f in range(1, 7)] +
        ["SuctionPress", "DiePress", "MeltTemp", "SpecTorque", "GearboxTemp", "GearboxOilP",
         "VacStage1", "VacStage2", "PelletFlow", "PelletTemp", "Cavitation",
         "KnifeCurr", "DryerVib", "ScreenDiff"]
    )
    for tag in alarm_tags:
        lines.append(f"    bAlm_{tag}_HH              : BOOL := FALSE;       (* {tag} High-High Critical Alarm [bool] *)\n")
        lines.append(f"    bAlm_{tag}_H               : BOOL := FALSE;       (* {tag} High Alarm [bool] *)\n")
        lines.append(f"    bAlm_{tag}_L               : BOOL := FALSE;       (* {tag} Low Alarm [bool] *)\n")
        lines.append(f"    bAlm_{tag}_LL              : BOOL := FALSE;       (* {tag} Low-Low Critical Alarm [bool] *)\n")
        lines.append(f"    rAlm_{tag}_OnTimer_s       : REAL := 0.0;         (* {tag} ISA-18.2 on-delay debounce [s] *)\n")
        lines.append(f"    rAlm_{tag}_AckLatched      : BOOL := FALSE;       (* {tag} operator acknowledge latch [bool] *)\n")

    lines.append("\n" + section_comment("ISO 13849-1 Cat 4 / PL e SIF Interlock Internal States"))
    lines.append("    rSIF_EStopDiscTimer_s        : REAL := 0.0;               (* Hardware E-Stop cross-channel discrepancy timer [s] *)\n")
    lines.append("    rSIF_GuardDiscTimer_s        : REAL := 0.0;               (* Guard lock cross-channel discrepancy timer [s] *)\n")
    lines.append("    rSIF_RuptureDiscTimer_s      : REAL := 0.0;               (* Rupture disc cross-channel discrepancy timer [s] *)\n")
    lines.append("    rSIF_EDMVerifyTimer_s        : REAL := 0.0;               (* Safe Torque Off EDM readback verify timer [s] *)\n")
    lines.append("    bSIF_LatchFault              : BOOL := FALSE;             (* Cat 4 safety trip latch requiring manual reset [bool] *)\n")
    lines.append("    bSIF_ResetPrev               : BOOL := FALSE;             (* Edge detector for supervised safety reset [bool] *)\n")
    lines.append("    bSIF_DieOverpressTrip        : BOOL := FALSE;             (* SIF-02 Die plate overpressure trip latch *)\n")
    lines.append("    bSIF_GearboxOvertorqueTrip   : BOOL := FALSE;             (* SIF-03 Gearbox shear-pin / overtorque trip latch *)\n")
    lines.append("    bSIF_WaterHammerTrip         : BOOL := FALSE;             (* SIF-04 Underwater pelletizer water-hammer trip latch *)\n")
    lines.append("    bSIF_VacLELTrip              : BOOL := FALSE;             (* SIF-05 Vacuum vent combustible LEL trip latch *)\n")
    lines.append("    bSIF_MeltPumpOverpressTrip   : BOOL := FALSE;             (* SIF-06 Melt pump differential pressure trip latch *)\n")

    lines.append("\n" + section_comment("50-Batch Rolling Quality SPC Buffers & Performance Telemetry"))
    lines.append("    arrSPC_DiePress_bar          : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Die melt pressure [bar] *)\n")
    lines.append("    arrSPC_SME_kWhkg             : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Specific mechanical energy [kWh/kg] *)\n")
    lines.append("    arrSPC_Throughput_kgh        : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Mass throughput [kg/h] *)\n")
    lines.append("    arrSPC_Viscosity_Pas         : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Cross-Carreau viscosity [Pa*s] *)\n")
    lines.append("    iSPC_WriteIdx                : INT := 1;                  (* Rolling buffer insertion index [1..50] *)\n")
    lines.append("    iSPC_ValidSamples            : INT := 0;                  (* Number of valid production samples accumulated *)\n")
    lines.append("    rSPC_Timer_s                 : REAL := 0.0;               (* SPC sample acquisition interval timer [s] *)\n")
    lines.append("    rKPI_TotalTime_s             : REAL := 0.0;               (* Total supervisory elapsed clock time [s] *)\n")
    lines.append("    rKPI_RunTime_s               : REAL := 0.0;               (* Total productive time in PackML EXECUTE [s] *)\n")
    lines.append("    rKPI_EnergyAccum_kWh         : REAL := 0.0;               (* Accumulated electric drive energy consumption [kWh] *)\n")
    lines.append("    rBarrelNetHeatFlux_kW        : REAL := 0.0;               (* Net barrel thermal power balance [kW] *)\n")
    lines.append("    rViscousDissipation_kW       : REAL := 0.0;               (* Viscous shear heating dissipation in polymer melt [kW] *)\n")
    lines.append("    rAntoineWaterPvap_bar        : REAL := 0.0;               (* Water saturation vapor pressure from Antoine equation [bar] *)\n")
    lines.append("END_VAR\n\n")

    return "".join(lines)
