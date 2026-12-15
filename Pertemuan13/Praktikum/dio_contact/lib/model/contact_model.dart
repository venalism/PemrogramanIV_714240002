class ContactInput {
  const ContactInput({required this.namaKontak, required this.nomorHp});
  final String namaKontak;
  final String nomorHp;

  Map<String, dynamic> toJson() => {
    'nama_kontak': namaKontak,
    'nomor_hp': nomorHp,
  };
}

class ContactsModel extends ContactInput {
  const ContactsModel({
    required this.id,
    required super.namaKontak,
    required super.nomorHp,
  });
  final String id;

  factory ContactsModel.fromJson(Map<String, dynamic> json) => ContactsModel(
    id: json['_id'],
    namaKontak: json['nama_kontak'],
    nomorHp: json['nomor_hp'],
  );
}

class ContactResponse {
  const ContactResponse({
    this.insertedId,
    required this.message,
    required this.status,
  });
  final String? insertedId;
  final String message;
  final int status;

  factory ContactResponse.fromJson(Map<String, dynamic> json) =>
      ContactResponse(
        insertedId: json['inserted_id'],
        message: json['message'],
        status: json['status'],
      );
}
