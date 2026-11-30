import os
import json
import uuid
import re
import subprocess
from pathlib import Path

# Import section generators
from scratch.build_forging_press import (
    get_header_and_var,
    get_phase_0,
    get_phase_1,
    get_phase_2,
    get_phase_3,
    get_phase_4,
    get_phase_5
)

def assemble_full_function_block():
    parts = []
    parts.append(get_header_and_var())
    parts.append(get_phase_0())
    parts.append(get_phase_1())
    parts.append(get_phase_2())
    parts.append(get_phase_3())
    parts.append(get_phase_4())
    parts.append(get_phase_5())
    parts.append("END_FUNCTION_BLOCK")
    
    full_code = "\n\n".join(parts)
    return full_code

if __name__ == "__main__":
    code = assemble_full_function_block()
    char_len = len(code)
    print(f"Total Structured Text character length: {char_len:,} characters")
