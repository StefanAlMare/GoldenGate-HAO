/* GG-C2N (CORE2) — stub DOAR pentru legare: dă linkerului numele de instalare /usr/lib/hao/libGGMetalABI.dylib și cele două
 * exporturi folosite de ingress. Nu se instalează niciodată; la rulare dyld leagă adaptorul real din cache-ul Cryptex. */
int gg_metal_abi_prepare(void){return 0;}
int gg_metal_abi_status(void){return 0;}
