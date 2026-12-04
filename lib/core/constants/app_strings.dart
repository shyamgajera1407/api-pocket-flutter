/// Centralized user-facing strings (prepares for localization).
abstract final class AppStrings {
  // App
  static const String appName = 'API Pocket';

  // Request Builder - Top bar & actions
  static const String newRequestTitle = 'New Request';
  static const String resetRequest = 'Reset request';
  static const String historyTooltip = 'Request history';
  static const String send = 'Send';
  static const String sendRequest = 'Send Request';
  static const String sendRequestTooltip = 'Send request';
  static const String authEnabledBadge = 'Bearer';

  // URL bar & method selector
  static const String urlLabel = 'Request URL';
  static const String urlHint = 'https://api.example.com/v1/users';
  static const String selectMethodTooltip = 'Select HTTP method';
  static const String clearTextTooltip = 'Clear';

  // Tabs
  static const String headersTab = 'Headers';
  static const String bodyTab = 'Body';
  static const String authTab = 'Auth';

  // Headers editor
  static const String addHeader = 'Add header';
  static const String headerKeyHint = 'Header key';
  static const String headerValueHint = 'Value';
  static const String deleteHeaderTooltip = 'Remove header';
  static const String enableHeaderTooltip = 'Enable header';
  static const String noHeadersHint =
      'No custom headers yet. Tap "Add header" or pick a quick header above.';
  static const String quickHeadersLabel = 'Quick add';

  // Body editor
  static const String bodyHint = '{\n  "key": "value"\n}';
  static const String formatJson = 'Format';
  static const String clearBody = 'Clear';
  static const String bodyDisabledTitle = 'Body not used';
  static const String bodyDisabledHint =
      'GET and DELETE requests do not send a request body. Switch to POST or PUT to edit JSON.';
  static const String characterCountSuffix = 'chars';

  // Auth tab
  static const String attachTokenTitle = 'Attach saved access token as Bearer';
  static const String attachTokenSubtitle =
      'Injects Authorization: Bearer <token> from secure storage when sending.';
  static const String tokenAvailableInfo =
      'A saved access token is available in secure storage.';
  static const String noTokenSavedInfo =
      'No access token is saved yet. Add one in Settings to use Bearer auth.';
  static const String openSettings = 'Open Settings';

  // Validation errors
  static const String duplicateHeaderError = 'Duplicate header key.';
  static const String invalidJsonError = 'Request body must be valid JSON.';

  // Placeholder / navigation messages
  static const String responseViewerTitle = 'Response Viewer';
  static const String historyTitle = 'History';
  static const String settingsTitle = 'Settings';
  static const String placeholderRouteSubtitle = 'Placeholder route';

  // Response Viewer - Top bar & actions
  static const String responseTitle = 'Response';
  static const String backTooltip = 'Back';
  static const String retryRequest = 'Retry';
  static const String cancelRequest = 'Cancel Request';
  static const String sendingRequestMessage = 'Sending request...';
  static const String moreActionsTooltip = 'More options';
  static const String copyUrl = 'Copy URL';
  static const String copyUrlTooltip = 'Copy request URL';
  static const String copiedToClipboard = 'Copied to clipboard';

  // Response Viewer - Tabs
  static const String responseBodyTab = 'Body';
  static const String responseHeadersTab = 'Headers';
  static const String responseCookiesTab = 'Cookies';
  static const String responseInfoTab = 'Info';

  // Response Viewer - Body view
  static const String prettyMode = 'Pretty';
  static const String rawMode = 'Raw';
  static const String copyBody = 'Copy body';
  static const String emptyBodyTitle = 'Empty response body';
  static const String emptyBodySubtitle =
      'The server returned no response body.';
  static const String binaryBodyTitle = 'Binary response';
  static const String binaryBodySubtitle =
      'Binary content cannot be displayed as text.';
  static const String contentTypeLabel = 'Content-Type';
  static const String sizeLabel = 'Size';

  // Response Viewer - Headers view
  static const String copyAllHeaders = 'Copy all';
  static const String copyHeaderTooltip = 'Copy header';
  static const String emptyHeadersTitle = 'No response headers';
  static const String emptyHeadersSubtitle =
      'The server did not return any headers.';

