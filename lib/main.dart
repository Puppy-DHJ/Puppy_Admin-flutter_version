import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puppy_blog/app.dart';
import 'package:puppy_blog/services/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    usePathUrlStrategy();   // 去掉 #，让 /posts 直接生效
  }
  await initApiClient(); // 从本地存储加载服务器地址
  setupInterceptors();   // 自动附加 Bearer token
  runApp(const App());
}