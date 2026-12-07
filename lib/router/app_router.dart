import 'package:go_router/go_router.dart';
import 'package:puppy_blog/views/homeview.dart';
import 'package:puppy_blog/views/listview.dart';
import 'package:puppy_blog/views/loginview.dart';
import 'package:puppy_blog/views/notfoundview.dart';
import 'package:puppy_blog/views/postdetailsview.dart';
import 'package:puppy_blog/views/postview.dart';
import 'package:puppy_blog/views/scheduleview.dart';
import 'package:puppy_blog/views/settingsview.dart';
import 'package:puppy_blog/views/uploadview.dart';
import 'package:puppy_blog/views/updateview.dart';

final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeView()),
    GoRoute(path: '/posts', builder: (context, state) => const PostView()),
    GoRoute(path: '/schedule', builder: (context, state) => const ScheduleView()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsView()),
    GoRoute(path: '/login', builder: (context, state) => const LoginView()),
    GoRoute(path: '/post/:id', builder: (context, state) {final id = state.pathParameters['id']!; return PostDetailsView(id: id);}),
    GoRoute(path: '/post/:id/edit', builder: (context, state) {final id = state.pathParameters['id']!; return Updateview(id: id);}),
    GoRoute(path: '/upload', builder: (context, state) => const Uploadview()),
    GoRoute(path: '/list', builder: (context, state) => const TodoListView()),
  ],
  errorBuilder: (context, state) => const NotFoundView(),
  debugLogDiagnostics: true
);