BINUS Student Marketplace

BINUS Student Marketplace adalah aplikasi berbasis mobile (React) yang dirancang khusus untuk memfasilitasi transaksi jual-beli barang bekas atau jasa di lingkungan mahasiswa BINUS University. Proyek ini dikembangkan dengan pendekatan UML-driven development, mengimplementasikan Use Case, Activity, Class, dan Sequence Diagram yang telah didefinisikan sebelumnya.

🚀 Fitur Utama

Aplikasi ini mencakup seluruh fungsionalitas utama marketplace mahasiswa:

🔐 Autentikasi SSO BINUS (UC-001): Simulasi login menggunakan email institusi (@binus.ac.id) atau NIM untuk memastikan keamanan akses hanya bagi mahasiswa aktif.

🛒 Marketplace & Pencarian (UC-002): Fitur penelusuran produk dengan filter kategori (Buku, Elektronik, Jasa, dll) serta fitur pencarian kata kunci.

📦 Manajemen Produk (UC-003): Mahasiswa dapat mendaftarkan barang atau jasa yang ingin dijual.

🛡️ Moderasi Admin (UC-006): Sistem persetujuan produk oleh admin untuk menjaga kualitas konten di pasar.

💬 Sistem Chat & Negosiasi: Alur komunikasi real-time antara pembeli dan penjual sesuai dengan Sequence Diagram.

📝 Transaksi & Kesepakatan Digital (UC-004): Alur transaksi mulai dari pembuatan kesepakatan, upload bukti pembayaran, hingga konfirmasi penyelesaian.

⭐ Sistem Review (UC-005): Fitur pemberian rating dan ulasan setelah transaksi selesai untuk membangun kepercayaan komunitas.

🛠️ Tech Stack

Framework: React.js

Styling: Tailwind CSS

Icons: Lucide React

Build Tool: Vite

📂 Struktur Proyek Berdasarkan UML

Aplikasi ini secara ketat mengikuti struktur data dari Class Diagram:

User: Mengelola data profil, status verifikasi, dan rating.

Product: Informasi detail barang, harga, lokasi kampus, dan status moderasi.

Transaction: Mencatat alur pembayaran dan status kesepakatan.

Chat: Simulasi layanan pesan antar pengguna.

⚙️ Cara Menjalankan Secara Lokal

Clone repositori:

git clone [https://github.com/username/binus-marketplace.git](https://github.com/username/binus-marketplace.git)
cd binus-marketplace


Install dependencies:

npm install


Jalankan aplikasi:

npm run dev


Buka di browser:
Akses http://localhost:5173

📊 Dokumentasi UML

Proyek ini dikembangkan berdasarkan dokumen teknis berikut:

Use Case Diagram: Mendefinisikan peran Student dan Admin.

Activity Diagram: Menjelaskan alur login SSO dan proses transaksi dari awal hingga review.

Class Diagram: Menentukan struktur objek data utama.

Sequence Diagram: Menggambarkan interaksi antar layanan (Marketplace, Chat, Transaction Service).

Disclaimer: Aplikasi ini dikembangkan sebagai bagian dari tugas/proyek akademik untuk mensimulasikan sistem marketplace di lingkungan BINUS University.
