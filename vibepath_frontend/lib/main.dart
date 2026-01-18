import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:html' as html; // Optimized for Web Downloads

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: VibePathApp(),
    ));

class VibePathApp extends StatefulWidget {
  const VibePathApp({super.key});

  @override
  State<VibePathApp> createState() => _VibePathAppState();
}

class _VibePathAppState extends State<VibePathApp> {
  // --- STATE & CONTROLLERS ---
  bool _isLoggedIn = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _moodController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController(text: "1");
  final TextEditingController _doubtController = TextEditingController();

  String _selectedGender = 'Male';
  String _selectedIntent = 'Vacation / Leisure';
  String _selectedGroupType = 'Solo';
  
  // --- NEW BUDGET STATES ---
  String _selectedTier = 'Budget Trip';
  bool _isDomestic = true; 
  
  List<String> _recommendations = [];
  bool _isLoading = false;

  final Set<String> _waitlist = {}; 

  final List<String> _intents = [
    'Vacation / Leisure', 'Adventure', 'Business', 'Pilgrimage / Religious',
    'Medical tourism', 'Education', 'Family visit', 'Cultural exploration',
    'Baby tourism', 'Couple tourism'
  ];
  final List<String> _groupTypes = ['Solo', 'Couple', 'Friend', 'Family'];
  final List<String> _budgetTiers = ['Budget Trip', 'Standard / Mid-Range', 'Premium Trip', 'Luxury Trip'];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _moodController.dispose();
    _cityController.dispose();
    _ageController.dispose();
    _sizeController.dispose();
    _doubtController.dispose();
    super.dispose();
  }

  // --- BUDGET DATA CALCULATION ---
  String _getBudgetText() {
    final Map<String, Map<String, Map<String, String>>> budgetData = {
      'Adventure': {
        'Budget Trip': {'D': '₹5,000 – ₹15,000', 'I': '₹20,000 – ₹50,000'},
        'Standard / Mid-Range': {'D': '₹15,000 – ₹35,000', 'I': '₹50,000 – ₹1,50,000'},
        'Premium Trip': {'D': '₹35,000 – ₹70,000', 'I': '₹1,50,000 – ₹3,00,000'},
        'Luxury Trip': {'D': '₹70,000+', 'I': '₹3,00,000+'},
      },
      'Pilgrimage / Religious': {
        'Budget Trip': {'D': '₹4,000 – ₹20,000', 'I': '₹90,000 – ₹1,30,000'},
        'Standard / Mid-Range': {'D': '₹20,000 – ₹40,000', 'I': '₹1,30,001 – ₹1,70,000'},
        'Premium Trip': {'D': '₹40,001 – ₹75,000', 'I': '₹1,70,001 – ₹2,50,000'},
        'Luxury Trip': {'D': '₹75,000+', 'I': '₹2,50,000+'},
      },
      'Medical tourism': {
        'Budget Trip': {'D': '₹30,000 – ₹1,50,000', 'I': '₹90,000 – ₹1,30,000'},
        'Standard / Mid-Range': {'D': '₹1,50,001 – ₹4,00,000', 'I': '₹4,00,001 – ₹8,00,000'},
        'Premium Trip': {'D': '₹4,00,001 – ₹10,00,000', 'I': '₹8,00,001 – ₹15,00,000'},
        'Luxury Trip': {'D': '₹10,00,001+', 'I': '₹15,00,001+'},
      },
      'Education': {
        'Budget Trip': {'D': '₹1,500 – ₹10,000', 'I': '₹5,00,000 – ₹12,00,000'},
        'Standard / Mid-Range': {'D': '₹10,001 – ₹30,000', 'I': '₹12,00,001 – ₹25,00,000'},
        'Premium Trip': {'D': '₹30,001 – ₹60,000', 'I': '₹25,00,001 – ₹40,00,000'},
        'Luxury Trip': {'D': '₹60,001+', 'I': '₹40,00,001+'},
      },
      'Family visit': {
        'Budget Trip': {'D': '₹10,000 – ₹30,000', 'I': '₹40,000 – ₹90,000'},
        'Standard / Mid-Range': {'D': '₹30,001 – ₹60,000', 'I': '₹90,001 – ₹1,80,000'},
        'Premium Trip': {'D': '₹60,001 – ₹1,20,000', 'I': '₹1,80,001 – ₹3,50,000'},
        'Luxury Trip': {'D': '₹1,20,001+', 'I': '₹3,50,001+'},
      },
      'Cultural exploration': {
        'Budget Trip': {'D': '₹10,000 – ₹25,000', 'I': '₹40,000 – ₹90,000'},
        'Standard / Mid-Range': {'D': '₹25,001 – ₹50,000', 'I': '₹90,001 – ₹1,80,000'},
        'Premium Trip': {'D': '₹50,001 – ₹1,00,000', 'I': '₹1,80,001 – ₹3,50,000'},
        'Luxury Trip': {'D': '₹1,00,001+', 'I': '₹3,50,001+'},
      },
      'Baby tourism': {
        'Budget Trip': {'D': '₹30,000 – ₹60,000', 'I': '₹40,000 – ₹1,20,000'},
        'Standard / Mid-Range': {'D': '₹60,001 – ₹1,20,000', 'I': '₹1,20,001 – ₹2,50,000'},
        'Premium Trip': {'D': '₹1,20,001 – ₹2,00,000', 'I': '₹2,50,001 – ₹5,00,000'},
        'Luxury Trip': {'D': '₹2,00,001+', 'I': '₹5,00,001+'},
      },
      'Couple tourism': {
        'Budget Trip': {'D': '₹8,000 – ₹20,000', 'I': '₹55,000 – ₹1,00,000'},
        'Standard / Mid-Range': {'D': '₹20,001 – ₹40,000', 'I': '₹1,00,001 – ₹2,00,000'},
        'Premium Trip': {'D': '₹40,001 – ₹70,000', 'I': '₹2,00,001 – ₹4,00,000'},
        'Luxury Trip': {'D': '₹70,001+', 'I': '₹4,00,001+'},
      }
    };

    if (!budgetData.containsKey(_selectedIntent)) return "Custom budget for $_selectedIntent";
    return budgetData[_selectedIntent]![_selectedTier]![_isDomestic ? 'D' : 'I']!;
  }

  // --- SUBSCRIPTION HELPER WIDGET ---
  Widget _buildSubscriptionCard({
    required String title,
    required String price,
    required String duration,
    required String description,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 5),
            Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(duration, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const Divider(),
            Text(description, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: color),
                child: const Text("Activate", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- PERSISTENT DOWNLOAD REPORT (WEB VERSION) ---
  void _downloadReport() {
    if (_recommendations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Search for vibes first to generate a report!")),
      );
      return;
    }

    String recList = _recommendations.map((item) => "<li>$item</li>").join("");
    String waitList = _waitlist.isEmpty 
        ? "<li>No items saved.</li>" 
        : _waitlist.map((item) => "<li>$item</li>").join("");

    String htmlContent = """
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="UTF-8">
      <title>VibePath AI Report</title>
      <style>
        body { font-family: 'Arial', sans-serif; padding: 40px; background-color: #f0f2f5; }
        .report-box { background: white; padding: 30px; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.1); max-width: 700px; margin: auto; }
        h1 { color: #673AB7; text-align: center; }
        .meta { background: #f9f9f9; padding: 15px; border-radius: 8px; margin-bottom: 20px; }
        .footer { text-align: center; color: #888; margin-top: 30px; font-size: 12px; }
        h2 { color: #333; border-left: 5px solid #673AB7; padding-left: 10px; }
      </style>
    </head>
    <body>
      <div class="report-box">
        <h1>VibePath AI Travel Report</h1>
        <div class="meta">
          <p><b>City:</b> ${_cityController.text}</p>
          <p><b>Mood:</b> ${_moodController.text}</p>
          <p><b>Travel Intent:</b> $_selectedIntent</p>
          <p><b>Budget Plan:</b> $_selectedTier (${_getBudgetText()})</p>
        </div>
        <h2>Recommendations</h2>
        <ul>$recList</ul>
        <h2>My Waitlist</h2>
        <ul>$waitList</ul>
        <div class="footer">Generated by VibePath AI - Your Intelligent Partner</div>
      </div>
    </body>
    </html>
    """;

    try {
      final bytes = utf8.encode(htmlContent);
      final blob = html.Blob([bytes], 'text/html');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", "VibePath_Travel_Report.html")
        ..click();
      html.Url.revokeObjectUrl(url);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("HTML Report downloaded successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Download failed. Browser blocked the action.")),
      );
    }
  }

  // --- WAITLIST VIEW ---
  void _showWaitlistPage() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text("My Saved Waitlist", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const Divider(),
              Expanded(
                child: _waitlist.isEmpty
                    ? const Center(child: Text("Your waitlist is empty."))
                    : ListView.builder(
                        itemCount: _waitlist.length,
                        itemBuilder: (context, index) {
                          String item = _waitlist.elementAt(index);
                          return ListTile(
                            leading: const Icon(Icons.favorite, color: Colors.red),
                            title: Text(item),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                setState(() => _waitlist.remove(item));
                                setModalState(() {});
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- ASK AI ---
  void _showDoubtSheet() {
    String aiResponse = "Ask me anything about your trip!";
    bool isChatLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Ask VibePath AI", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                child: Text(aiResponse),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _doubtController,
                decoration: InputDecoration(
                  hintText: "Ask a doubt...",
                  border: const OutlineInputBorder(),
                  suffixIcon: isChatLoading 
                    ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2))
                    : IconButton(
                        icon: const Icon(Icons.send, color: Colors.deepPurple),
                        onPressed: () async {
                          if (_doubtController.text.isEmpty) return;
                          setModalState(() => isChatLoading = true);
                          try {
                            const String macIp = "10.172.229.39";
                            final url = 'http://$macIp:8000/ask-ai?question=${Uri.encodeComponent(_doubtController.text)}&context=${Uri.encodeComponent(_cityController.text)}';
                            final res = await http.get(Uri.parse(url));
                            final data = json.decode(res.body);
                            setModalState(() {
                              aiResponse = data['answer'];
                              _doubtController.clear();
                            });
                          } catch (e) {
                            setModalState(() => aiResponse = "Server connection error.");
                          } finally {
                            setModalState(() => isChatLoading = false);
                          }
                        },
                      ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- API RECOMMENDATIONS ---
  Future<void> _getRecommendations() async {
    int size = int.tryParse(_sizeController.text) ?? 1;

    if ((_selectedGroupType == 'Family' || _selectedGroupType == 'Friend') && size <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Group size must be 3 or more for Family/Friends.")),
      );
      return;
    }

    if (_moodController.text.isEmpty || _cityController.text.isEmpty || _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      const String macIp = "10.172.229.39"; 
      final url = 'http://$macIp:8000/get-vibe?mood=${_moodController.text}&city=${_cityController.text}&age=${_ageController.text}&gender=$_selectedGender&intent=$_selectedIntent&group_type=$_selectedGroupType&group_size=$size&tier=$_selectedTier&is_domestic=$_isDomestic';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() { _recommendations = List<String>.from(data['recommendations']); });
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- UI SCREENS ---
  Widget _buildLoginScreen() {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Icon(Icons.auto_awesome, size: 80, color: Colors.deepPurple),
              const Text("VibePath AI", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 40),
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder())),
              const SizedBox(height: 20),
              TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder())),
              const SizedBox(height: 30),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple), onPressed: () => setState(() => _isLoggedIn = true), child: const Text("Sign In", style: TextStyle(color: Colors.white)))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VibePath AI'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.psychology_alt), onPressed: _showDoubtSheet),
          IconButton(icon: const Icon(Icons.favorite), onPressed: _showWaitlistPage),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => setState(() => _isLoggedIn = false)),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.deepPurple),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.amber, size: 40),
                  const SizedBox(height: 10),
                  const Text('Upgrade to Premium', style: TextStyle(color: Colors.white, fontSize: 20)),
                  Text(_emailController.text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            _buildSubscriptionCard(
              title: "Explorer",
              price: "FREE",
              duration: "1 Week",
              description: "• 10 daily vibe searches\n• Basic HTML report\n• Standard AI response speed",
              color: Colors.blue,
            ),
            _buildSubscriptionCard(
              title: "Voyager",
              price: "₹99",
              duration: "1 Month",
              description: "• Unlimited searches\n• Detailed PDF/HTML reports\n• Priority AI assistance",
              color: Colors.deepPurple,
            ),
            _buildSubscriptionCard(
              title: "Globetrotter",
              price: "₹899",
              duration: "12 Months",
              description: "• Everything in Voyager\n• Ad-free experience\n• Exclusive hidden gem vibes",
              color: Colors.green,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _moodController, decoration: const InputDecoration(labelText: 'How is your Mood?', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _cityController, decoration: const InputDecoration(labelText: 'Target City', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            Row(children: [
              Expanded(child: TextField(controller: _ageController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age', border: OutlineInputBorder()))),
              const SizedBox(width: 15),
              Expanded(child: DropdownButtonFormField<String>(value: _selectedGender, decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()), items: ['Male', 'Female', 'Other'].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(), onChanged: (val) => setState(() => _selectedGender = val!))),
            ]),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(value: _selectedIntent, isExpanded: true, decoration: const InputDecoration(labelText: 'Intent', border: OutlineInputBorder()), items: _intents.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(), onChanged: (val) => setState(() => _selectedIntent = val!)),
            const SizedBox(height: 15),
            
            // --- NEW BUDGET UI SECTION ---
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.deepPurple.withOpacity(0.05), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.deepPurple.withOpacity(0.1))),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("Trip Location:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(children: [
                      const Text("Intl"),
                      Switch(value: _isDomestic, activeColor: Colors.deepPurple, onChanged: (v) => setState(() => _isDomestic = v)),
                      const Text("Domestic"),
                    ])
                  ]),
                  const SizedBox(height: 5),
                  DropdownButtonFormField<String>(
                    value: _selectedTier,
                    decoration: const InputDecoration(labelText: 'Budget Tier', border: OutlineInputBorder()),
                    items: _budgetTiers.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _selectedTier = v!),
                  ),
                  const SizedBox(height: 10),
                  Text("Estimated Budget: ${_getBudgetText()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple)),
                ],
              ),
            ),

            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _selectedGroupType, 
              decoration: const InputDecoration(labelText: 'Group Type', border: OutlineInputBorder()), 
              items: _groupTypes.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(), 
              onChanged: (val) => setState(() { 
                _selectedGroupType = val!; 
                if (val == 'Solo') _sizeController.text = "1"; 
                if (val == 'Couple') _sizeController.text = "2";
                if ((val == 'Family' || val == 'Friend') && int.parse(_sizeController.text) < 3) {
                  _sizeController.text = "3";
                }
              })
            ),
            const SizedBox(height: 15),
            if (_selectedGroupType == 'Family' || _selectedGroupType == 'Friend') ...[
              TextField(controller: _sizeController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Group Size (Min 3)', border: OutlineInputBorder())),
              const SizedBox(height: 15),
            ],
            const SizedBox(height: 25),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple), onPressed: _isLoading ? null : _getRecommendations, child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Find My Path', style: TextStyle(color: Colors.white, fontSize: 16)))),
            const SizedBox(height: 25),
            
            // LIST RESULTS
            ListView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: _recommendations.length,
              itemBuilder: (context, index) {
                final vibe = _recommendations[index];
                final isSaved = _waitlist.contains(vibe);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: Colors.deepPurple, child: Text('${index + 1}', style: const TextStyle(color: Colors.white))),
                    title: Text(vibe),
                    trailing: IconButton(
                      icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border, color: isSaved ? Colors.red : null),
                      onPressed: () => setState(() { if (isSaved) _waitlist.remove(vibe); else _waitlist.add(vibe); }),
                    ),
                  ),
                );
              },
            ),

            // DOWNLOAD OPTION
            if (_recommendations.isNotEmpty) ...[
              const SizedBox(height: 30),
              const Divider(),
              ElevatedButton.icon(
                onPressed: _downloadReport,
                icon: const Icon(Icons.download),
                label: const Text("Download Trip Report (HTML)"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
              ),
              const SizedBox(height: 40),
            ]
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoggedIn ? _buildDashboard() : _buildLoginScreen();
  }
}