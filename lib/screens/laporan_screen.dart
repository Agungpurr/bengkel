import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../services/database_helper.dart';
import '../models/barang_masuk.dart';
import '../models/barang_keluar.dart';
import '../models/penjualan.dart';
import '../models/barang.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart' as excel_pkg;

// ─── Gold palette ────────────────────────────────────────────────────────────
const _goldPrimary = Color(0xFFB8860B);
const _goldBright = Color(0xFFFFD700);
const _goldMetallic = Color(0xFFD4AF37);
const _goldLight = Color(0xFFE8D5A3);
const _darkBg = Color(0xFF12100A);
const _darkSurface = Color(0xFF1A1600);
const _darkBorder = Color(0xFF4D3D00);
const _lightBg = Color(0xFFFFFDF5);
const _lightBorder = Color(0xFFE8D5A3);

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  List<BarangMasuk> _barangMasukList = [];
  List<BarangKeluar> _barangKeluarList = [];
  List<Penjualan> _penjualanList = [];
  List<Barang> _barangList = [];
  int _totalBarangTerjual = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final barangMasuk =
          await _dbHelper.getBarangMasukByDateRange(_startDate, _endDate);
      final barangKeluar =
          await _dbHelper.getBarangKeluarByDateRange(_startDate, _endDate);
      final penjualan =
          await _dbHelper.getPenjualanByDateRange(_startDate, _endDate);
      final totalBarang = await _dbHelper.getTotalBarangTerjualByDateRange(
          _startDate, _endDate);
      final barang = await _dbHelper.getAllBarang();
      setState(() {
        _barangMasukList = barangMasuk;
        _barangKeluarList = barangKeluar;
        _penjualanList = penjualan;
        _totalBarangTerjual = totalBarang;
        _barangList = barang;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _selectDateRange() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? _goldBright : _goldPrimary;

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: gold,
                  onPrimary: isDark ? const Color(0xFF3A2D00) : Colors.white,
                  surface: isDark ? _darkSurface : Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadData();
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
          'Laporan',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: isDark ? gold : Colors.white,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: isDark ? _darkSurface : _goldPrimary,
            child: TabBar(
              controller: _tabController,
              indicatorColor: isDark ? gold : Colors.white,
              indicatorWeight: 3,
              labelColor: isDark ? gold : Colors.white,
              unselectedLabelColor:
                  (isDark ? gold : Colors.white).withOpacity(0.55),
              labelStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(
                    text: 'Masuk',
                    icon: Icon(Icons.arrow_circle_down_rounded, size: 16)),
                Tab(
                    text: 'Keluar',
                    icon: Icon(Icons.arrow_circle_up_rounded, size: 16)),
                Tab(
                    text: 'Penjualan',
                    icon: Icon(Icons.shopping_cart_rounded, size: 16)),
                Tab(
                    text: 'Stok',
                    icon: Icon(Icons.inventory_2_rounded, size: 16)),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Date filter card ──────────────────────────────────────────────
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
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.date_range_rounded, color: gold, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Periode Laporan',
                        style: TextStyle(
                          fontSize: 11,
                          color: subtitleColor,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${DateFormat('dd MMM yyyy', 'id_ID').format(_startDate)} – ${DateFormat('dd MMM yyyy', 'id_ID').format(_endDate)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFFFFF8DC)
                              : const Color(0xFF3A2D00),
                        ),
                      ),
                    ],
                  ),
                ),
                _GoldButton(
                  label: 'Ubah',
                  icon: Icons.edit_calendar_rounded,
                  gold: gold,
                  isDark: isDark,
                  onPressed: _selectDateRange,
                ),
              ],
            ),
          ),

          // ── Tab content ───────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: gold,
                      strokeWidth: 2.5,
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildBarangMasukTab(isDark, gold, surfaceColor,
                          borderColor, subtitleColor),
                      _buildBarangKeluarTab(isDark, gold, surfaceColor,
                          borderColor, subtitleColor),
                      _buildPenjualanTab(isDark, gold, surfaceColor,
                          borderColor, subtitleColor),
                      _buildStokBarangTab(isDark, gold, surfaceColor,
                          borderColor, subtitleColor),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ── Barang Masuk Tab ────────────────────────────────────────────────────────
  Widget _buildBarangMasukTab(bool isDark, Color gold, Color surfaceColor,
      Color borderColor, Color subtitleColor) {
    if (_barangMasukList.isEmpty) {
      return _buildEmptyState('Tidak ada data barang masuk\npada periode ini',
          Icons.arrow_circle_down_rounded, isDark, gold);
    }
    final totalJumlah =
        _barangMasukList.fold<int>(0, (sum, item) => sum + item.jumlah);
    final totalNilai = _barangMasukList.fold<double>(
        0, (sum, item) => sum + (item.hargaMasuk * item.jumlah));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Total Item',
                  value: totalJumlah.toString(),
                  accentColor: const Color(0xFF3B82F6),
                  icon: Icons.archive_rounded,
                  isDark: isDark,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: 'Total Nilai',
                  value: 'Rp ${_formatCurrency(totalNilai)}',
                  accentColor: const Color(0xFF22C55E),
                  icon: Icons.payments_rounded,
                  isDark: isDark,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                ),
              ),
            ],
          ),
        ),
        _buildExportButtons(isDark, gold, 'barang_masuk'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _barangMasukList.length,
            itemBuilder: (context, index) {
              final item = _barangMasukList[index];
              return _TransactionCard(
                index: index,
                accentColor: const Color(0xFF3B82F6),
                title: item.namaBarang ?? item.idBarang,
                subtitle:
                    '${DateFormat('dd MMM yyyy', 'id_ID').format(item.tanggalMasuk)} • ${item.namaPemasok ?? '-'} • ${item.namaGudang ?? '-'}',
                trailingTop: '${item.jumlah} pcs',
                trailingBottom:
                    'Rp ${_formatCurrency(item.hargaMasuk * item.jumlah)}',
                trailingBottomColor: const Color(0xFF22C55E),
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Barang Keluar Tab ────────────────────────────────────────────────────────
  Widget _buildBarangKeluarTab(bool isDark, Color gold, Color surfaceColor,
      Color borderColor, Color subtitleColor) {
    if (_barangKeluarList.isEmpty) {
      return _buildEmptyState('Tidak ada data barang keluar\npada periode ini',
          Icons.arrow_circle_up_rounded, isDark, gold);
    }
    final totalJumlah =
        _barangKeluarList.fold<int>(0, (sum, item) => sum + item.jumlah);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: _SummaryCard(
            title: 'Total Item Keluar',
            value: totalJumlah.toString(),
            accentColor: const Color(0xFFEF4444),
            icon: Icons.arrow_circle_up_rounded,
            isDark: isDark,
            surfaceColor: surfaceColor,
            borderColor: borderColor,
          ),
        ),
        _buildExportButtons(isDark, gold, 'barang_keluar'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _barangKeluarList.length,
            itemBuilder: (context, index) {
              final item = _barangKeluarList[index];
              return _TransactionCard(
                index: index,
                accentColor: const Color(0xFFEF4444),
                title: item.namaBarang ?? item.idBarang,
                subtitle:
                    '${DateFormat('dd MMM yyyy', 'id_ID').format(item.tanggalKeluar)} • ${item.namaPelanggan ?? '-'} • ${item.namaGudang ?? '-'}',
                trailingTop: '${item.jumlah} pcs',
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Penjualan Tab ────────────────────────────────────────────────────────────
  Widget _buildPenjualanTab(bool isDark, Color gold, Color surfaceColor,
      Color borderColor, Color subtitleColor) {
    if (_penjualanList.isEmpty) {
      return _buildEmptyState('Tidak ada data penjualan\npada periode ini',
          Icons.shopping_cart_rounded, isDark, gold);
    }
    final totalPenjualan =
        _penjualanList.fold<double>(0, (sum, item) => sum + item.totalHarga);
    final totalTransaksi = _penjualanList.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Total Transaksi',
                      value: totalTransaksi.toString(),
                      accentColor: const Color(0xFFA855F7),
                      icon: Icons.receipt_long_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Total Barang',
                      value: '$_totalBarangTerjual pcs',
                      accentColor: _goldMetallic,
                      icon: Icons.inventory_2_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                title: 'Total Penjualan',
                value: 'Rp ${_formatCurrency(totalPenjualan)}',
                accentColor: const Color(0xFF22C55E),
                icon: Icons.payments_rounded,
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
                isWide: true,
              ),
            ],
          ),
        ),
        _buildExportButtons(isDark, gold, 'penjualan'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _penjualanList.length,
            itemBuilder: (context, index) {
              final item = _penjualanList[index];
              return _TransactionCard(
                index: index,
                accentColor: const Color(0xFFA855F7),
                title: item.namaPelanggan ?? 'Pelanggan Umum',
                subtitle:
                    '${DateFormat('dd MMM yyyy HH:mm', 'id_ID').format(item.tanggalPenjualan)} • ${item.idPenjualan}',
                trailingTop: 'Rp ${_formatCurrency(item.totalHarga)}',
                trailingTopColor: const Color(0xFF22C55E),
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Stok Barang Tab ───────────────────────────────────────────────────────
  Widget _buildStokBarangTab(bool isDark, Color gold, Color surfaceColor,
      Color borderColor, Color subtitleColor) {
    if (_barangList.isEmpty) {
      return _buildEmptyState(
          'Tidak ada data barang', Icons.inventory_2_rounded, isDark, gold);
    }
    final totalItem = _barangList.length;
    final totalStok = _barangList.fold<int>(0, (sum, item) => sum + item.stok);
    final totalNilaiBeli = _barangList.fold<double>(
        0, (sum, item) => sum + (item.hargaBeli * item.stok));
    final totalNilaiJual = _barangList.fold<double>(
        0, (sum, item) => sum + (item.hargaJual * item.stok));
    final stokRendah = _barangList.where((item) => item.stok < 10).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Total Item',
                      value: totalItem.toString(),
                      accentColor: const Color(0xFF3B82F6),
                      icon: Icons.category_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Total Stok',
                      value: '$totalStok pcs',
                      accentColor: _goldMetallic,
                      icon: Icons.bar_chart_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Stok Rendah',
                      value: '$stokRendah item',
                      accentColor: const Color(0xFFEF4444),
                      icon: Icons.warning_amber_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Nilai Modal',
                      value: 'Rp ${_formatCurrency(totalNilaiBeli)}',
                      accentColor: const Color(0xFF22C55E),
                      icon: Icons.account_balance_wallet_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Nilai Jual Potensial',
                      value: 'Rp ${_formatCurrency(totalNilaiJual)}',
                      accentColor: const Color(0xFFA855F7),
                      icon: Icons.trending_up_rounded,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildExportButtons(isDark, gold, 'stok_barang'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _barangList.length,
            itemBuilder: (context, index) {
              final item = _barangList[index];
              final isLow = item.stok < 10;
              return _TransactionCard(
                index: index,
                accentColor:
                    isLow ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
                icon: isLow
                    ? Icons.warning_amber_rounded
                    : Icons.inventory_2_rounded,
                title: item.namaBarang,
                subtitle:
                    '${item.namaKategori ?? '-'} • ${item.namaMerek ?? '-'}\nBeli: Rp ${_formatCurrency(item.hargaBeli)} | Jual: Rp ${_formatCurrency(item.hargaJual)}',
                trailingTop: '${item.stok} ${item.satuan}',
                trailingTopColor:
                    isLow ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
                trailingBottom: isLow ? 'Stok Rendah' : null,
                trailingBottomColor: const Color(0xFFEF4444),
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Export buttons row ────────────────────────────────────────────────────
  Widget _buildExportButtons(bool isDark, Color gold, String type) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: _GoldButton(
              label: 'Export Excel',
              icon: Icons.table_chart_rounded,
              gold: const Color(0xFF22C55E),
              isDark: isDark,
              onPressed: () => _exportToExcel(type),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _GoldButton(
              label: 'Export PDF',
              icon: Icons.picture_as_pdf_rounded,
              gold: const Color(0xFFEF4444),
              isDark: isDark,
              onPressed: () => _exportToPdf(type),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmptyState(
      String message, IconData icon, bool isDark, Color gold) {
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
            child: Icon(icon, color: gold.withOpacity(0.6), size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFFCFBF80) : const Color(0xFF9E7D00),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── PDF header builder (car logo programmatically) ─────────────────────────
  List<pw.Widget> _buildPdfHeader(String title) {
    return [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          // Programmatic car logo in PDF
          pw.Container(
            width: 70,
            height: 55,
            child: pw.CustomPaint(
              size: const PdfPoint(70, 55),
              painter: (canvas, size) {
                final w = size.x;
                final h = size.y;
                final gold = PdfColor.fromHex('B8860B');
                final goldLight = PdfColor.fromHex('D4AF37');

                // Body bawah
                canvas
                  ..setFillColor(gold)
                  ..moveTo(w * 0.06, h * 0.72)
                  ..lineTo(w * 0.06, h * 0.60)
                  ..lineTo(w * 0.14, h * 0.60)
                  ..curveTo(w * 0.14, h * 0.52, w * 0.30, h * 0.52, w * 0.30,
                      h * 0.60)
                  ..lineTo(w * 0.68, h * 0.60)
                  ..curveTo(w * 0.68, h * 0.52, w * 0.86, h * 0.52, w * 0.86,
                      h * 0.60)
                  ..lineTo(w * 0.94, h * 0.60)
                  ..lineTo(w * 0.94, h * 0.72)
                  ..fillPath();

                // Cabin
                canvas
                  ..setFillColor(gold)
                  ..moveTo(w * 0.10, h * 0.61)
                  ..lineTo(w * 0.24, h * 0.30)
                  ..curveTo(w * 0.30, h * 0.18, w * 0.38, h * 0.16, w * 0.42,
                      h * 0.16)
                  ..lineTo(w * 0.60, h * 0.16)
                  ..curveTo(w * 0.68, h * 0.16, w * 0.74, h * 0.22, w * 0.78,
                      h * 0.30)
                  ..lineTo(w * 0.90, h * 0.61)
                  ..fillPath();

                // Roda kiri
                canvas
                  ..setFillColor(gold)
                  ..drawEllipse(w * 0.21, h * 0.78, w * 0.11, h * 0.13)
                  ..fillPath();
                canvas
                  ..setFillColor(goldLight)
                  ..drawEllipse(w * 0.21, h * 0.78, w * 0.06, h * 0.075)
                  ..fillPath();

                // Roda kanan
                canvas
                  ..setFillColor(gold)
                  ..drawEllipse(w * 0.79, h * 0.78, w * 0.11, h * 0.13)
                  ..fillPath();
                canvas
                  ..setFillColor(goldLight)
                  ..drawEllipse(w * 0.79, h * 0.78, w * 0.06, h * 0.075)
                  ..fillPath();

                // Lampu depan
                canvas
                  ..setFillColor(goldLight)
                  ..drawRect(w * 0.855, h * 0.44, w * 0.07, h * 0.12)
                  ..fillPath();

                // Lampu belakang
                canvas
                  ..setFillColor(goldLight)
                  ..drawRect(w * 0.075, h * 0.44, w * 0.06, h * 0.12)
                  ..fillPath();
              },
            ),
          ),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'GOLDEN WHEEL',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('B8860B'),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Jl. Radar Auri No.76 5, RT.5/RW.14, Cibubur',
                  style: const pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'Kec. Ciracas, Kota Depok, Jawa Barat 16454',
                  style: const pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'No. Telp: (021) 87756249',
                  style: pw.TextStyle(
                      fontSize: 10, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 10),
      pw.Divider(thickness: 2, color: PdfColor.fromHex('B8860B')),
      pw.SizedBox(height: 14),
      pw.Center(
        child: pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            decoration: pw.TextDecoration.underline,
            color: PdfColor.fromHex('B8860B'),
          ),
        ),
      ),
      pw.SizedBox(height: 10),
    ];
  }

  pw.Widget _buildPdfPeriodRow() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Periode: ${DateFormat('dd MMMM yyyy', 'id_ID').format(_startDate)} - ${DateFormat('dd MMMM yyyy', 'id_ID').format(_endDate)}',
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          'Dicetak: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 9),
        ),
      ],
    );
  }

  pw.Widget _buildPdfSignature() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.SizedBox(height: 30),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                    'Depok, ${DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now())}',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 5),
                pw.Text('Mengetahui,', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 50),
                pw.Container(
                  width: 150,
                  decoration: const pw.BoxDecoration(
                      border: pw.Border(bottom: pw.BorderSide(width: 1))),
                  child: pw.SizedBox(height: 1),
                ),
                pw.SizedBox(height: 5),
                pw.Text('Pimpinan',
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // ── Export to Excel ───────────────────────────────────────────────────────
  Future<void> _exportToExcel(String type) async {
    try {
      final excelFile = excel_pkg.Excel.createExcel();
      final sheet = excelFile['Sheet1'];

      sheet.appendRow([
        excel_pkg.TextCellValue(
            'LAPORAN ${type.toUpperCase().replaceAll('_', ' ')}')
      ]);
      sheet.appendRow([
        excel_pkg.TextCellValue(
            'Periode: ${DateFormat('dd MMM yyyy', 'id_ID').format(_startDate)} - ${DateFormat('dd MMM yyyy', 'id_ID').format(_endDate)}')
      ]);
      sheet.appendRow([excel_pkg.TextCellValue('')]);

      if (type == 'barang_masuk') {
        sheet.appendRow([
          excel_pkg.TextCellValue('No'),
          excel_pkg.TextCellValue('Tanggal'),
          excel_pkg.TextCellValue('Barang'),
          excel_pkg.TextCellValue('Pemasok'),
          excel_pkg.TextCellValue('Gudang'),
          excel_pkg.TextCellValue('Jumlah'),
          excel_pkg.TextCellValue('Harga Satuan'),
          excel_pkg.TextCellValue('Total'),
        ]);
        for (var i = 0; i < _barangMasukList.length; i++) {
          final item = _barangMasukList[i];
          sheet.appendRow([
            excel_pkg.IntCellValue(i + 1),
            excel_pkg.TextCellValue(
                DateFormat('dd/MM/yyyy').format(item.tanggalMasuk)),
            excel_pkg.TextCellValue(item.namaBarang ?? item.idBarang),
            excel_pkg.TextCellValue(item.namaPemasok ?? '-'),
            excel_pkg.TextCellValue(item.namaGudang ?? '-'),
            excel_pkg.IntCellValue(item.jumlah),
            excel_pkg.DoubleCellValue(item.hargaMasuk),
            excel_pkg.DoubleCellValue(item.hargaMasuk * item.jumlah),
          ]);
        }
      } else if (type == 'barang_keluar') {
        sheet.appendRow([
          excel_pkg.TextCellValue('No'),
          excel_pkg.TextCellValue('Tanggal'),
          excel_pkg.TextCellValue('Barang'),
          excel_pkg.TextCellValue('Pelanggan'),
          excel_pkg.TextCellValue('Gudang'),
          excel_pkg.TextCellValue('Jumlah'),
        ]);
        for (var i = 0; i < _barangKeluarList.length; i++) {
          final item = _barangKeluarList[i];
          sheet.appendRow([
            excel_pkg.IntCellValue(i + 1),
            excel_pkg.TextCellValue(
                DateFormat('dd/MM/yyyy').format(item.tanggalKeluar)),
            excel_pkg.TextCellValue(item.namaBarang ?? item.idBarang),
            excel_pkg.TextCellValue(item.namaPelanggan ?? 'Tidak diketahui'),
            excel_pkg.TextCellValue(item.namaGudang ?? '-'),
            excel_pkg.IntCellValue(item.jumlah),
          ]);
        }
      } else if (type == 'penjualan') {
        sheet.appendRow([
          excel_pkg.TextCellValue('No'),
          excel_pkg.TextCellValue('Tanggal'),
          excel_pkg.TextCellValue('ID Penjualan'),
          excel_pkg.TextCellValue('Pelanggan'),
          excel_pkg.TextCellValue('Total Harga'),
        ]);
        for (var i = 0; i < _penjualanList.length; i++) {
          final item = _penjualanList[i];
          sheet.appendRow([
            excel_pkg.IntCellValue(i + 1),
            excel_pkg.TextCellValue(
                DateFormat('dd/MM/yyyy HH:mm').format(item.tanggalPenjualan)),
            excel_pkg.TextCellValue(item.idPenjualan),
            excel_pkg.TextCellValue(item.namaPelanggan ?? 'Pelanggan Umum'),
            excel_pkg.DoubleCellValue(item.totalHarga),
          ]);
        }
      } else if (type == 'stok_barang') {
        sheet.appendRow([
          excel_pkg.TextCellValue('No'),
          excel_pkg.TextCellValue('Kode Barang'),
          excel_pkg.TextCellValue('Nama Barang'),
          excel_pkg.TextCellValue('Kategori'),
          excel_pkg.TextCellValue('Merek'),
          excel_pkg.TextCellValue('Stok'),
          excel_pkg.TextCellValue('Satuan'),
          excel_pkg.TextCellValue('Harga Beli'),
          excel_pkg.TextCellValue('Harga Jual'),
          excel_pkg.TextCellValue('Nilai Modal'),
          excel_pkg.TextCellValue('Nilai Jual'),
        ]);
        for (var i = 0; i < _barangList.length; i++) {
          final item = _barangList[i];
          sheet.appendRow([
            excel_pkg.IntCellValue(i + 1),
            excel_pkg.TextCellValue(item.idBarang),
            excel_pkg.TextCellValue(item.namaBarang),
            excel_pkg.TextCellValue(item.namaKategori ?? '-'),
            excel_pkg.TextCellValue(item.namaMerek ?? '-'),
            excel_pkg.IntCellValue(item.stok),
            excel_pkg.TextCellValue(item.satuan),
            excel_pkg.DoubleCellValue(item.hargaBeli),
            excel_pkg.DoubleCellValue(item.hargaJual),
            excel_pkg.DoubleCellValue(item.hargaBeli * item.stok),
            excel_pkg.DoubleCellValue(item.hargaJual * item.stok),
          ]);
        }
      }

      final bytes = excelFile.encode();
      if (bytes != null) {
        final directory = await getApplicationDocumentsDirectory();
        final laporanDir =
            Directory('${directory.path}/GoldenWheel/Laporan/Excel');
        if (!await laporanDir.exists()) {
          await laporanDir.create(recursive: true);
        }
        final fileName =
            'Laporan_${type}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
        final file = File('${laporanDir.path}/$fileName');
        await file.writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF22C55E),
              content: Text('Excel berhasil disimpan: $fileName'),
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                  label: 'OK', textColor: Colors.white, onPressed: () {}),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error export Excel: $e')),
        );
      }
    }
  }

  // ── Export to PDF ─────────────────────────────────────────────────────────
  Future<void> _exportToPdf(String type) async {
    try {
      final pdf = pw.Document();
      final goldPdf = PdfColor.fromHex('B8860B');

      if (type == 'barang_masuk') {
        final totalJumlah =
            _barangMasukList.fold<int>(0, (sum, item) => sum + item.jumlah);
        final totalNilai = _barangMasukList.fold<double>(
            0, (sum, item) => sum + (item.hargaMasuk * item.jumlah));
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (ctx) => [
            ..._buildPdfHeader('LAPORAN BARANG MASUK'),
            _buildPdfPeriodRow(),
            pw.SizedBox(height: 14),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                  color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: goldPdf),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.all(4),
              headers: [
                'No',
                'Tanggal',
                'Barang',
                'Pemasok',
                'Gudang',
                'Qty',
                'Harga',
                'Total'
              ],
              data: List.generate(_barangMasukList.length, (i) {
                final item = _barangMasukList[i];
                return [
                  '${i + 1}',
                  DateFormat('dd/MM/yy').format(item.tanggalMasuk),
                  item.namaBarang ?? item.idBarang,
                  item.namaPemasok ?? '-',
                  item.namaGudang ?? '-',
                  '${item.jumlah}',
                  _formatCurrency(item.hargaMasuk),
                  _formatCurrency(item.hargaMasuk * item.jumlah),
                ];
              }),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('FFF8DC'),
                borderRadius: pw.BorderRadius.circular(5),
                border: const pw.Border(
                  // Changed from BoxBorder to Border
                  left: pw.BorderSide(
                    color: PdfColors.grey200,
                    width: 1,
                  ),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Item: $totalJumlah pcs',
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Total Nilai: Rp ${_formatCurrency(totalNilai)}',
                      style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: goldPdf)),
                ],
              ),
            ),
            _buildPdfSignature(),
          ],
        ));
      } else if (type == 'barang_keluar') {
        final totalJumlah =
            _barangKeluarList.fold<int>(0, (sum, item) => sum + item.jumlah);
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (ctx) => [
            ..._buildPdfHeader('LAPORAN BARANG KELUAR'),
            _buildPdfPeriodRow(),
            pw.SizedBox(height: 14),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10,
                  color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: goldPdf),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.all(5),
              headers: [
                'No',
                'Tanggal',
                'Barang',
                'Pelanggan',
                'Gudang',
                'Jumlah'
              ],
              data: List.generate(_barangKeluarList.length, (i) {
                final item = _barangKeluarList[i];
                return [
                  '${i + 1}',
                  DateFormat('dd/MM/yyyy').format(item.tanggalKeluar),
                  item.namaBarang ?? item.idBarang,
                  item.namaPelanggan ?? 'Tidak diketahui',
                  item.namaGudang ?? '-',
                  '${item.jumlah}',
                ];
              }),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('FFF8DC'),
                  borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Text('Total Item Keluar: $totalJumlah pcs',
                  style: pw.TextStyle(
                      fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ),
            _buildPdfSignature(),
          ],
        ));
      } else if (type == 'penjualan') {
        final totalPenjualan = _penjualanList.fold<double>(
            0, (sum, item) => sum + item.totalHarga);
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (ctx) => [
            ..._buildPdfHeader('LAPORAN PENJUALAN'),
            _buildPdfPeriodRow(),
            pw.SizedBox(height: 14),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10,
                  color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: goldPdf),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.all(5),
              headers: [
                'No',
                'Tanggal',
                'ID Penjualan',
                'Pelanggan',
                'Total (Rp)'
              ],
              data: List.generate(_penjualanList.length, (i) {
                final item = _penjualanList[i];
                return [
                  '${i + 1}',
                  DateFormat('dd/MM/yyyy HH:mm').format(item.tanggalPenjualan),
                  item.idPenjualan,
                  item.namaPelanggan ?? 'Pelanggan Umum',
                  _formatCurrency(item.totalHarga),
                ];
              }),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('FFF8DC'),
                  borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Transaksi: ${_penjualanList.length}',
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Barang Terjual: $_totalBarangTerjual pcs',
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Total: Rp ${_formatCurrency(totalPenjualan)}',
                      style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: goldPdf)),
                ],
              ),
            ),
            _buildPdfSignature(),
          ],
        ));
      } else if (type == 'stok_barang') {
        final totalItem = _barangList.length;
        final totalStok =
            _barangList.fold<int>(0, (sum, item) => sum + item.stok);
        final totalNilaiBeli = _barangList.fold<double>(
            0, (sum, item) => sum + (item.hargaBeli * item.stok));
        final totalNilaiJual = _barangList.fold<double>(
            0, (sum, item) => sum + (item.hargaJual * item.stok));
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(40),
          build: (ctx) => [
            ..._buildPdfHeader('LAPORAN STOK BARANG'),
            pw.Text(
                'Dicetak: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 9)),
            pw.SizedBox(height: 14),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 8,
                  color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: goldPdf),
              cellStyle: const pw.TextStyle(fontSize: 7),
              cellPadding: const pw.EdgeInsets.all(3),
              headers: [
                'No',
                'Kode',
                'Nama Barang',
                'Kategori',
                'Merek',
                'Stok',
                'Satuan',
                'Harga Beli',
                'Harga Jual',
                'Nilai Modal',
                'Nilai Jual'
              ],
              data: List.generate(_barangList.length, (i) {
                final item = _barangList[i];
                return [
                  '${i + 1}',
                  item.idBarang,
                  item.namaBarang,
                  item.namaKategori ?? '-',
                  item.namaMerek ?? '-',
                  '${item.stok}',
                  item.satuan,
                  _formatCurrency(item.hargaBeli),
                  _formatCurrency(item.hargaJual),
                  _formatCurrency(item.hargaBeli * item.stok),
                  _formatCurrency(item.hargaJual * item.stok),
                ];
              }),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('FFF8DC'),
                  borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Item: $totalItem',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Total Stok: $totalStok pcs',
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Nilai Modal: Rp ${_formatCurrency(totalNilaiBeli)}',
                      style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('22C55E'))),
                  pw.Text('Nilai Jual: Rp ${_formatCurrency(totalNilaiJual)}',
                      style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: goldPdf)),
                ],
              ),
            ),
            _buildPdfSignature(),
          ],
        ));
      }

      final directory = await getApplicationDocumentsDirectory();
      final laporanDir = Directory('${directory.path}/GoldenWheel/Laporan/PDF');
      if (!await laporanDir.exists()) {
        await laporanDir.create(recursive: true);
      }
      final fileName =
          'Laporan_${type}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';
      final file = File('${laporanDir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFB8860B),
            content: Text('PDF disimpan: ${file.path}'),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Preview',
              textColor: Colors.white,
              onPressed: () async {
                try {
                  await Printing.layoutPdf(
                    onLayout: (format) async => pdf.save(),
                    name: fileName,
                  );
                } catch (_) {}
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error export PDF: $e')),
        );
      }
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

