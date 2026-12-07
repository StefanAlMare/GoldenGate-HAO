// GG-METAL-KEPLER-R1 — bridging header of the K1 catalog.
#import <Metal/Metal.h>
int gg_k1_oracle(const char *path, id<MTLDevice> device);
int gg_k1_archive(id<MTLDevice> device);
void gg_k1_owners(void);
