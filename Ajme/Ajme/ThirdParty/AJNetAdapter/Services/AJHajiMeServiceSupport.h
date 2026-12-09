#import <Foundation/Foundation.h>

#import "AJAPIService.h"
#import "AJAPIRequestFactory.h"
#import "AJAPIResponseValidator.h"

NS_ASSUME_NONNULL_BEGIN

@interface AJHajiMeServiceSupport : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (nullable AJNetworkTask *)performPath:(NSString *)path
                                 method:(AJHTTPMethod)method
                             parameters:(nullable NSDictionary<NSString *, id> *)parameters
                               encoding:(AJRequestEncoding)encoding
                                headers:(nullable NSDictionary<NSString *, NSString *> *)headers
                         multipartParts:(nullable NSArray<AJMultipartPart *> *)multipartParts
             authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                          successCodes:(NSSet<NSNumber *> *)successCodes
                             completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
