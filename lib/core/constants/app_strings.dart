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
  static const String manualAuthOverrideInfo =
      'An enabled Authorization header in the Headers tab takes priority over the saved Bearer token.';
  static const String openSettings = 'Open Settings';

  // Validation errors
  static const String duplicateHeaderError = 'Duplicate header key.';
  static const String invalidJsonError = 'Request body must be valid JSON.';

  // Navigation & screen labels
  static const String historyTitle = 'History';
  static const String settingsTitle = 'Settings';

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
  static const String justNow = 'Just now';
  static const String minutesAgoSuffix = 'm ago';
  static const String hoursAgoSuffix = 'h ago';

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

  // Settings Screen
  static const String settingsSubtitle =
      'Customize your API Pocket experience.';
  static const String settingsOverviewSubtitle =
      'Theme, token security & local data';
  static const String appearanceSectionTitle = 'Appearance';
  static const String themeModeLabel = 'Theme';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String darkModeTitle = 'Dark Mode';
  static const String darkModeSubtitle =
      'Use a dark color palette across all screens.';
  static const String apiAuthSectionTitle = 'API Authentication';
  static const String apiTokenTitle = 'Bearer Access Token';
  static const String tokenConfiguredStatus = 'Configured in secure storage';
  static const String tokenNotConfiguredStatus = 'No access token saved';
  static const String tokenStatusProtected = 'Token Protected';
  static const String tokenStatusNone = 'No Token';
  static const String configuredBadge = 'Configured';
  static const String notConfiguredBadge = 'Not Set';
  static const String maskedTokenPreview = 'Bearer ••••••••••••';
  static const String addTokenAction = 'Add Token';
  static const String updateTokenAction = 'Update Token';
  static const String removeTokenAction = 'Remove Token';
  static const String viewAllTokensAction = 'View All Tokens';
  static const String viewAllTokensSubtitle =
      'Manage all saved API tokens, reveal values, or switch the active token.';
  static const String savedTokensTitle = 'Saved API Tokens';
  static const String savedTokensSubtitle = 'Stored encrypted on your device';
  static const String noTokensSavedTitle = 'No API tokens saved yet';
  static const String noTokensSavedDescription =
      'Add a titled Bearer token to reuse across requests without pasting secrets repeatedly.';
  static const String activeTokenBadge = 'Active';
  static const String setActiveTokenAction = 'Set Active';
  static const String tokenActivatedFeedback = 'Active API token updated.';
  static const String copyTokenTooltip = 'Copy token';
  static const String editTokenTooltip = 'Edit token';
  static const String deleteTokenTooltip = 'Delete token';
  static const String addTokenDialogTitle = 'Add API Token';
  static const String updateTokenDialogTitle = 'Update API Token';
  static const String tokenBottomSheetSubtitle =
      'Give your token a memorable title. It is stored only in encrypted secure storage.';
  static const String tokenTitleLabel = 'Token Title';
  static const String tokenTitleHint = 'e.g. Production API';
  static const String tokenTitleEmptyError = 'Please enter a token title.';
  static const String tokenInputLabel = 'Access Token';
  static const String tokenInputHint = 'Paste your Bearer token';
  static const String tokenEmptyError = 'Please enter a valid access token.';
  static const String tokenSavedFeedback = 'Access token saved securely.';
  static const String tokenUpdatedFeedback = 'Access token updated securely.';
  static const String tokenRemovedFeedback = 'Saved access token removed.';
  static const String showTokenTooltip = 'Show token';
  static const String hideTokenTooltip = 'Hide token';
  static const String saveAction = 'Save';
  static const String deleteTokenTitle = 'Remove API Token?';
  static const String deleteTokenMessage =
      'This will permanently remove the saved access token from secure storage. Requests will no longer attach it unless you save a new token.';
  static const String removeAction = 'Remove';
  static const String appPreferencesSectionTitle = 'App Preferences';
  static const String maskTokenHistoryTitle = 'Mask auth headers in history';
  static const String maskTokenHistorySubtitle =
      'Hide Authorization, API key, and Cookie header values when saving executed requests.';
  static const String requestTimeoutTitle = 'Request Timeout';
  static const String requestTimeoutSubtitle =
      'Maximum time to wait for a response before aborting.';
  static const String timeoutSecondsSuffix = 's';
  static const String clearRequestHistoryTitle = 'Clear Request History';
  static const String clearRequestHistorySubtitle =
      'Delete all saved local API requests. Saved access tokens are not affected.';
  static const String clearHistorySettingsMessage =
      'This will permanently delete all saved request history from local storage. Your saved API token will not be deleted.';
  static const String historyClearedFeedback = 'Request history cleared.';
  static const String resetPreferencesTitle = 'Reset App Preferences';
  static const String resetPreferencesSubtitle =
      'Restore theme and preference defaults without deleting tokens or history.';
  static const String resetPreferencesDialogTitle = 'Reset Preferences?';
  static const String resetPreferencesDialogMessage =
      'This will reset theme and preference settings back to defaults. Saved API tokens and request history will remain untouched.';
  static const String resetAction = 'Reset';
  static const String preferencesResetFeedback =
      'App preferences reset to defaults.';
  static const String aboutSectionTitle = 'About';
  static const String appVersionLabel = 'Version';
  static const String appVersionValue = '1.0.0';
  static const String appBuildNumber = '1';
  static const String appOpenSourceLabel = 'Open Source';
  static const String appOpenSourceDescription =
      'Open-source Flutter API tester built with Material 3.';
  static const String appPrivacyLabel = 'Privacy & Security';
  static const String appPrivacyDescription =
      'Requests stay on your device. Access tokens are stored only in encrypted platform secure storage.';
  static const String failedToLoadSettings = 'Failed to load settings.';

  // Settings - Setup & Usage Guide
  static const String appGuideSectionTitle = 'App Guide';
  static const String appGuideTileTitle = 'Setup & Usage Guide';
  static const String appGuideTileSubtitle =
      'Step-by-step walkthrough for tokens, requests, responses, and history.';
  static const String appGuidePageTitle = 'Setup & Usage Guide';
  static const String appGuidePageSubtitle =
      'Complete step-by-step walkthrough';
  static const String appGuideBannerBadge = '6-Step Setup';
  static const String appGuideBannerTitle = 'From zero to your first API test';
  static const String appGuideBannerDescription =
      'Follow these steps to configure encrypted tokens, compose requests, inspect responses, and reuse request history.';
  static const String appGuideStepPrefix = 'Step';
  static const String appGuideTipLabel = 'Tip';

  static const String guideStep1Title = 'Save Your Bearer Token (Optional)';
  static const String guideStep1Description =
      'Open Settings → API Authentication and tap Add Token. Give your token a title (for example, Production API) and paste your token value. Tokens are stored only in encrypted device storage.';
  static const String guideStep1Tip =
      'Use View All Tokens to store multiple tokens and switch the active token anytime.';
  static const String guideStep1Action = 'Open Saved Tokens';

  static const String guideStep2Title = 'Start a Request from Home';
  static const String guideStep2Description =
      'On Home, tap New Request or select an HTTP method card (GET, POST, PUT, DELETE). Swipe left or right across the screen or floating bottom bar to move between Home, History, and Settings.';
  static const String guideStep2Tip =
      'Pick a method card on Home to jump directly into Request Builder with that method preselected.';
  static const String guideStep2Action = 'Open Request Builder';

  static const String guideStep3Title = 'Enter Endpoint URL & Headers';
  static const String guideStep3Description =
      'Enter a full URL starting with http:// or https://. Open the Headers tab to add custom key-value pairs, insert quick headers, or enable and disable individual rows.';
  static const String guideStep3Tip =
      'Duplicate header keys are checked automatically before your request is sent.';

  static const String guideStep4Title = 'Add JSON Body & Attach Auth';
  static const String guideStep4Description =
      'For POST or PUT requests, open the Body tab to write your JSON payload and tap Format to validate and indent it. Open the Auth tab and enable Attach saved access token as Bearer when needed.';
  static const String guideStep4Tip =
      'GET and DELETE requests intentionally lock the body editor to prevent invalid payloads.';

  static const String guideStep5Title = 'Send & Inspect the Response';
  static const String guideStep5Description =
      'Tap Send to run your request. View Pretty or Raw JSON in Body, inspect Headers and Cookies, or check status, duration, and size in Info. You can cancel in-flight requests anytime.';
  static const String guideStep5Tip =
      'Use copy buttons in any response tab to copy JSON, headers, cookies, or error details.';

  static const String guideStep6Title = 'Reuse History & Control Privacy';
  static const String guideStep6Description =
      'Open History to search by URL, method, name, or status code, filter by HTTP method, and tap any entry to reload it into the Request Builder. Mask auth headers stays enabled by default.';
  static const String guideStep6Tip =
      'You can clear request history or reset preferences independently without deleting saved tokens.';
  static const String guideStep6Action = 'Open History';
}
