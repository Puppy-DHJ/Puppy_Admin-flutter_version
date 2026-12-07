import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puppy_blog/services/api_client.dart';
import 'package:puppy_blog/services/storage_service.dart';
import 'package:puppy_blog/widgets/main_scaffold.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _hostCtrl = TextEditingController();
  bool _loggedIn = false;
  String? _displayName;
  bool _savingHost = false;
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final host = await StorageService.getHost();
    final loggedIn = await StorageService.isLoggedIn();
    final user = await StorageService.getUser();
    if (!mounted) return;
    setState(() {
      _hostCtrl.text = host;
      _loggedIn = loggedIn;
      _displayName = user?['nickname']?.toString().isNotEmpty == true
          ? user!['nickname'].toString()
          : user?['username']?.toString();
    });
  }

  Future<void> _saveHost() async {
    final raw = _hostCtrl.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('地址不能为空')));
      return;
    }
    // 去掉末尾斜杠，统一格式
    final normalized = raw.endsWith('/')
        ? raw.substring(0, raw.length - 1)
        : raw;
    setState(() => _savingHost = true);
    await StorageService.setHost(normalized);
    dio.options.baseUrl = normalized;
    if (!mounted) return;
    setState(() {
      _hostCtrl.text = normalized;
      _savingHost = false;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('服务器地址已保存')));
  }

  Future<void> _testConnection() async {
    setState(() => _testing = true);
    try {
      await dio.post('/check/hello', data: {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('连接成功 ✓')),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('连接失败：${e.message ?? e.error}')),
      );
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _logout() async {
    await StorageService.clearAuth();
    if (!mounted) return;
    setState(() {
      _loggedIn = false;
      _displayName = null;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已退出登录')));
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: '设置',
      currentIndex: 4,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 服务器地址
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '服务器地址',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hostCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Host (含 http:// 和端口)',
                      border: OutlineInputBorder(),
                      hintText: 'http://134.175.45.121:8080',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _savingHost ? null : _saveHost,
                          icon: _savingHost
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.save),
                          label: const Text('保存'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _testing ? null : _testConnection,
                          icon: _testing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.wifi),
                          label: const Text('测试连接'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 登录状态
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '登录状态',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        _loggedIn ? Icons.check_circle : Icons.cancel,
                        color: _loggedIn ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _loggedIn
                              ? '已登录${_displayName != null ? '：$_displayName' : ''}'
                              : '未登录',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_loggedIn)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('退出登录'),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          context.push('/login').then((_) => _load());
                        },
                        icon: const Icon(Icons.login),
                        label: const Text('去登录'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
