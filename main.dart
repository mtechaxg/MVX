import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MvxApp());

class MvxApp extends StatelessWidget {
  const MvxApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF101B35);
    const blue = Color(0xFF2563EB);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MVX',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy, foregroundColor: Colors.white, centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
      home: const ConverterPage(),
    );
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});
  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final amountController = TextEditingController(text: '1');
  Map<String, dynamic> rates = {};
  String from = 'USD';
  String to = 'PKR';
  String? updated;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadRates();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> loadRates() async {
    setState(() { loading = true; error = null; });
    try {
      final uri = Uri.parse('https://open.er-api.com/v6/latest/USD');
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) throw Exception('Server response: ${response.statusCode}');
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['result'] != 'success' || data['rates'] is! Map) {
        throw Exception('Exchange-rate service returned an invalid response.');
      }
      final nextRates = Map<String, dynamic>.from(data['rates'] as Map);
      if (!nextRates.containsKey('USD') || !nextRates.containsKey('PKR')) {
        throw Exception('USD ya PKR rate available nahi hai.');
      }
      if (!mounted) return;
      setState(() {
        rates = nextRates;
        updated = data['time_last_update_utc']?.toString();
        if (!rates.containsKey(from)) from = 'USD';
        if (!rates.containsKey(to)) to = 'PKR';
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = 'Rates load nahi ho sake. Internet check karke dobara try karein.'; });
    }
  }

  List<String> get codes {
    final list = rates.keys.map((e) => e.toString()).toList()..sort();
    return list;
  }

  double? get converted {
    final value = double.tryParse(amountController.text.trim());
    final fromRate = double.tryParse('${rates[from]}');
    final toRate = double.tryParse('${rates[to]}');
    if (value == null || fromRate == null || toRate == null || fromRate == 0) return null;
    return value / fromRate * toRate;
  }

  String format(double value) {
    if (!value.isFinite) return '—';
    return value.toStringAsFixed(value.abs() >= 1000 ? 2 : 4);
  }

  void swap() => setState(() { final old = from; from = to; to = old; });

  @override
  Widget build(BuildContext context) {
    final result = converted;
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('MVX', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.8)),
          Text('MICROVERSE', style: TextStyle(fontSize: 10, letterSpacing: 2.2, color: Color(0xFFB9CCF8))),
        ]),
        actions: [
          IconButton(onPressed: loading ? null : loadRates, icon: const Icon(Icons.refresh), tooltip: 'Refresh rates'),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF173B83), Color(0xFF2563EB)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('GLOBAL CURRENCY CONVERTER', style: TextStyle(color: Color(0xFFDCE8FF), fontSize: 11, letterSpacing: 1.3, fontWeight: FontWeight.w700)),
                SizedBox(height: 10),
                Text('Convert currencies\\nwith confidence.', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.2, fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text('Simple • Clear • Worldwide', style: TextStyle(color: Color(0xFFDCE8FF))),
              ]),
            ),
            const SizedBox(height: 22),
            const Text('AMOUNT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1, color: Color(0xFF52617A))),
            const SizedBox(height: 8),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'Enter amount', prefixIcon: Icon(Icons.payments_outlined)),
            ),
            const SizedBox(height: 18),
            const Text('FROM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1, color: Color(0xFF52617A))),
            const SizedBox(height: 8),
            currencyDropdown(from, (v) => setState(() => from = v!)),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: IconButton.filledTonal(
                  onPressed: rates.isEmpty ? null : swap,
                  icon: const Icon(Icons.swap_vert_rounded),
                  tooltip: 'Swap currencies',
                ),
              ),
            ),
            const Text('TO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1, color: Color(0xFF52617A))),
            const SizedBox(height: 8),
            currencyDropdown(to, (v) => setState(() => to = v!)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFE2E8F0))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('CONVERTED AMOUNT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: Color(0xFF64748B))),
                const SizedBox(height: 10),
                if (loading) const LinearProgressIndicator()
                else Text(result == null ? 'Enter a valid amount' : '$to  ${format(result)}',
                    style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: Color(0xFF173B83))),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                  TextButton(onPressed: loadRates, child: const Text('Try again')),
                ],
                if (!loading && error == null && updated != null) ...[
                  const SizedBox(height: 8),
                  Text('Rate data updated: $updated', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                ],
              ]),
            ),
            const SizedBox(height: 18),
            const Text('Rates by Exchange Rate API', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), decoration: TextDecoration.underline)),
            const SizedBox(height: 5),
            const Text('Rates are indicative and update daily. Bank, card and money-transfer rates may differ. This app does not transfer or exchange money.',
              style: TextStyle(fontSize: 11, height: 1.4, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }

  Widget currencyDropdown(String selected, ValueChanged<String?> onChanged) {
    if (codes.isEmpty) {
      return const InputDecorator(
        decoration: InputDecoration(),
        child: Text('Loading currencies…'),
      );
    }
    final safeValue = codes.contains(selected) ? selected : codes.first;
    return DropdownButtonFormField<String>(
      value: safeValue,
      isExpanded: true,
      decoration: const InputDecoration(prefixIcon: Icon(Icons.public)),
      items: codes.map((code) => DropdownMenuItem(
        value: code,
        child: Text('$code  ${currencyNames[code] ?? ''}', overflow: TextOverflow.ellipsis),
      )).toList(),
      onChanged: onChanged,
    );
  }
}

const Map<String, String> currencyNames = {
  'AED':'UAE Dirham','AFN':'Afghan Afghani','AUD':'Australian Dollar','BDT':'Bangladeshi Taka',
  'BHD':'Bahraini Dinar','BRL':'Brazilian Real','CAD':'Canadian Dollar','CHF':'Swiss Franc',
  'CNY':'Chinese Yuan','DKK':'Danish Krone','EGP':'Egyptian Pound','EUR':'Euro',
  'GBP':'British Pound','HKD':'Hong Kong Dollar','IDR':'Indonesian Rupiah','INR':'Indian Rupee',
  'IQD':'Iraqi Dinar','IRR':'Iranian Rial','JPY':'Japanese Yen','KES':'Kenyan Shilling',
  'KWD':'Kuwaiti Dinar','LKR':'Sri Lankan Rupee','MYR':'Malaysian Ringgit','NOK':'Norwegian Krone',
  'NPR':'Nepalese Rupee','NZD':'New Zealand Dollar','OMR':'Omani Rial','PHP':'Philippine Peso',
  'PKR':'Pakistani Rupee','QAR':'Qatari Riyal','SAR':'Saudi Riyal','SEK':'Swedish Krona',
  'SGD':'Singapore Dollar','THB':'Thai Baht','TRY':'Turkish Lira','USD':'US Dollar',
  'VND':'Vietnamese Dong','ZAR':'South African Rand'
};
