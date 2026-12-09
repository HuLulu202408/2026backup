#import "AJHajiMeHostResolver.h"

@interface AJHajiMeHostResolver ()
@property (nonatomic, strong, readwrite) AJHajiMeEnvironmentSnapshot *snapshot;
@end

@implementation AJHajiMeHostResolver

- (instancetype)initWithSnapshot:(AJHajiMeEnvironmentSnapshot *)snapshot {
    self = [super init];
    if (self) _snapshot = [snapshot copy];
    return self;
}

- (NSURL *)customerBaseURL {
    return self.snapshot.customerBaseURL;
}

- (NSURL *)rootBaseURL {
    return self.snapshot.rootBaseURL;
}

@end
