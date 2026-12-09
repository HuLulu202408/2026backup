//
//  AJNetConfConstant.h
//  AJNetConf
//

#import <Foundation/Foundation.h>

#import "../AJNetConfBase.h"

NS_ASSUME_NONNULL_BEGIN

@interface AJNetConfConstant : NSObject

+ (NSString *)baiduAppKey;
+ (NSString *)wxUniversalLink;
+ (NSString *)yunXinAppKey;
+ (NSString *)apnsCerNameDebug;
+ (NSString *)apnsCerNameRelease;
+ (NSString *)voIPCerNameDebug;
+ (NSString *)voIPCerNameRelease;
+ (NSString *)umAppKeyDebug;
+ (NSString *)umAppKeyRelease;
+ (NSString *)domainWithEnv:(AJEnvType)env;
+ (NSString *)wxAppSecret;
+ (NSString *)wxAppid;
+ (NSString *)protocolRoot;
+ (NSString *)protocolPage:(AJProtocolPage)page;
+ (NSString *)agreementPage:(AJAgreePage)page;

@end

NS_ASSUME_NONNULL_END

