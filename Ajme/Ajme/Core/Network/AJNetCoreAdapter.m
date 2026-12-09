//
//  AJNetCoreAdapter
    

#import "AJNetCoreAdapter.h"
#import <Security/Security.h>
#import "AJMNetCoreProvider.h"


static NSString * const AJMTokenStoreDefaultService = @"com.ajme.authentication";
static NSString * const AJMTokenStoreAccessTokenAccount = @"access-token";
static NSString * const AJMTokenStoreRefreshTokenAccount = @"refresh-token";
static NSString * const AJMTokenStoreDeviceFingerprintAccount = @"device-fingerprint";
static NSString * const AJMTokenStoreLegacyAccessTokenKey = @"HajiMeToken";
static NSString * const AJMTokenStoreLegacyRefreshTokenKey = @"HajiMeRefreshToken";

@interface AJNetCoreAdapter ()

@property (nonatomic,strong) AJAPIAuthTokeEntity *tokenStore;
@property (nonatomic,strong) AJMNetCoreProvider  *provider;
@property (nonatomic, strong, readwrite) AJNetAuthMoudelService *authentication;
@property (nonatomic, strong, readwrite) AJNetUserMoudelService *userMoudelAPIs;
@property (nonatomic, strong, readwrite) AJNetOrderMoudelService *orderMoudelAPIS;
@property (nonatomic, strong, readwrite) AJNetCouponMoudelService *couponAPIS;
@property (nonatomic, strong, readwrite) AJNetSettingsMoudelService *configAPISService;
@property (nonatomic, strong, readwrite) AJNetMessageMoudelService *messageMoudelAPIs;
@property (nonatomic, strong, readwrite) AJNetMapMoudelService *mapMoudelAPIs;
@property (nonatomic, strong, readwrite) AJNetSafetyMediaService *safetyMediaAPIs;
@property (nonatomic, strong, readwrite) AJNetSafetyContactService *safetyContactAPIs;
@property (nonatomic, strong, readwrite) AJNetComplaintService *complaintAPIs;
@property (nonatomic, strong, readwrite) AJNetWalletMoudelService *walletAPIs;
@property (nonatomic, strong, readwrite) AJNetBlacklistMoudelService *blacklistAPIs;
@property (nonatomic, strong, readwrite) AJNetDiagnosticsService *diagnosticsAPIs;
@property (nonatomic, strong, readwrite) AJAPIRequestFactory *requestFactory;
@property (nonatomic, strong, readwrite) AJAPIResponseValidator *responseValidator;
@property (nonatomic,strong) CoreAdapterInitErrorHandler initialErrorHandler;
@property (nonatomic, strong, readwrite) AJNetStatusMonitor *netStatusMonitor;

@end

@implementation AJNetCoreAdapter

static AJNetCoreAdapter *_instance;

+ (AJNetCoreAdapter *)singleAdapter{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [AJNetCoreAdapter new];
    });
    
    return _instance;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        _netStatusMonitor = [[AJNetStatusMonitor alloc]init];
        _tokenStore = [[AJAPIAuthTokeEntity alloc]initWithKeychainService:AJMTokenStoreDefaultService];
        _requestFactory = [AJAPIRequestFactory new];
        _responseValidator = [AJAPIResponseValidator new];
    }
    return self;
}


- (BOOL)activeProviderWithBaseURL:(NSURL *)baseURL
                          Failured:(CoreAdapterInitErrorHandler)failedHandler {
    AJMNetworkStackOptions *options =
        [AJMNetworkStackOptions defaultOptionsWithBaseURL:baseURL
                                                tokenStore:self.tokenStore];
    NSError *error = nil;
    _provider = [[AJMNetCoreProvider alloc] initWithOptions:options error:&error];
    if (error != nil) {
        if (failedHandler) {
            NSString *errMessage = [NSString stringWithFormat:@"provider initialization failed:%@", error.localizedDescription];
            failedHandler(errMessage);
        }
        return NO;
    }
    return YES;
}

- (BOOL)activeProviderWithConf:(AJMAppConfig *)config
                      Failured:(CoreAdapterInitErrorHandler)failedHandler {
    NSURL *baseURL = config.baseURL.length > 0
        ? [NSURL URLWithString:config.baseURL]
        : nil;
    return [self activeProviderWithBaseURL:baseURL Failured:failedHandler];
}

- (void)clearAuthentication {
    [self.tokenStore clearTokens];
}

