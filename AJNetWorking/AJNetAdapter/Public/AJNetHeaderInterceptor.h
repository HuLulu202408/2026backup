#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

@class AJAPIHostResolver;

NS_ASSUME_NONNULL_BEGIN

/// Adds only the confirmed business platform header to first-party requests.
@interface AJNetHeaderInterceptor : NSObject <AJNetworkInterceptor>

- (instancetype)initWithHostResolver:(AJAPIHostResolver *)hostResolver;

@end

NS_ASSUME_NONNULL_END
