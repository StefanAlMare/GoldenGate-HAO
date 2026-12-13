#!/bin/bash
export SIM6=/tmp/sim6 GG_SIM=1 GG_SIM_PATH=/tmp/sim6/bin GG_SIM_HOME=/tmp/sim6/home GG_SIM_TMP=/tmp/sim6/tmp GG_PLB=/tmp/sim6/bin/PlistBuddy SUDO_USER=root
${GG_BASH:-bash} /tmp/sim6/home/GG-C2N-06/kit/GG-C2N-06-P5Q.sh "$@"
