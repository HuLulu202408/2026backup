#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString * const AJNetworkErrorDomain;

typedef NS_ENUM(NSInteger, AJNetworkErrorCode) {
    AJNetworkErrorCodeInvalidRequest = 1,
    AJNetworkErrorCodeURLResolutionFailed,
    AJNetworkErrorCodeRequestSerializationFailed,
    AJNetworkErrorCodeTransportFailed,
    AJNetworkErrorCodeResponseSerializationFailed,
    AJNetworkErrorCodeAuthenticationRequired,
    AJNetworkErrorCodeAuthenticationRefreshFailed,
    AJNetworkErrorCodeRetryExhausted,
    AJNetworkErrorCodeCancelled,
    AJNetworkErrorCodeTimedOut,
};

FOUNDATION_EXPORT NSString * const AJNetworkErrorHTTPResponseKey;
FOUNDATION_EXPORT NSString * const AJNetworkErrorUnderlyingErrorKey;
FOUNDATION_EXPORT NSString * const AJNetworkErrorRequestIdentifierKey;
FOUNDATION_EXPORT NSString * const AJNetworkErrorRetryCountKey;

NS_ASSUME_NONNULL_END
