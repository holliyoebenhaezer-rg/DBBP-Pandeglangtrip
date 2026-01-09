import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/destination_model.dart';
import '../providers/tourism_provider.dart';
import '../providers/auth_provider.dart';

class BookingScreen extends StatefulWidget {
  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _pax = 1;
  String _type = "Tiket"; 
  DateTime _date = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final Destination dest = ModalRoute.of(context)!.settings.arguments as Destination;
    final tourismProvider = Provider.of<TourismProvider>(context);
    final userEmail = Provider.of<AuthProvider>(context, listen: false).userEmail;
    final currency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: Text("Form Pemesanan"), backgroundColor: Colors.teal),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dest.name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(dest.location, style: TextStyle(color: Colors.grey)),
            Divider(height: 30),
            
            // Input Tanggal
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text("Tanggal Kunjungan", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(DateFormat('EEEE, dd MMM yyyy').format(_date)),
              trailing: Icon(Icons.calendar_today, color: Colors.teal),
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime.now(), lastDate: DateTime(2026));
                if (picked != null) setState(() => _date = picked);
              },
            ),
            Divider(),

            // Input Tipe (Activity: Cek Tiket vs Tur)
            Text("Pilih Tipe Layanan", style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(child: RadioListTile(value: "Tiket", groupValue: _type, title: Text("Tiket Masuk"), onChanged: (v) => setState(() => _type = v.toString()))),
                Expanded(child: RadioListTile(value: "Tur", groupValue: _type, title: Text("Paket Tur"), onChanged: (v) => setState(() => _type = v.toString()))),
              ],
            ),
            Divider(),

            // Input Pax
            Text("Jumlah Wisatawan: $_pax Orang", style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _pax.toDouble(), min: 1, max: 20, divisions: 19, activeColor: Colors.teal,
              onChanged: (val) => setState(() => _pax = val.toInt()),
            ),

            SizedBox(height: 20),
            // Total Biaya
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total Pembayaran:", style: TextStyle(fontSize: 16)),
                  Text(currency.format(dest.price * _pax), style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Tombol Bayar (Trigger REST API)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                onPressed: tourismProvider.isLoading ? null : () async {
                  Map<String, dynamic> bookingData = {
                    'user_email': userEmail,
                    'destination_name': dest.name,
                    'type': _type,
                    'pax': _pax,
                    'total_price': dest.price * _pax,
                    'date': _date.toIso8601String(),
                  };

                  bool success = await tourismProvider.processBooking(bookingData);
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Pembayaran Berhasil! Tiket Terbit.")));
                    Navigator.popUntil(context, ModalRoute.withName('/home'));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal Booking. Cek Koneksi.")));
                  }
                },
                child: tourismProvider.isLoading ? CircularProgressIndicator(color: Colors.white) : Text("BAYAR SEKARANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}