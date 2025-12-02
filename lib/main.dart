// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profile_page.dart';

import 'login_page.dart'; // Pastikan file ini tetap ada di folder lib kamu

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- LOGIKA INITIALISASI FIREBASE ---
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDl6n0l7sMAib-PDhb0ZMuc9JZ3Pn0Zz6M",
        appId: "1:1044767864666:web:19e99b60b19b038a4fa563",
        messagingSenderId: "1044767864666",
        projectId: "aplikasi-tabungan-94e44",
        authDomain: "aplikasi-tabungan-94e44.firebaseapp.com",
        storageBucket: "aplikasi-tabungan-94e44.firebasestorage.app",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

// --- MODEL DATA ---
class Transaksi {
  final String id;
  final String judul;
  final double nominal;
  final DateTime tanggal;
  final String tipe;
  final String kategori;

  Transaksi({
    required this.id,
    required this.judul,
    required this.nominal,
    required this.tanggal,
    required this.tipe,
    required this.kategori,
  });

  factory Transaksi.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Transaksi(
      id: doc.id,
      judul: data['judul'] ?? '',
      nominal: (data['nominal'] ?? 0).toDouble(),
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      tipe: data['tipe'] ?? 'pengeluaran',
      kategori: data['kategori'] ?? 'Lainnya',
    );
  }
}

// --- HELPER IKON KATEGORI ---
IconData getIconKategori(String kategori) {
  switch (kategori) {
    case 'Makanan':
      return Icons.restaurant;
    case 'Transport':
      return Icons.directions_car;
    case 'Belanja':
      return Icons.shopping_bag;
    case 'Tagihan':
      return Icons.receipt_long;
    case 'Hiburan':
      return Icons.movie;
    case 'Kesehatan':
      return Icons.local_hospital;
    case 'Gaji':
      return Icons.work;
    case 'Bonus':
      return Icons.card_giftcard;
    case 'Investasi':
      return Icons.trending_up;
    default:
      return Icons.category;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
          primary: const Color(0xFF6C63FF),
          secondary: const Color(0xFF34D399),
          error: const Color(0xFFEF4444),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
      ),
      // Ubah home ke SplashScreen
      home: const SplashScreen(),
    );
  }
}

