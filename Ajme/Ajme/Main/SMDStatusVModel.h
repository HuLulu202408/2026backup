//
//  SMDStatusVModel
    

#import <Foundation/Foundation.h>

typedef enum : NSUInteger {
    kPageStatusLaunching,
    kPageStatusLaunched,
    kPageStatusNoNet,
} PageStatus;

NS_ASSUME_NONNULL_BEGIN

@interface SMDStatusVModel : NSObject

@property (nonatomic,assign)BOOL netRechable;
@property (nonatomic,strong)void(^didNetStatusUpdated)(BOOL netRechable);

+ (SMDStatusVModel *)defaultStatusModel;

- (void)netRechabilityMonitorStart;
@end

NS_ASSUME_NONNULL_END
