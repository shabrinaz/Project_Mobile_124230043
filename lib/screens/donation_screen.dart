// lib/screens/donation_screen.dart (Versi ListView 1 Kolom & Global Timezone)

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project_akhir_043/main.dart'; 

class DonationScreen extends StatefulWidget {
  const DonationScreen({super.key});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  // Mapping offset waktu Indonesia
  final Map<String, int> _indonesiaTimezones = const {
    'WIB': 7,  // UTC+7
    'WITA': 8, // UTC+8
    'WIT': 9,  // UTC+9
  };

  // Data Simulasi Donasi Internasional
  final List<Map<String, dynamic>> internationalDonations = const [
    {'name': 'Palestina Relief Fund', 'city': 'Gaza', 'timezone_offset': 3, 'icon': Icons.public, 'closing_date': '2025-11-20 18:30:00'}, 
    {'name': 'Ukraine Humanitarian Aid', 'city': 'Kyiv', 'timezone_offset': 3, 'icon': Icons.public_off, 'closing_date': '2025-12-05 23:59:59'}, 
    {'name': 'Yemen Crisis Appeal', 'city': 'Sana’a', 'timezone_offset': 3, 'icon': Icons.healing, 'closing_date': '2025-11-15 12:00:00'}, 
    {'name': 'Rohingya Support', 'city': 'Cox Bazar', 'timezone_offset': 6, 'icon': Icons.groups, 'closing_date': '2025-12-25 09:00:00'}, 
    {'name': 'Africa Famine Relief', 'city': 'Nairobi', 'timezone_offset': 3, 'icon': Icons.volunteer_activism, 'closing_date': '2025-11-28 17:00:00'}, 
    {'name': 'Global Education Fund', 'city': 'New York', 'timezone_offset': -4, 'icon': Icons.school, 'closing_date': '2026-01-01 00:00:00'}, 
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Memaksa rebuild saat user kembali ke halaman ini, 
    // agar waktu konversi ter-update jika zona waktu diubah di ProfileScreen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
    });
  }

  // Fungsi untuk konversi Waktu Donasi ke Zona Waktu Indonesia Pilihan User (GLOBAL)
  String convertTimezone(String closingDateString, int localOffset) {
    // Ambil offset dari variabel global yang diatur di ProfileScreen
    final String selectedZone = selectedIndonesiaTimezone;
    final int indonesiaOffset = _indonesiaTimezones[selectedZone] ?? 7; 
    
    // 1. Konversi Closing Date Lokal Donasi ke UTC
    DateTime localDonationTime = DateTime.parse(closingDateString);
    DateTime utcTime = localDonationTime.subtract(Duration(hours: localOffset));
    
    // 2. Konversi dari UTC ke Zona Waktu Indonesia Pilihan User
    DateTime targetTime = utcTime.add(Duration(hours: indonesiaOffset));
    
    String formattedDate = DateFormat('dd MMM yyyy').format(targetTime);
    String formattedTime = DateFormat('HH:mm:ss').format(targetTime);

    return '$formattedDate, $formattedTime $selectedZone';
  }

  // Widget Pembantu untuk setiap List Item Card
  Widget _buildDonationListItem(BuildContext context, Map<String, dynamic> donation) {
    final primaryColor = Theme.of(context).primaryColor;
    final secondaryColor = Theme.of(context).colorScheme.secondary;
    
    final convertedTime = convertTimezone(
        donation['closing_date'] as String, donation['timezone_offset'] as int);

    final parts = convertedTime.split(','); 
    final convertedDate = parts[0];
    final convertedTimeStr = parts[1].trim(); 

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Anda memilih: ${donation['name']}')),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ikon
              Icon(donation['icon'] as IconData, color: primaryColor, size: 40),
              const SizedBox(width: 15),

              // Detail Donasi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama Donasi
                    Text(
                      donation['name'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    // Lokasi Asli
                    Text(
                      'Lokasi Asli: ${donation['city']} (UTC+${donation['timezone_offset']})',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Detail Waktu Konversi
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                    const Text('Ditutup:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    Text(
                      convertedDate,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: secondaryColor,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      convertedTimeStr,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: secondaryColor,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final selectedZone = selectedIndonesiaTimezone;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lokasi Penyaluran Dana Global',
            style: TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.bold, 
              color: primaryColor
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Waktu donasi dikonversi ke **$selectedZone** (Diatur di Profil Anda).',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          // --- LISTVIEW.BUILDER (1 KOLOM) ---
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: internationalDonations.length,
            itemBuilder: (context, index) {
              return _buildDonationListItem(context, internationalDonations[index]);
            },
          ),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}