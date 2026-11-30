import sys
sys.path.append('scratch/htst')
import htst_p1_vars
import htst_p2_tmr
import htst_p3_observer
import htst_p4_mpc
import htst_p5_packml
import htst_p6_alarms
import htst_p7_safety
import htst_p8_telemetry

def assemble():
    p1 = htst_p1_vars.generate_p1_vars()
    p2 = htst_p2_tmr.generate_p2_tmr()
    p3 = htst_p3_observer.generate_p3_observer()
    p4 = htst_p4_mpc.generate_p4_mpc()
    p5 = htst_p5_packml.generate_p5_packml()
    p6 = htst_p6_alarms.generate_p6_alarms()
    p7 = htst_p7_safety.generate_p7_safety()
    p8 = htst_p8_telemetry.generate_p8_telemetry()

    full_st = "\n\n".join([
        p1,
        p2,
        p3,
        p4,
        p5,
        p6,
        p7,
        p8,
        "END_FUNCTION_BLOCK"
    ])
    return full_st

if __name__ == '__main__':
    st = assemble()
    output_path = 'scratch/htst/FB_FoodBev_Dairy_HTST_Pasteurizer.st'
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(st)
    print(f"Assembled {len(st)} characters into {output_path}")
