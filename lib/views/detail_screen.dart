import 'package:flutter/material.dart';
import 'booking_form_tiket_screen.dart';
import 'booking_form_tur_screen.dart';

class DetailScreen extends StatelessWidget {
  final Map<String, dynamic>? placeData;

  const DetailScreen({Key? key, this.placeData}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final Map<String, dynamic> place = placeData ?? 
        (ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>);

    String type = place['type']?.toString() ?? 'Tiket';
    bool isTour = type.toLowerCase().contains('tur');

    String description = place['description'] ?? 'Tidak ada deskripsi.';
    String itineraryText = place['itinerary'] ?? place['rundown'] ?? '';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Stack(
        children: [
          // BACKGROUND
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/gambar_background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // KONTEN
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                        child: _buildHeaderImage(place['image_url']),
                      ),
                      Positioned(
                        bottom: 0, left: 0, right: 0,
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                            ),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(30),
                              bottomRight: Radius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.93),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: Offset(0, 5)),
                        ],
                      ),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  place['name'] ?? 'Nama Destinasi',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isTour ? Colors.orange : Colors.green,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  isTour ? 'Paket Tur' : 'Tiket',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 5),
                              Text(place['location'] ?? 'Lokasi', style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Rp ${place['price']}',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue[800]),
                          ),
                          const Divider(height: 30, thickness: 1),
                          const Text("Deskripsi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(
                            description,
                            textAlign: TextAlign.justify,
                            style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
                          ),

                          if (isTour) ...[
                            const SizedBox(height: 30),
                            const Text("Rundown Perjalanan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.blue.withOpacity(0.3)),
                              ),
                              child: itineraryText.isNotEmpty
                                  ? Text(
                                      itineraryText,
                                      style: const TextStyle(fontSize: 14, height: 1.8, color: Colors.black87, fontFamily: 'Monospace'),
                                    )
                                  : const Text(
                                      "Informasi rundown belum tersedia.",
                                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                                    ),
                            )
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // TOMBOL BOOKING
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))],
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
              ),
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (isTour) {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => BookingFormTurScreen(place: place)));
                    } else {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => BookingFormTiketScreen(place: place)));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isTour ? Colors.orange[800] : Colors.green[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isTour ? Icons.tour : Icons.confirmation_number, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(isTour ? "Booking Paket Tur Ini" : "Pesan Tiket Sekarang", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildHeaderImage(String? path) {
    if (path == null || path.isEmpty) return Container(height: 350, color: Colors.grey);
    if (path.startsWith('http')) {
      return Image.network(path, height: 350, width: double.infinity, fit: BoxFit.cover);
    } else {
      return Image.asset(path, height: 350, width: double.infinity, fit: BoxFit.cover);
    }
  }
}