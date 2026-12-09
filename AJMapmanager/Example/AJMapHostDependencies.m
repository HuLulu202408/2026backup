#import "AJMapHostDependencies.h"

@implementation AJMapHostDependencies
- (NSURL *)mapStyleURLForName:(NSString *)name {
  return self.mapStyleURL;
}
- (NSURL *)coordinateAreaURL {
  return _coordinateAreaURL;
}
- (NSString *)applicationScheme {
  return _applicationScheme;
}
- (void)logMapMessage:(NSString *)message {
  NSLog(@"[AJMap] %@", message);
}
- (void)logMapError:(NSError *)error context:(NSString *)context {
  NSLog(@"[AJMap] %@: %@", context, error);
}
@end
