// proba: x86_64 nativ, deschide o arhivă Metal reală pe dispozitivul implicit (pe P5Q: GeForce) ca RenderBox.
#import <Metal/Metal.h>
int main(int argc, char **argv) { @autoreleasepool {
  id<MTLDevice> d = MTLCreateSystemDefaultDevice(); if (!d) { puts("fără dispozitiv Metal"); return 3; }
  MTLBinaryArchiveDescriptor *ds = [MTLBinaryArchiveDescriptor new];
  ds.url = [NSURL fileURLWithPath:[NSString stringWithUTF8String:argc > 1 ? argv[1] : "/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/archive.metallib"]];
  NSError *e = nil; id a = [d newBinaryArchiveWithDescriptor:ds error:&e];
  printf("gg-arch device=%s archive=%s error=%s\n", d.name.UTF8String, a ? "obiect" : "nil", e ? e.domain.UTF8String : "-"); return 0; } }
