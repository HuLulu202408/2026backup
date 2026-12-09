#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Owns the single base URL selected by the host application.
@interface AJAPIHostResolver : NSObject

@property (nonatomic, copy, readonly) NSURL *baseURL;

- (instancetype)initWithBaseURL:(NSURL *)baseURL;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
