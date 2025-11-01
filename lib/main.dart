import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

void main() {
  runApp(WeatherApp());
}

class WeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  TextEditingController _cityController = TextEditingController();
  String temperature = "--°C";
  String weather = "Enter a city";
  String cityName = "";
  String humidity = "--%";
  String windSpeed = "-- km/h";
  bool isLoading = false;
  String errorMessage = "";

  Future<void> fetchWeather(String city) async {
    final apiKey =
        "b3ac78c9df9463109cdfbd64a754b864"; // Replace with your API key
    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&units=metric&appid=$apiKey";

    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          temperature = "${data['main']['temp']}°C";
          weather = data['weather'][0]['description'];
          cityName = data['name'];
          humidity = "${data['main']['humidity']}%";
          windSpeed = "${data['wind']['speed']} km/h";
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "City not found!";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Failed to load data!";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade900,
      body: Center(
        child: Container(
          width: 350,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [Colors.teal.shade300, Colors.blueAccent.shade200],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Weather App 🌤️",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              // Search Box
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        hintText: "Enter city",
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(width: 10),
                  // Search Button
                  InkWell(
                    onTap: () {
                      if (_cityController.text.isNotEmpty) {
                        fetchWeather(_cityController.text);
                      }
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.search, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Weather Icon
              Icon(Icons.wb_cloudy, size: 80, color: Colors.white),
              SizedBox(height: 10),

              // Loading Indicator or Weather Info
              isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Column(
                    children: [
                      Text(
                        temperature,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        cityName,
                        style: TextStyle(fontSize: 24, color: Colors.white70),
                      ),
                    ],
                  ),

              SizedBox(height: 10),

              // Error Message
              errorMessage.isNotEmpty
                  ? Text(
                    errorMessage,
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  )
                  : SizedBox.shrink(),

              SizedBox(height: 20),

              // Weather Details Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Icon(Icons.water_drop, color: Colors.white70),
                      Text(humidity, style: TextStyle(color: Colors.white70)),
                      Text("Humidity", style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                  Column(
                    children: [
                      Icon(Icons.air, color: Colors.white70),
                      Text(windSpeed, style: TextStyle(color: Colors.white70)),
                      Text(
                        "Wind Speed",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
