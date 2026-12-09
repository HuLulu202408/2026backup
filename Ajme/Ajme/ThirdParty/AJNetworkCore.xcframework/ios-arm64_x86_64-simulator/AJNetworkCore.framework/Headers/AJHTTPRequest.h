#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJHTTPMethod) {
    AJHTTPMethodGET = 0,
    AJHTTPMethodPOST,
    AJHTTPMethodPUT,
    AJHTTPMethodDELETE,
};

typedef NS_ENUM(NSInteger, AJRequestEncoding) {
    AJRequestEncodingQuery = 0,
    AJRequestEncodingJSON,
    AJRequestEncodingFormURLEncoded,
    AJRequestEncodingMultipart,
    AJRequestEncodingRawData,
    AJRequestEncodingFileURL,
};

typedef NS_ENUM(NSInteger, AJRequestPriority) {
    AJRequestPriorityLow = 0,
    AJRequestPriorityDefault,
    AJRequestPriorityHigh,
};

typedef NS_ENUM(NSInteger, AJRequestAuthenticationRequirement) {
    AJRequestAuthenticationRequirementNone = 0,
    AJRequestAuthenticationRequirementOptional,
    AJRequestAuthenticationRequirementRequired,
};

typedef NS_ENUM(NSInteger, AJRequestRetryMode) {
    AJRequestRetryModeDefault = 0,
    AJRequestRetryModeNever,
    AJRequestRetryModeExplicitlyAllowed,
};

typedef NS_ENUM(NSInteger, AJResponseStorageMode) {
    AJResponseStorageModeMemory = 0,
    AJResponseStorageModeFile,
};

@interface AJMultipartPart : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, copy, readonly, nullable) NSString *filename;
@property (nonatomic, copy, readonly, nullable) NSString *MIMEType;
@property (nonatomic, copy, readonly, nullable) NSData *data;
@property (nonatomic, copy, readonly, nullable) NSURL *fileURL;

+ (instancetype)dataPartWithName:(NSString *)name
                             data:(NSData *)data
                         filename:(nullable NSString *)filename
                         MIMEType:(nullable NSString *)MIMEType;
+ (instancetype)filePartWithName:(NSString *)name
                          fileURL:(NSURL *)fileURL
                         filename:(nullable NSString *)filename
                         MIMEType:(nullable NSString *)MIMEType;

- (instancetype)init NS_UNAVAILABLE;

@end

@interface AJHTTPRequest : NSObject <NSCopying>

@property (nonatomic, strong, readonly, nullable) NSURL *URL;
@property (nonatomic, copy, readonly, nullable) NSString *path;
@property (nonatomic, assign, readonly) AJHTTPMethod method;
@property (nonatomic, copy, readonly) NSDictionary<NSString *, id> *parameters;
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSString *> *headers;
@property (nonatomic, assign, readonly) AJRequestEncoding encoding;
@property (nonatomic, copy, readonly, nullable) NSData *bodyData;
@property (nonatomic, copy, readonly, nullable) NSURL *bodyFileURL;
@property (nonatomic, copy, readonly) NSArray<AJMultipartPart *> *multipartParts;
@property (nonatomic, assign, readonly) NSTimeInterval timeoutInterval;
@property (nonatomic, assign, readonly) NSURLRequestCachePolicy cachePolicy;
@property (nonatomic, assign, readonly) AJResponseStorageMode responseStorageMode;
/// When nil, a successful file response transfers its temporary file URL to the caller.
@property (nonatomic, copy, readonly, nullable) NSURL *downloadDestinationURL;
@property (nonatomic, assign, readonly) AJRequestPriority priority;
@property (nonatomic, assign, readonly) AJRequestRetryMode retryMode;
@property (nonatomic, assign, readonly) AJRequestAuthenticationRequirement authenticationRequirement;
@property (nonatomic, assign, readonly) NSUInteger authenticationReplayLimit;
@property (nonatomic, copy, readonly, nullable) NSString *idempotencyKey;
@property (nonatomic, copy, readonly) NSString *requestIdentifier;
@property (nonatomic, copy, readonly, nullable) NSString *correlationIdentifier;

+ (instancetype)requestWithURL:(NSURL *)URL
                          method:(AJHTTPMethod)method
                      parameters:(nullable NSDictionary<NSString *, id> *)parameters
                        encoding:(AJRequestEncoding)encoding;
+ (instancetype)requestWithPath:(NSString *)path
                           method:(AJHTTPMethod)method
                       parameters:(nullable NSDictionary<NSString *, id> *)parameters
                         encoding:(AJRequestEncoding)encoding;

- (instancetype)initWithURL:(nullable NSURL *)URL
                        path:(nullable NSString *)path
                      method:(AJHTTPMethod)method
                  parameters:(nullable NSDictionary<NSString *, id> *)parameters
                    headers:(nullable NSDictionary<NSString *, NSString *> *)headers
                    encoding:(AJRequestEncoding)encoding
                   bodyData:(nullable NSData *)bodyData
                bodyFileURL:(nullable NSURL *)bodyFileURL
             multipartParts:(nullable NSArray<AJMultipartPart *> *)multipartParts
             timeoutInterval:(NSTimeInterval)timeoutInterval
             cachePolicy:(NSURLRequestCachePolicy)cachePolicy
    responseStorageMode:(AJResponseStorageMode)responseStorageMode
 downloadDestinationURL:(nullable NSURL *)downloadDestinationURL
                    priority:(AJRequestPriority)priority
                  retryMode:(AJRequestRetryMode)retryMode
     authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
     authenticationReplayLimit:(NSUInteger)authenticationReplayLimit
              idempotencyKey:(nullable NSString *)idempotencyKey
        correlationIdentifier:(nullable NSString *)correlationIdentifier NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
