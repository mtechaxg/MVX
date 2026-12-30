
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const bg = Color(0xFFF4F7FC);
const blue = Color(0xFF1769E0);
const dark = Color(0xFF14233B);

void main() {
  runApp(const MVXApp());
}

class MVXApp extends StatelessWidget {
  const MVXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MICROVERSE',
      theme: ThemeData(
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String section = '';
  String search = '';

  final currencies = [
    ['USD', 'US Dollar', '\$'],
    ['PKR', 'Pakistani Rupee', 'Rs'],
    ['EUR', 'Euro', '€'],
    ['GBP', 'British Pound', '£'],
    ['INR', 'Indian Rupee', '₹'],
    ['AED', 'UAE Dirham', 'د.إ'],
    ['SAR', 'Saudi Riyal', '﷼'],
    ['CAD', 'Canadian Dollar', 'C\$'],
    ['AUD', 'Australian Dollar', 'A\$'],
    ['JPY', 'Japanese Yen', '¥'],
    ['CNY', 'Chinese Yuan', '¥'],
    ['TRY', 'Turkish Lira', '₺'],
    ['CHF', 'Swiss Franc', 'Fr'],
    ['BDT', 'Bangladeshi Taka', '৳'],
    ['MYR', 'Malaysian Ringgit', 'RM'],
  ];

  final coins = [
    ['bitcoin', 'Bitcoin', 'BTC'],
    ['ethereum', 'Ethereum', 'ETH'],
    ['tether', 'Tether', 'USDT'],
    ['binancecoin', 'BNB', 'BNB'],
    ['solana', 'Solana', 'SOL'],
    ['ripple', 'XRP', 'XRP'],
    ['usd-coin', 'USD Coin', 'USDC'],
    ['dogecoin', 'Dogecoin', 'DOGE'],
    ['cardano', 'Cardano', 'ADA'],
    ['tron', 'TRON', 'TRX'],
    ['avalanche-2', 'Avalanche', 'AVAX'],
    ['chainlink', 'Chainlink', 'LINK'],
    ['polkadot', 'Polkadot', 'DOT'],
    ['litecoin', 'Litecoin', 'LTC'],
    ['shiba-inu', 'Shiba Inu', 'SHIB'],
  ];

  @override
  Widget build(BuildContext context) {
    final items = section == 'COINS' ? coins : currencies;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'MICROVERSE',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: dark,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: section.isEmpty ? home() : listing(items),
    );
  }

  Widget home() {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 35),
          const Text(
            'Welcome to MVX',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore the world of currencies and coins.',
            style: TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 35),
          homeButton('CURRENCIES', Icons.currency_exchange, () {
            setState(() {
              section = 'CURRENCIES';
              search = '';
            });
          }),
          const SizedBox(height: 18),
          homeButton('COINS', Icons.monetization_on, () {
            setState(() {
              section = 'COINS';
              search = '';
            });
          }),
          const Spacer(),
          const Center(
            child: Text(
              'MICROVERSE • MVX',
              style: TextStyle(color: Colors.blueGrey),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget homeButton(String title, IconData icon, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 90,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: blue,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: action,
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios),
          ],
        ),
      ),
    );
  }

  Widget listing(List<List<String>> items) {
    final filtered = items.where((item) {
      return item[1].toLowerCase().contains(search.toLowerCase()) ||
          item[2].toLowerCase().contains(search.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => section = ''),
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  section,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search $section...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => search = v),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 18, endIndent: 18),
            itemBuilder: (context, index) {
              final item = filtered[index];
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 22),
                title: Text(
                  item[1],
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),
                subtitle: Text(item[2]),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: blue,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        isCoin: section == 'COINS',
                        code: item[0],
                        name: item[1],
                        symbol: item[2],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class DetailPage extends StatefulWidget {
  final bool isCoin;
  final String code;
  final String name;
  final String symbol;

  const DetailPage({
    super.key,
    required this.isCoin,
    required this.code,
    required this.name,
    required this.symbol,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool loading = true;
  String error = '';
  String price = '--';
  String pkr = '--';
  String period = '7';
  List<double> points = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      if (widget.isCoin) {
        await loadCoin();
      } else {
        await loadCurrency();
      }
    } catch (_) {
      error = 'Rate load nahi ho saka. Internet check karein.';
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> loadCoin() async {
    final url = Uri.parse(
      'https://api.coingecko.com/api/v3/simple/price'
      '?ids=${widget.code}&vs_currencies=usd,pkr',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Coin API error');
    }

    final data = jsonDecode(response.body);
    final coin = data[widget.code];

    if (coin == null) throw Exception('No price');

    price = '\$${coin['usd']}';
    pkr = 'Rs ${coin['pkr']}';

    final days = period == 'all' ? '365' : period;

    final chartUrl = Uri.parse(
      'https://api.coingecko.com/api/v3/coins/${widget.code}'
      '/market_chart?vs_currency=usd&days=$days',
    );

    final chartResponse = await http.get(chartUrl);

    if (chartResponse.statusCode == 200) {
      final chartData = jsonDecode(chartResponse.body);
      points = (chartData['prices'] as List)
          .map<double>((e) => (e[1] as num).toDouble())
          .toList();
    }
  }

  Future<void> loadCurrency() async {
    final response = await http.get(
      Uri.parse('https://open.er-api.com/v6/latest/USD'),
    );

    if (response.statusCode != 200) {
      throw Exception('Currency API error');
    }

    final data = jsonDecode(response.body);
    final rates = data['rates'];

    final usdRate = rates[widget.code];
    final pkrRate = rates['PKR'];

    if (usdRate == null || pkrRate == null) {
      throw Exception('Rate not found');
    }

    price = '1 USD = ${usdRate.toString()} ${widget.code}';
    pkr = '1 ${widget.code} = Rs '
        '${(pkrRate / usdRate).toStringAsFixed(4)}';

    points = [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.name,
          style: const TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  widget.symbol,
                  style: const TextStyle(
                    fontSize: 18,
                    color: blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  pkr,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 25),
                if (error.isNotEmpty)
                  Text(error, style: const TextStyle(color: Colors.red)),
                if (widget.isCoin) ...[
                  const Text(
                    'PRICE HISTORY',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      periodButton('1', '24H'),
                      periodButton('7', '7D'),
                      periodButton('30', '30D'),
                      periodButton('365', '1Y'),
                      periodButton('all', 'ALL'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 190,
                    child: points.length < 2
                        ? const Center(
                            child: Text('Graph data unavailable'),
                          )
                        : CustomPaint(
                            painter: GraphPainter(points),
                            child: const SizedBox.expand(),
                          ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Historical data availability depends on the data provider.',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
                const SizedBox(height: 25),
                OutlinedButton.icon(
                  onPressed: load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh rates'),
                ),
              ],
            ),
    );
  }

  Widget periodButton(String value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: period == value,
      onSelected: (_) {
        setState(() => period = value);
        load();
      },
    );
  }
}

class GraphPainter extends CustomPainter {
  final List<double> values;

  GraphPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range = maxValue - minValue;

    final paint = Paint()
      ..color = blue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = i * size.width / (values.length - 1);
      final y = range == 0
          ? size.height / 2
          : size.height -
              ((values[i] - minValue) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
