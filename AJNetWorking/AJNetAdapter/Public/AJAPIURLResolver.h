#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

@class AJAPIHostResolver;

NS_ASSUME_NONNULL_BEGIN

/// Resolves a Core request descriptor against the injected base URL.
@interface AJAPIURLResolver : NSObject <AJRequestURLResolving>

@property (nonatomic, strong, readonly) AJAPIHostResolver *hostResolver;

- (instancetype)initWithHostResolver:(AJAPIHostResolver *)hostResolver;

@end

NS_ASSUME_NONNULL_END
