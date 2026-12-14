#!/bin/bash
export SIM10=/tmp/sim11 GG_SIM=1 GG_SIM_PATH=/tmp/sim11/bin GG_SIM_HOME=/tmp/sim11/home GG_SIM_TMP=/tmp/sim11/tmp SUDO_USER=root GG_SIM_SYS=/tmp/sim11/sys
[[ $(/tmp/sim11/bin/sw_vers) == 26B131 ]] && export GG_SIM_DATA=/tmp/sim11/tree/data
${GG_BASH:-bash} /tmp/sim11/home/GG-C2U-11/kit/GG-C2U-11-FAT-P5Q.sh "$@"
