class Destination {
  final String id;
  final String name;
  final String type;
  final String category; 
  final String location;
  final String description;
  final int price;
  final int quota;
  final String imageUrl;
  final String? itinerary; 
  final String? tourGuide; 
  final int soldCount;

  Destination({
    required this.id, required this.name, required this.type, required this.category,
    required this.location, required this.description,
    required this.price, required this.quota, required this.imageUrl,
    this.itinerary, this.tourGuide, required this.soldCount
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      id: json['id'].toString(),
      name: json['name'],
      type: json['type'],
      category: json['category'] ?? 'Umum',
      location: json['location'],
      description: json['description'],
      price: int.parse(json['price'].toString()),
      quota: int.parse(json['quota'].toString()),
      imageUrl: json['image_url'],
      itinerary: json['itinerary'],
      tourGuide: json['tour_guide'],
      soldCount: int.parse(json['sold_count']?.toString() ?? '0'),
    );
  }
}