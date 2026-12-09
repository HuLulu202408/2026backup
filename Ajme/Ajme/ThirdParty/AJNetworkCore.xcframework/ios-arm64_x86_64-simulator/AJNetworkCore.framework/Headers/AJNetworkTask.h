#import <Foundation/Foundation.h>

@class AJHTTPResponse;

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJNetworkCompletion)(AJHTTPResponse * _Nullable response,
                                    id _Nullable value,
                                    NSError * _Nullable error);
typedef void (^AJNetworkProgressHandler)(NSProgress *progress);

typedef NS_ENUM(NSInteger, AJNetworkTaskState) {
    AJNetworkTaskStateSuspended = 0,
    AJNetworkTaskStateRunning,
    AJNetworkTaskStateCancelling,
    AJNetworkTaskStateCompleted,
};

@interface AJNetworkTask : NSObject

@property (nonatomic, copy, readonly) NSString *requestIdentifier;
@property (nonatomic, assign, readonly) NSUInteger taskIdentifier;
@property (nonatomic, assign, readonly) AJNetworkTaskState state;

- (void)cancel;
- (void)suspend;
- (void)resume;

- (void)setUploadProgressHandler:(nullable AJNetworkProgressHandler)handler;
- (void)setDownloadProgressHandler:(nullable AJNetworkProgressHandler)handler;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
