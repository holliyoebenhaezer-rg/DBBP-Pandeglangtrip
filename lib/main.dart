import 'package:flutter/material.dart';
import 'package:pandeglangtrip/models/destination_model.dart';
import 'package:pandeglangtrip/views/detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:pandeglangtrip/views/booking_form_tiket_screen.dart';
import 'package:pandeglangtrip/views/booking_form_tur_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/tourism_provider.dart';
import 'views/login_screen.dart';
import 'views/home_screen.dart';
import 'views/history_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TourismProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PandeglangTrip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/detail': (context) => DetailScreen(),
        '/history': (context) => HistoryScreen(),
      },
    );
  }
}

class DetailScreenWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final dest = ModalRoute.of(context)!.settings.arguments as Destination;

    return Scaffold(
      appBar: AppBar(title: Text(dest.name)),
      body: Center(
        child: Column(
          children: [
            Image.network(
              dest.imageUrl,
              errorBuilder: (ctx, error, stackTrace) =>
                  Icon(Icons.broken_image, size: 100),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(dest.description),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                if (dest.type == 'Tur') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BookingFormTurScreen(place: dest.toMap()),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BookingFormTiketScreen(place: dest.toMap()),
                    ),
                  );
                }
              },
              child: Text("Book Now"),
            ),
          ],
        ),
      ),
    );
  }
}

extension DestinationMap on Destination {
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'price': price,
      'description': description,
      'image_url': imageUrl,
      'location': location,
      'tour_guide': tourGuide,
      'itinerary': itinerary,
    };
  }
}
