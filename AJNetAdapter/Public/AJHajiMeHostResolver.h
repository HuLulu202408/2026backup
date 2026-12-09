#import <Foundation/Foundation.h>
#import "AJHajiMeEnvironment.h"

NS_ASSUME_NONNULL_BEGIN

/// Resolves the business and root hosts without applying path semantics.
@interface AJHajiMeHostResolver : NSObject

@property (nonatomic, strong, readonly) AJHajiMeEnvironmentSnapshot *snapshot;

- (instancetype)initWithSnapshot:(AJHajiMeEnvironmentSnapshot *)snapshot;
- (NSURL *)customerBaseURL;
- (NSURL *)rootBaseURL;

@end

NS_ASSUME_NONNULL_END
