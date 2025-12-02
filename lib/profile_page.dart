// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart'; // Import untuk SystemChrome
import 'login_page.dart'; // Asumsi file ini ada

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Warna-warna utama untuk tema modern
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color primaryColorDark = Color(0xFF5A52D5);
  static const Color accentColor = Color(0xFF10B981);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color backgroundColor = Color(0xFFF8F9FE);
  
  // Tinggi Wave CustomPainter (harus lebih kecil dari SliverAppBar)
  static const double waveHeight = 50.0;


  @override
  void initState() {
    super.initState();
    // Untuk memastikan status bar transparan saat header ungu full
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    // Kembalikan status bar ke default saat keluar
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    _animationController.dispose();
    super.dispose();
  }

  String formatRupiah(double number) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(number).replaceAll(',', '.');
  }

  // Menghapus _getTotalTabunganStream() karena data saldo tidak lagi ditampilkan di sini

  // Menghapus _getStatistikStream() karena data pemasukan/pengeluaran tidak lagi ditampilkan di sini
  // Kita biarkan fungsi ini kosong agar kompilasi tidak error jika ada referensi,
  // namun isinya hanya dummy karena tidak digunakan.
  Stream<Map<String, double>> _getStatistikStream() {
    return Stream.value({'pemasukan': 0.0, 'pengeluaran': 0.0});
  }
  
  // Menghapus _getTotalTabunganStream()
  Stream<double> _getTotalTabunganStream() {
    return Stream.value(0.0);
  }


  Future<void> _editUsername() async {
    final User? updatedUser = FirebaseAuth.instance.currentUser;
    final TextEditingController nameController = TextEditingController(text: updatedUser?.displayName ?? "");
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.all(20),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.edit, color: primaryColor, size: 24),
            ),
            const SizedBox(width: 12),
            const Text("Ganti Username", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            hintText: "Masukkan username baru",
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder:  OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: primaryColor, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal", style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && updatedUser != null) {
                try {
                  await updatedUser.updateDisplayName(nameController.text.trim());
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {}); 
                    _showSnackBar("Username berhasil diganti", Colors.green);
                  }
                } catch (e) {
                  _showSnackBar("Gagal: $e", Colors.red);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  Future<void> _editPassword() async {
    final TextEditingController passController = TextEditingController();
    final TextEditingController confirmPassController = TextEditingController();
    bool obscurePass = true;
    bool obscureConfirm = true;
    
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.lock_outline, color: primaryColor, size: 24),
              ),
              const SizedBox(width: 12),
              const Text("Ganti Password", style: TextStyle(fontSize: 18)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Anda akan diminta login ulang setelah mengganti password",
                          style: TextStyle(fontSize: 12, color: Colors.orange[900]),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passController,
                  obscureText: obscurePass,
                  decoration: InputDecoration(
                    labelText: "Password Baru",
                    hintText: "Minimal 6 karakter",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(obscurePass ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setDialogState(() => obscurePass = !obscurePass),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPassController,
                  obscureText: obscureConfirm,
                  decoration: InputDecoration(
                    labelText: "Konfirmasi Password",
                    hintText: "Ketik ulang password baru",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(obscureConfirm ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setDialogState(() => obscureConfirm = !obscureConfirm),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Batal", style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () async {
                if (passController.text.length < 6) {
                  _showSnackBar("Password minimal 6 karakter", Colors.orange);
                  return;
                }
                
                if (passController.text != confirmPassController.text) {
                  _showSnackBar("Password tidak cocok!", Colors.red);
                  return;
                }
                
                try {
                  await currentUser?.updatePassword(passController.text);
                  
                  if (mounted) {
                    Navigator.pop(context);
                    _showSnackBar("Password berhasil diganti. Silakan Login Ulang.", Colors.green);
                    
                    await FirebaseAuth.instance.signOut();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                      (route) => false,
                    );
                  }
                } on FirebaseAuthException catch (e) {
                  String err = "Gagal mengganti password";
                  if (e.code == 'requires-recent-login') {
                    err = "Waktu sesi habis. Silakan Logout & Login ulang dulu.";
                  }
                  _showSnackBar(err, Colors.red);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    bool confirm = await _showConfirmDialog(
      title: "Konfirmasi Logout",
      message: "Apakah Anda yakin ingin keluar dari akun?",
      confirmText: "Logout",
      isDestructive: false,
      icon: Icons.logout,
    );

    if (confirm) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    bool confirm = await _showConfirmDialog(
      title: "Hapus Akun Permanen",
      message: "PERINGATAN: Semua data transaksi akan dihapus permanen dan tidak dapat dikembalikan. Anda yakin?",
      confirmText: "Hapus Sekarang",
      isDestructive: true,
      icon: Icons.warning_amber_rounded,
    );

    if (confirm && currentUser != null) {
      setState(() => _isLoading = true);
      try {
        final uid = currentUser!.uid;
        // 1. Hapus semua transaksi
        var collection = FirebaseFirestore.instance.collection('users').doc(uid).collection('transaksi');
        var snapshots = await collection.get();
        WriteBatch batch = FirebaseFirestore.instance.batch();
        for (var doc in snapshots.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();

        // 2. Hapus dokumen pengguna di Firestore (opsional tapi disarankan)
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();

        // 3. Hapus akun Auth
        await currentUser!.delete();

        if (mounted) {
          _showSnackBar("Akun berhasil dihapus. Sampai jumpa!", Colors.green);
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          String msg = "Gagal hapus akun: ${e.message}";
          if (e.code == 'requires-recent-login') {
            msg = "Demi keamanan, silakan Logout & Login ulang dulu sebelum menghapus akun.";
          }
          _showSnackBar(msg, Colors.red);
        }
      } catch (e) {
        if (mounted) {
          _showSnackBar("Terjadi kesalahan: $e", Colors.red);
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    required bool isDestructive,
    required IconData icon,
  }) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDestructive ? Colors.red[50] : primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isDestructive ? Colors.red : primaryColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18), textAlign: TextAlign.center),
          ],
        ),
        content: Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Batal", style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive ? errorColor : primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == Colors.green ? Icons.check_circle : Icons.error,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? liveUser = FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: primaryColor))
        : FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // --- SLIVER APP BAR BARU (Customized) ---
                SliverAppBar(
                  expandedHeight: 200, // Dikurangi karena tidak ada saldo besar di bawah
                  pinned: true,
                  backgroundColor: primaryColor,
                  elevation: 0,
                  // Title disembunyikan agar tampilan di background tetap fokus
                  title: const Text("Profil", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsets.only(bottom: 16, left: 20),
                    centerTitle: false,
                    // Title di FlexibleSpaceBar diatur agar tidak mengganggu background
                    title: const SizedBox.shrink(),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [primaryColor, primaryColorDark],
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Efek Cahaya/Blob
                          Positioned(
                            top: -50, right: -50,
                            child: Container(
                              width: 150, height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                          ),
                          
                          // --- Konten Utama Header (Avatar dan Nama) ---
                          // Konten diposisikan 80px dari atas
                          Positioned(
                            top: 80, 
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // 1. Avatar dan Nama (Sejajar)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Avatar
                                    Hero(
                                      tag: 'profile-avatar',
                                      child: Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                        child: const Icon(Icons.person, size: 30, color: primaryColor),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Nama
                                    Text(
                                      liveUser?.displayName ?? "Pengguna",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                // Saldo di bawah nama dihapus
                              ],
                            ),
                          ),
                          
                          // --- LAYER WAVE DI BAGIAN BAWAH HEADER ---
                          // Layer wave (4 layer untuk efek kedalaman)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: CustomPaint(
                              size: const Size(double.infinity, waveHeight),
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
                              size: const Size(double.infinity, waveHeight - 10),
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
                              size: const Size(double.infinity, waveHeight - 20),
                              painter: MultiWavePainter(
                                color: Colors.white.withOpacity(0.35),
                                waveType: 3,
                              ),
                            ),
                          ),
                          // Wave Paling Depan (Warna Background)
                          Positioned(
                            bottom: -1,
                            left: 0,
                            right: 0,
                            child: CustomPaint(
                              size: const Size(double.infinity, waveHeight - 25),
                              painter: MultiWavePainter(
                                color: backgroundColor, // Warna Background Scaffold
                                waveType: 4,
                              ),
                            ),
                          ),
                          
                        ],
                      ),
                    ),
                  ),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                // --- AKHIR SLIVER APP BAR BARU ---

                // --- Konten Utama (Pengaturan) ---
                SliverToBoxAdapter(
                  // Menghapus Transform.translate lama karena sudah diganti Wave
                  child: Padding(
                    padding: const EdgeInsets.only(top: 0), // Disesuaikan agar konten dimulai dari 0
                    child: Column(
                      children: [
                        
                        // --- Statistik Keuangan (Dihapus) ---
                        // Menghapus seluruh bagian Ringkasan Keuangan Akun
                        
                        const SizedBox(height: 30), // Memberi jarak setelah Wave

                        // --- Pengaturan Akun (List) ---
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                                child: Text(
                                  "Pengaturan Akun",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              _buildSettingItem(
                                Icons.person_outline,
                                "Ganti Username",
                                liveUser?.displayName ?? "Atur nama",
                                onTap: _editUsername,
                              ),
                              const Divider(height: 1, indent: 70, endIndent: 20),
                              _buildSettingItem(
                                Icons.lock_outline,
                                "Ganti Password",
                                "••••••••",
                                onTap: _editPassword,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // --- Tombol Aksi ---
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              _buildActionButton(
                                "Keluar Akun",
                                Icons.logout_rounded,
                                Colors.grey[100]!,
                                Colors.grey[700]!,
                                _handleLogout,
                              ),
                              const SizedBox(height: 12),
                              _buildActionButton(
                                "Hapus Akun Permanen",
                                Icons.delete_forever_rounded,
                                errorColor.withOpacity(0.1),
                                errorColor,
                                _handleDeleteAccount,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  // --- Widget Card Statistik Sederhana (Dihapus) ---
  Widget _buildStatCard(String title, double value, IconData icon, Color color) {
    return const SizedBox.shrink(); // Mengganti dengan widget kosong
  }
  
  // Widget ini sudah tidak digunakan karena total balance dipindah ke Header
  Widget _buildTotalBalanceCard(double total) {
      return const SizedBox.shrink(); // Mengganti dengan widget kosong
  }


  // --- Widget Item Pengaturan ---
  Widget _buildSettingItem(IconData icon, String title, String value, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: primaryColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  // --- Widget Tombol Aksi ---
  Widget _buildActionButton(String text, IconData icon, Color bgColor, Color textColor, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: bgColor,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: textColor.withOpacity(0.2), width: 1),
          ),
        ),
      ),
    );
  }
}

// --- CUSTOM PAINTER BARU UNTUK EFEK WAVE/GELOMBANG ---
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

    // Pastikan path selalu dimulai dari sudut kiri bawah container CustomPaint
    path.moveTo(0, size.height);
    path.lineTo(0, size.height);

    switch (waveType) {
      case 1:
        // Wave dengan dua titik kontrol (Quadratic)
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
        break;

      case 2:
        // Wave yang lebih membulat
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
        break;

      case 3:
        // Wave dengan tiga titik kontrol (Cubic)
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
        break;

      case 4:
        // Wave Paling Depan (Simple Curve)
        path.quadraticBezierTo(
          size.width * 0.5,
          -size.height * 0.2,
          size.width,
          size.height * 0.6,
        );
        break;
    }

    // Sambungkan ke sudut kanan bawah dan sudut kiri bawah
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}