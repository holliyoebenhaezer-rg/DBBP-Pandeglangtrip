import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/tourism_provider.dart'; // Pastikan path import ini benar

class BookingFormTurScreen extends StatefulWidget {
  final Map<String, dynamic> place;
  const BookingFormTurScreen({Key? key, required this.place}) : super(key: key);

  @override
  State<BookingFormTurScreen> createState() => _BookingFormTurScreenState();
}

class _BookingFormTurScreenState extends State<BookingFormTurScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  int _totalPrice = 0;

  @override
  void initState() {
    super.initState();
    _qtyController.text = "1";
    _calculateTotal();
  }

  void _calculateTotal() {
    int price = int.tryParse(widget.place['price'].toString()) ?? 0;
    int qty = int.tryParse(_qtyController.text) ?? 1;
    setState(() => _totalPrice = price * qty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Booking Paket Tur", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/gambar_background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.white.withOpacity(0.95),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Booking: ${widget.place['name']}", 
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50], borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.orange)
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.person, color: Colors.white)),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Pemandu Tur:", style: TextStyle(fontSize: 12)),
                                  Text(widget.place['tour_guide'] ?? "Guide Lokal", style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              )
                            ],
                          ),
                        ),
                        const Divider(thickness: 2, height: 30),

                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: "Nama Ketua Rombongan", prefixIcon: Icon(Icons.person_outline)),
                          validator: (val) => val!.isEmpty ? "Isi nama" : null,
                        ),
                        
                        TextFormField(
                          controller: _dateController,
                          readOnly: true,
                          decoration: const InputDecoration(labelText: "Tanggal Mulai Tur", prefixIcon: Icon(Icons.date_range)),
                          onTap: () async {
                            DateTime? picked = await showDatePicker(
                              context: context, initialDate: DateTime.now(),
                              firstDate: DateTime.now(), lastDate: DateTime(2100));
                            if(picked != null) setState(() => _dateController.text = DateFormat('yyyy-MM-dd').format(picked));
                          },
                          validator: (val) => val!.isEmpty ? "Pilih tanggal" : null,
                        ),

                        TextFormField(
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: "Jumlah Wisatawan (Orang)", prefixIcon: Icon(Icons.groups)),
                          onChanged: (_) => _calculateTotal(),
                          validator: (val) => (int.tryParse(val!) ?? 0) < 1 ? "Minimal 1 orang" : null,
                        ),

                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(15),
                          color: Colors.orange[50],
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Total Estimasi:"),
                              Text("Rp $_totalPrice", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                // --- SIMPAN DATA KE PROVIDER ---
                                Provider.of<TourismProvider>(context, listen: false).addBooking({
                                  'place_name': widget.place['name'],
                                  'type': 'Paket Tur',
                                  'date': _dateController.text,
                                  'count': _qtyController.text + " Orang",
                                  'total': _totalPrice,
                                  'image': widget.place['image_url'],
                                  'status': 'Berhasil',
                                  'guide': widget.place['tour_guide'] 
                                });

                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Booking Tur Berhasil!")));
                                
                                Navigator.popUntil(context, ModalRoute.withName('/home'));
                              }
                            },
                            child: const Text("Bayar Sekarang", style: TextStyle(color: Colors.white)),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}