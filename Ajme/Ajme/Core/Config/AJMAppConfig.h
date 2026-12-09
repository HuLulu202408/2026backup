//
//  AJMAppConfig
    

#import <Foundation/Foundation.h>
#import <AJNetConf/AJNetConfBase.h>
NS_ASSUME_NONNULL_BEGIN

@interface AJMAppConfig : NSObject
@property (nonatomic, assign, readonly) AJEnvType environment;
@property (nonatomic, copy, readonly, nullable) NSString *baseURL;
@property (nonatomic, copy, readonly) NSString *baiduMapAppKey;
@property (nonatomic, copy, readonly) NSString *wxAppid;
@property (nonatomic, copy, readonly) NSString *yunXinAppKey;
@property (nonatomic, copy, readonly) NSString *apnsCerName;
@property (nonatomic, copy, readonly) NSString *voIPCerName;
@property (nonatomic, copy, readonly) NSString *umAppKey;
@property (nonatomic, copy, readonly) NSString *wxAppSecret;
@property (nonatomic, copy, readonly) NSString *wxUniversalLink;
@property (nonatomic, copy, readonly) NSString *iMappScheme;
@property (nonatomic, copy, readonly) NSString *beianUrl;
@property (nonatomic, copy, readonly) NSArray <NSString *> * appstoreUrlList;
@property (nonatomic, copy, readonly) NSString *appProtocolRoot;



+ (AJMAppConfig *)sharedConf;

- (NSString *)agreementH5Url:(AJAgreePage)page;
- (NSString *)agreementH5UrlWithPage:(AJAgreePage)page;
- (NSString *)protocolH5Url:(AJProtocolPage)page;
- (NSString *)protocolH5UrlWithPage:(AJProtocolPage)page;

@end

NS_ASSUME_NONNULL_END
