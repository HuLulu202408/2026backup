#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

@class AJHajiMeHostResolver;

NS_ASSUME_NONNULL_BEGIN

/// Applies HajiMe path rules to Core request descriptors.
@interface AJHajiMeURLResolver : NSObject <AJRequestURLResolving>

@property (nonatomic, strong, readonly) AJHajiMeHostResolver *hostResolver;

- (instancetype)initWithHostResolver:(AJHajiMeHostResolver *)hostResolver;

@end

NS_ASSUME_NONNULL_END
