#!/bin/bash
#
# Shell script to process degrib2 output using AWK to check parameter values
# against predefined valid ranges, independent of vertical level.
#
# Usage:
#   ./check_grib_range.sh [-s|--silent] <list_of_grib_files>
#
# The script relies on the shell (e.g., Bash) to expand the file pattern 
# into a list of files before execution.

# --- 1. HANDLE SILENT FLAG ---
SILENT_MODE=0
if [ "$1" == "-s" ] || [ "$1" == "--silent" ]; then
    SILENT_MODE=1
    shift # Remove the flag from the argument list
fi

# --- 2. CHECK ARGUMENTS ---
if [ "$#" -eq 0 ]; then

    echo "Usage: $0 [-s|--silent] <list_of_grib_files>" >&2
    echo "Example (Verbose): $0 /path/to/grib2/*.grib2" >&2
    echo "Example (Silent):  $0 -s /path/to/grib2/*.grib2" >&2
    echo "NOTE: Do NOT wrap the file pattern in quotes when running." >&2
    exit 1
fi

# --- 3. CHECK DEPENDENCIES ---
if ! command -v degrib2 &> /dev/null
then
    echo "Error: 'degrib2' command not found. Please ensure it is installed and in your PATH." >&2
    exit 1
fi

# --- 4. FILE LOOP AND AWK PROCESSING ---
# Loop over all positional arguments, which should be the list of expanded files.
for GRIB_FILE in "$@"; do

    if [ "$SILENT_MODE" -eq 0 ]; then
        echo "--- PROCESSING FILE: $GRIB_FILE ---"
    fi

    # Check if the file actually exists (important for when a glob matches nothing)
    if [ ! -f "$GRIB_FILE" ]; then
        echo "WARNING: File not found: $GRIB_FILE. Skipping."
        continue
    fi

    # Execute degrib2 on the GRIB file and pipe its output directly to AWK
    # Pass SILENT_MODE to AWK
    degrib2 "$GRIB_FILE" | awk -v InputFile="$GRIB_FILE" -v SilentMode="$SILENT_MODE" '
    BEGIN {
        # Initialize counters for the summary message
        field_count = 0;
        violation_count = 0;
        
        # --- DEFINE LEVEL-INDEPENDENT VALID RANGES HERE ---
        # Key = "<Parameter Code>" (e.g., "HGT", "TMP")
        # Value = "<min_allowed>,<max_allowed>"
        # IMPORTANT: Adjust these ranges to fit the expected bounds of your model data.
        
        # Geopotential Height (m) - HGT: 0 to 40,000 meters
        PARAM_RANGES["HGT"]   = "0.0,40000.0"
        
        # Wind Components (m/s) - UGRD, VGRD: -100 to 100 m/s
        PARAM_RANGES["UGRD"]  = "-100.0,100.0"
        PARAM_RANGES["VGRD"]  = "-100.0,100.0"

        # Temperature (K) - TMP: 150K to 350K (~-123C to +77C)
        PARAM_RANGES["TMP"]   = "150.0,350.0"

        # Total Precipitation (kg/m^2 or mm) - APCP: 0 to 1000 mm (large buffer for extremes)
        PARAM_RANGES["APCP"]  = "0.0,1000.0"

        # Pressure Reduced to MSL (Pa) - PRMSL: 90,000 to 110,000 Pa
        PARAM_RANGES["PRMSL"] = "90000.0,110000.0"

        # Specific Humidity (kg/kg) - SPFH: 0 to 0.03 kg/kg (0 to 30 g/kg)
        PARAM_RANGES["SPFH"]  = "0.0,0.03"

        # Vertical Velocity (Pa/s) - VVEL: -10 to 10 Pa/s
        PARAM_RANGES["VVEL"]  = "-10.0,10.0"
        
        # --- END RANGE DEFINITION ---
    }

    # 1. Capture GRIB MESSAGE number
    /GRIB MESSAGE/ {
        msg_num = $3;
    }

    # 2. Capture FIELD information (Parameter, Level, Valid Time)
    # This line is crucial for extracting the parameter code.
#   /^ FIELD: / {
    /FIELD: / {
        # e.g., FIELD: HGT 50 mb valid 12 hour after 2025093006:00:00
        parm = $2;
        # Concatenate the whole line for the full field description
        field_info = $0;

        # Set the key for range lookup (the parameter code)
        param_key = parm;
    }

    # 3. Capture MIN/MAX values and check range
    # This line contains the actual statistical data values.
#   /^\( PARM=/ {
    /\( PARM=/ {
        # Increment the field counter for every parameter we process
        field_count++;
        
        # The default space delimiter makes MIN the 6th field and MAX the 10th field.
        data_min = $6;
        data_max = $10;

        # Check if the captured parameter key exists in our defined ranges
        if (param_key in PARAM_RANGES) {
            
            # Get the defined range string, e.g., "150.0,350.0"
            range_str = PARAM_RANGES[param_key];

            # Split the range string into allowed min and max
            split(range_str, limits, ",");
            min_allowed = limits[1];
            max_allowed = limits[2];

            # Initialize check variables
            is_outside = 0;
            reason = "";

            # Check MIN value
            if (data_min < min_allowed) {
                is_outside = 1;
                reason = reason "MIN value (" data_min ") is below allowed minimum (" min_allowed "). ";
            }

            # Check MAX value
            if (data_max > max_allowed) {
                is_outside = 1;
                reason = reason "MAX value (" data_max ") is above allowed maximum (" max_allowed "). ";
            }

            # If outside, print the alert report (ALWAYS PRINT VIOLATIONS)
            if (is_outside) {
                # Increment violation counter
                violation_count++;
                
                print "--- RANGE VIOLATION DETECTED ---"
                print "Input File: " InputFile
                print "GRIB Message: " msg_num
                print "Parameter: " param_key
                print "Field: " field_info
                print "Data Range: MIN=" data_min ", MAX=" data_max
                print "Allowed Range: [" min_allowed ", " max_allowed "]"
                print "Reason: " reason
                print "--------------------------------"
                print ""
            }
        }
    }

    # 4. Final summary at the end of the input stream (for the current file)
    END {
        # Only print SUCCESS message if not in silent mode AND no violations were found
        if (SilentMode == 0) {
            if (violation_count == 0 && field_count > 0) {
                print "SUCCESS: " InputFile " ok, " field_count " fields checked, none out of range."
            } 
        }
        
        # Always print this critical WARNING, regardless of silent mode
        if (field_count == 0) {
            print "WARNING: No fields were successfully checked in " InputFile ". Check degrib2 output."
        }
    }
    '
    # Only print separator line if not in silent mode
    if [ "$SILENT_MODE" -eq 0 ]; then
        echo ""
    fi
done
