#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AJHTTPResponse : NSObject <NSCopying>

@property (nonatomic, strong, readonly) NSHTTPURLResponse *HTTPResponse;
@property (nonatomic, assign, readonly) NSInteger statusCode;
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSString *> *headers;
@property (nonatomic, copy, readonly, nullable) NSData *data;
@property (nonatomic, copy, readonly, nullable) NSURL *fileURL;
@property (nonatomic, assign, readonly) NSTimeInterval duration;
@property (nonatomic, assign, readonly) NSUInteger taskIdentifier;
@property (nonatomic, copy, readonly) NSString *requestIdentifier;
@property (nonatomic, strong, readonly) NSDate *receivedAt;

- (instancetype)initWithHTTPResponse:(NSHTTPURLResponse *)HTTPResponse
                                data:(nullable NSData *)data
                             fileURL:(nullable NSURL *)fileURL
                            duration:(NSTimeInterval)duration
                     taskIdentifier:(NSUInteger)taskIdentifier
                  requestIdentifier:(NSString *)requestIdentifier NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
