#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

#import "AJHajiMeBusinessResponse.h"

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString * const AJHajiMeBusinessErrorDomain;

typedef NS_ENUM(NSInteger, AJHajiMeBusinessErrorCode) {
    AJHajiMeBusinessErrorCodeInvalidHTTPStatus = 1,
    AJHajiMeBusinessErrorCodeInvalidEnvelope,
    AJHajiMeBusinessErrorCodeBusinessFailure,
};

/// A structured error that retains the HTTP response and raw business value.
@interface AJHajiMeBusinessError : NSObject <NSCopying>

@property (nonatomic, assign, readonly) NSInteger HTTPStatusCode;
@property (nonatomic, strong, readonly, nullable) NSNumber *businessCode;
@property (nonatomic, copy, readonly, nullable) NSString *message;
@property (nonatomic, strong, readonly, nullable) AJHTTPResponse *HTTPResponse;
@property (nonatomic, strong, readonly, nullable) id rawValue;
@property (nonatomic, strong, readonly, nullable) NSError *underlyingError;
@property (nonatomic, assign, readonly) AJHajiMeBusinessErrorCode code;

- (instancetype)initWithCode:(AJHajiMeBusinessErrorCode)code
              HTTPStatusCode:(NSInteger)HTTPStatusCode
                businessCode:(nullable NSNumber *)businessCode
                      message:(nullable NSString *)message
                HTTPResponse:(nullable AJHTTPResponse *)HTTPResponse
                    rawValue:(nullable id)rawValue
             underlyingError:(nullable NSError *)underlyingError NS_DESIGNATED_INITIALIZER;
- (NSError *)asNSError;
- (instancetype)init NS_UNAVAILABLE;

@end

@interface AJHajiMeResponseValidator : NSObject

- (BOOL)validateValue:(id)value
       HTTPResponse:(AJHTTPResponse *)HTTPResponse
       successCodes:(NSSet<NSNumber *> *)successCodes
            response:(AJHajiMeBusinessResponse * _Nullable * _Nullable)response
               error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
