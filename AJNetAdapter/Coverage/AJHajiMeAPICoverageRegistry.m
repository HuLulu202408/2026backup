#import "AJHajiMeAPICoverageRegistry.h"

@interface AJHajiMeAPICoverageRecord ()
@property (nonatomic, copy, readwrite) NSString *recordIdentifier;
@property (nonatomic, assign, readwrite) AJHajiMeAPICoverageStatus status;
@property (nonatomic, copy, readwrite) NSString *evidenceReference;
@end

@implementation AJHajiMeAPICoverageRecord

- (instancetype)initWithRecordIdentifier:(NSString *)recordIdentifier
                                   status:(AJHajiMeAPICoverageStatus)status
                        evidenceReference:(NSString *)evidenceReference {
    self = [super init];
    if (self) {
        _recordIdentifier = [recordIdentifier copy];
        _status = status;
        _evidenceReference = [evidenceReference copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    return [[AJHajiMeAPICoverageRecord allocWithZone:zone] initWithRecordIdentifier:self.recordIdentifier status:self.status evidenceReference:self.evidenceReference];
}

@end

@implementation AJHajiMeAPICoverageRegistry

+ (NSArray<AJHajiMeAPICoverageRecord *> *)allRecords {
    static NSArray *records;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableArray *items = [NSMutableArray array];
        NSDictionary<NSString *, NSNumber *> *ranges = @{
            @"JR-U": @12, @"JR-O": @12, @"JR-P": @6, @"JR-C": @2,
            @"JR-M": @10, @"JR-S": @15, @"JR-B": @4, @"JR-X": @1,
            @"LEG-U": @7, @"LEG-H": @2, @"LEG-O": @3, @"LEG-W": @2,
            @"LEG-C": @3, @"LEG-S": @5, @"LEG-A": @5, @"LEG-M": @3,
            @"KIT-O": @11,
        };
        NSArray *prefixes = [ranges.allKeys sortedArrayUsingSelector:@selector(compare:)];
        for (NSString *prefix in prefixes) {
            NSUInteger count = ranges[prefix].unsignedIntegerValue;
            for (NSUInteger index = 1; index <= count; index++) {
                NSString *identifier = [NSString stringWithFormat:@"%@%02lu", prefix, (unsigned long)index];
                NSArray<NSString *> *testedAdapterRecords = @[
                    @"JR-U01", @"JR-U02", @"JR-U03", @"JR-U04", @"JR-U05", @"JR-U06",
                    @"JR-U07", @"JR-U08", @"JR-U09", @"JR-U10", @"JR-U11", @"JR-U12",
                    @"JR-O01", @"JR-O02", @"JR-O03", @"JR-O04", @"JR-O05", @"JR-O06",
                    @"JR-O07", @"JR-O08", @"JR-O09", @"JR-O10", @"JR-O11", @"JR-O12",
                    @"JR-P01", @"JR-P02", @"JR-P03", @"JR-P04", @"JR-P05", @"JR-P06",
                    @"JR-C01", @"JR-C02",
                    @"JR-M01", @"JR-M02", @"JR-M03", @"JR-M04", @"JR-M05", @"JR-M06", @"JR-M07", @"JR-M08", @"JR-M09", @"JR-M10",
                    @"JR-S01", @"JR-S02", @"JR-S03", @"JR-S04", @"JR-S05", @"JR-S06", @"JR-S07", @"JR-S08", @"JR-S09",
                    @"JR-S10", @"JR-S11", @"JR-S12", @"JR-S13", @"JR-S14", @"JR-S15",
                    @"JR-B01", @"JR-B02", @"JR-B03", @"JR-B04", @"JR-X01",
                    @"LEG-U01", @"LEG-U02", @"LEG-U03", @"LEG-U04", @"LEG-U05", @"LEG-U06", @"LEG-U07",
                    @"LEG-H01", @"LEG-H02",
                    @"LEG-W01", @"LEG-W02",
                    @"LEG-C01", @"LEG-C02", @"LEG-C03",
                    @"LEG-S01", @"LEG-S02", @"LEG-S03", @"LEG-S04", @"LEG-S05",
                    @"LEG-A01", @"LEG-A02", @"LEG-A03", @"LEG-A04", @"LEG-A05",
                    @"LEG-M01", @"LEG-M02", @"LEG-M03",
                    @"KIT-O01", @"KIT-O02", @"KIT-O03", @"KIT-O04", @"KIT-O05", @"KIT-O06",
                    @"LEG-O01", @"LEG-O02", @"LEG-O03", @"KIT-O07", @"KIT-O08", @"KIT-O09", @"KIT-O10", @"KIT-O11"
                ];
                AJHajiMeAPICoverageStatus status = [testedAdapterRecords containsObject:identifier] ? AJHajiMeAPICoverageStatusTested :
                    ([identifier isEqualToString:@"LEG-O01"] ? AJHajiMeAPICoverageStatusDeferred : AJHajiMeAPICoverageStatusNotStarted);
                AJHajiMeAPICoverageRecord *record = [[AJHajiMeAPICoverageRecord alloc] initWithRecordIdentifier:identifier
                                                                                                            status:status
                                                                                                 evidenceReference:@"PHASE1_API_INVENTORY_REPORT.md / API_TRACEABILITY_MATRIX.md"];
                [items addObject:record];
            }
        }
        records = [items copy];
    });
    return records;
}

+ (AJHajiMeAPICoverageRecord *)recordForIdentifier:(NSString *)recordIdentifier {
    for (AJHajiMeAPICoverageRecord *record in self.allRecords) {
        if ([record.recordIdentifier isEqualToString:recordIdentifier]) return record;
    }
    return nil;
}

@end
