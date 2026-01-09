import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/tourism_provider.dart'; // Pastikan path import ini benar

class BookingFormTiketScreen extends StatefulWidget {
  final Map<String, dynamic> place;
  const BookingFormTiketScreen({Key? key, required this.place}) : super(key: key);

  @override
  State<BookingFormTiketScreen> createState() => _BookingFormTiketScreenState();
}

class _BookingFormTiketScreenState extends State<BookingFormTiketScreen> {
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
        title: const Text("Form Tiket", style: TextStyle(color: Colors.white)),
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
                        Text("Pesan Tiket: ${widget.place['name']}", 
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                        const Divider(thickness: 2),

                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: "Nama Pemesan", prefixIcon: Icon(Icons.person)),
                          validator: (val) => val!.isEmpty ? "Isi nama" : null,
                        ),
                        
                        TextFormField(
                          controller: _dateController,
                          readOnly: true,
                          decoration: const InputDecoration(labelText: "Tanggal Kunjungan", prefixIcon: Icon(Icons.calendar_today)),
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
                          decoration: const InputDecoration(labelText: "Jumlah Tiket", prefixIcon: Icon(Icons.confirmation_number)),
                          onChanged: (_) => _calculateTotal(),
                          validator: (val) => (int.tryParse(val!) ?? 0) < 1 ? "Minimal 1" : null,
                        ),

                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(15),
                          color: Colors.green[50],
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Total Bayar:"),
                              Text("Rp $_totalPrice", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                // --- SIMPAN DATA KE PROVIDER ---
                                Provider.of<TourismProvider>(context, listen: false).addBooking({
                                  'place_name': widget.place['name'],
                                  'type': 'Tiket Wisata',
                                  'date': _dateController.text,
                                  'count': _qtyController.text + " Tiket",
                                  'total': _totalPrice,
                                  'image': widget.place['image_url'],
                                  'status': 'Berhasil',
                                });

                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pembayaran Berhasil!")));
                                
                          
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