/* WebView — a real WebKit web view for GNUstep.
 * Backed by WPE WebKit; frames arrive as shared-memory buffers and are
 * blitted into this NSView. */
#import <AppKit/AppKit.h>

@class WebView;
@class WebFrame;
@class WebPreferences;
@class WebBackForwardList;
@class WebDownload;

extern NSString * const WebViewProgressStartedNotification;
extern NSString * const WebViewProgressFinishedNotification;

/* Load errors. didFailLoadWithError: gets WebKitErrorDomain errors with
 * these codes (as in Apple's WebKit), NSURLErrorDomain's NSURLErrorCancelled
 * for a load that was stopped, and -1 for any other failure. A load
 * interrupted by a policy change became something else, usually a download:
 * nothing failed, so applications show no error for it. */
extern NSString * const WebKitErrorDomain;
enum {
    WebKitErrorFrameLoadInterruptedByPolicyChange = 102
};

@protocol WebFrameLoadDelegate <NSObject>
@optional
- (void)webView:(WebView *)sender didStartProvisionalLoadForFrame:(id)frame;
- (void)webView:(WebView *)sender didCommitLoadForFrame:(id)frame;
- (void)webView:(WebView *)sender didFinishLoadForFrame:(id)frame;
- (void)webView:(WebView *)sender didFailLoadWithError:(NSError *)error forFrame:(id)frame;
- (void)webView:(WebView *)sender didReceiveTitle:(NSString *)title forFrame:(id)frame;
- (void)webView:(WebView *)sender didChangeProgress:(double)progress;
/* The page changed its address without loading a new one: a fragment link,
 * or history.pushState/replaceState, as single-page sites such as GitHub
 * navigate. mainFrameURL is the new address. */
- (void)webView:(WebView *)sender didChangeLocationWithinPageForFrame:(id)frame;
@end

/* Sent when the page asks for a new window (window.open, target=_blank).
 * The application creates the view and the window that shows it. */
@protocol WebUIDelegate <NSObject>
@optional
- (WebView *)webView:(WebView *)sender createWebViewWithRequest:(NSURLRequest *)request;
- (void)webViewShow:(WebView *)sender;
/* The page in this view called window.close(). Close the window or tab that
 * shows it, as Apple's WebKit leaves to the application. */
- (void)webViewClose:(WebView *)sender;
/* A page asks for the camera and/or microphone (getUserMedia). Return YES
 * to let it have them; without this method the answer is no. Sharing the
 * screen (getDisplayMedia) isn't asked here: the window server asks the
 * user itself, with its own prompt, before anything is captured. */
- (BOOL)webView:(WebView *)sender shouldAllowMediaCaptureFromOrigin:(NSString *)origin
          audio:(BOOL)audio video:(BOOL)video;
@end

/* Downloads: a link or page that leads to a file WebKit does not display
 * itself (an attachment, a disk image, an archive) is downloaded instead.
 * Without a delegate it goes into the user's Downloads folder, under the name
 * the server suggests, numbered if that name is taken. */
@protocol WebDownloadDelegate <NSObject>
@optional
/* Where to save it; nil for the Downloads folder. */
- (NSString *)webView:(WebView *)sender destinationForDownload:(WebDownload *)download
    suggestedFilename:(NSString *)filename;
- (void)webView:(WebView *)sender downloadDidBegin:(WebDownload *)download;
- (void)webView:(WebView *)sender downloadDidChangeProgress:(WebDownload *)download;
- (void)webView:(WebView *)sender downloadDidFinish:(WebDownload *)download;
- (void)webView:(WebView *)sender download:(WebDownload *)download didFailWithError:(NSError *)error;
@end

@interface WebView : NSView
{
    void *_impl;   /* opaque: GSWebViewImpl* */
}

/* The main frame. WPE exposes no per-frame objects, so this is the only frame;
 * it is what frame-load delegates are passed. */
- (WebFrame *)mainFrame;

/* Navigation */
- (void)setMainFrameURL:(NSString *)urlString;
- (NSString *)mainFrameURL;
- (NSString *)mainFrameTitle;
- (void)loadHTMLString:(NSString *)html baseURL:(NSString *)baseURL;
- (void)reload:(id)sender;
- (void)stopLoading:(id)sender;
- (void)goBack:(id)sender;
- (void)goForward:(id)sender;
- (BOOL)canGoBack;
- (BOOL)canGoForward;
- (double)estimatedProgress;
- (BOOL)isLoading;

/* Classic WebKit spellings of the above, for applications written against
 * Apple's API. */
- (BOOL)goBack;
- (BOOL)goForward;
- (void)takeStringURLFrom:(id)sender;   /* target of a URL text field */

/* JavaScript */
- (void)evaluateJavaScript:(NSString *)script
         completionHandler:(void (^)(NSString *result, NSError *error))handler;

/* Current rendered frame, or nil if nothing has been painted yet.
 * Useful for snapshots and for tests. */
- (NSBitmapImageRep *)currentFrameImageRep;

/* Editing. The page and the AppKit pasteboard are kept in step: copy and cut
 * put the selection on the general pasteboard, and paste inserts what is on
 * it into the page. Menu items sending these to the first responder work
 * without the application doing anything. */
- (void)copy:(id)sender;
- (void)cut:(id)sender;
- (void)paste:(id)sender;
- (void)selectAll:(id)sender;
- (void)delete:(id)sender;
- (NSString *)selectedText;   /* empty when nothing is selected */

/* Text zoom */
- (void)makeTextLarger:(id)sender;
- (void)makeTextSmaller:(id)sender;
- (void)makeTextStandardSize:(id)sender;

/* Settings, shared by identifier. */
- (WebPreferences *)preferences;
- (void)setPreferences:(WebPreferences *)preferences;
- (void)setPreferencesIdentifier:(NSString *)identifier;
- (NSString *)preferencesIdentifier;

/* History */
- (WebBackForwardList *)backForwardList;
- (void)setMaintainsBackForwardList:(BOOL)flag;

/* Accepted for source compatibility; WPE has no view groups. */
- (void)setGroupName:(NSString *)groupName;
- (NSString *)groupName;

/* Delegates */
- (void)setFrameLoadDelegate:(id)delegate;   /* WebFrameLoadDelegate */
- (id)frameLoadDelegate;
- (void)setUIDelegate:(id)delegate;          /* WebUIDelegate */
- (id)uiDelegate;
- (void)setDownloadDelegate:(id)delegate;    /* WebDownloadDelegate */
- (id)downloadDelegate;

@end
