#import "AJAPIResponseValidator.h"

NSString * const AJHajiMeBusinessErrorDomain = @"com.ajnetworking.hajime.business";

/// Some deployed endpoints serialize the envelope code as a JSON number while
/// other gateways return the same integer as a quoted string. Normalize only
/// integer strings so malformed business envelopes are still rejected.
static NSNumber *AJAPIResponseBusinessCode(id value) {
    if ([value isKindOfClass:NSNumber.class]) {
        return value;
    }
    if (![value isKindOfClass:NSString.class]) {
        return nil;
    }

    NSString *string = [(NSString *)value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (string.length == 0) {
        return nil;
    }

    NSScanner *scanner = [NSScanner scannerWithString:string];
    long long integerValue = 0;
    if (![scanner scanLongLong:&integerValue] || !scanner.isAtEnd) {
        return nil;
    }
    return @(integerValue);
}

@interface AJAPIBusinessError ()
@property (nonatomic, assign, readwrite) NSInteger HTTPStatusCode;
@property (nonatomic, strong, readwrite, nullable) NSNumber *businessCode;
@property (nonatomic, copy, readwrite, nullable) NSString *message;
@property (nonatomic, strong, readwrite, nullable) AJHTTPResponse *HTTPResponse;
@property (nonatomic, strong, readwrite, nullable) id rawValue;
@property (nonatomic, strong, readwrite, nullable) NSError *underlyingError;
@property (nonatomic, assign, readwrite) AJHajiMeBusinessErrorCode code;
@end

@implementation AJAPIBusinessError

- (instancetype)initWithCode:(AJHajiMeBusinessErrorCode)code
              HTTPStatusCode:(NSInteger)HTTPStatusCode
                businessCode:(NSNumber *)businessCode
                      message:(NSString *)message
                HTTPResponse:(AJHTTPResponse *)HTTPResponse
                    rawValue:(id)rawValue
             underlyingError:(NSError *)underlyingError {
    self = [super init];
    if (self) {
        _code = code;
        _HTTPStatusCode = HTTPStatusCode;
        _businessCode = [businessCode copy];
        _message = [message copy];
        _HTTPResponse = HTTPResponse;
        _rawValue = rawValue;
        _underlyingError = underlyingError;
    }
    return self;
}

- (NSError *)asNSError {
    NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
    NSString *description = self.message;
    if (description.length == 0) {
        description = self.code == AJHajiMeBusinessErrorCodeBusinessFailure ? @"The business request failed." : @"The business response was invalid.";
    }
    userInfo[NSLocalizedDescriptionKey] = description;
    if (self.HTTPResponse) userInfo[AJNetworkErrorHTTPResponseKey] = self.HTTPResponse;
    if (self.underlyingError) userInfo[AJNetworkErrorUnderlyingErrorKey] = self.underlyingError;
    if (self.rawValue) userInfo[@"AJHajiMeRawValue"] = self.rawValue;
    if (self.businessCode) userInfo[@"AJHajiMeBusinessCode"] = self.businessCode;
    return [NSError errorWithDomain:AJHajiMeBusinessErrorDomain code:self.code userInfo:userInfo];
}

- (id)copyWithZone:(NSZone *)zone {
    return [[AJAPIBusinessError allocWithZone:zone] initWithCode:self.code
                                                     HTTPStatusCode:self.HTTPStatusCode
                                                       businessCode:self.businessCode
                                                             message:self.message
                                                       HTTPResponse:self.HTTPResponse
                                                           rawValue:self.rawValue
                                                    underlyingError:self.underlyingError];
}

@end

@implementation AJAPIResponseValidator

- (BOOL)validateValue:(id)value
       HTTPResponse:(AJHTTPResponse *)HTTPResponse
       successCodes:(NSSet<NSNumber *> *)successCodes
            response:(AJAPIBusinessResponse **)response
               error:(NSError **)error {
    NSInteger statusCode = HTTPResponse.statusCode;
    if ((statusCode < 200 || statusCode >= 300) &&  statusCode != 0) {
        AJAPIBusinessError *businessError = [[AJAPIBusinessError alloc] initWithCode:AJHajiMeBusinessErrorCodeInvalidHTTPStatus
                                                                              HTTPStatusCode:statusCode
                                                                                businessCode:nil
                                                                                      message:@"The HTTP response was not successful."
                                                                                HTTPResponse:HTTPResponse
                                                                                    rawValue:value
                                                                             underlyingError:nil];
        if (error) *error = businessError.asNSError;
        return NO;
    }
    if (![value isKindOfClass:NSDictionary.class]) {
        AJAPIBusinessError *businessError = [[AJAPIBusinessError alloc] initWithCode:AJHajiMeBusinessErrorCodeInvalidEnvelope
                                                                              HTTPStatusCode:statusCode
                                                                                businessCode:nil
                                                                                      message:@"The business response envelope is not a dictionary."
                                                                                HTTPResponse:HTTPResponse
                                                                                    rawValue:value
                                                                             underlyingError:nil];
        if (error) *error = businessError.asNSError;
        return NO;
    }
    NSDictionary *envelope = value;
    NSNumber *businessCode = AJAPIResponseBusinessCode(envelope[@"code"]);
    if (!businessCode) {
        AJAPIBusinessError *businessError = [[AJAPIBusinessError alloc] initWithCode:AJHajiMeBusinessErrorCodeInvalidEnvelope
                                                                              HTTPStatusCode:statusCode
                                                                                businessCode:nil
                                                                                      message:@"The business response code is missing or invalid."
                                                                                HTTPResponse:HTTPResponse
                                                                                    rawValue:value
                                                                             underlyingError:nil];
        if (error) *error = businessError.asNSError;
        return NO;
    }
    id messageValue = envelope[@"msg"] ?: envelope[@"message"];
    NSString *message = [messageValue isKindOfClass:NSString.class] ? messageValue : nil;
    BOOL success = [successCodes containsObject:businessCode];
    AJAPIBusinessResponse *businessResponse = [[AJAPIBusinessResponse alloc] initWithHTTPResponse:HTTPResponse
                                                                                           businessCode:businessCode
                                                                                                   data:envelope[@"data"]
                                                                                                message:message
                                                                                            rawEnvelope:envelope
                                                                                                success:success];
    if (response) *response = businessResponse;
    if (!success) {
        AJAPIBusinessError *businessError = [[AJAPIBusinessError alloc] initWithCode:AJHajiMeBusinessErrorCodeBusinessFailure
                                                                              HTTPStatusCode:statusCode
                                                                                businessCode:businessCode
                                                                                      message:message
                                                                                HTTPResponse:HTTPResponse
                                                                                    rawValue:value
                                                                             underlyingError:nil];
        if (error) *error = businessError.asNSError;
        return NO;
    }
    return YES;
}

@end
