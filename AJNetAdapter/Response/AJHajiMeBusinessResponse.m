#import "AJHajiMeBusinessResponse.h"
#import <AJNetworkCore/AJNetworkCore.h>

@interface AJHajiMeBusinessResponse ()
@property (nonatomic, strong, readwrite) AJHTTPResponse *HTTPResponse;
@property (nonatomic, strong, readwrite) NSNumber *businessCode;
@property (nonatomic, strong, readwrite, nullable) id data;
@property (nonatomic, copy, readwrite, nullable) NSString *message;
@property (nonatomic, copy, readwrite) NSDictionary *rawEnvelope;
@property (nonatomic, assign, readwrite, getter=isSuccess) BOOL success;
@end

@implementation AJHajiMeBusinessResponse

- (instancetype)initWithHTTPResponse:(AJHTTPResponse *)HTTPResponse
                        businessCode:(NSNumber *)businessCode
                                data:(id)data
                             message:(NSString *)message
                         rawEnvelope:(NSDictionary *)rawEnvelope
                             success:(BOOL)success {
    self = [super init];
    if (self) {
        _HTTPResponse = HTTPResponse;
        _businessCode = [businessCode copy];
        _data = data;
        _message = [message copy];
        _rawEnvelope = [rawEnvelope copy];
        _success = success;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    return [[AJHajiMeBusinessResponse allocWithZone:zone] initWithHTTPResponse:self.HTTPResponse
                                                                  businessCode:self.businessCode
                                                                          data:self.data
                                                                       message:self.message
                                                                   rawEnvelope:self.rawEnvelope
                                                                       success:self.success];
}

@end
