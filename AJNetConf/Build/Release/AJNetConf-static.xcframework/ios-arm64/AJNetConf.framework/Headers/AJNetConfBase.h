//
//  AJNetConfBase.h
//  AJNetConf
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJEnvType) {
    AJEnvTypeDebug = 0,
    AJEnvTypeRelease = 1,
};

typedef NS_ENUM(NSInteger, AJAgreePage) {
    AJAgreePageNone = 0,
    AJAgreePageOrder,
    AJAgreePageSafe,
    AJAgreePageNospuser,
    AJAgreePageRule,
};

typedef NS_ENUM(NSInteger, AJProtocolPage) {
    AJProtocolPageServices = 0,
    AJProtocolPagePrivacy,
    AJProtocolPageCancellation,
    AJProtocolPageUnkonw,
};

@protocol AJNetConfDelegate <NSObject>

- (NSString *)getAppScheme;

@end

@interface AJNetConfBase : NSObject

@property (nonatomic, weak, nullable) id<AJNetConfDelegate> delegate;
@property (nonatomic, copy, readonly, nullable) NSString *baseurl;
@property (nonatomic, copy, readonly, nullable) NSString *domain;
@property (nonatomic, copy, readonly) NSString *baiduMapAppKey;
@property (nonatomic, copy, readonly) NSString *wxAppid;
@property (nonatomic, copy, readonly) NSString *yunXinAppKey;
@property (nonatomic, copy, readonly) NSString *apnsCerName;
@property (nonatomic, copy, readonly) NSString *voIPCerName;
@property (nonatomic, copy, readonly) NSString *umAppKey;
@property (nonatomic, copy, readonly) NSString *wxAppSecret;
@property (nonatomic, copy, readonly) NSString *getWxUniversalLink;
@property (nonatomic, copy, readonly) NSString *appScheme;

+ (instancetype)confInitWithEnv:(AJEnvType)env
                         suffix:(nullable NSString *)suffix;

- (NSString *)beianUrl;
- (NSArray<NSString *> *)appstoreUrlList:(NSString *)appid;
- (NSArray<NSString *> *)appstoreUrlListWithAppid:(NSString *)appid;



- (NSString *)getProtocolRoot;
- (NSString *)agreementH5Url:(AJAgreePage)page;
- (NSString *)agreementH5UrlWithPage:(AJAgreePage)page;
- (NSString *)protocolH5Url:(AJProtocolPage)page;
- (NSString *)protocolH5UrlWithPage:(AJProtocolPage)page;

@end

NS_ASSUME_NONNULL_END

