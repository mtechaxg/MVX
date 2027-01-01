
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const bg = Color(0xFF07111F);
const panel = Color(0xFF101F32);
const blue = Color(0xFF2589FF);
const cyan = Color(0xFF37D5E8);
const muted = Color(0xFF91A4BA);

void main() {
  runApp(const MicroverseApp());
}

class MicroverseApp extends StatelessWidget {
  const MicroverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MICROVERSE',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class ApiService {
  static Future<dynamic> get(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 429) {
        throw Exception('Request Limit Reached');
      }

      if (response.statusCode != 200) {
        throw Exception('Server Unavailable');
      }

      return jsonDecode(response.body);
    } on Exception catch (e) {
      if (e.toString().contains('Request Limit Reached') ||
          e.toString().contains('Server Unavailable')) {
        rethrow;
      }
      throw Exception('No Internet Connection');
    }
  }

  static Future<Map<String, dynamic>> currencies() async {
    final data = await get(
      'https://api.frankfurter.dev/v1/currencies',
    );
    return Map<String, dynamic>.from(data);
  }

  static Future<List<dynamic>> coins() async {
    final data = await get(
      'https://api.coingecko.com/api/v3/coins/markets'
      '?vs_currency=usd&order=market_cap_desc&per_page=50&page=1',
    );
    return List<dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> currencyHistory(
    String currency,
    int days,
  ) async {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));

    String date(DateTime d) {
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    final data = await get(
      'https://api.frankfurter.dev/v1/'
      '${date(start)}..${date(end)}?base=$currency&symbols=USD',
    );

    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> coinHistory(
    String id,
    int days,
  ) async {
    final data = await get(
      'https://api.coingecko.com/api/v3/coins/$id/market_chart'
      '?vs_currency=usd&days=$days',
    );

    return Map<String, dynamic>.from(data);
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.public, color: cyan, size: 32),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'MICROVERSE',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => selected = 2),
                    icon: const Icon(Icons.smart_toy, color: cyan),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: selected,
                children: const [
                  MarketPage(),
                  AcademyPage(),
                  AiPage(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: selected,
        onDestinationSelected: (value) {
          setState(() => selected = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.school),
            label: 'Academy',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy),
            label: 'MVX AI',
          ),
        ],
      ),
    );
  }
}

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  int tab = 0;
  bool loading = true;
  String? error;
  List<dynamic> coins = [];
  Map<String, dynamic> currencies = {};

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      if (tab == 0) {
        currencies = await ApiService.currencies();
      } else {
        coins = await ApiService.coins();
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: marketButton('CURRENCIES', 0)),
              const SizedBox(width: 10),
              Expanded(child: marketButton('COINS', 1)),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: loadData,
                            child: const Text('RETRY'),
                          ),
                        ],
                      ),
                    )
                  : tab == 0
                      ? currencyList()
                      : coinList(),
        ),
      ],
    );
  }

  Widget marketButton(String title, int index) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: tab == index ? blue : panel,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      onPressed: () {
        setState(() => tab = index);
        loadData();
      },
      child: Text(title),
    );
  }

  Widget currencyList() {
    final names = currencies.keys.toList()..sort();

    return ListView.builder(
      itemCount: names.length,
      itemBuilder: (context, index) {
        final code = names[index];

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: panel,
            child: Text(
              code.substring(0, 2),
              style: const TextStyle(color: cyan, fontSize: 11),
            ),
          ),
          title: Text(code),
          subtitle: Text(currencies[code].toString()),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPage(
                  name: code,
                  id: code,
                  isCoin: false,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget coinList() {
    return ListView.builder(
      itemCount: coins.length,
      itemBuilder: (context, index) {
        final coin = coins[index];
        final image = coin['image'];

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: panel,
            backgroundImage:
                image != null ? NetworkImage(image.toString()) : null,
            child: image == null
                ? const Icon(Icons.currency_bitcoin)
                : null,
          ),
          title: Text(coin['name']?.toString() ?? 'Unknown'),
          subtitle: Text(
            (coin['symbol'] ?? '').toString().toUpperCase(),
          ),
          trailing: Text(
            '\$${coin['current_price'] ?? '--'}',
            style: const TextStyle(color: cyan),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPage(
                  name: coin['name']?.toString() ?? 'Coin',
                  id: coin['id'].toString(),
                  isCoin: true,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class DetailPage extends StatefulWidget {
  final String name;
  final String id;
  final bool isCoin;

  const DetailPage({
    super.key,
    required this.name,
    required this.id,
    required this.isCoin,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int days = 7;
  bool loading = true;
  String? error;
  List<double> prices = [];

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
      if (widget.isCoin) {
        final data = await ApiService.coinHistory(widget.id, days);
        final values = data['prices'] as List<dynamic>;

        prices = values
            .map((value) => (value[1] as num).toDouble())
            .toList();
      } else {
        final data = await ApiService.currencyHistory(widget.id, days);
        final rates = data['rates'] as Map<String, dynamic>;

        prices = rates.values
            .map((value) => (value['USD'] as num).toDouble())
            .toList();
      }

      if (prices.isEmpty) {
        error = 'History Unavailable';
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final latest = prices.isNotEmpty ? prices.last : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: bg,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CURRENT INFORMATION',
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 12),
            Text(
              latest == 0 ? '--' : latest.toStringAsFixed(4),
              style: const TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'PRICE HISTORY',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                timeButton('24H', 1),
                timeButton('7D', 7),
                timeButton('30D', 30),
                timeButton('1Y', 365),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : error != null
                        ? Center(child: Text(error!))
                        : CustomPaint(
                            painter: ChartPainter(prices),
                            child: const SizedBox.expand(),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget timeButton(String label, int value) {
    return TextButton(
      onPressed: () {
        setState(() => days = value);
        loadHistory();
      },
      child: Text(
        label,
        style: TextStyle(
          color: days == value ? cyan : muted,
        ),
      ),
    );
  }
}

class ChartPainter extends CustomPainter {
  final List<double> values;

  ChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final difference = maxValue - minValue;

    final paint = Paint()
      ..color = cyan
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = i / (values.length - 1) * size.width;
      final y = difference == 0
          ? size.height / 2
          : size.height -
              ((values[i] - minValue) / difference * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ChartPainter oldDelegate) {
    return true;
  }
}

class AcademyPage extends StatelessWidget {
  const AcademyPage({super.key});

  static const lessons = [
    'Currency Basics',
    'Understanding Charts',
    'Market Volatility',
    'Understanding Risk',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'MVX ACADEMY',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Learn financial concepts step by step.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 20),
        for (int i = 0; i < lessons.length; i++)
          Card(
            color: panel,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: blue,
                child: Text('${i + 1}'),
              ),
              title: Text(lessons[i]),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonPage(
                      title: lessons[i],
                      index: i,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class LessonPage extends StatelessWidget {
  final String title;
  final int index;

  const LessonPage({
    super.key,
    required this.title,
    required this.index,
  });

  static const content = [
    'Currencies are used to exchange value between countries. '
        'Exchange rates show how much one currency is worth compared '
        'with another.',
    'Charts display historical price movements. The horizontal axis '
        'usually represents time, while the vertical axis represents value.',
    'Volatility describes how much a price changes over time. '
        'High volatility means larger or more frequent changes.',
    'Risk means uncertainty about an outcome. Learning about risk '
        'helps people understand why financial decisions need care.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              content[index],
              style: const TextStyle(
                fontSize: 17,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'This lesson is for education only.',
              style: TextStyle(color: cyan),
            ),
          ],
        ),
      ),
    );
  }
}

class AiPage extends StatefulWidget {
  const AiPage({super.key});

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final controller = TextEditingController();

  String answer =
      'Hello! Ask me about currencies, charts, coins or risk.';

  String explain(String question) {
    final q = question.toLowerCase();

    if (q.contains('currency') || q.contains('exchange')) {
      return 'An exchange rate tells you how much one currency '
          'is worth compared with another currency.';
    }

    if (q.contains('chart')) {
      return 'A price chart displays historical price movements '
          'over a selected period.';
    }

    if (q.contains('risk')) {
      return 'Risk means uncertainty. Prices can change, and '
          'past performance does not guarantee future results.';
    }

    if (q.contains('bitcoin') || q.contains('coin')) {
      return 'Cryptocurrency is a digital asset. Its prices can '
          'be highly volatile. Learn about it before making decisions.';
    }

    if (q.contains('volatility')) {
      return 'Volatility describes how much a price changes '
          'during a period of time.';
    }

    return 'I can explain currency exchange, charts, volatility, '
        'cryptocurrency and financial risk. Try asking about one of these.';
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MVX AI',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your financial learning assistant',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(18),
              ),
              child: SingleChildScrollView(
                child: Text(
                  answer,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ),
        
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (value) {
                    if (value.trim().isEmpty) return;
                    setState(() {
                      answer = explain(value);
                    });
                    controller.clear();
                  },
                  decoration: InputDecoration(
                    hintText: 'Ask something...',
                    filled: true,
                    fillColor: panel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  final question = controller.text.trim();
                  if (question.isEmpty) return;
                  setState(() {
                    answer = explain(question);
                  });
                  controller.clear();
                },
                icon: const Icon(Icons.send, color: cyan),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

