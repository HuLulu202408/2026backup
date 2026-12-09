//
//  AJMAppConfig
    

#import "AJMAppConfig.h"



@interface AJMAppConfig ()<AJNetConfDelegate>

@property (nonatomic,strong)AJNetConfBase *confBase;

@end

@implementation AJMAppConfig

static AJMAppConfig *_instance;
+ (AJMAppConfig *)sharedConf{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [AJMAppConfig new];
    });
    return _instance;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        AJEnvType environment = AJEnvTypeDebug;
#if DEBUG
        environment = AJEnvTypeDebug;
#else
        environment = AJEnvTypeRelease;
#endif

        _environment = environment;
        _confBase = [AJNetConfBase confInitWithEnv:environment suffix:@"player"];
        _confBase.delegate = self;
    }
    return self;
}

- (NSString *)baseURL{
    // `domain` is the host root. `baseurl` includes the configured suffix
    // (`player`) and would duplicate the complete paths carried by Services.
    return _confBase.domain;
}

- (NSString *)baiduMapAppKey{
    return _confBase.baiduMapAppKey;
}

- (NSString *)wxAppid{
    return _confBase.wxAppid;
}

- (NSString *)yunXinAppKey{
    return _confBase.yunXinAppKey;
}

- (NSString *)apnsCerName{
    return _confBase.appScheme;
}

- (NSString *)voIPCerName{
    return _confBase.voIPCerName;
}

- (NSString *)umAppKey{
    return _confBase.umAppKey;
}

- (NSString *)wxAppSecret{
    return _confBase.wxAppSecret;
}

- (NSString *)wxUniversalLink{
    return _confBase.getWxUniversalLink;
}

- (NSString *)iMappScheme{
    return _confBase.appScheme;
}

- (NSString *)agreementH5Url:(AJAgreePage)page{
    return [_confBase agreementH5Url:page];
}
- (NSString *)agreementH5UrlWithPage:(AJAgreePage)page{
    return [_confBase agreementH5UrlWithPage:page];
}
- (NSString *)protocolH5Url:(AJProtocolPage)page{
    return [_confBase protocolH5Url:page];
    
}
- (NSString *)protocolH5UrlWithPage:(AJProtocolPage)page{
    return [_confBase protocolH5UrlWithPage:page];
}

- (NSString *)getAppScheme{
    return  @"hajimeuser";
}
#if DEBUG
        NSString *appid = @"6761876310";
#else
        NSString *appid = @"6761876310";
#endif

- (NSArray<NSString *> *)appstoreUrlList{
    return [_confBase appstoreUrlListWithAppid:appid];
}

@end