  // Response Viewer - Cookies view
  static const String emptyCookiesTitle = 'No cookies';
  static const String emptyCookiesSubtitle =
      'No Set-Cookie headers were returned in this response.';
  static const String cookieDomainLabel = 'Domain';
  static const String cookiePathLabel = 'Path';
  static const String cookieExpiresLabel = 'Expires';
  static const String cookieSecureChip = 'Secure';
  static const String cookieHttpOnlyChip = 'HttpOnly';
  static const String showCookieValueTooltip = 'Show cookie value';
  static const String hideCookieValueTooltip = 'Hide cookie value';
  static const String copyCookieTooltip = 'Copy cookie value';

  // Response Viewer - Info view
  static const String infoUrlLabel = 'Request URL';
  static const String infoMethodLabel = 'HTTP Method';
  static const String infoStatusLabel = 'Status';
  static const String infoDurationLabel = 'Duration';
  static const String infoSizeLabel = 'Response Size';
  static const String infoContentTypeLabel = 'Content-Type';
  static const String infoReceivedAtLabel = 'Received At';
  static const String unknownValue = 'Unknown';

  // Response Viewer - Error & empty states
  static const String errorTitle = 'Request Failed';
  static const String cancelledTitle = 'Request Cancelled';
  static const String copyErrorDetails = 'Copy error details';
  static const String noResponseTitle = 'No response yet';
  static const String noResponseSubtitle =
      'Send a request from the Request Builder to inspect the response here.';

  // Home Screen
  static const String appSubtitle = 'Mobile API Tester';
  static const String welcomeBack = 'Welcome back!';
  static const String readyToTestApis = 'Ready to test your APIs?';
  static const String welcomeDescription =
      'Compose HTTP requests, inspect responses, and revisit recent API calls in one place.';
  static const String quickActionsTitle = 'Quick Actions';
  static const String newRequestDescription =
      'Create and send an HTTP request.';
  static const String requestHistoryTitle = 'Request History';
  static const String requestHistoryDescription =
      'View your previous API requests.';
  static const String httpMethodsTitle = 'HTTP Methods';
  static const String methodGetHint = 'Fetch data';
  static const String methodPostHint = 'Send data';
  static const String methodPutHint = 'Update data';
  static const String methodDeleteHint = 'Remove data';
  static const String recentRequestsTitle = 'Recent Requests';
  static const String seeAll = 'See All';
  static const String noRequestsYet = 'No requests yet';
  static const String noRequestsSubtitle =
      'Your recently sent API requests will appear here.';
  static const String createFirstRequest = 'Create your first request';
  static const String failedToLoadRecent = 'Unable to load recent requests.';
  static const String requestErrorBadge = 'Failed';
  static const String navHome = 'Home';
  static const String navHistory = 'History';
  static const String navSettings = 'Settings';

  // Request History Screen
  static const String historySubtitle = 'Your previous API requests';
  static const String clearHistoryTooltip = 'Clear history';
  static const String searchHistoryHint =
      'Search by URL, method, name, or status...';
  static const String filterAll = 'All';
  static const String todayLabel = 'Today';
  static const String yesterdayLabel = 'Yesterday';
  static const String reuseRequest = 'Reuse Request';
  static const String deleteRequest = 'Delete';
  static const String noHistoryYetTitle = 'No request history yet';
  static const String noHistoryYetDescription =
      'Your executed API requests will appear here.';
  static const String createNewRequest = 'Create New Request';
  static const String noMatchingHistoryTitle = 'No matching requests';
  static const String noMatchingHistoryDescription =
      'Try adjusting your search query or HTTP method filter.';
  static const String clearFilters = 'Clear Filters';
  static const String deleteItemTitle = 'Delete Request?';
  static const String deleteItemMessage =
      'This will remove this request from your local history.';
  static const String clearAllHistoryTitle = 'Clear All History?';
  static const String clearAllHistoryMessage =
      'This will permanently remove all saved request history.';
  static const String cancelAction = 'Cancel';
  static const String clearAction = 'Clear';
  static const String failedToLoadHistory = 'Failed to load request history.';
}