- (AJNetAuthMoudelService *)authentication
{
    if (!_authentication) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _authentication = [[AJNetAuthMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _authentication;
}

- (AJNetUserMoudelService *)userMoudelAPIs{
 
    if (!_userMoudelAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        
        _userMoudelAPIs = [[AJNetUserMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _userMoudelAPIs;
}

- (AJNetOrderMoudelService *)orderMoudelAPIS
{
    if (!_orderMoudelAPIS)
    {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
     
        _orderMoudelAPIS = [[AJNetOrderMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _orderMoudelAPIS;
}

- (AJNetCouponMoudelService *)couponAPIS{
    if (!_couponAPIS) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _couponAPIS = [[AJNetCouponMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _couponAPIS;
}

- (AJNetSettingsMoudelService *)configAPISService{
    if (!_configAPISService) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _configAPISService = [[AJNetSettingsMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _configAPISService;
}

- (AJNetMessageMoudelService *)messageMoudelAPIs{
    if (!_messageMoudelAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _messageMoudelAPIs = [[AJNetMessageMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
        
    }
    return _messageMoudelAPIs;
}



- (AJNetMapMoudelService *)mapMoudelAPIs{
    if (!_mapMoudelAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _mapMoudelAPIs = [[AJNetMapMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _mapMoudelAPIs;
}

- (AJNetSafetyMediaService *)safetyMediaAPIs{
    if (!_safetyMediaAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _safetyMediaAPIs = [[AJNetSafetyMediaService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
        
    }
    return _safetyMediaAPIs;
}

- (AJNetSafetyContactService *)safetyContactAPIs{
    if (!_safetyContactAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _safetyContactAPIs = [[AJNetSafetyContactService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _safetyContactAPIs;
}

- (AJNetComplaintService *)complaintAPIs{
    if (!_complaintAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _complaintAPIs = [[AJNetComplaintService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _complaintAPIs;
}

- (AJNetWalletMoudelService *)walletAPIs{
    if (!_walletAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _walletAPIs = [[AJNetWalletMoudelService alloc]
    
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _walletAPIs;
}

- (AJNetBlacklistMoudelService *)blacklistAPIs{
    if (!_blacklistAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _blacklistAPIs = [[AJNetBlacklistMoudelService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _blacklistAPIs;
}

- (AJNetDiagnosticsService *)diagnosticsAPIs{
    if (!_diagnosticsAPIs) {
        if (_provider == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider requeried");
            }
            return nil;
        }
        
        id<AJAPIRequestPerforming> requestPerformer = _provider.client;
        if (requestPerformer == nil) {
            if (self.initialErrorHandler)
            {
                self.initialErrorHandler(@"provider.client requeried");
            }
            return nil;
        }
        _diagnosticsAPIs = [[AJNetDiagnosticsService alloc]
            initWithRequestPerformer:requestPerformer
                       requestFactory:_requestFactory
                   responseValidator:_responseValidator];
    }
    return _diagnosticsAPIs;
}

@end





@interface AJAPIAuthTokeEntity ()
@property (nonatomic, copy) NSString *service;
@property (nonatomic, strong) NSLock *lock;
@property (nonatomic, copy, readwrite, nullable) NSString *accessToken;
@property (nonatomic, copy, readwrite, nullable) NSString *refreshToken;
@property (nonatomic, copy, readwrite, nullable) NSString *deviceFingerprint;
@end

@implementation AJAPIAuthTokeEntity

- (instancetype)init {
    return [self initWithKeychainService:AJMTokenStoreDefaultService];
}

- (instancetype)initWithKeychainService:(NSString *)service
{
    NSString *trimmedService = [service stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmedService.length == 0) {
        return nil;
    }

    self = [super init];
    if (!self) {
        return nil;
    }

    _service = [trimmedService copy];
    _lock = [NSLock new];
    [self loadValuesAndMigrateLegacyTokens];
    return self;
}

- (void)loadValuesAndMigrateLegacyTokens {
    [self.lock lock];
    // This method already owns the lock. Use the ivars so the synchronized
    // getters do not try to acquire the same non-recursive lock again.
    _accessToken = [self keychainStringForAccount:AJMTokenStoreAccessTokenAccount];
    _refreshToken = [self keychainStringForAccount:AJMTokenStoreRefreshTokenAccount];
    _deviceFingerprint = [self keychainStringForAccount:AJMTokenStoreDeviceFingerprintAccount];

    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    NSString *legacyAccessToken = [defaults stringForKey:AJMTokenStoreLegacyAccessTokenKey];
    NSString *legacyRefreshToken = [defaults stringForKey:AJMTokenStoreLegacyRefreshTokenKey];
    BOOL migratedLegacyTokens = NO;
    if (_accessToken.length == 0 && legacyAccessToken.length > 0) {
        _accessToken = [legacyAccessToken copy];
        [self setKeychainString:_accessToken forAccount:AJMTokenStoreAccessTokenAccount];
        migratedLegacyTokens = YES;
    }
    if (_refreshToken.length == 0 && legacyRefreshToken.length > 0) {
        _refreshToken = [legacyRefreshToken copy];
        [self setKeychainString:_refreshToken forAccount:AJMTokenStoreRefreshTokenAccount];
        migratedLegacyTokens = YES;
    }
    if (migratedLegacyTokens) {
        [defaults removeObjectForKey:AJMTokenStoreLegacyAccessTokenKey];
        [defaults removeObjectForKey:AJMTokenStoreLegacyRefreshTokenKey];
    }

    if (_deviceFingerprint.length == 0) {
        _deviceFingerprint = [NSUUID UUID].UUIDString;
        [self setKeychainString:_deviceFingerprint forAccount:AJMTokenStoreDeviceFingerprintAccount];
    }
    [self.lock unlock];
}

- (void)saveAccessToken:(NSString *)accessToken refreshToken:(NSString *)refreshToken {
    [self.lock lock];
    if (accessToken.length > 0) {
        self.accessToken = [accessToken copy];
        [self setKeychainString:self.accessToken forAccount:AJMTokenStoreAccessTokenAccount];
    } else {
        self.accessToken = nil;
        [self deleteKeychainValueForAccount:AJMTokenStoreAccessTokenAccount];
    }
    // A nil refresh token means the server did not rotate it; preserve the
    // existing refresh token to match AJHajiMeMemoryTokenStore semantics.
    if (refreshToken != nil) {
        self.refreshToken = refreshToken.length > 0 ? [refreshToken copy] : nil;
        if (self.refreshToken.length > 0) {
            [self setKeychainString:self.refreshToken forAccount:AJMTokenStoreRefreshTokenAccount];
        } else {
            [self deleteKeychainValueForAccount:AJMTokenStoreRefreshTokenAccount];
        }
    }
    [self.lock unlock];
}

- (void)clearTokens {
    [self.lock lock];
    self.accessToken = nil;
    self.refreshToken = nil;
    [self deleteKeychainValueForAccount:AJMTokenStoreAccessTokenAccount];
    [self deleteKeychainValueForAccount:AJMTokenStoreRefreshTokenAccount];
    [self.lock unlock];
}

- (NSString *)accessToken {
    [self.lock lock];
    NSString *value = [_accessToken copy];
    [self.lock unlock];
    return value;
}

- (NSString *)refreshToken {
    [self.lock lock];
    NSString *value = [_refreshToken copy];
    [self.lock unlock];
    return value;
}

- (NSString *)deviceFingerprint {
    [self.lock lock];
    NSString *value = [_deviceFingerprint copy];
    [self.lock unlock];
    return value;
}

- (AJNetTokenSnapshot *)currentSnapshot {
    [self.lock lock];
    AJNetTokenSnapshot *snapshot = [[AJNetTokenSnapshot alloc]
        initWithAccessToken:_accessToken
               refreshToken:_refreshToken
          deviceFingerprint:_deviceFingerprint];
    [self.lock unlock];
    return snapshot;
}

- (nullable NSString *)keychainStringForAccount:(NSString *)account {
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: self.service,
        (__bridge id)kSecAttrAccount: account,
        (__bridge id)kSecReturnData: @YES,
        (__bridge id)kSecMatchLimit: (__bridge id)kSecMatchLimitOne,
    };
    CFTypeRef result = NULL;
    OSStatus status = SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);
    if (status != errSecSuccess || result == NULL) {
        if (result != NULL) CFRelease(result);
        return nil;
    }
    NSData *data = CFBridgingRelease(result);
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

- (void)setKeychainString:(NSString *)value forAccount:(NSString *)account {
    NSData *data = [value dataUsingEncoding:NSUTF8StringEncoding];
    if (data.length == 0) {
        return;
    }
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: self.service,
        (__bridge id)kSecAttrAccount: account,
    };
    NSDictionary *attributes = @{
        (__bridge id)kSecValueData: data,
        (__bridge id)kSecAttrAccessible: (__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
    };
    OSStatus status = SecItemUpdate((__bridge CFDictionaryRef)query,
                                    (__bridge CFDictionaryRef)attributes);
    if (status == errSecItemNotFound) {
        NSMutableDictionary *item = [query mutableCopy];
        [item addEntriesFromDictionary:attributes];
        SecItemAdd((__bridge CFDictionaryRef)item, NULL);
    }
}

- (void)deleteKeychainValueForAccount:(NSString *)account {
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: self.service,
        (__bridge id)kSecAttrAccount: account,
    };
    SecItemDelete((__bridge CFDictionaryRef)query);
}



@end
