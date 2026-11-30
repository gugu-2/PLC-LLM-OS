# -*- coding: utf-8 -*-
"""
build_remote_laser_welding.py
Wrapper script matching prompt specifications.
"""
import sys
import os

sys.path.insert(0, os.path.abspath("."))
from scratch.remote_laser_weld.build_full_dataset import main

if __name__ == "__main__":
    main()
