import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/database_helper.dart';
import '../utils/pagination_helper.dart';

// ─── Gold palette ─────────────────────────────────────────────────────────────
const _goldPrimary = Color(0xFFB8860B);
const _goldBright = Color(0xFFFFD700);
const _goldMetallic = Color(0xFFD4AF37);
const _darkBg = Color(0xFF12100A);
const _darkSurface = Color(0xFF1A1600);
const _darkBorder = Color(0xFF4D3D00);
const _lightBg = Color(0xFFFFFDF5);
const _lightBorder = Color(0xFFE8D5A3);

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen>
    with PaginationMixin<UserManagementScreen, User> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedRole = 'Semua';
  final List<String> _roles = ['Semua', 'Admin', 'Kasir', 'Manager'];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Future<void> loadData() async {
    try {
      final result = await DatabaseHelper.instance.getUsersPaginated(
        limit: limit,
        offset: offset,
        searchQuery: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        roleFilter: _selectedRole,
      );
      setState(() {
        items = result['items'] as List<User>;
        totalItems = result['totalCount'] as int;
      });
    } catch (e) {
      setState(() => items = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  void _onSearchChanged() {
    resetPagination();
    loadData();
  }

  void _onRoleChanged(String? value) {
    if (value != null) {
      setState(() => _selectedRole = value);
      resetPagination();
      loadData();
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      return DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(dateStr));
    } catch (_) {
      return dateStr;
    }
  }

  // Role color mapping — semua menggunakan aksen yang berbeda dari gold
  Color _getRoleColor(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return const Color(0xFFEF4444);
      case 'manager':
        return const Color(0xFF3B82F6);
      case 'kasir':
        return const Color(0xFF22C55E);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getRoleIcon(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'manager':
        return Icons.business_center_rounded;
      case 'kasir':
        return Icons.point_of_sale_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  Future<void> _showUserForm({User? user}) async {
    await showDialog(
      context: context,
      builder: (context) => UserFormDialog(user: user),
    );
    resetPagination();
    loadData();
  }

  Future<void> _confirmDelete(User user) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? _goldBright : _goldPrimary;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? _darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: const Color(0xFFEF4444), size: 22),
            const SizedBox(width: 10),
            const Text('Hapus User',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus user "${user.username}"?',
          style: TextStyle(
            color: isDark ? const Color(0xFFCFBF80) : const Color(0xFF5C4000),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: gold),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await DatabaseHelper.instance.deleteUser(user.idUser);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User berhasil dihapus'),
              backgroundColor: Color(0xFF22C55E),
            ),
          );
        }
        resetPagination();
        loadData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? _goldBright : _goldPrimary;
    final bgColor = isDark ? _darkBg : _lightBg;
    final surfaceColor = isDark ? _darkSurface : Colors.white;
    final borderColor = isDark ? _darkBorder : _lightBorder;
    final subtitleColor =
        isDark ? const Color(0xFFCFBF80) : const Color(0xFF9E7D00);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? _darkSurface : _goldPrimary,
        foregroundColor: isDark ? gold : Colors.white,
        elevation: 0,
        title: Text(
          'Kelola User',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: isDark ? gold : Colors.white,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.transparent,
                isDark ? gold : _goldMetallic,
                Colors.transparent,
              ]),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Search & Filter ───────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: gold.withOpacity(0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search field
                TextFormField(
                  controller: _searchController,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFFFF8DC)
                        : const Color(0xFF3A2D00),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari username, nama, atau email...',
                    hintStyle: TextStyle(color: subtitleColor.withOpacity(0.6)),
                    prefixIcon:
                        Icon(Icons.search_rounded, color: gold, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded,
                                color: gold.withOpacity(0.7), size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? _darkBg : _lightBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: gold, width: 1.8),
                    ),
                  ),
                  onChanged: (_) => _onSearchChanged(),
                ),
                const SizedBox(height: 12),

                // Role filter
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  dropdownColor: surfaceColor,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFFFF8DC)
                        : const Color(0xFF3A2D00),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Filter Role',
                    labelStyle: TextStyle(color: subtitleColor, fontSize: 13),
                    prefixIcon:
                        Icon(Icons.filter_alt_rounded, color: gold, size: 20),
                    filled: true,
                    fillColor: isDark ? _darkBg : _lightBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: gold, width: 1.8),
                    ),
                  ),
                  items: _roles.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(role),
                    );
                  }).toList(),
                  onChanged: _onRoleChanged,
                ),
              ],
            ),
          ),

          // ── User list ─────────────────────────────────────────────────────
          Expanded(
            child: items.isEmpty && !isLoadingMore
                ? _buildEmptyState(gold, isDark)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final user = items[index];
                      final roleColor = _getRoleColor(user.role);
                      return _buildUserCard(
                        user: user,
                        roleColor: roleColor,
                        isDark: isDark,
                        gold: gold,
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        subtitleColor: subtitleColor,
                      );
                    },
                  ),
          ),

          buildPaginationControls(),
        ],
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_goldPrimary, _goldMetallic, _goldPrimary],
              stops: const [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _goldPrimary.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            onPressed: () => _showUserForm(),
            backgroundColor: Colors.transparent,
            elevation: 0,
            icon: const Icon(Icons.person_add_rounded, color: Colors.white),
            label: const Text(
              'Tambah User',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildUserCard({
    required User user,
    required Color roleColor,
    required bool isDark,
    required Color gold,
    required Color surfaceColor,
    required Color borderColor,
    required Color subtitleColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: roleColor.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: roleColor.withOpacity(0.3), width: 1),
              ),
              child: Icon(_getRoleIcon(user.role), color: roleColor, size: 24),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Username + role badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.username,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                            color: isDark
                                ? const Color(0xFFFFF8DC)
                                : const Color(0xFF3A2D00),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: roleColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: roleColor.withOpacity(0.3), width: 1),
                        ),
                        child: Text(
                          user.role,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: roleColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Full name
                  Text(
                    user.fullname,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? const Color(0xFFCFBF80)
                          : const Color(0xFF5C4000),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Created date
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded,
                          size: 11, color: gold.withOpacity(0.6)),
                      const SizedBox(width: 5),
                      Text(
                        'Dibuat: ${_formatDate(user.createdAt.toIso8601String())}',
                        style: TextStyle(
                          fontSize: 11,
                          color: subtitleColor.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Action menu
            PopupMenuButton(
              icon: Icon(Icons.more_vert_rounded,
                  color: gold.withOpacity(0.7), size: 20),
              color: isDark ? _darkSurface : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: isDark ? _darkBorder : _lightBorder),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: gold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Icon(Icons.edit_rounded, size: 16, color: gold),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Edit',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFFFF8DC)
                              : const Color(0xFF3A2D00),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Icon(Icons.delete_rounded,
                            size: 16, color: Color(0xFFEF4444)),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Hapus',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  _showUserForm(user: user);
                } else if (value == 'delete') {
                  _confirmDelete(user);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color gold, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: gold.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: gold.withOpacity(0.3)),
            ),
            child: Icon(Icons.people_outline_rounded,
                color: gold.withOpacity(0.6), size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada data user',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFFCFBF80) : const Color(0xFF9E7D00),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── User Form Dialog ─────────────────────────────────────────────────────────

class UserFormDialog extends StatefulWidget {
  final User? user;
  const UserFormDialog({super.key, this.user});

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _namaLengkapController = TextEditingController();

  String _selectedRole = 'Kasir';
  final List<String> _roles = ['Admin', 'Kasir', 'Manager'];
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _usernameController.text = widget.user!.username;
      _namaLengkapController.text = widget.user!.fullname;
      _selectedRole = widget.user!.role;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _namaLengkapController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final dbHelper = DatabaseHelper.instance;
      final username = _usernameController.text.toLowerCase();

      if (widget.user == null || widget.user!.username != username) {
        final exists = await dbHelper.checkUsernameExists(username);
        if (exists) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Username sudah digunakan')),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
      }

      final user = User(
        idUser: widget.user?.idUser ??
            'USR${DateTime.now().millisecondsSinceEpoch}',
        username: username,
        password: _passwordController.text.isNotEmpty
            ? _passwordController.text
            : widget.user?.password ?? '',
        fullname: _namaLengkapController.text,
        role: _selectedRole,
        createdAt: widget.user?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.user == null) {
        await dbHelper.insertUser(user);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User berhasil ditambahkan'),
              backgroundColor: Color(0xFF22C55E),
            ),
          );
        }
      } else {
        await dbHelper.updateUser(user);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User berhasil diupdate'),
              backgroundColor: Color(0xFF22C55E),
            ),
          );
        }
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring(11);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: const Color(0xFFEF4444),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? _goldBright : _goldPrimary;
    final surfaceColor = isDark ? _darkSurface : Colors.white;
    final borderColor = isDark ? _darkBorder : _lightBorder;
    final bgColor = isDark ? _darkBg : _lightBg;
    final textColor =
        isDark ? const Color(0xFFFFF8DC) : const Color(0xFF3A2D00);
    final subtitleColor =
        isDark ? const Color(0xFFCFBF80) : const Color(0xFF9E7D00);

    final inputDecoration = InputDecorationTheme(
      filled: true,
      fillColor: bgColor,
      labelStyle: TextStyle(color: subtitleColor, fontSize: 13),
      hintStyle: TextStyle(color: subtitleColor.withOpacity(0.5), fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: gold, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
    );

    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: inputDecoration,
      ),
      child: AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.user == null
                        ? Icons.person_add_rounded
                        : Icons.edit_rounded,
                    color: gold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.user == null ? 'Tambah User' : 'Edit User',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent,
                  gold.withOpacity(0.4),
                  Colors.transparent,
                ]),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 4),

                  // Username
                  TextFormField(
                    controller: _usernameController,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Username',
                      helperText: 'Gunakan huruf kecil dan angka',
                      helperStyle: TextStyle(
                          color: subtitleColor.withOpacity(0.7), fontSize: 11),
                      prefixIcon: Icon(Icons.person_rounded,
                          color: gold.withOpacity(0.75), size: 20),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9_]')),
                    ],
                    onChanged: (value) {
                      _usernameController.value =
                          _usernameController.value.copyWith(
                        text: value.toLowerCase(),
                        selection:
                            TextSelection.collapsed(offset: value.length),
                      );
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Username harus diisi';
                      if (value.length < 3)
                        return 'Username minimal 3 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: widget.user == null
                          ? 'Password'
                          : 'Password (kosongkan jika tidak diubah)',
                      prefixIcon: Icon(Icons.lock_rounded,
                          color: gold.withOpacity(0.75), size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: gold.withOpacity(0.6),
                          size: 20,
                        ),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (value) {
                      if (widget.user == null &&
                          (value == null || value.isEmpty))
                        return 'Password harus diisi';
                      if (value != null && value.isNotEmpty && value.length < 6)
                        return 'Password minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Nama lengkap
                  TextFormField(
                    controller: _namaLengkapController,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.badge_rounded,
                          color: gold.withOpacity(0.75), size: 20),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Nama lengkap harus diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Role dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    dropdownColor: surfaceColor,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Role',
                      prefixIcon: Icon(Icons.admin_panel_settings_rounded,
                          color: gold.withOpacity(0.75), size: 20),
                    ),
                    items: _roles.map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedRole = value);
                    },
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: subtitleColor,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: borderColor),
                    ),
                  ),
                  child: const Text('Batal',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _isLoading
                        ? null
                        : LinearGradient(
                            colors: [_goldPrimary, _goldMetallic, _goldPrimary],
                            stops: const [0.0, 0.5, 1.0]),
                    color: _isLoading ? Colors.grey : null,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: _isLoading
                        ? []
                        : [
                            BoxShadow(
                              color: _goldPrimary.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor:
                          isDark ? const Color(0xFF3A2D00) : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: isDark
                                  ? const Color(0xFF3A2D00)
                                  : Colors.white,
                            ),
                          )
                        : Text(
                            widget.user == null ? 'Tambah' : 'Simpan',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
