#import <Foundation/Foundation.h>

@class AJHTTPResponse;

NS_ASSUME_NONNULL_BEGIN

/// The transport response plus the unmodified business envelope values.
@interface AJHajiMeBusinessResponse : NSObject <NSCopying>

@property (nonatomic, strong, readonly) AJHTTPResponse *HTTPResponse;
@property (nonatomic, strong, readonly) NSNumber *businessCode;
@property (nonatomic, strong, readonly, nullable) id data;
@property (nonatomic, copy, readonly, nullable) NSString *message;
@property (nonatomic, copy, readonly) NSDictionary *rawEnvelope;
@property (nonatomic, assign, readonly, getter=isSuccess) BOOL success;

- (instancetype)initWithHTTPResponse:(AJHTTPResponse *)HTTPResponse
                        businessCode:(NSNumber *)businessCode
                                data:(nullable id)data
                             message:(nullable NSString *)message
                         rawEnvelope:(NSDictionary *)rawEnvelope
                             success:(BOOL)success NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
