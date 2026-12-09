#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString * const AJHajiMeModelMappingErrorDomain;

/// Foundation-only mapping primitives used by business services.
@interface AJHajiMeModelMapper : NSObject

+ (BOOL)validateFoundationValue:(nullable id)value
                       allowNull:(BOOL)allowNull
                            error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSString *)stringFromValue:(id)value error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSNumber *)numberFromValue:(id)value error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSNumber *)booleanFromValue:(id)value error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSDictionary *)dictionaryFromValue:(id)value error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSArray *)arrayFromValue:(id)value error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
