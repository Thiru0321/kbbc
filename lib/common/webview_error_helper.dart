import '../app/constant/constant.dart';

/// Common utility for generating error HTML content for webviews
/// Matches iOS reference implementation behavior
class WebViewErrorHelper {
  WebViewErrorHelper._();

  /// Generates HTML content for displaying error messages in webviews
  ///
  /// [errorMessage] - The error message to display
  /// [url] - Optional URL to append as a link (for process termination errors)
  ///
  /// Returns complete HTML string ready to be loaded in webview
  static String generateErrorHtml(String errorMessage, {String? url}) {
    String cssString = '''
      <style type='text/css' charset='utf-8'>
        body {
          background-color: white;
          color: black;
          font-family: ${Constant.fontFamily}, sans-serif;
          font-size: 15px;
          font-weight: normal;
          padding: 20px;
          margin: 0;
        }
      </style>
    ''';

    String maxWidth =
        '<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0"/>';

    // Replace newlines with <br/> for HTML display
    String errorHtml = errorMessage.replaceAll('\n', '<br/>');

    // Append URL link if provided (for process termination errors)
    if (url != null && url.isNotEmpty) {
      errorHtml += '<br/><br/><a href="EXTERNAL:$url">$url</a>';
    }

    String errorHtmlContent = '$cssString$maxWidth<body>$errorHtml</body>';

    return errorHtmlContent;
  }
}
