/* WebDownload's private side, for WebView. */
#import "GSWebDownload.h"

@interface WebDownload (GSInternal)
- (id)_initWithDownload:(void *)download webView:(WebView *)webView;
- (void)_setDestinationPath:(NSString *)path;
- (void)_setSuggestedFilename:(NSString *)name;
- (void)_updateLengths;
- (void)_setFinished;
- (void)_setFailed;
- (void)_forgetWebView;
@end
