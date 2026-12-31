
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const navy = Color(0xFF071426);
const panel = Color(0xFF10243B);
const blue = Color(0xFF168BFF);
const cyan = Color(0xFF31D7E8);
const silver = Color(0xFFB9C8D8);

void main() {
  runApp(const MicroverseApp());
}

class MicroverseApp extends StatelessWidget {
  const MicroverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MICROVERSE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MarketItem {
  final String id;
  final String name;
  final String symbol;
  final double price;
  final double change;

  const MarketItem({
    required this.id,
    required this.name,
    required this.symbol,
    required this.price,
    this.change = 0,
  });
}

class ApiService {
  static const timeout = Duration(seconds: 20);

  static Future<dynamic> getJson(String url) async {
    final response = await http
        .get(
          Uri.parse(url),
          headers: {'Accept': 'application/json'},
        )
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
  }

  static Future<Map<String, dynamic>> getCurrencies() async {
    final data = await getJson(
      'https://api.frankfurter.dev/v1/currencies',
    );

    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> getRates() async {
    final data = await getJson(
      'https://api.frankfurter.dev/v1/latest?base=USD',
    );

    return Map<String, dynamic>.from(data['rates']);
  }

  static Future<List<MarketItem>> getCoins() async {
    final data = await getJson(
      'https://api.coinpaprika.com/v1/tickers?quotes=USD',
    );

    final List list = data as List;

    return list.take(100).map((coin) {
      final quote = coin['quotes']?['USD'] ?? {};

      return MarketItem(
        id: coin['id']?.toString() ?? '',
        name: coin['name']?.toString() ?? 'Unknown',
        symbol: coin['symbol']?.toString() ?? '',
        price: (quote['price'] as num?)?.toDouble() ?? 0,
        change: (quote['percent_change_24h'] as num?)
                ?.toDouble() ??
            0,
      );
    }).toList();
  }

  static Future<List<double>> currencyHistory(
    String symbol,
    int days,
  ) async {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));

