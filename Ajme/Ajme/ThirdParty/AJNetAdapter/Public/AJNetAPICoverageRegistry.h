#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJNetAPICoverageStatus) {
    AJAPICoverageStatusNotStarted = 0,
    AJAPICoverageStatusImplemented,
    AJAPICoverageStatusTested,
    AJAPICoverageStatusDeferred,
};

/// Stage 4 registry for the 103 source records. It is deliberately not a claim of API implementation.
@interface AJNetAPICoverageRecord : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSString *recordIdentifier;
@property (nonatomic, assign, readonly) AJNetAPICoverageStatus status;
@property (nonatomic, copy, readonly) NSString *evidenceReference;

- (instancetype)initWithRecordIdentifier:(NSString *)recordIdentifier
                                   status:(AJNetAPICoverageStatus)status
                        evidenceReference:(NSString *)evidenceReference NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

@interface AJNetAPICoverageRegistry : NSObject

+ (NSArray<AJNetAPICoverageRecord *> *)allRecords;
+ (nullable AJNetAPICoverageRecord *)recordForIdentifier:(NSString *)recordIdentifier;

@end

NS_ASSUME_NONNULL_END
