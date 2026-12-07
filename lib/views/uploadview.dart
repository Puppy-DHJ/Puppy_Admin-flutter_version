import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:puppy_blog/services/post_service.dart' as post_api;
import 'package:puppy_blog/services/storage_service.dart';
import 'package:puppy_blog/widgets/main_scaffold.dart';

class Uploadview extends StatefulWidget {
  const Uploadview({super.key});

  @override
  State<Uploadview> createState() => _UploadviewState();
}

class _UploadviewState extends State<Uploadview> {
  final _formkey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _tag = TextEditingController();
  final _content = TextEditingController();
  String _section = 'xuexi';
  bool _pinned = false;
  bool _loading = false;
  final List<String> _section_options = ['xuexi', 'jishu', 'official'];

  Future<void> _submit() async {
    if (!_formkey.currentState!.validate()) return;
    // 发布帖子需要登录 token，未登录先跳登录页
    if (!await StorageService.isLoggedIn()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先登录后再发布')),
      );
      context.push('/login');
      return;
    }
    setState(() {
      _loading = true;
    });
    try {
      await post_api.uploadPost(
        title: _title.text.trim(),
        content: _content.text.trim(),
        tag: _tag.text.trim(),
        section: _section.trim(),
        pinned: _pinned,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('发布成功')),
      );
      _title.clear();
      _tag.clear();
      _content.clear();
      setState(() {
        _pinned = false;
        _section = 'xuexi';
      });
      context.go('/posts');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('发布失败: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _tag.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: '发布帖子',
      currentIndex: 5,
      body: Form(
        key: _formkey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: '标题',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? '请输入标题' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tag,
              decoration: const InputDecoration(
                labelText: '标签',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _section,
              decoration: const InputDecoration(
                labelText: '分类',
                border: OutlineInputBorder(),
              ),
              items: _section_options
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (v) => setState(() => _section = v ?? _section),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('是否置顶'),
              value: _pinned,
              onChanged: (v) => setState(() => _pinned = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _content,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: '正文内容 (支持 Markdown)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? '请输入正文' : null,
            ),
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    child: const Text(
                      '实时预览',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _content,
                      builder: (context, value, _) {
                        final text = value.text.trim();
                        if (text.isEmpty) {
                          return Text(
                            '输入正文后这里会实时渲染 Markdown 效果',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 13,
                            ),
                          );
                        }
                        return MarkdownBody(
                          data: text,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_loading ? '发布中...' : '发布'),
            ),
          ],
        ),
      ),
    );
  }
}
