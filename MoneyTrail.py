#!/usr/bin/env python3
"""MoneyTrail — Investigative Bank Statement Analysis.

Version 1
Created by Deepak Kumar
For any query or help contact deep.verma116@yahoo.com

Run this file to start the application.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from moneytrail.__main__ import main

if __name__ == "__main__":
    sys.exit(main())
