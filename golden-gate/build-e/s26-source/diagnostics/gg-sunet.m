// MBP91 GG-Proba-Sunet: redă un fișier de sunet cu NSSound, ca FaceTime (vc~ringing: NSSound, buclă, volum 0.1).
// gg-sunet <fișier> <volum> <buclă 0|1> <secunde>. Tipărește isPlaying la pornire și la final. Nu scrie nimic.
#import <AppKit/AppKit.h>
int main(int argc, char **argv) { @autoreleasepool {
  if (argc < 5) { printf("folosire: gg-sunet fisier volum bucla secunde\n"); return 2; }
  NSString *f = [NSString stringWithUTF8String:argv[1]]; float v = atof(argv[2]); BOOL loop = atoi(argv[3]); double s = atof(argv[4]);
  NSSound *snd = [[NSSound alloc] initWithContentsOfFile:f byReference:YES];
  if (!snd) { printf("GG-SUNET init=nil\n"); return 3; }
  [snd setVolume:v]; [snd setLoops:loop]; BOOL ok = [snd play];
  printf("GG-SUNET play=%d isPlaying=%d durata=%.2f volum=%.2f bucla=%d dispozitiv=%s\n", ok, [snd isPlaying], [snd duration], [snd volume], loop,
         [snd playbackDeviceIdentifier] ? [[snd playbackDeviceIdentifier] UTF8String] : "implicit");
  fflush(stdout); [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]];
  printf("GG-SUNET final isPlaying=%d currentTime=%.2f\n", [snd isPlaying], [snd currentTime]); [snd stop]; return 0; } }
