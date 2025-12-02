class Transaksi {
  final String id;
  final String judul;
  final double nominal;
  final DateTime tanggal;
  final String tipe;

  Transaksi({
    required this.id,
    required this.judul,
    required this.nominal,
    required this.tanggal,
    required this.tipe,
  });
}