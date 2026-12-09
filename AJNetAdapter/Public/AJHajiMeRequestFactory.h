#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

NS_ASSUME_NONNULL_BEGIN

/// Validates Foundation request values and creates a Core request descriptor.
@interface AJHajiMeRequestFactory : NSObject

- (nullable AJHTTPRequest *)requestWithPath:(NSString *)path
                                     method:(AJHTTPMethod)method
                                 parameters:(nullable NSDictionary<NSString *, id> *)parameters
                                   encoding:(AJRequestEncoding)encoding
                                    headers:(nullable NSDictionary<NSString *, NSString *> *)headers
                    authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                                      error:(NSError * _Nullable * _Nullable)error;

/// Creates a request descriptor with optional Core Multipart parts.
- (nullable AJHTTPRequest *)requestWithPath:(NSString *)path
                                     method:(AJHTTPMethod)method
                                 parameters:(nullable NSDictionary<NSString *, id> *)parameters
                                   encoding:(AJRequestEncoding)encoding
                                    headers:(nullable NSDictionary<NSString *, NSString *> *)headers
                             multipartParts:(nullable NSArray<AJMultipartPart *> *)multipartParts
                    authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                                      error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
