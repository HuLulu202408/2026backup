#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AJNetworkMetrics : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSString *requestIdentifier;
@property (nonatomic, strong, readonly) NSDate *startDate;
@property (nonatomic, assign, readonly) NSTimeInterval duration;
@property (nonatomic, assign, readonly) NSInteger statusCode;
@property (nonatomic, assign, readonly) int64_t bytesSent;
@property (nonatomic, assign, readonly) int64_t bytesReceived;
@property (nonatomic, copy, readonly, nullable) NSString *errorDomain;
@property (nonatomic, assign, readonly) NSInteger errorCode;

- (instancetype)initWithRequestIdentifier:(NSString *)requestIdentifier
                                 startDate:(NSDate *)startDate
                                  duration:(NSTimeInterval)duration
                                statusCode:(NSInteger)statusCode
                                 bytesSent:(int64_t)bytesSent
                              bytesReceived:(int64_t)bytesReceived
                               errorDomain:(nullable NSString *)errorDomain
                                 errorCode:(NSInteger)errorCode NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

@protocol AJNetworkMonitoring <NSObject>

- (void)recordMetrics:(AJNetworkMetrics *)metrics;

@end

NS_ASSUME_NONNULL_END
