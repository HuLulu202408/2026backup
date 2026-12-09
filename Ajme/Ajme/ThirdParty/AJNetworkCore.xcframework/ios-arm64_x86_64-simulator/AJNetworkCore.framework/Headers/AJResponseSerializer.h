#import <Foundation/Foundation.h>

@class AJHTTPResponse;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJResponseSerializationType) {
    AJResponseSerializationTypeData = 0,
    AJResponseSerializationTypeJSON,
    AJResponseSerializationTypeString,
    AJResponseSerializationTypeNumber,
    AJResponseSerializationTypeBoolean,
    AJResponseSerializationTypeFileURL,
};

@protocol AJResponseSerializing <NSObject>

- (nullable id)serializeResponse:(AJHTTPResponse *)response
                            error:(NSError * _Nullable * _Nullable)error;

@end

@interface AJDefaultResponseSerializer : NSObject <AJResponseSerializing>

@property (nonatomic, assign, readonly) AJResponseSerializationType type;
@property (nonatomic, assign, readonly) BOOL allowsEmptyResponse;

- (instancetype)initWithType:(AJResponseSerializationType)type
         allowsEmptyResponse:(BOOL)allowsEmptyResponse;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
