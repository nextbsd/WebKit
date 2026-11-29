#import "GSWebDownloadInternal.h"

#include <wpe/webkit.h>

#define DOWNLOAD ((WebKitDownload *)_download)

@implementation WebDownload

- (id)_initWithDownload:(void *)download webView:(WebView *)webView
{
    self = [super init];
    if (!self)
        return nil;
    _download = g_object_ref((WebKitDownload *)download);
    _webView = webView;
    _expectedLength = -1;

    WebKitURIRequest *request = webkit_download_get_request(DOWNLOAD);
    const char *uri = request ? webkit_uri_request_get_uri(request) : NULL;
    if (uri)
        _URL = [[NSURL alloc] initWithString:[NSString stringWithUTF8String:uri]];
    return self;
}

- (void)dealloc
{
    if (_download)
        g_object_unref(DOWNLOAD);
    [_URL release];
    [_suggestedFilename release];
    [_destinationPath release];
    [super dealloc];
}

- (WebView *)webView              { return _webView; }
- (NSURL *)URL                    { return _URL; }
- (NSString *)suggestedFilename   { return _suggestedFilename; }
- (NSString *)destinationPath     { return _destinationPath; }
- (unsigned long long)receivedLength { return _receivedLength; }
- (long long)expectedLength       { return _expectedLength; }
- (BOOL)isFinished                { return _finished; }
- (BOOL)isFailed                  { return _failed; }

- (double)estimatedProgress
{
    return _download ? webkit_download_get_estimated_progress(DOWNLOAD) : 0.0;
}

- (void)cancel
{
    if (_download && !_finished && !_failed)
        webkit_download_cancel(DOWNLOAD);
}

/* ---- for WebView ---- */

- (void)_setDestinationPath:(NSString *)path
{
    [_destinationPath autorelease];
    _destinationPath = [path copy];
}

- (void)_setSuggestedFilename:(NSString *)name
{
    [_suggestedFilename autorelease];
    _suggestedFilename = [name copy];
}

- (void)_updateLengths
{
    _receivedLength = webkit_download_get_received_data_length(DOWNLOAD);
    WebKitURIResponse *response = webkit_download_get_response(DOWNLOAD);
    guint64 length = response ? webkit_uri_response_get_content_length(response) : 0;
    _expectedLength = length > 0 ? (long long)length : -1;
}

- (void)_setFinished
{
    [self _updateLengths];
    _finished = YES;
}

- (void)_setFailed
{
    _failed = YES;
}

- (void)_forgetWebView
{
    _webView = nil;
}

@end
