import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const NovaKitApp());
}

class ToolItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final IconData icon;

  const ToolItem(this.id, this.title, this.description, this.category, this.icon);
}

const List<ToolItem> kTools = [
  ToolItem('account_manager', 'Quản lý tài khoản', 'Lưu & chuyển đổi nhiều acc', 'Tài khoản', Icons.manage_accounts_rounded),
  ToolItem('avatar_guard', 'Avatar Guard', 'Bật/tắt khiên bảo vệ avatar', 'Tài khoản', Icons.shield_rounded),
  ToolItem('account_security', 'Account Security', 'Kiểm tra bảo mật tài khoản', 'Tài khoản', Icons.verified_user_rounded),
  ToolItem('account_health', 'Account Health', 'Kiểm tra trạng thái & độ tin cậy acc', 'Tài khoản', Icons.health_and_safety_rounded),
  ToolItem('get_token', 'Get Access Token', 'Lấy nhanh token từ cookie', 'Tài khoản', Icons.vpn_key_rounded),
  ToolItem('friend_tools', 'Friend Scanner', 'Quét & xuất danh sách bạn bè', 'Quét & Tải', Icons.group_rounded),
  ToolItem('follower_scanner', 'Follower Scanner', 'Quét danh sách người theo dõi', 'Quét & Tải', Icons.rss_feed_rounded),
  ToolItem('comment_tools', 'Comment Scanner', 'Quét & tương tác bình luận', 'Quét & Tải', Icons.forum_rounded),
  ToolItem('album_downloader', 'Album Downloader', 'Tải xuống album ảnh', 'Quét & Tải', Icons.photo_library_rounded),
  ToolItem('video_downloader', 'Video Downloader', 'Trích xuất link .mp4', 'Quét & Tải', Icons.video_library_rounded),
  ToolItem('first_post', 'First Post', 'Tìm bài đăng đầu tiên', 'Quét & Tải', Icons.history_rounded),
  ToolItem('auto_tools', 'Auto Poke', 'Tự động chọc lại hàng loạt', 'Tự động', Icons.bolt_rounded),
  ToolItem('unfriend_inactive', 'Lọc bạn bè', 'Quét bạn bè ít tương tác', 'Tự động', Icons.cleaning_services_rounded),
  ToolItem('cancel_requests', 'Hủy lời mời', 'Hủy lời mời kết bạn đang chờ', 'Tự động', Icons.person_remove_rounded),
  ToolItem('auto_reaction', 'Auto Reaction', 'Tự động thả cảm xúc', 'Tự động', Icons.favorite_rounded),
  ToolItem('backup_export', 'Backup / Export', 'Sao lưu dữ liệu JSON', 'Tài khoản', Icons.backup_rounded),
];

class NovaKitApp extends StatefulWidget {
  const NovaKitApp({super.key});

  @override
  State<NovaKitApp> createState() => _NovaKitAppState();
}

class _NovaKitAppState extends State<NovaKitApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NovaKit',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF0284C7),
          surface: Colors.white,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07090F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF38BDF8),
          surface: Color(0xFF111623),
        ),
        useMaterial3: true,
      ),
      home: MainShell(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  const MainShell({super.key, required this.isDark, required this.onToggleTheme});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  String? _activeUid;

  @override
  void initState() {
    super.initState();
    _loadUid();
  }

  Future<void> _loadUid() async {
    final prefs = await SharedPreferences.getInstance();
    final cookie = prefs.getString('fb_cookie') ?? '';
    final match = RegExp(r'c_user=(\d+)').firstMatch(cookie);
    setState(() => _activeUid = match?.group(1));
  }

  void _openTool(ToolItem item) {
    final page = item.id == 'account_manager'
        ? const AccountsPage()
        : ToolDetailPage(tool: item);
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
    ).then((_) => _loadUid());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07090F), Color(0xFF0F1424), Color(0xFF090D16)],
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: _tab == 0 ? _buildDashboard() : _buildTools(),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111622),
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsPage())).then((_) => _loadUid());
          } else {
            setState(() => _tab = i);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Tổng quan'),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Công cụ'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Tài khoản'),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    final featured = kTools.take(6).toList();
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFF8FAFC), Color(0xFF818CF8), Color(0xFF38BDF8)],
                      ).createShader(bounds),
                      child: const Text(
                        'NovaKit',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: Colors.white),
                      ),
                    ),
                    const Text('Trung tâm điều khiển', style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8), letterSpacing: 0.2)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.onToggleTheme,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF262E42)),
                  ),
                  child: Icon(
                    widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    size: 18,
                    color: widget.isDark ? const Color(0xFFFBBF24) : const Color(0xFF6366F1),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsPage())).then((_) => _loadUid()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141926),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF262E42)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: _activeUid != null ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 6),
                      Text(_activeUid ?? 'Đăng nhập', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(child: Text('Truy cập nhanh', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              TextButton(onPressed: () => setState(() => _tab = 1), child: const Text('Xem tất cả')),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemCount: featured.length,
              itemBuilder: (_, i) {
                final item = featured[i];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 260 + (i * 60)),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, child) => Opacity(
                    opacity: val,
                    child: Transform.translate(offset: Offset(0, 14 * (1 - val)), child: child),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _openTool(item),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF161C2E), Color(0xFF101522)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF26304A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF38BDF8)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(item.icon, size: 20, color: Colors.white),
                          ),
                          const Spacer(),
                          Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTools() {
    return ListView.separated(
      padding: const EdgeInsets.all(18),
      itemCount: kTools.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = kTools[i];
        return ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF232B3E)),
          ),
          tileColor: const Color(0xFF141926),
          leading: Icon(item.icon, size: 24, color: const Color(0xFF818CF8)),
          title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(item.description, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
          trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
          onTap: () => _openTool(item),
        );
      },
    );
  }
}

