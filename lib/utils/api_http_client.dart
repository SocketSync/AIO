import 'package:http/http.dart' as http;
import 'api_http_client_stub.dart'
    if (dart.library.js_interop) 'api_http_client_web.dart'
    if (dart.library.html) 'api_http_client_web.dart';

/// Creates a platform HTTP client that includes same-origin cookies on Web
/// (required when Vercel Deployment Protection guards `/api/*`).
http.Client createApiHttpClient() => createPlatformApiHttpClient();
