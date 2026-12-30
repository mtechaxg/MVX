
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MicroverseApp());
}

const Color navy = Color(0xFF101B38);
const Color blue = Color(0xFF246BFD);
const Color background = Color(0xFFF4F7FC);
const Color green = Color(0xFF159B72);
const Color red = Color(0xFFE05252);

class MicroverseApp extends StatelessWidget {
  const MicroverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MICROVERSE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

// --------------------------------------------------
// API SERVICE
// --------------------------------------------------

class ApiService {
  static const String fx = 'api.frankfurter.dev';
  static const String crypto = 'api.coinpaprika.com';

  static Future<dynamic> get(Uri uri) async {
    try {
      final response = await http
          .get(
            uri,
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 429) {
        throw Exception('Request Limit Reached');
      }

      if (response.statusCode >= 500) {
        throw Exception('Server Unavailable');
      }

      if (response.statusCode != 200) {
        throw Exception('Data Not Available');
      }

      return jsonDecode(response.body);
    } on SocketException {
      throw Exception('No Internet Connection');
    } on TimeoutException {
      throw Exception('Server Unavailable');
    } on FormatException {
      throw Exception('Data Not Available');
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Server Unavailable');
    }
  }

  static Future<Map<String, dynamic>> currencies() async {
    final data = await get(
      Uri.https(fx, '/v1/currencies'),
    );

    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> currencyRates() async {
    final data = await get(
      Uri.https(
        fx,
        '/v1/latest',
        {'base': 'USD'},
      ),
    );

    final rates = Map<String, dynamic>.from(data['rates'] ?? {});
    rates['USD'] = 1.0;

    return rates;
  }

  static Future<List<dynamic>> coins() async {
    final data = await get(
      Uri.https(
        crypto,
        '/v1/tickers',
        {'quotes': 'USD'},
      ),
    );

    if (data is! List) {
      throw Exception('Data Not Available');
    }

    return data;
  }

  static Future<List<Map<String, dynamic>>> currencyHistory(
    String code,
    String period,
  ) async {
    final now = DateTime.now();

    final days = period == '24H'
        ? 7
        : period == '7D'
            ? 7
            : period == '30D'
                ? 30
                : period == '1Y'
                    ? 365
                    : 28500;

    final start = period == 'ALL'
        ? '1948-01-01'
        : dateString(now.subtract(Duration(days: days)));

    final target = code == 'USD' ? 'PKR' : code;

    final data = await get(
      Uri.https(
        fx,
        '/v1/$start..',
        {
          'base': 'USD',
          'symbols': target,
        },
      ),
    );

    final Map<String, dynamic> history =
        Map<String, dynamic>.from(data['rates'] ?? {});

    final result = <Map<String, dynamic>>[];

    for (final entry in history.entries) {
      final values = Map<String, dynamic>.from(entry.value);

      if (values[target] is num) {
        result.add({
          'date': entry.key,
          'price': (values[target] as num).toDouble(),
        });
      }
    }

    if (result.isEmpty) {
      throw Exception('History Unavailable');
    }

    return result;
  }

  static Future<List<Map<String, dynamic>>> coinHistory(
    String id,
    String period,
  ) async {
    final now = DateTime.now();

    final days = period == '24H'
        ? 1
        : period == '7D'
            ? 7
            : period == '30D'
                ? 30
                : 365;

    final start = now.subtract(Duration(days: days));

    final data = await get(
      Uri.https(
        crypto,
        '/v1/tickers/$id/historical',
        {
          'start': dateTimeString(start),
          'interval': period == '24H' ? '1h' : '1d',
        },
      ),
    );

    if (data is! List) {
      throw Exception('History Unavailable');
    }

    final result = <Map<String, dynamic>>[];

    for (final item in data) {
      if (item is Map && item['price'] is num) {
        result.add({
          'date': item['timestamp']?.toString() ?? '',
          'price': (item['price'] as num).toDouble(),
        });
      }
    }

    if (result.isEmpty) {
      throw Exception('History Unavailable');
    }

    return result;
  }

  static String dateString(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static String dateTimeString(DateTime d) {
    return d.toUtc().toIso8601String();
  }
}

// --------------------------------------------------
// HELPERS
// --------------------------------------------------

String money(dynamic value) {
  if (value is! num) return '--';

  final n = value.toDouble();

  if (n == 0) return '0';

  if (n.abs() < 0.000001) {
    return n.toStringAsExponential(4);
  }

  if (n.abs() < 0.01) {
    return n.toStringAsFixed(6);
  }

  if (n.abs() < 1) {
    return n.toStringAsFixed(4);
  }

  if (n.abs() < 1000) {
    return n.toStringAsFixed(2);
  }

  return n.toStringAsFixed(2);
}

String flagFor(String code) {
  const flags = {
    'USD': '🇺🇸',
    'PKR': '🇵🇰',
    'INR': '🇮🇳',
    'EUR': '🇪🇺',
    'GBP': '🇬🇧',
    'JPY': '🇯🇵',
    'CNY': '🇨🇳',
    'SAR': '🇸🇦',
    'AED': '🇦🇪',
    'CAD': '🇨🇦',
    'AUD': '🇦🇺',
    'CHF': '🇨🇭',
    'BDT': '🇧🇩',
    'TRY': '🇹🇷',
    'RUB': '🇷🇺',
    'BRL': '🇧🇷',
    'ZAR': '🇿🇦',
    'KRW': '🇰🇷',
    'SGD': '🇸🇬',
    'MYR': '🇲🇾',
    'IDR': '🇮🇩',
    'THB': '🇹🇭',
    'NZD': '🇳🇿',
    'EGP': '🇪🇬',
    'NGN': '🇳🇬',
    'AFN': '🇦🇫',
    'QAR': '🇶🇦',
    'KWD': '🇰🇼',
    'OMR': '🇴🇲',
    'BHD': '🇧🇭',
  };

  return flags[code] ?? '🌐';
}

String errorText(Object error) {
  final message = error.toString();

  if (message.contains('No Internet Connection')) {
    return 'No Internet Connection';
  }

  if (message.contains('Request Limit Reached')) {
    return 'Request Limit Reached';
  }

  if (message.contains('Server Unavailable')) {
    return 'Server Unavailable';
  }

  if (message.contains('History Unavailable')) {
    return 'History Unavailable';
  }

  return 'Data Not Available';
}

// --------------------------------------------------
// HOME PAGE
// --------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedSection = 0;

  bool currencyLoading = true;
  bool coinLoading = true;

  String? currencyError;
  String? coinError;

  Map<String, dynamic> currencyNames = {};
  Map<String, dynamic> currencyRates = {};
  List<dynamic> coinList = [];

  String search = '';

  @override
  void initState() {
    super.initState();
    loadCurrencies();
    loadCoins();
  }

  Future<void> loadCurrencies() async {
    setState(() {
      currencyLoading = true;
      currencyError = null;
    });

    try {
      final results = await Future.wait([
        ApiService.currencies(),
        ApiService.currencyRates(),
      ]);

      if (!mounted) return;

      setState(() {
        currencyNames = Map<String, dynamic>.from(results[0] as Map);
        currencyRates = Map<String, dynamic>.from(results[1] as Map);
        currencyLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        currencyLoading = false;
        currencyError = errorText(e);
      });
    }
  }

  Future<void> loadCoins() async {
    setState(() {
      coinLoading = true;
      coinError = null;
    });

    try {
      final data = await ApiService.coins();

      if (!mounted) return;

      data.sort((a, b) {
        final av = (a['quotes']?['USD']?['market_cap'] ?? 0) as num;
        final bv = (b['quotes']?['USD']?['market_cap'] ?? 0) as num;
        return bv.compareTo(av);
      });

      setState(() {
        coinList = data;
        coinLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        coinLoading = false;
        coinError = errorText(e);
      });
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadCurrencies(),
      loadCoins(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            header(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: refreshAll,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
                  children: [
                    dashboardBanner(),
                    const SizedBox(height: 22),
                    sectionButtons(),
                    const SizedBox(height: 22),
                    searchBox(),
                    const SizedBox(height: 15),
                    if (selectedSection == 0)
                      currencySection()
                    else
                      coinSection(),
                    const SizedBox(height: 25),
                    const Center(
                      child: Text(
                        'MICROVERSE • MARKET INFORMATION',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 12),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [blue, Color(0xFF65A0FF)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.language_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MICROVERSE',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    color: navy,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Explore the world economy',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: refreshAll,
            icon: const Icon(
              Icons.refresh_rounded,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget dashboardBanner() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, Color(0xFF244C94)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WELCOME TO MVX',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'One world.\nOne economy.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Explore currency exchange rates and cryptocurrency market data.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              statusDot(currencyLoading),
              const SizedBox(width: 5),
              const Text(
                'Currencies',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const SizedBox(width: 15),
              statusDot(coinLoading),
              const SizedBox(width: 5),
              const Text(
                'Coins',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget statusDot(bool loading) {
    return Container(
      height: 7,
      width: 7,
      decoration: BoxDecoration(
        color: loading ? Colors.orangeAccent : green,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget sectionButtons() {
    return Row(
      children: [
        Expanded(
          child: sectionButton(
            'CURRENCIES',
            Icons.public_rounded,
            0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: sectionButton(
            'COINS',
            Icons.currency_bitcoin_rounded,
            1,
          ),
        ),
      ],
    );
  }

  Widget sectionButton(String title, IconData icon, int index) {
    final active = selectedSection == index;

    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: () {
        setState(() {
          selectedSection = index;
          search = '';
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: active ? blue : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: active ? blue : const Color(0xFFE3E8F1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: active ? Colors.white : navy,
              size: 19,
            ),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                color: active ? Colors.white : navy,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget searchBox() {
    return TextField(
      onChanged: (value) {
        setState(() {
          search = value.toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: selectedSection == 0
            ? 'Search currency...'
            : 'Search coin...',
        prefixIcon: const Icon(Icons.search, color: blue),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget currencySection() {
    if (currencyLoading) {
      return loadingWidget();
    }

    if (currencyError != null) {
      return errorWidget(currencyError!, loadCurrencies);
    }

    final codes = currencyNames.keys
        .where((code) {
          final name = currencyNames[code].toString().toLowerCase();
          return code.toLowerCase().contains(search) ||
              name.contains(search);
        })
        .toList()
      ..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeading(
          'World Currencies',
          '${codes.length} available',
        ),
        const SizedBox(height: 12),
        if (codes.isEmpty)
          emptyWidget()
        else
          ...codes.map((code) {
            final rate = currencyRates[code];

            return currencyRow(
              code.toString(),
              currencyNames[code].toString(),
              rate,
            );
          }),
      ],
    );
  }

  Widget currencyRow(
    String code,
    String name,
    dynamic rate,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPage(
              title: name,
              symbol: code,
              type: 'currency',
              id: code,
              priceUsd: code == 'USD' ? 1 : rate,
              pricePkr: code == 'PKR'
                  ? 1
                  : code == 'USD'
                      ? currencyRates['PKR']
                      : (rate is num &&
                              currencyRates['PKR'] is num &&
                              rate != 0)
                          ? (currencyRates['PKR'] as num) / rate
                          : null,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFE6EAF1)),
          ),
        ),
        child: Row(
          children: [
            Text(
              flagFor(code),
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: navy,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rate == null ? '--' : money(rate),
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const Text(
                  'per 1 USD',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 7),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget coinSection() {
    if (coinLoading) {
      return loadingWidget();
    }

    if (coinError != null) {
      return errorWidget(coinError!, loadCoins);
    }

    final filtered = coinList.where((coin) {
      final name = (coin['name'] ?? '').toString().toLowerCase();
      final symbol = (coin['symbol'] ?? '').toString().toLowerCase();

      return name.contains(search) || symbol.contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeading(
          'Crypto Market',
          '${filtered.length} coins',
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          emptyWidget()
        else
          ...filtered.map((coin) => coinRow(coin)),
      ],
    );
  }

  Widget coinRow(dynamic coin) {
    final id = coin['id']?.toString() ?? '';
    final name = coin['name']?.toString() ?? 'Unknown';
    final symbol = coin['symbol']?.toString() ?? '';
    final quote = coin['quotes']?['USD'];

    final price = quote?['price'];
    final change = quote?['percent_change_24h'];

    final positive = change is num && change >= 0;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPage(
              title: name,
              symbol: symbol,
              type: 'coin',
              id: id,
              priceUsd: price,
              pricePkr: price is num &&
                      currencyRates['PKR'] is num
                  ? price * (currencyRates['PKR'] as num)
                  : null,
              change: change,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFE6EAF1)),
          ),
        ),
        child: Row(
          children: [
            coinLogo(id, symbol),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    symbol,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${money(price)}',
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                if (change is num)
                  Text(
                    '${positive ? '+' : ''}${change.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: positive ? green : red,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget coinLogo(String id, String symbol) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Image.network(
        'https://static.coinpaprika.com/coin/$id/logo.png',
        height: 37,
        width: 37,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: 37,
            width: 37,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(22),
            ),
            alignment: Alignment.center,
            child: Text(
              symbol.isEmpty ? '?' : symbol[0],
              style: const TextStyle(
                color: blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget sectionHeading(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget loadingWidget() {
    return const Padding(
      padding: EdgeInsets.all(35),
      child: Column(
        children: [
          CircularProgressIndicator(color: blue),
          SizedBox(height: 13),
          Text(
            'Loading Data...',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget errorWidget(String message, VoidCallback retry) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: red,
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget emptyWidget() {
    return const Padding(
      padding: EdgeInsets.all(25),
      child: Center(
        child: Text(
          'Data Not Available',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// DETAIL PAGE
// --------------------------------------------------

class DetailPage extends StatefulWidget {
  final String title;
  final String symbol;
  final String type;
  final String id;
  final dynamic priceUsd;
  final dynamic pricePkr;
  final dynamic change;

  const DetailPage({
    super.key,
    required this.title,
    required this.symbol,
    required this.type,
    required this.id,
    this.priceUsd,
    this.pricePkr,
    this.change,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  String period = '7D';
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final data = widget.type == 'currency'
          ? await ApiService.currencyHistory(widget.id, period)
          : await ApiService.coinHistory(widget.id, period);

      if (!mounted) return;

      setState(() {
        history = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final positive = widget.change is num && widget.change >= 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: background,
        title: const Text(
          'Market Details',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: navy),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
        children: [
          detailHeader(),
          const SizedBox(height: 18),
          pricePanel(positive),
          const SizedBox(height: 22),
          const Text(
            'Price History',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          periodSelector(),
          const SizedBox(height: 18),
          graphPanel(),
          const SizedBox(height: 15),
          const Text(
            'Market data is provided for information and education. '
            'Currency reference rates may update once per working day. '
            'Crypto data and historical availability depend on the provider.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget detailHeader() {
    return Row(
      children: [
        if (widget.type == 'currency')
          Text(
            flagFor(widget.symbol),
            style: const TextStyle(fontSize: 36),
          )
        else
          coinLogoDetail(),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                widget.symbol,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget coinLogoDetail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Image.network(
        'https://static.coinpaprika.com/coin/${widget.id}/logo.png',
        height: 48,
        width: 48,
        errorBuilder: (_, __, ___) => Container(
          height: 48,
          width: 48,
          color: const Color(0xFFEAF0FF),
          alignment: Alignment.center,
          child: Text(
            widget.symbol.isEmpty ? '?' : widget.symbol[0],
            style: const TextStyle(
              color: blue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget pricePanel(bool positive) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT PRICE',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            widget.priceUsd == null
                ? '--'
                : '\$${money(widget.priceUsd)}',
            style: const TextStyle(
              color: navy,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'PKR ${money(widget.pricePkr)}',
            style: const TextStyle(
              color: blue,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          if (widget.change is num) ...[
            const SizedBox(height: 10),
            Text(
              '24H Change: ${positive ? '+' : ''}${widget.change.toStringAsFixed(2)}%',
              style: TextStyle(
                color: positive ? green : red,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget periodSelector() {
    final periods = widget.type == 'currency'
        ? ['24H', '7D', '30D', '1Y', 'ALL']
        : ['24H', '7D', '30D', '1Y'];

    return Row(
      children: periods.map((p) {
        final active = period == p;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 5),
            child: InkWell(
              onTap: () {
                setState(() {
                  period = p;
                });
                loadHistory();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? blue : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  p,
                  style: TextStyle(
                    color: active ? Colors.white : navy,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget graphPanel() {
    if (loading) {
      return Container(
        height: 230,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: blue),
              SizedBox(height: 12),
              Text(
                'Loading Data...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    if (error != null) {
      return Container(
        height: 230,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.show_chart,
                color: red,
                size: 35,
              ),
              const SizedBox(height: 10),
              Text(
                error!,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: loadHistory,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (history.length < 2) {
      return Container(
        height: 230,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'Not enough historical data',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final first = history.first['price'] as num;
    final last = history.last['price'] as num;
    final rising = last >= first;

    return Container(
      height: 260,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Start: ${money(first)}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                ),
              ),
              const Spacer(),
              Text(
                'Latest: ${money(last)}',
                style: TextStyle(
                  color: rising ? green : red,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Expanded(
            child: CustomPaint(
              painter: GraphPainter(
                values: history
                    .map((e) => (e['price'] as num).toDouble())
                    .toList(),
                lineColor: rising ? green : red,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Earlier',
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
              Text(
                '${history.length} data points',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                ),
              ),
              const Text(
                'Latest',
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// GRAPH PAINTER
// --------------------------------------------------

class GraphPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;

  GraphPainter({
    required this.values,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    const left = 5.0;
    const right = 5.0;
    const top = 10.0;
    const bottom = 10.0;

    final width = size.width - left - right;
    final height = size.height - top - bottom;

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);

    final range = maxValue - minValue;
    final safeRange = range == 0 ? 1.0 : range;

    final gridPaint = Paint()
      ..color = const Color(0xFFE9EDF5)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = top + height * i / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = left + width * i / (values.length - 1);

      final y = top +
          height -
          ((values[i] - minValue) / safeRange) * height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    final fillPath = Path.from(path)
      ..lineTo(size.width - right, size.height - bottom)
      ..lineTo(left, size.height - bottom)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.20),
          lineColor.withOpacity(0.01),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawPath(fillPath, fillPaint);

    final lastY = top +
        height -
        ((values.last - minValue) / safeRange) * height;

    final dotPaint = Paint()..color = lineColor;

    canvas.drawCircle(
      Offset(size.width - right, lastY),
      4,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor;
  }
}
