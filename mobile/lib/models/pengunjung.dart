class Pengunjung {
  final int id;
  final String nama;
  final String tiket;
  final int harga;
  final bool sudahCheckIn;

  const Pengunjung({
    required this.id,
    required this.nama,
    required this.tiket,
    required this.harga,
    required this.sudahCheckIn,
  });

  factory Pengunjung.fromJson(Map<String, dynamic> json) {
    return Pengunjung(
      id: json['id'] as int,
      nama: json['nama'] as String,
      tiket: json['tiket'] as String,
      harga: json['harga'] as int,
      sudahCheckIn: json['sudahCheckIn'] as bool? ?? false,
    );
  }
}