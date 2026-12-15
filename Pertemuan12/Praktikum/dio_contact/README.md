# Praktikum Pertemuan 12 – Contacts API

Nadi Azzada Akbar · 714240002

Jalankan dari direktori ini dengan Flutter Web:

```powershell
flutter pub get
flutter run -d chrome --web-browser-flag "--disable-web-security"
```

Tekan **Refresh Data** untuk memuat daftar. Isi nama (minimal empat karakter) dan nomor HP (angka), lalu tekan **POST**. Ikon pensil mengambil detail kontak untuk **UPDATE**. Ikon hapus meminta konfirmasi. Kartu respons dapat digeser atau ditutup. **Reset** membersihkan tampilan lokal.

Aplikasi memakai Contact API Railway dari modul. Untuk pengujian dengan server lokal, tambahkan `--dart-define=CONTACT_API_URL=http://127.0.0.1:PORT` saat menjalankan Flutter.
