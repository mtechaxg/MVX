
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const navy = Color(0xFF050B20);
const panel = Color(0xFF101C3B);
const blue = Color(0xFF087BFF);
const cyan = Color(0xFF00D5FF);
const white = Color(0xFFF4F8FF);
const muted = Color(0xFF9BAAC8);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MicroverseApp());
}

class MicroverseApp extends StatelessWidget {
  const MicroverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MICROVERSE',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

// ---------------- API SERVICE ----------------

class ApiService {
  static const timeout = Duration(seconds: 18);

  static Future<dynamic> get(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: {
            'Accept': 'application/json',
          })
          .timeout(timeout);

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
    } on TimeoutException {
      throw Exception('Server Unavailable');
    } on http.ClientException {
      throw Exception('No Internet Connection');
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('No Internet Connection');
    }
  }

  static Future<Map<String, dynamic>> currencies() async {
    final data = await get(
      'https://api.frankfurter.dev/v1/currencies',
    );
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> rates() async {
    final data = await get(
      'https://api.frankfurter.dev/v1/latest?base=USD',
    );
    return Map<String, dynamic>.from(data['rates']);
  }

  static Future<List<dynamic>> coins() async {
    final data = await get(
      'https://api.coinpaprika.com/v1/tickers?quotes=USD',
    );
    final list = List<dynamic>.from(data);
    return list.take(100).toList();
  }

  static Future<List<double>> currencyHistory(
    String code,
    int days,
  ) async {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));

    String date(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    final url =
        'https://api.frankfurter.dev/v1/'
        '${date(start)}..${date(end)}'
        '?base=USD&symbols=$code';

    final data = await get(url);
    final Map<String, dynamic> records =
        Map<String, dynamic>.from(data['rates'] ?? {});

    final values = <double>[];
    for (final item in records.values) {
      final map = Map<String, dynamic>.from(item);
      final value = map[code];
      if (value is num) values.add(value.toDouble());
    }
    return values;
  }

  static Future<List<double>> coinHistory(
    String id,
    int days,
  ) async {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));

    String date(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    final interval = days <= 1 ? '1h' : '1d';
    final url =
        'https://api.coinpaprika.com/v1/tickers/$id/historical'
        '?start=${date(start)}&interval=$interval';

    final data = await get(url);
    final values = <double>[];

    for (final item in data) {
      final price = item['price'];
      if (price is num) values.add(price.toDouble());
    }
    return values;
  }
}

