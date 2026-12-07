import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('该页面未找到')),
      persistentFooterButtons: [
        ElevatedButton(
          onPressed: () => Router.neglect(context, () => context.go('/')), 
          child: Text('前往首页'),
        ),
      ],
    );
  }
}