#!/bin/bash
export SIM8=/tmp/sim8 GG_SIM=1 GG_SIM_PATH=/tmp/sim8/bin GG_SIM_HOME=/tmp/sim8/home GG_SIM_TMP=/tmp/sim8/tmp SUDO_USER=root
${GG_BASH:-bash} /tmp/sim8/home/GG-C2U-08/kit/GG-C2U-08-P5Q.sh "$@"
