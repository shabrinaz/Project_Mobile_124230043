// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Wajib ada untuk format mata uang
// Pastikan nama import proyek Anda (project_akhir_043) sudah benar
import 'package:project_akhir_043/main.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentPoints = userPoints;
  String _localSelectedTimezone = selectedIndonesiaTimezone;
  
  // State: Mata uang yang dipilih user untuk konversi (Default IDR)
  String _selectedCurrency = 'IDR'; 

  // Data konversi simulasi: (Kode Mata Uang: {nilai poin/mata uang, simbol, nama})
  final Map<String, Map<String, dynamic>> _currencyRates = const {
    'IDR': {'rate': 10.0, 'symbol': 'Rp', 'name': 'Rupiah Indonesia'}, 
    'USD': {'rate': 0.0007, 'symbol': '\$', 'name': 'US Dollar (Global)'}, 
    'ILS': {'rate': 0.0025, 'symbol': '₪', 'name': 'Shekel (Palestina)'}, 
    'YER': {'rate': 0.17, 'symbol': '﷼', 'name': 'Riyal Yaman'}, 
    'UAH': {'rate': 0.028, 'symbol': '₴', 'name': 'Hryvnia (Ukraina)'}, 
    'KES': {'rate': 0.1, 'symbol': 'KES', 'name': 'Shilling (Afrika)'}, 
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Memastikan poin terupdate dari variabel global (setelah baca artikel)
    if (_currentPoints != userPoints) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _currentPoints = userPoints;
          });
        }
      });
    }
  }

  // Fungsi untuk menghitung nilai mata uang
  String _calculateCurrencyValue() {
    final rate = _currencyRates[_selectedCurrency];
    if (rate == null) return "N/A";

    final double value = _currentPoints * (rate['rate'] as double);
    final String symbol = rate['symbol'] as String;
    
    // Formatting angka
    int decimalPlaces = (_selectedCurrency == 'IDR') ? 0 : 4;
    final formatter = NumberFormat('#,##0.${'0' * decimalPlaces}', 'en_US'); 
    
    return '$symbol ${formatter.format(value)}';
  }

  // Handler untuk mengubah Zona Waktu (WIB/WITA/WIT)
  void _onTimezoneChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _localSelectedTimezone = newValue;
        selectedIndonesiaTimezone = newValue; // Update global state untuk DonationScreen
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Zona waktu default diubah menjadi $newValue'),
          backgroundColor: Theme.of(context).colorScheme.secondary,
        ),
      );
    }
  }

  // Handler untuk mengubah Mata Uang
  void _onCurrencyChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedCurrency = newValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    final selectedCurrencyName = _currencyRates[_selectedCurrency]!['name'] as String;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Bagian Avatar dan Username
          CircleAvatar(
            radius: 60,
            backgroundColor: primaryColor.withOpacity(0.8),
            child: const Icon(Icons.person, size: 70, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text(
            "user", // Username Hardcode
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 40),

          // --- Poin Card & Konversi Mata Uang ---
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Row Poin Virtual
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.monetization_on, color: primaryColor, size: 30),
                      const Text("Total Poin Virtual:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                      Expanded(child: Container()),
                      Text(
                        "$_currentPoints",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                    ],
                  ),
                  const Divider(height: 30),
                  
                  // Row Konversi Mata Uang
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Pemilih Mata Uang Tujuan
                      DropdownButton<String>(
                        value: _selectedCurrency,
                        icon: Icon(Icons.currency_exchange, color: secondaryColor),
                        underline: Container(height: 1, color: secondaryColor),
                        onChanged: _onCurrencyChanged,
                        items: _currencyRates.keys
                            .map<DropdownMenuItem<String>>((String key) {
                          return DropdownMenuItem<String>(
                            value: key,
                            child: Text(_currencyRates[key]!['name'] as String), 
                          );
                        }).toList(),
                      ),
                      
                      // Nilai Konversi
                      Text(
                        _calculateCurrencyValue(),
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: secondaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estimasi nilai tukar: 10 Poin = Rp 100',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          
          // --- SECTION: PENGATURAN ZONA WAKTU ---
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pengaturan Waktu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: secondaryColor),
            ),
          ),
          const Divider(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Zona Waktu Default (Donasi):',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              DropdownButton<String>(
                value: _localSelectedTimezone,
                icon: Icon(Icons.access_time, color: primaryColor),
                elevation: 4,
                style: TextStyle(color: secondaryColor, fontWeight: FontWeight.bold, fontSize: 16),
                underline: Container(height: 1, color: primaryColor),
                onChanged: _onTimezoneChanged,
                items: <String>['WIB', 'WITA', 'WIT']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ],
          ),
          const Divider(),
          // ----------------------------------------

          const SizedBox(height: 30),
          // Tombol Tukar Poin
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Menukar poin ke ${_calculateCurrencyValue()} untuk donasi ke $selectedCurrencyName'),
                ),
              );
            },
            icon: const Icon(Icons.volunteer_activism),
            label: Text("Tukar Poin ke $selectedCurrencyName"),
            style: ElevatedButton.styleFrom(
              backgroundColor: secondaryColor, 
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}