    String date(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    final url =
        'https://api.frankfurter.dev/v1/${date(start)}..${date(end)}'
        '?base=USD&symbols=$symbol';

    final data = await getJson(url);
    final rates = data['rates'] as Map<String, dynamic>;

    final values = <double>[];

    for (final entry in rates.values) {
      final rate = (entry[symbol] as num?)?.toDouble();
      if (rate != null && rate > 0) {
        values.add(1 / rate);
      }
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

    final interval = days == 1 ? '1h' : '1d';

    final url =
        'https://api.coinpaprika.com/v1/tickers/$id/historical'
        '?start=${date(start)}&interval=$interval';

    final data = await getJson(url);

    final values = <double>[];

    for (final point in data as List) {
      final price = (point['price'] as num?)?.toDouble();
      if (price != null && price > 0) {
        values.add(price);
      }
    }

    return values;
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selected = 0;

  final pages = const [
    DashboardPage(),
    CurrencyPage(),
    CoinPage(),
    AiPage(),
    AcademyPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selected,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: selected,
        onDestinationSelected: (value) {
          setState(() => selected = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_exchange),
            label: 'Currencies',
          ),
          NavigationDestination(
            icon: Icon(Icons.toll_outlined),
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
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  final String subtitle;

  const AppHeader({super.key, this.subtitle = 'Innovation Beyond Boundaries'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: const LinearGradient(
                colors: [blue, cyan],
              ),
            ),
            child: const Icon(
              Icons.all_inclusive,
              color: navy,
              size: 29,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MICROVERSE',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: silver,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const Text(
            'MVX',
            style: TextStyle(
              color: cyan,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class PageShell extends StatelessWidget {
  final String title;
  final Widget child;

  const PageShell({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppHeader(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Your Global Economy',
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF124C80), Color(0xFF087DAD)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WELCOME TO MICROVERSE',
                  style: TextStyle(
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Explore currencies, digital coins and global market information.',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'EXPLORE MARKETS',
            style: TextStyle(
              color: silver,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _DashboardLink(
            icon: Icons.currency_exchange,
            title: 'CURRENCIES',
            description: 'Explore international currency rates',
            page: 1,
          ),
          _DashboardLink(
            icon: Icons.toll,
            title: 'COINS',
            description: 'Explore cryptocurrency market data',
            page: 2,
          ),
          _DashboardLink(
            icon: Icons.smart_toy,
            title: 'MVX AI',
            description: 'Understand market information',
            page: 3,
          ),
          _DashboardLink(
            icon: Icons.school,
            title: 'MVX ACADEMY',
            description: 'Learn about markets and charts',
            page: 4,
          ),
          const SizedBox(height: 15),
          const Text(
            'INFORMATION ONLY • NO TRANSACTIONS',
            style: TextStyle(
              color: silver,
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardLink extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final int page;

  const _DashboardLink({
    required this.icon,
    required this.title,
    required this.description,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          final state = context.findAncestorStateOfType<
              _MainScreenState>();
          state?.setState(() => state.selected = page);
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: cyan, size: 27),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: silver,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  Map<String, dynamic> names = {};
  Map<String, dynamic> rates = {};
  bool loading = true;
  String? error;
  String query = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getCurrencies(),
        ApiService.getRates(),
      ]);

      if (!mounted) return;

      setState(() {
        names = results[0] as Map<String, dynamic>;
        rates = results[1] as Map<String, dynamic>;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = friendlyError(e);
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final codes = names.keys.where((code) {
      final name = names[code].toString();
      return code.toLowerCase().contains(query.toLowerCase()) ||
          name.toLowerCase().contains(query.toLowerCase());
    }).toList()
      ..sort();

    return PageShell(
      title: 'Global Currencies',
      child: Column(
        children: [
          SearchField(
            hint: 'Search currency or country code...',
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: loading
                ? const LoadingBox()
                : error != null
                    ? ErrorBox(message: error!, retry: load)
                    : codes.isEmpty
                        ? const Center(child: Text('Data Not Available'))
                        : ListView.separated(
                            itemCount: codes.length,
                            separatorBuilder: (_, __) =>
                                const Divider(color: panel, height: 1),
                            itemBuilder: (context, index) {
                              final code = codes[index];
                              final name = names[code].toString();
                              final rate =
                                  (rates[code] as num?)?.toDouble();

                              return ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                title: Text(
                                  '$code  •  $name',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle: Text(
                                  rate == null
                                      ? 'Rate unavailable'
                                      : '1 USD = ${rate.toStringAsFixed(4)} $code',
                                  style: const TextStyle(
                                    color: silver,
                                    fontSize: 11,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  color: cyan,
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DetailPage(
                                        name: name,
                                        symbol: code,
                                        currency: true,
                                        usdPrice: rate == null || rate == 0
                                            ? 0
                                            : 1 / rate,
                                        pkrRate:
                                            (rates['PKR'] as num?)
                                                    ?.toDouble() ??
                                                0,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class CoinPage extends StatefulWidget {
  const CoinPage({super.key});

  @override
  State<CoinPage> createState() => _CoinPageState();
}

class _CoinPageState extends State<CoinPage> {
  List<MarketItem> coins = [];
  bool loading = true;
  String? error;
  String query = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ApiService.getCoins();
      if (!mounted) return;
      setState(() {
        coins = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = friendlyError(e);
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = coins.where((coin) {
      return coin.name.toLowerCase().contains(query.toLowerCase()) ||
          coin.symbol.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return PageShell(
      title: 'Digital Coins',
      child: Column(
        children: [
          SearchField(
            hint: 'Search coin or symbol...',
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: loading
                ? const LoadingBox()
                : error != null
                    ? ErrorBox(message: error!, retry: load)
                    : filtered.isEmpty
                        ? const Center(child: Text('Data Not Available'))
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const Divider(color: panel, height: 1),
                            itemBuilder: (context, index) {
                              final coin = filtered[index];

                              return ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                title: Text(
                                  '${coin.name} (${coin.symbol})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle: Text(
                                  '\$${coin.price.toStringAsFixed(coin.price < 1 ? 6 : 2)}',
                                  style: const TextStyle(
                                  TextStyle(color: muted, fontSize: 12),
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
