import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../services/database_helper.dart';
import '../widgets/stat_card.dart';
import 'barang_screen.dart';
import 'kategori_screen.dart';
import 'merek_screen.dart';
import 'pemasok_screen.dart';
import 'gudang_screen.dart';
import 'barang_masuk_screen.dart';
import 'barang_keluar_screen.dart';
import 'penjualan_screen.dart';
import 'laporan_screen.dart';
import 'user_management_screen.dart';
import 'settings_screen.dart';

// ─── Gold palette constants ─────────────────────────────────────────────────
const _goldPrimary = Color(0xFFB8860B);
const _goldBright = Color(0xFFFFD700);
const _goldMetallic = Color(0xFFD4AF37);
const _goldLight = Color(0xFFE8D5A3);
const _goldDark = Color(0xFF7A5800);
const _darkBg = Color(0xFF12100A);
const _darkSurface = Color(0xFF1A1600);
const _darkBorder = Color(0xFF4D3D00);
const _lightBg = Color(0xFFFFFDF5);
const _lightSurface = Colors.white;
const _lightBorder = Color(0xFFE8D5A3);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _loadStats();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final stats = await DatabaseHelper.instance.getDashboardStats();
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
    _animController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? _darkBg : _lightBg;
    final gold = isDark ? _goldBright : _goldPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(context, isDark, gold),
      drawer: _buildDrawer(context, authProvider, isDark, gold),
      body: RefreshIndicator(
        color: gold,
        backgroundColor: isDark ? _darkSurface : _lightSurface,
        onRefresh: _loadStats,
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: gold,
                  strokeWidth: 2.5,
                ),
              )
            : FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeCard(context, authProvider, isDark, gold),
                      const SizedBox(height: 28),
                      _buildSectionLabel('Statistik Hari Ini', isDark, gold),
                      const SizedBox(height: 14),
                      if (_stats != null) _buildStatsGrid(isDark, gold),
                      const SizedBox(height: 28),
                      _buildSectionLabel('Menu Cepat', isDark, gold),
                      const SizedBox(height: 14),
                      _buildQuickActions(context, authProvider, isDark, gold),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(
      BuildContext context, bool isDark, Color gold) {
    return AppBar(
      backgroundColor: isDark ? _darkSurface : _goldPrimary,
      foregroundColor: isDark ? gold : Colors.white,
      elevation: 0,
      centerTitle: false,
      title: Row(
        children: [
          Icon(Icons.directions_car_rounded,
              color: isDark ? gold : Colors.white, size: 22),
          const SizedBox(width: 8),
          Text(
            'GoldenWheel',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: isDark ? gold : Colors.white,
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                isDark ? gold : _goldMetallic,
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.refresh_rounded,
              size: 22, color: isDark ? gold : Colors.white),
          onPressed: _loadStats,
          tooltip: 'Refresh',
        ),
        Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return IconButton(
              icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.wb_sunny_rounded
                    : Icons.nightlight_round,
                size: 22,
                color: isDark ? gold : Colors.white,
              ),
              onPressed: () => themeProvider.toggleTheme(),
              tooltip: 'Ganti Tema',
            );
          },
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ── Welcome Card ───────────────────────────────────────────────────────────
  Widget _buildWelcomeCard(BuildContext context, AuthProvider authProvider,
      bool isDark, Color gold) {
    final name = authProvider.currentUser?.fullname ?? 'Pengguna';
    final role = authProvider.currentUser?.role ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? _darkSurface : _lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? _darkBorder : _lightBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(isDark ? 0.1 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with gold ring
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _goldMetallic.withOpacity(0.3),
                  gold.withOpacity(0.1),
                ],
              ),
              border: Border.all(color: gold.withOpacity(0.6), width: 2),
            ),
            child: Center(
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: gold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat Datang,',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? const Color(0xFFCFBF80)
                        : _goldDark.withOpacity(0.7),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFFFF8DC) : _darkBorder,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: gold.withOpacity(0.3)),
                  ),
                  child: Text(
                    role,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: gold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: gold.withOpacity(0.4), size: 20),
        ],
      ),
    );
  }

  // ── Section Label ──────────────────────────────────────────────────────────
  Widget _buildSectionLabel(String title, bool isDark, Color gold) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [gold, _goldMetallic],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? const Color(0xFFFFF8DC) : const Color(0xFF3A2D00),
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  // ── Stats Grid ─────────────────────────────────────────────────────────────
  Widget _buildStatsGrid(bool isDark, Color gold) {
    final items = [
      _StatItem(
        title: 'Total Barang',
        value: _stats!['totalBarang'].toString(),
        icon: Icons.inventory_2_rounded,
        accentColor: const Color(0xFF3B82F6),
      ),
      _StatItem(
        title: 'Total Stok',
        value: _stats!['totalStok'].toString(),
        icon: Icons.bar_chart_rounded,
        accentColor: const Color(0xFF22C55E),
      ),
      _StatItem(
        title: 'Penjualan Hari Ini',
        value: 'Rp ${_formatCurrency(_stats!['penjualanHariIni'])}',
        icon: Icons.payments_rounded,
        accentColor: _goldMetallic,
        isWide: true,
      ),
      _StatItem(
        title: 'Stok Menipis',
        value: _stats!['stokMenipis'].toString(),
        icon: Icons.warning_amber_rounded,
        accentColor: const Color(0xFFEF4444),
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(items[0], isDark, gold)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(items[1], isDark, gold)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildStatCard(items[2], isDark, gold),
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(items[3], isDark, gold)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(_StatItem item, bool isDark, Color gold) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? _darkSurface : _lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? _darkBorder : _lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: item.accentColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: item.accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item.icon, color: item.accentColor, size: 18),
              ),
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.accentColor.withOpacity(0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.value,
            style: TextStyle(
              fontSize: item.isWide ? 18 : 22,
              fontWeight: FontWeight.w800,
              color: isDark ? const Color(0xFFFFF8DC) : const Color(0xFF1C1B00),
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            item.title,
            style: TextStyle(
              fontSize: 11,
              color: isDark
                  ? const Color(0xFFCFBF80)
                  : _goldDark.withOpacity(0.65),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ── Quick Actions ──────────────────────────────────────────────────────────
  Widget _buildQuickActions(BuildContext context, AuthProvider authProvider,
      bool isDark, Color gold) {
    final actions = [
      _QuickAction(
        icon: Icons.inventory_2_rounded,
        label: 'Barang',
        color: const Color(0xFF3B82F6),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BarangScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.shopping_cart_rounded,
        label: 'Penjualan',
        color: const Color(0xFF22C55E),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PenjualanScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.arrow_circle_down_rounded,
        label: 'Barang Masuk',
        color: _goldMetallic,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BarangMasukScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.arrow_circle_up_rounded,
        label: 'Barang Keluar',
        color: const Color(0xFFEF4444),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BarangKeluarScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.assessment_rounded,
        label: 'Laporan',
        color: const Color(0xFFA855F7),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LaporanScreen()),
        ),
      ),
      _QuickAction(
        icon: Icons.settings_rounded,
        label: 'Pengaturan',
        color: const Color(0xFF64748B),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          );
          if (result == true && mounted) _loadStats();
        },
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) =>
          _buildQuickActionCard(actions[index], isDark, gold),
    );
  }

  Widget _buildQuickActionCard(_QuickAction action, bool isDark, Color gold) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? _darkSurface : _lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? _darkBorder : _lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: action.color.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: action.onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: action.color.withOpacity(0.1),
          highlightColor: action.color.withOpacity(0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: action.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(action.icon, color: action.color, size: 24),
                ),
                const SizedBox(height: 10),
                Text(
                  action.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFCFBF80)
                        : const Color(0xFF5C4000),
                    letterSpacing: 0.1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Drawer ─────────────────────────────────────────────────────────────────
  Widget _buildDrawer(BuildContext context, AuthProvider authProvider,
      bool isDark, Color gold) {
    return Drawer(
      backgroundColor: isDark ? _darkSurface : _lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: BoxDecoration(
              color: isDark ? _darkBg : _goldPrimary,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo row
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (isDark ? gold : Colors.white).withOpacity(0.15),
                        border: Border.all(
                          color:
                              (isDark ? gold : Colors.white).withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: _CarLogoWidget(
                        color: isDark ? gold : Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GoldenWheel',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: isDark ? gold : Colors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                        Text(
                          authProvider.currentUser?.username ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: (isDark ? gold : Colors.white)
                                .withOpacity(0.65),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Gold divider
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        (isDark ? gold : Colors.white).withOpacity(0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable menu items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                _drawerSection('Master Data', isDark, gold),
                _drawerItem(
                    context,
                    Icons.inventory_2_rounded,
                    'Barang',
                    isDark,
                    gold,
                    () => _navigateTo(context, const BarangScreen())),
                _drawerItem(context, Icons.category_rounded, 'Kategori', isDark,
                    gold, () => _navigateTo(context, const KategoriScreen())),
                _drawerItem(
                    context,
                    Icons.branding_watermark_rounded,
                    'Merek',
                    isDark,
                    gold,
                    () => _navigateTo(context, const MerekScreen())),
                _drawerItem(
                    context,
                    Icons.local_shipping_rounded,
                    'Pemasok',
                    isDark,
                    gold,
                    () => _navigateTo(context, const PemasokScreen())),
                _drawerItem(context, Icons.warehouse_rounded, 'Gudang', isDark,
                    gold, () => _navigateTo(context, const GudangScreen())),
                _drawerDivider(isDark),
                _drawerSection('Transaksi', isDark, gold),
                _drawerItem(
                    context,
                    Icons.arrow_circle_down_rounded,
                    'Barang Masuk',
                    isDark,
                    gold,
                    () => _navigateTo(context, const BarangMasukScreen())),
                _drawerItem(
                    context,
                    Icons.arrow_circle_up_rounded,
                    'Barang Keluar',
                    isDark,
                    gold,
                    () => _navigateTo(context, const BarangKeluarScreen())),
                _drawerItem(
                    context,
                    Icons.shopping_cart_rounded,
                    'Penjualan',
                    isDark,
                    gold,
                    () => _navigateTo(context, const PenjualanScreen())),
                _drawerDivider(isDark),
                _drawerItem(
                    context,
                    Icons.assessment_rounded,
                    'Laporan',
                    isDark,
                    gold,
                    () => _navigateTo(context, const LaporanScreen())),
                _drawerDivider(isDark),
                if (authProvider.canCreateUser())
                  _drawerItem(
                      context,
                      Icons.manage_accounts_rounded,
                      'Kelola User',
                      isDark,
                      gold,
                      () => _navigateTo(context, const UserManagementScreen())),
                _drawerItem(context, Icons.settings_rounded, 'Pengaturan',
                    isDark, gold, () => _navigateToSettings(context)),
                _drawerDivider(isDark),
                _drawerItem(
                  context,
                  Icons.logout_rounded,
                  'Logout',
                  isDark,
                  const Color(0xFFEF4444),
                  () => _handleLogout(context),
                  isDestructive: true,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerSection(String title, bool isDark, Color gold) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: gold.withOpacity(0.7),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _drawerDivider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        height: 1,
        color: isDark ? _darkBorder : _lightBorder,
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    bool isDark,
    Color gold,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    final color = isDestructive
        ? const Color(0xFFEF4444)
        : (isDark ? const Color(0xFFCFBF80) : const Color(0xFF5C4000));
    final iconColor = isDestructive ? const Color(0xFFEF4444) : gold;

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 16,
        color: gold.withOpacity(0.3),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: onTap,
    );
  }

  // ── Navigation helpers ─────────────────────────────────────────────────────
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _navigateToSettings(BuildContext context) async {
    Navigator.pop(context);
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    if (result == true && mounted) _loadStats();
  }

  Future<void> _handleLogout(BuildContext context) async {
    Navigator.pop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? _goldBright : _goldPrimary;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? _darkSurface : _lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.logout_rounded,
                color: const Color(0xFFEF4444), size: 22),
            const SizedBox(width: 10),
            const Text('Logout', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar?',
          style: TextStyle(
            color: isDark ? const Color(0xFFCFBF80) : _goldDark,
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
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await Provider.of<AuthProvider>(context, listen: false).logout();
    }
  }

  String _formatCurrency(dynamic value) {
    final number = (value is int) ? value : (value as double).toInt();
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}

// ─── Data models ────────────────────────────────────────────────────────────

class _StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;
  final bool isWide;

  const _StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.isWide = false,
  });
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

// ─── Custom Car Logo Widget ──────────────────────────────────────────────────

class _CarLogoWidget extends StatelessWidget {
  final Color color;
  final double size;

  const _CarLogoWidget({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.65),
      painter: _CarLogoPainter(color: color),
    );
  }
}

class _CarLogoPainter extends CustomPainter {
  final Color color;

  _CarLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // ── Body bawah (base/chassis) ─────────────────────────────────────────
    final bodyPath = Path();
    bodyPath.moveTo(w * 0.06, h * 0.72);
    bodyPath.lineTo(w * 0.06, h * 0.60);
    bodyPath.lineTo(w * 0.12, h * 0.60);
    // Wheel arch kiri
    bodyPath.arcToPoint(
      Offset(w * 0.30, h * 0.60),
      radius: Radius.circular(w * 0.09),
      clockwise: false,
    );
    bodyPath.lineTo(w * 0.68, h * 0.60);
    // Wheel arch kanan
    bodyPath.arcToPoint(
      Offset(w * 0.88, h * 0.60),
      radius: Radius.circular(w * 0.09),
      clockwise: false,
    );
    bodyPath.lineTo(w * 0.94, h * 0.60);
    bodyPath.lineTo(w * 0.94, h * 0.72);
    bodyPath.close();
    canvas.drawPath(bodyPath, paint);

    // ── Cabin (atap mobil) ────────────────────────────────────────────────
    final cabinPath = Path();
    cabinPath.moveTo(w * 0.10, h * 0.61);
    cabinPath.lineTo(w * 0.24, h * 0.30);
    cabinPath.quadraticBezierTo(w * 0.30, h * 0.18, w * 0.42, h * 0.16);
    cabinPath.lineTo(w * 0.60, h * 0.16);
    cabinPath.quadraticBezierTo(w * 0.72, h * 0.17, w * 0.78, h * 0.28);
    cabinPath.lineTo(w * 0.90, h * 0.61);
    cabinPath.close();
    canvas.drawPath(cabinPath, paint);

    // ── Windshield & rear window (cutout effect dengan warna transparan) ──
    final glassPaint = Paint()
      ..color = color.withOpacity(0.22)
      ..style = PaintingStyle.fill;

    // Kaca depan
    final frontGlass = Path();
    frontGlass.moveTo(w * 0.58, h * 0.21);
    frontGlass.lineTo(w * 0.63, h * 0.21);
    frontGlass.quadraticBezierTo(w * 0.71, h * 0.22, w * 0.76, h * 0.32);
    frontGlass.lineTo(w * 0.86, h * 0.57);
    frontGlass.lineTo(w * 0.62, h * 0.57);
    frontGlass.close();
    canvas.drawPath(frontGlass, glassPaint);

    // Kaca belakang
    final rearGlass = Path();
    rearGlass.moveTo(w * 0.17, h * 0.57);
    rearGlass.lineTo(w * 0.28, h * 0.34);
    rearGlass.quadraticBezierTo(w * 0.33, h * 0.22, w * 0.42, h * 0.21);
    rearGlass.lineTo(w * 0.56, h * 0.21);
    rearGlass.lineTo(w * 0.56, h * 0.57);
    rearGlass.close();
    canvas.drawPath(rearGlass, glassPaint);

    // ── Outline cabin ─────────────────────────────────────────────────────
    canvas.drawPath(cabinPath, strokePaint..style = PaintingStyle.stroke);

    // ── Roda kiri ─────────────────────────────────────────────────────────
    final wheelPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final wheelStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03;

    // Outer tire kiri
    canvas.drawCircle(Offset(w * 0.21, h * 0.74), w * 0.115, wheelPaint);
    // Inner rim kiri
    canvas.drawCircle(
        Offset(w * 0.21, h * 0.74),
        w * 0.065,
        Paint()
          ..color = color.withOpacity(0.25)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(w * 0.21, h * 0.74), w * 0.065, wheelStroke);

    // ── Roda kanan ────────────────────────────────────────────────────────
    canvas.drawCircle(Offset(w * 0.79, h * 0.74), w * 0.115, wheelPaint);
    canvas.drawCircle(
        Offset(w * 0.79, h * 0.74),
        w * 0.065,
        Paint()
          ..color = color.withOpacity(0.25)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(w * 0.79, h * 0.74), w * 0.065, wheelStroke);

    // ── Lampu depan ───────────────────────────────────────────────────────
    final headlightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.855, h * 0.46, w * 0.07, h * 0.10),
      const Radius.circular(3),
    );
    canvas.drawRRect(
        headlightRect,
        Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.fill);

    // ── Lampu belakang ────────────────────────────────────────────────────
    final taillightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.075, h * 0.46, w * 0.06, h * 0.10),
      const Radius.circular(3),
    );
    canvas.drawRRect(
        taillightRect,
        Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _CarLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
