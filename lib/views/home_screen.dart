import 'package:flutter/material.dart';
import 'package:pandeglangtrip/main.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/tourism_provider.dart';
import '../providers/auth_provider.dart';
import '../models/destination_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  String _selectedCategory = 'Semua';
  String _selectedSort = 'Default';
  final List<String> categories = ['Semua', 'Alam', 'Budaya', 'Edukasi', 'Kuliner'];
  final List<String> sorts = ['Default', 'Harga Tertinggi', 'Harga Terendah', 'Terlaris', 'Kurang Diminati'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() => Provider.of<TourismProvider>(context, listen: false).fetchDestinations());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TourismProvider>(context);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    List<Destination> tiketList = provider.destinations.where((d) => d.type == 'Tiket').toList();
    List<Destination> turList = provider.destinations.where((d) => d.type == 'Tur').toList();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/gambar_background.png'), 
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.6), BlendMode.darken),
              ),
            ),
          ),
          
          Column(
            children: [
              // AppBar
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text("Halo, ${auth.userEmail.split('@')[0]}", style: GoogleFonts.poppins(color: Colors.white)),
                actions: [
                  IconButton(
                    icon: Icon(Icons.history, color: Colors.white),
                    onPressed: () => Navigator.pushNamed(context, '/history'),
                  ),
                  IconButton(
                    icon: Icon(Icons.logout, color: Colors.white),
                    onPressed: () {
                      auth.logout();
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  ),
                ],
              ),

              // Search & Filter
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Cari Wisata...",
                        hintStyle: TextStyle(color: Colors.white70),
                        prefixIcon: Icon(Icons.search, color: Colors.white),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.2),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      onChanged: (val) => provider.search(val),
                    ),
                    SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildDropdownFilter("Kategori", _selectedCategory, categories, (val) {
                            setState(() => _selectedCategory = val!);
                            provider.applyFilter(category: _selectedCategory, sort: _selectedSort);
                          }),
                          SizedBox(width: 10),
                          _buildDropdownFilter("Urutkan", _selectedSort, sorts, (val) {
                            setState(() => _selectedSort = val!);
                            provider.applyFilter(category: _selectedCategory, sort: _selectedSort);
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 10),

              TabBar(
                controller: _tabController,
                indicatorColor: Colors.tealAccent,
                labelColor: Colors.tealAccent,
                unselectedLabelColor: Colors.white,
                labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                tabs: [
                  Tab(text: "TIKET WISATA"),
                  Tab(text: "PAKET TUR"),
                ],
              ),

              Expanded(
                child: provider.isLoading 
                  ? Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildList(tiketList),
                        _buildList(turList),
                      ],
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter(String hint, String currentVal, List<String> items, Function(String?) onChanged) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: DropdownButton<String>(
        value: currentVal == 'Default' || currentVal == 'Semua' ? null : currentVal,
        hint: Text(hint),
        underline: SizedBox(),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildList(List<Destination> data) {
    final currency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    
    if (data.isEmpty) return Center(child: Text("Tidak ada data", style: TextStyle(color: Colors.white)));

    return ListView.builder(
      itemCount: data.length,
      padding: EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final item = data[index];
        return Card(
          color: Colors.white.withOpacity(0.95),
          margin: EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: InkWell(
            onTap: () => Navigator.pushNamed(context, '/detail', arguments: item.toMap()), 
            
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                  child: _buildImage(item.imageUrl), 
                ),
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(item.name, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold))),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.teal, borderRadius: BorderRadius.circular(8)),
                            child: Text(item.category, style: TextStyle(color: Colors.white, fontSize: 10)),
                          )
                        ],
                      ),
                      Text(item.location, style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(currency.format(item.price), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800])),
                          Text("Terjual: ${item.soldCount}", style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(
        path, height: 140, width: double.infinity, fit: BoxFit.cover,
        errorBuilder: (_,__,___) => Container(height: 140, color: Colors.grey, child: Icon(Icons.broken_image)),
      );
    } else {
      return Image.asset(
        path, height: 140, width: double.infinity, fit: BoxFit.cover,
        errorBuilder: (_,__,___) => Container(height: 140, color: Colors.grey, child: Icon(Icons.image_not_supported)),
      );
    }
  }
}