class ToolDetailPage extends StatefulWidget {
  final ToolItem tool;
  const ToolDetailPage({super.key, required this.tool});

  @override
  State<ToolDetailPage> createState() => _ToolDetailPageState();
}

class _ToolDetailPageState extends State<ToolDetailPage> {
  String _log = 'Sẵn sàng.';
  bool _running = false;

  Future<void> _execute() async {
    final prefs = await SharedPreferences.getInstance();
    final cookie = prefs.getString('fb_cookie') ?? '';
    if (cookie.isEmpty) {
      setState(() => _log = 'Vui lòng đăng nhập trước khi thực thi.');
      return;
    }
    setState(() {
      _running = true;
      _log = 'Đang xử lý ${widget.tool.id}...';
    });
    try {
      final res = await http.get(
        Uri.parse('https://m.facebook.com/'),
        headers: {'Cookie': cookie},
      );
      setState(() => _log = '[${widget.tool.id}] HTTP ${res.statusCode} - Kết nối phiên thành công (${res.body.length} bytes).');
    } catch (e) {
      setState(() => _log = '[${widget.tool.id}] Lỗi: $e');
    } finally {
      setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.tool.title), backgroundColor: const Color(0xFF0B0E14)),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.tool.description, style: const TextStyle(color: Color(0xFF94A3B8))),
            const SizedBox(height: 16),
            if (_running) const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WebViewLoginPage())),
                    child: const Text('Đăng nhập'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _running ? null : _execute,
                    child: const Text('Thực thi'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF141926),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF262E42)),
                ),
                child: SingleChildScrollView(
                  child: Text(_log, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  String? _activeCookie;
  List<Map<String, String>> _accounts = [];
  final Map<String, String> _liveMap = {};
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final cookie = prefs.getString('fb_cookie');
    final raw = prefs.getString('fb_accounts_json') ?? '[]';
    final decoded = (jsonDecode(raw) as List)
        .map((e) => Map<String, String>.from(e as Map))
        .toList();

    if (cookie != null && cookie.isNotEmpty) {
      final uid = RegExp(r'c_user=(\d+)').firstMatch(cookie)?.group(1);
      if (uid != null && decoded.every((a) => a['uid'] != uid)) {
        decoded.insert(0, {'uid': uid, 'cookie': cookie, 'label': 'FB #$uid'});
        await prefs.setString('fb_accounts_json', jsonEncode(decoded));
      }
    }
    setState(() {
      _activeCookie = cookie;
      _accounts = decoded;
    });
  }

  Future<void> _setActive(String cookie) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fb_cookie', cookie);
    await _load();
  }

  Future<void> _removeAccount(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    _accounts.removeWhere((a) => a['uid'] == uid);
    await prefs.setString('fb_accounts_json', jsonEncode(_accounts));
    _liveMap.remove(uid);
    await _load();
  }

  Future<void> _checkAllLive() async {
    if (_accounts.isEmpty) return;
    setState(() => _checking = true);
    for (final acc in _accounts) {
      try {
        final res = await http.get(
          Uri.parse('https://m.facebook.com/'),
          headers: {'Cookie': acc['cookie'] ?? ''},
        );
        _liveMap[acc['uid']!] = res.statusCode == 200 && res.body.contains('fb_dtsg') ? 'LIVE' : 'DIE';
      } catch (_) {
        _liveMap[acc['uid']!] = 'DIE';
      }
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final activeUid = _activeCookie != null ? RegExp(r'c_user=(\d+)').firstMatch(_activeCookie!)?.group(1) : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý tài khoản')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WebViewLoginPage())).then((_) => _load()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Thêm tài khoản (WebView)'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _activeCookie == null
                        ? null
                        : () {
                            Clipboard.setData(ClipboardData(text: _activeCookie!));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã copy cookie')));
                          },
                    child: const Text('Copy Cookie'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _checking ? null : _checkAllLive,
                    child: Text(_checking ? 'Đang check...' : 'Check Live'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _accounts.isEmpty
                  ? const Center(child: Text('Chưa có tài khoản nào được lưu.'))
                  : ListView.separated(
                      itemCount: _accounts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final acc = _accounts[i];
                        final uid = acc['uid'] ?? '';
                        final isActive = uid == activeUid;
                        final live = _liveMap[uid] != null ? ' • ${_liveMap[uid]}' : '';
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: isActive ? const Color(0xFF6366F1) : const Color(0xFF262E42)),
                          ),
                          title: Text('${acc['label']} ($uid)', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text((isActive ? 'ĐANG DÙNG' : 'Chạm để chọn') + live),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFF59E0B)),
                            onPressed: () => _removeAccount(uid),
                          ),
                          onTap: () => _setActive(acc['cookie'] ?? ''),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class WebViewLoginPage extends StatefulWidget {
  const WebViewLoginPage({super.key});

  @override
  State<WebViewLoginPage> createState() => _WebViewLoginPageState();
}

class _WebViewLoginPageState extends State<WebViewLoginPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (url) async {
          final raw = await _controller.runJavaScriptReturningResult('document.cookie');
          final cookie = raw.toString().replaceAll('"', '');
          if (cookie.contains('c_user=')) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('fb_cookie', cookie);
          }
        },
      ))
      ..loadRequest(Uri.parse('https://m.facebook.com/'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng nhập'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Xong')),
        ],
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
