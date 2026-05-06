import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<dynamic> _todos = [];
  bool _loading = true;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadTodos();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTodos() async {
    setState(() => _loading = true);
    try {
      final todos = await ApiService.getTodos();
      if (mounted) setState(() => _todos = todos);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Lỗi kết nối server', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.clearToken();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Future<void> _showAddEditDialog({Map<String, dynamic>? todo}) async {
    final titleCtrl = TextEditingController(text: todo?['title'] ?? '');
    final descCtrl = TextEditingController(text: todo?['description'] ?? '');
    bool isCompleted = todo?['isCompleted'] ?? false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: const Color(0xFF16213e),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            todo == null ? '✨ Thêm Công Việc' : '✏️ Sửa Công Việc',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(titleCtrl, 'Tiêu đề', Icons.title),
              const SizedBox(height: 14),
              _dialogField(descCtrl, 'Mô tả', Icons.description_outlined,
                  maxLines: 3),
              if (todo != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Checkbox(
                      value: isCompleted,
                      activeColor: const Color(0xFF6C63FF),
                      onChanged: (v) =>
                          setModalState(() => isCompleted = v ?? false),
                    ),
                    Text('Đã hoàn thành',
                        style: GoogleFonts.poppins(color: Colors.white70)),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Huỷ',
                  style: GoogleFonts.poppins(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                if (todo == null) {
                  await ApiService.createTodo(
                      titleCtrl.text.trim(), descCtrl.text.trim());
                } else {
                  await ApiService.updateTodo(todo['id'], titleCtrl.text.trim(),
                      descCtrl.text.trim(), isCompleted);
                }
                await _loadTodos();
              },
              child: Text(todo == null ? 'Thêm' : 'Cập nhật',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteTodo(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213e),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Xác nhận xóa',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('Bạn có chắc muốn xóa công việc này?',
            style: GoogleFonts.poppins(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                Text('Huỷ', style: GoogleFonts.poppins(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Xóa',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ApiService.deleteTodo(id);
      await _loadTodos();
    }
  }

  List<dynamic> get _pending =>
      _todos.where((t) => t['isCompleted'] == false).toList();
  List<dynamic> get _completed =>
      _todos.where((t) => t['isCompleted'] == true).toList();

  @override
  Widget build(BuildContext context) {
    final pending = _pending;
    final completed = _completed;

    return Scaffold(
      backgroundColor: const Color(0xFF0d0d1a),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '📝 My Todos',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _loadTodos,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _logout,
            tooltip: 'Đăng xuất',
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: const Color(0xFF6C63FF),
          labelColor: const Color(0xFF6C63FF),
          unselectedLabelColor: Colors.white38,
          labelStyle:
              GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: [
            Tab(text: 'Chưa xong (${pending.length})'),
            Tab(text: 'Hoàn thành (${completed.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _buildList(pending),
                _buildList(completed),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add),
        label: Text('Thêm việc', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildList(List<dynamic> items) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, color: Colors.white24, size: 72),
            const SizedBox(height: 16),
            Text('Không có công việc nào',
                style:
                    GoogleFonts.poppins(color: Colors.white38, fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: items.length,
      itemBuilder: (ctx, i) => _buildTodoCard(items[i]),
    );
  }

  Widget _buildTodoCard(Map<String, dynamic> todo) {
    final isCompleted = todo['isCompleted'] == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Slidable(
        key: ValueKey(todo['id']),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => _showAddEditDialog(todo: todo),
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Sửa',
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            ),
            SlidableAction(
              onPressed: (_) => _deleteTodo(todo['id']),
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Xóa',
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
            ),
          ],
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            gradient: isCompleted
                ? LinearGradient(
                    colors: [
                      Colors.green.withOpacity(0.15),
                      Colors.teal.withOpacity(0.1)
                    ],
                  )
                : LinearGradient(
                    colors: [
                      const Color(0xFF6C63FF).withOpacity(0.15),
                      const Color(0xFF48CAE4).withOpacity(0.1)
                    ],
                  ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCompleted
                  ? Colors.green.withOpacity(0.3)
                  : const Color(0xFF6C63FF).withOpacity(0.3),
            ),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: GestureDetector(
              onTap: () => ApiService.updateTodo(todo['id'], todo['title'],
                  todo['description'], !isCompleted).then((_) => _loadTodos()),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isCompleted
                      ? const LinearGradient(
                          colors: [Colors.green, Colors.teal])
                      : null,
                  border: isCompleted
                      ? null
                      : Border.all(
                          color: const Color(0xFF6C63FF), width: 2),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ),
            title: Text(
              todo['title'] ?? '',
              style: GoogleFonts.poppins(
                color: isCompleted ? Colors.white38 : Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: Colors.white38,
              ),
            ),
            subtitle: todo['description']?.isNotEmpty == true
                ? Text(
                    todo['description'],
                    style: GoogleFonts.poppins(
                        color: Colors.white54, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            trailing: const Icon(Icons.swipe_left,
                color: Colors.white24, size: 18),
          ),
        ),
      ),
    );
  }

  Widget _dialogField(TextEditingController ctrl, String label, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: GoogleFonts.poppins(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.white54),
        prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF6C63FF), width: 1.5)),
      ),
    );
  }
}
