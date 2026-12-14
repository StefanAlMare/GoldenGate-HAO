#!/bin/bash
export SIM10=/tmp/sim10 GG_SIM=1 GG_SIM_PATH=/tmp/sim10/bin GG_SIM_HOME=/tmp/sim10/home GG_SIM_TMP=/tmp/sim10/tmp SUDO_USER=root
${GG_BASH:-bash} /tmp/sim10/home/GG-C2U-10/kit/GG-C2U-10-P5Q.sh "$@"
