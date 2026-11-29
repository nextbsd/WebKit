/* WebDownload — a file a WebView is downloading.
 *
 * A download starts when a link or a page leads to a file WebKit does not
 * display itself: an attachment, or a type it cannot show (a disk image, an
 * archive). WebView saves it in the user's Downloads folder unless its download
 * delegate chooses another place, and tells the delegate how it goes (see
 * WebDownloadDelegate in WebView.h).
 */
#import <Foundation/Foundation.h>

@class WebView;

@interface WebDownload : NSObject
{
    void *_download;          /* WebKitDownload*, referenced while it runs */
    WebView *_webView;        /* unretained: the view that started it */
    NSURL *_URL;
    NSString *_suggestedFilename;
    NSString *_destinationPath;
    unsigned long long _receivedLength;
    long long _expectedLength;
    BOOL _finished;
    BOOL _failed;
}

/* The view that started it; nil once that view is gone. */
- (WebView *)webView;
/* Where the file comes from. */
- (NSURL *)URL;
/* The name the server suggested. */
- (NSString *)suggestedFilename;
/* Where it is being saved; nil until a destination has been chosen. */
- (NSString *)destinationPath;
/* Bytes received so far, and the expected length (-1 when the server
 * did not say). */
- (unsigned long long)receivedLength;
- (long long)expectedLength;
/* 0.0 to 1.0. */
- (double)estimatedProgress;
- (BOOL)isFinished;
- (BOOL)isFailed;
/* Stop it. The delegate is told it failed, with a cancelled error. */
- (void)cancel;

@end
