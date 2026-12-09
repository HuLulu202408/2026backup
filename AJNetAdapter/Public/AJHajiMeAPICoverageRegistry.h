#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJHajiMeAPICoverageStatus) {
    AJHajiMeAPICoverageStatusNotStarted = 0,
    AJHajiMeAPICoverageStatusImplemented,
    AJHajiMeAPICoverageStatusTested,
    AJHajiMeAPICoverageStatusDeferred,
};

/// Stage 4 registry for the 103 source records. It is deliberately not a claim of API implementation.
@interface AJHajiMeAPICoverageRecord : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSString *recordIdentifier;
@property (nonatomic, assign, readonly) AJHajiMeAPICoverageStatus status;
@property (nonatomic, copy, readonly) NSString *evidenceReference;

- (instancetype)initWithRecordIdentifier:(NSString *)recordIdentifier
                                   status:(AJHajiMeAPICoverageStatus)status
                        evidenceReference:(NSString *)evidenceReference NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

@interface AJHajiMeAPICoverageRegistry : NSObject

+ (NSArray<AJHajiMeAPICoverageRecord *> *)allRecords;
+ (nullable AJHajiMeAPICoverageRecord *)recordForIdentifier:(NSString *)recordIdentifier;

@end

NS_ASSUME_NONNULL_END