// ─── Reusable Widgets ────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final IconData icon;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final bool isWide;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.icon,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: isWide
          ? Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: 12,
                              color: accentColor.withOpacity(0.8))),
                      const SizedBox(height: 2),
                      Text(value,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFFFFF8DC)
                                : const Color(0xFF1C1B00),
                          ),
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
                const SizedBox(height: 10),
                Text(value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? const Color(0xFFFFF8DC)
                          : const Color(0xFF1C1B00),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(title,
                    style: TextStyle(
                        fontSize: 10, color: accentColor.withOpacity(0.8))),
              ],
            ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final int index;
  final Color accentColor;
  final IconData? icon;
  final String title;
  final String subtitle;
  final String? trailingTop;
  final Color? trailingTopColor;
  final String? trailingBottom;
  final Color? trailingBottomColor;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;

  const _TransactionCard({
    required this.index,
    required this.accentColor,
    this.icon,
    required this.title,
    required this.subtitle,
    this.trailingTop,
    this.trailingTopColor,
    this.trailingBottom,
    this.trailingBottomColor,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: icon != null
                ? Icon(icon, color: accentColor, size: 18)
                : Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: isDark
                        ? const Color(0xFFFFF8DC)
                        : const Color(0xFF3A2D00),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? const Color(0xFFCFBF80)
                        : const Color(0xFF9E7D00),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (trailingTop != null || trailingBottom != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (trailingTop != null)
                  Text(
                    trailingTop!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: trailingTopColor ??
                          (isDark
                              ? const Color(0xFFFFF8DC)
                              : const Color(0xFF3A2D00)),
                    ),
                  ),
                if (trailingBottom != null)
                  Text(
                    trailingBottom!,
                    style: TextStyle(
                      fontSize: 11,
                      color: trailingBottomColor ??
                          (isDark
                              ? const Color(0xFFCFBF80)
                              : const Color(0xFF9E7D00)),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _GoldButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color gold;
  final bool isDark;
  final VoidCallback onPressed;

  const _GoldButton({
    required this.label,
    required this.icon,
    required this.gold,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label,
            style:
                const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: isDark && gold == _goldBright
              ? const Color(0xFF3A2D00)
              : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
