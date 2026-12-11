#import <Foundation/Foundation.h>
int main(void){ @autoreleasepool{ NSMutableArray *a=[NSMutableArray array]; for(int i=0;i<1000;i++) [a addObject:@(i*7%1000)];
  [a sortUsingComparator:^NSComparisonResult(id x,id y){ return [x compare:y]; }]; __block long s=0; dispatch_apply(8,dispatch_get_global_queue(0,0),^(size_t i){ __sync_fetch_and_add(&s,(long)i); });
  NSData *j=[NSJSONSerialization dataWithJSONObject:@{@"n":a.lastObject} options:0 error:nil]; NSString *t=[[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding];
  printf("OK_GG objc %s gcd=%ld\n",t.UTF8String,s); return (s==28 && [t isEqualToString:@"{\"n\":999}"])?0:1; } }
