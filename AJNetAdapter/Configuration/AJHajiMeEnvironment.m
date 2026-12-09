#import "AJHajiMeEnvironment.h"

@interface AJHajiMeEnvironmentSnapshot ()
@property (nonatomic, assign, readwrite) AJHajiMeEnvironment environment;
@property (nonatomic, copy, readwrite) NSURL *customerBaseURL;
@property (nonatomic, copy, readwrite) NSURL *rootBaseURL;
@property (nonatomic, assign, readwrite, getter=isProductionLike) BOOL productionLike;
@end

@implementation AJHajiMeEnvironmentSnapshot

+ (instancetype)snapshotForEnvironment:(AJHajiMeEnvironment)environment {
    NSString *host = environment == AJHajiMeEnvironmentDebug ? @"ww.aijfeng.com" : @"www.aijfeng.com";
    NSURL *baseURL = [NSURL URLWithString:[NSString stringWithFormat:@"https://%@", host]];
    return [[self alloc] initWithEnvironment:environment customerBaseURL:baseURL rootBaseURL:baseURL];
}

- (instancetype)initWithEnvironment:(AJHajiMeEnvironment)environment
                    customerBaseURL:(NSURL *)customerBaseURL
                         rootBaseURL:(NSURL *)rootBaseURL {
    self = [super init];
    if (self) {
        _environment = environment;
        _customerBaseURL = [customerBaseURL copy];
        _rootBaseURL = [rootBaseURL copy];
        _productionLike = environment != AJHajiMeEnvironmentDebug;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    return [[AJHajiMeEnvironmentSnapshot allocWithZone:zone] initWithEnvironment:self.environment
                                                                customerBaseURL:self.customerBaseURL
                                                                     rootBaseURL:self.rootBaseURL];
}

@end
