import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

const String apiUrl =
    'https://api.data.gov.my/weather/forecast?contains=Terengganu@location__location_name';

Future<List<dynamic>> fetchForecast() async {
  final response = await http.get(Uri.parse(apiUrl));
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to load forecast');
  }
}

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ForecastListPage(),
  ));
}

class ForecastListPage extends StatelessWidget {
  const ForecastListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('S75499 Mohamad Syahrim'),
        centerTitle: true,
      ), // your matric no. + short name
      body: FutureBuilder<List<dynamic>>(
        future: fetchForecast(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          List<dynamic> items = snapshot.data!;
          return Center(child: Text('Loaded ${items.length} records'));
        },
      ),
    );
  }
}
