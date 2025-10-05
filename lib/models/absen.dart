class Absen {
  final int? id;
  final String tanggal;
  final String jam;
  final String tipe;

  Absen({
    this.id,
    required this.tanggal,
    required this.jam,
    required this.tipe
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal,
      'jam': jam,
      'tipe': tipe
    };
  }

  factory Absen.fromMap(Map<String, dynamic> map) {
    return Absen(
      id: map['id'],
      tanggal: map['tanggal'], 
      jam: map['jam'], 
      tipe: map['tipe']
    );
  }
}