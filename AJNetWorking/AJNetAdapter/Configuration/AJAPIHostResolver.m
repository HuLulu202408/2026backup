#import "AJAPIHostResolver.h"

@interface AJAPIHostResolver ()
@property (nonatomic, copy, readwrite) NSURL *baseURL;
@end

@implementation AJAPIHostResolver

- (instancetype)initWithBaseURL:(NSURL *)baseURL {
    self = [super init];
    if (self) _baseURL = [baseURL copy];
    return self;
}

@end
