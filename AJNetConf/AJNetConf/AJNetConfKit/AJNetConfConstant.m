//
//  AJNetConfConstant.m
//  AJNetConf
//

#import "AJNetConfConstant.h"

static NSString  * const bdAppKey = @"CQy2REno3cljPSEgYY66Tl0CEhQmGS61";
static NSString  * const universalLink = @"https://www.aijfeng.com/app/";
static NSString  * const yxAppKey = @"e7e2d21f0cbaf2702c5e0cb01168fc0f";
static NSString  * const apnsCerName_debug = @"hjm_customer_test";
static NSString  * const apnsCerName_release = @"hakime_customer";
static NSString  * const voIPCerName_debug = @"hakime_customer_voip_test";
static NSString  * const voIPCerName_release = @"hakime_customer_voip";
static NSString  * const umAppKey_debug = @"6a5df7d26f259537c7cd26c0";
static NSString  * const umAppKey_release = @"6a5dfa4a6f259537c7cd294a";
static NSString  * const domain_debug = @"https://ww.aijfeng.com";
static NSString  * const domain_release = @"https://www.aijfeng.com";
static NSString  * const wxAppSecret = @"2ae973eaf1770c62e9ecc3e60a0d7af2";
static NSString  * const wxAppid = @"wxbb49d56ffe98b3da";


@implementation AJNetConfConstant

+ (NSString *)baiduAppKey {
    return bdAppKey;
}

+ (NSString *)wxUniversalLink {
    return universalLink;
}

+ (NSString *)yunXinAppKey {
    return yxAppKey;
}

+ (NSString *)apnsCerNameDebug {
    return apnsCerName_debug;
}

+ (NSString *)apnsCerNameRelease {
    return apnsCerName_release;
}

+ (NSString *)voIPCerNameDebug {
    return voIPCerName_debug;
}

+ (NSString *)voIPCerNameRelease {
    return voIPCerName_release;
}

+ (NSString *)umAppKeyDebug {
    return umAppKey_debug;
}

+ (NSString *)umAppKeyRelease {
    return umAppKey_release;
}

+ (NSString *)domainWithEnv:(AJEnvType)env {
    return env == AJEnvTypeDebug ? domain_debug : domain_release;
}

+ (NSString *)wxAppSecret {
    return wxAppSecret;
}

+ (NSString *)wxAppid {
    return wxAppid;
}

+ (NSString *)protocolRoot {
    return @"/im/agree/?id=";
}

+ (NSString *)protocolPage:(AJProtocolPage)page {
    NSString *root = [NSString stringWithFormat:@"%@/index.html#/agreement/", [self protocolRoot]];
    NSString *path = nil;
    switch (page) {
        case AJProtocolPageServices:
            path = @"services";
            break;
        case AJProtocolPagePrivacy:
            path = @"privacy";
            break;
        case AJProtocolPageCancellation:
            path = @"cancellation";
            break;
        case AJProtocolPageUnkonw:
        default:
            break;
    }
    if (path.length == 0) {
        return root;
    }
    return [root stringByAppendingString:path];
}

+ (NSString *)agreementPage:(AJAgreePage)page {
    NSString *root = @"/im/agree/userSideAgreement.html";
    NSString *path = nil;
    switch (page) {
        case AJAgreePageOrder:
            path = @"?id=orderAgrUser";
            break;
        case AJAgreePageSafe:
            path = @"?id=safePenUser";
            break;
        case AJAgreePageNospuser:
            path = @"?id=NOSPUser";
            break;
        case AJAgreePageNone:
        case AJAgreePageRule:
        default:
            break;
    }
    if (path.length == 0) {
        return root;
    }
    return [root stringByAppendingString:path];
}

@end

