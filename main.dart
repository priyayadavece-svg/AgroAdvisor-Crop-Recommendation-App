import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// VERSION 5 - STATE + DISTRICT + WEATHER + NPK UNITS

void main() {
  runApp(const CropApp());
}

class CropApp extends StatelessWidget {
  const CropApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Crop App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const AppNavigation(),
    );
  }
}

class AppNavigation extends StatefulWidget {
  const AppNavigation({super.key});
  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation> {
  bool loggedIn = false;
  @override
  Widget build(BuildContext context) {
    return loggedIn
        ? CropHomeScreen(onLogout: () => setState(() => loggedIn = false))
        : LoginScreen(onLoginSuccess: () => setState(() => loggedIn = true));
  }
}

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  const LoginScreen({super.key, required this.onLoginSuccess});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String message = '';

  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPassword = prefs.getString(emailController.text);
    if (savedPassword == passwordController.text) {
      widget.onLoginSuccess();
    } else {
      setState(() => message = '❌ Invalid Email or Password');
    }
  }

  Future<void> register() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      setState(() => message = '⚠️ Enter Email & Password');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(emailController.text, passwordController.text);
    setState(() => message = '✅ Account Created! Now Login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF81C784)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.agriculture, size: 80, color: Colors.green),
                      const SizedBox(height: 16),
                      const Text('🌾 Farmer Crop App',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                      const SizedBox(height: 8),
                      const Text('Smart Agriculture Solution', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email, color: Colors.green),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock, color: Colors.green),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Login', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: register,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.green),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Register', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(message,
                          style: TextStyle(
                            color: message.startsWith('✅') ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w500,
                          )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// STATE & DISTRICT DATA
const Map<String, List<String>> stateDistricts = {
  'Tamil Nadu': [
    'Chennai', 'Coimbatore', 'Madurai', 'Tiruchirappalli', 'Salem',
    'Tirunelveli', 'Erode', 'Vellore', 'Thanjavur', 'Dindigul',
    'Namakkal', 'Krishnagiri', 'Cuddalore', 'Dharmapuri', 'Pudukottai',
  ],
  'Maharashtra': [
    'Mumbai', 'Pune', 'Nagpur', 'Nashik', 'Aurangabad',
    'Solapur', 'Kolhapur', 'Amravati', 'Satara', 'Sangli',
  ],
  'Karnataka': [
    'Bengaluru', 'Mysuru', 'Hubli', 'Mangaluru', 'Belagavi',
    'Kalaburagi', 'Davangere', 'Ballari', 'Shivamogga', 'Tumakuru',
  ],
  'Andhra Pradesh': [
    'Visakhapatnam', 'Vijayawada', 'Guntur', 'Nellore', 'Kurnool',
    'Kakinada', 'Tirupati', 'Kadapa', 'Anantapur', 'Eluru',
  ],
  'Telangana': [
    'Hyderabad', 'Warangal', 'Nizamabad', 'Karimnagar', 'Khammam',
    'Mahbubnagar', 'Nalgonda', 'Adilabad', 'Suryapet', 'Medak',
  ],
  'Kerala': [
    'Thiruvananthapuram', 'Kochi', 'Kozhikode', 'Thrissur', 'Kollam',
    'Palakkad', 'Alappuzha', 'Kannur', 'Kottayam', 'Malappuram',
  ],
  'Punjab': [
    'Ludhiana', 'Amritsar', 'Jalandhar', 'Patiala', 'Bathinda',
    'Mohali', 'Hoshiarpur', 'Gurdaspur', 'Firozpur', 'Faridkot',
  ],
  'Uttar Pradesh': [
    'Lucknow', 'Kanpur', 'Agra', 'Varanasi', 'Allahabad',
    'Meerut', 'Ghaziabad', 'Noida', 'Mathura', 'Bareilly',
  ],
  'Rajasthan': [
    'Jaipur', 'Jodhpur', 'Udaipur', 'Kota', 'Bikaner',
    'Ajmer', 'Alwar', 'Bharatpur', 'Sikar', 'Pali',
  ],
  'Gujarat': [
    'Ahmedabad', 'Surat', 'Vadodara', 'Rajkot', 'Bhavnagar',
    'Jamnagar', 'Junagadh', 'Anand', 'Gandhinagar', 'Mehsana',
  ],
  'Madhya Pradesh': [
    'Bhopal', 'Indore', 'Gwalior', 'Jabalpur', 'Ujjain',
    'Sagar', 'Dewas', 'Satna', 'Ratlam', 'Rewa',
  ],
  'West Bengal': [
    'Kolkata', 'Howrah', 'Durgapur', 'Asansol', 'Siliguri',
    'Bardhaman', 'Malda', 'Murshidabad', 'Nadia', 'Bankura',
  ],
};

// DISTRICT CROP SUGGESTIONS
List<String> getDistrictCropSuggestions(String district) {
  const Map<String, List<String>> districtCrops = {
    'Chennai': ['Rice', 'Groundnut', 'Vegetables'],
    'Coimbatore': ['Cotton', 'Maize', 'Groundnut', 'Banana'],
    'Madurai': ['Rice', 'Banana', 'Sugarcane', 'Cotton'],
    'Tiruchirappalli': ['Rice', 'Sugarcane', 'Banana', 'Groundnut'],
    'Salem': ['Maize', 'Sugarcane', 'Banana', 'Tomato'],
    'Tirunelveli': ['Rice', 'Banana', 'Groundnut', 'Cotton'],
    'Erode': ['Sugarcane', 'Cotton', 'Maize', 'Turmeric'],
    'Thanjavur': ['Rice', 'Banana', 'Sugarcane'],
    'Dindigul': ['Banana', 'Maize', 'Groundnut'],
    'Namakkal': ['Maize', 'Banana', 'Groundnut'],
    'Krishnagiri': ['Maize', 'Tomato', 'Groundnut', 'Mango'],
    'Mumbai': ['Rice', 'Vegetables', 'Onion'],
    'Pune': ['Sugarcane', 'Onion', 'Tomato', 'Wheat'],
    'Nagpur': ['Cotton', 'Soybean', 'Wheat', 'Onion'],
    'Nashik': ['Onion', 'Grapes', 'Tomato', 'Wheat'],
    'Bengaluru': ['Tomato', 'Potato', 'Maize', 'Sunflower'],
    'Mysuru': ['Sugarcane', 'Maize', 'Sunflower', 'Cotton'],
    'Hubli': ['Cotton', 'Sunflower', 'Groundnut', 'Wheat'],
    'Visakhapatnam': ['Rice', 'Sugarcane', 'Groundnut'],
    'Vijayawada': ['Rice', 'Cotton', 'Chilli', 'Groundnut'],
    'Guntur': ['Cotton', 'Chilli', 'Rice', 'Tobacco'],
    'Hyderabad': ['Rice', 'Maize', 'Cotton', 'Sunflower'],
    'Warangal': ['Cotton', 'Rice', 'Maize', 'Sugarcane'],
    'Thiruvananthapuram': ['Rice', 'Coconut', 'Banana', 'Tapioca'],
    'Kochi': ['Rice', 'Coconut', 'Banana', 'Vegetables'],
    'Ludhiana': ['Wheat', 'Rice', 'Cotton', 'Maize'],
    'Amritsar': ['Wheat', 'Rice', 'Sugarcane'],
    'Lucknow': ['Wheat', 'Rice', 'Sugarcane', 'Potato'],
    'Kanpur': ['Wheat', 'Rice', 'Mustard', 'Sugarcane'],
    'Jaipur': ['Wheat', 'Mustard', 'Groundnut', 'Bajra'],
    'Jodhpur': ['Bajra', 'Wheat', 'Mustard', 'Groundnut'],
    'Ahmedabad': ['Cotton', 'Groundnut', 'Wheat', 'Bajra'],
    'Surat': ['Sugarcane', 'Rice', 'Cotton', 'Banana'],
    'Bhopal': ['Wheat', 'Soybean', 'Rice', 'Maize'],
    'Indore': ['Wheat', 'Soybean', 'Cotton', 'Onion'],
    'Kolkata': ['Rice', 'Jute', 'Vegetables', 'Potato'],
  };
  return districtCrops[district] ?? ['Rice', 'Wheat', 'Maize', 'Groundnut', 'Sunflower'];
}

// CROP MODEL
class CropInfo {
  final String name, emoji, fertilizer, harvest, imageUrl, description, soilSuitability;
  final String fertilizerPerHectare, nitrogenPerHectare, phosphorusPerHectare, potassiumPerHectare;

  CropInfo({
    required this.name, required this.emoji, required this.fertilizer,
    required this.harvest, required this.imageUrl, required this.description,
    required this.soilSuitability, required this.fertilizerPerHectare,
    required this.nitrogenPerHectare, required this.phosphorusPerHectare,
    required this.potassiumPerHectare,
  });
}

CropInfo recommendCrop(int n, int p, int k, double ph) {
  if (n < 30 && p < 30 && ph >= 5.5 && ph <= 7.0) {
    return CropInfo(
      name: 'Rice (நெல்)', emoji: '🌾', fertilizer: 'Urea + DAP', harvest: '120-150 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/3082/3082040.png',
      description: 'Best for wet and clayey soils with high water availability.',
      soilSuitability: 'Clay / Loamy Soil',
      fertilizerPerHectare: 'Urea: 100 kg/ha + DAP: 50 kg/ha',
      nitrogenPerHectare: '100 kg N/ha', phosphorusPerHectare: '50 kg P/ha', potassiumPerHectare: '50 kg K/ha',
    );
  }
  if (n >= 30 && n < 60 && p >= 30 && k >= 30 && ph >= 6.0 && ph <= 7.5) {
    return CropInfo(
      name: 'Wheat (கோதுமை)', emoji: '🌿', fertilizer: 'Urea + SSP', harvest: '110-130 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/2909/2909748.png',
      description: 'Grows well in cool climates with moderate rainfall.',
      soilSuitability: 'Loamy / Clay Loam',
      fertilizerPerHectare: 'Urea: 130 kg/ha + SSP: 375 kg/ha',
      nitrogenPerHectare: '120 kg N/ha', phosphorusPerHectare: '60 kg P/ha', potassiumPerHectare: '40 kg K/ha',
    );
  }
  if (n >= 60 && p >= 40 && k >= 40 && ph >= 5.5 && ph <= 7.0) {
    return CropInfo(
      name: 'Maize (மக்காச்சோளம்)', emoji: '🌽', fertilizer: 'NPK 10-26-26', harvest: '90-110 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/6044/6044080.png',
      description: 'Requires well-drained fertile soil with good sunlight.',
      soilSuitability: 'Sandy Loam / Loamy',
      fertilizerPerHectare: 'NPK: 250 kg/ha + Urea: 110 kg/ha',
      nitrogenPerHectare: '150 kg N/ha', phosphorusPerHectare: '75 kg P/ha', potassiumPerHectare: '75 kg K/ha',
    );
  }
  if (n < 40 && p >= 20 && k >= 20 && ph >= 6.5 && ph <= 8.0) {
    return CropInfo(
      name: 'Cotton (பருத்தி)', emoji: '🌸', fertilizer: 'NPK + Boron', harvest: '150-180 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/3082/3082055.png',
      description: 'Ideal for black soil with warm and dry climate.',
      soilSuitability: 'Black / Clay Soil',
      fertilizerPerHectare: 'Urea: 109 kg/ha + SSP: 312 kg/ha + MOP: 67 kg/ha',
      nitrogenPerHectare: '100 kg N/ha', phosphorusPerHectare: '50 kg P/ha', potassiumPerHectare: '50 kg K/ha',
    );
  }
  if (p < 40 && n >= 20 && ph >= 6.0 && ph <= 7.0) {
    return CropInfo(
      name: 'Groundnut (நிலக்கடலை)', emoji: '🥜', fertilizer: 'DAP (18-46-0)', harvest: '110-120 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/1135/1135519.png',
      description: 'Grows well in sandy loam soil with good drainage.',
      soilSuitability: 'Sandy Loam Soil',
      fertilizerPerHectare: 'DAP: 100 kg/ha + MOP: 50 kg/ha',
      nitrogenPerHectare: '25 kg N/ha', phosphorusPerHectare: '50 kg P/ha', potassiumPerHectare: '75 kg K/ha',
    );
  }
  if (k < 40 && n >= 30 && ph >= 6.0 && ph <= 7.5) {
    return CropInfo(
      name: 'Banana (வாழை)', emoji: '🍌', fertilizer: 'Potash (MOP)', harvest: '11-12 Months',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/415/415733.png',
      description: 'Needs rich loamy soil with high potassium content.',
      soilSuitability: 'Loamy / Alluvial Soil',
      fertilizerPerHectare: 'Urea: 870 kg/ha + MOP: 1000 kg/ha',
      nitrogenPerHectare: '200 kg N/ha', phosphorusPerHectare: '60 kg P/ha', potassiumPerHectare: '300 kg K/ha',
    );
  }
  if (n >= 70 && p >= 50 && k >= 50) {
    return CropInfo(
      name: 'Sugarcane (கரும்பு)', emoji: '🎋', fertilizer: 'NPK Mix + Urea', harvest: '12-18 Months',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/2454/2454297.png',
      description: 'Requires deep fertile soil with good water retention.',
      soilSuitability: 'Loamy / Clay Loam',
      fertilizerPerHectare: 'Urea: 500 kg/ha + SSP: 500 kg/ha + MOP: 200 kg/ha',
      nitrogenPerHectare: '250 kg N/ha', phosphorusPerHectare: '100 kg P/ha', potassiumPerHectare: '120 kg K/ha',
    );
  }
  if (n >= 40 && p >= 40 && k < 50 && ph >= 6.0 && ph <= 7.0) {
    return CropInfo(
      name: 'Tomato (தக்காளி)', emoji: '🍅', fertilizer: 'NPK 19-19-19', harvest: '60-80 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/1202/1202180.png',
      description: 'Grows best in well-drained sandy loam soil.',
      soilSuitability: 'Sandy Loam Soil',
      fertilizerPerHectare: 'NPK 19-19-19: 200 kg/ha + Urea: 100 kg/ha',
      nitrogenPerHectare: '180 kg N/ha', phosphorusPerHectare: '90 kg P/ha', potassiumPerHectare: '90 kg K/ha',
    );
  }
  if (p >= 30 && k >= 30 && n < 50 && ph >= 6.0 && ph <= 7.5) {
    return CropInfo(
      name: 'Onion (வெங்காயம்)', emoji: '🧅', fertilizer: 'SSP + Potash', harvest: '90-120 Days',
      imageUrl: 'https://cdn-icons-png.flaticon.com/512/1135/1135535.png',
      description: 'Prefers well-drained loamy soil with mild climate.',
      soilSuitability: 'Loamy / Sandy Soil',
      fertilizerPerHectare: 'Urea: 217 kg/ha + SSP: 375 kg/ha + MOP: 100 kg/ha',
      nitrogenPerHectare: '100 kg N/ha', phosphorusPerHectare: '50 kg P/ha', potassiumPerHectare: '50 kg K/ha',
    );
  }
  return CropInfo(
    name: 'Sunflower (சூரியகாந்தி)', emoji: '🌻', fertilizer: 'DAP + Potash', harvest: '90-100 Days',
    imageUrl: 'https://cdn-icons-png.flaticon.com/512/3082/3082073.png',
    description: 'Tolerates various soils, needs good sunlight.',
    soilSuitability: 'Loamy / Sandy Loam',
    fertilizerPerHectare: 'DAP: 100 kg/ha + MOP: 67 kg/ha + Urea: 87 kg/ha',
    nitrogenPerHectare: '90 kg N/ha', phosphorusPerHectare: '60 kg P/ha', potassiumPerHectare: '40 kg K/ha',
  );
}

// MOTOR LOGIC
Map<String, dynamic> getMotorStatus(double temp) {
  if (temp >= 35) {
    return {
      'status': '🔴 TURN ON MOTOR NOW!',
      'message': 'Temperature is very HIGH (${temp}°C)!\nCrops need water urgently!\nTurn ON the irrigation motor immediately!',
      'advice': '⚠️ Crops may die without water at this temperature!',
      'color': Colors.red, 'icon': Icons.power,
    };
  }
  if (temp >= 25) {
    return {
      'status': '🟡 CHECK SOIL MOISTURE',
      'message': 'Temperature is MODERATE (${temp}°C).\nCheck soil moisture before turning on motor.',
      'advice': '💡 Water your crops if soil is dry.',
      'color': Colors.orange, 'icon': Icons.warning_amber,
    };
  }
  return {
    'status': '🟢 MOTOR OFF',
    'message': 'Temperature is COOL (${temp}°C).\nNo need to turn on the motor.',
    'advice': '✅ Save water — no irrigation needed now.',
    'color': Colors.green, 'icon': Icons.check_circle,
  };
}

// HOME SCREEN
class CropHomeScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const CropHomeScreen({super.key, required this.onLogout});
  @override
  State<CropHomeScreen> createState() => _CropHomeScreenState();
}

class _CropHomeScreenState extends State<CropHomeScreen> {
  final apiKey = '9dffcc67991ed8824ddb2b51703b44a9';
  String temperature = 'Select district first';
  String humidity = '--';
  double tempValue = 0.0;
  String? selectedState;
  String? selectedDistrict;
  List<String> districtList = [];
  List<String> districtCropSuggestions = [];
  final soilTypeController = TextEditingController();
  final phController = TextEditingController();
  final nitrogenController = TextEditingController();
  final phosphorusController = TextEditingController();
  final potassiumController = TextEditingController();
  bool showKgHectare = false;
  CropInfo? cropResult;
  bool showResult = false;

  Future<void> fetchWeatherForDistrict(String district) async {
    setState(() {
      temperature = 'Loading...';
      humidity = 'Loading...';
    });
    try {
      final url = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$district,IN&appid=$apiKey&units=metric');
      final response = await http.get(url);
      final data = jsonDecode(response.body);
      setState(() {
        tempValue = data['main']['temp'].toDouble();
        temperature = '$tempValue °C';
        humidity = '${data['main']['humidity']} %';
      });
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) showMotorPopup();
      });
    } catch (e) {
      setState(() {
        temperature = 'Unavailable';
        humidity = 'Unavailable';
        tempValue = 30.0;
      });
    }
  }

  void showMotorPopup() {
    final motor = getMotorStatus(tempValue);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(motor['icon'], color: motor['color'], size: 28),
          const SizedBox(width: 10),
          const Text('💧 Motor Alert', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (motor['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: motor['color'], width: 2),
            ),
            child: Text(motor['status'],
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: motor['color']),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 14),
          Text(motor['message'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
            child: Text(motor['advice'],
                style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: motor['color']),
                textAlign: TextAlign.center),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK, Got it!', style: TextStyle(color: Colors.green, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void getCropRecommendation() {
    final n = int.tryParse(nitrogenController.text) ?? 0;
    final p = int.tryParse(phosphorusController.text) ?? 0;
    final k = int.tryParse(potassiumController.text) ?? 0;
    final ph = double.tryParse(phController.text) ?? 7.0;
    setState(() {
      cropResult = recommendCrop(n, p, k, ph);
      showResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌱 Smart Crop Recommendation'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (tempValue > 0)
            IconButton(icon: const Icon(Icons.water_drop), onPressed: showMotorPopup),
          IconButton(icon: const Icon(Icons.logout), onPressed: widget.onLogout),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // LOCATION SECTION
            const Text('📍 Select Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: selectedState,
              decoration: InputDecoration(
                labelText: 'Select State (மாநிலம்)',
                prefixIcon: const Icon(Icons.map, color: Colors.green),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: stateDistricts.keys
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedState = val;
                  selectedDistrict = null;
                  districtList = stateDistricts[val] ?? [];
                  districtCropSuggestions = [];
                  temperature = 'Select district';
                  humidity = '--';
                });
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: selectedDistrict,
              decoration: InputDecoration(
                labelText: 'Select District (மாவட்டம்)',
                prefixIcon: const Icon(Icons.location_city, color: Colors.green),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: districtList
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: selectedState == null
                  ? null
                  : (val) {
                      setState(() {
                        selectedDistrict = val;
                        districtCropSuggestions = getDistrictCropSuggestions(val!);
                      });
                      fetchWeatherForDistrict(val!);
                    },
            ),

            const SizedBox(height: 16),

            // WEATHER CARD
            if (selectedDistrict != null)
              Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Text('📍 $selectedDistrict, $selectedState',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      Column(children: [
                        const Icon(Icons.thermostat, color: Colors.orange, size: 32),
                        const Text('Temperature', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(temperature),
                      ]),
                      Column(children: [
                        const Icon(Icons.water_drop, color: Colors.blue, size: 32),
                        const Text('Humidity', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(humidity),
                      ]),
                      Column(children: [
                        Icon(Icons.power, size: 32,
                            color: tempValue >= 35 ? Colors.red : tempValue >= 25 ? Colors.orange : Colors.green),
                        const Text('Motor', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          tempValue >= 35 ? 'ON 🔴' : tempValue >= 25 ? 'CHECK 🟡' : 'OFF 🟢',
                          style: TextStyle(fontWeight: FontWeight.bold,
                              color: tempValue >= 35 ? Colors.red : tempValue >= 25 ? Colors.orange : Colors.green),
                        ),
                      ]),
                    ]),
                  ]),
                ),
              ),

            // DISTRICT CROP SUGGESTIONS
            if (districtCropSuggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: Colors.teal.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('🌾 Crops Suitable for $selectedDistrict',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 14)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8, runSpacing: 6,
                      children: districtCropSuggestions.map((crop) => Chip(
                        label: Text(crop, style: const TextStyle(fontSize: 12)),
                        backgroundColor: Colors.teal.shade100,
                        avatar: const Icon(Icons.eco, size: 16, color: Colors.teal),
                      )).toList(),
                    ),
                  ]),
                ),
              ),
            ],

            // MOTOR ALERT BUTTON
            if (selectedDistrict != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: showMotorPopup,
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('💧 Check Motor / Irrigation Alert', style: TextStyle(fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // NPK UNIT TOGGLE
            Card(
              color: Colors.orange.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('NPK Input Unit:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Row(children: [
                    Text('mg/kg', style: TextStyle(
                        color: !showKgHectare ? Colors.green : Colors.grey,
                        fontWeight: !showKgHectare ? FontWeight.bold : FontWeight.normal)),
                    Switch(
                      value: showKgHectare,
                      onChanged: (val) => setState(() => showKgHectare = val),
                      activeColor: Colors.green,
                    ),
                    Text('kg/ha', style: TextStyle(
                        color: showKgHectare ? Colors.green : Colors.grey,
                        fontWeight: showKgHectare ? FontWeight.bold : FontWeight.normal)),
                  ]),
                ]),
              ),
            ),

            const SizedBox(height: 16),

            // SOIL INPUT
            const Text('Enter Soil Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 12),

            _buildTextField(soilTypeController, 'Soil Type (மண் வகை)', Icons.landscape),
            _buildTextField(phController, 'pH Value (மண் பி.எச்)', Icons.science, isDecimal: true),
            _buildNPKField(nitrogenController, 'Nitrogen N (நைட்ரஜன்)', Icons.grass),
            _buildNPKField(phosphorusController, 'Phosphorus P (பாஸ்பரஸ்)', Icons.grain),
            _buildNPKField(potassiumController, 'Potassium K (பொட்டாசியம்)', Icons.spa),

            const SizedBox(height: 16),

            // RECOMMEND BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: getCropRecommendation,
                icon: const Icon(Icons.search),
                label: const Text('Recommend Crop (பரிந்துரைக்கவும்)', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // RESULT CARD
            if (showResult && cropResult != null)
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.green.shade700,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    const Text('✅ Recommendation Result',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Image.network(cropResult!.imageUrl, width: 100, height: 100,
                        errorBuilder: (_, __, ___) =>
                            Text(cropResult!.emoji, style: const TextStyle(fontSize: 60))),
                    const SizedBox(height: 12),
                    Text('${cropResult!.emoji} ${cropResult!.name}',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(cropResult!.description,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                        textAlign: TextAlign.center),
                    const Divider(color: Colors.white30, height: 24),
                    _buildResultRow(Icons.landscape, 'Soil Type', cropResult!.soilSuitability),
                    const SizedBox(height: 8),
                    _buildResultRow(Icons.calendar_month, 'Harvest Time', cropResult!.harvest),
                    const Divider(color: Colors.white30, height: 24),
                    const Text('🧪 Fertilizer Plan (per Hectare / ஹெக்டேர்)',
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildResultRow(Icons.eco, 'Fertilizer', cropResult!.fertilizer),
                    const SizedBox(height: 6),
                    _buildResultRow(Icons.science, 'Quantity', cropResult!.fertilizerPerHectare),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(children: [
                        const Text('NPK Requirement per Hectare',
                            style: TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                          _buildNPKChip('N', cropResult!.nitrogenPerHectare, Colors.blue),
                          _buildNPKChip('P', cropResult!.phosphorusPerHectare, Colors.orange),
                          _buildNPKChip('K', cropResult!.potassiumPerHectare, Colors.purple),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildNPKField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: '$label (${showKgHectare ? "kg/ha" : "mg/kg"})',
          prefixIcon: Icon(icon, color: Colors.green),
          suffixText: showKgHectare ? 'kg/ha' : 'mg/kg',
          suffixStyle: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {bool isNumber = false, bool isDecimal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: isNumber
            ? TextInputType.number
            : isDecimal
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(IconData icon, String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: Colors.white70, size: 20),
      const SizedBox(width: 8),
      Text('$label: ', style: const TextStyle(color: Colors.white70, fontSize: 15)),
      Flexible(child: Text(value,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
    ]);
  }

  Widget _buildNPKChip(String label, String value, Color color) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 12), textAlign: TextAlign.center),
    ]);
  }
}
