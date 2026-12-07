import 'package:material_ui/material_ui.dart';
import 'package:puppy_blog/models/todo.dart';
import 'package:puppy_blog/services/todo_service.dart' as todo_api;
import 'package:puppy_blog/widgets/main_scaffold.dart';

class TodoListView extends StatefulWidget {
  const TodoListView({super.key});

  @override
  State<TodoListView> createState() => _TodoListViewState();
}

class _TodoListViewState extends State<TodoListView> {
  List<Todo> _todos = [];
  bool _loading = true;
  String? _error;
  final _addController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await todo_api.getTodos();
      if (!mounted) return;
      setState(() {
        _todos = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _add() async {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    try {
      await todo_api.createTodo(title: text);
      _addController.clear();
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _toggle(Todo todo) async {
    try {
      await todo_api.updateTodo(id: todo.id, done: !todo.done);
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _edit(Todo todo) async {
    final controller = TextEditingController(text: todo.title);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('编辑待办'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '待办内容'),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final text = result.trim();
    if (text.isEmpty || text == todo.title) return;
    try {
      await todo_api.updateTodo(id: todo.id, title: text);
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _delete(Todo todo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除待办'),
        content: Text('确定删除「${todo.title}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await todo_api.deleteTodo(id: todo.id);
      await _load();
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('操作失败: $e')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final remaining = _todos.where((t) => !t.done).length;

    return MainScaffold(
      title: '列表清单',
      currentIndex: 3,
      body: Column(
        children: [
          // 添加栏
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _addController,
                        decoration: const InputDecoration(
                          hintText: '添加一条待办…',
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add, color: scheme.primary),
                      onPressed: _add,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 统计
          if (_todos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '剩余 $remaining / 共 ${_todos.length}',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          // 列表
          Expanded(child: _buildBody(scheme)),
        ],
      ),
    );
  }

  Widget _buildBody(ColorScheme scheme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('加载失败: $_error', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton.tonal(onPressed: _load, child: const Text('重试')),
          ],
        ),
      );
    }
    if (_todos.isEmpty) {
      return const Center(child: Text('还没有待办，添加一条吧'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        itemCount: _todos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final todo = _todos[index];
          return Card(
            child: ListTile(
              leading: Checkbox(
                value: todo.done,
                onChanged: (_) => _toggle(todo),
              ),
              title: Text(
                todo.title,
                style: TextStyle(
                  decoration:
                      todo.done ? TextDecoration.lineThrough : null,
                  color: todo.done ? scheme.onSurfaceVariant : null,
                ),
              ),
              onTap: () => _edit(todo),
              trailing: IconButton(
                icon: Icon(Icons.delete_outline, color: scheme.error),
                onPressed: () => _delete(todo),
              ),
            ),
          );
        },
      ),
    );
  }
}
