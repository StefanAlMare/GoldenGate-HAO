#!/bin/bash
export SIM7=/tmp/sim7 GG_SIM=1 GG_SIM_PATH=/tmp/sim7/bin GG_SIM_HOME=/tmp/sim7/home GG_SIM_TMP=/tmp/sim7/tmp SUDO_USER=root
${GG_BASH:-bash} /tmp/sim7/home/GG-C2U-06/kit/GG-C2U-06-P5Q.sh "$@"
