#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJHajiMeEnvironment) {
    AJHajiMeEnvironmentDebug = 0,
    AJHajiMeEnvironmentUAT,
    AJHajiMeEnvironmentPreRelease,
    AJHajiMeEnvironmentProduction,
};

/// An immutable environment snapshot used by URL resolution and configuration.
@interface AJHajiMeEnvironmentSnapshot : NSObject <NSCopying>

@property (nonatomic, assign, readonly) AJHajiMeEnvironment environment;
@property (nonatomic, copy, readonly) NSURL *customerBaseURL;
@property (nonatomic, copy, readonly) NSURL *rootBaseURL;
@property (nonatomic, assign, readonly, getter=isProductionLike) BOOL productionLike;

+ (instancetype)snapshotForEnvironment:(AJHajiMeEnvironment)environment;
- (instancetype)initWithEnvironment:(AJHajiMeEnvironment)environment
                    customerBaseURL:(NSURL *)customerBaseURL
                         rootBaseURL:(NSURL *)rootBaseURL NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
