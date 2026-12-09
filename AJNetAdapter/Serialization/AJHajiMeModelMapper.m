#import "AJHajiMeModelMapper.h"

NSString * const AJHajiMeModelMappingErrorDomain = @"com.ajnetworking.hajime.mapping";

static NSError *AJHajiMeMappingError(NSString *description) {
    return [NSError errorWithDomain:AJHajiMeModelMappingErrorDomain code:1 userInfo:@{NSLocalizedDescriptionKey: description}];
}

@implementation AJHajiMeModelMapper

+ (BOOL)validateFoundationValue:(id)value allowNull:(BOOL)allowNull error:(NSError **)error {
    if (!value || value == [NSNull null]) {
        if (allowNull) return YES;
        if (error) *error = AJHajiMeMappingError(@"The value cannot be null.");
        return NO;
    }
    if ([value isKindOfClass:NSString.class] || [value isKindOfClass:NSNumber.class]) return YES;
    if ([value isKindOfClass:NSArray.class]) {
        for (id child in value) {
            if (![self validateFoundationValue:child allowNull:allowNull error:error]) return NO;
        }
        return YES;
    }
    if ([value isKindOfClass:NSDictionary.class]) {
        for (id key in value) {
            if (![key isKindOfClass:NSString.class]) {
                if (error) *error = AJHajiMeMappingError(@"Dictionary keys must be strings.");
                return NO;
            }
            if (![self validateFoundationValue:value[key] allowNull:allowNull error:error]) return NO;
        }
        return YES;
    }
    if (error) *error = AJHajiMeMappingError(@"The value is not a supported Foundation type.");
    return NO;
}

+ (NSString *)stringFromValue:(id)value error:(NSError **)error {
    if ([value isKindOfClass:NSString.class]) return value;
    if (error) *error = AJHajiMeMappingError(@"The value is not a string.");
    return nil;
}

+ (NSNumber *)numberFromValue:(id)value error:(NSError **)error {
    if ([value isKindOfClass:NSNumber.class] && CFGetTypeID((__bridge CFTypeRef)value) != CFBooleanGetTypeID()) return value;
    if (error) *error = AJHajiMeMappingError(@"The value is not a number.");
    return nil;
}

+ (NSNumber *)booleanFromValue:(id)value error:(NSError **)error {
    if ([value isKindOfClass:NSNumber.class] && CFGetTypeID((__bridge CFTypeRef)value) == CFBooleanGetTypeID()) return value;
    if (error) *error = AJHajiMeMappingError(@"The value is not a Boolean.");
    return nil;
}

+ (NSDictionary *)dictionaryFromValue:(id)value error:(NSError **)error {
    if ([value isKindOfClass:NSDictionary.class]) return value;
    if (error) *error = AJHajiMeMappingError(@"The value is not a dictionary.");
    return nil;
}

+ (NSArray *)arrayFromValue:(id)value error:(NSError **)error {
    if ([value isKindOfClass:NSArray.class]) return value;
    if (error) *error = AJHajiMeMappingError(@"The value is not an array.");
    return nil;
}

@end