// --- SPLASH SCREEN WIDGET ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Animasi Logo
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    // Timer untuk pindah halaman setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthGate()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6C63FF), // Warna Branding
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // LOGO DUMMY (Ganti dengan SvgPicture.asset jika sudah ada SVG)
            ScaleTransition(
              scale: _scaleAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/Coin.png',
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Text Nama Aplikasi
            FadeTransition(
              opacity: _fadeAnimation,
              child: const Text(
                "SmartSave",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 5),
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                "Kelola Tabunganmu",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 50),
            // Loading Indicator Kecil
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- AUTH GATE (PENGGANTI STREAM BUILDER DI MYAPP) ---
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Kita tidak butuh loading spinner di sini karena sudah ada Splash Screen
        if (snapshot.hasData) {
          return const DashboardPage();
        }
        return const LoginPage();
      },
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final GlobalKey<ToastNotifikasiState> _toastKey =
      GlobalKey<ToastNotifikasiState>();

  // --- PERUBAHAN: DEFAULT JADI FALSE (HIDDEN) ---
  bool _isNominalVisible = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // --- LOGIKA FIRESTORE ---
  CollectionReference get _transaksiCollection {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser!.uid)
        .collection('transaksi');
  }

  Future<void> _tambahTransaksi(
    String judul,
    double nominal,
    String tipe,
    String kategori,
    DateTime tanggal,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transaksi')
          .add({
            'judul': judul.isEmpty ? 'Tanpa Keterangan' : judul,
            'nominal': nominal,
            'tanggal': Timestamp.fromDate(tanggal),
            'tipe': tipe,
            'kategori': kategori,
          });
      _toastKey.currentState?.show("Data Berhasil Disimpan!");
    } catch (e) {
      _toastKey.currentState?.show("Gagal: $e", isError: true);
    }
  }

  Future<void> _hapusTransaksi(String id) async {
    await _transaksiCollection.doc(id).delete();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  // --- HELPERS HITUNGAN ---
  double _hitungTotalBulanIni(List<Transaksi> data, String tipe) {
    DateTime now = DateTime.now();
    return data
        .where(
          (tx) =>
              tx.tipe == tipe &&
              tx.tanggal.month == now.month &&
              tx.tanggal.year == now.year,
        )
        .fold(0.0, (sum, item) => sum + item.nominal);
  }

  double _hitungNetTabunganPerBulan(
    List<Transaksi> data,
    int bulan,
    int tahun,
  ) {
    double masuk = data
        .where(
          (tx) =>
              tx.tipe == 'pemasukan' &&
              tx.tanggal.month == bulan &&
              tx.tanggal.year == tahun,
        )
        .fold(0.0, (sum, item) => sum + item.nominal);
    double keluar = data
        .where(
          (tx) =>
              tx.tipe == 'pengeluaran' &&
              tx.tanggal.month == bulan &&
              tx.tanggal.year == tahun,
        )
        .fold(0.0, (sum, item) => sum + item.nominal);
    return masuk - keluar;
  }

  double _hitungNetTabunganBulanLalu(List<Transaksi> data) {
    final now = DateTime.now();
    int bulanLalu = now.month - 1;
    int tahunLalu = now.year;
    if (bulanLalu == 0) {
      bulanLalu = 12;
      tahunLalu = now.year - 1;
    }
    return _hitungNetTabunganPerBulan(data, bulanLalu, tahunLalu);
  }

  String formatRupiah(double number) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(number).replaceAll(',', '.');
  }

  String formatRupiahShort(double number) {
    if (number.abs() >= 1000000) {
      return 'Rp ${(number.abs() / 1000000).toStringAsFixed(1)}jt';
    } else if (number.abs() >= 1000) {
      return 'Rp ${(number.abs() / 1000).toStringAsFixed(0)}rb';
    }
    return 'Rp ${number.abs().toInt()}';
  }

  void _showAddTransactionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => InputModal(onSimpan: _tambahTransaksi),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return StreamBuilder<QuerySnapshot>(
      stream: _transaksiCollection
          .orderBy('tanggal', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final List<Transaksi> listTransaksi =
            snapshot.data?.docs
                .map((doc) => Transaksi.fromFirestore(doc))
                .toList() ??
            [];

        double pemasukanBulanIni = _hitungTotalBulanIni(
          listTransaksi,
          'pemasukan',
        );
        double pengeluaranBulanIni = _hitungTotalBulanIni(
          listTransaksi,
          'pengeluaran',
        );
        double sisaTabunganBulanIni = pemasukanBulanIni - pengeluaranBulanIni;

        final recentTransaksi = listTransaksi.take(5).toList();

        return Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // 1. HEADER
                  SliverAppBar(
                    expandedHeight: 220,
                    floating: false,
                    pinned: true,
                    backgroundColor: const Color(0xFF7C3AED),
                    elevation: 0,

                    actions: [
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.more_vert,
                            color: Colors.white,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          onSelected: (value) {
                            if (value == 'logout') {
                              _logout(); // Ini memanggil fungsi logout yang ada di main.dart
                            } else if (value == 'profile') {
                              // NAVIGASI KE HALAMAN PROFIL
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ProfilePage(),
                                ),
                              );
                            }
                          },
                          itemBuilder: (BuildContext context) =>
                              <PopupMenuEntry<String>>[
                                // ITEM 1: LIHAT PROFIL (Sekarang bisa diklik)
                                PopupMenuItem<String>(
                                  value:
                                      'profile', // Value ini penting untuk onSelected
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFF7C3AED,
                                          ).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.person,
                                          color: Color(0xFF7C3AED),
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currentUser?.displayName ?? 'User',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "Lihat Profil",
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const PopupMenuDivider(),
                                PopupMenuItem<String>(
                                  value: 'logout',
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.logout,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Logout',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                        ),
                      ),
                    ],

                    flexibleSpace: LayoutBuilder(
                      builder: (context, constraints) {
                        final screenWidth = MediaQuery.of(context).size.width;
                        final isSmallScreen = screenWidth < 360;
                        final isMediumScreen =
                            screenWidth >= 360 && screenWidth < 600;

                        final labelFontSize = isSmallScreen
                            ? 12.0
                            : (isMediumScreen ? 14.0 : 16.0);
                        final nominalFontSize = isSmallScreen
                            ? 28.0
                            : (isMediumScreen ? 34.0 : 42.0);

                        final double top = constraints.biggest.height;
                        final double expandedHeight = 220;
                        final double collapsedHeight =
                            kToolbarHeight + MediaQuery.of(context).padding.top;
                        final double collapseRatio =
                            ((top - collapsedHeight) /
                                    (expandedHeight - collapsedHeight))
                                .clamp(0.0, 1.0);

                        final bool isCollapsed = collapseRatio < 0.1;

                        return FlexibleSpaceBar(
                          title: isCollapsed
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Total Tabungan',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.9,
                                            ),
                                            fontSize: isSmallScreen ? 9 : 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _isNominalVisible
                                              ? formatRupiah(
                                                  sisaTabunganBulanIni,
                                                )
                                              : 'Rp ••••••••',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: isSmallScreen ? 13 : 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isNominalVisible =
                                              !_isNominalVisible;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Icon(
                                          _isNominalVisible
                                              ? Icons.visibility_rounded
                                              : Icons.visibility_off_rounded,
                                          color: Colors.white.withOpacity(0.9),
                                          size: isSmallScreen ? 14 : 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : null,
                          titlePadding: const EdgeInsets.only(
                            left: 16,
                            bottom: 14,
                          ),
                          centerTitle: false,
                          background: Stack(
                            children: [
                              // Background Gradient
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF6C63FF),
                                      Color(0xFF6C63FF),
                                      Color(0xFF6C63FF),
                                    ],
                                  ),
                                ),
                              ),

                              // Dekorasi Lingkaran
                              Positioned(
                                top: -40,
                                right: -40,
                                child: Container(
                                  width: isSmallScreen ? 100 : 150,
                                  height: isSmallScreen ? 100 : 150,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 60,
                                left: -30,
                                child: Container(
                                  width: isSmallScreen ? 50 : 80,
                                  height: isSmallScreen ? 50 : 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.08),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 80,
                                right: 50,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                              ),

                              // Konten Utama dengan Fade berdasarkan scroll
                              Opacity(
                                opacity: collapseRatio,
                                child: SafeArea(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      20,
                                      MediaQuery.of(context).padding.top + 20,
                                      20,
                                      70,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Spacer(),
                                        // Label
                                        Text(
                                          'Total Tabungan Bulan Ini',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.85,
                                            ),
                                            fontSize: labelFontSize,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        SizedBox(
                                          height: isSmallScreen ? 6 : 10,
                                        ),

                                        // Nominal dengan tombol mata
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            // Nominal Text
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                              transitionBuilder:
                                                  (child, animation) {
                                                    return FadeTransition(
                                                      opacity: animation,
                                                      child: SlideTransition(
                                                        position: Tween<Offset>(
                                                          begin: const Offset(
                                                            0,
                                                            0.3,
                                                          ),
                                                          end: Offset.zero,
                                                        ).animate(animation),
                                                        child: child,
                                                      ),
                                                    );
                                                  },
                                              child: Text(
                                                _isNominalVisible
                                                    ? formatRupiah(
                                                        sisaTabunganBulanIni,
                                                      )
                                                    : 'Rp ••••••••',
                                                key: ValueKey<bool>(
                                                  _isNominalVisible,
                                                ),
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: nominalFontSize,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 1,
                                                ),
                                              ),
                                            ),

                                            SizedBox(
                                              width: isSmallScreen ? 10 : 14,
                                            ),

                                            // Tombol Mata
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _isNominalVisible =
                                                      !_isNominalVisible;
                                                });
                                              },
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                padding: EdgeInsets.all(
                                                  isSmallScreen ? 8 : 10,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(
                                                        _isNominalVisible
                                                            ? 0.2
                                                            : 0.3,
                                                      ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: Colors.white
                                                        .withOpacity(0.3),
                                                    width: 1,
                                                  ),
                                                ),
                                                child: AnimatedSwitcher(
                                                  duration: const Duration(
                                                    milliseconds: 200,
                                                  ),
                                                  transitionBuilder:
                                                      (child, animation) {
                                                        return ScaleTransition(
                                                          scale: animation,
                                                          child: child,
                                                        );
                                                      },
                                                  child: Icon(
                                                    _isNominalVisible
                                                        ? Icons
                                                              .visibility_rounded
                                                        : Icons
                                                              .visibility_off_rounded,
                                                    key: ValueKey<bool>(
                                                      _isNominalVisible,
                                                    ),
                                                    color: Colors.white,
                                                    size: isSmallScreen
                                                        ? 20
                                                        : 24,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // Layer Waves
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: CustomPaint(
                                  size: const Size(double.infinity, 60),
                                  painter: MultiWavePainter(
                                    color: Colors.white.withOpacity(0.1),
                                    waveType: 1,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: CustomPaint(
                                  size: const Size(double.infinity, 50),
                                  painter: MultiWavePainter(
                                    color: Colors.white.withOpacity(0.2),
                                    waveType: 2,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: CustomPaint(
                                  size: const Size(double.infinity, 40),
                                  painter: MultiWavePainter(
                                    color: Colors.white.withOpacity(0.35),
                                    waveType: 3,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: -1,
                                left: 0,
                                right: 0,
                                child: CustomPaint(
                                  size: const Size(double.infinity, 30),
                                  painter: MultiWavePainter(
                                    color: const Color(0xFFF8FAFC),
                                    waveType: 4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // 2. MENU, GRAFIK
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.05,
                        vertical: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildModernCard(
                                  context,
                                  'Pemasukan',
                                  pemasukanBulanIni,
                                  Icons.trending_up_rounded,
                                  const Color(0xFF34D399),
                                  () => _navigateToTransaction(
                                    context,
                                    'pemasukan',
                                  ),
                                ),
                              ),
                              SizedBox(width: size.width * 0.03),
                              Expanded(
                                child: _buildModernCard(
                                  context,
                                  'Pengeluaran',
                                  pengeluaranBulanIni,
                                  Icons.trending_down_rounded,
                                  const Color(0xFFEF4444),
                                  () => _navigateToTransaction(
                                    context,
                                    'pengeluaran',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: size.height * 0.03),
                          _buildChartSection(context, listTransaksi),
                          SizedBox(height: size.height * 0.03),
                          _buildEstimasiSection(context, listTransaksi),
                          const SizedBox(height: 20),
                          const Text(
                            "Riwayat Terbaru",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),

                  // 3. DAFTAR TRANSAKSI
                  recentTransaksi.isEmpty
                      ? SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.05,
                              vertical: 20,
                            ),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_rounded,
                                    size: 60,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Belum ada transaksi",
                                    style: TextStyle(color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            return TransactionItem(
                              item: recentTransaksi[index],
                            );
                          }, childCount: recentTransaksi.length),
                        ),

                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
              ToastNotifikasi(key: _toastKey),
            ],
          ),

          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddTransactionModal(context),
            backgroundColor: Theme.of(context).colorScheme.primary,
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }

  Widget _buildModernCard(
    BuildContext context,
    String title,
    double value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatRupiahShort(value),
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Lihat Semua',
                  style: TextStyle(color: Colors.grey[500], fontSize: 11),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 10,
                  color: Colors.grey[500],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(
    BuildContext context,
    List<Transaksi> listTransaksi,
  ) {
    double minNet = 0;
    double maxNet = 0;

    final chartData = List.generate(12, (index) {
      int bulan = index + 1;
      double net = _hitungNetTabunganPerBulan(
        listTransaksi,
        bulan,
        DateTime.now().year,
      );
      if (net < minNet) minNet = net;
      if (net > maxNet) maxNet = net;
      return FlSpot(bulan.toDouble(), net);
    });

    final yPadding = (maxNet - minNet).abs() * 0.1;
    final minY = minNet - yPadding;
    final maxY = maxNet + yPadding;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grafik Tabungan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Tahun ${DateFormat('yyyy', 'id_ID').format(DateTime.now())}',
                  style: const TextStyle(
                    color: Color(0xFF6C63FF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) =>
                        const Color(0xFF2D3748).withOpacity(0.9),
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                      return touchedSpots.map((spot) {
                        double nominalSekarang = spot.y;
                        int bulanSekarang = spot.x.toInt();
                        int tahunSekarang = DateTime.now().year;
                        double nominalBulanLalu = (bulanSekarang > 1)
                            ? _hitungNetTabunganPerBulan(
                                listTransaksi,
                                bulanSekarang - 1,
                                tahunSekarang,
                              )
                            : 0;
                        double selisih = nominalSekarang - nominalBulanLalu;
                        String tanda = selisih >= 0 ? "+" : "";
                        Color warnaSelisih = selisih >= 0
                            ? Colors.greenAccent
                            : Colors.redAccent;
                        String textSelisih = selisih >= 0 ? "Naik" : "Turun";

                        return LineTooltipItem(
                          '${formatRupiahShort(nominalSekarang)}\n',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          children: [
                            if (bulanSekarang > 1)
                              TextSpan(
                                text:
                                    '$tanda${formatRupiahShort(selisih).replaceAll('Rp ', '')} ($textSelisih)',
                                style: TextStyle(
                                  color: warnaSelisih,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withOpacity(0.1),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        const months = [
                          'Jan',
                          'Feb',
                          'Mar',
                          'Apr',
                          'Mei',
                          'Jun',
                          'Jul',
                          'Agu',
                          'Sep',
                          'Okt',
                          'Nov',
                          'Des',
                        ];
                        int index = value.toInt() - 1;
                        if (index >= 0 && index < 12) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              months[index],
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 1,
                maxX: 12,
                minY: minY,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData,
                    isCurved: true,
                    color: const Color(0xFF6C63FF),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: const Color(0xFF6C63FF),
                          ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF6C63FF).withOpacity(0.3),
                          const Color(0xFF6C63FF).withOpacity(0.05),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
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

  Widget _buildEstimasiSection(
    BuildContext context,
    List<Transaksi> listTransaksi,
  ) {
    double netTabunganBulanLalu = _hitungNetTabunganBulanLalu(listTransaksi);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF34D399).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.savings,
              color: Color(0xFF34D399),
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimasi Tabungan 6 Bulan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Berdasarkan tren bulan lalu',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            formatRupiahShort(netTabunganBulanLalu * 6),
            style: const TextStyle(
              color: Color(0xFF34D399),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToTransaction(BuildContext context, String tipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanTransaksi(
          judulHalaman: tipe == 'pemasukan'
              ? 'Riwayat Pemasukan'
              : 'Riwayat Pengeluaran',
          tipeTransaksi: tipe,
          onTambah: _tambahTransaksi,
          onHapus: _hapusTransaksi,
        ),
      ),
    );
  }
}

// --- ITEM TRANSAKSI WIDGET (REUSABLE) ---
class TransactionItem extends StatelessWidget {
  final Transaksi item;
  final VoidCallback? onTap;

  const TransactionItem({super.key, required this.item, this.onTap});

  String formatRupiah(double number) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(number).replaceAll(',', '.');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color:
                  (item.tipe == 'pemasukan'
                          ? const Color(0xFF34D399)
                          : const Color(0xFFEF4444))
                      .withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              getIconKategori(item.kategori),
              color: item.tipe == 'pemasukan'
                  ? const Color(0xFF34D399)
                  : const Color(0xFFEF4444),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul.isNotEmpty ? item.judul : item.kategori,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat(
                    'dd MMM yyyy • HH:mm',
                    'id_ID',
                  ).format(item.tanggal),
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            formatRupiah(item.nominal),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: item.tipe == 'pemasukan'
                  ? const Color(0xFF34D399)
                  : const Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }
}

// --- MODAL INPUT TERPISAH ---
class InputModal extends StatefulWidget {
  final Function(String, double, String, String, DateTime) onSimpan;
  final String? initialTipe;

  const InputModal({super.key, required this.onSimpan, this.initialTipe});

  @override
  State<InputModal> createState() => _InputModalState();
}

class _InputModalState extends State<InputModal> {
  late String selectedTipe;
  final TextEditingController judulController = TextEditingController();
  final TextEditingController nominalController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  String selectedKategori = 'Lainnya';
  final List<String> kategoriPengeluaran = [
    'Makanan',
    'Transport',
    'Belanja',
    'Tagihan',
    'Hiburan',
    'Kesehatan',
    'Lainnya',
  ];
  final List<String> kategoriPemasukan = [
    'Gaji',
    'Bonus',
    'Investasi',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    selectedTipe = widget.initialTipe ?? 'pengeluaran';
    selectedKategori = selectedTipe == 'pengeluaran'
        ? kategoriPengeluaran.first
        : kategoriPemasukan.first;
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    Color color = selectedTipe == 'pemasukan'
        ? const Color(0xFF34D399)
        : const Color(0xFFEF4444);
    List<String> listKategori = selectedTipe == 'pemasukan'
        ? kategoriPemasukan
        : kategoriPengeluaran;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(
        25,
        25,
        25,
        MediaQuery.of(context).viewInsets.bottom + 25,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          Text(
            'Catat Transaksi',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 20),
          // TIPE TOGGLE
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Expanded(child: _buildToggleBtn('Pengeluaran', 'pengeluaran')),
                Expanded(child: _buildToggleBtn('Pemasukan', 'pemasukan')),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // NOMINAL
          TextField(
            controller: nominalController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixText: 'Rp ',
              hintText: '0',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: color, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // KATEGORI DROPDOWN
          DropdownButtonFormField<String>(
            value: selectedKategori,
            decoration: InputDecoration(
              labelText: 'Kategori',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              prefixIcon: Icon(getIconKategori(selectedKategori), color: color),
            ),
            items: listKategori
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => selectedKategori = v!),
          ),
          const SizedBox(height: 15),
          // KETERANGAN
          TextField(
            controller: judulController,
            decoration: InputDecoration(
              labelText: 'Catatan (Opsional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              prefixIcon: const Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (nominalController.text.isNotEmpty) {
                  double? nominal = double.tryParse(
                    nominalController.text.replaceAll('.', ''),
                  );
                  if (nominal != null && nominal > 0) {
                    widget.onSimpan(
                      judulController.text,
                      nominal,
                      selectedTipe,
                      selectedKategori,
                      selectedDate,
                    );
                    Navigator.pop(context);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Simpan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(String label, String value) {
    bool isSelected = selectedTipe == value;
    Color activeColor = value == 'pemasukan'
        ? const Color(0xFF34D399)
        : const Color(0xFFEF4444);
    return GestureDetector(
      onTap: () => setState(() {
        selectedTipe = value;
        selectedKategori = value == 'pemasukan'
            ? kategoriPemasukan.first
            : kategoriPengeluaran.first;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? activeColor : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

// --- HALAMAN DETAIL TRANSAKSI ---
class HalamanTransaksi extends StatelessWidget {
  final String judulHalaman;
  final String tipeTransaksi;
  final Function(String, double, String, String, DateTime) onTambah;
  final Function(String) onHapus;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  HalamanTransaksi({
    super.key,
    required this.judulHalaman,
    required this.tipeTransaksi,
    required this.onTambah,
    required this.onHapus,
  });

  String formatRupiah(double number) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(number);
  }

  @override
  Widget build(BuildContext context) {
    final bool isPemasukan = tipeTransaksi == 'pemasukan';
    final Color primaryColor = isPemasukan
        ? const Color(0xFF00C896)
        : const Color(0xFFFF6B6B);
    final Color secondaryColor = isPemasukan
        ? const Color(0xFF00A67E)
        : const Color(0xFFEE5252);
    final Color lightColor = isPemasukan
        ? const Color(0xFFE8FBF5)
        : const Color(0xFFFFF0F0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black87,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          judulHalaman,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .collection('transaksi')
            .orderBy('tanggal', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: primaryColor,
                strokeWidth: 3,
              ),
            );
          }

          final List<Transaksi> allData =
              snapshot.data?.docs
                  .map((doc) => Transaksi.fromFirestore(doc))
                  .toList() ??
              [];

          final filteredData = allData
              .where((tx) => tx.tipe == tipeTransaksi)
              .toList();
          final total = filteredData.fold(
            0.0,
            (sum, item) => sum + item.nominal,
          );

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                padding: const EdgeInsets.all(0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryColor, secondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -30,
                      right: -30,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -20,
                      left: -20,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          Text(
                            'Total $judulHalaman',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatRupiah(total),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      'Riwayat Transaksi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[800],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: lightColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Terbaru',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: filteredData.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: lightColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isPemasukan
                                    ? Icons.account_balance_wallet_outlined
                                    : Icons.shopping_bag_outlined,
                                size: 50,
                                color: primaryColor.withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Belum ada riwayat',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap + untuk menambah $judulHalaman',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: filteredData.length,
                        itemBuilder: (context, index) {
                          final item = filteredData[index];
                          return Dismissible(
                            key: Key(item.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (direction) async {
                              return await showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    title: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.red[50],
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.delete_outline,
                                            color: Colors.red[400],
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Text(
                                          "Hapus?",
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ],
                                    ),
                                    content: const Text(
                                      "Yakin ingin menghapus data ini?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(false),
                                        child: Text(
                                          "Batal",
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red[400],
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: const Text(
                                          "Hapus",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            onDismissed: (direction) {
                              onHapus(item.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      const Text('Data berhasil dihapus'),
                                    ],
                                  ),
                                  backgroundColor: Colors.red[400],
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  margin: const EdgeInsets.all(16),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            background: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.red[300]!, Colors.red[400]!],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: lightColor,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      isPemasukan
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      color: primaryColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.kategori,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today_rounded,
                                              size: 12,
                                              color: Colors.grey[400],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              DateFormat(
                                                'dd MMM yyyy',
                                              ).format(item.tanggal),
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: lightColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${isPemasukan ? '+' : '-'}${formatRupiah(item.nominal)}',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) =>
                  InputModal(onSimpan: onTambah, initialTipe: tipeTransaksi),
            );
          },
          backgroundColor: primaryColor,
          elevation: 0,
          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
          label: const Text(
            'Tambah',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class ToastNotifikasi extends StatefulWidget {
  const ToastNotifikasi({super.key});
  @override
  State<ToastNotifikasi> createState() => ToastNotifikasiState();
}

class ToastNotifikasiState extends State<ToastNotifikasi>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  String _message = '';
  bool _isError = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _offsetAnimation =
        Tween<Offset>(begin: const Offset(1.5, 0.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.elasticOut,
            reverseCurve: Curves.easeIn,
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void show(String message, {bool isError = false}) {
    setState(() {
      _message = message;
      _isError = isError;
    });
    _controller.forward();
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) _controller.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60,
      right: 20,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: _isError
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF34D399),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  _isError ? Icons.error_outline : Icons.check_circle_outline,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Text(
                  _message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MultiWavePainter extends CustomPainter {
  final Color color;
  final int waveType;

  MultiWavePainter({required this.color, required this.waveType});

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    var path = Path();

    switch (waveType) {
      case 1:
        path.moveTo(0, size.height);
        path.lineTo(0, size.height * 0.8);
        path.quadraticBezierTo(
          size.width * 0.3,
          size.height * 0.2,
          size.width * 0.6,
          size.height * 0.5,
        );
        path.quadraticBezierTo(
          size.width * 0.85,
          size.height * 0.75,
          size.width,
          size.height * 0.3,
        );
        path.lineTo(size.width, size.height);
        break;

      case 2:
        path.moveTo(0, size.height);
        path.lineTo(0, size.height * 0.6);
        path.quadraticBezierTo(
          size.width * 0.25,
          size.height * 0.9,
          size.width * 0.5,
          size.height * 0.4,
        );
        path.quadraticBezierTo(
          size.width * 0.75,
          size.height * 0.0,
          size.width,
          size.height * 0.5,
        );
        path.lineTo(size.width, size.height);
        break;

      case 3:
        path.moveTo(0, size.height);
        path.lineTo(0, size.height * 0.5);
        path.cubicTo(
          size.width * 0.2,
          size.height * 0.8,
          size.width * 0.4,
          size.height * 0.1,
          size.width * 0.6,
          size.height * 0.5,
        );
        path.quadraticBezierTo(
          size.width * 0.8,
          size.height * 0.8,
          size.width,
          size.height * 0.4,
        );
        path.lineTo(size.width, size.height);
        break;

      case 4:
        path.moveTo(0, size.height);
        path.lineTo(0, size.height * 0.6);
        path.quadraticBezierTo(
          size.width * 0.5,
          -size.height * 0.2,
          size.width,
          size.height * 0.6,
        );
        path.lineTo(size.width, size.height);
        break;
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
