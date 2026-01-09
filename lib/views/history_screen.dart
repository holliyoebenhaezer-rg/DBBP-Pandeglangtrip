import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tourism_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final historyList = Provider.of<TourismProvider>(context).bookingHistory;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Riwayat Pesanan", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          
          historyList.isEmpty
              ? Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.history, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Belum ada riwayat pemesanan"),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 100, left: 15, right: 15, bottom: 20),
                  itemCount: historyList.length,
                  itemBuilder: (context, index) {
                    final item = historyList[index];
                    bool isTur = item['type'] == 'Paket Tur';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      color: Colors.white.withOpacity(0.95),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                item['image'] ?? 'assets/images/placeholder.png',
                                width: 70, height: 70, fit: BoxFit.cover,
                                errorBuilder: (_,__,___) => Container(width: 70, height: 70, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 15),
                            
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['place_name'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isTur ? Colors.orange[100] : Colors.green[100],
                                      borderRadius: BorderRadius.circular(5)
                                    ),
                                    child: Text(
                                      item['type'], 
                                      style: TextStyle(fontSize: 10, color: isTur ? Colors.orange[800] : Colors.green[800], fontWeight: FontWeight.bold)
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text("Tgl: ${item['date']}"),
                                  Text("Jumlah: ${item['count']}"),
                                  if (item['guide'] != null) Text("Guide: ${item['guide']}", style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                                ],
                              ),
                            ),
                            
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Rp ${item['total']}",
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[800], fontSize: 14),
                                ),
                                const SizedBox(height: 10),
                                const Icon(Icons.check_circle, color: Colors.green),
                                const Text("Lunas", style: TextStyle(fontSize: 10, color: Colors.green)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}