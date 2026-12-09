#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

@class AJHajiMeHostResolver;

NS_ASSUME_NONNULL_BEGIN

/// Adds only the confirmed business platform header to first-party requests.
@interface AJHajiMeHeaderInterceptor : NSObject <AJNetworkInterceptor>

- (instancetype)initWithHostResolver:(AJHajiMeHostResolver *)hostResolver;

@end

NS_ASSUME_NONNULL_END
