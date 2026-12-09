#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"
#import "AJHajiMeRequestFactory.h"
#import "AJHajiMeResponseValidator.h"

NS_ASSUME_NONNULL_BEGIN

@interface AJHajiMeServiceSupport : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (nullable AJNetworkTask *)performPath:(NSString *)path
                                 method:(AJHTTPMethod)method
                             parameters:(nullable NSDictionary<NSString *, id> *)parameters
                               encoding:(AJRequestEncoding)encoding
                                headers:(nullable NSDictionary<NSString *, NSString *> *)headers
                         multipartParts:(nullable NSArray<AJMultipartPart *> *)multipartParts
             authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                          successCodes:(NSSet<NSNumber *> *)successCodes
                             completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