// ---------------- MAIN SCREEN ----------------

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selected = 0;
  bool loading = true;
  String? error;

  Map<String, dynamic> currencyNames = {};
  Map<String, dynamic> currencyRates = {};
  List<dynamic> coinList = [];

  final pages = const [
    'Dashboard',
    'Currencies',
    'Coins',
    'MVX AI',
    'MVX Academy',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    bool failed = false;

    try {
      final results = await Future.wait([
        ApiService.currencies(),
        ApiService.rates(),
        ApiService.coins(),
      ]);

      currencyNames = results[0] as Map<String, dynamic>;
      currencyRates = results[1] as Map<String, dynamic>;
      coinList = results[2] as List<dynamic>;
    } catch (e) {
      failed = true;
      error = e.toString().replaceFirst('Exception: ', '');
    }

    if (mounted) {
      setState(() {
        loading = false;
        if (!failed) error = null;
      });
    }
  }

  void openDetail({
    required String title,
    required String subtitle,
    required String type,
    required String id,
    required double price,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          title: title,
          subtitle: subtitle,
          type: type,
          id: id,
          price: price,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        titleSpacing: 16,
        title: const BrandTitle(),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh, color: cyan),
          ),
        ],
      ),
      body: IndexedStack(
        index: selected,
        children: [
          dashboard(),
          currencyPage(),
          coinPage(),
          const AiPage(),
          const AcademyPage(),
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: selected,
        indicatorColor: blue.withOpacity(0.25),
        onDestinationSelected: (i) {
          setState(() => selected = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_exchange),
            label: 'Currencies',
          ),
          NavigationDestination(
            icon: Icon(Icons.monetization_on_outlined),
            label: 'Coins',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            label: 'MVX AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Academy',
          ),
        ],
      ),
    );
  }

  Widget dashboard() {
    return RefreshIndicator(
      onRefresh: loadData,
      color: cyan,
      backgroundColor: panel,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const WelcomeBanner(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: HomeButton(
                  title: 'CURRENCIES',
                  icon: Icons.public,
                  onTap: () => setState(() => selected = 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: HomeButton(
                  title: 'COINS',
                  icon: Icons.currency_bitcoin,
                  onTap: () => setState(() => selected = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          sectionTitle('Market Overview'),
          const SizedBox(height: 10),
          if (loading)
            const LoadingBox()
          else if (error != null)
            ErrorBox(message: error!, retry: loadData)
          else ...[
            infoTile(
              'Currencies available',
              '${currencyNames.length}',
              Icons.language,
            ),
            infoTile(
              'Coins loaded',
              '${coinList.length}',
              Icons.monetization_on,
            ),
            infoTile(
              'Base currency',
              'USD',
              Icons.attach_money,
            ),
          ],
          const SizedBox(height: 20),
          sectionTitle('Explore MICROVERSE'),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.auto_awesome,
            title: 'MVX AI',
            subtitle: 'Learn about market data and charts',
            onTap: () => setState(() => selected = 3),
          ),
          MenuTile(
            icon: Icons.school,
            title: 'MVX Academy',
            subtitle: 'Learn market basics with quizzes',
            onTap: () => setState(() => selected = 4),
          ),
          MenuTile(
            icon: Icons.settings,
            title: 'Settings',
            subtitle: 'App information and preferences',
            onTap: () => setState(() => selected = 5),
          ),
          const SizedBox(height: 20),
          const Text(
            'Market information is educational only. '
            'Prices can change and data may be delayed.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget currencyPage() {
    return MarketList(
      title: 'World Currencies',
      loading: loading,
      error: error,
      retry: loadData,
      items: currencyNames.keys.toList()..sort(),
      itemBuilder: (context, code) {
        final name = currencyNames[code].toString();
        final rate = currencyRates[code];
        final value = rate is num ? rate.toDouble() : 0.0;

        return MarketRow(
          leading: currencyFlag(code),
          title: code,
          subtitle: name,
          value: value > 0
              ? '1 USD = ${value.toStringAsFixed(4)} $code'
              : 'Rate unavailable',
          onTap: () {
            openDetail(
              title: code,
              subtitle: name,
              type: 'currency',
              id: code,
              price: value,
            );
          },
        );
      },
    );
  }

  Widget coinPage() {
    return MarketList(
      title: 'Cryptocurrency Market',
      loading: loading,
      error: error,
      retry: loadData,
      items: coinList,
      itemBuilder: (context, item) {
        final coin = Map<String, dynamic>.from(item);
        final name = coin['name']?.toString() ?? 'Unknown';
        final symbol = coin['symbol']?.toString() ?? '';
        final id = coin['id']?.toString() ?? '';
        final quotes = coin['quotes'] ?? {};
        final usd = quotes['USD'] ?? {};
        final price = (usd['price'] as num?)?.toDouble() ?? 0;
        final rank = coin['rank']?.toString() ?? '-';

        return MarketRow(
          leading: CircleAvatar(
            backgroundColor: panel,
            child: Text(
              symbol.length > 3 ? symbol.substring(0, 3) : symbol,
              style: const TextStyle(
                color: cyan,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: name,
          subtitle: '$symbol  •  Rank $rank',
          value: '\$${price.toStringAsFixed(6)}',
          onTap: () {
            openDetail(
              title: name,
              subtitle: symbol,
              type: 'coin',
              id: id,
              price: price,
            );
          },
        );
      },
    );
  }

  Widget sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: white,
      ),
    );
  }

  Widget infoTile(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: blue.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: cyan),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          Text(
            value,
            style: const TextStyle(
              color: cyan,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- BRANDING ----------------

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [blue, cyan],
            ),
          ),
          child: const Icon(
            Icons.all_inclusive,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MICROVERSE',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
                fontSize: 16,
                color: white,
              ),
            ),
            Text(
              'MVX  •  Innovation Beyond Boundaries',
              style: TextStyle(
                fontSize: 9,
                color: cyan,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class WelcomeBanner extends StatelessWidget {
  const WelcomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102D68), Color(0xFF07152F)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: blue.withOpacity(0.7)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.public, color: cyan, size: 35),
          SizedBox(height: 12),
          Text(
            'One Platform.\nGlobal Knowledge.',
            style: TextStyle(
              color: white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Explore currencies, coins and market education.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class HomeButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const HomeButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: blue),
        ),
        child: Column(
          children: [
            Icon(icon, color: cyan, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- MARKET LIST ----------------

class MarketList extends StatefulWidget {
  final String title;
  final bool loading;
  final String? error;
  final Future<void> Function() retry;
  final List<dynamic> items;
  final Widget Function(BuildContext, dynamic) itemBuilder;

  const MarketList({
    super.key,
    required this.title,
    required this.loading,
    required this.error,
    required this.retry,
    required this.items,
    required this.itemBuilder,
  });

  @override
  State<MarketList> createState() => _MarketListState();
}

class _MarketListState extends State<MarketList> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items.where((item) {
      final text = item is String
          ? item
          : '${item['name']} ${item['symbol']}';
      return text.toLowerCase().contains(search.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: 'Search ${widget.title}...',
              prefixIcon: const Icon(Icons.search, color: cyan),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${filtered.length} items',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
        Expanded(
          child: widget.loading
              ? const LoadingBox()
              : widget.error != null && widget.items.isEmpty
                  ? ErrorBox(
                      message: widget.error!,
                      retry: widget.retry,
                    )
                  : filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'No data available',
                            style: TextStyle(color: muted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            return widget.itemBuilder(
                              context,
                              filtered[index],
                            );
                          },
                        ),
        ),
      ],
    );
  }
}

class MarketRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final String value;
  final VoidCallback onTap;

  const MarketRow({
    super.key,
    required this.leading,
    required this.
