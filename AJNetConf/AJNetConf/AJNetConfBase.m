//
//  AJNetConfBase.m
//  AJNetConf
//

#import "AJNetConfBase.h"
#import "AJNetConfConstant.h"

@interface AJNetConfBase ()

@property (nonatomic, assign) AJEnvType env;
@property (nonatomic, copy, nullable) NSString *suffix;

@end

@implementation AJNetConfBase

+ (instancetype)confInitWithEnv:(AJEnvType)env suffix:(NSString *)suffix {
    AJNetConfBase *base = [[self alloc] init];
    base.env = env;
    base.suffix = suffix;
    return base;
}

- (NSString *)baiduMapAppKey {
    return [AJNetConfConstant baiduAppKey];
}

- (NSString *)wxAppid {
    return [AJNetConfConstant wxAppid];
}

- (NSString *)yunXinAppKey {
    return [AJNetConfConstant yunXinAppKey];
}

- (NSString *)apnsCerName {
    return self.env == AJEnvTypeDebug ? [AJNetConfConstant apnsCerNameDebug] : [AJNetConfConstant apnsCerNameRelease];
}

- (NSString *)voIPCerName {
    return self.env == AJEnvTypeDebug ? [AJNetConfConstant voIPCerNameDebug] : [AJNetConfConstant voIPCerNameRelease];
}

- (NSString *)umAppKey {
    return self.env == AJEnvTypeDebug ? [AJNetConfConstant umAppKeyDebug] : [AJNetConfConstant umAppKeyRelease];
}

- (NSString *)wxAppSecret {
    return [AJNetConfConstant wxAppSecret];
}

- (NSString *)getWxUniversalLink {
    return [AJNetConfConstant wxUniversalLink];
}

- (NSString *)appScheme {
    return [self.delegate getAppScheme] ?: @"";
}

- (NSString *)beianUrl {
    return @"https://beian.miit.gov.cn/";
}

- (NSArray<NSString *> *)appstoreUrlList:(NSString *)appid {
    NSString *url1 = [NSString stringWithFormat:@"https://apps.apple.com/app/id%@?action=write-review", appid];
    NSString *url2 = [NSString stringWithFormat:@"itms-apps://itunes.apple.com/app/id%@?action=write-review", appid];
    // Keep the ordering used by HJNetConf: App Store URL first, HTTPS URL second.
    return @[url2, url1];
}

- (NSArray<NSString *> *)appstoreUrlListWithAppid:(NSString *)appid {
    return [self appstoreUrlList:appid];
}

- (NSString *)baseurl {
    NSString *url = [AJNetConfConstant domainWithEnv:self.env];
    NSString *suffix = [self.suffix stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (suffix.length == 0) {
        return url;
    }
    return [NSString stringWithFormat:@"%@/%@/", url, suffix];
}

- (NSString *)domain {
    return [AJNetConfConstant domainWithEnv:self.env];
}

- (NSString *)getProtocolRoot {
    return [NSString stringWithFormat:@"%@%@", [AJNetConfConstant domainWithEnv:self.env], [AJNetConfConstant protocolRoot]];
}

- (NSString *)agreementH5Url:(AJAgreePage)page {
    return [self agreementH5UrlWithPage:page];
}

- (NSString *)agreementH5UrlWithPage:(AJAgreePage)page {
    return [NSString stringWithFormat:@"%@%@", [AJNetConfConstant domainWithEnv:self.env], [AJNetConfConstant agreementPage:page]];
}

- (NSString *)protocolH5Url:(AJProtocolPage)page {
    return [self protocolH5UrlWithPage:page];
}

- (NSString *)protocolH5UrlWithPage:(AJProtocolPage)page {
    return [NSString stringWithFormat:@"%@%@", [AJNetConfConstant domainWithEnv:self.env], [AJNetConfConstant protocolPage:page]];
}

@end

